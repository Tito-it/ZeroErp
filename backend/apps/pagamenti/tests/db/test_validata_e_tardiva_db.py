# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Presidi sul DATABASE PROVVISTO per il seguito del terzo collaudo
#        in-app (D20, brief-db-validata-e-registrazione-tardiva §5): la terna
#        del verbo «valida» e le righe per stato nel dettaglio, i fatti della
#        testata nella coda, le scartate fuori di default e contate, e — dal
#        giro 2b della revisione pagamenti — la REGISTRAZIONE che chiude
#        sempre, il RIPENSAMENTO e la CHIUSURA DELLO SCARTO provati PER
#        INTERO — service → verbo → guard → ricevuta — contro il database vero.
#        ⛔ La registrazione TARDIVA e' uscita col giro 2b: il nome del file
#        e' rimasto.
# Note: ⚠️ I mock non vedono l'SQL: un nome di colonna sbagliato nella
#       LATERAL della check o un parametro rinominato su un verbo e' un 500
#       sul primo «Ripensa», non un test rosso. Qui si parla col
#       database vero, in transazione ANNULLATA e col contesto dell'operatore
#       dell'azienda COSTRUITA dalla fixture (regola zero: il mondo si
#       costruisce, non si cerca — la stessa forma del pgTAP della madre).
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  DettaglioTests.test_con_righe_da_lavorare_la_terna_dice_perche_e_il_guard_rifiuta_uguale
2)  DettaglioTests.test_senza_righe_da_lavorare_si_puo_validare
3)  DettaglioTests.test_le_scartate_stanno_in_quadratura_e_nelle_righe_per_stato
4)  DettaglioTests.test_il_catalogo_marca_registrabile_lo_stato_in_cui_si_entra_validando
5)  CodaTests.test_la_coda_porta_i_fatti_della_testata
6)  ScartateTests.test_le_scartate_sono_fuori_di_default_e_contate
7)  RegistrazioneTests.test_l_anteprima_dichiara_cio_che_il_verbo_registra
8)  RegistrazioneTests.test_una_dichiarazione_superata_e_un_rifiuto_409
9)  RegistrazioneTests.test_sotto_una_registrata_le_righe_non_si_toccano
9a) RipensamentoTests.test_il_ripensamento_per_intero
9a-bis) RipensamentoTests.test_si_forza_la_sola_destinazione_senza_spazio
9b) RipensamentoTests.test_la_superficie_delle_azioni
9b-bis) RipensamentoTests.test_una_riga_assente_dalla_superficie_esce_spenta
9c) RipensamentoTests.test_lo_scarto_si_chiude_una_volta
9d) TestataTests.test_la_modifica_della_testata_passa_dal_verbo
9e) IncassiDaRisolvereTests.test_dopo_la_registrazione_restano_la_sospesa_e_la_scartata
9f) IncassiDaRisolvereTests.test_il_filtro_e_la_ricerca
9g) IncassiDaRisolvereTests.test_la_scartata_chiusa_e_la_sospesa_ripensata_escono
10) AnnullataTests.test_le_righe_di_un_annullata_escono_dalla_coda
11) AnnullataTests.test_nel_drawer_restano_e_si_leggono_soltanto
12) AnnullataTests.test_una_distinta_non_manuale_non_si_annulla
"""

from __future__ import annotations

import unittest
from decimal import Decimal

from django.db import connection, transaction

from apps.core.services.error_manager import ServiceError
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.tests.db_e2e import ContestoSu, apri_contesto_operatore, esegui_fixture, richiedi_db_provvisto
from apps.pagamenti.db import pagamenti_repository as repo_mod
from apps.pagamenti.db.pagamenti_repository import PagamentiRepository
from apps.pagamenti.services import pagamenti_service

_COLONNE_TESTATA_CODA = (
    "contabile_stato_codice_interno",
    "contabile_is_final",
    "contabile_registrata",
)

# Il MONDO: un'azienda col suo operatore, e il contesto aperto su di lui —
# PRIMA che nasca il cliente, perche' il guard del billing account lo pretende.
_FIXTURE_MONDO: tuple[str | ContestoSu, ...] = (
    """
    CREATE TEMP TABLE _mondo AS
    SELECT m.* FROM dbops.fn_pgtap_crea_emittente_operatore() m
    """,
    ContestoSu("_mondo"),
    # Registrare, ripensare e chiudere lo scarto chiedono l'azione
    # dell'endpoint, `registra_distinta`: il test la da' al suo operatore,
    # come la darebbe il pannello dei permessi.
    """
    SELECT dbops.fn_pgtap_concedi_azione((SELECT auth_user_id FROM _mondo), 'registra_distinta')
    """,
    """
    CREATE TEMP TABLE _cli_vt AS
    SELECT c.* FROM dbops.fn_pgtap_crea_cliente_ba('validata e tardiva') c
    """,
    # Una fattura F con DUE rate: R1 da 100 (la riga abbinata la riempie), R2
    # da 200 (lo spazio dove il ripensamento porta la sospesa).
    """
    CREATE TEMP TABLE _fat_vt AS
    WITH ins AS (
        INSERT INTO vendite.fatture
            (registro_id, emittente_soggetto_ruolo_id, billing_account_id, meta)
        SELECT script.fn_pgtap_registro_fattura(m.soggetto_ruolo_id), m.soggetto_ruolo_id,
               c.billing_account_id, '{"test_scope": "be_validata_tardiva"}'::jsonb
          FROM _mondo m, _cli_vt c
        RETURNING id
    )
    SELECT id AS fattura_id FROM ins
    """,
    """
    CREATE TEMP TABLE _rate_vt AS
    WITH ins AS (
        INSERT INTO vendite.fatture_scadenze (fattura_id, numero_rata, data_scadenza, importo, meta)
        SELECT f.fattura_id, v.n, script.fn_data_operativa() + v.n, v.importo,
               jsonb_build_object('rata', v.et)
          FROM _fat_vt f, (VALUES (1, 100.00, 'R1'), (2, 200.00, 'R2')) AS v(n, importo, et)
        RETURNING id, meta ->> 'rata' AS etichetta
    )
    SELECT * FROM ins
    """,
    # ⭐ La distinta MANUALE in bozza si apre dal VERBO dell'operatore
    #    (R-G2a-6): e' la stessa porta del service, non una scrittura di lato.
    """
    CREATE TEMP TABLE _dist_vt AS
    SELECT pagamenti.fn_apri_distinta(
        p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                     WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
                                     ORDER BY c.id LIMIT 1),
        p_data_contabile        => script.fn_data_operativa(),
        p_data_registrazione    => script.fn_data_operativa()
    ) AS contabile_id
    """,
)

# Le righe: A ABBINATA 100 su R1, S1 SOSPESA 60, K SCARTATA 5 — e, a
# richiesta, D DA_ABBINARE 30 (la riga che nessuno ha guardato).
_RIGA_SQL = """
    SELECT (dbops.fn_pgtap_crea_riga_contabile(jsonb_build_object(
               'contabile_id',     d.contabile_id,
               'riferimento_ente', 'BE_VT_' || %(et)s,
               'data_pagamento',   script.fn_data_operativa(),
               'importo',          %(importo)s::numeric,
               'stato_id',         (SELECT s.id FROM pagamenti.vendite_contabili_righe_stati s
                                     WHERE s.codice_interno = %(stato)s ORDER BY s.id LIMIT 1),
               'motivo_sospeso',   CASE WHEN %(stato)s = 'SOSPESA' THEN 'da capire di chi e''' END,
               'meta',             jsonb_build_object('et', %(et)s))
           || CASE WHEN %(et)s = 'A' THEN jsonb_build_object(
                  'fattura_id',         (SELECT fattura_id FROM _fat_vt),
                  'billing_account_id', (SELECT billing_account_id FROM _cli_vt),
                  'scadenza_id',        (SELECT id FROM _rate_vt WHERE etichetta = 'R1'))
              ELSE '{}'::jsonb END) ->> 'id')::bigint
      FROM _dist_vt d
