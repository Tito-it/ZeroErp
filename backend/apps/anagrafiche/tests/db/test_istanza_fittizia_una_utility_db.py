# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il secondo servizio su un'istanza FITTIZIA (D-10 di
#        brief-db-catena-istanze-pdp) arriva all'operatore come 409
#        `E_ISTANZA_FITTIZIA_PIU_UTILITY`, sul DATABASE VERO e lungo il percorso
#        del backend che lo puo' produrre: `ClientiService.crea_cliente` con
#        l'istanza indicata e il billing account no (il ramo «da pratiche»).
# Note: ⭐ Presidia il TRASPORTO, non la regola (che e' del guard DB e ha i suoi
#       pgTAP). Il percorso passa da due traduttori,
#       `create_with_constraint_mapping` e `utility_gestita_tradotta`, che
#       intercettano solo `IntegrityError`: il guard solleva P0001, e deve
#       arrivare intatto al traduttore centrale. Se uno dei due allarga la
#       cattura, il 409 col codice diventa un errore generico, e solo questo
#       test se ne accorge.
#       ⚠️ Il mondo si COSTRUISCE (`dbops.fn_pgtap_crea_mondo_cliente`,
#       `dbops.fn_pgtap_crea_cliente`, che fa nascere il cliente manuale su
#       un'istanza fittizia), in transazione ANNULLATA. Il guard e' un trigger
#       AFTER INSERT non differito: il rifiuto arriva alla chiamata, non al
#       COMMIT.
#       ⚠️ La seconda utility e' una senza PDP, diversa da quella del cliente:
#       cosi' nessun altro guard (PDP obbligatorio) risponde prima di D-10. Le
#       utility sono catalogo (`80_data`), non popolazione: se il catalogo non
#       ne ha una seconda il caso non e' costruibile e il test lo dichiara.
#       Opt-in `ZEROERP_TEST_DB_E2E=1` (acceso in CI).
# ------------------------------------------------------------
"""
Indice test eseguiti:
Opt-in `ZEROERP_TEST_DB_E2E=1`:
1) IstanzaFittiziaUnaUtilityDbTests.test_secondo_servizio_su_istanza_fittizia_e_409
   `ClientiService.crea_cliente` sull'istanza fittizia di un cliente manuale,
   con un'altra utility e senza billing account: il BA nuovo e' rifiutato, la
   traduzione da' `E_ISTANZA_FITTIZIA_PIU_UTILITY`, 409, e il messaggio porta
   il codice dell'istanza.
"""
from __future__ import annotations

import unittest

from django.db import DatabaseError, connection

from apps.anagrafiche.services.clienti_service import ClientiService
from apps.core.services.error_translator import ErrorTranslator
from apps.core.tests.db_e2e import apri_transazione_annullata, richiedi_db_provvisto


class IstanzaFittiziaUnaUtilityDbTests(unittest.TestCase):
    def setUp(self):
        richiedi_db_provvisto("anagrafiche.fn_guard_istanza_fittizia_una_utility(bigint)")
        apri_transazione_annullata(self)

    # 1. Il secondo servizio sull'istanza fittizia del cliente manuale.
    def test_secondo_servizio_su_istanza_fittizia_e_409(self):
        with connection.cursor() as cur:
            # Il mondo apre il contesto (azienda + operatore); il cliente
            # manuale lo scrive il builder DOPO, su un'istanza fittizia.
            cur.execute("SELECT 1 FROM dbops.fn_pgtap_crea_mondo_cliente('FITTIZIAUNAUTIL')")
            # ⚠️ Prima in una tabella e poi il JOIN: nella stessa istruzione la
            #    lettura di billing_account non vedrebbe il BA appena scritto
            #    dal builder (la fotografia e' di inizio istruzione).
            cur.execute(
                "CREATE TEMP TABLE _cli AS"
                " SELECT * FROM dbops.fn_pgtap_crea_cliente('FITTIZIAUNAUTIL')"
            )
            cur.execute(
                "SELECT c.soggetto_id, c.utility_id, c.istanza_utility_id,"
                "       iu.fittizia, iu.codice, ba.categoria_cliente_id"
                "  FROM _cli c"
                "  JOIN anagrafiche.istanze_utilities iu ON iu.id = c.istanza_utility_id"
                "  JOIN anagrafiche.billing_account ba ON ba.id = c.billing_account_id"
            )
            soggetto_id, utility_id, istanza_id, fittizia, istanza_codice, categoria_id = cur.fetchone()
            cur.execute(
                "SELECT u.id FROM config.utilities u"
                " WHERE NOT u.richiede_pdp AND u.id <> %s"
                " ORDER BY u.id LIMIT 1",
                [utility_id],
            )
            riga = cur.fetchone()
        # Precondizione: il caso che D-10 rifiuta parte da un'istanza fittizia.
        self.assertTrue(fittizia, "il builder deve far nascere il cliente manuale su un'istanza fittizia")
        if riga is None:
            self.skipTest("il catalogo delle utility non ha una seconda utility senza PDP")
        utility_2 = riga[0]

        with self.assertRaises(DatabaseError) as ctx:
            ClientiService().crea_cliente({
                "soggetto_id": str(soggetto_id),
                "utility_id": utility_2,
                "istanza_utility_id": istanza_id,
                "ba_categoria_cliente_id": categoria_id,
            })

        api_error = ErrorTranslator.to_api_error(ctx.exception)
        self.assertEqual(api_error.code, "E_ISTANZA_FITTIZIA_PIU_UTILITY")
        self.assertEqual(ErrorTranslator.get_http_status(api_error), 409)
        self.assertIn(istanza_codice, api_error.message)
