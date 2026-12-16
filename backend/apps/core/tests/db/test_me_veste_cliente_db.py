# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: `/core/me/` sul DB vero dalla sessione di una veste CLIENTE
#        (R-PROFILO-1 di brief-db-accessi-area-clienti §5.15.16, `20261211-10`):
#        il profilo e' della veste della sessione. Chi e' solo cliente entra, e
#        chi e' anche operatore legge dal portale il soggetto del cliente, non
#        il proprio.
# Note: ⭐ CASI COSTRUITI, in transazione annullata. Il Bearer e' quello che il
#       login emette (`emetti_refresh_veste`), quindi la richiesta passa
#       dall'autenticazione e dal contesto veri: il profilo legge la veste dalle
#       GUC della sessione, e un `force_authenticate` non le scriverebbe.
# ------------------------------------------------------------

"""Indice test (opt-in `ZEROERP_TEST_DB_E2E=1`).

1. test_chi_e_solo_cliente_legge_il_suo_profilo — 200, il suo soggetto, niente risorsa
   umana ne' emittente, nessun potere
2. test_chi_e_anche_operatore_legge_la_veste_con_cui_e_entrato — la stessa credenziale,
   due sessioni, due profili
3. test_il_cliente_non_apre_le_rotte_senza_area_dell_operatore — 403 sui lookup e sui
   parametri, 200 sulle rotte su se' stessi (Q-PROFILO-1)
"""

from __future__ import annotations

import unittest
import uuid
from typing import Any

from django.contrib.auth.models import User
from django.db import connection
from rest_framework.test import APIClient

from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.tests.db_e2e import apri_transazione_annullata, crea_veste_cliente, richiedi_db_provvisto

_URL = "/api/v1/core/me/"


class MeVesteClienteDbTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        richiedi_db_provvisto()

    def setUp(self) -> None:
        apri_transazione_annullata(self)

    # Scopo: un client col Bearer di una sessione aperta su quella veste.
    @staticmethod
    def _client(utente: User, identita_id: int, ruolo: str) -> APIClient:
        access = emetti_refresh_veste(utente, {"id": identita_id, "ruolo_applicativo": ruolo}).access_token
        client = APIClient()
        client.credentials(HTTP_AUTHORIZATION=f"Bearer {access}")
        return client

    # Scopo: `/core/me/` col Bearer di una sessione aperta su quella veste.
    def _me(self, utente: User, identita_id: int, ruolo: str) -> dict[str, Any]:
        risposta = self._client(utente, identita_id, ruolo).get(_URL)
        self.assertEqual(risposta.status_code, 200, risposta.content)
        return risposta.json()["data"]

    def _verifica_profilo_cliente(self, profilo: dict[str, Any], veste) -> None:
        self.assertEqual(profilo["ruolo_applicativo"], "CLIENTE")
        self.assertEqual(profilo["identita"]["id"], veste.identita_id)
        self.assertEqual(profilo["soggetto"]["soggetto_ruolo_id"], veste.ruolo_cliente)
        self.assertTrue(profilo["soggetto"]["ragione_sociale_completa"])
        self.assertIsNone(profilo["risorse_umane"])
        self.assertIsNone(profilo["emittente"])
        self.assertFalse(profilo["is_super_admin"])
        self.assertFalse(profilo["is_admin_globale"])
        self.assertEqual(set(profilo["permessi_area"].values()), {"BLOCCATO"})
        self.assertNotIn(True, profilo["azioni_abilitate"].values())
        self.assertFalse(profilo["emittente_attivo"]["puo_scegliere"])

    def test_chi_e_solo_cliente_legge_il_suo_profilo(self) -> None:
        email = f"cliente_{uuid.uuid4().hex[:10]}@example.invalid"
        persona = User.objects.create_user(username=email, email=email)
        with connection.cursor() as cur:
            veste = crea_veste_cliente(cur, persona.id, etichetta="me cliente")
        self._verifica_profilo_cliente(self._me(persona, veste.identita_id, "CLIENTE"), veste)

    # ⭐ L'operatore e' SUPER_ADMIN: senza poteri da perdere, i controlli sulla
    #    sessione del portale sarebbero verdi a vuoto.
    def test_chi_e_anche_operatore_legge_la_veste_con_cui_e_entrato(self) -> None:
        with connection.cursor() as cur:
            cur.execute("SELECT auth_user_id FROM dbops.fn_pgtap_crea_operatore_umano(%s, true)", ["me due vesti"])
            persona = User.objects.get(id=cur.fetchone()[0])
            cur.execute(
                "SELECT script.fn_veste_di_riferimento(%s, 'OPERATORE'::config.ruolo_applicativo)", [persona.id],
            )
            veste_operatore = int(cur.fetchone()[0])
            veste = crea_veste_cliente(cur, persona.id, etichetta="me due vesti")

        operatore = self._me(persona, veste_operatore, "OPERATORE")
        self.assertEqual(operatore["ruolo_applicativo"], "OPERATORE")
        self.assertTrue(operatore["is_super_admin"])
        self.assertEqual(
            operatore["risorse_umane"]["soggetto_ruolo_id"], operatore["soggetto"]["soggetto_ruolo_id"],
        )
        self.assertNotEqual(operatore["soggetto"]["soggetto_ruolo_id"], veste.ruolo_cliente)

        self._verifica_profilo_cliente(self._me(persona, veste.identita_id, "CLIENTE"), veste)


    # ⭐ Le rotte chiuse sono quelle da cui il 2026-12-11 un cliente leggeva i
    #    dati dell'azienda: i dipendenti, i parametri, il piano dei conti, gli
    #    articoli. Le aperte sono quelle che il FE chiama nella sessione cliente.
    #    Il cliente e' un PRIVATO: per una societa' il secondo fattore e'
    #    obbligatorio, e il cancello fermerebbe tutto prima dei permessi.
    def test_il_cliente_non_apre_le_rotte_senza_area_dell_operatore(self) -> None:
        email = f"cliente_{uuid.uuid4().hex[:10]}@example.invalid"
        persona = User.objects.create_user(username=email, email=email)
        with connection.cursor() as cur:
            veste = crea_veste_cliente(cur, persona.id, etichetta="rotte cliente", privato=True)
        client = self._client(persona, veste.identita_id, "CLIENTE")
        for url in (
            "/api/v1/anagrafiche/risorse-umane/lookup/",
            "/api/v1/core/parameters/settings/",
            "/api/v1/core/lookup/conti-contabili/",
            "/api/v1/catalogo/articoli/lookup/",
        ):
            with self.subTest(url=url):
                risposta = client.get(url)
                self.assertEqual(risposta.status_code, 403, risposta.content)
                # Il 403 dei PERMESSI: quello del cancello degli obblighi
                # arriva prima, e renderebbe verde il test senza provarli.
                self.assertEqual(risposta.json()["error"]["code"], "E_PERMISSION_DENIED")
        for url in (_URL, "/api/v1/core/me/sessioni/", "/api/v1/auth/secondo-fattore/"):
            with self.subTest(url=url):
                risposta = client.get(url)
                self.assertEqual(risposta.status_code, 200, risposta.content)


if __name__ == "__main__":
    unittest.main()
