# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La richiesta all'amministratore sul DB vero: i quattro verbi e le due
#        letture chiamati dal service, coi binding reali. Mondo costruito, in
#        una transazione annullata.
# ------------------------------------------------------------

"""
Indice test:
 1. test_il_giro_intero: invia, doppione, lettura propria, risposta, letta
 2. test_il_ritiro
 3. test_i_rifiuti_portano_codice_e_campo
 4. test_la_lettura_di_tutte_le_aziende_e_del_super_admin
 5. test_chi_ha_chiesto_non_modifica_la_sua_pratica
 6. test_dal_rifiuto_vero_alla_richiesta: il bersaglio attraversa il backend
"""

from __future__ import annotations

import unittest

from django.db import connection, transaction

from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.services.error_translator import ErrorTranslator
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    Annulla,
    apri_contesto_su,
    apri_operatore_con_aree,
    apri_operatore_costruito,
    apri_super_admin_costruito,
    piva_libera,
    richiedi_db_provvisto,
    richiedi_ruolo_soggetto_a_rls,
)
from apps.pratiche.services import pratiche_service
from apps.pratiche.services import richieste_amministratore_service as service

_RIFIUTO = "E_MODIFICA_RISERVATA_AMMINISTRATORE"


def _corpo(**extra) -> dict:
    return {"target_tipo": "PSP", "target_chiave": "1", "codice_rifiuto": _RIFIUTO, **extra}


