# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il flag del cambio password nella risposta del login.
#        Mock DB, compatibile CI senza database reale. Il blocco della
#        navigazione con la password da cambiare e' il cancello degli
#        obblighi: test_cancello_obblighi.py.
# Note: Le validazioni del cambio password stanno in
#       test_change_password_token_veste.py, sulla view vera. Fino al
#       2026-10-03 qui c'erano quattro test che chiamavano `ErrorManager.require`
#       a mano, senza la view: verdi anche con la verifica tolta. Ritirati.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) AuthViewTests.test_login_adds_password_change_flag
2) AuthViewTests.test_login_no_flag_when_not_required
"""

from unittest import TestCase
from unittest.mock import MagicMock, patch


_AUTH_REPO = "apps.core.db.auth_repository.AuthRepository"
# Dal 2026-11-28 (B5) il serializer consegna le vesti e la sessione la emette
# `apri_sessione` col BB `emetti_refresh_veste`: e' lui che si finge. Fino a
# quel giorno qui si fingeva `_extract_claims`, che il login non usa piu'.
_EMETTI = "apps.core.api.auth_views.emetti_refresh_veste"
_VESTE = {"id": 7, "soggetto_ruolo_id": 70, "ruolo_applicativo": "OPERATORE", "denominazione": "Alfa"}


# Scopo: Il refresh di una sessione nuova, finto: `sid`, stringa e access.
def _refresh_finto() -> MagicMock:
    token = MagicMock()
    token.__getitem__.side_effect = lambda k: "sid-123" if k == "sid" else None
    token.__str__.return_value = "tok.refresh"
    token.access_token.__str__.return_value = "tok.access"
    return token


class AuthViewTests(TestCase):
    """Test che il login aggiunga il flag password_change_required."""

    # Il login chiede la provenienza (IP fidato): qui si fissa, la request e'
    # un MagicMock. La regola dell'IP e' provata in test_request_context.
    def setUp(self):
        patcher = patch("apps.core.services.request_context.get_client_ip", return_value="203.0.113.7")
        patcher.start()
        self.addCleanup(patcher.stop)
        # Il login legge il device del secondo fattore dopo la password:
        # nessun device. ⛔ `unittest.TestCase`: senza, andrebbe al DB vero.
        device = patch("apps.core.api.auth_views._secondo_fattore_repo")
        device.start().get_device.return_value = {"stato": "ASSENTE"}
        self.addCleanup(device.stop)

    # Scopo: Il login con una sola veste, password giusta, senza secondo
    #        fattore: la risposta della sessione aperta.
    def _login(self):
        from apps.core.api.auth_views import AdminTokenView

        # Password giusta: il serializer consegna una sola veste, cosi' la
        # sessione si apre subito (con piu' vesti c'e' la scelta, senza flag).
        mock_response = MagicMock()
        mock_response.status_code = 200
        mock_response.data = {"vesti": [_VESTE], "impronta": "impronta"}

        with patch.object(AdminTokenView, '_find_user', return_value=MagicMock(id=42, username="test")), \
                patch('apps.core.api.auth_views.TokenObtainPairView.post', return_value=mock_response), \
                patch(_EMETTI, return_value=_refresh_finto()), \
                patch('apps.core.api.auth_views.lucchetto_sessioni'), \
                patch('apps.core.api.auth_views.richiedi_credenziale_non_bloccata'), \
                patch('apps.core.api.auth_views.password_invariata', return_value=True), \
                patch('apps.core.api.auth_views.set_jwt_gucs', return_value=True), \
                patch('apps.core.api.auth_views.session_audit_service'):
            request = MagicMock()
            request.data = {"username": "test"}
            return AdminTokenView().post(request)

    # Scopo: Verifica che la response del login includa il flag se attivo.
    @patch(f"{_AUTH_REPO}.get_deve_cambiare_password", return_value=True)
    @patch(f"{_AUTH_REPO}.registra_tentativo_login", return_value={"bloccato": False})
    @patch(f"{_AUTH_REPO}.check_blocco_login")
    def test_login_adds_password_change_flag(self, mock_blocco, mock_tentativo, mock_flag):
        result = self._login()

        mock_flag.assert_called_once_with(42)
        self.assertEqual(result.data["access"], "tok.access")
        self.assertTrue(result.data.get("password_change_required"))

    # Scopo: Verifica che il flag NON sia presente se non richiesto.
    @patch(f"{_AUTH_REPO}.get_deve_cambiare_password", return_value=False)
    @patch(f"{_AUTH_REPO}.registra_tentativo_login", return_value={"bloccato": False})
    @patch(f"{_AUTH_REPO}.check_blocco_login")
    def test_login_no_flag_when_not_required(self, mock_blocco, mock_tentativo, mock_flag):
        result = self._login()

        mock_flag.assert_called_once_with(42)
        self.assertEqual(result.data["access"], "tok.access")
        self.assertNotIn("password_change_required", result.data)
