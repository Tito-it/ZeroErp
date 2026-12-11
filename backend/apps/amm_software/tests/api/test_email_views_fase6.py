# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari API Fase 6 — capability test connessione SMTP
#        + sanitizzazione preview template email.
#        Mock EmailRepository/EmailDispatchService, no DB.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_detail_account_inactive_can_test_false — account non attivo → can_test=false + reason inactive
 2) test_detail_account_no_password_can_test_false — host SMTP reale ma no password → can_test=false + reason no_password
 3) test_detail_account_active_with_password_can_test_true — happy path → can_test=true, reason None
 4) test_detail_account_console_mode_can_test_true — host vuoto/placeholder → can_test=true (console mode)
 5) test_detail_strips_meta_and_has_smtp_password — campi grezzi rimossi, last_test_* presenti
 6) test_test_endpoint_persists_outcome_success — POST test SMTP success → meta updated SUCCESS
 7) test_test_endpoint_persists_outcome_failed — POST test SMTP failed → meta updated FAILED
 8) test_test_endpoint_returns_enriched_payload — response include can_test + last_test_*
 9) test_test_endpoint_account_not_found — POST con id inesistente → ServiceError
10) test_preview_sanitizes_corpo_html — script/event handler/javascript: rimossi dalla preview
11) test_preview_oggetto_not_sanitized — oggetto e' testo plain, render_template ma no sanitize
12) test_patch_payload_del_drawer_passa — PATCH account col payload reale del drawer → update_account
13) test_patch_chiave_estranea_rifiutata — PATCH account con chiave fuori contratto → 400 E_EMAIL_ADMIN
14) test_patch_template_payload_del_drawer_passa — PATCH template col payload reale del drawer
15) test_patch_template_chiave_estranea_rifiutata — PATCH template con chiave fuori contratto → 400
16) test_create_account_payload_del_drawer_passa — POST account col payload del drawer → create_account
17) test_create_account_chiave_estranea_rifiutata — POST account fuori contratto → 400, prima scartata
18) test_create_template_passa — POST template con le chiavi del contratto → create_template
19) test_create_template_chiave_estranea_rifiutata — POST template fuori contratto → 400
20) test_account_inesistente_e_404_da_ogni_verbo — dettaglio, modifica, test → E_EMAIL_ACCOUNT_NOT_FOUND
21) test_template_inesistente_e_404_da_ogni_verbo — dettaglio, modifica, anteprima → E_EMAIL_TEMPLATE_NOT_FOUND
22) test_log_inesistente_e_404 — dettaglio log → E_EMAIL_LOG_NOT_FOUND
23) test_le_liste_admin_portano_anche_le_righe_spente — lista account e template → attivo_only=False
24) test_campo_di_testo_non_stringa_e_un_400 — account e template, creazione e modifica: 400 col campo, niente scrittura
25) test_patch_account_testo_svuotato — svuotato resta `""`, il Reply-To diventa NULL
"""

import json
from unittest import TestCase
from unittest.mock import MagicMock, patch

from apps.amm_software.api.email_views import (
    EmailAccountDetailView,
    EmailAccountListView,
    EmailAccountTestView,
    EmailTemplateDetailView,
    EmailTemplateListView,
    EmailLogDetailView,
    EmailTemplatePreviewView,
)
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.services.error_manager import ServiceError


def _admin_request(method: str = "GET", body: dict | None = None) -> MagicMock:
    request = MagicMock()
    request.method = method
    user = MagicMock()
    user.id = 99
    user.is_authenticated = True
    user.is_superuser = True
    request.user = user
    request.query_params = {}
    if body is not None:
        request.body = json.dumps(body).encode("utf-8")
    return request


REPO_PATH = "apps.amm_software.api.email_views.EmailRepository"
DISPATCH_PATH = "apps.amm_software.api.email_views.EmailDispatchService"


# =================================================================
# EmailAccountDetailView — capability can_test/test_reason
# =================================================================


class TestEmailAccountDetailCapability(TestCase):
    """View GET /api/v1/amm-software/email-accounts/<id>/ — capability test (Fase 6)."""

    @patch(REPO_PATH, autospec=True)
    def test_detail_account_inactive_can_test_false(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: account inattivo → can_test=False + reason "amm.email_test_reason_inactive".
        mock_repo_cls.return_value.get_account.return_value = {
            "id": 1, "codice": "MAIN", "attivo": False,
            "smtp_host": "smtp.example.it", "has_smtp_password": True,
            "meta": {},
        }
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        response = view.get(_admin_request(), 1)

        self.assertEqual(response.status_code, 200)
        body = json.loads(response.content)
        self.assertFalse(body["data"]["can_test"])
        self.assertEqual(body["data"]["test_reason"], "amm.email_test_reason_inactive")

    @patch(REPO_PATH, autospec=True)
    def test_detail_account_no_password_can_test_false(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: host SMTP reale + account attivo ma senza password → reason no_password.
        mock_repo_cls.return_value.get_account.return_value = {
            "id": 1, "codice": "MAIN", "attivo": True,
            "smtp_host": "smtp.example.it", "has_smtp_password": False,
            "meta": {},
        }
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        response = view.get(_admin_request(), 1)

        body = json.loads(response.content)
        self.assertFalse(body["data"]["can_test"])
        self.assertEqual(body["data"]["test_reason"], "amm.email_test_reason_no_password")

    @patch(REPO_PATH, autospec=True)
    def test_detail_account_active_with_password_can_test_true(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: happy path → can_test=True, test_reason=None.
        mock_repo_cls.return_value.get_account.return_value = {
            "id": 1, "codice": "MAIN", "attivo": True,
            "smtp_host": "smtp.example.it", "has_smtp_password": True,
            "meta": {},
        }
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        response = view.get(_admin_request(), 1)

        body = json.loads(response.content)
        self.assertTrue(body["data"]["can_test"])
        self.assertIsNone(body["data"]["test_reason"])

    @patch(REPO_PATH, autospec=True)
    def test_detail_account_console_mode_can_test_true(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: host vuoto o placeholder → console mode, test sempre OK
        # anche senza password, perche' non viene aperta connessione SMTP reale.
        for host in ("", "smtp.example.com"):
            with self.subTest(smtp_host=host):
                mock_repo_cls.return_value.get_account.return_value = {
                    "id": 1, "codice": "MAIN", "attivo": True,
                    "smtp_host": host, "has_smtp_password": False,
                    "meta": {},
                }
                view = EmailAccountDetailView()
                view.check_permissions = MagicMock()
                response = view.get(_admin_request(), 1)
                body = json.loads(response.content)
                self.assertTrue(body["data"]["can_test"])
                self.assertIsNone(body["data"]["test_reason"])

    @patch(REPO_PATH, autospec=True)
    def test_detail_strips_meta_and_has_smtp_password(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: i campi grezzi `has_smtp_password` e `meta` non devono essere
        # esposti al FE; al loro posto last_test_at/_outcome/_message dal meta.
        mock_repo_cls.return_value.get_account.return_value = {
            "id": 1, "codice": "MAIN", "attivo": True,
            "smtp_host": "smtp.example.it", "has_smtp_password": True,
            "meta": {
                "last_test_outcome": "SUCCESS",
                "last_test_at": "2026-04-29T10:00:00+00:00",
                "last_test_message": "OK",
            },
        }
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        response = view.get(_admin_request(), 1)

        body = json.loads(response.content)
        data = body["data"]
        self.assertNotIn("has_smtp_password", data)
        self.assertNotIn("meta", data)
        self.assertEqual(data["last_test_outcome"], "SUCCESS")
        self.assertEqual(data["last_test_at"], "2026-04-29T10:00:00+00:00")
        self.assertEqual(data["last_test_message"], "OK")



# =================================================================
# EmailAccountDetailView — PATCH: chiavi estranee rifiutate (2026-09-26)
# =================================================================


class TestEmailAccountPatchChiavi(TestCase):
    """View PATCH /api/v1/amm-software/email-accounts/<id>/ — whitelist chiavi."""

    @patch(REPO_PATH, autospec=True)
    def test_patch_payload_del_drawer_passa(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: il payload che il drawer manda davvero (DEFAULT_FORM di
        # EmailAccountDrawer, senza password) arriva al repository.
        repo = mock_repo_cls.return_value
        repo.get_account.return_value = {"id": 1, "codice": "MAIN", "attivo": True, "meta": {}}
        request = _admin_request("PATCH")
        request.data = {
            "codice": "main", "descrizione": "Principale", "smtp_host": "smtp.x.it",
            "smtp_port": 587, "smtp_use_tls": True, "smtp_use_ssl": False,
            "smtp_username": "u", "email_from": "a@x.it", "email_reply_to": "",
            "unita_organizzativa_id": None, "attivo": True,
        }
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        response = view.patch(request, 1)

        self.assertEqual(response.status_code, 200)
        kwargs = repo.update_account.call_args.kwargs
        self.assertEqual(kwargs["codice"], "main")  # il maiuscolo e' del DB
        self.assertNotIn("smtp_password", kwargs)
        # Il Reply-To svuotato e' un'assenza: `NULL`, mai `''`
        # (brief-db-nullvalue-vuoto-cinque-mirror §7).
        self.assertIsNone(kwargs["email_reply_to"])

    @patch(REPO_PATH, autospec=True)
    def test_patch_chiave_estranea_rifiutata(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: ⛔ una chiave fuori contratto (qui `meta`, che scrive solo
        # l'endpoint di test) e' un 400 `E_EMAIL_ADMIN`, non uno scarto
        # silenzioso: il repository non viene toccato.
        repo = mock_repo_cls.return_value
        repo.get_account.return_value = {"id": 1, "codice": "MAIN", "attivo": True, "meta": {}}
        request = _admin_request("PATCH")
        request.data = {"descrizione": "X", "meta": {"last_test_outcome": "SUCCESS"}}
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        with self.assertRaises(ServiceError) as ctx:
            view.patch(request, 1)
        self.assertEqual(ctx.exception.code, "E_EMAIL_ADMIN")
        self.assertIn("meta", ctx.exception.detail)
        repo.update_account.assert_not_called()


class TestEmailTemplatePatchChiavi(TestCase):
    """View PATCH /api/v1/amm-software/email-templates/<id>/ — whitelist chiavi."""

    @patch(REPO_PATH, autospec=True)
    def test_patch_template_payload_del_drawer_passa(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: il payload di `EmailTemplateDrawer` arriva al repository.
        repo = mock_repo_cls.return_value
        repo.get_template.return_value = {"id": 3, "codice": "T"}
        request = _admin_request("PATCH")
        # Dal 2026-11-20 il drawer manda anche `attivo`: e' il gesto con cui
        # un template si spegne (Q24), e deve arrivare al repository.
        request.data = {
            "oggetto": "Ciao", "corpo_html": "<p>x</p>", "corpo_testo": None, "attivo": False,
        }
        view = EmailTemplateDetailView()
        view.check_permissions = MagicMock()
        response = view.patch(request, 3)

        self.assertEqual(response.status_code, 200)
        self.assertEqual(repo.update_template.call_args.kwargs["oggetto"], "Ciao")
        self.assertIs(repo.update_template.call_args.kwargs["attivo"], False)

    @patch(REPO_PATH, autospec=True)
    def test_patch_template_chiave_estranea_rifiutata(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: ⛔ una chiave fuori contratto e' un 400 `E_EMAIL_ADMIN`, non
        # uno scarto silenzioso: il repository non viene toccato.
        repo = mock_repo_cls.return_value
        repo.get_template.return_value = {"id": 3, "codice": "T"}
        request = _admin_request("PATCH")
        request.data = {"oggetto": "Ciao", "campo_ignoto": 1}
        view = EmailTemplateDetailView()
        view.check_permissions = MagicMock()
        with self.assertRaises(ServiceError) as ctx:
            view.patch(request, 3)
        self.assertEqual(ctx.exception.code, "E_EMAIL_ADMIN")
        repo.update_template.assert_not_called()

class TestEmailCreateChiavi(TestCase):
    """POST di account e template: stesso contratto della PATCH (2026-09-26).
    Prima la creazione leggeva le chiavi una per una e ignorava le altre."""

    _ACCOUNT_DEL_DRAWER = {
        "codice": "main", "descrizione": "Principale", "smtp_host": "smtp.x.it",
        "smtp_port": 587, "smtp_use_tls": True, "smtp_use_ssl": False,
        "smtp_username": "u", "smtp_password": "segreta", "email_from": "a@x.it",
        "email_reply_to": "", "unita_organizzativa_id": None, "attivo": True,
    }

    @patch(REPO_PATH, autospec=True)
    def test_create_account_payload_del_drawer_passa(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: il form di `EmailAccountDrawer` in creazione (con password)
        # arriva al repository.
        repo = mock_repo_cls.return_value
        repo.create_account.return_value = 7
        repo.get_account.return_value = {"id": 7}
        view = EmailAccountListView()
        view.check_permissions = MagicMock()
        response = view.post(_admin_request("POST", body=self._ACCOUNT_DEL_DRAWER))

        self.assertEqual(response.status_code, 200)
        self.assertEqual(repo.create_account.call_args.kwargs["codice"], "main")  # il maiuscolo e' del DB

    @patch(REPO_PATH, autospec=True)
    def test_create_account_chiave_estranea_rifiutata(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: ⛔ fuori contratto e' un 400 `E_EMAIL_ADMIN` che la nomina, come
        # nella PATCH: il repository non viene toccato.
        repo = mock_repo_cls.return_value
        view = EmailAccountListView()
        view.check_permissions = MagicMock()
        body = {**self._ACCOUNT_DEL_DRAWER, "meta": {"x": 1}}
        # `handle_post_json` traduce l'errore nella risposta: si legge quella.
        response = view.post(_admin_request("POST", body=body))
        self.assertEqual(response.status_code, 400)
        errore = json.loads(response.content)
        self.assertEqual(errore["error"]["code"], "E_EMAIL_ADMIN")
        self.assertIn("meta", errore["error"]["detail"])
        repo.create_account.assert_not_called()

    @patch(REPO_PATH, autospec=True)
    def test_create_template_passa(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: le chiavi del contratto arrivano al repository.
        repo = mock_repo_cls.return_value
        repo.create_template.return_value = 3
        repo.get_template.return_value = {"id": 3}
        view = EmailTemplateListView()
        view.check_permissions = MagicMock()
        body = {"codice": "t", "oggetto": "Ciao", "corpo_html": "<p>x</p>", "lingua": "it"}
        response = view.post(_admin_request("POST", body=body))

        self.assertEqual(response.status_code, 200)
        self.assertEqual(repo.create_template.call_args.kwargs["codice"], "t")  # il maiuscolo e' del DB

    @patch(REPO_PATH, autospec=True)
    def test_create_template_chiave_estranea_rifiutata(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: ⛔ fuori contratto e' un 400, non uno scarto silenzioso.
        repo = mock_repo_cls.return_value
        view = EmailTemplateListView()
        view.check_permissions = MagicMock()
        body = {"codice": "t", "oggetto": "Ciao", "corpo_html": "<p>x</p>", "campo_ignoto": 1}
        response = view.post(_admin_request("POST", body=body))
        self.assertEqual(response.status_code, 400)
        self.assertEqual(json.loads(response.content)["error"]["code"], "E_EMAIL_ADMIN")
        repo.create_template.assert_not_called()


# =================================================================
# EmailAccountTestView — POST persiste outcome + ritorna detail enriched
# =================================================================


class TestEmailAccountTestEndpoint(TestCase):
    """View POST /api/v1/amm-software/email-accounts/<id>/test/ (Fase 6)."""

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_test_endpoint_persists_outcome_success(
        self, mock_repo_cls: MagicMock, mock_dispatch_cls: MagicMock
    ) -> None:
        # Scopo: test SMTP success → repo.update_account_last_test chiamato con SUCCESS.
        repo = mock_repo_cls.return_value
        repo.get_account.side_effect = [
            # Prima chiamata: verifica esistenza
            {"id": 1, "codice": "MAIN", "attivo": True, "smtp_host": "smtp.example.it",
             "has_smtp_password": True, "meta": {}},
            # Seconda chiamata: refresh post-test (con meta aggiornato)
            {"id": 1, "codice": "MAIN", "attivo": True, "smtp_host": "smtp.example.it",
             "has_smtp_password": True,
             "meta": {"last_test_outcome": "SUCCESS", "last_test_at": "now", "last_test_message": "OK"}},
        ]
        mock_dispatch_cls.return_value.test_connection.return_value = {
            "success": True, "message": "Connessione SMTP riuscita."
        }

        view = EmailAccountTestView()
        view.check_permissions = MagicMock()
        response = view.post(_admin_request("POST"), 1)

        self.assertEqual(response.status_code, 200)
        repo.update_account_last_test.assert_called_once()
        kwargs = repo.update_account_last_test.call_args.kwargs
        self.assertEqual(kwargs["outcome"], "SUCCESS")
        self.assertEqual(kwargs["message"], "Connessione SMTP riuscita.")
        self.assertIn("tested_at", kwargs)

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_test_endpoint_persists_outcome_failed(
        self, mock_repo_cls: MagicMock, mock_dispatch_cls: MagicMock
    ) -> None:
        # Scopo: test SMTP failed → outcome FAILED in meta.
        repo = mock_repo_cls.return_value
        repo.get_account.side_effect = [
            {"id": 1, "codice": "MAIN", "attivo": True, "smtp_host": "smtp.example.it",
             "has_smtp_password": True, "meta": {}},
            {"id": 1, "codice": "MAIN", "attivo": True, "smtp_host": "smtp.example.it",
             "has_smtp_password": True,
             "meta": {"last_test_outcome": "FAILED", "last_test_at": "now",
                      "last_test_message": "Errore SMTP: timeout"}},
        ]
        mock_dispatch_cls.return_value.test_connection.return_value = {
            "success": False, "message": "Errore SMTP: timeout"
        }

        view = EmailAccountTestView()
        view.check_permissions = MagicMock()
        response = view.post(_admin_request("POST"), 1)

        self.assertEqual(response.status_code, 200)
        kwargs = repo.update_account_last_test.call_args.kwargs
        self.assertEqual(kwargs["outcome"], "FAILED")
        self.assertEqual(kwargs["message"], "Errore SMTP: timeout")

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_test_endpoint_returns_enriched_payload(
        self, mock_repo_cls: MagicMock, mock_dispatch_cls: MagicMock
    ) -> None:
        # Scopo: response include success + message + capability + last_test_*.
        repo = mock_repo_cls.return_value
        repo.get_account.side_effect = [
            {"id": 1, "codice": "MAIN", "attivo": True, "smtp_host": "smtp.example.it",
             "has_smtp_password": True, "meta": {}},
            {"id": 1, "codice": "MAIN", "attivo": True, "smtp_host": "smtp.example.it",
             "has_smtp_password": True,
             "meta": {"last_test_outcome": "SUCCESS",
                      "last_test_at": "2026-04-29T10:00:00+00:00",
                      "last_test_message": "OK"}},
        ]
        mock_dispatch_cls.return_value.test_connection.return_value = {
            "success": True, "message": "OK"
        }

        view = EmailAccountTestView()
        view.check_permissions = MagicMock()
        response = view.post(_admin_request("POST"), 1)
        body = json.loads(response.content)
        data = body["data"]

        self.assertTrue(data["success"])
        self.assertEqual(data["message"], "OK")
        self.assertTrue(data["can_test"])
        self.assertIsNone(data["test_reason"])
        self.assertEqual(data["last_test_outcome"], "SUCCESS")
        self.assertEqual(data["last_test_at"], "2026-04-29T10:00:00+00:00")

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_test_endpoint_account_not_found(
        self, mock_repo_cls: MagicMock, mock_dispatch_cls: MagicMock
    ) -> None:
        # Scopo: id inesistente → ServiceError prima del test SMTP (no chiamata dispatch).
        repo = mock_repo_cls.return_value
        repo.get_account.return_value = None

        view = EmailAccountTestView()
        view.check_permissions = MagicMock()
        with self.assertRaises(ServiceError):
            view.post(_admin_request("POST"), 9999)

        mock_dispatch_cls.return_value.test_connection.assert_not_called()
        repo.update_account_last_test.assert_not_called()


# =================================================================
# EmailTemplatePreviewView — sanitize HTML
# =================================================================


class TestEmailTemplatePreviewSanitize(TestCase):
    """View POST /api/v1/amm-software/email-templates/<id>/preview/ (Fase 6)."""

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_preview_sanitizes_corpo_html(
        self, mock_repo_cls: MagicMock, mock_dispatch_cls: MagicMock
    ) -> None:
        # Scopo: il corpo_html nella response NON deve contenere tag/attr pericolosi.
        # Whitelist gestita da sanitize_email_html (testato isolatamente).
        repo = mock_repo_cls.return_value
        repo.get_template.return_value = {
            "id": 1, "oggetto": "Hello {{nome}}",
            "corpo_html": '<p>Hi {{nome}}</p><script>alert(1)</script><a href="javascript:bad()">x</a>',
            "corpo_testo": None,
        }
        # Il rendering e' deterministico: sostituisce {{nome}} con il valore.
        svc = mock_dispatch_cls.return_value
        svc.render_template.side_effect = lambda text, vars_: text.replace(
            "{{nome}}", vars_.get("nome", "")
        )
        svc.render_html.side_effect = svc.render_template.side_effect

        view = EmailTemplatePreviewView()
        view.check_permissions = MagicMock()
        response = view.post(_admin_request("POST", body={"variabili": {"nome": "Tid"}}), 1)

        self.assertEqual(response.status_code, 200)
        body = json.loads(response.content)
        corpo = body["data"]["corpo_html"]
        self.assertNotIn("<script>", corpo)
        self.assertNotIn("alert(1)", corpo)
        self.assertNotIn("javascript:", corpo)
        self.assertIn("Hi Tid", corpo)

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_preview_oggetto_not_sanitized(
        self, mock_repo_cls: MagicMock, mock_dispatch_cls: MagicMock
    ) -> None:
        # Scopo: l'oggetto e' testo (Subject header), non HTML — non sanitizzato.
        # Importante per evitare che un < o > letterali vengano escapati.
        mock_repo_cls.return_value.get_template.return_value = {
            "id": 1, "oggetto": "Re: 1 < 2", "corpo_html": "<p>x</p>", "corpo_testo": None,
        }
        mock_dispatch_cls.return_value.render_template.side_effect = lambda t, v: t
        mock_dispatch_cls.return_value.render_html.side_effect = lambda t, v: t

        view = EmailTemplatePreviewView()
        view.check_permissions = MagicMock()
        response = view.post(_admin_request("POST", body={"variabili": {}}), 1)

        body = json.loads(response.content)
        self.assertEqual(body["data"]["oggetto"], "Re: 1 < 2")


# =================================================================
# I «non trovato» dell'amministrazione email — brief-db-codici-non-trovato-
# email-e-permessi §2: 404 col codice dell'entita', non 400 `E_EMAIL_ADMIN`.
# =================================================================


# Scopo: Il codice con cui una chiamata rifiuta: dall'eccezione (GET, PATCH,
#        DELETE sollevano) o dall'envelope (le POST passano da handle_post_json).
def _codice_del_rifiuto(chiama) -> str:
    try:
        response = chiama()
    except ServiceError as exc:
        return exc.code
    return json.loads(response.content)["error"]["code"]


class TestEmailAdminNonTrovato(TestCase):

    def _view(self, cls):
        view = cls()
        view.check_permissions = MagicMock()
        return view

    def _patch_request(self, body: dict) -> MagicMock:
        request = _admin_request("PATCH")
        request.data = body
        return request

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_account_inesistente_e_404_da_ogni_verbo(self, mock_repo_cls, mock_dispatch_cls) -> None:
        # Scopo: ogni verbo sull'account passa dalla stessa sede, e nessuno
        # scrive. (Il DELETE non c'e': un account si spegne, Q24 2026-11-19.)
        repo = mock_repo_cls.return_value
        repo.get_account.return_value = None
        view = self._view(EmailAccountDetailView)
        verbi = {
            "dettaglio": lambda: view.get(_admin_request(), 9),
            "modifica": lambda: view.patch(self._patch_request({"descrizione": "X"}), 9),
            "test": lambda: self._view(EmailAccountTestView).post(_admin_request("POST"), 9),
        }
        for nome, chiama in verbi.items():
            with self.subTest(verbo=nome):
                codice = _codice_del_rifiuto(chiama)
                self.assertEqual(codice, "E_EMAIL_ACCOUNT_NOT_FOUND")
                self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 404)
        repo.update_account.assert_not_called()

    @patch(DISPATCH_PATH)
    @patch(REPO_PATH, autospec=True)
    def test_template_inesistente_e_404_da_ogni_verbo(self, mock_repo_cls, mock_dispatch_cls) -> None:
        # Scopo: come per l'account, sui tre verbi del template.
        repo = mock_repo_cls.return_value
        repo.get_template.return_value = None
        view = self._view(EmailTemplateDetailView)
        anteprima = _admin_request("POST", body={"variabili": {}})
        verbi = {
            "dettaglio": lambda: view.get(_admin_request(), 9),
            "modifica": lambda: view.patch(self._patch_request({"oggetto": "X"}), 9),
            "anteprima": lambda: self._view(EmailTemplatePreviewView).post(anteprima, 9),
        }
        for nome, chiama in verbi.items():
            with self.subTest(verbo=nome):
                codice = _codice_del_rifiuto(chiama)
                self.assertEqual(codice, "E_EMAIL_TEMPLATE_NOT_FOUND")
                self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 404)
        repo.update_template.assert_not_called()

    @patch(REPO_PATH, autospec=True)
    def test_log_inesistente_e_404(self, mock_repo_cls) -> None:
        # Scopo: l'id del log lo sceglie l'amministratore: 404, non il 500 di
        # `E_EMAIL_LOG_INESISTENTE` (quello e' l'id scritto dal backend).
        mock_repo_cls.return_value.get_log.return_value = None
        codice = _codice_del_rifiuto(
            lambda: self._view(EmailLogDetailView).get(_admin_request(), 9),
        )
        self.assertEqual(codice, "E_EMAIL_LOG_NOT_FOUND")
        self.assertEqual(ErrorPolicyRegistry.resolve(codice).http_status, 404)


class TestEmailAdminCampiNonStringa(TestCase):
    """Un campo di testo che non e' testo (2026-12-10): fino a quel giorno le
    creazioni e la modifica del template rispondevano 500 (`.strip()` su un
    numero), la modifica dell'account passava il valore al DB com'era."""

    _ACCOUNT = {"codice": "a", "descrizione": "A", "email_from": "a@x.it"}
    _TEMPLATE = {"codice": "t", "oggetto": "Ciao", "corpo_html": "<p>x</p>"}
    _CAMPI_ACCOUNT = ("codice", "descrizione", "smtp_host", "smtp_username", "email_from", "email_reply_to")
    _CAMPI_TEMPLATE = ("codice", "oggetto", "corpo_html", "corpo_testo", "lingua")

    @patch(REPO_PATH, autospec=True)
    def test_campo_di_testo_non_stringa_e_un_400(self, mock_repo_cls: MagicMock) -> None:
        repo = mock_repo_cls.return_value
        casi = [
            ("crea account", EmailAccountListView, EmailAccountDetailView, self._ACCOUNT, self._CAMPI_ACCOUNT),
            ("crea template", EmailTemplateListView, EmailTemplateDetailView, self._TEMPLATE, self._CAMPI_TEMPLATE),
        ]
        for nome, lista, dettaglio, base, campi in casi:
            for campo in campi:
                with self.subTest(caso=nome, campo=campo):
                    view = lista()
                    view.check_permissions = MagicMock()
                    response = view.post(_admin_request("POST", body={**base, campo: 7}))
                    errore = json.loads(response.content)["error"]
                    self.assertEqual((response.status_code, errore["code"]), (400, "E_EMAIL_ADMIN"))
                    self.assertEqual(errore["fields"], [campo])
                with self.subTest(caso=nome.replace("crea", "modifica"), campo=campo):
                    request = _admin_request("PATCH")
                    request.data = {campo: 7}
                    view = dettaglio()
                    view.check_permissions = MagicMock()
                    with self.assertRaises(ServiceError) as ctx:
                        view.patch(request, 1)
                    self.assertEqual(ctx.exception.code, "E_EMAIL_ADMIN")
                    self.assertEqual(ctx.exception.context.get("field"), campo)
        for scrittura in (repo.create_account, repo.update_account, repo.create_template, repo.update_template):
            scrittura.assert_not_called()

    # Scopo: lo svuotamento non cambia: le colonne NOT NULL restano `''`, la
    #        sola nullable diventa NULL.
    @patch(REPO_PATH, autospec=True)
    def test_patch_account_testo_svuotato(self, mock_repo_cls: MagicMock) -> None:
        repo = mock_repo_cls.return_value
        repo.get_account.return_value = {"id": 1, "attivo": True, "meta": {}}
        request = _admin_request("PATCH")
        request.data = {"smtp_host": " ", "smtp_username": "", "email_reply_to": " "}
        view = EmailAccountDetailView()
        view.check_permissions = MagicMock()
        view.patch(request, 1)
        repo.update_account.assert_called_once_with(
            1, smtp_host="", smtp_username="", email_reply_to=None,
        )


class TestEmailAdminListeConSpenti(TestCase):
    """Le liste di amministrazione portano anche le righe spente (2026-11-20)."""

    @patch(REPO_PATH, autospec=True)
    def test_le_liste_admin_portano_anche_le_righe_spente(self, mock_repo_cls: MagicMock) -> None:
        # Scopo: ⛔ account e template si tolgono dall'uso SPEGNENDOLI (Q24) e
        # si riaccendono dal drawer, che si apre solo dalla lista: una lista
        # dei soli attivi rende lo spegnimento senza ritorno. Il repository
        # ha `attivo_only=True` di default: la view deve dirlo esplicitamente.
        repo = mock_repo_cls.return_value
        casi = (
            (EmailAccountListView, repo.list_accounts),
            (EmailTemplateListView, repo.list_templates),
        )
        for cls, metodo in casi:
            with self.subTest(view=cls.__name__):
                metodo.return_value = ([], 0)
                view = cls()
                view.check_permissions = MagicMock()
                response = view.get(_admin_request())
                self.assertEqual(response.status_code, 200)
                self.assertIs(metodo.call_args.kwargs.get("attivo_only"), False)
