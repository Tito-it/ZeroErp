# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I codici mirati di brief-db-codici-non-trovato-email-e-permessi
#        (R-1, R-2): i «non trovato» dell'email dell'operatore escono col
#        codice dell'entita' (404) invece di `E_EMAIL_OP` (400), il file perso
#        sullo storage e' un guasto (500), e le tre permission «riservate»
#        portano il loro codice fino all'envelope invece di
#        `E_PERMISSION_DENIED`.
# Note: Repository e resolver mockati, nessun DB. Le permission si provano sul
#       percorso DRF intero (permission → `PermissionDenied` →
#       `drf_exception_handler`), non sul solo attributo `code`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) test_bozza_inesistente_e_404_dalle_letture — dettaglio e lista allegati → E_EMAIL_BOZZA_NOT_FOUND
2) test_le_view_dei_verbi_non_rileggono_la_bozza — modifica/invio/annullo/upload: la lettura e' del service
3) test_allegato_inesistente_e_404 — download → E_EMAIL_ALLEGATO_NOT_FOUND; la rimozione lo lascia al verbo del DB
4) test_file_dell_allegato_perso_e_500 — riga presente, file assente → E_EMAIL_ALLEGATO_FILE_MANCANTE
5) test_le_permission_riservate_portano_il_codice_nell_envelope — admin, portale, shop → 403 col codice mirato
6) test_bozza_senza_azienda_attiva_e_emittente_non_risolto — «Tutti gli emittenti» → 400 E_EMITTENTE_NON_RISOLTO, nessuna bozza
7) test_bozza_sull_emittente_di_chi_scrive — la bozza prende l'emittente del BB `emittente_per_scrivere`
7b) test_il_reparto_della_bozza_e_di_chi_scrive — quello del corpo non conta; SISTEMA senza (B-15)
7c) test_bozza_di_reparto_senza_reparto_e_un_400
7d) test_l_ambito_azienda_non_si_chiede_dalla_rotta — 400 E_EMAIL_OP sul campo, e la frase non lo propone (2027-01-01)
8) test_bozza_con_un_campo_non_testo_e_un_400 — 400 E_EMAIL_OP col campo, non un 500 (2026-12-10)
9) test_la_mail_della_stampa_nasce_di_reparto — senza ambito la bozza da-documento e' REPARTO (D-2); OPERATORE a scelta
"""

import json
import tempfile
from contextlib import contextmanager
from unittest.mock import MagicMock, patch

from django.test import SimpleTestCase, override_settings
from rest_framework.response import Response
from rest_framework.test import APIRequestFactory, force_authenticate
from rest_framework.views import APIView

from apps.core.api.email_views import (
    EmailAllegatoDeleteView,
    EmailAllegatoDownloadView,
    EmailAllegatoListView,
    EmailAllegatoUploadView,
    EmailBozzaDaDocumentoView,
    EmailOutboxCancelView,
    EmailOutboxDetailView,
    EmailOutboxSendView,
    EmailPrepareView,
)
from apps.core.api.permissions import IsAdminZeroERP, PortaleBasePermission, ShopBasePermission
from apps.core.services.error_manager import ServiceError
from apps.core.services.error_policies import ErrorPolicyRegistry

_REPO_VIEW = "apps.core.api.email_views.EmailRepository"
_REPO_SERVICE = "apps.core.services.email_outbox_service.EmailRepository"
_SERVICE_VIEW = "apps.core.api.email_views.EmailOutboxService"
_REPARTO_DI_CHI_AGISCE = "apps.core.api.email_views.PermissionResolver.get_unita_organizzativa_id"
_EMITTENTE_DI_CHI_AGISCE = "apps.core.services.perimetro_emittente.PermissionResolver.get_emittente_for_user"


# Scopo: La view senza il cancello dei permessi: qui si prova cosa risponde
#        dopo, non chi entra.
def _view(cls):
    view = cls()
    view.check_permissions = MagicMock()
    return view


class EmailOperatoreNonTrovatoTests(SimpleTestCase):

    def _richiesta(self) -> MagicMock:
        request = MagicMock()
        request.query_params = {}
        return request

    # Scopo: Le due letture senza verbo passano da `get_bozza`: 404 col codice
    #        della bozza, non il 400 di `E_EMAIL_OP`.
    @patch("apps.core.services.email_outbox_service.EmailDispatchService")
    @patch(_REPO_SERVICE, autospec=True)
    def test_bozza_inesistente_e_404_dalle_letture(self, mock_repo, _dispatch):
        mock_repo.return_value.get_outbox.return_value = None
        letture = {
            "dettaglio": lambda: _view(EmailOutboxDetailView).get(self._richiesta(), 9),
            "lista_allegati": lambda: _view(EmailAllegatoListView).get(self._richiesta(), 9),
        }
        for nome, chiama in letture.items():
            with self.subTest(lettura=nome):
                with self.assertRaises(ServiceError) as ctx:
                    chiama()
                self.assertEqual(ctx.exception.code, "E_EMAIL_BOZZA_NOT_FOUND")
                self.assertEqual(
                    ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 404,
                )

    # Scopo: ⛔ Le view dei verbi non leggono la bozza: il controllo e' del
    #        verbo del service (`get_bozza`), e una seconda lettura nella view
    #        sarebbe una seconda copia della regola (regola del 2, 2026-10-09).
    @patch(_SERVICE_VIEW)
    @patch(_REPO_VIEW, autospec=True)
    def test_le_view_dei_verbi_non_rileggono_la_bozza(self, mock_repo, mock_service):
        service = mock_service.return_value
        service.update_draft.return_value = {}
        service.confirm_and_send.return_value = {}
        service.cancel_draft.return_value = {}
        service.add_attachment.return_value = {}

        modifica = self._richiesta()
        modifica.data = {"oggetto": "x"}
        _view(EmailOutboxDetailView).patch(modifica, 9)
        _view(EmailOutboxSendView).post(self._richiesta(), 9)
        _view(EmailOutboxCancelView).post(self._richiesta(), 9)
        upload = self._richiesta()
        upload.FILES = {"file": MagicMock(name="f", content_type="application/pdf")}
        _view(EmailAllegatoUploadView).post(upload, 9)

        mock_repo.return_value.get_outbox.assert_not_called()
        service.get_bozza.assert_not_called()
        service.update_draft.assert_called_once()
        service.confirm_and_send.assert_called_once_with(9)
        service.cancel_draft.assert_called_once_with(9)
        service.add_attachment.assert_called_once()

    # Scopo: Allegato inesistente (o fuori perimetro: la stessa risposta) →
    #        404 nel download. ⭐ La rimozione dal 2026-12-20 non rilegge
    #        l'allegato: il 404 lo da' il verbo del DB
    #        (`config.fn_email_bozza_togli_allegato`, `E_EMAIL_ALLEGATO_NOT_FOUND`),
    #        provato sul DB vero da `test_email_bozza_invio_db`.
    @patch(_SERVICE_VIEW)
    @patch(_REPO_VIEW, autospec=True)
    def test_allegato_inesistente_e_404(self, mock_repo, mock_service):
        mock_repo.return_value.get_allegato.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            _view(EmailAllegatoDownloadView).get(self._richiesta(), 9)
        self.assertEqual(ctx.exception.code, "E_EMAIL_ALLEGATO_NOT_FOUND")
        self.assertEqual(ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 404)

        mock_repo.return_value.get_allegato.reset_mock()
        _view(EmailAllegatoDeleteView).delete(self._richiesta(), 9)
        mock_repo.return_value.get_allegato.assert_not_called()
        mock_service.return_value.remove_attachment.assert_called_once_with(9)

    # Scopo: La riga c'e', il file sullo storage no: e' un guasto, 500 — un 404
    #        manderebbe l'operatore a cercare un allegato che per lui esiste.
    @patch(_REPO_VIEW, autospec=True)
    def test_file_dell_allegato_perso_e_500(self, mock_repo):
        with tempfile.TemporaryDirectory() as radice:
            mock_repo.return_value.get_allegato.return_value = {
                "id": 9, "file_path": "2026/10/perso.pdf",
                "mime_type": "application/pdf", "nome_file": "perso.pdf",
            }
            with override_settings(EMAIL_ATTACHMENTS_ROOT=radice):
                with self.assertRaises(ServiceError) as ctx:
                    _view(EmailAllegatoDownloadView).get(self._richiesta(), 9)
        self.assertEqual(ctx.exception.code, "E_EMAIL_ALLEGATO_FILE_MANCANTE")
        self.assertEqual(ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 500)

    # Scopo: Senza azienda attiva (modalita' «Tutti gli emittenti»: il
    #        resolver risponde None) una bozza che non e' di sistema si rifiuta
    #        col codice del catalogo per questa condizione — lo stesso di ordini
    #        e contratti — e non arriva al service.
    @patch(_EMITTENTE_DI_CHI_AGISCE, return_value=None)
    @patch(_SERVICE_VIEW)
    def test_bozza_senza_azienda_attiva_e_emittente_non_risolto(self, mock_service, _resolver):
        request = MagicMock()
        request.method = "POST"
        request.auth = None
        request.user = MagicMock(id=5)
        request.body = json.dumps({
            "codice_template": "T", "destinatario": "a@b.it", "ambito": "OPERATORE",
        }).encode("utf-8")

        response = _view(EmailPrepareView).post(request)

        self.assertEqual(response.status_code, 400)
        self.assertEqual(json.loads(response.content)["error"]["code"], "E_EMITTENTE_NON_RISOLTO")
        mock_service.return_value.prepare_draft.assert_not_called()

    # Scopo: Con un emittente scelto la bozza nasce su quello, letto dal BB e
    #        non dal claim del token (fino al 2026-11-25).
    @patch(_EMITTENTE_DI_CHI_AGISCE, return_value=32)
    @patch(_SERVICE_VIEW)
    @patch(_REPARTO_DI_CHI_AGISCE, return_value=None)
    def test_bozza_sull_emittente_di_chi_scrive(self, _reparto, mock_service, _resolver):
        mock_service.return_value.prepare_draft.return_value = {"id": 1}
        request = MagicMock()
        request.method = "POST"
        request.auth = None
        request.user = MagicMock(id=5)
        request.body = json.dumps({
            "codice_template": "T", "destinatario": "a@b.it", "ambito": "OPERATORE",
        }).encode("utf-8")

        _view(EmailPrepareView).post(request)

        kwargs = mock_service.return_value.prepare_draft.call_args.kwargs
        self.assertEqual(kwargs["emittente_fiscale_id"], 32)

    # Scopo: Una richiesta di bozza, col corpo dato.
    def _prepara(self, **corpo):
        request = MagicMock()
        request.method = "POST"
        request.auth = None
        request.user = MagicMock(id=5)
        request.body = json.dumps({
            "codice_template": "T", "destinatario": "a@b.it", **corpo,
        }).encode("utf-8")
        return _view(EmailPrepareView).post(request)

    @patch(_REPARTO_DI_CHI_AGISCE, return_value=4)
    @patch(_EMITTENTE_DI_CHI_AGISCE, return_value=32)
    @patch(_SERVICE_VIEW)
    def test_il_reparto_della_bozza_e_di_chi_scrive(self, mock_service, _emittente, _reparto):
        prepara = mock_service.return_value.prepare_draft
        prepara.return_value = {"id": 1}
        for ambito, atteso in (("REPARTO", 4), ("OPERATORE", 4), ("SISTEMA", None)):
            with self.subTest(ambito):
                self.assertEqual(self._prepara(ambito=ambito, unita_organizzativa_id=99).status_code, 200)
                self.assertEqual(prepara.call_args.kwargs["unita_organizzativa_id"], atteso)

    @patch(_REPARTO_DI_CHI_AGISCE, return_value=None)
    @patch(_EMITTENTE_DI_CHI_AGISCE, return_value=32)
    @patch(_SERVICE_VIEW)
    def test_bozza_di_reparto_senza_reparto_e_un_400(self, mock_service, _emittente, _reparto):
        response = self._prepara(ambito="REPARTO", unita_organizzativa_id=99)
        errore = json.loads(response.content)["error"]
        self.assertEqual((response.status_code, errore["code"], errore["fields"]), (400, "E_EMAIL_OP", ["ambito"]))
        mock_service.return_value.prepare_draft.assert_not_called()

    # `AZIENDA` e' un ambito vero, ma non di una persona: la rotta lo rifiuta
    # sul campo prima del DB, dove sarebbe un errore tecnico (500).
    @patch(_REPARTO_DI_CHI_AGISCE, return_value=4)
    @patch(_EMITTENTE_DI_CHI_AGISCE, return_value=32)
    @patch(_SERVICE_VIEW)
    def test_l_ambito_azienda_non_si_chiede_dalla_rotta(self, mock_service, _emittente, _reparto):
        response = self._prepara(ambito="AZIENDA")
        errore = json.loads(response.content)["error"]
        self.assertEqual((response.status_code, errore["code"], errore["fields"]), (400, "E_EMAIL_OP", ["ambito"]))
        self.assertNotIn("AZIENDA", errore["message"])
        mock_service.return_value.prepare_draft.assert_not_called()

    @patch(_EMITTENTE_DI_CHI_AGISCE, return_value=32)
    @patch(_SERVICE_VIEW)
    @patch(_REPARTO_DI_CHI_AGISCE, return_value=None)
    def test_bozza_con_un_campo_non_testo_e_un_400(self, _reparto, mock_service, _resolver):
        base = {"codice_template": "T", "destinatario": "a@b.it", "ambito": "OPERATORE"}
        for campo in ("codice_template", "destinatario", "ambito", "lingua"):
            with self.subTest(campo=campo):
                request = MagicMock()
                request.method = "POST"
                request.auth = None
                request.user = MagicMock(id=5)
                request.body = json.dumps({**base, campo: 7}).encode("utf-8")
                response = _view(EmailPrepareView).post(request)
                errore = json.loads(response.content)["error"]
                self.assertEqual((response.status_code, errore["code"]), (400, "E_EMAIL_OP"))
                self.assertEqual(errore["fields"], [campo])
        mock_service.return_value.prepare_draft.assert_not_called()


class EmailBozzaDaDocumentoAmbitoTests(SimpleTestCase):

    # Scopo: D-2 dell'analisi: la mail della stampa nasce di REPARTO (la vedono
    #        i colleghi nello storico del cliente); OPERATORE e' una scelta. Il
    #        default e' della view: fino al 2026-12-20 era OPERATORE.
    @patch("apps.core.api.email_views.PermissionResolver")
    @patch("apps.core.api.email_views.nome_visualizzato", return_value="Mario")
    @patch(_SERVICE_VIEW)
    def test_la_mail_della_stampa_nasce_di_reparto(self, mock_service, _nome, mock_resolver):
        mock_service.return_value.da_documento.return_value = {"bozza": {"id": 1}}
        mock_resolver.get_unita_organizzativa_id.return_value = 4
        for corpo, atteso in (
            ({"documento_generato_id": 9}, "REPARTO"),
            ({"documento_generato_id": 9, "ambito": "operatore"}, "OPERATORE"),
        ):
            with self.subTest(atteso=atteso):
                request = MagicMock()
                request.method = "POST"
                request.auth = None
                request.user = MagicMock(id=5)
                request.body = json.dumps(corpo).encode("utf-8")
                response = _view(EmailBozzaDaDocumentoView).post(request)
                self.assertEqual(response.status_code, 200)
                kwargs = mock_service.return_value.da_documento.call_args.kwargs
                self.assertEqual(kwargs["ambito"], atteso)
                self.assertEqual(kwargs["unita_organizzativa_id"], 4)


@contextmanager
def _cache_vuota(_request):
    yield {}


class PermissionRiservateTests(SimpleTestCase):

    # Scopo: Il percorso intero: la permission nega, DRF solleva
    #        `PermissionDenied(code=…)`, l'handler del progetto scrive
    #        l'envelope. 403 col codice mirato e il messaggio della SUA policy.
    @patch("apps.core.api.permissions.cache_permessi_richiesta", _cache_vuota)
    @patch("apps.core.api.permissions.PermissionResolver")
    def test_le_permission_riservate_portano_il_codice_nell_envelope(self, mock_resolver):
        mock_resolver.is_super_admin.return_value = False
        # Una veste che non e' ne' portale ne' shop: tutte e tre negano.
        mock_resolver.get_ruolo_applicativo.return_value = "OPERATORE"
        casi = {
            IsAdminZeroERP: "E_ACCESSO_RISERVATO_ADMIN",
            PortaleBasePermission: "E_ACCESSO_RISERVATO_PORTALE",
            ShopBasePermission: "E_ACCESSO_RISERVATO_SHOP",
        }
        user = MagicMock(id=5, is_authenticated=True, is_superuser=False)
        for permission, codice in casi.items():
            with self.subTest(permission=permission.__name__):

                class _Porta(APIView):
                    permission_classes = [permission]
                    authentication_classes: list = []
                    throttle_classes: list = []

                    def get(self, request):
                        return Response({})

                request = APIRequestFactory().get("/porta/")
                force_authenticate(request, user=user)
                response = _Porta.as_view()(request)

                self.assertEqual(response.status_code, 403)
                errore = response.data["error"]
                self.assertEqual(errore["code"], codice)
                self.assertEqual(
                    errore["message"], ErrorPolicyRegistry.resolve(codice).user_message,
                )
                json.dumps(response.data)  # l'envelope e' serializzabile
