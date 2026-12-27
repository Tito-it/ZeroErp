# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La procedura di recupero dei numeri DAL SERVICE sul DATABASE PROVVISTO
#        (brief-db-fattura-numerata-non-inviata §13.2 K-12 e K-13). Qui si
#        prova la giuntura che i test con il mock non vedono: le firme vere
#        delle due funzioni della domanda e del verbo, la forma delle loro
#        righe come le legge il repository, e i rifiuti del verbo che
#        arrivano col loro codice.
# Note: ⚠️ CHE COSA e' liberabile NON si prova qui: lo provano i pgTAP
#       `vendite/test-recupero-fatture-domanda-v1` e
#       `vendite/test-recupera-numeri-fatture-v1`. Il mondo e' il minimo di
#       quei file: un'azienda col suo operatore e un cliente, un lotto con una
#       fattura portato a DEFINITIVA e numerato dal motore.
#       ⚠️ I VINCOLI DIFFERITI: le fixture pgTAP escono con `SET CONSTRAINTS
#       ALL IMMEDIATE`, e la coerenza fra lo stato del lotto e quello delle
#       sue fatture e' un controllo differito, che dentro il verbo scatterebbe
#       a meta'. Il gesto si chiama nella finestra differita, come al COMMIT
#       (`_nella_unita_di_lavoro`), e i vincoli si fanno scattare subito dopo.
#       Transazione SEMPRE annullata; ogni rifiuto atteso in un SAVEPOINT.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) RecuperoNumeriDbTests.test_la_domanda_ha_la_forma_del_contratto
2) RecuperoNumeriDbTests.test_il_registro_fuori_perimetro_e_404
3) RecuperoNumeriDbTests.test_il_gesto_libera_e_il_punto_sparisce
4) RecuperoNumeriDbTests.test_senza_motivo_rifiuta_il_verbo — E_RECUPERO_MOTIVO_OBBLIGATORIO
5) RecuperoNumeriDbTests.test_elenco_diverso_dall_insieme — E_RECUPERO_INSIEME_CAMBIATO
6) RecuperoNumeriDbTests.test_senza_l_azione_rifiuta_il_verbo — E_PERMESSO_NEGATO
7) RecuperoNumeriDbTests.test_la_lista_mostra_l_atto_e_la_ricerca_lo_trova — K-20:
   la riga della vista come la legge il repository, ogni ordinamento della
   whitelist, e la ricerca colonna per colonna
8) RecuperoNumeriDbTests.test_la_lista_senza_utente_rifiuta — E_SCOPE_SENZA_UTENTE
9) RecuperoNumeriDbTests.test_il_registro_dice_se_e_recuperabile — §13.7 A: il
   verdetto in dettaglio e in lista, e il filtro `recuperabile` nei due versi
10) RecuperoNumeriDbTests.test_dopo_il_recupero_il_reset_dice_le_conservate —
   §13.8: la fattura gia' stampata si conta fra le conservate, dai tre verbi
11) RecuperoNumeriDbTests.test_il_recupero_dopo_il_controllo_ferma_la_stampa —
   il worker ha gia' controllato la riga e numerato: niente PDF della bozza vuota
12) RecuperoNumeriDbTests.test_col_pdf_uscito_serve_la_dichiarazione — D-RF-6: un PDF
   scaricato da' l'avviso, senza dichiarazione E_RECUPERO_COPIA_NON_DICHIARATA, con la
   dichiarazione il recupero riesce e la traccia la porta
13) RecuperoNumeriDbTests.test_la_lista_nasconde_la_testata_uscita_dal_lotto — D-RF-10:
   ancora nel lotto si vede; uscita, la lista la nasconde e la conta, l'interruttore la
   mostra col segno, e la scheda dice il numero che portava
