# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le porte di un'azienda dal service VERO sul DB vero
#        (brief-db-accessi-area-clienti §5.10.5, punto 3): la porta nuova coi
#        verbi del super admin, l'indirizzo nella forma canonica del DB, i due
#        rifiuti col loro codice, la correzione e lo spegnimento, la porta di
#        un'altra azienda che qui non esiste.
# Note: ⭐ PERCHE' SUL DB. La forma dell'indirizzo e i rifiuti sono dei verbi
#       (`anagrafiche.fn_crea_porta_emittente`, `fn_modifica_porta_emittente`):
#       un mock proverebbe solo che il service li chiama. Qui si prova che il
#       codice del DB arriva nell'errore, e che il controllo «porta di questa
#       azienda» precede il verbo (che su un id sconosciuto risponde come a una
#       chiamata sbagliata). Il mondo si COSTRUISCE: due aziende da
#       `dbops.fn_pgtap_crea_emittente_operatore`, SUPER_ADMIN col contesto
#       aperto. Transazione annullata. Opt-in `ZEROERP_TEST_DB_E2E=1`.
# ------------------------------------------------------------
"""
Indice test eseguiti (opt-in `ZEROERP_TEST_DB_E2E=1`):
1) EmittentePorteDbTests.test_nuova_porta_in_forma_canonica — schema, `www.` e barra finale tolti
2) EmittentePorteDbTests.test_indirizzo_occupato — anche da una porta spenta, campo `indirizzo`
3) EmittentePorteDbTests.test_indirizzo_non_valido
4) EmittentePorteDbTests.test_spegne_e_corregge — la chiave assente resta com'era
5) EmittentePorteDbTests.test_porta_di_un_altra_azienda_404 — prima del verbo
"""
from __future__ import annotations

import unittest

from django.db import connection

from apps.anagrafiche.services.emittenti_fiscali_service import (
    EmittentiFiscaliPorteService,
)
from apps.core.services.service_errors import ServiceError
from apps.core.tests.db_e2e import (
    apri_super_admin_costruito,
    apri_transazione_annullata,
    richiedi_db_provvisto,
)


class EmittentePorteDbTests(unittest.TestCase):

    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto("anagrafiche.fn_crea_porta_emittente(bigint, text)")

    def setUp(self) -> None:
        apri_transazione_annullata(self)
        with connection.cursor() as cur:
            cur.execute(
                "SELECT emittente_fiscale_id FROM dbops.fn_pgtap_crea_emittente_operatore('PRT')"
            )
            self.emittente_id = int(cur.fetchone()[0])
            cur.execute(
                "SELECT emittente_fiscale_id FROM dbops.fn_pgtap_crea_emittente_operatore('PRX')"
            )
            self.altra_id = int(cur.fetchone()[0])
            apri_super_admin_costruito(cur, etichetta="porte admin")
        self.svc = EmittentiFiscaliPorteService()

    def _porte(self, emittente_id: int | None = None) -> dict[int, dict]:
        return {p["id"]: p for p in self.svc.list_porte(emittente_id or self.emittente_id)}

    def test_nuova_porta_in_forma_canonica(self) -> None:
        porta_id = self.svc.crea_porta(
            self.emittente_id, {"indirizzo": "https://www.prt-porte.example/clienti/"},
        )["id"]
        porta = self._porte()[porta_id]
        self.assertEqual(porta["indirizzo"], "prt-porte.example/clienti")
        self.assertTrue(porta["attivo"])

    def test_indirizzo_occupato(self) -> None:
        porta_id = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-occupato.example"})["id"]
        self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        with self.assertRaises(ServiceError) as ctx:
            self.svc.crea_porta(self.altra_id, {"indirizzo": "https://prt-occupato.example/"})
        self.assertEqual(ctx.exception.code, "E_PORTA_INDIRIZZO_OCCUPATO")

    def test_indirizzo_non_valido(self) -> None:
        with self.assertRaises(ServiceError) as ctx:
            self.svc.crea_porta(self.emittente_id, {"indirizzo": "non è un indirizzo"})
        self.assertEqual(ctx.exception.code, "E_PORTA_INDIRIZZO_NON_VALIDO")

    def test_spegne_e_corregge(self) -> None:
        porta_id = self.svc.crea_porta(self.emittente_id, {"indirizzo": "prt-uno.example"})["id"]
        self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        porta = self._porte()[porta_id]
        self.assertFalse(porta["attivo"])
        self.assertEqual(porta["indirizzo"], "prt-uno.example")
        self.svc.modifica_porta(self.emittente_id, porta_id, {"indirizzo": "prt-due.example"})
        porta = self._porte()[porta_id]
        self.assertEqual(porta["indirizzo"], "prt-due.example")
        self.assertFalse(porta["attivo"])

    def test_porta_di_un_altra_azienda_404(self) -> None:
        porta_id = self.svc.crea_porta(self.altra_id, {"indirizzo": "prt-altra.example"})["id"]
        with self.assertRaises(ServiceError) as ctx:
            self.svc.modifica_porta(self.emittente_id, porta_id, {"attivo": False})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")
        self.assertTrue(self._porte(self.altra_id)[porta_id]["attivo"])
        self.assertNotIn(porta_id, self._porte())
