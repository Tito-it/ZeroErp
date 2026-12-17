# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I canali d'incasso dal service vero al DATABASE PROVVISTO: i due verbi
#        (`pagamenti.fn_crea_ente_incasso`, `fn_modifica_ente_incasso`, R-G5-2
#        di brief-db-revisione-pagamenti), la lettura e il ritiro. Presidia
#        cio' che un mock non vede:
#          · le chiavi che il service sa leggere sono quelle che il DB ammette;
#          · `regole_match`/`meta` salvati come OGGETTO e riletti come dict;
#          · la filiale letta dal conto, l'azienda ricavata dal conto;
#          · i rifiuti del DB (codice doppio, identita', ritiro) tradotti col
#            loro codice e il loro campo.
# Note: ⚠️ Il mondo si COSTRUISCE (regola zero): azienda e operatore da
#       `dbops.fn_pgtap_crea_mondo_cliente` (apre il contesto: enti_incasso e'
#       sotto RLS e senza GUC la rilettura trova zero righe), la filiale da
#       `dbops.fn_pgtap_crea_filiale_bancaria`, poi conto (IBAN coerente con
#       la filiale, da `dbops.fn_pgtap_iban`: il guard IBAN-filiale lo
#       pretende) e legame INCASSO
#       all'emittente — in DUE istruzioni, come in
#       `db/pgtap/pagamenti/test-sistemazioni-giro-completo.sql`: la policy
#       di `enti_incasso` chiede «esiste un conto TUO con questo id?», e nella
#       stessa CTE il legame non si vedrebbe.
#       Transazione SEMPRE annullata. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) CreateEnteIncassoDbTests.test_il_canale_nasce_coi_valori_scritti
2) CreateEnteIncassoDbTests.test_le_chiavi_lette_sono_quelle_ammesse_dal_db
3) CreateEnteIncassoDbTests.test_il_conto_ritirato_non_si_propone_ne_si_aggancia
   (brief-db-ritiro-conto-bancario, R-BE-3/4/5): il legame d'incasso del conto
   e' fra gli agganciabili finche' il conto e' in uso; ritirato oggi esce
   dall'elenco (la vista delle candidate) e un canale nuovo sul legame e'
   `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` sul campo `soggetto_ruolo_conto_bancario_id`
   dal traduttore del service
4) CreateEnteIncassoDbTests.test_il_ritiro_programmato_resta_agganciabile
5) CreateEnteIncassoDbTests.test_spostare_il_canale_sul_conto_ritirato_e_rifiutato
   — l'altro punto che traduce (`aggiorna_ente_incasso`): il canale nato su un
   conto in uso, spostato sul legame di un conto ritirato, e'
   `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` sul campo; il canale che sta gia' su un
   conto ritirato si modifica ancora (D-RC-3, la storia passa)
6) CreateEnteIncassoDbTests.test_il_codice_doppio_nella_stessa_azienda
7) CreateEnteIncassoDbTests.test_il_centro_interno_e_rifiutato_e_il_lookup_lo_dice
8) CreateEnteIncassoDbTests.test_con_una_distinta_identita_ferma_e_ritiro
   — aperta: identita' ferma, `can_ritira` falso col motivo, spegnere e ritirare
   rifiutati; annullata: il canale si ritira, esce dal filtro `ritirato=False`,
   e `null` lo rimette in uso