class RichiesteAmministratoreDbTests(unittest.TestCase):

    def setUp(self):
        richiedi_db_provvisto("pratiche.fn_chiudi_richiesta_amministratore(bigint,varchar,text)")

    # Esegue il corpo di un test in una transazione sempre annullata.
    def _annullata(self, corpo):
        try:
            with transaction.atomic(), connection.cursor() as cur:
                corpo(cur)
                raise Annulla
        except Annulla:
            pass

    # Il ServiceError di una chiamata, senza rompere la transazione del test.
    def _rifiuto(self, chiamata) -> ServiceError:
        with self.assertRaises(ServiceError) as ctx, transaction.atomic():
            chiamata()
        return ctx.exception

    def _mie(self, utente, *, anche_concluse=False):
        return service.list_mie(utente, anche_concluse=anche_concluse, limit=25, offset=0)

    def test_il_giro_intero(self):
        def corpo(cur):
            sa = apri_super_admin_costruito(cur, etichetta="richiesta")
            chi = apri_operatore_costruito(cur)
            esito = service.invia(_corpo(campo="attivo", nota=" Serve oggi "))
            self.assertFalse(esito["gia_aperta"])
            pratica_id = esito["pratica_id"]
            self.assertEqual(
                service.invia(_corpo(campo="attivo")),
                {"pratica_id": pratica_id, "gia_aperta": True},
            )
            righe, totale = self._mie(chi)
            self.assertEqual((totale, righe[0]["pratica_id"]), (1, pratica_id))
            self.assertEqual(righe[0]["nota"], "Serve oggi")
            self.assertTrue(righe[0]["ritirabile"])

            apri_contesto_su(cur, sa)
            service.chiudi(pratica_id, {"esito": "ESEGUITA", "risposta": "Fatto."})
            self.assertEqual(self._mie(sa)[1], 0, "un SUPER_ADMIN non ha le richieste altrui fra le sue")

            apri_contesto_su(cur, chi)
            righe, _ = self._mie(chi)
            self.assertTrue(righe[0]["risposta_da_leggere"])
            self.assertEqual((righe[0]["esito"], righe[0]["risposta"]), ("ESEGUITA", "Fatto."))
            self.assertIsNotNone(service.segna_letta(pratica_id))
            self.assertEqual(self._mie(chi)[1], 0, "letta: non e' piu' da seguire")
            self.assertEqual(self._mie(chi, anche_concluse=True)[1], 1)
        self._annullata(corpo)

    def test_il_ritiro(self):
        def corpo(cur):
            chi = apri_operatore_costruito(cur)
            pratica_id = service.invia(_corpo())["pratica_id"]
            service.ritira(pratica_id)
            self.assertEqual(self._mie(chi)[1], 0)
            self.assertEqual(
                self._rifiuto(lambda: service.ritira(pratica_id)).code,
                "E_RICHIESTA_AMMINISTRATORE_NON_APERTA",
            )
        self._annullata(corpo)

    def test_i_rifiuti_portano_codice_e_campo(self):
        def corpo(cur):
            apri_operatore_costruito(cur)
            exc = self._rifiuto(lambda: service.invia(_corpo(data_scadenza="2020-01-01")))
            self.assertEqual((exc.code, exc.fields), ("E_PARAMETRO_INVALIDO", ("data_scadenza",)))
            pratica_id = service.invia(_corpo())["pratica_id"]
            self.assertEqual(
                self._rifiuto(lambda: service.segna_letta(pratica_id)).code,
                "E_RICHIESTA_AMMINISTRATORE_SENZA_RISPOSTA",
            )
            self.assertEqual(
                self._rifiuto(
                    lambda: service.chiudi(pratica_id, {"esito": "ESEGUITA", "risposta": "x"}),
                ).code,
                "E_PERMESSO_NEGATO",
            )
        self._annullata(corpo)

    def test_la_lettura_di_tutte_le_aziende_e_del_super_admin(self):
        def corpo(cur):
            sa = apri_super_admin_costruito(cur, etichetta="richiesta")
            nate = set()
            for sigla in (None, "ALTRA"):
                apri_operatore_costruito(cur, sigla=sigla)
                nate.add(service.invia(_corpo())["pratica_id"])
            leggi = lambda: service.list_di_tutte_le_aziende(
                anche_concluse=False, limit=200, offset=0)
            self.assertEqual(self._rifiuto(leggi).code, "E_PERMESSO_NEGATO")
            apri_contesto_su(cur, sa)
            righe, totale = leggi()
            self.assertGreaterEqual(totale, 2)
            viste = {r["pratica_id"]: r["emittente_fiscale_id"] for r in righe}
            self.assertTrue(nate <= viste.keys() or totale > 200)
            self.assertEqual(len({viste[p] for p in nate if p in viste}), 2)
        self._annullata(corpo)

    # La lettura c'e', la scrittura tocca zero righe: prima era un 200.
    def test_chi_ha_chiesto_non_modifica_la_sua_pratica(self):
        richiedi_ruolo_soggetto_a_rls("pratiche.pratiche")

        def corpo(cur):
            apri_operatore_costruito(cur)
            pratica_id = service.invia(_corpo())["pratica_id"]
            exc = self._rifiuto(
                lambda: pratiche_service.aggiorna_pratica(pratica_id, {"descrizione": "mia"}),
            )
            self.assertEqual(exc.code, "E_PRATICA_NOT_FOUND")
        self._annullata(corpo)

    # Un operatore cambia la partita IVA del soggetto di un'altra azienda:
    # l'errore che il frontend riceve basta, da solo, a mandare la richiesta.
    def test_dal_rifiuto_vero_alla_richiesta(self):
        def corpo(cur):
            cur.execute(
                "SELECT soggetto_ruolo_id, auth_user_id"
                "  FROM dbops.fn_pgtap_crea_emittente_operatore('BERICH')")
            ruolo_id, altrui = cur.fetchone()
            apri_contesto_su(cur, int(altrui))
            cur.execute(
                "SELECT soggetto_id::text FROM anagrafiche.soggetti_ruoli WHERE id = %s", [ruolo_id])
            soggetto_id = cur.fetchone()[0]
            chi = apri_operatore_con_aree(cur, aree=("anagrafiche",))
            with self.assertRaises(Exception) as ctx, transaction.atomic():
                SoggettiService().update_soggetto(soggetto_id, {"partita_iva": piva_libera()})
            errore = ErrorTranslator.to_api_error(ctx.exception).to_dict()
            self.assertEqual(errore["code"], _RIFIUTO, errore)
            self.assertEqual(errore["targets"], [{"type": "SOGGETTO", "id": soggetto_id}])
            self.assertEqual(errore["fields"], ["partita_iva"])
            service.invia({
                "target_tipo": errore["targets"][0]["type"],
                "target_chiave": errore["targets"][0]["id"],
                "codice_rifiuto": errore["code"],
                "campo": errore["fields"][0],
            })
            righe, _ = self._mie(chi)
            self.assertEqual(righe[0]["target_chiave"], soggetto_id)
        self._annullata(corpo)
