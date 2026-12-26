# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per EmailOutboxService — mock DB, compatibile CI senza
#        database reale. Provano l'ORCHESTRAZIONE del service sui verbi del DB
#        (dal 2026-12-20, brief-db-email-documenti-stampati lotto G): che cosa
#        passa a quale verbo, in che ordine, e che cosa fa dei file.
# Note: ⚠️ Le REGOLE (stato della bozza, permesso, formato, limiti, chiavi
#       ammesse) le giudica il DB e si provano sul DB vero:
#       `core/tests/db/test_email_bozza_invio_db.py`. Qui un mock non potrebbe
#       che ripeterle.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) PrepareDraftTests.test_la_bozza_nasce_dal_verbo_col_testo_reso
2) PrepareDraftTests.test_ambito_non_ha_un_default
3) PrepareDraftTests.test_prepare_draft_template_not_found
4) DaDocumentoTests.test_rende_invio_documento_con_la_sorgente_e_passa_il_testo
4-bis) DaDocumentoTests.test_documento_senza_data_lascia_la_variabile_senza_valore
5) DaDocumentoTests.test_stampa_non_visibile_e_404_e_nessuna_bozza
6) UpdateDraftTests.test_il_delta_va_al_verbo_senza_rileggere_la_bozza
6-bis) UpdateDraftTests.test_l_ambito_va_al_verbo_in_maiuscolo
7) UpdateDraftTests.test_update_draft_cc_non_lista_rifiutato
8) ConfirmAndSendTests.test_conferma_poi_spedisce_la_riga_con_l_account_della_riga
9) ConfirmAndSendTests.test_senza_account_sulla_riga_non_spedisce
10) CancelDraftTests.test_i_file_resi_dal_verbo_si_cancellano_dopo_il_commit
11) AttachmentTests.test_il_file_si_scrive_poi_la_riga_col_verbo
12) AttachmentTests.test_riga_rifiutata_toglie_il_file_scritto
13) AttachmentTests.test_togliere_cancella_il_file_solo_se_il_verbo_lo_rende
14) AttachmentTests.test_allegare_una_stampa_passa_il_file_al_verbo
15) DeleteFileTests.test_un_percorso_fuori_radice_non_si_cancella
16) CodiciTests.test_percorso_fuori_radice_e_500
17) CodiciTests.test_template_non_configurato_e_500
"""

import os
import tempfile
from datetime import date
from unittest import TestCase
from unittest.mock import MagicMock, call, patch

from apps.core.services.email_outbox_service import (
    TEMPLATE_INVIO_DOCUMENTO,
    EmailOutboxService,
    _delete_file,
)
from apps.core.services.error_policies import ErrorPolicyRegistry
from apps.core.services.service_errors import ServiceError

_REPO = "apps.core.services.email_outbox_service.EmailRepository"
_DISPATCH = "apps.core.services.email_outbox_service.EmailDispatchService"
_TX = "apps.core.services.email_outbox_service.transaction"

_MOCK_TEMPLATE = {"id": 1, "codice": "TEST"}
_MOCK_ACCOUNT = {"id": 3, "codice": "SISTEMA", "email_from": "test@example.com"}
_MOCK_BOZZA = {"id": 10, "stato": "DRAFT", "allegati": []}


# Scopo: un `transaction` finto che raccoglie le callback di `on_commit`
#        invece di eseguirle: il test le chiama quando vuole il «commit».
def _tx_finto() -> tuple[MagicMock, list]:
    callback: list = []
    tx = MagicMock()
    tx.on_commit.side_effect = callback.append
    return tx, callback


class PrepareDraftTests(TestCase):

    # Scopo: il testo reso e i campi della bozza vanno al verbo di nascita;
    #        stato e autore no (li scrive il verbo).
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_la_bozza_nasce_dal_verbo_col_testo_reso(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.bozza_crea.return_value = 10
        repo.get_outbox.return_value = _MOCK_BOZZA
        MockDispatch.return_value.resolve_and_render.return_value = (
            _MOCK_TEMPLATE, _MOCK_ACCOUNT, "Ciao Mario", "<p>Mario</p>", "Mario",
        )

        esito = EmailOutboxService().prepare_draft(
            codice_template="TEST", destinatario="dest@test.com",
            variabili={"nome": "Mario"}, ambito="OPERATORE", emittente_fiscale_id=7,
        )

        self.assertEqual(esito, _MOCK_BOZZA)
        campi = repo.bozza_crea.call_args.args[0]
        self.assertEqual(
            {k: campi[k] for k in ("ambito", "emittente_fiscale_id", "oggetto", "corpo_html",
                                   "email_account_id", "email_template_id", "contesto_json")},
            {"ambito": "OPERATORE", "emittente_fiscale_id": 7, "oggetto": "Ciao Mario",
             "corpo_html": "<p>Mario</p>", "email_account_id": 3, "email_template_id": 1,
             "contesto_json": {"nome": "Mario"}},
        )
        self.assertNotIn("stato", campi)
        self.assertNotIn("creato_da_user_id", campi)

    # ⛔ Il contratto: chi crea una bozza DEVE dire di che cosa e'. Il test
    #    guarda la FIRMA e non una chiamata, perche' e' li' che il default
    #    tornerebbe — reintrodurlo non romperebbe nessuna chiamata esistente.
    def test_ambito_non_ha_un_default(self):
        import inspect

        firma = inspect.signature(EmailOutboxService.prepare_draft)
        self.assertIs(
            firma.parameters["ambito"].default, inspect.Parameter.empty,
            "`ambito` ha di nuovo un default: «non dichiarato» e «di sistema» "
            "tornerebbero a essere lo stesso valore.",
        )

    # Scopo: template non trovato → l'errore risale, nessuna bozza.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_prepare_draft_template_not_found(self, MockRepo, MockDispatch):
        MockDispatch.return_value.resolve_and_render.side_effect = ServiceError(
            code="E_EMAIL_TEMPLATE_NON_CONFIGURATO", message="x",
        )
        with self.assertRaises(ServiceError):
            EmailOutboxService().prepare_draft(
                codice_template="INESISTENTE", destinatario="d@t.com", variabili={}, ambito="SISTEMA",
            )
        MockRepo.return_value.bozza_crea.assert_not_called()


class DaDocumentoTests(TestCase):

    _DATI = {
        "documento_generato_id": 5, "sorgente_tipo_id": 12, "documento_tipo": "Preventivo",
        "documento_numero": "P-7", "documento_data": date(2026, 12, 21),
        "controparte": "Rossi Srl", "azienda": "Acme Spa",
    }

    # Scopo: ⭐ D-32 e D-10: il BE rende `INVIO_DOCUMENTO` con la sorgente del
    #        documento e le sei variabili, e passa il testo al verbo.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_rende_invio_documento_con_la_sorgente_e_passa_il_testo(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.dati_invio_documento.return_value = self._DATI
        repo.bozza_da_documento.return_value = 10
        repo.get_outbox.return_value = _MOCK_BOZZA
        repo.destinatari_proposti.return_value = [{"email": "c@t.com", "predefinito": True}]
        dispatch = MockDispatch.return_value
        dispatch.resolve_and_render.return_value = (
            _MOCK_TEMPLATE, _MOCK_ACCOUNT, "Preventivo n. P-7", "<p>corpo</p>", "corpo",
        )

        esito = EmailOutboxService().da_documento(
            documento_generato_id=5, ambito="OPERATORE", operatore="Mario Bianchi",
            unita_organizzativa_id=4,
        )

        kw = dispatch.resolve_and_render.call_args.kwargs
        self.assertEqual(kw["codice_template"], TEMPLATE_INVIO_DOCUMENTO)
        self.assertEqual(kw["sorgente_tipo_id"], 12)
        self.assertEqual(kw["unita_organizzativa_id"], 4)
        self.assertEqual(
            set(kw["variabili"]),
            {"documento_tipo", "documento_numero", "documento_data", "controparte", "azienda", "operatore"},
        )
        self.assertEqual(kw["variabili"]["operatore"], "Mario Bianchi")
        # D-34: la data del documento, nel formato delle date di stampa.
        self.assertEqual(kw["variabili"]["documento_data"], "21-12-2026")
        repo.bozza_da_documento.assert_called_once_with(
            documento_generato_id=5, ambito="OPERATORE", oggetto="Preventivo n. P-7",
            corpo_html="<p>corpo</p>", corpo_testo="corpo", email_template_id=1,
            contesto_json=kw["variabili"],
        )
        self.assertEqual(esito["bozza"], _MOCK_BOZZA)
        self.assertEqual(esito["destinatari_proposti"], repo.destinatari_proposti.return_value)

    # Scopo: un tipo di documento senza data (D-35) la da' NULL, e NULL resta:
    #        `render_template` lascia `{{documento_data}}` scritto e l'operatore
    #        lo vede. Una stringa vuota darebbe «del » nel testo, senza avviso.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_documento_senza_data_lascia_la_variabile_senza_valore(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.dati_invio_documento.return_value = {**self._DATI, "documento_data": None}
        repo.bozza_da_documento.return_value = 10
        repo.get_outbox.return_value = _MOCK_BOZZA
        MockDispatch.return_value.resolve_and_render.return_value = (
            _MOCK_TEMPLATE, _MOCK_ACCOUNT, "o", "<p>c</p>", "c",
        )

        EmailOutboxService().da_documento(
            documento_generato_id=5, ambito="REPARTO", operatore="x",
        )

        variabili = MockDispatch.return_value.resolve_and_render.call_args.kwargs["variabili"]
        self.assertIsNone(variabili["documento_data"])

    # Scopo: la stampa che non c'e' o non si vede → 404 col codice del DB, e
    #        nessun template ne' verbo chiamato.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_stampa_non_visibile_e_404_e_nessuna_bozza(self, MockRepo, MockDispatch):
        MockRepo.return_value.dati_invio_documento.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            EmailOutboxService().da_documento(
                documento_generato_id=5, ambito="OPERATORE", operatore="x",
            )
        self.assertEqual(ctx.exception.code, "E_EMAIL_DOCUMENTO_NON_TROVATO")
        self.assertEqual(ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 404)
        MockDispatch.return_value.resolve_and_render.assert_not_called()
        MockRepo.return_value.bozza_da_documento.assert_not_called()


class UpdateDraftTests(TestCase):

    # Scopo: il delta passa intero al verbo (le chiavi le giudica lui), e la
    #        bozza si rilegge solo DOPO, per la risposta.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_il_delta_va_al_verbo_senza_rileggere_la_bozza(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.get_outbox.return_value = _MOCK_BOZZA
        ordine = MagicMock()
        ordine.attach_mock(repo.bozza_modifica, "bozza_modifica")
        ordine.attach_mock(repo.get_outbox, "get_outbox")

        EmailOutboxService().update_draft(10, oggetto="Nuovo", destinatari_cc=["a@t.com"])

        self.assertEqual(
            ordine.mock_calls,
            [call.bozza_modifica(10, {"oggetto": "Nuovo", "destinatari_cc": ["a@t.com"]}),
             call.get_outbox(10)],
        )

    # Scopo: `ambito` arriva al verbo in maiuscolo, come dalla rotta che fa
    #        nascere la bozza; un `null` passa com'e' (lo giudica il verbo).
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_l_ambito_va_al_verbo_in_maiuscolo(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.get_outbox.return_value = _MOCK_BOZZA
        for chiesto, passato in ((" reparto ", "REPARTO"), ("OPERATORE", "OPERATORE"), (None, None)):
            with self.subTest(chiesto=chiesto):
                repo.bozza_modifica.reset_mock()
                EmailOutboxService().update_draft(10, ambito=chiesto)
                repo.bozza_modifica.assert_called_once_with(10, {"ambito": passato})

    # Scopo: `destinatari_cc` che non e' una lista di stringhe → 400 E_OUTBOX
    #        prima del verbo (il cast del DB sarebbe un 500).
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_update_draft_cc_non_lista_rifiutato(self, MockRepo, MockDispatch):
        with self.assertRaises(ServiceError) as ctx:
            EmailOutboxService().update_draft(10, destinatari_cc="a@t.com")
        self.assertEqual(ctx.exception.code, "E_OUTBOX")
        MockRepo.return_value.bozza_modifica.assert_not_called()


class ConfirmAndSendTests(TestCase):

    # Scopo: ⭐ la conferma per prima (committata prima dello SMTP), poi la
    #        riga si spedisce dalla sede unica col job, con l'account che la
    #        conferma ha scritto sulla riga. La bozza il BE non la tocca: la
    #        chiude il DB con l'esito (D-28).
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_conferma_poi_spedisce_la_riga_con_l_account_della_riga(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.bozza_conferma.return_value = 99
        log = {"id": 99, "ambito": "OPERATORE", "email_account_id": 3}
        repo.get_log.return_value = log
        repo.get_account_with_password.return_value = _MOCK_ACCOUNT
        repo.get_outbox.return_value = {**_MOCK_BOZZA, "stato": "SIMULATA"}
        dispatch = MockDispatch.return_value
        ordine = MagicMock()
        ordine.attach_mock(repo.bozza_conferma, "bozza_conferma")
        ordine.attach_mock(dispatch.spedisci_riga_registro, "spedisci_riga_registro")

        esito = EmailOutboxService().confirm_and_send(10)

        self.assertEqual(
            ordine.mock_calls,
            [call.bozza_conferma(10), call.spedisci_riga_registro(99, _MOCK_ACCOUNT, log)],
        )
        repo.get_account_with_password.assert_called_once_with(3)
        self.assertEqual(esito["stato"], "SIMULATA")

    # Scopo: un account che non si legge (patto rotto: la conferma l'ha appena
    #        risolto) → errore col codice dell'account, nessuna spedizione.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_senza_account_sulla_riga_non_spedisce(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.bozza_conferma.return_value = 99
        repo.get_log.return_value = {"id": 99, "ambito": "OPERATORE", "email_account_id": 3}
        repo.get_account_with_password.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            EmailOutboxService().confirm_and_send(10)
        self.assertEqual(ctx.exception.code, "E_EMAIL_ACCOUNT_NON_CONFIGURATO")
        MockDispatch.return_value.spedisci_riga_registro.assert_not_called()


class CancelDraftTests(TestCase):

    # Scopo: i percorsi resi dal verbo si cancellano DOPO il commit, e solo
    #        quelli.
    @patch("apps.core.services.email_outbox_service._delete_file")
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_i_file_resi_dal_verbo_si_cancellano_dopo_il_commit(self, MockRepo, MockDispatch, mock_delete):
        repo = MockRepo.return_value
        repo.bozza_annulla.return_value = ["2026/12/a.pdf", "2026/12/b.pdf"]
        repo.get_outbox.return_value = {**_MOCK_BOZZA, "stato": "CANCELLED"}
        tx, callback = _tx_finto()
        with patch(_TX, tx):
            EmailOutboxService().cancel_draft(10)
            mock_delete.assert_not_called()
            for cb in callback:
                cb()
        self.assertEqual(
            mock_delete.call_args_list, [call("2026/12/a.pdf"), call("2026/12/b.pdf")],
        )


class AttachmentTests(TestCase):

    # Scopo: il file si scrive sotto la radice, poi la riga col verbo, col
    #        percorso relativo e il peso vero. Nessun controllo di formato o
    #        di limiti nel BE: li fa il DB.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_il_file_si_scrive_poi_la_riga_col_verbo(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.bozza_allega_file.return_value = 50
        repo.get_allegato.return_value = {"id": 50}
        with tempfile.TemporaryDirectory() as radice, \
                patch("apps.core.services.email_outbox_service.radice_allegati", return_value=radice):
            esito = EmailOutboxService().add_attachment(10, "doc.xyz", b"abc", "application/x-qualunque")
            kw = repo.bozza_allega_file.call_args.kwargs
            self.assertTrue(os.path.isfile(os.path.join(radice, kw["file_path"])))
        self.assertEqual(esito, {"id": 50})
        self.assertEqual(repo.bozza_allega_file.call_args.args, (10,))
        self.assertEqual(
            (kw["nome_file"], kw["mime_type"], kw["dimensione_bytes"]),
            ("doc.xyz", "application/x-qualunque", 3),
        )
        self.assertTrue(kw["file_path"].endswith(".xyz"))

    # Scopo: ⚠️ se il verbo rifiuta, il file appena scritto si toglie e
    #        l'errore risale.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_riga_rifiutata_toglie_il_file_scritto(self, MockRepo, MockDispatch):
        MockRepo.return_value.bozza_allega_file.side_effect = RuntimeError("rifiuto del DB")
        with tempfile.TemporaryDirectory() as radice, \
                patch("apps.core.services.email_outbox_service.radice_allegati", return_value=radice), \
                patch("apps.core.services.email_allegati_storage.radice_allegati", return_value=radice):
            with self.assertRaises(RuntimeError):
                EmailOutboxService().add_attachment(10, "a.pdf", b"x", "application/pdf")
            rimasti = [f for _, _, files in os.walk(radice) for f in files]
        self.assertEqual(rimasti, [])

    # Scopo: il file si cancella (dopo il commit) solo se il verbo ne rende il
    #        percorso: un file ancora citato, o quello di una stampa, resta.
    @patch("apps.core.services.email_outbox_service._delete_file")
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_togliere_cancella_il_file_solo_se_il_verbo_lo_rende(self, MockRepo, MockDispatch, mock_delete):
        repo = MockRepo.return_value
        for percorso, attese in (("2026/12/a.pdf", [call("2026/12/a.pdf")]), (None, [])):
            with self.subTest(percorso=percorso):
                mock_delete.reset_mock()
                repo.bozza_togli_allegato.return_value = percorso
                tx, callback = _tx_finto()
                with patch(_TX, tx):
                    EmailOutboxService().remove_attachment(50)
                    for cb in callback:
                        cb()
                self.assertEqual(mock_delete.call_args_list, attese)

    # Scopo: il picker «allega documento» passa il file della stampa al verbo.
    @patch(_DISPATCH)
    @patch(_REPO, autospec=True)
    def test_allegare_una_stampa_passa_il_file_al_verbo(self, MockRepo, MockDispatch):
        repo = MockRepo.return_value
        repo.bozza_allega_documento.return_value = 51
        repo.get_allegato.return_value = {"id": 51}
        self.assertEqual(EmailOutboxService().add_documento(10, 77), {"id": 51})
        repo.bozza_allega_documento.assert_called_once_with(10, 77)


class DeleteFileTests(TestCase):

    # Scopo: ⛔ Un `file_path` che esce dalla radice (assoluto o con `..`) non
    #        si cancella: con un `os.path.join` nudo un path assoluto scartava
    #        la radice e toglieva un file qualunque.
    @patch("apps.core.services.email_outbox_service.os.remove")
    def test_un_percorso_fuori_radice_non_si_cancella(self, mock_remove):
        with tempfile.TemporaryDirectory() as radice, \
                patch("apps.core.services.email_allegati_storage.radice_allegati", return_value=radice):
            _delete_file("/etc/passwd")
            _delete_file("../fuori.pdf")
            mock_remove.assert_not_called()

            _delete_file("2026/09/dentro.pdf")
            mock_remove.assert_called_once_with(os.path.join(radice, "2026", "09", "dentro.pdf"))


class CodiciTests(TestCase):

    # Scopo: Un `file_path` che esce dalla radice (viene dal database, non da
    #        una persona) → 500 `E_EMAIL_ALLEGATO_PERCORSO_NON_VALIDO`.
    def test_percorso_fuori_radice_e_500(self):
        from apps.core.services.email_allegati_storage import percorso_allegato

        with tempfile.TemporaryDirectory() as radice, \
                patch("apps.core.services.email_allegati_storage.radice_allegati", return_value=radice):
            with self.assertRaises(ServiceError) as ctx:
                percorso_allegato("../fuori.pdf")
        self.assertEqual(ctx.exception.code, "E_EMAIL_ALLEGATO_PERCORSO_NON_VALIDO")
        self.assertEqual(ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 500)

    # Scopo: Nessun template per l'invio, dopo il ripiego → 500
    #        `E_EMAIL_TEMPLATE_NON_CONFIGURATO`, sia dalla preparazione della
    #        bozza sia da una mail di sistema: e' la stessa risoluzione.
    @patch("apps.core.services.email_service.EmailRepository", autospec=True)
    def test_template_non_configurato_e_500(self, MockDispatchRepo):
        from apps.core.services.email_service import EmailDispatchService

        MockDispatchRepo.return_value.resolve_template.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            EmailDispatchService().resolve_and_render(codice_template="INESISTENTE", variabili={})
        self.assertEqual(ctx.exception.code, "E_EMAIL_TEMPLATE_NON_CONFIGURATO")
        self.assertEqual(ErrorPolicyRegistry.resolve(ctx.exception.code).http_status, 500)
        MockDispatchRepo.return_value.resolve_account.assert_not_called()
