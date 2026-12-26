# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il soggetto da verificare, dal service vero al DATABASE VERO
#        (brief-db-accessi-area-clienti §5.15.16 punto 7, 2026-12-08): il
#        dettaglio porta il segno `da_verificare` e la terna
#        `can_verifica_soggetto_*` (primo motivo di
#        `anagrafiche.fn_check_verifica_soggetto`); «Verifica» chiama
#        `anagrafiche.fn_verifica_soggetto`, che spegne il segno.
# Note: ⛔ Il backend NON tiene la regola: chi puo' verificare (livello `TUTTO`
#       sul cliente, un conto del soggetto con la propria azienda) lo dice il
#       verbo. Il segno lo accende la fixture `dbops.fn_pgtap_segna_da_verificare`,
#       come fara' la conferma di un'iscrizione.
#       Transazione ANNULLATA, ogni rifiuto in un SAVEPOINT.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) SoggettoVerificaDbTests.test_cliente_della_propria_azienda — il cliente del mondo,
   segnato: il dettaglio dice `da_verificare` e `can_verifica_soggetto`; «Verifica» lo
   spegne (`verificato` true), la lista lo porta spento; ripetuta rende `verificato` false
2) SoggettoVerificaDbTests.test_soggetto_senza_conto_dell_azienda — un soggetto senza conti:
   la terna porta `E_SOGGETTO_VERIFICA_FUORI_AZIENDA` con la sua chiave, e il verbo lo
   rifiuta con lo stesso codice; il segno resta acceso
3) SoggettoVerificaDbTests.test_lookup_del_conto_porta_il_segno — la scelta del cliente
   (lookup del conto) mostra il segno
4) SoggettoVerificaDbTests.test_le_due_liste_filtrano_e_ordinano_il_segno — R-B7-1: la lista dei
   soggetti e quella dei clienti filtrano `da_verificare` (vero e falso) e lo ordinano (la
   colonna della whitelist esiste davvero: un nome sbagliato sarebbe un 500)
