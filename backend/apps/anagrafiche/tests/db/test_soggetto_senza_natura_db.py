# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il soggetto senza natura nella lista, nell'export e nel dettaglio dei
#        soggetti, sul DATABASE VERO (D-R-36 di brief-db-reseller §6.6.10,
#        2026-12-21): si vede, con le colonne della natura vuote, perche' si
#        possa completare; il soggetto di un processo automatico, che la natura
#        non ce l'ha per scelta (`config.tipi_ruoli.natura_richiesta = false`,
#        D-R-37), no.
# Note: ogni soggetto si COSTRUISCE: nessun caso dipende dalle righe di oggi.
#       Il tipo di ruolo che non chiede la natura si legge dal flag, mai dal
#       codice. Transazione ANNULLATA. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) SoggettoSenzaNaturaDbTests.test_lista_mostra_il_soggetto_senza_natura — c'e', con tipo e
   natura a None, e l'ordinamento per tipo lo regge nei due versi
2) SoggettoSenzaNaturaDbTests.test_filtro_per_tipo_lo_esclude — il filtro su una natura non lo porta
3) SoggettoSenzaNaturaDbTests.test_soggetto_di_processo_fuori_da_lista_e_dettaglio
4) SoggettoSenzaNaturaDbTests.test_con_la_natura_si_vede_anche_col_ruolo_di_processo — chi una
   natura ce l'ha resta visibile, qualunque ruolo abbia
5) SoggettoSenzaNaturaDbTests.test_dettaglio_si_apre_e_la_natura_si_completa — il dettaglio porta le
   nature proponibili, e il PATCH con la natura passa
6) SoggettoSenzaNaturaDbTests.test_export_con_la_natura_vuota — csv e xlsx si rendono, la riga c'e'
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.services.error_manager import ServiceError
from apps.core.tests.db_e2e import (
    apri_operatore_con_aree,
    apri_transazione_annullata,
    cf_libero,
    richiedi_db_provvisto,
)

_NOME = "Senzanatura BE prova"


class SoggettoSenzaNaturaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            self.utente = apri_operatore_con_aree(cur, aree=("anagrafiche",))
            self.senza = self._soggetto(cur, _NOME)
            self.processo = self._soggetto(cur, f"{_NOME} processo")
            self._ruolo_di_processo(cur, self.processo)
        self.svc = SoggettiService()

    # Le madri dell'applicazione pretendono la natura: qui si scrive la riga, e
    # poi il suo contatto (ogni soggetto ne ha uno: guard differito).
    @staticmethod
    def _soggetto(cur, nome: str) -> str:
        cur.execute("SET CONSTRAINTS ALL DEFERRED")
        cur.execute(
            "INSERT INTO anagrafiche.soggetti (ragione_sociale, stato_id)"
            " VALUES (%s, script.fn_stato_id_da_iso2('IT')) RETURNING id::text",
            [nome],
        )
        soggetto_id = cur.fetchone()[0]
        cur.execute(
            "SELECT anagrafiche.fn_crea_contatto(%s::uuid, NULL, jsonb_build_object("
            "  'nominativo', 'Prova', 'email', 'senza.natura@test.invalid',"
            "  'tipo_contatto_id', script.fn_tipo_contatto_proposto_id('pgtap')))",
            [soggetto_id],
        )
        cur.execute("SET CONSTRAINTS ALL IMMEDIATE")
        return soggetto_id

    # Un ruolo di un tipo che non chiede la natura, letto dal flag.
    @staticmethod
    def _ruolo_di_processo(cur, soggetto_id: str) -> None:
        cur.execute(
            "INSERT INTO anagrafiche.soggetti_ruoli (soggetto_id, tipo_ruolo_id)"
            " SELECT %s::uuid, tr.id FROM config.tipi_ruoli tr"
            "  WHERE NOT tr.natura_richiesta ORDER BY tr.id LIMIT 1",
            [soggetto_id],
        )
        assert cur.rowcount == 1, "nessun tipo di ruolo con natura_richiesta = false"

    def _in_lista(self, **params) -> dict[str, dict]:
        righe, _ = self.svc.list_soggetti(emittente_ids=None, search=_NOME, limit=200, **params)
        return {str(r["id"]): r for r in righe}

    def test_lista_mostra_il_soggetto_senza_natura(self) -> None:
        for verso in ("asc", "desc"):
            with self.subTest(verso=verso):
                riga = self._in_lista(order_by="tipo_descrizione", order_dir=verso)[self.senza]
                self.assertIsNone(riga["tipo_soggetto_dettaglio_id"])
                self.assertIsNone(riga["tipo_descrizione"])
                self.assertIsNone(riga["natura_soggetto"])
                self.assertEqual([], riga["ruoli"])

    def test_filtro_per_tipo_lo_esclude(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT id FROM config.tipi_soggetto_dettaglio ORDER BY id LIMIT 1")
            tipo = cur.fetchone()[0]
        self.assertNotIn(self.senza, self._in_lista(tipo_soggetto_dettaglio_id=tipo))

    def test_soggetto_di_processo_fuori_da_lista_e_dettaglio(self) -> None:
        self.assertNotIn(self.processo, self._in_lista())
        with self.assertRaises(ServiceError) as ctx:
            self.svc.get_soggetto(self.processo, None, figli_bloccati=frozenset())
        self.assertEqual("E_ANAG_NOT_FOUND", ctx.exception.code)

    def test_con_la_natura_si_vede_anche_col_ruolo_di_processo(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg(%s)::text", [f"{_NOME} con natura"])
            con_natura = cur.fetchone()[0]
            self._ruolo_di_processo(cur, con_natura)
        self.assertIn(con_natura, self._in_lista())
        dettaglio = self.svc.get_soggetto(con_natura, None, figli_bloccati=frozenset())
        self.assertIsNotNone(dettaglio["tipo_soggetto_dettaglio_id"])

    def test_dettaglio_si_apre_e_la_natura_si_completa(self) -> None:
        dettaglio = self.svc.get_soggetto(self.senza, None, figli_bloccati=frozenset())
        self.assertIsNone(dettaglio["tipo_soggetto_dettaglio_id"])
        self.assertIsNone(dettaglio["natura_soggetto"])
        with connection.cursor() as cur:
            cur.execute("SELECT id FROM config.tipi_soggetto_dettaglio WHERE codice_interno = 'PR'")
            privato = cur.fetchone()[0]
        proponibili = {
            n["tipo_soggetto_dettaglio_id"]: n["ammessa"] for n in dettaglio["nature_proponibili"]
        }
        self.assertTrue(proponibili[privato])

        # Il percorso del drawer: scelto «Privato», i motivi dicono gli
        # indirizzi che la natura chiede, e il salvataggio li porta con se'.
        esito = self.svc.motivi_cambio_natura(self.senza, {"tipo_soggetto_dettaglio_id": privato})
        self.assertEqual([], esito["motivi"])
        with connection.cursor() as cur:
            indirizzi = []
            for mancante in esito["indirizzi_mancanti"]:
                cur.execute("SELECT dbops.fn_pgtap_crea_indirizzo_dettaglio(%s)", [_NOME])
                indirizzi.append({
                    "tipo_indirizzo_codice_interno": mancante["tipo_indirizzo_codice_interno"],
                    "indirizzo_dettaglio_id": cur.fetchone()[0],
                })
            cur.execute("SET CONSTRAINTS ALL DEFERRED")
        self.assertTrue(indirizzi, "il privato chiede almeno un indirizzo")
        self.svc.update_soggetto(self.senza, {
            "tipo_soggetto_dettaglio_id": privato, "cognome": "Senzanatura", "nome": "Prova",
            "codice_fiscale": cf_libero("Senzanatura", "Prova"), "sesso": "M",
            # Senza, la ragione sociale di prima vincerebbe su cognome e nome.
            "ragione_sociale": None,
            "indirizzi": indirizzi,
        })
        with connection.cursor() as cur:
            cur.execute("SET CONSTRAINTS ALL IMMEDIATE")  # il commit simulato
        dopo = self.svc.get_soggetto(self.senza, None, figli_bloccati=frozenset())
        self.assertEqual(privato, dopo["tipo_soggetto_dettaglio_id"])
        self.assertEqual("PF", dopo["natura_soggetto"])
        self.assertEqual("Senzanatura Prova", dopo["ragione_sociale_completa"])

    def test_export_con_la_natura_vuota(self) -> None:
        from django.contrib.auth import get_user_model
        from rest_framework.test import APIRequestFactory, force_authenticate

        from apps.anagrafiche.api.views_soggetti import SoggettiExportView

        utente = get_user_model().objects.get(pk=self.utente)
        for formato in ("csv", "xlsx"):
            with self.subTest(formato=formato):
                richiesta = APIRequestFactory().get(
                    "/api/v1/anagrafiche/soggetti/export/", {"formato": formato, "search": _NOME},
                )
                force_authenticate(richiesta, user=utente)
                risposta = SoggettiExportView.as_view()(richiesta)
                self.assertEqual(200, risposta.status_code, risposta.content[:500])
                if formato == "csv":
                    testo = risposta.content.decode("utf-8-sig")
                    self.assertIn(_NOME, testo)
                    self.assertNotIn(f"{_NOME} processo", testo)
                    self.assertNotIn("None", testo)


if __name__ == "__main__":
    unittest.main()
