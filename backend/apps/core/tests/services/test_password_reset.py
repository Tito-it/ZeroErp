# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per endpoint reset password dimenticata.
#        Mock DB e SMTP, compatibile CI senza database reale.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) RequestTests.test_email_trova_la_credenziale_e_spedisce
1b) RequestTests.test_dalla_porta_il_link_parte_dalla_porta — l'url registrato della porta
1c) RequestTests.test_fuori_da_una_porta_il_link_parte_da_frontend_url — solo per l'operatore
1d) RequestTests.test_fuori_da_una_porta_senza_operatore_nessun_link — nessun token, stessa risposta
2) RequestTests.test_con_chiocciola_senza_email_ripiega_sul_nome_utente
2b) RequestTests.test_nome_utente_non_cerca_l_email
2c) RequestTests.test_nessuna_credenziale_utilizzabile_stessa_risposta
3) RequestTests.test_identificativo_vuoto_o_campo_vecchio_non_cerca (anche non testo: 200, mai 500)
4) ValidateTests.test_valid_token
5) ValidateTests.test_invalid_token
2d) RequestTests.test_credenziale_spenta_nel_frattempo_nessuna_email (Q-P26-2)
6) ConfirmViewTests.test_link_che_non_vale_risponde_e_token
7) ConfirmViewTests.test_password_rifiutata_non_consuma — mancante, o diversa dalla conferma
8) ConfirmViewTests.test_token_che_non_e_testo_e_un_400 — anche all'attivazione di una veste
10) HelperTests.test_get_user_uo_id
11) ConfirmViewTests.test_reset_riuscito_verbo_e_sessioni_nella_transazione
12) ConfirmViewTests.test_l_email_di_conferma_scrive_l_ora_dell_azienda — B-6 un-solo-fuso-aziendale
13) ConfirmViewTests.test_l_email_di_conferma_nomina_l_azienda_della_porta (Q-A-EMAIL-1)
14) ConfirmViewTests.test_porta_illeggibile_non_consuma_il_link — il rifiuto prima del verbo, niente email
"""

import json
from unittest import TestCase
from unittest.mock import ANY, MagicMock, patch

from django.contrib.auth.hashers import check_password
from django.db import DatabaseError
from django.test import override_settings
from rest_framework.test import APIRequestFactory

from apps.core.api.password_reset_views import PasswordResetRequestView
from apps.core.api.throttling import PasswordResetRateThrottle
from apps.core.services.service_errors import ServiceError

_TOKEN_SVC = "apps.core.api.password_reset_views._token_service"
_EMAIL_SVC = "apps.core.api.password_reset_views._email_service"
_AUTH_REPO = "apps.core.api.password_reset_views._auth_repo"
_USER_MODEL = "apps.core.api.password_reset_views.User"
_GET_UO = "apps.core.api.password_reset_views._auth_repo.get_unita_organizzativa_id"
_GET_IP = "apps.core.api.password_reset_views.get_client_ip"
_DJANGO_SETTINGS = "django.conf.settings"
_PER_EMAIL = "apps.core.api.password_reset_views.credenziale_per_email"
_PER_NOME = "apps.core.api.password_reset_views.credenziale_per_nome_utente"
_NOME_VIS = "apps.core.api.password_reset_views.nome_visualizzato"
# La porta da cui arriva la richiesta e' del DB (`fn_porta_dell_indirizzo`):
# qui si finge. Senza porta (None) il link parte da `FRONTEND_URL` solo per
# chi ha una veste OPERATORE (`list_vesti_della_porta`, finta anche lei).
_PORTA = "apps.core.api.password_reset_views.porta_della_richiesta"
_NOME_AZIENDA = "apps.core.db.porte_repository.PorteRepository.nome_azienda"
_VESTI = "apps.core.api.password_reset_views._auth_repo.list_vesti_della_porta"


class RequestTests(TestCase):
    """Test per PasswordResetRequestView (richiesta reset), sulla view vera.

    ⭐ Riscritti il 2026-10-06 (L-4): i tre test di prima non chiamavano mai la
    view (uno chiamava a mano il mock che poi verificava), quindi erano verdi
    qualunque cosa facesse il codice.
    """

    def setUp(self) -> None:
        self.enterContext(patch.object(PasswordResetRateThrottle, "allow_request", return_value=True))
        self.token = self.enterContext(patch(_TOKEN_SVC))
        self.token.emetti_reset.return_value = "token123"
        self.email = self.enterContext(patch(_EMAIL_SVC))
        self.enterContext(patch(_GET_UO, return_value=None))
        self.enterContext(patch(_NOME_VIS, return_value="Mario"))
        self.porta = self.enterContext(patch(_PORTA, return_value=None))
        # Di base la credenziale e' di un operatore: fuori porta ha il link.
        self.vesti = self.enterContext(patch(_VESTI, return_value=[{"id": 1}]))

    def _post(self, corpo: dict):
        richiesta = APIRequestFactory().post(
            "/api/v1/auth/password-reset-request/", corpo, format="json",
        )
        risposta = PasswordResetRequestView.as_view()(richiesta)
        # ⛔ Alla risposta pronta non e' ancora successo niente: ricerca, token
        #    ed email vengono dopo, o il tempo direbbe chi esiste (B-6).
        self.token.emetti_reset.assert_not_called()
        self.email.send_email.assert_not_called()
        risposta.close()  # lo fa il server, spedito il corpo
        return risposta

    # Scopo: B-6 — un guasto dopo la risposta resta nel log, e non torna a chi
    # chiede.
    @patch(_PER_EMAIL, side_effect=RuntimeError("giu'"))
    def test_un_guasto_dopo_la_risposta_non_esce(self, _per_email):
        with self.assertLogs("apps.core.api.dopo_la_risposta", "ERROR"):
            risposta = self._post({"identificativo": "mario@test.com"})
        self.assertEqual(risposta.status_code, 200)

    # Scopo: Con l'email (L-4) il link parte verso la credenziale di quell'email.
    @patch(_PER_EMAIL)
    def test_email_trova_la_credenziale_e_spedisce(self, mock_per_email):
        mock_per_email.return_value = MagicMock(id=42, is_active=True, email="mario@test.com")
        risposta = self._post({"identificativo": "  Mario@Test.com "})
        self.assertEqual(risposta.status_code, 200)
        mock_per_email.assert_called_once_with("Mario@Test.com")
        self.assertEqual(self.token.emetti_reset.call_args.args[0], 42)
        self.assertEqual(self.email.send_email.call_args.kwargs["destinatario"], "mario@test.com")

    # Scopo: ⭐ Il cliente che chiede il reset dalla porta della sua azienda
    # riceve il link verso QUELLA porta (brief-db-accessi-area-clienti
    # §5.14.6 punto 4): l'url registrato, mai l'host della richiesta.
    @patch(_PER_EMAIL)
    def test_dalla_porta_il_link_parte_dalla_porta(self, mock_per_email):
        mock_per_email.return_value = MagicMock(id=42, is_active=True, email="mario@test.com")
        self.porta.return_value = {
            "url": "https://www.clienti.azienda.test/rossi", "emittente_soggetto_ruolo_id": 77,
        }
        with override_settings(FRONTEND_URL="https://erp.example"), patch(
            _NOME_AZIENDA, autospec=True, return_value="Rossi Energia Srl",
        ) as nome_azienda:
            self._post({"identificativo": "mario@test.com"})
        nome_azienda.assert_called_once_with(ANY, 77)
        self.assertEqual(
            self.email.send_email.call_args.kwargs["variabili"]["azienda"], "Rossi Energia Srl",
        )
        self.assertEqual(
            self.email.send_email.call_args.kwargs["variabili"]["link"],
            "https://www.clienti.azienda.test/rossi/reset-password/token123",
        )

    # Scopo: Fuori da una porta l'operatore, che non entra da una porta,
    # riceve il link da `FRONTEND_URL`: la sua veste la cerca la regola del
    # login admin.
    @patch(_PER_EMAIL)
    def test_fuori_da_una_porta_il_link_parte_da_frontend_url(self, mock_per_email):
        mock_per_email.return_value = MagicMock(id=42, is_active=True, email="mario@test.com")
        with override_settings(FRONTEND_URL="https://erp.example"):
            self._post({"identificativo": "mario@test.com"})
        self.vesti.assert_called_once_with(42, "admin", "")
        self.assertEqual(
            self.email.send_email.call_args.kwargs["variabili"]["link"],
            "https://erp.example/reset-password/token123",
        )
        self.assertEqual(self.email.send_email.call_args.kwargs["variabili"]["azienda"], "ZeroErp")

    # Scopo: ⛔ Nessuna porta, nessun link (§5.14.6 punto 4): chi non ha una
    # veste OPERATORE e chiede il reset fuori dalle porte non riceve niente —
    # ne' token ne' mail — e la risposta e' la stessa di chi non esiste.
    # ⚠️ Fino alla verifica del 2026-12-04 riceveva il link da `FRONTEND_URL`.
    @patch(_PER_EMAIL)
    def test_fuori_da_una_porta_senza_operatore_nessun_link(self, mock_per_email):
        mock_per_email.return_value = MagicMock(id=42, is_active=True, email="cliente@test.com")
        self.vesti.return_value = []
        risposta = self._post({"identificativo": "cliente@test.com"})
        self.assertEqual(risposta.status_code, 200)
        self.assertIn("Se l'utente esiste", json.loads(risposta.content)["data"]["message"])
        self.token.emetti_reset.assert_not_called()
        self.email.send_email.assert_not_called()

    # Scopo: Una «@» che non e' l'email di nessuno si cerca come nome utente:
    # il modello non vieta una «@» nel nome utente.
    @patch(_PER_NOME)
    @patch(_PER_EMAIL, return_value=None)
    def test_con_chiocciola_senza_email_ripiega_sul_nome_utente(self, _per_email, mock_per_nome):
        mock_per_nome.return_value = MagicMock(id=7, is_active=True, email="a@b.it")
        self._post({"identificativo": "nome@utente"})
        mock_per_nome.assert_called_once_with("nome@utente")
        self.assertEqual(self.token.emetti_reset.call_args.args[0], 7)

    # Scopo: Senza «@» e' un nome utente: l'email non si cerca nemmeno.
    @patch(_PER_NOME)
    @patch(_PER_EMAIL)
    def test_nome_utente_non_cerca_l_email(self, mock_per_email, mock_per_nome):
        mock_per_nome.return_value = MagicMock(id=9, is_active=True, email="m@x.it")
        self._post({"identificativo": "mario"})
        mock_per_email.assert_not_called()
        mock_per_nome.assert_called_once_with("mario")
        self.assertEqual(self.token.emetti_reset.call_args.args[0], 9)

    # Scopo: Credenziale sconosciuta, spenta o senza email: stessa risposta, niente token.
    @patch(_PER_NOME)
    @patch(_PER_EMAIL, return_value=None)
    def test_nessuna_credenziale_utilizzabile_stessa_risposta(self, _per_email, mock_per_nome):
        casi = (None, MagicMock(id=1, is_active=False, email="x@y.it"), MagicMock(id=2, is_active=True, email=""))
        risposte = set()
        for utente in casi:
            mock_per_nome.return_value = utente
            risposte.add(self._post({"identificativo": "chiunque"}).content)
        self.token.emetti_reset.assert_not_called()
        self.email.send_email.assert_not_called()
        self.assertEqual(len(risposte), 1)

    # Scopo: Q-P26-2 — la credenziale si spegne fra la ricerca e il verbo, che
    # non emette: nessuna email, e la risposta di sempre.
    @patch(_PER_EMAIL)
    def test_credenziale_spenta_nel_frattempo_nessuna_email(self, mock_per_email):
        mock_per_email.return_value = MagicMock(id=42, is_active=True, email="mario@test.com")
        self.token.emetti_reset.return_value = None
        risposta = self._post({"identificativo": "mario@test.com"})
        self.assertEqual(risposta.status_code, 200)
        self.assertIn("Se l'utente esiste", json.loads(risposta.content)["data"]["message"])
        self.email.send_email.assert_not_called()

    # Scopo: Il campo vecchio (`username`) non e' piu' il contratto, e un valore
    # che non e' testo vale come assente: stessa risposta, nessuna ricerca.
    @patch(_PER_NOME)
    @patch(_PER_EMAIL)
    def test_identificativo_vuoto_o_campo_vecchio_non_cerca(self, mock_per_email, mock_per_nome):
        for corpo in ({}, {"identificativo": "   "}, {"identificativo": 123}, {"username": "mario"}):
            self.assertEqual(self._post(corpo).status_code, 200)
        mock_per_email.assert_not_called()
        mock_per_nome.assert_not_called()
        self.token.emetti_reset.assert_not_called()


class ValidateTests(TestCase):
    """Test per PasswordResetValidateView (verifica token)."""

    def _valida(self, vale: bool) -> dict:
        from apps.core.api.password_reset_views import PasswordResetValidateView

        with patch(_TOKEN_SVC) as mock_token:
            mock_token.reset_vale.return_value = vale
            risposta = PasswordResetValidateView.as_view()(APIRequestFactory().post(
                "/api/v1/auth/password-reset-validate/", {"token": "tok"}, format="json",
            ))
            mock_token.reset_vale.assert_called_once_with("tok")
        self.assertEqual(risposta.status_code, 200)
        return json.loads(risposta.content)["data"]

    # Scopo: Verifica che token valido ritorni valid=true.
    def test_valid_token(self):
        self.assertEqual(self._valida(True), {"valid": True})

    # Scopo: Verifica che token invalido ritorni valid=false, col messaggio.
    def test_invalid_token(self):
        corpo = self._valida(False)
        self.assertIs(corpo["valid"], False)
        self.assertIn("non valido", corpo["message"])


class ConfirmViewTests(TestCase):
    """La view di conferma, coi verbi del DB finti (sul DB vero:
    `core/tests/db/test_token_veste_db`)."""

    def setUp(self) -> None:
        self.enterContext(patch(
            "apps.core.api.throttling.ConfermaTokenRateThrottle.allow_request", return_value=True,
        ))
        self.tx = self.enterContext(patch("apps.core.api.password_reset_views.transaction"))
        self.tx.atomic.return_value.__exit__.return_value = False
        self.blocca = self.enterContext(patch("apps.core.api.password_reset_views.blocca_token_sessioni"))
        self.enterContext(patch("apps.core.services.auth_helpers.validate_password"))
        self.user = self.enterContext(patch(_USER_MODEL))
        self.user.objects.filter.return_value.first.return_value = MagicMock(
            id=42, email="m@x.it", first_name="M", username="m",
        )
        self.email = self.enterContext(patch(_EMAIL_SVC))
        self.porta = self.enterContext(patch(_PORTA, return_value=None))
        repo = self.enterContext(patch(_AUTH_REPO))
        repo.get_unita_organizzativa_id.return_value = None
        self.enterContext(patch(_GET_IP, return_value="192.168.1.1"))
        self.token = self.enterContext(patch(_TOKEN_SVC))
        self.token.credenziale_del_reset.return_value = 42

    def _conferma(self, password: str = "Nuova-2026!x", conferma: str | None = None):
        from apps.core.api.password_reset_views import PasswordResetConfirmView

        richiesta = APIRequestFactory().post(
            "/api/v1/auth/password-reset-confirm/",
            {"token": "tok", "new_password": password,
             "new_password_confirm": password if conferma is None else conferma},
            format="json",
        )
        return PasswordResetConfirmView.as_view()(richiesta)

    # Scopo: Reset riuscito → il verbo (password cifrata, mai in chiaro) e la
    # chiusura delle sessioni, dentro la stessa transazione: se la chiusura
    # fallisce, il reset si annulla.
    def test_reset_riuscito_verbo_e_sessioni_nella_transazione(self):
        ordine = MagicMock()
        self.tx.atomic.return_value.__enter__.side_effect = lambda: ordine.entra()
        self.tx.atomic.return_value.__exit__.side_effect = lambda *a: ordine.esce() and False
        self.token.conferma_reset.side_effect = lambda *a, **k: ordine.verbo()
        self.blocca.side_effect = lambda *a: ordine.sessioni()

        risposta = self._conferma()

        self.assertEqual(risposta.status_code, 200, risposta.content)
        self.assertEqual([c[0] for c in ordine.mock_calls][:4], ["entra", "verbo", "sessioni", "esce"])
        self.assertEqual(self.token.conferma_reset.call_args.args, ("tok",))
        kwargs = self.token.conferma_reset.call_args.kwargs
        self.assertTrue(check_password("Nuova-2026!x", kwargs["password_hash"]))
        self.assertEqual(kwargs["ip"], "192.168.1.1")
        self.blocca.assert_called_once_with(42)

    # Scopo: Il link che non vale e' il rifiuto del DB, `E_TOKEN`, e non si
    # tocca niente.
    def test_link_che_non_vale_risponde_e_token(self):
        self.token.credenziale_del_reset.side_effect = DatabaseError("E_TOKEN")
        risposta = self._conferma()
        self.assertEqual(risposta.status_code, 400, risposta.content)
        self.assertEqual(json.loads(risposta.content)["error"]["code"], "E_TOKEN")
        self.token.conferma_reset.assert_not_called()
        self.blocca.assert_not_called()

    # Scopo: Una password mancante o diversa dalla conferma non brucia il link.
    def test_password_rifiutata_non_consuma(self):
        for password, conferma in (("", ""), ("nuova123", "diversa456")):
            with self.subTest(password=password):
                risposta = self._conferma(password, conferma)
                self.assertEqual(risposta.status_code, 400, risposta.content)
                self.assertEqual(json.loads(risposta.content)["error"]["code"], "E_RESET_PASSWORD")
        self.token.conferma_reset.assert_not_called()

    # Scopo: Un token che non e' testo e' un 400 sul campo, per il reset e per
    # l'attivazione di una veste. Fino al 2026-12-10 era un 500 (`.strip()` su
    # un numero o una lista), su due endpoint pubblici.
    def test_token_che_non_e_testo_e_un_400(self):
        from apps.core.api.attivazione_view import AttivazioneView
        from apps.core.api.password_reset_views import PasswordResetConfirmView

        for view, codice in (
            (PasswordResetConfirmView, "E_RESET_PASSWORD"), (AttivazioneView, "E_ATTIVAZIONE"),
        ):
            for token in (123, ["x"], {"a": 1}, True):
                with self.subTest(view=view.__name__, token=token):
                    risposta = view.as_view()(APIRequestFactory().post(
                        "/x/", {"token": token, "new_password": "a", "new_password_confirm": "a"},
                        format="json",
                    ))
                    self.assertEqual(risposta.status_code, 400, risposta.content)
                    self.assertEqual(json.loads(risposta.content)["error"]["code"], codice)
        self.token.credenziale_del_reset.assert_not_called()

    # Scopo: B-6. L'ora del cambio nell'email e' quella dell'AZIENDA: le 23:30
    # UTC del 14 settembre sono le 01:30 del 15 a Roma. Fino al 2026-10-09
    # l'email scriveva l'ora UTC.
    def test_l_email_di_conferma_scrive_l_ora_dell_azienda(self):
        from datetime import UTC, datetime

        from apps.core.services.fuso_aziendale import fuso_aziendale_forzato

        with fuso_aziendale_forzato("Europe/Rome"), patch(
            "django.utils.timezone.now", return_value=datetime(2026, 9, 14, 23, 30, tzinfo=UTC),
        ):
            risposta = self._conferma()

        self.assertEqual(risposta.status_code, 200, risposta.content)
        variabili = self.email.send_email.call_args.kwargs["variabili"]
        self.assertEqual(variabili["data_cambio"], "15-09-2026 01:30")

    # Scopo: Q-A-EMAIL-1. La conferma chiesta dalla porta di un'azienda la nomina.
    def test_l_email_di_conferma_nomina_l_azienda_della_porta(self):
        self.porta.return_value = {"url": "https://x.test/rossi", "emittente_soggetto_ruolo_id": 77}
        with patch(_NOME_AZIENDA, autospec=True, return_value="Rossi Energia Srl"):
            risposta = self._conferma()
        self.assertEqual(risposta.status_code, 200, risposta.content)
        self.assertEqual(self.email.send_email.call_args.kwargs["variabili"]["azienda"], "Rossi Energia Srl")

    # Scopo: ⛔ Un percorso di pagina sbagliato ferma la conferma PRIMA di
    # consumare il link: non fa sparire l'avviso del cambio password.
    def test_porta_illeggibile_non_consuma_il_link(self):
        self.porta.side_effect = ServiceError(
            code="E_AUTH_CHIAMATA_NON_VALIDA", message="percorso della pagina non valido",
        )
        risposta = self._conferma()
        self.assertEqual(risposta.status_code, 500, risposta.content)
        self.token.conferma_reset.assert_not_called()
        self.email.send_email.assert_not_called()


class HelperTests(TestCase):
    """Test per funzioni helper."""

    # Scopo: Verifica get_unita_organizzativa_id dal repository.
    @patch("apps.core.db.auth_repository.connection")
    def test_get_user_uo_id(self, mock_conn):
        mock_cursor = MagicMock()
        mock_cursor.fetchone.return_value = (5,)
        mock_conn.cursor.return_value.__enter__ = MagicMock(return_value=mock_cursor)
        mock_conn.cursor.return_value.__exit__ = MagicMock(return_value=False)

        from apps.core.db.auth_repository import AuthRepository
        result = AuthRepository().get_unita_organizzativa_id(42)
        self.assertEqual(result, 5)