"""
_RIGHE_BASE = (
    ("A", Decimal("100.00"), "ABBINATA"),
    ("S1", Decimal("60.00"), "SOSPESA"),
    ("K", Decimal("5.00"), "SCARTATA"),
)
_RIGA_DA_LAVORARE = ("D", Decimal("30.00"), "DA_ABBINARE")


# Scopo: monta il mondo e le righe; consegna `{contabile_id, fattura_id,
#        r1, r2, righe: {et: id}}`.
def _monta(cur, *, con_riga_da_lavorare: bool) -> dict:
    esegui_fixture(cur, _FIXTURE_MONDO)
    righe: dict[str, int] = {}
    elenco = _RIGHE_BASE + ((_RIGA_DA_LAVORARE,) if con_riga_da_lavorare else ())
    for et, importo, stato in elenco:
        cur.execute(_RIGA_SQL, {"et": et, "importo": importo, "stato": stato})
        row = cur.fetchone()
        assert row is not None
        righe[et] = int(row[0])
    cur.execute("SELECT contabile_id FROM _dist_vt")
    contabile_id = int(cur.fetchone()[0])  # type: ignore[index]
    cur.execute("SELECT fattura_id FROM _fat_vt")
    fattura_id = int(cur.fetchone()[0])  # type: ignore[index]
    cur.execute("SELECT etichetta, id FROM _rate_vt")
    rate = {et: int(rid) for et, rid in cur.fetchall()}
    return {
        "contabile_id": contabile_id, "fattura_id": fattura_id,
        "r1": rate["R1"], "r2": rate["R2"], "righe": righe,
    }


class _DbTestCase(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    # Scopo: esegue `azione(cursor)` col contesto operatore, in una transazione
    #        che viene SEMPRE annullata.
    def _con_operatore(self, azione):
        with transaction.atomic():
            try:
                with connection.cursor() as cur:
                    apri_contesto_operatore(cur)
                    return azione(cur)
            finally:
                transaction.set_rollback(True)

    # Scopo: i nomi delle colonne che una SELECT proietta, a zero righe.
    def _colonne(self, sql: str, params: list) -> set[str]:
        def _leggi(cur):
            cur.execute(sql, params)
            return {c[0] for c in cur.description}
        return self._con_operatore(_leggi)


class DettaglioTests(_DbTestCase):
    # Scopo: 🔴 IL CUORE DI §12.5: con una riga che nessuno ha guardato il
    #        dettaglio dice `can_validare = false` col motivo, e il guard di
    #        validazione rifiuta con il CODICE di quello stesso motivo. Tooltip
    #        e 409 non «coincidono»: vengono dalla stessa check.
    def test_con_righe_da_lavorare_la_terna_dice_perche_e_il_guard_rifiuta_uguale(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=True)
            d = pagamenti_service.get_distinta(m["contabile_id"])["distinta"]
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.cambia_stato_distinta(
                    m["contabile_id"], {"nuovo_stato": "VALIDATA"}
                )
            return d, ctx.exception.code
        d, codice = self._con_operatore(_prova)
        self.assertIs(d["can_validare"], False)
        self.assertEqual(d["validazione_blocco_reason"], "RIGHE_NON_LAVORATE")
        self.assertEqual(
            d["validazione_blocco_reason_key"],
            "pagamenti.distinte.validazione_reason.righe_non_lavorate",
        )
        # Il dettaglio e' DECODIFICATO (non una stringa jsonb) e porta i nomi
        # dei parametri della frase i18n.
        self.assertIsInstance(d["validazione_blocco_dettaglio"], dict)
        self.assertEqual(d["validazione_blocco_dettaglio"]["quante"], 1)
        self.assertEqual(codice, "E_CONTABILE_VALIDAZIONE_RIGHE_NON_LAVORATE")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 409)
        # In BOZZA non si registra: lo dice il catalogo, non il nome.
        self.assertIs(d["stato_is_registrabile"], False)

    # Scopo: con sole ABBINATA/SOSPESA/SCARTATA la distinta si puo' validare —
    #        la terna e' vuota e il flag e' vero (D20-a: sospese e scartate
    #        sono state guardate).
    def test_senza_righe_da_lavorare_si_puo_validare(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            d = pagamenti_service.get_distinta(m["contabile_id"])["distinta"]
            esito = pagamenti_service.cambia_stato_distinta(
                m["contabile_id"], {"nuovo_stato": "VALIDATA"}
            )["distinta"]
            return d, esito
        prima, dopo = self._con_operatore(_prova)
        self.assertIs(prima["can_validare"], True)
        self.assertIsNone(prima["validazione_blocco_reason"])
        self.assertIsNone(prima["validazione_blocco_reason_key"])
        self.assertIsNone(prima["validazione_blocco_dettaglio"])
        self.assertEqual(dopo["stato_codice"], "VALIDATA")
        # Da VALIDATA si registra: la bandiera del catalogo lo dice.
        self.assertIs(dopo["stato_is_registrabile"], True)

    # Scopo: ⭐ D20-c — le righe per stato sono l'array ORDINATO dal catalogo,
    #        decodificato, e la quadratura porta «di cui non nostre».
    def test_le_scartate_stanno_in_quadratura_e_nelle_righe_per_stato(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=True)
            return pagamenti_service.get_distinta(m["contabile_id"])["distinta"]
        d = self._con_operatore(_prova)
        per_stato = {r["stato_codice_interno"]: r for r in d["righe_per_stato"]}
        self.assertEqual(
            set(per_stato), {"ABBINATA", "SOSPESA", "SCARTATA", "DA_ABBINARE"}
        )
        self.assertEqual(per_stato["SCARTATA"]["righe"], 1)
        self.assertEqual(Decimal(str(per_stato["SCARTATA"]["importo"])), Decimal("5.00"))
        self.assertEqual(d["righe_scartate"], 1)
        self.assertEqual(d["totale_scartate"], Decimal("5.00"))
        # Il totale delle righe le conta TUTTE, scartata compresa (D12-e).
        self.assertEqual(Decimal(str(d["totale_righe"])), Decimal("195.00"))

    # Scopo: il CONTRATTO del catalogo (D20-d, seed): `is_registrabile` marca
    #        il solo stato in cui si entra validando. E' il flag con cui il
    #        frontend riconosce «Porta a VALIDATA» senza un letterale.
    def test_il_catalogo_marca_registrabile_lo_stato_in_cui_si_entra_validando(self):
        stati = self._con_operatore(lambda _c: PagamentiRepository().list_stati_distinta())
        registrabili = {s["codice_interno"] for s in stati if s["is_registrabile"]}
        self.assertEqual(registrabili, {"VALIDATA"})


class CodaTests(_DbTestCase):
    # Scopo: BE-4 — la riga della coda porta stato, finalita' e «registrata»
    #        della sua distinta: e' da qui che il frontend sa se la riga si
    #        lavora ancora o e' gia' registrata.
    def test_la_coda_porta_i_fatti_della_testata(self):
        colonne = self._colonne(f"{repo_mod._RIGA_CODA_SELECT} WHERE r.id = %s", [-1])
        for nome in _COLONNE_TESTATA_CODA:
            self.assertIn(nome, colonne)


class ScartateTests(_DbTestCase):
    # Scopo: BE-2 — di default la scartata NON e' nella lista e la risposta
    #        dice che ne nasconde una; con l'interruttore acceso c'e', e il
    #        conteggio e' zero. Il perimetro del conteggio e' quello della
    #        lista: contro il database, non contro un mock.
    def test_le_scartate_sono_fuori_di_default_e_contate(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            nascoste = pagamenti_service.list_righe(m["contabile_id"], limit=50)
            mostrate = pagamenti_service.list_righe(m["contabile_id"], limit=50, scartate=True)
            return m["righe"]["K"], nascoste, mostrate
        k_id, nascoste, mostrate = self._con_operatore(_prova)
        self.assertNotIn(k_id, {r["id"] for r in nascoste["results"]})
        self.assertEqual(nascoste["count"], 2)
        self.assertEqual(nascoste["scartate_count"], 1)
        self.assertIn(k_id, {r["id"] for r in mostrate["results"]})
        self.assertEqual(mostrate["count"], 3)
        self.assertEqual(mostrate["scartate_count"], 0)


# Scopo: valida la distinta e la registra con la dichiarazione che
#        l'anteprima ha appena mostrato. Consegna `(anteprima, ricevuta)`.
def _valida_e_registra(contabile_id: int) -> tuple[dict, dict]:
    pagamenti_service.cambia_stato_distinta(contabile_id, {"nuovo_stato": "VALIDATA"})
    anteprima = pagamenti_service.anteprima_registrazione(contabile_id)
    dichiarazione = {
        campo: anteprima[campo]
        for campo in ("righe_abbinate", "totale_abbinate", "righe_sospese", "totale_sospese")
    }
    return anteprima, dict(pagamenti_service.registra_distinta(contabile_id, dichiarazione))


# Scopo: lo stato di una riga, dal catalogo.
def _stato_riga(cur, riga_id: int) -> str:
    cur.execute(
        "SELECT rs.codice_interno FROM pagamenti.vendite_contabili_righe r "
        "JOIN pagamenti.vendite_contabili_righe_stati rs ON rs.id = r.stato_id "
        "WHERE r.id = %s",
        [riga_id],
    )
    return cur.fetchone()[0]  # type: ignore[index]


class RegistrazioneTests(_DbTestCase):
    # Scopo: ⭐ R-G2b-1 PER INTERO: la dichiarazione dell'anteprima e' quella
    #        che il verbo verifica — se le due letture divergessero, la
    #        registrazione verrebbe rifiutata su numeri che l'operatore ha
    #        visto. E la registrazione CHIUDE SEMPRE: l'abbinata e' POSTATA,
    #        la sospesa diventa DA_ATTRIBUIRE, la scartata resta.
    def test_l_anteprima_dichiara_cio_che_il_verbo_registra(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            anteprima, ricevuta = _valida_e_registra(m["contabile_id"])
            dopo = pagamenti_service.get_distinta(m["contabile_id"])["distinta"]
            stati = {et: _stato_riga(cur, rid) for et, rid in m["righe"].items()}
            return m, anteprima, ricevuta, dopo, stati
        m, anteprima, ricevuta, dopo, stati = self._con_operatore(_prova)
        self.assertEqual(
            (anteprima["righe_abbinate"], Decimal(str(anteprima["totale_abbinate"]))),
            (1, Decimal("100.00")),
        )
        self.assertEqual(
            (anteprima["righe_sospese"], Decimal(str(anteprima["totale_sospese"]))),
            (1, Decimal("60.00")),
        )
        self.assertEqual([r["id"] for r in anteprima["righe_senza_movimento"]], [m["righe"]["K"]])
        self.assertEqual(ricevuta["esito"], "POSTATA")
        self.assertEqual(
            (ricevuta["righe_postate"], ricevuta["righe_da_attribuire"], ricevuta["righe_scartate"]),
            (1, 1, 1),
        )
        self.assertEqual(dopo["stato_codice"], "CHIUSA")
        self.assertIsNotNone(dopo["data_conferma"])
        self.assertIs(dopo["stato_is_registrata"], True)
        self.assertIs(dopo["stato_righe_lavorabili"], False)
        self.assertEqual(stati, {"A": "POSTATA", "S1": "DA_ATTRIBUIRE", "K": "SCARTATA"})
        # Su una CHIUSA il verbo «valida» non si propone: la terna e' azzerata.
        self.assertIsNone(dopo["can_validare"])

    # Scopo: ⛔ Una dichiarazione che non corrisponde piu' e' un RIFIUTO 409
    #        prima di scrivere: la distinta resta VALIDATA.
    def test_una_dichiarazione_superata_e_un_rifiuto_409(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            cid = m["contabile_id"]
            pagamenti_service.cambia_stato_distinta(cid, {"nuovo_stato": "VALIDATA"})
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.registra_distinta(cid, {
                    "righe_abbinate": 1, "totale_abbinate": "100.00",
                    "righe_sospese": 0, "totale_sospese": "0",
                })
            return ctx.exception.code, pagamenti_service.get_distinta(cid)["distinta"]
        codice, distinta = self._con_operatore(_prova)
        self.assertEqual(codice, "E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 409)
        self.assertEqual(distinta["stato_codice"], "VALIDATA")

    # Scopo: R-G2b-7 — sotto una registrata le righe non si toccano: un cambio
    #        di stato e' un 409 col codice proprio, e la riga resta com'e'.
    def test_sotto_una_registrata_le_righe_non_si_toccano(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            _valida_e_registra(m["contabile_id"])
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.cambia_stato_riga(m["righe"]["K"], {"nuovo_stato": "SOSPESA"})
            return ctx.exception.code, _stato_riga(cur, m["righe"]["K"])
        codice, stato = self._con_operatore(_prova)
        self.assertEqual(codice, "E_RIGA_CONTABILE_DISTINTA_REGISTRATA")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 409)
        self.assertEqual(stato, "SCARTATA")


class RipensamentoTests(_DbTestCase):
    # Scopo: ⭐ R-G2b-4 PER INTERO dal backend: la sospesa, diventata incasso
    #        da attribuire, si ripensa verso la rata R2. Nasce una distinta
    #        NUOVA, gia' registrata; la distinta di partenza non cambia.
    def test_il_ripensamento_per_intero(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            cid = m["contabile_id"]
            _valida_e_registra(cid)
            prima = pagamenti_service.get_distinta(cid)["distinta"]
            esito = pagamenti_service.ripensa_righe(cid, {
                "ripensamenti": [{
                    "contabile_riga_id": m["righe"]["S1"],
                    "destinazioni": [{
                        "tipo": "FATTURA", "importo": "60.00",
                        "fattura_id": m["fattura_id"], "scadenza_id": m["r2"],
                    }],
                }],
                "motivo": "trovato il cliente",
            })
            dopo = pagamenti_service.get_distinta(cid)["distinta"]
            return m, prima, esito, dopo
        m, prima, esito, dopo = self._con_operatore(_prova)
        ricevuta, nuova = esito["esito"], esito["distinta"]
        self.assertEqual(ricevuta["righe_ripensate"], 1)
        self.assertNotEqual(nuova["id"], m["contabile_id"])
        self.assertEqual(nuova["stato_codice"], "CHIUSA")
        # Storno + destinazione: due righe, due movimenti.
        self.assertEqual(ricevuta["righe_create"], 2)
        self.assertEqual(ricevuta["movimenti_creati"], 2)
        # La distinta di partenza non e' cambiata.
        self.assertEqual(dopo["data_conferma"], prima["data_conferma"])
        self.assertEqual(dopo["totale_righe"], prima["totale_righe"])

    # Scopo: ⭐ R-V-2 PER INTERO: 20 sulla rata libera R2 e 40 sulla rata piena
    #        R1. Il verbo rifiuta (409), la lettura nomina la SOLA seconda
    #        destinazione, e forzando quella il verbo passa: la forzatura
    #        resta scritta su lei e non sull'altra.
    def test_si_forza_la_sola_destinazione_senza_spazio(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            cid = m["contabile_id"]
            _valida_e_registra(cid)
            def elenco(**seconda):
                fattura = {"tipo": "FATTURA", "fattura_id": m["fattura_id"]}
                return [{
                    "contabile_riga_id": m["righe"]["S1"],
                    "destinazioni": [
                        {**fattura, "importo": "20.00", "scadenza_id": m["r2"]},
                        {**fattura, "importo": "40.00", "scadenza_id": m["r1"], **seconda},
                    ],
                }]
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.ripensa_righe(cid, {"ripensamenti": elenco(), "motivo": "x"})
            senza_spazio = pagamenti_service.list_ripensamento_fuori_capienza(
                cid, {"ripensamenti": elenco()}
            )
            forzato = elenco(forzata=True, motivo_forzatura="pagata due volte")
            dopo = pagamenti_service.list_ripensamento_fuori_capienza(
                cid, {"ripensamenti": forzato}
            )
            esito = pagamenti_service.ripensa_righe(cid, {"ripensamenti": forzato, "motivo": "x"})
            cur.execute(
                "SELECT scadenza_id, forzata FROM pagamenti.vendite_contabili_righe "
                "WHERE contabile_id = %s AND scadenza_id IS NOT NULL",
                [esito["distinta"]["id"]],
            )
            return m, ctx.exception.code, senza_spazio, dopo, dict(cur.fetchall())
        m, codice, senza_spazio, dopo, forzate = self._con_operatore(_prova)
        self.assertEqual(codice, "E_RIGA_CONTABILE_CAPIENZA_SUPERATA")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).ui_action, "confirm_and_retry")
        self.assertEqual(senza_spazio["count"], 1)
        riga = senza_spazio["results"][0]
        self.assertEqual(
            (riga["contabile_riga_id"], riga["posizione"], riga["scadenza_id"]),
            (m["righe"]["S1"], 2, m["r1"]),
        )
        self.assertEqual((riga["residuo"], riga["importo"]), (Decimal("0.00"), Decimal("40.00")))
        # L'importo della RATA, non cio' che si voleva imputare: il frontend ci
        # legge il verso del residuo (R-G5-7).
        self.assertEqual(riga["importo_rata"], Decimal("100.00"))
        self.assertEqual(dopo["count"], 0)
        self.assertEqual(forzate, {m["r2"]: False, m["r1"]: True})

    # Scopo: R-G2b-12 — la superficie delle azioni arriva sulla riga: prima
    #        della registrazione «ripensa» e' spento col motivo, dopo e' acceso
    #        sulla postata; una riga ripensata non si ripensa due volte; lo
    #        scarto si chiude sulla sola scartata.
    def test_la_superficie_delle_azioni(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            cid = m["contabile_id"]
            def per_id():
                righe = pagamenti_service.list_righe(cid, limit=50, scartate=True)["results"]
                return {r["id"]: r for r in righe}
            prima = per_id()
            with transaction.atomic():
                pagamenti_service.cambia_stato_distinta(cid, {"nuovo_stato": "VALIDATA"})
                validata = per_id()
                pagamenti_service.cambia_stato_distinta(cid, {"nuovo_stato": "BOZZA"})
            _valida_e_registra(cid)
            dopo = per_id()
            pagamenti_service.ripensa_righe(cid, {
                "ripensamenti": [{
                    "contabile_riga_id": m["righe"]["A"],
                    "destinazioni": [{"tipo": "DA_ATTRIBUIRE", "importo": "100.00"}],
                }],
                "motivo": "abbinata alla fattura sbagliata",
            })
            return m["righe"], prima, validata, dopo, per_id()
        righe, prima, validata, dopo, ripensata = self._con_operatore(_prova)
        a, k = righe["A"], righe["K"]
        # R-G3-3: in bozza si abbina e si corregge; sotto una validata si
        # abbina e NON si corregge; sotto una registrata ne' l'uno ne' l'altro.
        radice = "pagamenti.righe"
        for momento, lavora, modifica in (
            (prima, None, None),
            (validata, None, f"{radice}.modifica_reason.distinta_validata"),
            (dopo, f"{radice}.lavora_reason.distinta_registrata",
             f"{radice}.lavora_reason.distinta_registrata"),
        ):
            self.assertEqual(momento[a]["lavorazione_blocco_reason_key"], lavora)
            self.assertEqual(momento[a]["modifica_blocco_reason_key"], modifica)
        self.assertEqual(
            prima[a]["ripensamento_blocco_reason_key"],
            "pagamenti.righe.ripensa_reason.distinta_non_registrata",
        )
        self.assertIsNone(dopo[a]["ripensamento_blocco_reason"])
        self.assertIsNone(dopo[k]["chiusura_scarto_blocco_reason"])
        self.assertIsNotNone(dopo[a]["chiusura_scarto_blocco_reason"])
        self.assertEqual(
            ripensata[a]["ripensamento_blocco_reason_key"],
            "pagamenti.righe.ripensa_reason.gia_ripensata",
        )

    # Scopo: 🔴 Il RIPIEGO fail-closed della superficie: una riga che la vista
    #        delle azioni non restituisce (chi la vede solo dall'emittente
    #        della fattura) esce coi gesti SPENTI, col codice macchina
    #        `NON_VISIBILE` e la sua chiave i18n — non con motivi `NULL`, che
    #        a video sarebbero pulsanti accesi diretti a un 404.
    # ⚠️ L'assenza si costruisce con un id che la vista non puo' avere: il
    #    caso RLS vero chiede due aziende, e il ramo da provare e' la `LEFT
    #    JOIN` del repository, non la policy.
    def test_una_riga_assente_dalla_superficie_esce_spenta(self):
        def _prova(cur):
            _monta(cur, con_riga_da_lavorare=False)
            cur.execute(
                repo_mod._sql_con_azioni(
                    "SELECT d.contabile_id, -1::bigint AS id FROM _dist_vt d"
                )
            )
            colonne = [c[0] for c in cur.description]
            return dict(zip(colonne, cur.fetchone(), strict=True))
        riga = self._con_operatore(_prova)
        for gesto in ("ripensamento", "chiusura_scarto", "lavorazione", "modifica"):
            self.assertEqual(riga[f"{gesto}_blocco_reason"], "NON_VISIBILE")
            self.assertEqual(
                riga[f"{gesto}_blocco_reason_key"],
                "pagamenti.righe.azioni_reason.non_visibile",
            )

    # Scopo: R-G2b-5 — lo scarto si chiude UNA volta: la seconda e' un 409.
    def test_lo_scarto_si_chiude_una_volta(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            _valida_e_registra(m["contabile_id"])
            k = m["righe"]["K"]
            riga = pagamenti_service.chiudi_scartata(k, {"esito": "RESTITUITA", "nota": "bonifico"})["riga"]
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.chiudi_scartata(k, {"esito": "SPIEGATA"})
            return riga, ctx.exception.code
        riga, codice = self._con_operatore(_prova)
        self.assertEqual(riga["esito_scarto"], "RESTITUITA")
        self.assertEqual(riga["nota_esito_scarto"], "bonifico")
        self.assertEqual(riga["stato_codice"], "SCARTATA")
        self.assertEqual(codice, "E_RIGA_CONTABILE_SCARTO_NON_CHIUDIBILE")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 409)


class TestataTests(_DbTestCase):
    # Scopo: R-G2a-2 dal service al verbo, sul DB vero: il PATCH della testata
    #        arriva a `pagamenti.fn_modifica_distinta` come jsonb (l'importo
    #        `Decimal` viaggia come testo, `campi_jsonb`) e torna scritto; una
    #        distinta che non c'e' e' il 404 di dominio che solleva il VERBO —
    #        il service non rilegge piu' la testata prima di scrivere.
    # ⚠️ I test del service lo provano coi mock, che non vedono ne' il nome
    #    del verbo ne' la forma del jsonb.
    def test_la_modifica_della_testata_passa_dal_verbo(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            cid = m["contabile_id"]
            distinta = pagamenti_service.aggiorna_distinta(
                cid, {"importo_dichiarato": "165.10"}
            )["distinta"]
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.aggiorna_distinta(cid + 1_000_000_000, {"importo_dichiarato": "1"})
            return distinta, ctx.exception.code
        distinta, codice = self._con_operatore(_prova)
        self.assertEqual(Decimal(str(distinta["importo_dichiarato"])), Decimal("165.10"))
        self.assertEqual(codice, "E_CONTABILE_NON_TROVATA")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 404)


class IncassiDaRisolvereTests(_DbTestCase):
    """
    L'elenco degli incassi da risolvere (R-G2b-6) dal service al database:
    la registrazione fa della sospesa denaro DA_ATTRIBUIRE e lascia aperta la
    scartata (NON_NOSTRO); il ripensamento e la chiusura dello scarto le
    tolgono. ⭐ Chi entra lo decide la vista: qui si prova che il backend la
    legge per intero (filtro, ricerca, colonne del registro delle azioni).
    ⚠️ Ogni «esce» ha il suo «prima c'era».
    """

    # Scopo: le righe dell'elenco della distinta della fixture, per id, lette
    #        pagina per pagina (il perimetro e' l'azienda costruita, ma una
    #        pagina sola farebbe dipendere l'esito dalla misura).
    def _elenco(self, contabile_id: int, **filtri) -> dict[int, dict]:
        righe: dict[int, dict] = {}
        offset, pagina = 0, 200
        while True:
            dati = pagamenti_service.list_incassi_da_risolvere(
                limit=pagina, offset=offset, **filtri,
            )
            righe.update(
                {r["contabile_riga_id"]: r for r in dati["results"]
                 if r["contabile_id"] == contabile_id}
            )
            offset += pagina
            if not dati["results"] or offset >= dati["count"]:
                return righe

    # Scopo: 🔴 Il cuore: prima della registrazione l'elenco e' vuoto (le
    #        righe si lavorano ancora nella coda), dopo ci sono la sospesa e la
    #        scartata con la loro situazione; l'abbinata, diventata movimento
    #        sulla fattura, no. Le colonne della chiusura dello scarto sono
    #        quelle che il registro delle azioni di riga nomina.
    def test_dopo_la_registrazione_restano_la_sospesa_e_la_scartata(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            prima = self._elenco(m["contabile_id"])
            _valida_e_registra(m["contabile_id"])
            cur.execute(
                "SELECT colonna_motivo, colonna_motivo_chiave FROM config.azioni_riga "
                "WHERE codice_interno = 'CHIUDI_SCARTO_RIGA_CONTABILE'"
            )
            registro = cur.fetchone()
            return m["righe"], prima, self._elenco(m["contabile_id"]), registro
        righe, prima, dopo, registro = self._con_operatore(_prova)
        self.assertEqual(prima, {})
        self.assertEqual(set(dopo), {righe["S1"], righe["K"]})
        sospesa, scartata = dopo[righe["S1"]], dopo[righe["K"]]
        self.assertEqual(sospesa["situazione"], "DA_ATTRIBUIRE")
        self.assertEqual(scartata["situazione"], "NON_NOSTRO")
        self.assertEqual(Decimal(str(sospesa["importo"])), Decimal("60.00"))
        self.assertEqual(sospesa["motivo_sospeso"], "da capire di chi e'")
        # «Chiudi lo scarto»: acceso sulla scartata, spento sul denaro nostro.
        colonna_motivo, colonna_chiave = registro
        self.assertIsNone(scartata[colonna_motivo])
        self.assertEqual(sospesa[colonna_motivo], "NON_SCARTATA")
        self.assertIsNotNone(sospesa[colonna_chiave])

    # Scopo: il filtro per situazione separa le due popolazioni, la ricerca
    #        trova per riferimento; una situazione fuori vocabolario e' un 400,
    #        non una lista vuota.
    def test_il_filtro_e_la_ricerca(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            _valida_e_registra(m["contabile_id"])
            cid = m["contabile_id"]
            esiti = (
                self._elenco(cid, situazione="NON_NOSTRO"),
                self._elenco(cid, situazione="DA_ATTRIBUIRE"),
                self._elenco(cid, search="BE_VT_S1"),
            )
            with self.assertRaises(ServiceError) as ctx:
                pagamenti_service.list_incassi_da_risolvere(situazione="SOSPESA")
            return m["righe"], esiti, ctx.exception.code
        righe, (non_nostro, da_attribuire, cercata), codice = self._con_operatore(_prova)
        self.assertEqual(set(non_nostro), {righe["K"]})
        self.assertEqual(set(da_attribuire), {righe["S1"]})
        self.assertEqual(set(cercata), {righe["S1"]})
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 400)

    # Scopo: i due gesti dell'elenco lo svuotano: la scartata chiusa e la
    #        sospesa ripensata non sono piu' da risolvere.
    def test_la_scartata_chiusa_e_la_sospesa_ripensata_escono(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=False)
            cid = m["contabile_id"]
            _valida_e_registra(cid)
            prima = self._elenco(cid)
            pagamenti_service.chiudi_scartata(m["righe"]["K"], {"esito": "SPIEGATA"})
            pagamenti_service.ripensa_righe(cid, {
                "ripensamenti": [{
                    "contabile_riga_id": m["righe"]["S1"],
                    "destinazioni": [{
                        "tipo": "FATTURA", "importo": "60.00",
                        "fattura_id": m["fattura_id"], "scadenza_id": m["r2"],
                    }],
                }],
                "motivo": "trovato il cliente",
            })
            return m["righe"], prima, self._elenco(cid)
        righe, prima, dopo = self._con_operatore(_prova)
        self.assertEqual(set(prima), {righe["S1"], righe["K"]})
        self.assertEqual(dopo, {})


class AnnullataTests(_DbTestCase):
    """
    ANNULLATA vuol dire «non e' mai successa», e le sue righe si leggono
    soltanto (brief-db-righe-distinta-annullata-fuori-dalle-code, D-1…D-5).
    ⭐ I soggetti si COSTRUISCONO: la distinta della fixture e' MANUALE (R-4:
    il default della colonna e' GENERATA, che da D-4 non si annulla) e la
    riga DA_ABBINARE nasce qui. ⚠️ Ogni asserzione «esce» ha il suo
    controcampo «prima c'era»: un filtro che toglie tutto passerebbe da solo.
    """

    _CODA_DI_LAVORO = ("DA_ABBINARE", "SOSPESA")

    # Scopo: gli id dell'INTERA coda, pagina per pagina.
    # ⚠️ Non una pagina sola: su un database con piu' righe in coda di quante
    #    ne stiano in una pagina, le righe della fixture potrebbero cadere
    #    fuori — e «non c'e'» passerebbe per la popolazione, non per il filtro.
    def _coda(self) -> set[int]:
        repo, ids, offset, pagina = PagamentiRepository(), set(), 0, 500
        while True:
            righe, totale = repo.list_righe_coda(
                stati=self._CODA_DI_LAVORO,
                order_by="data_pagamento", order_dir="desc",
                limit=pagina, offset=offset,
            )
            ids.update(r["id"] for r in righe)
            offset += pagina
            if not righe or offset >= totale:
                return ids

    # Scopo: 🔴 IL DIFETTO DEL COLLAUDO — una DA_ABBINARE e una SOSPESA sotto
    #        una distinta annullata escono dalla coda, e il dettaglio lo dice
    #        con la bandiera del catalogo (non con «finale e non registrata»).
    def test_le_righe_di_un_annullata_escono_dalla_coda(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=True)
            cid = m["contabile_id"]
            prima_coda = self._coda()
            prima = pagamenti_service.get_distinta(cid)["distinta"]
            pagamenti_service.cambia_stato_distinta(cid, {"nuovo_stato": "ANNULLATA"})
            return m["righe"], prima_coda, prima, self._coda(), (
                pagamenti_service.get_distinta(cid)["distinta"]
            )
        righe, prima_coda, prima, dopo_coda, dopo = self._con_operatore(_prova)
        mie = {righe["D"], righe["S1"]}
        self.assertEqual(mie & prima_coda, mie)
        self.assertEqual(mie & dopo_coda, set())
        self.assertIs(prima["stato_righe_lavorabili"], True)
        self.assertEqual(dopo["stato_codice"], "ANNULLATA")
        # ⚠️ Annullata = righe ferme E non registrata (R-G2b-11): dal giro 2b
        #    anche la CHIUSA ha le righe ferme, e le separa `is_registrata`.
        self.assertIs(dopo["stato_righe_lavorabili"], False)
        self.assertIs(dopo["stato_is_registrata"], False)

    # Scopo: nel DRAWER le righe restano (e' il documento, non una coda), ma
    #        sono congelate (D-3): il cestino e' spento col motivo nuovo della
    #        check, e un cambio di stato e' un 409 col codice proprio (D-2).
    def test_nel_drawer_restano_e_si_leggono_soltanto(self):
        def _prova(cur):
            m = _monta(cur, con_riga_da_lavorare=True)
            cid = m["contabile_id"]
            pagamenti_service.cambia_stato_distinta(cid, {"nuovo_stato": "ANNULLATA"})
            righe = pagamenti_service.list_righe(cid, limit=50)["results"]
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.cambia_stato_riga(
                    m["righe"]["D"], {"nuovo_stato": "SOSPESA"}
                )
            return m["righe"], righe, ctx.exception.code
        mie, righe, codice = self._con_operatore(_prova)
        per_id = {r["id"]: r for r in righe}
        self.assertIn(mie["D"], per_id)
        d = per_id[mie["D"]]
        self.assertIs(d["can_eliminare"], False)
        self.assertEqual(d["elimina_blocco_reason"], "DISTINTA_ANNULLATA")
        self.assertEqual(
            d["elimina_blocco_reason_key"],
            "pagamenti.righe.elimina_reason.distinta_annullata",
        )
        self.assertEqual(codice, "E_RIGA_CONTABILE_DISTINTA_ANNULLATA")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 409)

    # Scopo: D-4 — l'annullo e' un gesto della MANUALE: su una GENERATA il
    #        guard rifiuta col codice proprio (D-5), e il service lo porta
    #        come 409, non come 500.
    def test_una_distinta_non_manuale_non_si_annulla(self):
        def _prova(cur):
            esegui_fixture(cur, _FIXTURE_MONDO)
            # ⭐ La GENERATA nasce tale dalla fixture di lato (R-G2a-6):
            #    l'origine di una distinta non si cambia dopo la nascita, e
            #    l'operatore apre solo manuali.
            cur.execute(
                """
                SELECT dbops.fn_pgtap_apri_distinta(
                    p_centro_riscossione_id => (SELECT c.id FROM pagamenti.centri_riscossione c
                                                 WHERE c.attivo IS TRUE AND c.codice_interno = 'BANCA'
                                                 ORDER BY c.id LIMIT 1),
                    p_data_contabile        => script.fn_data_operativa(),
                    p_codice_stato_interno  => 'VALIDATA',
                    p_origine               => 'GENERATA'
                )
                """
            )
            cid = int(cur.fetchone()[0])  # type: ignore[index]
            with self.assertRaises(ServiceError) as ctx, transaction.atomic():
                pagamenti_service.cambia_stato_distinta(cid, {"nuovo_stato": "ANNULLATA"})
            return ctx.exception.code
        codice = self._con_operatore(_prova)
        self.assertEqual(codice, "E_CONTABILE_ANNULLO_NON_MANUALE")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 409)
