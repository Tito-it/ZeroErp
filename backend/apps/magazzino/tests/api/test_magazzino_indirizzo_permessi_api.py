# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La scelta dell'indirizzo di un magazzino chiede LETTURA su
#        `anagrafiche.indirizzo` (D-SO-16, brief-db-be-fe-permessi-sotto-oggetti
#        §5.8), dal percorso reale (URL -> catena dei permessi -> view).
# Note: I livelli si mettono nella cache dei permessi della richiesta, al posto
#       del database: la catena e il BB sono quelli veri. Si mocka il service.
# ------------------------------------------------------------

"""
Indice test (1..2):
 1. test_la_scelta_segue_la_lettura_sull_indirizzo
 2. test_un_patch_senza_indirizzo_non_lo_chiede
"""

import json
from unittest.mock import patch

from django.core.cache import cache as cache_django

from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests._helpers.operatore_di_prova import operatore_di_prova

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_PERMESSI = "apps.core.api.permissions"
_SVC = "apps.magazzino.api.views_anagrafiche.svc"
_LISTA = "/api/v1/magazzino/magazzini/"
_NUOVO = {"codice": "MAG", "descrizione": "Deposito", "indirizzo_dettaglio_id": 5}
# (metodo, percorso, funzione del service, corpo con l'indirizzo)
_SCELTE = (
    ("post", _LISTA, "crea_magazzino", _NUOVO),
    ("patch", f"{_LISTA}3/", "aggiorna_magazzino", {"indirizzo_dettaglio_id": 5}),
)


class MagazzinoIndirizzoPermessiApiTests(JwtMockedApiTest):

    # Scopo: la chiamata di un operatore con TUTTO sul magazzino e `livello` su
    #        `anagrafiche.indirizzo`; torna la risposta e il mock del service.
    def _chiama(self, metodo: str, percorso: str, funzione: str, corpo: dict, livello: str):
        cache_django.clear()  # la stessa Idempotency-Key a ogni giro
        livelli = {
            "is_super_admin": False,
            "ruolo_applicativo": "OPERATORE",
            "area:magazzino": "TUTTO",
            "oggetto:anagrafiche.indirizzo": livello,
        }
        with (
            patch(_AUTH, return_value=(operatore_di_prova(user_id=7), None)),
            patch(f"{_PERMESSI}.ZeroERPPermission._get_cache", return_value=livelli),
            patch(f"{_SVC}.{funzione}", return_value={"id": 3}) as service,
        ):
            resp = getattr(self.client, metodo)(
                percorso, data=json.dumps(corpo), content_type="application/json",
                HTTP_IDEMPOTENCY_KEY="test-key-0001",
            )
        return resp, service

    # 1.
    def test_la_scelta_segue_la_lettura_sull_indirizzo(self):
        for scelta in _SCELTE:
            for livello in ("TUTTO", "LETTURA"):
                with self.subTest(metodo=scelta[0], livello=livello):
                    resp, service = self._chiama(*scelta, livello)
                    self.assertEqual(resp.status_code, 200, resp.content)
                    service.assert_called_once()
            with self.subTest(metodo=scelta[0], livello="BLOCCATO"):
                resp, service = self._chiama(*scelta, "BLOCCATO")
                self.assertEqual(resp.status_code, 403, resp.content)
                self.assertEqual(resp.json()["error"]["code"], "E_PERMESSO_NEGATO")
                service.assert_not_called()

    # 2. Chi ha gli indirizzi bloccati modifica il resto del magazzino.
    def test_un_patch_senza_indirizzo_non_lo_chiede(self):
        resp, service = self._chiama(
            "patch", f"{_LISTA}3/", "aggiorna_magazzino", {"descrizione": "Nuova"}, "BLOCCATO",
        )
        self.assertEqual(resp.status_code, 200, resp.content)
        service.assert_called_once_with(3, {"descrizione": "Nuova"})
