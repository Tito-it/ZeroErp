# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per ClientiService — creazione manuale,
#        creazione con entita' pre-esistenti, validazioni, guard utility.
#        Mock repository, CI-compatible (no DB reale).
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_list_clienti_ok — happy path lista paginata
 2) test_get_cliente_ok — dettaglio completo
 3) test_get_cliente_not_found — id inesistente → E_ANAG_NOT_FOUND
 3a) test_get_cliente_propagates_evento_stato_corrente — Fase 4: fn DB risolve sosp/riatt
 3b) test_get_cliente_evento_stato_null_when_no_dates — entrambe NULL → output NULL
 4) test_crea_cliente_manuale_ok — creazione manuale dalla madre (fn_crea_cliente: istanza + BA nuovi)
 5) test_crea_cliente_manuale_con_indirizzo — creazione manuale con indirizzo facoltativo
 6) test_crea_cliente_manuale_utility_pdp_bloccata — utility richiede_pdp=true → errore
 7) test_crea_cliente_con_istanza_preesistente — riusa istanza da pratiche
 8) test_crea_cliente_con_istanza_e_ba_preesistenti — riusa istanza + BA da pratiche
 8b) test_crea_cliente_con_ba_preesistente_senza_istanza — l'istanza e' quella del BA (2026-10-18)
 9) test_crea_cliente_istanza_soggetto_mismatch — istanza di altro soggetto → errore