"""
from __future__ import annotations

import unittest
from uuid import uuid4

from django.db import connection, transaction

from apps.core.db._helpers import row_to_dict
from apps.core.db.dbops_repository import DbopsRepository
from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import esegui_fixture, richiedi_db_provvisto
from apps.pagamenti.db.pagamenti_repository import PagamentiRepository
from apps.pagamenti.services import enti_incasso_service

_REGOLE = {"causale_contiene": ["FATT", "NR"], "tolleranza": 0.01, "annidato": {"k": True}}
_META = {"test_scope": "be_create_ente_incasso_db"}

_FIXTURE: tuple[str, ...] = (
    "CREATE TEMP TABLE _mondo AS SELECT * FROM dbops.fn_pgtap_crea_mondo_cliente('create ente incasso db')",
    # I canali li scrive chi ha TUTTO sull'area pagamenti.
    "SELECT dbops.fn_pgtap_concedi_livello_area(m.auth_user_id, 'pagamenti', 'TUTTO') FROM _mondo m",
    "CREATE TEMP TABLE _banca AS SELECT * FROM dbops.fn_pgtap_crea_filiale_bancaria('create ente incasso db')",
    """
    CREATE TEMP TABLE _conto AS
    WITH ins AS (
        INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo, meta)
        SELECT dbops.fn_pgtap_iban(b.bank_branch_id, 'be ente incasso ' || %(sfx)s),
               b.bank_branch_id, true,
               '{"test_scope": "be_create_ente_incasso_db"}'::jsonb
          FROM _banca b
        RETURNING id
    )
    SELECT id AS conto_id FROM ins
    """,
    """
    CREATE TEMP TABLE _legame AS
    WITH ins AS (
        INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
            (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, meta)
        SELECT m.emittente_soggetto_ruolo_id, c.conto_id, 'INCASSO', false,
               '{"test_scope": "be_create_ente_incasso_db"}'::jsonb
          FROM _mondo m, _conto c
        RETURNING id
    )
    SELECT id AS legame_id FROM ins
    """,
)


class CreateEnteIncassoDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: esegue `azione(cur, mondo)` nel mondo costruito, in una
    #        transazione SEMPRE annullata.
    def _nel_mondo(self, azione) -> None:
        sfx = uuid4().hex[:10].upper()
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    esegui_fixture(cur, _FIXTURE, {"sfx": sfx})
                    cur.execute(
                        "SELECT b.bank_branch_id, l.legame_id, m.emittente_soggetto_ruolo_id,"
                        "       (SELECT c.id FROM pagamenti.centri_riscossione c"
                        "         WHERE c.codice_interno = 'BANCA') AS centro_id"
                        "  FROM _banca b, _legame l, _mondo m"
                    )
                    mondo = row_to_dict(cur)
                    assert mondo is not None
                    mondo["sfx"] = sfx
                    azione(cur, mondo)
            finally:
                transaction.set_rollback(True)

    # Scopo: il payload di un canale BANCA sul conto del mondo.
    @staticmethod
    def _payload(m: dict, **altro) -> dict:
        return {
            "codice": f"  BEINC-{m['sfx']}  ",
            "descrizione": " Canale create BE ",
            "tipo": "BANCA",
            "centro_riscossione_id": m["centro_id"],
            "soggetto_ruolo_conto_bancario_id": m["legame_id"],
            **altro,
        }

    # Scopo: il rifiuto di `gesto` come arriva all'API (codice e campi), in un
    #        savepoint: la transazione del test resta viva.
    def _rifiuto(self, gesto):
        try:
            with transaction.atomic():
                gesto()
        except Exception as exc:  # la strada e' cio' che si prova
            return ErrorTranslator.to_api_error(exc)
        self.fail("il gesto doveva essere rifiutato")

    def test_il_canale_nasce_coi_valori_scritti(self):
        def _prova(cur, m):
            ente = enti_incasso_service.crea_ente_incasso(self._payload(
                m, formato_flusso=None, regole_match=_REGOLE, meta=_META,
            ))["ente_incasso"]

            cur.execute(
                "SELECT codice, descrizione, tipo, attivo, obsoleto_dal, formato_flusso,"
                "       emittente_soggetto_ruolo_id, jsonb_typeof(regole_match) AS regole_tipo,"
                "       jsonb_typeof(meta) AS meta_tipo"
                "  FROM pagamenti.enti_incasso WHERE id = %s",
                [ente["id"]],
            )
            r = row_to_dict(cur)
            self.assertIsNotNone(r, "il canale creato non si rilegge (RLS?)")
            assert r is not None
            self.assertEqual(r["codice"], f"BEINC-{m['sfx']}")
            self.assertEqual(r["descrizione"], "Canale create BE")
            self.assertEqual(r["tipo"], "BANCA")
            self.assertIs(r["attivo"], True)  # omesso -> DEFAULT
            self.assertIsNone(r["obsoleto_dal"])
            self.assertIsNone(r["formato_flusso"])
            # L'azienda l'ha scritta il DB, dal conto.
            self.assertEqual(r["emittente_soggetto_ruolo_id"], m["emittente_soggetto_ruolo_id"])
            # Salvati come OGGETTO, non come stringa JSON.
            self.assertEqual(r["regole_tipo"], "object")
            self.assertEqual(r["meta_tipo"], "object")

            # La rilettura che il service restituisce: la filiale e' del conto,
            # e il canale mai usato si corregge e si ritira.
            self.assertEqual(ente["bank_branch_id"], m["bank_branch_id"])
            self.assertTrue(ente["bank_branch_nome"])
            self.assertTrue(ente["emittente_codice"])
            self.assertEqual(
                (ente["ritirato"], ente["identita_ferma"], ente["can_ritira"], ente["can_ritira_reason_key"]),
                (False, False, True, None),
            )
            self.assertIsNone(ente["can_ritira_dettaglio"])
            self.assertIsInstance(ente["regole_match"], dict)
            self.assertEqual(ente["regole_match"], _REGOLE)
            self.assertIsInstance(ente["meta"], dict)
            self.assertEqual(ente["meta"], _META)

        self._nel_mondo(_prova)

    # Scopo: le chiavi del contratto del backend sono quelle del DB, per gesto:
    #        se divergono ogni scrittura e' un 500 (`campi_per_presenza`).
    def test_le_chiavi_lette_sono_quelle_ammesse_dal_db(self):
        repo = PagamentiRepository()
        self.assertEqual(
            repo.colonne_ammesse_ente_incasso("crea"), enti_incasso_service.CREATE_KEYS_ENTE_INCASSO,
        )
        self.assertEqual(
            repo.colonne_ammesse_ente_incasso("modifica"), enti_incasso_service.UPDATE_KEYS_ENTE_INCASSO,
        )

    def test_il_codice_doppio_nella_stessa_azienda(self):
        def _prova(_cur, m):
            enti_incasso_service.crea_ente_incasso(self._payload(m))
            api = self._rifiuto(lambda: enti_incasso_service.crea_ente_incasso(self._payload(m)))
            self.assertIn("azienda", api.message)
            self.assertIn("codice", api.fields or ())

        self._nel_mondo(_prova)

    # Scopo: il centro interno lo rifiuta il DB, e la tendina del drawer non lo
    #        propone: la colonna `interno` del lookup dice la stessa cosa.
    def test_il_centro_interno_e_rifiutato_e_il_lookup_lo_dice(self):
        def _prova(_cur, m):
            centri, _ = DbopsRepository().list_lookup_codici(rel="pagamenti.centri_riscossione")
            interni = [c["id"] for c in centri if c["interno"]]
            self.assertTrue(interni, "nessun centro interno a catalogo")
            self.assertNotIn(m["centro_id"], interni)
            api = self._rifiuto(lambda: enti_incasso_service.crea_ente_incasso(
                self._payload(m, centro_riscossione_id=interni[0]),
            ))
            self.assertEqual(api.code, "E_ENTE_INCASSO_CENTRO_INTERNO")
            self.assertIn("centro_riscossione_id", api.fields or ())

        self._nel_mondo(_prova)

    def test_con_una_distinta_identita_ferma_e_ritiro(self):
        from apps.core.services.fuso_aziendale import oggi_aziendale

        def _prova(cur, m):
            oggi = oggi_aziendale()
            ente_id = enti_incasso_service.crea_ente_incasso(self._payload(m))["ente_incasso"]["id"]
            repo = PagamentiRepository()
            contabile_id = repo.apri_distinta(
                centro_riscossione_id=m["centro_id"], data_contabile=oggi, ente_incasso_id=ente_id,
            )

            def modifica(**campi):
                return enti_incasso_service.aggiorna_ente_incasso(ente_id, campi)["ente_incasso"]

            ente = enti_incasso_service.get_ente_incasso(ente_id)["ente_incasso"]
            self.assertIs(ente["identita_ferma"], True)
            self.assertIs(ente["can_ritira"], False)
            self.assertEqual(
                ente["can_ritira_reason_key"], "pagamenti.canali.ritiro.blocco.con_distinte_aperte",
            )
            self.assertEqual(ente["can_ritira_dettaglio"]["distinte"], 1)

            for campi, codice, campo in (
                ({"tipo": "ALTRO"}, "E_ENTE_INCASSO_IDENTITA_IMMUTABILE", "tipo"),
                ({"attivo": False}, "E_ATTIVO_BLOCK_SI_RITIRA", "obsoleto_dal"),
                ({"obsoleto_dal": oggi.isoformat()},
                 "E_ENTE_INCASSO_RITIRO_CON_DISTINTE_APERTE", "obsoleto_dal"),
            ):
                with self.subTest(campi=campi):
                    api = self._rifiuto(lambda campi=campi: modifica(**campi))
                    self.assertEqual(api.code, codice)
                    self.assertIn(campo, api.fields or ())

            repo.cambia_stato_distinta(contabile_id, "ANNULLATA")
            ente = modifica(obsoleto_dal=oggi.isoformat())
            self.assertIs(ente["ritirato"], True)
            self.assertIs(ente["attivo"], True)  # ritirato non e' spento

            def in_elenco(ritirato):
                righe = enti_incasso_service.list_enti_incasso(
                    attivo=True, ritirato=ritirato, limit=200,
                )["results"]
                return ente_id in [r["id"] for r in righe]

            self.assertEqual((in_elenco(False), in_elenco(True), in_elenco(None)), (False, True, True))
            self.assertIs(modifica(obsoleto_dal=None)["ritirato"], False)

        self._nel_mondo(_prova)

    # Scopo: emittente e conto del mondo (`_mondo`, `_conto`).
    @staticmethod
    def _emittente_e_conto(cur) -> tuple[int, int]:
        cur.execute("SELECT m.emittente_soggetto_ruolo_id, c.conto_id FROM _mondo m, _conto c")
        sr, conto = cur.fetchone()
        return int(sr), int(conto)

    def _agganciabili(self, sr: int) -> list[int]:
        return [r["soggetto_ruolo_conto_bancario_id"]
                for r in PagamentiRepository().list_conti_incasso(sr)]

    def test_il_conto_ritirato_non_si_propone_ne_si_aggancia(self):
        from apps.anagrafiche.services.conti_bancari_service import ContiBancariService
        from apps.core.services.fuso_aziendale import oggi_aziendale

        def _prova(cur, m):
            sr, conto = self._emittente_e_conto(cur)
            self.assertIn(m["legame_id"], self._agganciabili(sr))
            ContiBancariService().update_conto_bancario(
                conto, {"obsoleto_dal": oggi_aziendale().isoformat()},
            )
            self.assertNotIn(m["legame_id"], self._agganciabili(sr))
            try:
                with transaction.atomic():
                    enti_incasso_service.crea_ente_incasso({
                        "codice": f"BEINC-{m['sfx']}", "descrizione": "Canale su conto ritirato",
                        "tipo": "BANCA", "centro_riscossione_id": m["centro_id"],
                        "soggetto_ruolo_conto_bancario_id": m["legame_id"],
                    })
            except Exception as exc:  # la strada e' cio' che si prova
                api = ErrorTranslator.to_api_error(exc)
            else:
                self.fail("il canale sul conto ritirato doveva essere rifiutato")
            self.assertEqual(api.code, "E_CATALOGO_OBSOLETO_NUOVA_ISTANZA")
            self.assertIn("soggetto_ruolo_conto_bancario_id", api.fields or ())

        self._nel_mondo(_prova)

    def test_il_ritiro_programmato_resta_agganciabile(self):
        from datetime import timedelta

        from apps.anagrafiche.services.conti_bancari_service import ContiBancariService
        from apps.core.services.fuso_aziendale import oggi_aziendale

        def _prova(cur, m):
            sr, conto = self._emittente_e_conto(cur)
            domani = oggi_aziendale() + timedelta(days=1)
            ContiBancariService().update_conto_bancario(conto, {"obsoleto_dal": domani.isoformat()})
            self.assertIn(m["legame_id"], self._agganciabili(sr))

        self._nel_mondo(_prova)

    # Scopo: un secondo conto con il suo legame d'incasso sullo stesso ruolo
    #        emittente; restituisce (conto_id, legame_id).
    @staticmethod
    def _secondo_conto(cur, sfx: str) -> tuple[int, int]:
        cur.execute(
            """
            WITH c AS (
                INSERT INTO anagrafiche.conti_bancari (iban, bank_branch_id, attivo, meta)
                SELECT dbops.fn_pgtap_iban(b.bank_branch_id, 'bis ' || %s),
                       b.bank_branch_id, true,
                       '{"test_scope": "be_create_ente_incasso_db"}'::jsonb
                  FROM _banca b
                RETURNING id
            ), l AS (
                INSERT INTO anagrafiche.soggetti_ruoli_conti_bancari
                    (soggetto_ruolo_id, conto_bancario_id, uso, predefinito, meta)
                SELECT m.emittente_soggetto_ruolo_id, c.id, 'INCASSO', false,
                       '{"test_scope": "be_create_ente_incasso_db"}'::jsonb
                  FROM _mondo m, c
                RETURNING id, conto_bancario_id
            )
            SELECT conto_bancario_id, id FROM l
            """,
            [sfx],
        )
        conto, legame = cur.fetchone()
        return int(conto), int(legame)

    def test_spostare_il_canale_sul_conto_ritirato_e_rifiutato(self):
        from apps.anagrafiche.services.conti_bancari_service import ContiBancariService
        from apps.core.services.fuso_aziendale import oggi_aziendale

        def _prova(cur, m):
            _sr, conto_a = self._emittente_e_conto(cur)
            conto_b, legame_b = self._secondo_conto(cur, m["sfx"])
            ente = enti_incasso_service.crea_ente_incasso({
                "codice": f"BEINC-{m['sfx']}", "descrizione": "Canale da spostare",
                "tipo": "BANCA", "centro_riscossione_id": m["centro_id"],
                "soggetto_ruolo_conto_bancario_id": m["legame_id"],
            })["ente_incasso"]
            oggi = oggi_aziendale().isoformat()
            ContiBancariService().update_conto_bancario(conto_b, {"obsoleto_dal": oggi})
            try:
                with transaction.atomic():
                    enti_incasso_service.aggiorna_ente_incasso(
                        ente["id"], {"soggetto_ruolo_conto_bancario_id": legame_b},
                    )
            except Exception as exc:  # la strada e' cio' che si prova
                api = ErrorTranslator.to_api_error(exc)
            else:
                self.fail("spostare il canale sul conto ritirato doveva essere rifiutato")
            self.assertEqual(api.code, "E_CATALOGO_OBSOLETO_NUOVA_ISTANZA")
            self.assertIn("soggetto_ruolo_conto_bancario_id", api.fields or ())
            # La storia passa: ritirato anche il conto su cui il canale sta, il
            # canale si modifica ancora.
            ContiBancariService().update_conto_bancario(conto_a, {"obsoleto_dal": oggi})
            aggiornato = enti_incasso_service.aggiorna_ente_incasso(
                ente["id"], {"descrizione": "Canale sul conto ritirato"},
            )["ente_incasso"]
            self.assertEqual(aggiornato["descrizione"], "Canale sul conto ritirato")

        self._nel_mondo(_prova)
