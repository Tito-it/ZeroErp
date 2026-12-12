# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per InvitoPortaleService.
#        Mock DB + SMTP + repository. Compatibile CI senza DB reale.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1)  InvitoPortaleTests.test_invia_invito_cliente_happy_path
2)  InvitoPortaleTests.test_invia_invito_cliente_not_found — 404 E_CLIENTE_NON_TROVATO (E-4)
2b) InvitoPortaleTests.test_invia_invito_fornitore_not_found — 404 E_FORNITORE_NON_TROVATO (E-4)
3)  InvitoPortaleTests.test_invia_invito_fornitore_happy_path
4)  InvitoPortaleTests.test_email_vuota_solleva
5)  InvitoPortaleTests.test_reinvia_emette_sulla_veste
5b) InvitoPortaleTests.test_reinvio_a_chi_non_ha_mai_attivato_resta_invito (M-3)
6)  InvitoPortaleTests.test_invia_invito_riusa_auth_user_esistente_flow_cross
7)  InvitoPortaleTests.test_cross_non_riattiva_identita_disattivata
8)  InvitoPortaleTests.test_identita_gia_attiva_solleva
9)  InvitoPortaleTests.test_secondo_referente_nasce_con_la_sua_veste — D-M7: la veste si cerca per credenziale
10) InvitoPortaleTests.test_rifiuto_del_verbo_niente_token — `E_CREDENZIALE_DA_CONFERMARE` del DB: niente token, niente email
11) InvitoPortaleTests.test_build_display_name_pg_e_pf
12) InvitoClienteAziendaTests.test_email_non_partita_risponde_inviato_false (F-3)
13) InvitoClienteAziendaTests.test_veste_cliente_sull_azienda_dell_operatore
14) InvitoClienteAziendaTests.test_reinvio_con_password_emette_sulla_stessa_veste
15) GetStatoAccessiTests.test_cliente_un_elenco_di_vesti_cliente
16) GetStatoAccessiTests.test_fornitore_solo_portale
17) GetStatoAccessiTests.test_cliente_not_found_solleva
17b) GetStatoAccessiTests.test_email_suggerita_dall_identita_esistente — il primo referente vince sui contatti
17d) GetStatoAccessiTests.test_email_suggerita_dai_contatti_del_ruolo — senza identita', i contatti del ruolo
17e) GetStatoAccessiTests.test_email_suggerita_nessuna — niente identita' ne' contatto: None
17f) GetStatoAccessiTests.test_email_suggerita_coi_contatti_bloccati — D-SO-12: i contatti non si leggono
18) DisattivaVesteTests.test_disattiva_cliente_portale_attivo_revoca_e_chiude — anche sessioni della veste e cache
19) DisattivaVesteTests.test_disattiva_veste_di_un_altro_soggetto_404 — E_VESTE_NON_TROVATA
20) DisattivaVesteTests.test_disattiva_fornitore_portale
21) DisattivaVesteTests.test_disattiva_cliente_identita_gia_disattiva_idempotente
"""

from unittest import TestCase
from unittest.mock import patch

from django.db import DatabaseError

from apps.core.services.service_errors import ServiceError

_SVC_PATH = "apps.portale.services.invito_portale_service"
_REPO = f"{_SVC_PATH}.PortaleRepository"
_AUTH_REPO = f"{_SVC_PATH}.AuthRepository"
# Token, email, link e firma sono del building block `invito_veste` (L-3):
# il service lo costruisce, e i suoi collaboratori si fingono li'.
_BB = "apps.core.services.invito_veste"
_TOKEN_SVC = f"{_BB}.TokenService"
# Le chiusure della veste spenta stanno nel BB (`InvitoVeste.chiudi_veste_spenta`).
_BLOCCA = f"{_BB}.blocca_token_sessioni"
_INVALIDATE = f"{_BB}.invalidate_user"
_EMAIL_SVC = f"{_BB}.EmailDispatchService"
_SETTINGS = f"{_BB}.settings"
# ⭐ Dal 2026-12-04 il link di una veste CLIENTE parte dalla porta principale
#    dell'azienda (`InvitoVeste._base_del_link`, brief-db-accessi-area-clienti
#    §5.14.6 punto 3): qui la si finge, il DB non c'e'.
_PORTE = f"{_BB}.PorteRepository"
_URL_PORTA = "https://www.clienti.azienda.test/rossi"
# L'azienda della veste CLIENTE e' quella di lavoro dell'operatore
# (`_azienda_di_lavoro`, BB `emittente_per_scrivere`): qui si finge.
_AZIENDA = f"{_SVC_PATH}.InvitoPortaleService._azienda_di_lavoro"
_AZIENDA_SR = 77
# L'operatore che invita: il servizio lo passa a `_azienda_di_lavoro` (finta).
_OPERATORE = sentinel("_OPERATORE")


# Scopo: La credenziale di un'email come la legge
#        `AuthRepository.get_credenziale_per_email` (la stessa lettura del
#        rifiuto del DB): qui contano solo id e username.
def _credenziale(auth_user_id: int) -> dict:
    return {"auth_user_id": auth_user_id, "username": f"u{auth_user_id}", "vesti": []}


# Scopo: La riga del verbo `fn_invita_veste` (firma con l'email).
def _invitata(identita_id: int, auth_user_id: int, *, riusata: bool) -> dict:
    return {"identita_id": identita_id, "auth_user_id": auth_user_id, "riusata": riusata}


class InvitoPortaleTests(TestCase):

    def setUp(self) -> None:
        patcher = patch(_AZIENDA, return_value=_AZIENDA_SR)
        self.azienda = patcher.start()
        self.addCleanup(patcher.stop)
        patcher_porte = patch(_PORTE, autospec=True)
        self.porte = patcher_porte.start().return_value
        self.porte.url_porta_principale.return_value = _URL_PORTA
        self.addCleanup(patcher_porte.stop)

    # Scopo: Flusso invito cliente: auth_user nuovo + identita creata
    # disattivata + token INVITO + email inviata + timestamp aggiornato.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_invia_invito_cliente_happy_path(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-000123",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "uuid-1",
            "ragione_sociale": "ACME S.p.A.",
            "cognome": None,
            "nome": None,
            "codice_fiscale": None,
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = None  # utente nuovo
        MockAuth.return_value.auth_user_ha_password.return_value = False  # segnaposto `!`
        repo.find_veste_credenziale.return_value = None  # identita nuova
        repo.invita_veste.return_value = _invitata(500, 200, riusata=False)

        auth = MockAuth.return_value
        auth.set_deve_cambiare_password.return_value = True
        auth.segna_invito_inviato.return_value = "2026-11-27T10:00:00+00:00"

        token = MockToken.return_value
        token.emetti_invito.return_value = "tk_abc"

        MockEmail.return_value.send_email.return_value = (1, True)


        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        result = svc.invia_invito_cliente(
            cliente_id=42,
            email="admin@acme.test",
            invitato_da_user_id=1,
            operatore=_OPERATORE,
        )

        self.assertTrue(result["inviato"])
        self.assertEqual(result["auth_user_id"], 200)
        self.assertEqual(result["identita_id"], 500)
        self.assertTrue(result["nuovo_utente"])
        self.assertFalse(result["is_cross"])
        self.assertIn("***", result["email"])
        # Flow INVITO (email nuova): credenziale e veste le crea il verbo del
        # DB con l'email (la veste SPENTA: si accende al consumo del token,
        # M-3), sull'azienda di lavoro dell'operatore. Il nome della
        # credenziale nuova viene dal soggetto.
        create_kwargs = repo.invita_veste.call_args.kwargs
        self.assertEqual(create_kwargs["email"], "admin@acme.test")
        self.assertEqual(create_kwargs["emittente_soggetto_ruolo_id"], _AZIENDA_SR)
        self.assertIsNone(create_kwargs["riusa_auth_user_id"])
        self.assertEqual(create_kwargs["nome"], "ACME")
        self.assertEqual(create_kwargs["cognome"], "S.p.A.")
        # Il cambio password obbligatorio e\' della credenziale (D-7), non della veste.
        self.assertNotIn("deve_cambiare_password", create_kwargs)
        token_kwargs = token.emetti_invito.call_args.kwargs
        self.assertEqual(token_kwargs["tipo"], "INVITO_PORTALE")
        self.assertEqual(token.emetti_invito.call_args.args, (500,))
        MockEmail.return_value.send_email.assert_called_once()
        auth.set_deve_cambiare_password.assert_not_called()
        auth.segna_invito_inviato.assert_called_once_with(500)

    # Scopo: cliente inesistente -> 404 E_CLIENTE_NON_TROVATO (E-4: prima
    # E_INVITO_PORTALE, cioe' 400), nessun side-effect.
    @patch(_REPO, autospec=True)
    def test_invia_invito_cliente_not_found(self, MockRepo):
        MockRepo.return_value.get_cliente_info.return_value = None
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertRaises(ServiceError) as ctx:
            InvitoPortaleService().invia_invito_cliente(
                cliente_id=999,
                email="a@b.it",
                invitato_da_user_id=1,
                operatore=_OPERATORE,
            )
        self.assertEqual(ctx.exception.code, "E_CLIENTE_NON_TROVATO")

    # Scopo: fornitore inesistente -> 404 E_FORNITORE_NON_TROVATO (E-4).
    @patch(_REPO, autospec=True)
    def test_invia_invito_fornitore_not_found(self, MockRepo):
        MockRepo.return_value.get_fornitore_info.return_value = None
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertRaises(ServiceError) as ctx:
            InvitoPortaleService().invia_invito_fornitore(
                fornitore_id=999,
                email="a@b.it",
                invitato_da_user_id=1,
            )
        self.assertEqual(ctx.exception.code, "E_FORNITORE_NON_TROVATO")

    # Scopo: Flusso invito fornitore — stesso scheletro, ruolo FORNITORE_PORTALE.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_invia_invito_fornitore_happy_path(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = {
            "fornitore_id": 77,
            "soggetto_ruolo_id": 101,
            "soggetto_id": "uuid-2",
            "ragione_sociale": "Fornitore Test",
            "cognome": None,
            "nome": None,
            "codice_fiscale": None,
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = None
        MockAuth.return_value.auth_user_ha_password.return_value = False
        repo.find_veste_credenziale.return_value = None
        repo.invita_veste.return_value = _invitata(501, 201, riusata=False)

        MockAuth.return_value.set_deve_cambiare_password.return_value = True
        MockAuth.return_value.segna_invito_inviato.return_value = "2026-11-27T10:00:00+00:00"
        MockToken.return_value.emetti_invito.return_value = "tk_xyz"
        MockEmail.return_value.send_email.return_value = (1, True)


        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        result = svc.invia_invito_fornitore(
            fornitore_id=77,
            email="buyer@fornitore.test",
            invitato_da_user_id=1,
        )

        self.assertTrue(result["inviato"])
        self.assertEqual(result["auth_user_id"], 201)
        self.assertEqual(result["identita_id"], 501)
        self.assertFalse(result["is_cross"])
        # Il fornitore: la veste senza azienda (limite dichiarato del DB).
        kwargs = repo.invita_veste.call_args.kwargs
        self.assertEqual(kwargs["ruolo_applicativo"], "FORNITORE_PORTALE")
        self.assertIsNone(kwargs["emittente_soggetto_ruolo_id"])
        self.azienda.assert_not_called()
        # Il cambio password obbligatorio e\' della credenziale (D-7), non della veste.
        self.assertNotIn("deve_cambiare_password", kwargs)
        # Senza azienda non c'e' porta: il link parte da FRONTEND_URL.
        self.porte.url_porta_principale.assert_not_called()
        self.assertTrue(
            MockEmail.return_value.send_email.call_args.kwargs["variabili"]["link"]
            .startswith("https://localhost/"),
        )

    # Scopo: Email vuota -> errore immediato, nessuna query.
    @patch(_REPO, autospec=True)
    def test_email_vuota_solleva(self, MockRepo):
        MockRepo.return_value.get_cliente_info.return_value = {
            "billing_account_id": 1,
            "ba_codice": "BA-0001",
            "soggetto_ruolo_id": 1,
            "soggetto_id": "u",
            "ragione_sociale": "X",
        }
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertRaises(ServiceError) as ctx:
            InvitoPortaleService().invia_invito_cliente(
                cliente_id=1, email="", invitato_da_user_id=1,
                operatore=_OPERATORE,
            )
        self.assertEqual(ctx.exception.code, "E_INVITO_PORTALE")

    # Scopo: Il reinvio emette di nuovo sulla stessa veste.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_reinvia_emette_sulla_veste(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        # Identita gia' esistente ma disattivata (invito scaduto o revoca
        # — caso legittimo di reinvio). Post §8.4.1 guard: il reinvio su
        # identita attiva e' vietato (l'utente ha gia' accesso).
        repo.find_veste_credenziale.return_value = {
            "identita_id": 500,
            "auth_user_id": 200,
            "attivo": False,
            "invito_inviato_at": None,
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(200)
        MockAuth.return_value.set_deve_cambiare_password.return_value = True
        MockAuth.return_value.segna_invito_inviato.return_value = "2026-11-27T10:00:00+00:00"
        MockToken.return_value.emetti_invito.return_value = "new_tk"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        svc.reinvia_invito_cliente(
            cliente_id=42,
            email="admin@acme.test",
            invitato_da_user_id=1,
            operatore=_OPERATORE,
        )
        # Il reinvio emette sulla VESTE (identita 500): i link precedenti li
        # spegne il verbo, per veste e non per credenziale (sul DB vero:
        # `core/tests/db/test_token_veste_db`).
        MockToken.return_value.emetti_invito.assert_called_once()
        self.assertEqual(MockToken.return_value.emetti_invito.call_args.args, (500,))

    # Scopo: M-3 — reinvio a chi NON ha mai attivato: l'auth_user esiste
    # (l'ha creato il primo invito) ma ha ancora il segnaposto, e l'identita'
    # e' disattivata. Deve restare nel flow INVITO — token INVITO_PORTALE,
    # scelta della password — e non cadere nel CROSS. Fino al 2026-09-24 il
    # flusso si sceglieva da «l'auth_user e' stato appena creato» e questo
    # reinvio era impossibile.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_reinvio_a_chi_non_ha_mai_attivato_resta_invito(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(200)  # creato dal primo invito
        MockAuth.return_value.auth_user_ha_password.return_value = False  # mai attivato
        repo.find_veste_credenziale.return_value = {
            "identita_id": 500,
            "auth_user_id": 200,
            "attivo": False,
            "invito_inviato_at": None,
        }
        MockAuth.return_value.segna_invito_inviato.return_value = "2026-11-27T10:00:00+00:00"
        MockToken.return_value.emetti_invito.return_value = "tk_re"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        result = svc.reinvia_invito_cliente(
            cliente_id=42,
            email="admin@acme.test",
            invitato_da_user_id=1,
            operatore=_OPERATORE,
        )

        self.assertFalse(result["is_cross"])
        self.assertFalse(result["nuovo_utente"])
        self.assertEqual(
            MockToken.return_value.emetti_invito.call_args.kwargs["tipo"], "INVITO_PORTALE"
        )
        MockAuth.return_value.auth_user_ha_password.assert_called_once_with(200)
        # L'identita' resta disattivata: la attiva il consumo del token. Il
        # repository non ha piu' un `riattiva_identita` (mock `autospec`:
        # `hasattr` legge la classe vera), quindi il servizio non la riattiva.
        self.assertFalse(hasattr(repo, "riattiva_identita"))
        # Il reinvio di una veste che la credenziale ha gia': niente verbo
        # dell'invito, niente consenso da chiedere.
        repo.invita_veste.assert_not_called()

    # Scopo: Se email esiste gia' in auth_user (operatore o altra veste
    # portale), il service entra nel flow CROSS §8.4.1:
    #  - NON crea un nuovo auth_user (l'utente ce l'ha gia')
    #  - Crea una 2a identita portale con `attivo=false` e
    #    `deve_cambiare_password=false`
    #  - Genera token tipo `ATTIVAZIONE_PORTALE_CROSS` (non INVITO_PORTALE)
    #  - NON setta password temporanea (l'utente usa la sua password
    #    esistente)
    #  - NON chiama `set_deve_cambiare_password` (niente cambio pw forzato
    #    in attivazione cross)
    #  - L'attivazione (§8.4.2) attiva l'identita senza chiedere password.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_invia_invito_riusa_auth_user_esistente_flow_cross(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)  # auth_user gia' esistente
        MockAuth.return_value.auth_user_ha_password.return_value = True  # ... con una password vera
        repo.find_veste_credenziale.return_value = None  # ma veste CLIENTE nuova
        repo.invita_veste.return_value = _invitata(501, 999, riusata=True)

        MockAuth.return_value.segna_invito_inviato.return_value = "2026-11-27T10:00:00+00:00"
        MockToken.return_value.emetti_invito.return_value = "tk_cross"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        result = svc.invia_invito_cliente(
            cliente_id=42,
            email="existing@acme.test",
            invitato_da_user_id=1,
            operatore=_OPERATORE,
            riusa_auth_user_id=999,
        )

        # Contract di ritorno flag cross + nuovo_utente False
        self.assertEqual(result["auth_user_id"], 999)
        self.assertEqual(result["identita_id"], 501)
        self.assertFalse(result["nuovo_utente"])
        self.assertTrue(result["is_cross"])

        # La credenziale che c'e' la riusa il verbo del DB col consenso
        # dell'operatore, che passa com'e'.
        create_kwargs = repo.invita_veste.call_args.kwargs
        self.assertEqual(create_kwargs["riusa_auth_user_id"], 999)
        # Il cambio password obbligatorio e\' della credenziale (D-7), non della veste.
        self.assertNotIn("deve_cambiare_password", create_kwargs)

        # Token tipo CROSS (non INVITO_PORTALE)
        token_kwargs = MockToken.return_value.emetti_invito.call_args.kwargs
        self.assertEqual(token_kwargs["tipo"], "ATTIVAZIONE_PORTALE_CROSS")
        self.assertEqual(MockToken.return_value.emetti_invito.call_args.args, (501,))

        # Nessun reset flag (flow cross salta completamente quella riga)
        MockAuth.return_value.set_deve_cambiare_password.assert_not_called()

        # Timestamp invito settato sulla nuova identita CROSS
        MockAuth.return_value.segna_invito_inviato.assert_called_once_with(501)

    # Scopo: Flow CROSS + identita gia' esistente ma disattivata.
    # Il service NON deve riattivarla: l'attivazione della veste avviene
    # al consumo del token ATTIVAZIONE_PORTALE_CROSS (§8.4.2). Il test
    # verifica che nessun UPDATE di riattivazione venga emesso.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_cross_non_riattiva_identita_disattivata(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)  # esistente → flow CROSS
        MockAuth.return_value.auth_user_ha_password.return_value = True
        # Identita CROSS gia' creata in passato ma disattivata (invito
        # scaduto o revoca admin): riattivazione deve avvenire SOLO con
        # consumo del token CROSS.
        repo.find_veste_credenziale.return_value = {
            "identita_id": 501,
            "auth_user_id": 999,
            "attivo": False,
            "invito_inviato_at": None,
        }
        MockAuth.return_value.segna_invito_inviato.return_value = "2026-11-27T10:00:00+00:00"
        MockToken.return_value.emetti_invito.return_value = "tk_cross_reinv"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        svc.invia_invito_cliente(
            cliente_id=42,
            email="existing@acme.test",
            invitato_da_user_id=1,
            operatore=_OPERATORE,
        )

        # Verifica diretta sul repository: la riattiva_identita NON deve
        # essere chiamata per il flow CROSS (l'attivazione e' delegata al
        # consumo del token CROSS in §8.4.2). Il metodo non esiste piu'.
        self.assertFalse(hasattr(repo, "riattiva_identita"))

    # Scopo: Guard §8.4.1 BUG1. Se per (soggetto_ruolo, ruolo_applicativo)
    # esiste gia' un'identita ATTIVA, il primo invito (e il reinvio) devono
    # fallire con E_INVITO_PORTALE. Semantica: l'utente ha gia' accesso al
    # portale, un nuovo invito non ha senso; per credenziali usa il reset
    # password self-service.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_identita_gia_attiva_solleva(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)  # email esistente → CROSS
        repo.find_veste_credenziale.return_value = {
            "identita_id": 500,
            "auth_user_id": 999,
            "attivo": True,  # ← gia' attiva
            "invito_inviato_at": None,
        }

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()

        with self.assertRaises(ServiceError) as ctx:
            svc.invia_invito_cliente(
                cliente_id=42,
                email="existing@acme.test",
                invitato_da_user_id=1,
                operatore=_OPERATORE,
            )
        self.assertEqual(ctx.exception.code, "E_INVITO_PORTALE")
        # Nessun token emesso, nessuna identita creata.
        repo.invita_veste.assert_not_called()
        MockToken.return_value.emetti_invito.assert_not_called()

    # Scopo: Un secondo referente sullo stesso cliente (D-M7, giro 4 del
    # brief-db-accessi-area-clienti, 2026-11-28): la veste si cerca per
    # (credenziale, ruolo, tipo), quindi la persona nuova non trova la veste
    # del primo referente e ne nasce una sua, spenta. Fino ad allora la veste
    # di un altro auth_user sul ruolo era un errore («collegata a un altro
    # utente»).
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_secondo_referente_nasce_con_la_sua_veste(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        # La persona nuova (999) non ha vesti su questo cliente: quella del
        # primo referente (888) non la riguarda.
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)
        MockAuth.return_value.auth_user_ha_password.return_value = True
        repo.find_veste_credenziale.return_value = None
        repo.invita_veste.return_value = _invitata(501, 999, riusata=True)
        MockAuth.return_value.segna_invito_inviato.return_value = "2026-11-28T10:00:00+00:00"
        MockToken.return_value.emetti_invito.return_value = "tok"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().invia_invito_cliente(
            cliente_id=42,
            email="seconda@acme.test",
            invitato_da_user_id=1,
            operatore=_OPERATORE,
            riusa_auth_user_id=999,
        )
        repo.find_veste_credenziale.assert_called_once_with(999, 100, "CLIENTE", _AZIENDA_SR)
        repo.invita_veste.assert_called_once_with(
            email="seconda@acme.test",
            soggetto_ruolo_id=100,
            ruolo_applicativo="CLIENTE",
            emittente_soggetto_ruolo_id=_AZIENDA_SR,
            riusa_auth_user_id=999,
            nome="ACME",
            cognome=None,
        )
        self.assertEqual(result["identita_id"], 501)

    # Scopo: L'email ha gia' una credenziale e l'operatore non ha confermato
    # il riuso: il verbo del DB rifiuta (`E_CREDENZIALE_DA_CONFERMARE`, che
    # l'API rende 409 e il pannello trasforma nel dialog del consenso). Il
    # rifiuto risale com'e', e prima del token: niente link, niente email.
    # ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 11):
    # fino ad allora la credenziale che c'era si riusava in silenzio.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_rifiuto_del_verbo_niente_token(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-42",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "u",
            "ragione_sociale": "ACME",
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)
        repo.find_veste_credenziale.return_value = None
        repo.invita_veste.side_effect = DatabaseError("E_CREDENZIALE_DA_CONFERMARE")

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertRaises(DatabaseError):
            InvitoPortaleService().invia_invito_cliente(
                cliente_id=42,
                email="existing@acme.test",
                invitato_da_user_id=1,
                operatore=_OPERATORE,
            )
        self.assertIsNone(repo.invita_veste.call_args.kwargs["riusa_auth_user_id"])
        MockToken.return_value.emetti_invito.assert_not_called()
        MockEmail.return_value.send_email.assert_not_called()

    # Scopo: Display name preferisce ragione_sociale; fallback PF cognome+nome.
    def test_build_display_name_pg_e_pf(self) -> None:
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        pg = {"ragione_sociale": "ACME S.p.A.", "cognome": None, "nome": None}
        self.assertEqual(InvitoPortaleService._build_display_name(pg), "ACME S.p.A.")
        pf = {"ragione_sociale": None, "cognome": "Rossi", "nome": "Mario"}
        self.assertEqual(InvitoPortaleService._build_display_name(pf), "Mario Rossi")
        empty = {"ragione_sociale": None, "cognome": None, "nome": None}
        self.assertEqual(
            InvitoPortaleService._build_display_name(empty),
            "cliente/fornitore",
        )


# ── La veste CLIENTE: email, azienda, link shop gia' emessi ───────


class InvitoClienteAziendaTests(TestCase):
    """Il cliente ha una veste sola, CLIENTE, per azienda (2026-12-04,
    brief-db-accessi-area-clienti §5.10.5): l'invito dello shop e' ritirato."""

    def setUp(self) -> None:
        patcher = patch(_AZIENDA, return_value=_AZIENDA_SR)
        self.azienda = patcher.start()
        self.addCleanup(patcher.stop)
        patcher_porte = patch(_PORTE, autospec=True)
        self.porte = patcher_porte.start().return_value
        self.porte.url_porta_principale.return_value = _URL_PORTA
        self.addCleanup(patcher_porte.stop)

    # Scopo: ⭐ F-3 — l'email che non parte (SMTP fallito, canale non
    # configurato: `send_email` torna `False` senza eccezione) risponde
    # `inviato: false`: la veste e il token ci sono, ma l'invito non e'
    # arrivato, e `invito_inviato_at` non si scrive. Vale per cliente e
    # fornitore: la strada e' `_invia_invito_common`.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_email_non_partita_risponde_inviato_false(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42,
            "ba_codice": "BA-000123",
            "soggetto_ruolo_id": 100,
            "soggetto_id": "uuid-1",
            "ragione_sociale": "ACME",
            "cognome": None, "nome": None, "codice_fiscale": None,
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = None
        MockAuth.return_value.auth_user_ha_password.return_value = False
        repo.find_veste_credenziale.return_value = None
        repo.invita_veste.return_value = _invitata(600, 300, riusata=False)
        MockToken.return_value.emetti_invito.return_value = "tk_new"
        MockEmail.return_value.send_email.return_value = (1, False)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertLogs("security", level="ERROR"):
            result = InvitoPortaleService().invia_invito_cliente(
                cliente_id=42,
                email="cliente@acme.test",
                invitato_da_user_id=1,
                operatore=_OPERATORE,
            )

        self.assertIs(result["inviato"], False)
        self.assertEqual(result["identita_id"], 600)
        MockAuth.return_value.segna_invito_inviato.assert_not_called()

    # Scopo: la veste si cerca e nasce sull'azienda di lavoro dell'operatore;
    #        il token e il link sono del portale.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_veste_cliente_sull_azienda_dell_operatore(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42, "ba_codice": "BA-1",
            "soggetto_ruolo_id": 100, "soggetto_id": "u",
            "ragione_sociale": "ACME", "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)
        MockAuth.return_value.auth_user_ha_password.return_value = True
        repo.find_veste_credenziale.return_value = None
        repo.invita_veste.return_value = _invitata(700, 999, riusata=True)
        MockToken.return_value.emetti_invito.return_value = "tk_cross"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        InvitoPortaleService().invia_invito_cliente(
            cliente_id=42, email="tid@example.com", invitato_da_user_id=1,
            operatore=_OPERATORE, riusa_auth_user_id=999,
        )

        self.azienda.assert_called_once_with(_OPERATORE)
        repo.find_veste_credenziale.assert_called_once_with(999, 100, "CLIENTE", _AZIENDA_SR)
        repo.invita_veste.assert_called_once_with(
            email="tid@example.com", soggetto_ruolo_id=100,
            ruolo_applicativo="CLIENTE", emittente_soggetto_ruolo_id=_AZIENDA_SR,
            riusa_auth_user_id=999, nome="ACME", cognome=None,
        )
        self.assertEqual(
            MockToken.return_value.emetti_invito.call_args.kwargs["tipo"], "ATTIVAZIONE_PORTALE_CROSS",
        )
        # Il link parte dalla porta principale dell'azienda, non da FRONTEND_URL.
        self.porte.url_porta_principale.assert_called_once_with(_AZIENDA_SR)
        self.assertEqual(
            MockEmail.return_value.send_email.call_args.kwargs["variabili"]["link"],
            f"{_URL_PORTA}/attivazione-portale/tk_cross",
        )

    # Scopo: il reinvio a chi ha gia' una password emette sulla stessa veste:
    #        i suoi link di prima, di ogni porta (anche shop), li spegne il
    #        verbo del DB.
    @patch(_SETTINGS)
    @patch(_EMAIL_SVC)
    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_reinvio_con_password_emette_sulla_stessa_veste(
        self, MockRepo, MockAuth, MockToken, MockEmail, mock_settings
    ):
        mock_settings.FRONTEND_URL = "https://localhost"
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 42, "ba_codice": "BA-X",
            "soggetto_ruolo_id": 100, "soggetto_id": "u",
            "ragione_sociale": "ACME", "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        repo.find_veste_credenziale.return_value = {
            "identita_id": 700, "auth_user_id": 999, "attivo": False,
        }
        MockAuth.return_value.get_credenziale_per_email.return_value = _credenziale(999)
        MockAuth.return_value.auth_user_ha_password.return_value = True
        MockToken.return_value.emetti_invito.return_value = "tk_re"
        MockEmail.return_value.send_email.return_value = (1, True)

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        InvitoPortaleService().reinvia_invito_cliente(
            cliente_id=42, email="tid@example.com", invitato_da_user_id=1,
            operatore=_OPERATORE,
        )

        self.assertEqual(MockToken.return_value.emetti_invito.call_args.args, (700,))


# ── Stato + disattivazione veste (§6.2.4 + §6.2.6) ────────────────


class GetStatoAccessiTests(TestCase):
    """Test aggregazione stato accessi per cliente + fornitore."""

    @patch(_REPO, autospec=True)
    def test_cliente_un_elenco_di_vesti_cliente(self, MockRepo):
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 1, "ba_codice": "X",
            "soggetto_ruolo_id": 100, "soggetto_id": "u",
            "ragione_sociale": "X", "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        # Due referenti (D-M7); l'elenco `shop` non c'e' piu' (2026-12-04).
        repo.list_referenti.return_value = [
            {"stato": "ATTIVO", "identita_id": 500, "auth_user_id": 10, "utilizzabile": True},
            {"stato": "PENDING", "identita_id": 502, "auth_user_id": 11, "utilizzabile": False},
        ]
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().get_stato_accessi_cliente(1, legge_contatti=True)
        self.assertEqual([v["identita_id"] for v in result["portale"]], [500, 502])
        self.assertNotIn("shop", result)
        repo.list_referenti.assert_called_once_with(100, "CLIENTE")

    @patch(_REPO, autospec=True)
    def test_fornitore_solo_portale(self, MockRepo):
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = {
            "fornitore_id": 77, "soggetto_ruolo_id": 101,
            "soggetto_id": "u", "ragione_sociale": "F",
            "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        repo.list_referenti.return_value = [{
            "stato": "PENDING", "identita_id": 501, "auth_user_id": 20,
            "invito_inviato_at": "2026-04-21", "token_scade_at": "2026-04-24",
        }]
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().get_stato_accessi_fornitore(77, legge_contatti=True)
        self.assertEqual(result["portale"][0]["stato"], "PENDING")
        self.assertNotIn("shop", result)  # fornitori no shop

    @patch(_REPO, autospec=True)
    def test_cliente_not_found_solleva(self, MockRepo):
        MockRepo.return_value.get_cliente_info.return_value = None
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertRaises(ServiceError) as ctx:
            InvitoPortaleService().get_stato_accessi_cliente(999, legge_contatti=True)
        self.assertEqual(ctx.exception.code, "E_CLIENTE_NON_TROVATO")

    # ── email_suggerita (2026-11-21) ─────────────────────────────────

    _FORNITORE_INFO = {
        "fornitore_id": 77, "soggetto_ruolo_id": 101,
        "soggetto_id": "u-77", "ragione_sociale": "F",
        "cognome": None, "nome": None, "codice_fiscale": None,
    }
    _CLIENTE_INFO = {
        "billing_account_id": 1, "ba_codice": "X",
        "soggetto_ruolo_id": 100, "soggetto_id": "u-1",
        "ragione_sociale": "X", "cognome": None, "nome": None,
        "codice_fiscale": None,
    }
    _REFERENTE = {"stato": "PENDING", "identita_id": 501, "auth_user_id": 20,
                  "username": "u", "email": None,
                  "invito_inviato_at": None, "token_scade_at": None}

    @patch(_REPO, autospec=True)
    def test_email_suggerita_dall_identita_esistente(self, MockRepo):
        """Il primo referente con un'email vince, e i contatti non si leggono."""
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = self._FORNITORE_INFO
        repo.list_referenti.return_value = [
            self._REFERENTE,
            {**self._REFERENTE, "identita_id": 502, "email": " gia@fornitore.test "},
            {**self._REFERENTE, "identita_id": 503, "email": "secondo@fornitore.test"},
        ]
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().get_stato_accessi_fornitore(77, legge_contatti=True)
        self.assertEqual(result["email_suggerita"], "gia@fornitore.test")
        repo.get_email_contatto_suggerita.assert_not_called()

    @patch(_REPO, autospec=True)
    def test_email_suggerita_dai_contatti_del_ruolo(self, MockRepo):
        """Nessun referente: l'email viene dai contatti del ruolo, chiesti
        col soggetto e col soggetto_ruolo dell'entita' (cliente e fornitore)."""
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = self._FORNITORE_INFO
        repo.get_cliente_info.return_value = self._CLIENTE_INFO
        repo.list_referenti.return_value = []
        repo.get_email_contatto_suggerita.return_value = "principale@x.test"
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()
        self.assertEqual(svc.get_stato_accessi_fornitore(77, legge_contatti=True)["email_suggerita"], "principale@x.test")
        repo.get_email_contatto_suggerita.assert_called_with("u-77", 101)
        self.assertEqual(svc.get_stato_accessi_cliente(1, legge_contatti=True)["email_suggerita"], "principale@x.test")
        repo.get_email_contatto_suggerita.assert_called_with("u-1", 100)

    @patch(_REPO, autospec=True)
    def test_email_suggerita_nessuna(self, MockRepo):
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = self._FORNITORE_INFO
        repo.list_referenti.return_value = []
        repo.get_email_contatto_suggerita.return_value = None
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        self.assertIsNone(
            InvitoPortaleService().get_stato_accessi_fornitore(77, legge_contatti=True)["email_suggerita"])

    @patch(_REPO, autospec=True)
    def test_email_suggerita_coi_contatti_bloccati(self, MockRepo):
        """Contatti BLOCCATI per chi legge (D-SO-12): il ripiego sui contatti
        si salta; l'email di un referente gia' invitato resta."""
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = self._FORNITORE_INFO
        repo.get_cliente_info.return_value = self._CLIENTE_INFO
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        svc = InvitoPortaleService()
        for referenti, attesa in (
            ([], None),
            ([{**self._REFERENTE, "email": "gia@x.test"}], "gia@x.test"),
        ):
            repo.list_referenti.return_value = referenti
            for stato in (
                svc.get_stato_accessi_cliente(1, legge_contatti=False),
                svc.get_stato_accessi_fornitore(77, legge_contatti=False),
            ):
                with self.subTest(attesa=attesa):
                    self.assertEqual(stato["email_suggerita"], attesa)
        repo.get_email_contatto_suggerita.assert_not_called()


