# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte delle tre specializzazioni semplici — `/anagrafiche/vettori/`,
#        `/pagamenti/psp/` e `/anagrafiche/resellers/` — sulle basi del BB: lista, dettaglio, nascita e
#        PATCH arrivano al service della specializzazione GIUSTA, con
#        l'argomento di rotta che la base si aspetta.
#        Mock del service e JWT auth, nessun accesso DB.
# ------------------------------------------------------------

"""
Indice test (per vettori, PSP e reseller, in subTest):
 1) test_lista — GET lista paginata, col service della sua specializzazione
 2) test_dettaglio — GET dettaglio con l'id della rotta
 3) test_nascita — POST col corpo al service
 4) test_patch — PATCH col corpo e l'id della rotta
 5) test_export_filtro_attivo — la lista della sorgente, e l'etichetta del
    filtro `attivo` e' quella delle celle (`format_bool`), non un letterale
"""

import json
from unittest.mock import Mock, patch

from django.core.cache import cache

from apps.core.tests._helpers.jwt_mock import ClientApi, JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_SVC = "apps.anagrafiche.api.views_specializzazioni.SpecializzazioniService"
_EXPORT = "apps.anagrafiche.api.views_specializzazioni.build_export_response"

_ROTTE = (
    ("/api/v1/anagrafiche/vettori/", "Vettore"),
    ("/api/v1/pagamenti/psp/", "PSP"),
    ("/api/v1/anagrafiche/resellers/", "Reseller"),
)
_LISTE = {
    "Vettore": "anagrafiche.vettori",
    "PSP": "pagamenti.psp",
    "Reseller": "anagrafiche.resellers",
}


class TestSpecializzazioniApi(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        self.client = ClientApi()
        # La cache del throttle e' condivisa dalla suite (vedi test_fornitori_api).
        cache.clear()

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_lista(self, mock_svc_cls, _auth):
        mock_svc_cls.return_value.lista.return_value = ([{"id": 1, "codice": "X-1"}], 1)
        for base, nome in _ROTTE:
            with self.subTest(rotta=base):
                resp = self.client.get(base, {"attivo": "true"})
                self.assertEqual(resp.status_code, 200)
                self.assertEqual(resp.json()["data"]["count"], 1)
                self.assertEqual(mock_svc_cls.call_args.args[0].nome, nome)
                self.assertIs(mock_svc_cls.return_value.lista.call_args.kwargs["attivo"], True)

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_dettaglio(self, mock_svc_cls, _auth):
        mock_svc_cls.return_value.dettaglio.return_value = {"id": 7, "codice": "X-7"}
        for base, nome in _ROTTE:
            with self.subTest(rotta=base):
                resp = self.client.get(f"{base}7/")
                self.assertEqual(resp.status_code, 200)
                self.assertEqual(resp.json()["data"]["codice"], "X-7")
                mock_svc_cls.return_value.dettaglio.assert_called_with(7)
                self.assertEqual(mock_svc_cls.call_args.args[0].nome, nome)

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_nascita(self, mock_svc_cls, _auth):
        mock_svc_cls.return_value.crea.return_value = {"id": 3, "soggetto_ruolo_id": 30}
        corpo = {"soggetto_id": "019bac81-3f96-7ce8-a086-7e0bd0a2fec1", "descrizione": "D"}
        for base, _nome in _ROTTE:
            with self.subTest(rotta=base):
                resp = self.client.post(base, data=json.dumps(corpo), content_type="application/json")
                self.assertEqual(resp.status_code, 200)
                self.assertEqual(resp.json()["data"]["id"], 3)
                self.assertEqual(mock_svc_cls.return_value.crea.call_args.args[0], corpo)

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_SVC)
    def test_patch(self, mock_svc_cls, _auth):
        mock_svc_cls.return_value.aggiorna.return_value = {"updated": True}
        for base, _nome in _ROTTE:
            with self.subTest(rotta=base):
                resp = self.client.patch(
                    f"{base}7/", data=json.dumps({"attivo": False}), content_type="application/json",
                )
                self.assertEqual(resp.status_code, 200)
                mock_svc_cls.return_value.aggiorna.assert_called_with(7, {"attivo": False})

    @patch(_AUTH, return_value=(Mock(), None))
    @patch(_EXPORT)
    @patch(_SVC)
    def test_export_filtro_attivo(self, mock_svc_cls, mock_export, _auth):
        from django.http import HttpResponse

        from apps.core.services.locale_formatters import BOOL_FALSE_LABEL, BOOL_TRUE_LABEL

        mock_svc_cls.return_value.lista.return_value = ([], 0)
        mock_export.return_value = HttpResponse(b"x", content_type="text/csv")
        for base, nome in _ROTTE:
            for valore, etichetta in (("true", BOOL_TRUE_LABEL), ("false", BOOL_FALSE_LABEL)):
                with self.subTest(rotta=base, attivo=valore):
                    resp = self.client.get(f"{base}export/", {"attivo": valore})
                    self.assertEqual(resp.status_code, 200)
                    kwargs = mock_export.call_args.kwargs
                    self.assertEqual(kwargs["lista_codice"], _LISTE[nome])
                    self.assertEqual(kwargs["filtri_applicati"], {"Attivo": etichetta})
            with self.subTest(rotta=base, attivo=None):
                self.client.get(f"{base}export/")
                self.assertEqual(mock_export.call_args.kwargs["filtri_applicati"], {})
