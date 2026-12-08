# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La domanda d'iscrizione da se' senza provenienza si rifiuta PRIMA del
#        service: l'IP e' la chiave del freno del DB, e la view lo legge col BB
#        `provenienza_obbligatoria` (fail-closed, come il login).
# Note: statico, nessun DB. Si patcha `get_client_ip` nel suo modulo, come
#       chiede il catalogo BB; il service e' finto: non deve essere chiamato.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_senza_provenienza_la_domanda_e_rifiutata — IP non ricavabile: il rifiuto
   `E_AUTH_CHIAMATA_NON_VALIDA`, il service non parte
2) test_con_provenienza_il_service_la_riceve — l'IP arriva al service com'e'
"""
from __future__ import annotations

import json
import unittest
from unittest.mock import patch

from rest_framework.test import APIRequestFactory

from apps.anagrafiche.api.views_iscrizione import IscrizioneDomandaView

_IP = "198.51.100.40"


class IscrizioneProvenienzaTests(unittest.TestCase):
    def setUp(self) -> None:
        throttle = patch.object(IscrizioneDomandaView, "throttle_classes", [])
        throttle.start()
        self.addCleanup(throttle.stop)
        servizio = patch("apps.anagrafiche.api.views_iscrizione.IscrizioneService")
        self.service = servizio.start()
        self.addCleanup(servizio.stop)
        self.service.return_value.registra.return_value = {"message": "ok"}

    def _post(self, ip: str | None):
        richiesta = APIRequestFactory().post(
            "/api/v1/auth/iscrizione/", {"email": "a@example.invalid"}, format="json",
        )
        with patch("apps.core.services.request_context.get_client_ip", return_value=ip):
            return IscrizioneDomandaView.as_view()(richiesta)

    def test_senza_provenienza_la_domanda_e_rifiutata(self) -> None:
        risposta = self._post(None)
        corpo = json.loads(risposta.content)
        self.assertEqual("E_AUTH_CHIAMATA_NON_VALIDA", corpo["error"]["code"], corpo)
        self.service.return_value.registra.assert_not_called()

    def test_con_provenienza_il_service_la_riceve(self) -> None:
        risposta = self._post(_IP)
        self.assertEqual(200, risposta.status_code, risposta.content)
        self.assertEqual(_IP, self.service.return_value.registra.call_args.kwargs["provenienza"])
