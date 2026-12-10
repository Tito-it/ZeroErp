# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per TokenService — mock DB,
#        compatibile CI senza database reale. I verbi del DB si provano in
#        `core/tests/db/test_token_veste_db`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) TokenServiceTests.test_emetti_reset_rende_il_token_e_manda_l_hash
2) TokenServiceTests.test_emetti_reset_credenziale_spenta_nessun_token
3) TokenServiceTests.test_reset_vale_solo_e_token_vuol_dire_no
4) TokenServiceTests.test_conferma_reset_manda_l_hash_e_la_password_cifrata
5) TokenServiceTests.test_emetti_invito_sulla_veste
6) TokenServiceTests.test_invito_del_token
7) TokenServiceTests.test_hash_deterministico
"""

from datetime import datetime, timedelta, timezone
from unittest import TestCase
from unittest.mock import patch

from django.db import DatabaseError

from apps.core.services.token_service import TokenService

_SVC = "apps.core.services.token_service"
_REPO = f"{_SVC}.TokenRepository"


class TokenServiceTests(TestCase):

    # Scopo: La scadenza e' un istante col fuso, fra `ore` ore.
    def _fra(self, scadenza: datetime, ore: int) -> None:
        attesa = datetime.now(timezone.utc) + timedelta(hours=ore)
        self.assertLess(abs(scadenza - attesa), timedelta(minutes=1))

    # Scopo: Il token in chiaro torna a chi chiama (64 caratteri), al verbo
    # arriva il suo hash.
    @patch(_REPO, autospec=True)
    def test_emetti_reset_rende_il_token_e_manda_l_hash(self, MockRepo):
        repo = MockRepo.return_value
        repo.emetti_reset_password.return_value = True
        token = TokenService().emetti_reset(42, scadenza_ore=1, meta={"richiesto_da": "self-service"})
        assert token is not None
        self.assertEqual(len(token), 64)
        kwargs = repo.emetti_reset_password.call_args.kwargs
        self.assertEqual(kwargs["auth_user_id"], 42)
        self.assertEqual(kwargs["token_hash"], TokenService.hash_di(token))
        self.assertEqual(kwargs["meta"], {"richiesto_da": "self-service"})
        self._fra(kwargs["scadenza"], 1)

    # Scopo: Il verbo dice `false` (credenziale spenta): nessun token da spedire.
    @patch(_REPO, autospec=True)
    def test_emetti_reset_credenziale_spenta_nessun_token(self, MockRepo):
        MockRepo.return_value.emetti_reset_password.return_value = False
        self.assertIsNone(TokenService().emetti_reset(42, scadenza_ore=1))

    # Scopo: Solo `E_TOKEN` vuol dire «il link non vale»; un altro errore del
    # DB risale, e non si traveste da link scaduto.
    @patch(f"{_SVC}.transaction")
    @patch(_REPO, autospec=True)
    def test_reset_vale_solo_e_token_vuol_dire_no(self, MockRepo, mock_tx):
        mock_tx.atomic.return_value.__exit__.return_value = False
        repo = MockRepo.return_value
        repo.reset_del_token.return_value = 42
        self.assertIs(TokenService().reset_vale("tok"), True)
        repo.reset_del_token.assert_called_once_with(TokenService.hash_di("tok"))
        repo.reset_del_token.side_effect = DatabaseError("E_TOKEN")
        self.assertIs(TokenService().reset_vale("tok"), False)
        repo.reset_del_token.side_effect = DatabaseError("permission denied")
        with self.assertRaises(DatabaseError):
            TokenService().reset_vale("tok")

    @patch(_REPO, autospec=True)
    def test_conferma_reset_manda_l_hash_e_la_password_cifrata(self, MockRepo):
        repo = MockRepo.return_value
        repo.conferma_reset_password.return_value = 42
        self.assertEqual(
            TokenService().conferma_reset("tok", password_hash="cifrata", ip="192.168.1.1"), 42,
        )
        repo.conferma_reset_password.assert_called_once_with(
            token_hash=TokenService.hash_di("tok"), password_hash="cifrata", ip="192.168.1.1",
        )

    @patch(_REPO, autospec=True)
    def test_emetti_invito_sulla_veste(self, MockRepo):
        repo = MockRepo.return_value
        token = TokenService().emetti_invito(700, tipo="INVITO_PORTALE", scadenza_ore=72, meta={"entita": "X"})
        kwargs = repo.emetti_invito_veste.call_args.kwargs
        self.assertEqual((kwargs["identita_id"], kwargs["tipo"]), (700, "INVITO_PORTALE"))
        self.assertEqual(kwargs["token_hash"], TokenService.hash_di(token))
        self.assertEqual(kwargs["meta"], {"entita": "X"})
        self._fra(kwargs["scadenza"], 72)

    @patch(_REPO, autospec=True)
    def test_invito_del_token(self, MockRepo):
        repo = MockRepo.return_value
        repo.invito_del_token.return_value = {
            "auth_user_id": 42, "identita_id": 700, "tipo": "INVITO_PORTALE",
        }
        tipi = ("INVITO_PORTALE", "ATTIVAZIONE_PORTALE_CROSS")
        self.assertEqual(TokenService().invito_del_token("tok", tipi), (42, 700, "INVITO_PORTALE"))
        repo.invito_del_token.assert_called_once_with(TokenService.hash_di("tok"), list(tipi))
        repo.invito_del_token.return_value = None
        self.assertIsNone(TokenService().invito_del_token("tok", tipi))

    # Scopo: Verifica che hash sia deterministico (stesso input = stesso output).
    def test_hash_deterministico(self):
        h1 = TokenService.hash_di("test_token")
        self.assertEqual(h1, TokenService.hash_di("test_token"))
        self.assertEqual(len(h1), 64)