class DisattivaVesteTests(TestCase):
    """Test soft-revoke veste cliente + fornitore."""

    # ⛔ Sessioni e cache si chiudono anche qui (A-5, D-5): senza questi mock
    #    la blacklist andrebbe sul DB di sviluppo, e il test resterebbe verde.
    def setUp(self):
        for nome, attr in ((_BLOCCA, "mock_blocca"), (_INVALIDATE, "mock_invalidate")):
            patcher = patch(nome)
            setattr(self, attr, patcher.start())
            self.addCleanup(patcher.stop)

    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_disattiva_cliente_portale_attivo_revoca_e_chiude(
        self, MockRepo, MockAuth, MockToken
    ):
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 1, "ba_codice": "X",
            "soggetto_ruolo_id": 100, "soggetto_id": "u",
            "ragione_sociale": "X", "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        repo.list_referenti.return_value = [{
            "identita_id": 500, "auth_user_id": 10, "attivo": True,
            "invito_inviato_at": None,
        }]
        MockAuth.return_value.revoca_veste.return_value = True

        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().disattiva_veste_cliente(
            cliente_id=1,
            identita_id=500,
            disattivato_da_user_id=999,
        )
        # Il perimetro: la veste chiesta, cercata fra quelle di QUESTO
        # soggetto e di questo tipo.
        repo.list_referenti.assert_called_once_with(100, "CLIENTE", identita_id=500)
        self.assertTrue(result["disattivato"])
        self.assertEqual(result["stato"], "REVOCATA")
        self.assertEqual(result["identita_id"], 500)
        # R2-a: la revoca dal verbo del DB, che lascia il segno.
        MockAuth.return_value.revoca_veste.assert_called_once_with(500)
        # D-5: le sessioni della SOLA veste spenta; A-5: la cache.
        self.mock_blocca.assert_called_once_with(10, identita_id=500)
        self.mock_invalidate.assert_called_once_with(10)

    # Scopo: una veste che non e' di questo soggetto e di questo tipo (un id
    # di un altro cliente, o una veste che la row level security nasconde) e'
    # un 404, e non si revoca niente.
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_disattiva_veste_di_un_altro_soggetto_404(self, MockRepo, MockAuth):
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 1, "ba_codice": "X",
            "soggetto_ruolo_id": 100, "soggetto_id": "u",
            "ragione_sociale": "X", "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        repo.list_referenti.return_value = []
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        with self.assertRaises(ServiceError) as ctx:
            InvitoPortaleService().disattiva_veste_cliente(
                cliente_id=1,
                identita_id=777,
                disattivato_da_user_id=999,
            )
        self.assertEqual(ctx.exception.code, "E_VESTE_NON_TROVATA")
        MockAuth.return_value.revoca_veste.assert_not_called()
        self.mock_blocca.assert_not_called()

    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_disattiva_fornitore_portale(
        self, MockRepo, MockAuth, MockToken
    ):
        repo = MockRepo.return_value
        repo.get_fornitore_info.return_value = {
            "fornitore_id": 77, "soggetto_ruolo_id": 101,
            "soggetto_id": "u", "ragione_sociale": "F",
            "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        repo.list_referenti.return_value = [{
            "identita_id": 600, "auth_user_id": 20, "attivo": True,
            "invito_inviato_at": None,
        }]
        MockAuth.return_value.revoca_veste.return_value = True
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().disattiva_veste_fornitore(
            fornitore_id=77, identita_id=600, disattivato_da_user_id=999,
        )
        repo.list_referenti.assert_called_once_with(101, "FORNITORE_PORTALE", identita_id=600)
        self.assertTrue(result["disattivato"])
        self.assertEqual(result["identita_id"], 600)
        self.mock_blocca.assert_called_once_with(20, identita_id=600)

    @patch(_TOKEN_SVC)
    @patch(_AUTH_REPO, autospec=True)
    @patch(_REPO, autospec=True)
    def test_disattiva_cliente_identita_gia_disattiva_idempotente(
        self, MockRepo, MockAuth, MockToken
    ):
        repo = MockRepo.return_value
        repo.get_cliente_info.return_value = {
            "billing_account_id": 1, "ba_codice": "X",
            "soggetto_ruolo_id": 100, "soggetto_id": "u",
            "ragione_sociale": "X", "cognome": None, "nome": None,
            "codice_fiscale": None,
        }
        # Identita gia' spenta (attivo=false): la revoca si chiede lo stesso
        # (il segno ferma l'invito in volo, R2-a; il verbo ne spegne i link).
        repo.list_referenti.return_value = [{
            "identita_id": 500, "auth_user_id": 10, "attivo": False,
            "invito_inviato_at": None,
        }]
        MockAuth.return_value.revoca_veste.return_value = False
        from apps.portale.services.invito_portale_service import InvitoPortaleService
        result = InvitoPortaleService().disattiva_veste_cliente(
            cliente_id=1,
            identita_id=500,
            disattivato_da_user_id=999,
        )
        # Il verbo dice «era spenta» -> disattivato=False; lo stato finale e'
        # REVOCATA, come per la veste accesa.
        self.assertFalse(result["disattivato"])
        self.assertEqual(result["stato"], "REVOCATA")
        MockAuth.return_value.revoca_veste.assert_called_once_with(500)
        # Anche su una veste gia' spenta: chiude le sessioni rimaste vive.
        self.mock_blocca.assert_called_once_with(10, identita_id=500)