"""
from __future__ import annotations

import unittest
from contextlib import contextmanager
from typing import Any, Iterator
from unittest.mock import MagicMock, patch

from django.contrib.auth import get_user_model
from django.db import Error as DbError
from django.db import connection, transaction

from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_contesto_su,
    apri_transazione_annullata,
    richiedi_db_provvisto,
    verifica_ricerca_colonna_per_colonna,
)
from apps.documenti.services.document_generation_service import (
    DocumentGenerationService,
)
from apps.documenti.tests.db._stampa import giudica_la_stampa_al_commit
from apps.vendite.db.fatture_repository import FattureRepository
from apps.vendite.db.pipeline_repository import VenditePipelineRepository
from apps.vendite.db.recupero_numeri_repository import RECUPERI_ORDER_COLS
from apps.vendite.db.registri_repository import RegistriRepository
from apps.vendite.db.vendite_repository import VenditeRepository
from apps.vendite.services.recupero_numeri_service import (
    AZIONE_RECUPERA_NUMERI,
    RecuperoNumeriService,
)
from apps.vendite.services.stampa_coda_drainer_service import draina_coda_stampa

_VERBO = (
    "vendite.fn_recupera_numeri_fatture"
    "(bigint, smallint, character varying, bigint, text, bigint[], boolean)"
)
_ID_INESISTENTE = 9_000_000_000_000


# Scopo: il codice di dominio di un rifiuto del database (il nome del vincolo
#        del `RAISE`), risalendo la catena delle cause.
def _codice(exc: BaseException | None) -> str | None:
    while exc is not None:
        diag = getattr(exc, "diag", None)
        if diag is not None and diag.constraint_name:
            return str(diag.constraint_name)
        exc = exc.__cause__
    return None


class RecuperoNumeriDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto(_VERBO)

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        self.service = RecuperoNumeriService()
        with connection.cursor() as cur:
            cur.execute(
                "SELECT auth_user_id, billing_account_id, emittente_soggetto_ruolo_id,"
                "       emittente_fiscale_id"
                "  FROM dbops.fn_pgtap_crea_mondo_cliente('BE recupero numeri')"
            )
            self.utente, cliente, self.emittente_sr, self.emittente = cur.fetchone()
            self.cliente = cliente
            apri_contesto_su(cur, self.utente)
            cur.execute(
                "SELECT fattura_id, registro_id, tipo_doc_fiscale_id"
                "  FROM dbops.fn_pgtap_crea_fattura('BE recupero F1', 'DRAFT', %s)",
                [cliente],
            )
            self.fattura, self.registro, tipo_doc = cur.fetchone()
            cur.execute(
                "SELECT lotto_id FROM dbops.fn_pgtap_crea_lotto("
                " 'BE recupero L1', 'DRAFT', %s, %s, p_del_cliente => true)",
                [cliente, tipo_doc],
            )
            self.lotto = cur.fetchone()[0]
            cur.execute(
                "INSERT INTO vendite.fatturazione_lotti_fatture"
                " (lotto_id, fattura_id, stato_doc_fiscale_id)"
                " SELECT %s, f.id, f.stato_doc_fiscale_id FROM vendite.fatture f WHERE f.id = %s",
                [self.lotto, self.fattura],
            )
            # Indirizzi e intestazione dai building block, come la pipeline:
            # senza, una fattura non esce dalla bozza.
            cur.execute(
                "SELECT vendite.fn_snapshot_indirizzi_fattura(%s),"
                "       vendite.fn_snapshot_intestazione_fattura(%s)",
                [self.fattura, self.fattura],
            )
            self._porta_lotto(cur, "EMESSA")
            # Il numero dal MOTORE, che muove il contatore, poi sulla fattura.
            cur.execute(
                "UPDATE vendite.fatture f"
                "   SET anno = EXTRACT(YEAR FROM f.data)::smallint,"
                "       numero = vendite.fn_get_next_progressivo("
                "           f.registro_id, f.data, NULL, '', NULL, 'FATTURA')"
                " WHERE f.id = %s RETURNING anno, serie, numero",
                [self.fattura],
            )
            self.anno, serie, self.numero = cur.fetchone()
            self.serie = serie or ""
            self._porta_lotto(cur, "DEFINITIVA")

    # Il lotto avanza come nel giro: lotto e fatture nella stessa unita' di
    # lavoro, il controllo di coerenza a fine passo.
    def _porta_lotto(self, cur: Any, codice: str) -> None:
        with self._nella_unita_di_lavoro(cur):
            cur.execute(
                "SELECT vendite.fn_lotto_proietta_stato_step(%s, s.id),"
                "       vendite.fn_sync_lotto_fatture_stato(%s, s.id)"
                "  FROM config.stati_doc_fiscale s WHERE s.codice_interno = %s",
                [self.lotto, self.lotto, codice],
            )

    # Scopo: la finestra differita di un'unita' di lavoro. All'uscita i
    #        vincoli scattano, come al COMMIT.
    @contextmanager
    def _nella_unita_di_lavoro(self, cur: Any) -> Iterator[None]:
        cur.execute("SET CONSTRAINTS ALL DEFERRED")
        yield
        cur.execute("SET CONSTRAINTS ALL IMMEDIATE")

    def _concedi_azione(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_concedi_azione(%s, %s)",
                [self.utente, AZIONE_RECUPERA_NUMERI],
            )
            # Il builder entra come SUPER_ADMIN di fixture: il contesto torna
            # sull'operatore del test.
            apri_contesto_su(cur, self.utente)

    def _corpo(self, **modifiche: Any) -> dict[str, Any]:
        corpo: dict[str, Any] = {
            "anno": self.anno, "serie": self.serie, "numero_da": self.numero,
            "motivo": "Prova dal backend", "fatture_attese": [self.fattura],
        }
        corpo.update(modifiche)
        return corpo

    def _recupera(self, corpo: dict[str, Any]) -> dict[str, Any]:
        with connection.cursor() as cur, self._nella_unita_di_lavoro(cur):
            return self.service.recupera(self.registro, corpo)

    # Il rifiuto del verbo: il suo codice, e niente di scritto.
    def _rifiutato(self, corpo: dict[str, Any], codice: str) -> None:
        with self.assertRaises((DbError, ServiceError)) as cm, transaction.atomic():
            self.service.recupera(self.registro, corpo)
        trovato = getattr(cm.exception, "code", None) or _codice(cm.exception)
        self.assertEqual(trovato, codice, str(cm.exception)[:400])
        with connection.cursor() as cur:
            cur.execute("SELECT numero FROM vendite.fatture WHERE id = %s", [self.fattura])
            self.assertEqual(cur.fetchone()[0], self.numero, "la fattura ha ancora il suo numero")

    def _punti(self) -> list[dict[str, Any]]:
        risposta = self.service.punti_di_partenza(
            self.registro, [self.emittente_sr], anno=self.anno, serie=self.serie,
        )
        return risposta["punti"]

    # -----------------------------------------------------------------

    def test_la_domanda_ha_la_forma_del_contratto(self) -> None:
        punti = self._punti()
        self.assertTrue(punti, "il contatore ha almeno il punto della fattura costruita")
        primo = punti[0]
        self.assertEqual(
            set(primo),
            {"numero_da", "liberabile", "lotti_ids", "fatture_ids", "contatori", "motivi", "avvisi"},
        )
        self.assertEqual(primo["numero_da"], self.numero)
        self.assertIs(primo["liberabile"], True, primo["motivi"])
        self.assertEqual(primo["lotti_ids"], [self.lotto])
        self.assertEqual(primo["fatture_ids"], [self.fattura])
        self.assertIsInstance(primo["contatori"], list)

        insieme = self.service.insieme(
            self.registro, [self.emittente_sr],
            anno=self.anno, serie=self.serie, numero_da=self.numero,
        )
        self.assertEqual(insieme["fatture_ids"], [self.fattura])
        self.assertEqual([f["id"] for f in insieme["fatture"]], [self.fattura])
        self.assertEqual(insieme["fatture"][0]["numero"], self.numero)
        self.assertEqual(insieme["fatture"][0]["lotto_id"], self.lotto)
        self.assertEqual([l["id"] for l in insieme["lotti"]], [self.lotto])
        self.assertEqual(insieme["registro"]["id"], self.registro)

    def test_il_registro_fuori_perimetro_e_404(self) -> None:
        for chiama in (
            lambda: self.service.punti_di_partenza(
                self.registro, [_ID_INESISTENTE], anno=self.anno, serie=self.serie),
            lambda: self.service.insieme(
                self.registro, [_ID_INESISTENTE],
                anno=self.anno, serie=self.serie, numero_da=self.numero),
        ):
            with self.assertRaises(ServiceError) as cm:
                chiama()
            self.assertEqual(cm.exception.code, "E_VENDITE_NOT_FOUND")

    def test_il_gesto_libera_e_il_punto_sparisce(self) -> None:
        self._concedi_azione()
        esito = self._recupera(self._corpo())
        self.assertEqual(
            set(esito),
            {"recupero_id", "numero_da", "lotti_ids", "fatture_ids", "contatori", "avvisi"},
        )
        self.assertEqual(esito["numero_da"], self.numero)
        self.assertEqual(esito["fatture_ids"], [self.fattura])
        self.assertEqual(esito["lotti_ids"], [self.lotto])
        with connection.cursor() as cur:
            cur.execute("SELECT numero FROM vendite.fatture WHERE id = %s", [self.fattura])
            self.assertIsNone(cur.fetchone()[0], "la fattura non ha più il numero")
        self.assertNotIn(self.numero, [p["numero_da"] for p in self._punti()])

    # Il recupero arriva quando il worker ha gia' passato il controllo della
    # riga e la numerazione di riserva: da li' in poi lo ferma solo la versione.
    def test_il_recupero_dopo_il_controllo_ferma_la_stampa(self) -> None:
        self._concedi_azione()
        repo = VenditePipelineRepository()
        self.assertTrue(repo.accoda_stampa_fattura(self.fattura))
        numera = repo.numera_fattura_backstop

        def _numera_poi_recupera(fattura_id: int) -> None:
            numera(fattura_id)
            self._recupera(self._corpo())
            with connection.cursor() as cur:
                giudica_la_stampa_al_commit(cur)

        storage = MagicMock()
        storage.write.return_value = "fake://fattura.pdf"
        with patch.object(repo, "numera_fattura_backstop", side_effect=_numera_poi_recupera), \
                patch("apps.documenti.services.document_generation_service.render_pdf",
                      return_value=b"%PDF"):
            esito = draina_coda_stampa(
                emittente_fiscale_id=self.emittente,
                utente_tecnico=get_user_model().objects.get(pk=self.utente),
                repo=repo, doc_service=DocumentGenerationService(storage=storage),
                stale_minuti=0,
            )
        self.assertEqual((esito["claimate"], esito["fatto"], esito["ritirate"]), (1, 0, 1))
        storage.write.assert_not_called()

    def test_senza_motivo_rifiuta_il_verbo(self) -> None:
        self._concedi_azione()
        self._rifiutato(self._corpo(motivo="  "), "E_RECUPERO_MOTIVO_OBBLIGATORIO")
        self._rifiutato(self._corpo(motivo=None), "E_RECUPERO_MOTIVO_OBBLIGATORIO")

    def test_elenco_diverso_dall_insieme(self) -> None:
        self._concedi_azione()
        self._rifiutato(
            self._corpo(fatture_attese=[self.fattura, _ID_INESISTENTE]),
            "E_RECUPERO_INSIEME_CAMBIATO",
        )

    def test_col_pdf_uscito_serve_la_dichiarazione(self) -> None:
        self._concedi_azione()
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_crea_stampa('FATTURA', %s, NULL, %s)",
                [self.fattura, self.emittente],
            )
            cur.execute(
                "INSERT INTO documenti.documenti_generati_eventi"
                " (documento_generato_id, evento_tipo, user_id, esito)"
                " SELECT d.id, 'SCARICATO', %s, 'OK'"
                "   FROM documenti.documenti_generati d"
                "   JOIN config.sorgenti s ON s.id = d.sorgente_tipo_id"
                "  WHERE s.codice_interno = 'FATTURA' AND d.sorgente_id = %s",
                [self.utente, self.fattura],
            )
            self.assertEqual(cur.rowcount, 1)
            apri_contesto_su(cur, self.utente)
        insieme = self.service.insieme(
            self.registro, [self.emittente_sr],
            anno=self.anno, serie=self.serie, numero_da=self.numero,
        )
        # Il codice che la schermata legge per chiedere la dichiarazione.
        self.assertEqual([a["avviso"] for a in insieme["avvisi"]], ["PDF_USCITO"])

        self._rifiutato(self._corpo(), "E_RECUPERO_COPIA_NON_DICHIARATA")
        self._rifiutato(
            self._corpo(dichiarata_nessuna_copia=False), "E_RECUPERO_COPIA_NON_DICHIARATA")

        esito = self._recupera(self._corpo(dichiarata_nessuna_copia=True))
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dichiarata_nessuna_copia FROM vendite.recuperi_numeri WHERE id = %s",
                [esito["recupero_id"]],
            )
            self.assertIs(cur.fetchone()[0], True)

    def test_senza_l_azione_rifiuta_il_verbo(self) -> None:
        self._rifiutato(self._corpo(), "E_PERMESSO_NEGATO")

    # ── La lista dei recuperi fatti (K-20) ──

    def test_la_lista_mostra_l_atto_e_la_ricerca_lo_trova(self) -> None:
        self._concedi_azione()
        recupero = self._recupera(self._corpo(motivo="Motivo ricmotrec"))["recupero_id"]

        righe, totale = self.service.lista_recuperi(self.utente, limit=200, offset=0)
        self.assertGreaterEqual(totale, 1)
        riga = next((r for r in righe if r["recupero_id"] == recupero), None)
        self.assertIsNotNone(riga, "l'atto appena scritto e' nella lista di chi lo ha fatto")
        assert riga is not None
        self.assertEqual(riga["registro_id"], self.registro)
        self.assertEqual(riga["emittente_soggetto_ruolo_id"], self.emittente_sr)
        self.assertEqual(riga["contatore_anno"], self.anno)
        self.assertEqual(riga["serie"], self.serie)
        self.assertEqual(riga["numero_da"], self.numero)
        self.assertEqual(riga["numero_a"], self.numero)
        self.assertEqual(riga["fatture_liberate"], 1)
        self.assertEqual(riga["lotti_riaperti"], 1)
        self.assertEqual(riga["motivo"], "Motivo ricmotrec")
        self.assertEqual(riga["auth_user_id"], self.utente)

        # Ogni colonna della whitelist ordina davvero, nei due versi.
        for colonna in RECUPERI_ORDER_COLS:
            for verso in ("asc", "desc"):
                with self.subTest(order_by=colonna, order_dir=verso):
                    self.service.lista_recuperi(
                        self.utente, order_by=colonna, order_dir=verso, limit=1, offset=0,
                    )

        # La ricerca, sulle colonne che il catalogo accende per l'operatore.
        self.assertTrue(riga["utente"], "la credenziale di chi ha fatto il recupero si legge")
        with connection.cursor() as cur:
            verifica_ricerca_colonna_per_colonna(
                self, cur, "vendite.recuperi_numeri", recupero,
                {
                    "registro_codice": riga["registro_codice"],
                    "registro_descrizione": riga["registro_descrizione"],
                    "motivo": "ricmotrec",
                    "utente": riga["utente"],
                },
                lambda t: self.service.lista_recuperi(
                    self.utente, search=t, limit=200, offset=0,
                )[0],
                chiave="recupero_id",
            )

    # Lo scope applicativo non ha un «tutti» per chi non si dichiara.
    def test_la_lista_senza_utente_rifiuta(self) -> None:
        with self.assertRaises(ServiceError) as cm:
            self.service.lista_recuperi(None, limit=1, offset=0)
        self.assertEqual(cm.exception.code, "E_SCOPE_SENZA_UTENTE")

    # ── Il registro recuperabile (§13.7 A) ──

    def test_il_registro_dice_se_e_recuperabile(self) -> None:
        repo, scope = RegistriRepository(), [self.emittente_sr]

        def registri(**filtri: Any) -> dict[int, dict[str, Any]]:
            return {r["id"]: r for r in repo.list_registri(scope, limit=200, **filtri)[0]}

        tutti = registri()
        self.assertIs(tutti[self.registro]["can_recuperare_numeri"], True)
        altri = {i for i, r in tutti.items() if r["famiglia_documento"] != "FATTURA"}
        self.assertTrue(altri, "l'azienda nasce con un registro per famiglia")
        self.assertTrue(all(tutti[i]["can_recuperare_numeri"] is False for i in altri))

        si, no = registri(recuperabile=True), registri(recuperabile=False)
        self.assertEqual(set(no), altri)
        self.assertEqual(set(si), set(tutti) - altri)

        dettaglio = repo.get_registro(min(altri), scope)
        assert dettaglio is not None
        self.assertIs(dettaglio["can_recuperare_numeri"], False)

    # ── Le fatture che il reset non cancella (§13.8) ──

    # Scopo: la fattura stampata e recuperata, ancora nel suo lotto, con un
    #        operatore che puo' toglierla.
    def _stampa_e_recupera(self) -> None:
        with connection.cursor() as cur:
            cur.execute(
                "SELECT dbops.fn_pgtap_crea_stampa('FATTURA', %s, NULL, %s)",
                [self.fattura, self.emittente],
            )
        self._concedi_azione()
        self._recupera(self._corpo())
        with connection.cursor() as cur:
            for azione in ("numera_fatture_lotti", "reset_lotto_fattura_draft"):
                cur.execute("SELECT dbops.fn_pgtap_concedi_azione(%s, %s)", [self.utente, azione])
            cur.execute(
                "SELECT dbops.fn_pgtap_concedi_livello_area(%s, 'vendite', 'TUTTO')", [self.utente],
            )
            apri_contesto_su(cur, self.utente)

    # ── La lista delle fatture e la testata uscita dal lotto (D-RF-10) ──

    def test_la_lista_nasconde_la_testata_uscita_dal_lotto(self) -> None:
        repo, scheda = FattureRepository(), VenditeRepository()
        filtri: dict[str, Any] = {
            "billing_account_id": self.cliente, "auth_user_id": self.utente,
        }

        def lista(**altri: Any) -> dict[int, dict[str, Any]]:
            righe, totale = repo.list_fatture(limit=50, offset=0, **filtri, **altri)
            self.assertEqual(totale, len(righe))
            return {r["id"]: r for r in righe}

        self._stampa_e_recupera()
        # Vuota e senza numero, ma ancora nel lotto: si rigenera, e si vede.
        self.assertIn(self.fattura, lista())
        self.assertEqual(repo.count_uscite_dal_lotto(**filtri), 0)
        self.assertIsNone(scheda.get_fattura_uscita_dal_lotto(self.fattura))

        with connection.cursor() as cur, self._nella_unita_di_lavoro(cur):
            VenditePipelineRepository().elimina_fattura_da_lotto(self.lotto, self.fattura)

        self.assertNotIn(self.fattura, lista())
        self.assertEqual(repo.count_uscite_dal_lotto(**filtri), 1)
        # Il conteggio segue gli altri filtri della lista.
        self.assertEqual(
            repo.count_uscite_dal_lotto(**filtri, natura_doc_codice="NOTA_CREDITO"), 0)
        mostrate = lista(includi_uscite_dal_lotto=True)
        self.assertIs(mostrate[self.fattura]["uscita_dal_lotto"], True)
        uscita = scheda.get_fattura_uscita_dal_lotto(self.fattura)
        assert uscita is not None
        self.assertIn(str(self.numero), uscita["numero_documento"])

    def test_dopo_il_recupero_il_reset_dice_le_conservate(self) -> None:
        self._stampa_e_recupera()
        repo = VenditePipelineRepository()
        for nome, chiama, nel_lotto in (
            ("annulla", lambda: repo.annulla_lotto_da_draft(self.lotto), 0),
            ("riporta", lambda: repo.riporta_lotto_a_draft(self.lotto), 1),
            ("togli", lambda: repo.elimina_fattura_da_lotto(self.lotto, self.fattura), 0),
        ):
            with self.subTest(nome):
                punto = transaction.savepoint_create()
                try:
                    with connection.cursor() as cur:
                        with self._nella_unita_di_lavoro(cur):
                            esito = chiama()
                        self.assertEqual(esito["fatture_conservate"], 1)
                        self.assertEqual(esito["deleted_fatture"], 0)
                        cur.execute(
                            "SELECT count(*) FROM vendite.fatturazione_lotti_fatture"
                            " WHERE lotto_id = %s", [self.lotto],
                        )
                        self.assertEqual(cur.fetchone()[0], nel_lotto)
                finally:
                    transaction.savepoint_rollback(punto)