10) test_crea_cliente_ba_istanza_mismatch — BA di altra istanza → errore
10b) test_crea_cliente_ba_altra_utility — BA di altra utility → errore
11) test_crea_cliente_missing_soggetto — soggetto_id mancante → errore
12) test_crea_cliente_missing_utility — utility_id mancante → errore
13) test_crea_cliente_utility_non_trovata — utility inesistente → errore
14) test_crea_cliente_duplicato_billing_account — IntegrityError UNIQUE BA (un cliente per BA) → E_ANAG_DUPLICATO
15) test_update_cliente_ok — aggiorna campi editabili
16) test_update_cliente_not_found — id inesistente → E_ANAG_NOT_FOUND
17) test_update_cliente_no_fields — nessun campo → E_ANAG_VALIDAZIONE
17b) test_update_cliente_chiave_estranea_arriva_alla_madre — chiave fuori contratto → al repository, la giudica la fn madre (2026-12-01)
18) test_guard_admin_globale_blocca_creazione_ba — admin globale + emittenti → E_BA_ADMIN_GLOBALE_VIETATO
19) test_guard_skip_quando_auth_user_id_none — contesto sistema → no check
20) test_guard_skip_quando_ba_preesistente — riuso BA → no check (no nuovo INSERT)
21) test_guard_passa_per_operatore_di_emittente — operatore con emittente → ok
22) test_db_trigger_error_propaga_codice — errore trigger DB propagato come ServiceError
23) test_crea_cliente_con_ba_categoria — F2-BE-04: ba_categoria_cliente_id passato al repo
24) test_crea_cliente_senza_ba_categoria_errore — F3-FE-04: categoria obbligatoria, no default
25) test_update_cliente_solo_categoria — F2-BE-04: PATCH solo ba_categoria_cliente_id -> update BA
26) test_update_cliente_categoria_e_campi — F2-BE-04: PATCH misto BA + cliente
27) test_update_cliente_categoria_invalida_zero — F2-BE-04: ba_categoria_cliente_id=0 -> VALIDAZIONE
28) test_update_cliente_categoria_invalida_bool — F2-BE-04: ba_categoria_cliente_id=True -> VALIDAZIONE
29) test_crea_cliente_ba_non_risulta — BA indicato che non risulta → E_BILLING_ACCOUNT_NOT_FOUND (2026-11-27)
30) test_update_cliente_campo_tipato_sbagliato_400_col_campo — id/importo non del tipo → 400 col campo, non E_DATABASE (2026-12-01)
31) test_update_cliente_campo_tipato_letto_vuoto_e_null_passano — valore letto tipato; None e "" passano com'erano
32) test_crea_cliente_garanzia_importo_sbagliato_400_col_campo — idem in nascita, garanzia_tipo compreso (2026-12-01)
33) test_garanzia_tipo_codice_qualunque_passa_com_e — il codice del catalogo passa senza maiuscolo né tetto a una lettera (2026-12-01)
34) test_form_defaults_tipo_garanzia_proposto — i valori proposti al form vengono dal repository, cioè dal DB (2026-12-01)
35) test_lookup_resellers_dal_billing_account_del_cliente — il picker legge il BA del cliente (brief-db-reseller §6.5, 2026-12-19)
36) test_lookup_resellers_cliente_non_trovato — cliente inesistente → E_ANAG_NOT_FOUND, il picker non parte
37) test_assegna_reseller_ok — il verbo sul BA del cliente, risponde quanti BA ha scritto
38) test_assegna_reseller_null_lo_toglie — `reseller_id: null` arriva al verbo come None
39) test_assegna_reseller_chiave_mancante — corpo senza `reseller_id` → 400, il verbo non parte
40) test_assegna_reseller_chiave_estranea — chiave fuori contratto → 400, il verbo non parte
41) test_assegna_reseller_id_non_valido — 0, negativo, testo, booleano → 400 col campo
42) test_assegna_reseller_cliente_non_trovato — cliente inesistente → E_ANAG_NOT_FOUND
43) test_crea_cliente_tutte_le_forniture — l'indirizzo «per tutte» arriva alla madre; non booleano → 400 col campo (2026-12-27)
"""

from unittest import TestCase
from unittest.mock import patch

from django.db import IntegrityError

from apps.core.services.service_errors import ServiceError


CLI_REPO = "apps.anagrafiche.services.clienti_service.ClientiRepository"

FAKE_UUID = "019bac81-3f96-7ce8-a086-7e0bd0a2fec1"

# --- Fixture helpers ---

def _utility_manifatturiero():
    return {"id": 10, "descrizione": "Manifatturiero", "codice": "MANIF", "richiede_pdp": False}

def _utility_gas():
    return {"id": 1, "descrizione": "Gas", "codice": "GAS", "richiede_pdp": True}

# ⚠️ La forma di `ClientiRepository.get_istanza`: niente `utility_id`, che su
#    `istanze_utilities` non esiste (la utility e' del BA). Fino al 2026-10-08 il
#    mock la portava e il repository la chiedeva al DB: 500 vero, test verde.
def _istanza(soggetto_id=FAKE_UUID):
    return {"id": 100, "soggetto_id": soggetto_id,
            "fittizia": True, "indirizzo_dettaglio_id": None}

def _billing_account(istanza_utility_id=100, utility_id=10):
    return {"id": 200, "istanza_utility_id": istanza_utility_id,
            "soggetto_ruolo_id": 50, "utility_id": utility_id, "codice": "BA-001"}

def _base_payload(**overrides):
    # F3-FE-04: ba_categoria_cliente_id obbligatorio quando si crea un nuovo
    # BA (no default implicito). Le fixture includono un valore fittizio;
    # i test che riusano un BA pre-esistente possono ometterlo via override.
    payload = {
        "soggetto_id": FAKE_UUID,
        "utility_id": 10,
        "ba_categoria_cliente_id": 1,
    }
    payload.update(overrides)
    return payload


# =================================================================
# Lista e dettaglio
# =================================================================

class TestClientiListDetail(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_list_clienti_ok(self, mock_repo):
        """Happy path: lista paginata clienti."""
        mock_repo.return_value.list_clienti.return_value = (
            [{"id": 1, "ragione_sociale_completa": "Rossi Mario", "codice": "BA-001"}], 1
        )
        from apps.anagrafiche.services.clienti_service import ClientiService
        results, total = ClientiService().list_clienti()
        self.assertEqual(total, 1)
        self.assertEqual(results[0]["codice"], "BA-001")

    @patch(CLI_REPO, autospec=True)
    def test_list_clienti_propaga_scope_emittente(self, mock_repo):
        """Refactor operatore-emittenti BE-3.5: il param emittente_ids
        passato al service deve raggiungere il repository senza
        modifiche (lista bigint[] o None)."""
        mock_repo.return_value.list_clienti.return_value = ([], 0)
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().list_clienti(emittente_ids=[10, 20])
        kwargs = mock_repo.return_value.list_clienti.call_args.kwargs
        self.assertEqual(kwargs["emittente_ids"], [10, 20])

    @patch(CLI_REPO, autospec=True)
    def test_list_clienti_scope_none_bypass(self, mock_repo):
        """Superuser/admin globale: emittente_ids=None passa intatto
        e il repository non applica filtro scope."""
        mock_repo.return_value.list_clienti.return_value = ([], 0)
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().list_clienti(emittente_ids=None)
        kwargs = mock_repo.return_value.list_clienti.call_args.kwargs
        self.assertIsNone(kwargs["emittente_ids"])

    @patch(CLI_REPO, autospec=True)
    def test_get_cliente_ok(self, mock_repo):
        """Dettaglio cliente completo."""
        mock_repo.return_value.get_cliente.return_value = {
            "id": 1, "soggetto_id": FAKE_UUID, "ragione_sociale_completa": "Rossi",
            "ba_codice": "BA-001", "stato_codice_interno": "AT", "stato_codice": "AT",
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().get_cliente(1)
        self.assertEqual(result["ba_codice"], "BA-001")

    @patch(CLI_REPO, autospec=True)
    def test_get_cliente_not_found(self, mock_repo):
        """Cliente inesistente → E_ANAG_NOT_FOUND."""
        mock_repo.return_value.get_cliente.return_value = None
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().get_cliente(999)
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")

    @patch(CLI_REPO, autospec=True)
    def test_get_cliente_propagates_evento_stato_corrente(self, mock_repo):
        """Fase 4: i campi data_evento_stato/tipo_evento_stato risolti dalla
        fn DB anagrafiche.fn_get_evento_stato_corrente_cliente devono
        arrivare al frontend nel detail (sostituiscono il computed FE
        sosp vs riatt)."""
        mock_repo.return_value.get_cliente.return_value = {
            "id": 1,
            "data_sospensione": "2026-03-10",
            "data_riattivazione": "2026-04-05",
            # Campi risolti dal LATERAL JOIN sulla fn DB:
            "data_evento_stato": "2026-04-05",
            "tipo_evento_stato": "RIATTIVAZIONE",
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().get_cliente(1)
        self.assertEqual(result["data_evento_stato"], "2026-04-05")
        self.assertEqual(result["tipo_evento_stato"], "RIATTIVAZIONE")

    @patch(CLI_REPO, autospec=True)
    def test_get_cliente_evento_stato_null_when_no_dates(self, mock_repo):
        """Cliente senza sosp/riatt → fn DB ritorna (NULL, NULL)."""
        mock_repo.return_value.get_cliente.return_value = {
            "id": 1,
            "data_sospensione": None,
            "data_riattivazione": None,
            "data_evento_stato": None,
            "tipo_evento_stato": None,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().get_cliente(1)
        self.assertIsNone(result["data_evento_stato"])
        self.assertIsNone(result["tipo_evento_stato"])


# =================================================================
# Creazione manuale (genera istanza + BA)
# =================================================================

class TestCreaClienteManuale(TestCase):

    def _setup_repo(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_manifatturiero()
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        return repo

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_manuale_ok(self, mock_repo):
        """Creazione manuale: genera istanza fittizia + BA + cliente."""
        repo = self._setup_repo(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().crea_cliente(_base_payload())
        self.assertEqual(result["id"], 1)
        self.assertEqual(result["istanza_utility_id"], 100)
        self.assertEqual(result["billing_account_id"], 200)
        # Tutto nuovo: niente BA ne' istanza indicati, i campi del BA nuovo.
        kwargs = repo.crea_cliente.call_args.kwargs
        self.assertIsNone(kwargs["billing_account_id"])
        self.assertIsNone(kwargs["istanza_utility_id"])
        self.assertEqual(kwargs["billing_account"], {"categoria_cliente_id": 1})
        self.assertEqual(kwargs["istanza"], {})
        self.assertIsNone(kwargs["contatto"])
        self.assertEqual(kwargs["indirizzi"], [])

    # ⛔ Fino al 2026-12-01 (/verifica) `garanzia_importo` passava crudo alla
    #    madre, e l'id di pagamento senza il tetto di integer: un `E_DATABASE`.
    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_garanzia_importo_sbagliato_400_col_campo(self, mock_repo):
        """Importo non numerico, id oltre integer, tipo garanzia non stringa o oltre la colonna → 400 col campo, prima della madre."""
        repo = self._setup_repo(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        for chiave, valore in (
            ("garanzia_importo", "x"), ("modalita_pagamento_id", 2_147_483_648),
            # Un non-stringa fino al 2026-12-01 si SCARTAVA in silenzio (`optional_str`).
            ("garanzia_tipo", 5), ("garanzia_tipo", "X" * 41),  # varchar(40)
        ):
            with self.subTest(chiave=chiave):
                with self.assertRaises(ServiceError) as ctx:
                    ClientiService().crea_cliente({**_base_payload(), chiave: valore})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
                self.assertEqual(ctx.exception.context["field"], chiave)
        repo.crea_cliente.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_manuale_con_indirizzo(self, mock_repo):
        """Creazione manuale con indirizzo facoltativo."""
        repo = self._setup_repo(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().crea_cliente(_base_payload(indirizzo_dettaglio_id=42))
        # L'indirizzo va all'istanza fittizia NUOVA, l'unica che lo porta.
        self.assertEqual(repo.crea_cliente.call_args.kwargs["istanza"], {"indirizzo_dettaglio_id": 42})

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_tutte_le_forniture(self, mock_repo):
        """`tutte_le_forniture` arriva alla madre com'e'; non booleano → 400 col campo."""
        repo = self._setup_repo(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        for valore in (True, False):
            indirizzo = {"tipo_indirizzo_codice_interno": "FATT", "tutte_le_forniture": valore}
            ClientiService().crea_cliente(_base_payload(indirizzi=[indirizzo]))
            self.assertEqual(repo.crea_cliente.call_args.kwargs["indirizzi"], [indirizzo])
        repo.crea_cliente.reset_mock()
        for valore in ("true", 1):
            with self.subTest(valore=valore), self.assertRaises(ServiceError) as ctx:
                ClientiService().crea_cliente(_base_payload(indirizzi=[{
                    "tipo_indirizzo_codice_interno": "FATT", "tutte_le_forniture": valore,
                }]))
            self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
            self.assertEqual(ctx.exception.context["field"], "tutte_le_forniture")
        repo.crea_cliente.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_senza_iva_id_non_inietta_default(self, mock_repo):
        """I0/D7-bis: il payload senza `iva_id` crea il cliente, e nessuno
        inietta piu' il parametro DEFAULT_IVA_ID.

        ⭐ E' il caso che il difetto rendeva impossibile, ed e' proprio quello
        che il payload NON porta: fino al 2026-08-29 il service riempiva
        `iva_id` da solo perche' la colonna era NOT NULL senza default DB —
        quindi ogni cliente nasceva con un codice IVA che nessuno aveva scelto,
        e dopo il DROP della colonna l'INSERT falliva. Un test che passasse
        `iva_id` esplicito non si accorgerebbe di niente.
        """
        repo = self._setup_repo(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        payload = _base_payload()
        self.assertNotIn("iva_id", payload)
        ClientiService().crea_cliente(payload)
        repo.crea_cliente.assert_called_once()
        kwargs = repo.crea_cliente.call_args.kwargs["campi"]
        for chiave in ("iva_id", "cliente_pa", "split_payment",
                       "codice_cig", "codice_cup", "codice_commessa"):
            self.assertNotIn(chiave, kwargs)
        # Il lettore del parametro non esiste piu': se qualcuno lo reintroduce
        # senza la colonna, l'INSERT torna a fallire.
        # ⭐ Col mock `autospec` `hasattr` legge la classe VERA: il lettore non
        #    c'e', quindi il servizio non lo puo' chiamare. (Su un MagicMock
        #    libero `hasattr` era sempre vero, e `assert_not_called` su un
        #    metodo inesistente passava a vuoto.)
        self.assertFalse(hasattr(repo, "get_default_iva_id"))

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_scarta_le_sei_chiavi_migrate(self, mock_repo):
        """Le sei chiavi di I0/I8 nel payload sono rifiutate (400), non arrivano alla madre.

        ⚠️ Non sono chiavi ignote: sono quelle che il FE ha spedito per mesi.
        Se rientrassero, l'INSERT nominerebbe colonne che non esistono piu' —
        cioe' una 500 su ogni creazione cliente, che e' esattamente il difetto
        che questa slice ha chiuso.
        """
        repo = self._setup_repo(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        # ⛔ Dal 2026-10-20 non sono piu' scartate: sono un 400, come in
        #    modifica. La madre non viene chiamata.
        for chiave, valore in (("iva_id", 5), ("cliente_pa", "S"), ("split_payment", "S"),
                               ("codice_cig", "A1"), ("codice_cup", "B2"), ("codice_commessa", "C3")):
            with self.subTest(chiave=chiave), self.assertRaises(ServiceError) as ctx:
                ClientiService().crea_cliente(_base_payload(**{chiave: valore}))
            self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.crea_cliente.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_manuale_utility_pdp_bloccata(self, mock_repo):
        """Utility con richiede_pdp=true → creazione manuale bloccata."""
        mock_repo.return_value.get_utility.return_value = _utility_gas()
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(_base_payload(utility_id=1))
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertIn("PDP", ctx.exception.message)


# =================================================================
# Creazione con entita' pre-esistenti (da pratiche)
# =================================================================

class TestCreaClientePreesistenti(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_con_istanza_preesistente(self, mock_repo):
        """Riusa istanza da pratiche, genera solo BA + cliente."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_istanza.return_value = _istanza()
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().crea_cliente(
            _base_payload(utility_id=1, istanza_utility_id=100))
        self.assertEqual(result["istanza_utility_id"], 100)
        # L'istanza indicata e un BA nuovo su di lei.
        kwargs = repo.crea_cliente.call_args.kwargs
        self.assertEqual(kwargs["istanza_utility_id"], 100)
        self.assertEqual(kwargs["istanza"], {})
        self.assertIsNone(kwargs["billing_account_id"])

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_con_istanza_e_ba_preesistenti(self, mock_repo):
        """Riusa istanza + BA da pratiche, genera solo cliente."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_istanza.return_value = _istanza()
        repo.get_billing_account.return_value = _billing_account(utility_id=1)
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().crea_cliente(
            _base_payload(utility_id=1, istanza_utility_id=100, billing_account_id=200))
        # BA e istanza indicati: niente campi di un BA nuovo.
        kwargs = repo.crea_cliente.call_args.kwargs
        self.assertEqual((kwargs["billing_account_id"], kwargs["istanza_utility_id"]), (200, 100))
        self.assertEqual((kwargs["billing_account"], kwargs["istanza"]), ({}, {}))
        self.assertEqual(result["id"], 1)

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_con_ba_preesistente_senza_istanza(self, mock_repo):
        """BA indicato senza istanza: l'istanza e' quella del BA (la legge la madre).

        Fino al 2026-10-18 il confronto con un'istanza mai indicata (None) lo
        rifiutava come «BA di un'altra istanza», e la utility col PDP come
        «creazione manuale»: il contratto di `fn_crea_cliente` lo ammette.
        """
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_billing_account.return_value = _billing_account(utility_id=1)
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().crea_cliente(
            _base_payload(utility_id=1, billing_account_id=200))
        kwargs = repo.crea_cliente.call_args.kwargs
        self.assertEqual((kwargs["billing_account_id"], kwargs["istanza_utility_id"]), (200, None))
        self.assertEqual((kwargs["billing_account"], kwargs["istanza"]), ({}, {}))
        repo.get_istanza.assert_not_called()
        self.assertEqual(result["istanza_utility_id"], 100)


# =================================================================
# Validazione entita' pre-esistenti
# =================================================================

class TestCreaClienteValidazione(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_istanza_soggetto_mismatch(self, mock_repo):
        """Istanza di altro soggetto → errore."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_istanza.return_value = _istanza(soggetto_id="altro-uuid")
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(
                _base_payload(utility_id=1, istanza_utility_id=100))
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertIn("soggetto", ctx.exception.message)

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_ba_istanza_mismatch(self, mock_repo):
        """BA di altra istanza → errore."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_istanza.return_value = _istanza()
        repo.get_billing_account.return_value = _billing_account(istanza_utility_id=999)
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(
                _base_payload(utility_id=1, istanza_utility_id=100, billing_account_id=200))
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertIn("billing account", ctx.exception.message)


    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_ba_non_risulta(self, mock_repo):
        """BA indicato che non risulta (inesistente o fuori perimetro) → 404
        E_BILLING_ACCOUNT_NOT_FOUND, il codice del DB per lo stesso caso
        (2026-11-27, brief-db-revisione-anagrafiche §24.9; prima E_ANAG_NOT_FOUND)."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_billing_account.return_value = None
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(
                _base_payload(utility_id=1, billing_account_id=200))
        self.assertEqual(ctx.exception.code, "E_BILLING_ACCOUNT_NOT_FOUND")
        self.assertEqual(ctx.exception.context, {"billing_account_id": 200})
        repo.crea_cliente.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_ba_altra_utility(self, mock_repo):
        """BA della stessa istanza ma di un'altra utility → errore: la coppia
        (istanza, utility) e' l'identita' del BA."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_gas()
        repo.get_istanza.return_value = _istanza()
        repo.get_billing_account.return_value = _billing_account(utility_id=7)
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(
                _base_payload(utility_id=1, istanza_utility_id=100, billing_account_id=200))
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertIn("utility", ctx.exception.message)
        repo.crea_cliente.assert_not_called()

    # ⛔ Il conto gia' presente sull'istanza NON ha piu' un test qui
    #    (2026-12-26): lo dice il guard del DB, `E_ISTANZA_CONTO_GIA_PRESENTE`,
    #    e il trasporto lo prova `tests/db/test_istanza_fittizia_una_utility_db.py`.


# =================================================================
# Validazione input obbligatori
# =================================================================

class TestCreaClienteInputMancanti(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_missing_soggetto(self, mock_repo):
        """soggetto_id mancante → errore."""
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente({"utility_id": 10})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_missing_utility(self, mock_repo):
        """utility_id mancante → errore."""
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente({"soggetto_id": FAKE_UUID})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_utility_non_trovata(self, mock_repo):
        """Utility inesistente → errore."""
        mock_repo.return_value.get_utility.return_value = None
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(_base_payload())
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertIn("Utility", ctx.exception.message)


# =================================================================
# Duplicato
# =================================================================

class TestCreaClienteDuplicato(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_duplicato_billing_account(self, mock_repo):
        """UNIQUE billing account violato (un cliente per BA, R-8) → E_ANAG_DUPLICATO."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_manifatturiero()
        repo.crea_cliente.side_effect = IntegrityError("uq_clienti_billing_account")
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(_base_payload())
        self.assertEqual(ctx.exception.code, "E_ANAG_DUPLICATO")


