# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: il SUPER_ADMIN lavora le pratiche dell'azienda che ha scelto: crea,
#        trova nella lista e nella coda, prende in carico (Q-AG-9).
# ------------------------------------------------------------
"""
Indice test:
 1. test_crea_trova_e_prende_in_carico_nell_azienda_scelta
"""

from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.core.tests.db_e2e import (
    Annulla,
    apri_super_admin_costruito,
    richiedi_db_provvisto,
)
from apps.pratiche.services import pratiche_service


class PraticheSuperAdminDbTests(unittest.TestCase):

    def setUp(self):
        richiedi_db_provvisto("pratiche.fn_coda_lavoro_operatore(bigint,bigint)")

    def test_crea_trova_e_prende_in_carico_nell_azienda_scelta(self):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                aziende = []
                for sigla in ("SAA", "SAB"):
                    cur.execute(
                        "SELECT emittente_fiscale_id"
                        "  FROM dbops.fn_pgtap_crea_emittente_operatore(%s::varchar)",
                        [sigla])
                    aziende.append(cur.fetchone()[0])
                scelta, altra = aziende
                sa = apri_super_admin_costruito(cur, etichetta="pratiche")
                cur.execute("SET LOCAL app.current_emittente_id = %s", [str(scelta)])
                cur.execute("SELECT script.fn_get_risorsa_umana_id_for_user(%s)", [sa])
                risorsa = cur.fetchone()[0]
                self.assertIsNotNone(risorsa)
                # Uno step che chiunque puo' prendere: senza prerequisiti, senza
                # competenze e senza un profilo richiesto.
                cur.execute(
                    "SELECT tf.id, tf.tipo_prestazione_id"
                    "  FROM pratiche.template_flussi tf"
                    "  JOIN pratiche.tipi_prestazione tp ON tp.id = tf.tipo_prestazione_id"
                    "  JOIN pratiche.workflow_definizioni d ON d.id = tf.definizione_id"
                    " WHERE d.stato = 'PUBBLICATA' AND d.emittente_fiscale_id IS NULL"
                    "   AND tf.obsoleto_dal IS NULL AND tf.profilo_richiesto IS NULL"
                    "   AND tf.attivo AND tp.attivo AND NOT tp.riservata"
                    "   AND tp.obsoleto_dal IS NULL"
                    "   AND NOT EXISTS (SELECT 1 FROM pratiche.template_flussi_prerequisiti r"
                    "                    WHERE r.template_flusso_id = tf.id)"
                    "   AND NOT EXISTS (SELECT 1 FROM pratiche.competenze_flussi c"
                    "                    WHERE c.template_flusso_id = tf.id AND c.attivo)"
                    " ORDER BY tf.id LIMIT 1")
                template, tipo = cur.fetchone()
                nata = pratiche_service.crea_pratica(
                    emittente_fiscale_id=scelta, tipo_prestazione_id=tipo, risorsa_umana_id=risorsa)
                for azienda, attese in ((scelta, [nata]), (altra, [])):
                    righe, _ = pratiche_service.cerca_pratiche(
                        emittente_fiscale_id=azienda, auth_user_id=sa)
                    self.assertEqual([r["id"] for r in righe], attese)

                pratiche_service.cambia_stato_pratica(nata, "APERTA")
                passo = pratiche_service.crea_flusso(pratica_id=nata, template_flusso_id=template)
                coda = pratiche_service.get_coda_lavoro(risorsa, scelta)
                self.assertEqual([(v["flusso_id"], v["livello"]) for v in coda], [(passo, "LIBERO")])
                self.assertEqual(pratiche_service.get_coda_lavoro(risorsa, altra), [])
                self.assertTrue(pratiche_service.prendi_in_carico(passo, risorsa))
                coda = pratiche_service.get_coda_lavoro(risorsa, scelta)
                self.assertEqual([v["livello"] for v in coda], ["ASSEGNATO"])
                raise Annulla
        except Annulla:
            pass