"""
from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import (
    apri_operatore_con_aree,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class SoggettoVerificaDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_verifica_soggetto(uuid)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            # L'operatore col livello TUTTO sull'area (che il verbo chiede sul
            # cliente), e il mondo sulla SUA azienda: il cliente ha un conto
            # con lei.
            apri_operatore_con_aree(cur, aree=("anagrafiche",))
            cur.execute(
                "SELECT cliente_soggetto_id::text, istanza_utility_id"
                "  FROM dbops.fn_pgtap_crea_mondo_cliente('BEVERIF')"
            )
            self.cliente, self.istanza = cur.fetchone()
            cur.execute("SELECT dbops.fn_pgtap_segna_da_verificare(%s::uuid)", [self.cliente])
            # Un soggetto senza conti: nessuna azienda lo serve.
            cur.execute("SELECT dbops.fn_pgtap_crea_soggetto_pg('BE verifica senza conto')::text")
            self.senza_conto = cur.fetchone()[0]
            cur.execute("SELECT dbops.fn_pgtap_segna_da_verificare(%s::uuid)", [self.senza_conto])
        self.svc = SoggettiService()

    def _da_verificare(self, soggetto_id: str) -> bool:
        with connection.cursor() as cur:
            cur.execute("SELECT da_verificare FROM anagrafiche.soggetti WHERE id = %s", [soggetto_id])
            return bool(cur.fetchone()[0])

    def test_cliente_della_propria_azienda(self) -> None:
        dettaglio = self.svc.get_soggetto(self.cliente, None, figli_bloccati=frozenset())
        self.assertTrue(dettaglio["da_verificare"])
        self.assertTrue(dettaglio["can_verifica_soggetto"])
        self.assertIsNone(dettaglio["can_verifica_soggetto_reason"])

        self.assertEqual({"verificato": True}, self.svc.verifica_soggetto(self.cliente))
        self.assertFalse(self.svc.get_soggetto(self.cliente, None, figli_bloccati=frozenset())["da_verificare"])
        # La lista (e la scelta del soggetto, che la legge) lo porta spento.
        righe, _ = self.svc.list_soggetti(emittente_ids=None, search=dettaglio["ragione_sociale_completa"])
        riga = next(r for r in righe if str(r["id"]) == self.cliente)
        self.assertFalse(riga["da_verificare"])
        # Il gesto ripetuto non e' un errore: non c'era niente da spegnere.
        self.assertEqual({"verificato": False}, self.svc.verifica_soggetto(self.cliente))

    def test_soggetto_senza_conto_dell_azienda(self) -> None:
        dettaglio = self.svc.get_soggetto(self.senza_conto, None, figli_bloccati=frozenset())
        self.assertTrue(dettaglio["da_verificare"])
        self.assertFalse(dettaglio["can_verifica_soggetto"])
        self.assertEqual("E_SOGGETTO_VERIFICA_FUORI_AZIENDA", dettaglio["can_verifica_soggetto_reason"])
        self.assertEqual(
            "anagrafiche.soggetti.verifica_reason.senza_conto_azienda",
            dettaglio["can_verifica_soggetto_reason_key"],
        )

        with self.assertRaises(Exception) as ctx, transaction.atomic():
            self.svc.verifica_soggetto(self.senza_conto)
        api = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual("E_SOGGETTO_VERIFICA_FUORI_AZIENDA", api.code, api.message)
        self.assertEqual(403, ErrorTranslator.get_http_status(api))
        self.assertTrue(self._da_verificare(self.senza_conto))

    def test_lookup_del_conto_porta_il_segno(self) -> None:
        from apps.anagrafiche.db.istanze_utility_repository import IstanzeUtilityRepository

        riga = IstanzeUtilityRepository().get_lookup_by_id(self.istanza, emittente_ids=None)
        self.assertTrue(riga["da_verificare"])

    def test_le_due_liste_filtrano_e_ordinano_il_segno(self) -> None:
        from apps.anagrafiche.services.clienti_service import ClientiService

        # Un cliente fino alla riga di `anagrafiche.clienti` (il mondo si ferma
        # al conto), dell'azienda di chi agisce, col segno acceso.
        with connection.cursor() as cur:
            cur.execute("SELECT soggetto_id::text FROM dbops.fn_pgtap_crea_cliente('BEVERIFCL')")
            soggetto = cur.fetchone()[0]
            cur.execute("SELECT dbops.fn_pgtap_segna_da_verificare(%s::uuid)", [soggetto])
        nome = self.svc.get_soggetto(soggetto, None, figli_bloccati=frozenset())["ragione_sociale_completa"]
        for filtro, atteso in ((True, True), (False, False)):
            righe, _ = self.svc.list_soggetti(
                emittente_ids=None, search=nome, da_verificare=filtro, order_by="da_verificare", order_dir="desc",
            )
            self.assertEqual(atteso, any(str(r["id"]) == soggetto for r in righe), filtro)
            self.assertTrue(all(r["da_verificare"] is filtro for r in righe))

            clienti, _ = ClientiService().list_clienti(
                search=nome, da_verificare=filtro, order_by="da_verificare", order_dir="asc",
            )
            self.assertEqual(atteso, any(str(r["soggetto_id"]) == soggetto for r in clienti), filtro)
            self.assertTrue(all(r["da_verificare"] is filtro for r in clienti))
        # Lo spegne la verifica: le liste «da verificare» non lo portano piu'.
        self.svc.verifica_soggetto(soggetto)
        righe, _ = self.svc.list_soggetti(emittente_ids=None, search=nome, da_verificare=True)
        self.assertFalse(any(str(r["id"]) == soggetto for r in righe))
        clienti, _ = ClientiService().list_clienti(search=nome, da_verificare=False)
        self.assertTrue(any(str(r["soggetto_id"]) == soggetto for r in clienti))