# =================================================================
# Update cliente
# =================================================================

class TestUpdateCliente(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_ok(self, mock_repo):
        """Aggiorna campi editabili — happy path (una sola fn madre atomica)."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "utility_id": 10}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": False, "campi_aggiornati": True,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().update_cliente(1, {
            "modalita_pagamento_id": 5, "garanzia_tipo": "F", "garanzia_importo": 500,
        })
        self.assertTrue(result["updated"])
        repo.update_cliente_atomico.assert_called_once_with(
            1,
            ba_categoria_cliente_id=None,
            cliente_fields={
                "modalita_pagamento_id": 5, "garanzia_tipo": "F",
                "garanzia_importo": 500,
            },
        )

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_not_found(self, mock_repo):
        """Cliente inesistente → E_ANAG_NOT_FOUND."""
        mock_repo.return_value.get_cliente.return_value = None
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().update_cliente(999, {"modalita_pagamento_id": 5})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_no_fields(self, mock_repo):
        """Nessun campo valido → E_ANAG_VALIDAZIONE (400): il cliente esiste (guard
        get_cliente), quindi 'niente da aggiornare' e' validazione, non not-found."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "utility_id": 10}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": False, "campi_aggiornati": False,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().update_cliente(1, {})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    # ⛔ Dal 2026-12-01 il service non ricopia i campi della PATCH (T3 di
    #    brief-db-revisione-anagrafiche §33.6.1, scelta (a) di Tid): dal
    #    2026-09-26 rispondeva 400 `E_ANAG_VALIDAZIONE` a una chiave estranea,
    #    perche' la fn madre la scartava in silenzio. Da D-T3-6 la fn la
    #    rifiuta (`E_CAMPO_NON_AMMESSO`): il service la passa e basta. Il
    #    rifiuto vero lo prova il test DB in
    #    `tests/db/test_clienti_fornitori_scrittura_db.py`, che i mock non vedono.
    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_chiave_estranea_arriva_alla_madre(self, mock_repo):
        """Chiave fuori contratto → passa al repository com'e': la giudica la fn madre."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "utility_id": 10}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": False, "campi_aggiornati": True,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().update_cliente(1, {"modalita_pagamento_id": 5, "stato_cliente_id": 1})
        repo.update_cliente_atomico.assert_called_once_with(
            1,
            ba_categoria_cliente_id=None,
            cliente_fields={"modalita_pagamento_id": 5, "stato_cliente_id": 1},
        )

    # ⛔ Fino al 2026-12-01 (/verifica) questi valori passavano crudi ai cast
    #    della fn madre: `DataError` → `E_DATABASE`, codice tecnico senza campo.
    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_campo_tipato_sbagliato_400_col_campo(self, mock_repo):
        """Un valore che non e' del tipo della colonna → E_ANAG_VALIDAZIONE col campo."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "utility_id": 10}
        from apps.anagrafiche.services.clienti_service import ClientiService
        casi = (
            ("modalita_pagamento_id", "abc"), ("modalita_pagamento_id", 1.5),
            ("modalita_pagamento_id", 2_147_483_648),  # oltre il tetto di integer
            ("termine_pagamento_id", "abc"), ("termine_pagamento_id", True),
            ("garanzia_importo", "x"), ("garanzia_importo", "NaN"),
            ("garanzia_tipo", "X" * 41), ("garanzia_tipo", 5),  # varchar(40)
        )
        for chiave, valore in casi:
            with self.subTest(chiave=chiave, valore=valore):
                with self.assertRaises(ServiceError) as ctx:
                    ClientiService().update_cliente(1, {chiave: valore})
                self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
                self.assertEqual(ctx.exception.context["field"], chiave)
        repo.update_cliente_atomico.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_campo_tipato_letto_vuoto_e_null_passano(self, mock_repo):
        """Il valore letto arriva tipato; `None` e la stringa vuota (azzerare) passano com'erano."""
        from decimal import Decimal

        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "utility_id": 10}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": False, "campi_aggiornati": True,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().update_cliente(1, {
            "modalita_pagamento_id": "7", "termine_pagamento_id": None,
            "garanzia_importo": "  ",
        })
        ClientiService().update_cliente(1, {"garanzia_importo": "12.50", "garanzia_tipo": " f "})
        primo, secondo = repo.update_cliente_atomico.call_args_list
        # Il codice ripulito dagli spazi e basta: maiuscolo o no, il valore
        # ammesso lo giudica il DB (fino al 2026-12-01 si portava in maiuscolo).
        self.assertEqual(secondo.kwargs["cliente_fields"]["garanzia_tipo"], "f")
        self.assertEqual(primo.kwargs["cliente_fields"], {
            "modalita_pagamento_id": 7, "termine_pagamento_id": None,
            "garanzia_importo": "  ",
        })
        valore = secondo.kwargs["cliente_fields"]["garanzia_importo"]
        self.assertIsInstance(valore, Decimal)
        self.assertEqual(valore, Decimal("12.50"))


    # ⛔ Fino al 2026-12-01 la lettura voleva UN carattere: la forma del
    #    `character(1)` col CHECK `IN ('D','F')`. Il tipo e' ora un
    #    `codice_interno` di `config.tipi_garanzia`, e un tipo che
    #    l'installazione aggiunge dal pannello puo' avere un codice lungo.
    @patch(CLI_REPO, autospec=True)
    def test_garanzia_tipo_codice_qualunque_passa_com_e(self, mock_repo):
        """Un codice di piu' lettere, anche minuscolo, arriva alla madre com'e' (senza spazi)."""
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_manifatturiero()
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        repo.get_cliente.return_value = {"id": 1, "utility_id": 10}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": False, "campi_aggiornati": True,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().crea_cliente({**_base_payload(), "garanzia_tipo": " Polizza_Bancaria "})
        self.assertEqual(repo.crea_cliente.call_args.kwargs["campi"]["garanzia_tipo"], "Polizza_Bancaria")
        ClientiService().update_cliente(1, {"garanzia_tipo": "X" * 40})
        self.assertEqual(repo.update_cliente_atomico.call_args.kwargs["cliente_fields"]["garanzia_tipo"], "X" * 40)

    @patch(CLI_REPO, autospec=True)
    def test_form_defaults_tipo_garanzia_proposto(self, mock_repo):
        """Il tipo proposto e' quello del repository (il lettore del DEFAULT): il service non lo sceglie."""
        mock_repo.return_value.get_garanzia_tipo_proposto.return_value = "F"
        from apps.anagrafiche.services.clienti_service import ClientiService
        self.assertEqual(ClientiService().form_defaults(), {"garanzia_tipo": "F"})

# =================================================================
# F2-BE-04 — ba_categoria_cliente_id (pricing v5 STADIO 2)
# =================================================================


class TestBaCategoriaF2BE04(TestCase):

    def _setup_crea(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_manifatturiero()
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        return repo

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_con_ba_categoria(self, mock_repo):
        """F2-BE-04: ba_categoria_cliente_id del payload passato al repo."""
        repo = self._setup_crea(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().crea_cliente(_base_payload(ba_categoria_cliente_id=7))
        self.assertEqual(
            repo.crea_cliente.call_args.kwargs["billing_account"], {"categoria_cliente_id": 7},
        )

    @patch(CLI_REPO, autospec=True)
    def test_crea_cliente_senza_ba_categoria_errore(self, mock_repo):
        """F3-FE-04: ba_categoria_cliente_id omesso -> E_ANAG_VALIDAZIONE.
        Nessun default implicito: la categoria cliente e' dimensione
        commerciale e deve essere scelta esplicitamente."""
        self._setup_crea(mock_repo)
        from apps.anagrafiche.services.clienti_service import ClientiService
        payload = {"soggetto_id": FAKE_UUID, "utility_id": 10}
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(payload)
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        self.assertIn("ba_categoria_cliente_id", ctx.exception.message)

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_solo_categoria(self, mock_repo):
        """PATCH con solo ba_categoria_cliente_id -> fn madre con categoria, campi vuoti."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 200}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": True, "campi_aggiornati": False,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().update_cliente(1, {"ba_categoria_cliente_id": 9})
        self.assertTrue(result["updated"])
        repo.update_cliente_atomico.assert_called_once_with(
            1, ba_categoria_cliente_id=9, cliente_fields={},
        )

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_categoria_e_campi(self, mock_repo):
        """PATCH misto: categoria BA + campi cliente in un'unica fn madre atomica."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 200}
        repo.update_cliente_atomico.return_value = {
            "categoria_aggiornata": True, "campi_aggiornati": True,
        }
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().update_cliente(1, {
            "ba_categoria_cliente_id": 9,
            "modalita_pagamento_id": 5,
        })
        repo.update_cliente_atomico.assert_called_once()
        kwargs = repo.update_cliente_atomico.call_args.kwargs
        self.assertEqual(kwargs["ba_categoria_cliente_id"], 9)
        # ba_categoria_cliente_id NON deve finire tra i campi cliente.
        self.assertNotIn("ba_categoria_cliente_id", kwargs["cliente_fields"])
        self.assertEqual(kwargs["cliente_fields"]["modalita_pagamento_id"], 5)

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_categoria_invalida_zero(self, mock_repo):
        """ba_categoria_cliente_id=0 -> E_ANAG_VALIDAZIONE."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 200}
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().update_cliente(1, {"ba_categoria_cliente_id": 0})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")

    @patch(CLI_REPO, autospec=True)
    def test_update_cliente_categoria_invalida_bool(self, mock_repo):
        """ba_categoria_cliente_id=True rifiutato (bool trap)."""
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 200}
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().update_cliente(1, {"ba_categoria_cliente_id": True})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")


# =================================================================
# Refactor operatore-emittenti — guard E_BA_ADMIN_GLOBALE_VIETATO
# =================================================================

class TestCreaClienteGuardEmittente(TestCase):
    """Test guard refactor operatore-emittenti (Q6): admin globale
    non puo' creare BA quando esistono emittenti fiscali."""

    def _setup_repo(self, mock_repo, can_create_ba: bool = True):
        repo = mock_repo.return_value
        repo.get_utility.return_value = _utility_manifatturiero()
        repo.crea_cliente.return_value = (1, 200, 100, 50)
        repo.check_user_can_create_ba.return_value = can_create_ba
        return repo

    @patch(CLI_REPO, autospec=True)
    def test_guard_admin_globale_blocca_creazione_ba(self, mock_repo):
        """Admin globale + emittenti presenti → E_BA_ADMIN_GLOBALE_VIETATO,
        nessuna chiamata alla madre del DB."""
        repo = self._setup_repo(mock_repo, can_create_ba=False)
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().crea_cliente(_base_payload(), auth_user_id=42)
        self.assertEqual(ctx.exception.code, "E_BA_ADMIN_GLOBALE_VIETATO")
        repo.check_user_can_create_ba.assert_called_once_with(42)
        # Early reject: nessuna scrittura DB
        repo.crea_cliente.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_guard_skip_quando_auth_user_id_none(self, mock_repo):
        """Contesto di sistema (auth_user_id=None) → guard skippato,
        creazione procede (defense-in-depth via trigger DB)."""
        repo = self._setup_repo(mock_repo, can_create_ba=False)
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().crea_cliente(_base_payload(), auth_user_id=None)
        self.assertEqual(result["id"], 1)
        repo.check_user_can_create_ba.assert_not_called()
        repo.crea_cliente.assert_called_once()

    @patch(CLI_REPO, autospec=True)
    def test_guard_skip_quando_ba_preesistente(self, mock_repo):
        """Se billing_account_id e' fornito (riuso da pratiche),
        non si crea un nuovo BA → niente guard."""
        repo = self._setup_repo(mock_repo, can_create_ba=False)
        repo.get_billing_account.return_value = _billing_account()
        repo.get_istanza.return_value = _istanza()
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().crea_cliente(
            _base_payload(istanza_utility_id=100, billing_account_id=200),
            auth_user_id=42,
        )
        # Guard NON deve essere chiamato perche' non si crea nuovo BA
        repo.check_user_can_create_ba.assert_not_called()
        # E nessun BA nuovo perche' si riusa quello fornito
        self.assertEqual(repo.crea_cliente.call_args.kwargs["billing_account"], {})

    @patch(CLI_REPO, autospec=True)
    def test_guard_passa_per_operatore_di_emittente(self, mock_repo):
        """Operatore con riga in user_emittenti_fiscali → check_user_can_create_ba
        ritorna True → creazione BA procede."""
        repo = self._setup_repo(mock_repo, can_create_ba=True)
        from apps.anagrafiche.services.clienti_service import ClientiService
        result = ClientiService().crea_cliente(_base_payload(), auth_user_id=99)
        self.assertEqual(result["id"], 1)
        repo.check_user_can_create_ba.assert_called_once_with(99)
        repo.crea_cliente.assert_called_once()

    @patch(CLI_REPO, autospec=True)
    def test_db_trigger_error_propaga_codice(self, mock_repo):
        """Se il trigger DB solleva un'eccezione (defense-in-depth oltre
        il guard applicativo), la repository la propaga e il service
        lascia salire al middleware (ApiExceptionMiddleware) che la
        traduce via ErrorTranslator. Test: il side_effect del repo
        viene rilanciato senza essere mascherato."""
        repo = self._setup_repo(mock_repo, can_create_ba=True)
        # Simula il trigger DB che blocca con un'eccezione applicativa
        repo.crea_cliente.side_effect = RuntimeError(
            "ERROR: E_BA_ADMIN_GLOBALE_VIETATO ..."
        )
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(RuntimeError) as ctx:
            ClientiService().crea_cliente(_base_payload(), auth_user_id=99)
        # L'eccezione DB sale invariata; il middleware/translator la
        # estrae come E_BA_ADMIN_GLOBALE_VIETATO via _APP_ERROR_CODE_RE.
        self.assertIn("E_BA_ADMIN_GLOBALE_VIETATO", str(ctx.exception))


# =================================================================
# Reseller del cliente (brief-db-reseller §6.5, 2026-12-19)
# =================================================================
# ⚠️ Qui si prova il TRASPORTO (quale BA, quale valore): i rifiuti del verbo
#    (documenti, famiglia, altra azienda, ritirato) sono dei guard del DB, e li
#    provano i pgTAP del reseller e `tests/db/test_cliente_reseller_db.py`.

class TestResellerCliente(TestCase):

    @patch(CLI_REPO, autospec=True)
    def test_lookup_resellers_dal_billing_account_del_cliente(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 77}
        repo.list_resellers_proponibili.return_value = [{"id": 5, "codice": "RES-1", "descrizione": "R"}]
        from apps.anagrafiche.services.clienti_service import ClientiService
        self.assertEqual(
            ClientiService().lookup_resellers(1),
            [{"id": 5, "codice": "RES-1", "descrizione": "R"}],
        )
        repo.list_resellers_proponibili.assert_called_once_with(77)

    @patch(CLI_REPO, autospec=True)
    def test_lookup_resellers_cliente_non_trovato(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = None
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().lookup_resellers(999)
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")
        repo.list_resellers_proponibili.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_assegna_reseller_ok(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 77}
        repo.assegna_reseller.return_value = 3
        from apps.anagrafiche.services.clienti_service import ClientiService
        esito = ClientiService().assegna_reseller(1, {"reseller_id": 5})
        self.assertEqual(esito, {"billing_account_aggiornati": 3})
        repo.assegna_reseller.assert_called_once_with(77, 5)

    @patch(CLI_REPO, autospec=True)
    def test_assegna_reseller_null_lo_toglie(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 77}
        repo.assegna_reseller.return_value = 1
        from apps.anagrafiche.services.clienti_service import ClientiService
        ClientiService().assegna_reseller(1, {"reseller_id": None})
        repo.assegna_reseller.assert_called_once_with(77, None)

    @patch(CLI_REPO, autospec=True)
    def test_assegna_reseller_chiave_mancante(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 77}
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().assegna_reseller(1, {})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.assegna_reseller.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_assegna_reseller_chiave_estranea(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 77}
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().assegna_reseller(1, {"reseller_id": 5, "billing_account_id": 9})
        self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.assegna_reseller.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_assegna_reseller_id_non_valido(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = {"id": 1, "billing_account_id": 77}
        from apps.anagrafiche.services.clienti_service import ClientiService
        for valore in (0, -3, "abc", True, 1.5):
            with self.subTest(valore=valore), self.assertRaises(ServiceError) as ctx:
                ClientiService().assegna_reseller(1, {"reseller_id": valore})
            self.assertEqual(ctx.exception.code, "E_ANAG_VALIDAZIONE")
        repo.assegna_reseller.assert_not_called()

    @patch(CLI_REPO, autospec=True)
    def test_assegna_reseller_cliente_non_trovato(self, mock_repo):
        repo = mock_repo.return_value
        repo.get_cliente.return_value = None
        from apps.anagrafiche.services.clienti_service import ClientiService
        with self.assertRaises(ServiceError) as ctx:
            ClientiService().assegna_reseller(999, {"reseller_id": 5})
        self.assertEqual(ctx.exception.code, "E_ANAG_NOT_FOUND")
        repo.assegna_reseller.assert_not_called()
