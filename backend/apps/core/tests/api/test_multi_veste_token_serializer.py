# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari per MultiVesteTokenSerializer e VesteNonAttivaError.
# Copertura: contract della class-exception (status 403, code
# E_VESTE_NON_ATTIVA) e default serializer (`porta` vuota = la superclasse
# astratta non apre nessuna porta).
# Il flusso validate() completo richiede un user Django reale + SimpleJWT
# internals — viene coperto dallo smoke test bash di §8.3.3.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1) test_exception_status_code_403 — VesteNonAttivaError mappato a HTTP 403
 2) test_exception_default_code — codice errore = E_VESTE_NON_ATTIVA
 3) test_exception_default_detail — messaggio business-safe no-enumeration
 4) test_serializer_default_porta_vuota — la superclasse non ha una porta
 5) test_error_policy_registrata — E_VESTE_NON_ATTIVA in error_policies (403/banner)
 6) test_validate_consegna_le_vesti_senza_token — l'elenco della porta (con l'indirizzo della richiesta), nessun token emesso (B5)
 7) test_validate_veste_non_attiva — elenco vuoto -> VesteNonAttivaError
 7-ter) test_validate_senza_porta_esplode — la superclasse astratta non valida
 7-bis) test_emetti_refresh_veste_inietta_i_claim — `sid` nuovo e i due claim della veste
 8) test_admin_serializer_porta — porta admin, solo OPERATORE
 9) test_portale_serializer_porta — porta portale, CLIENTE e FORNITORE_PORTALE
10) test_shop_serializer_porta_senza_vesti — porta shop, nessuna veste (⏸️ D2)
11) test_password_non_ripulita_su_ogni_porta — la password arriva ad authenticate com'e' digitata (S-5)
12) ChiaveIngressoPerPortaTests — nome utente per admin, email per portale e shop (L-4, D-9):
    campo, normalizzazione, ricerca della credenziale, chiave passata ad `authenticate`
"""

from unittest import TestCase
from unittest.mock import MagicMock, patch

from django.test import RequestFactory
from rest_framework import status
from rest_framework_simplejwt.serializers import TokenObtainSerializer

from apps.core.api.multi_veste_token_serializer import (
    AdminTokenSerializer,
    E_VESTE_NON_ATTIVA,
    MultiVesteTokenSerializer,
    PortaleTokenSerializer,
    ShopTokenSerializer,
    VesteNonAttivaError,
    emetti_refresh_veste,
)
from apps.core.api.token_serializers import SidTokenObtainPairSerializer
from apps.core.services.auth_constants import (
    JWT_CLAIM_IDENTITA_ID,
    JWT_CLAIM_RUOLO_APPLICATIVO,
    PORTA_LOGIN_ADMIN,
    PORTA_LOGIN_PORTALE,
    PORTA_LOGIN_SHOP,
    RUOLO_APPLICATIVO_CLIENTE,
    RUOLO_APPLICATIVO_FORNITORE_PORTALE,
    RUOLO_APPLICATIVO_OPERATORE,
    ruoli_della_porta,
)


class _AdminSerializerUnderTest(MultiVesteTokenSerializer):
    """Sottoclasse di test che simula la view admin (§8.3.3)."""

    porta = PORTA_LOGIN_ADMIN


# Scopo: La richiesta che la view di SimpleJWT passa al serializer: l'indirizzo
#        della porta nasce da host e percorso (`indirizzo_della_richiesta`).
def _contesto(percorso: str = "/api/v1/admin/token/") -> dict:
    # La pagina da cui si entra (`X-Pagina-Percorso`, P-PERCORSO): il percorso
    # dell'API non entra nell'indirizzo della porta.
    return {"request": RequestFactory().post(percorso, HTTP_X_PAGINA_PERCORSO="/rossi/login")}


class VesteNonAttivaErrorTests(TestCase):
    """Contract della class-exception usata dal serializer multi-veste."""

    def test_exception_status_code_403(self):
        """VesteNonAttivaError deve essere 403 (non 401): distingue da
        credenziali errate e non deve triggerare il blocco tentativi."""
        self.assertEqual(VesteNonAttivaError.status_code, status.HTTP_403_FORBIDDEN)

    def test_exception_default_code(self):
        self.assertEqual(VesteNonAttivaError.default_code, E_VESTE_NON_ATTIVA)
        self.assertEqual(E_VESTE_NON_ATTIVA, "E_VESTE_NON_ATTIVA")

    def test_exception_default_detail(self):
        """Messaggio generico richiesto dal piano (§8.5.7 no enumeration)."""
        self.assertIn("canale", str(VesteNonAttivaError.default_detail).lower())


class MultiVesteTokenSerializerTests(TestCase):
    """Contract di configurazione del serializer base."""

    def test_serializer_default_porta_vuota(self):
        """La superclasse non ha una porta: le sottoclassi (§8.3.3) sono
        obbligate a settarla."""
        self.assertEqual(MultiVesteTokenSerializer.porta, "")


class ErrorPolicyRegistrationTests(TestCase):
    """E_VESTE_NON_ATTIVA deve essere registrato in error_policies:
    senza policy il codice non ha HTTP status / ui_action / user_message
    coerenti e cade nel fallback generico."""

    def test_error_policy_registrata(self):
        from apps.core.services.error_policies import ErrorPolicyRegistry

        policy = ErrorPolicyRegistry.resolve(E_VESTE_NON_ATTIVA)
        self.assertIsNotNone(policy)
        self.assertEqual(policy.http_status, 403)
        self.assertEqual(policy.ui_action, "show_error_banner")
        self.assertTrue(policy.user_message)


class MultiVesteTokenSerializerValidateTests(TestCase):
    """Il contratto di validate(), con l'autenticazione di SimpleJWT finta.

    Dal 2026-11-28 (B5 di brief-db-accessi-area-clienti §5.5.8) il serializer
    verifica la credenziale e consegna le vesti utilizzabili della porta,
    senza emettere token: la sessione (o la scelta) la apre la view. Il login
    vero e' in `test_login_credenziale_db`.
    """

    def setUp(self):
        self.mock_user = MagicMock(id=42)

    def _fake_authenticate(self, ser_self, attrs):
        """Side_effect per l'autenticazione di SimpleJWT: popola self.user."""
        ser_self.user = self.mock_user
        return {}

    @patch.object(TokenObtainSerializer, "validate", autospec=True)
    @patch.object(SidTokenObtainPairSerializer, "get_token")
    @patch.object(MultiVesteTokenSerializer, "_auth_repo")
    def test_validate_consegna_le_vesti_senza_token(
        self, mock_repo, mock_get_token, mock_authenticate
    ):
        mock_authenticate.side_effect = self._fake_authenticate
        vesti = [
            {"id": 99, "soggetto_ruolo_id": 7, "ruolo_applicativo": RUOLO_APPLICATIVO_OPERATORE,
             "denominazione": "Alfa"},
        ]
        mock_repo.list_vesti_della_porta.return_value = vesti

        ser = _AdminSerializerUnderTest(context=_contesto())
        data = ser.validate({"username": "tid", "password": "x"})

        # L'impronta e' quella dell'oggetto autenticato, non di una rilettura (B-29).
        self.assertEqual(
            data, {"vesti": vesti, "impronta": ser.user.get_session_auth_hash.return_value},
        )
        ser.user.refresh_from_db.assert_not_called()
        # La porta e l'indirizzo: host della richiesta e percorso della PAGINA
        # (P-PERCORSO, 2026-12-04). Il DB decide le vesti, il serializer non
        # filtra.
        mock_repo.list_vesti_della_porta.assert_called_once_with(
            42, PORTA_LOGIN_ADMIN, "testserver/rossi/login",
        )
        # Nessun token: ne' la coppia di SimpleJWT ne' quella della veste.
        mock_get_token.assert_not_called()

    @patch.object(TokenObtainSerializer, "validate", autospec=True)
    @patch.object(MultiVesteTokenSerializer, "_auth_repo")
    def test_validate_veste_non_attiva(self, mock_repo, mock_authenticate):
        """Nessuna veste utilizzabile sulla porta -> VesteNonAttivaError (403)."""
        mock_authenticate.side_effect = self._fake_authenticate
        mock_repo.list_vesti_della_porta.return_value = []

        ser = _AdminSerializerUnderTest(context=_contesto())
        with self.assertRaises(VesteNonAttivaError) as ctx:
            ser.validate({"username": "tid", "password": "x"})
        self.assertEqual(ctx.exception.status_code, 403)

    @patch.object(TokenObtainSerializer, "validate", autospec=True)
    @patch.object(MultiVesteTokenSerializer, "_auth_repo")
    def test_validate_senza_porta_esplode(self, mock_repo, mock_authenticate):
        """La superclasse astratta non chiede vesti a nessuno: RuntimeError."""
        mock_authenticate.side_effect = self._fake_authenticate

        ser = MultiVesteTokenSerializer(context=_contesto())
        with self.assertRaises(RuntimeError):
            ser.validate({"username": "tid", "password": "x"})
        mock_repo.list_vesti_della_porta.assert_not_called()

    # Scopo: Il BB della sessione nuova: i due claim della veste sul refresh
    #        di `get_token` (che porta il `sid` nuovo). Portale: niente
    #        emittente attivo.
    @patch.object(SidTokenObtainPairSerializer, "get_token")
    def test_emetti_refresh_veste_inietta_i_claim(self, mock_get_token):
        fake_refresh = MagicMock()
        mock_get_token.return_value = fake_refresh

        refresh = emetti_refresh_veste(
            self.mock_user, {"id": 99, "ruolo_applicativo": RUOLO_APPLICATIVO_CLIENTE},
        )

        self.assertIs(refresh, fake_refresh)
        fake_refresh.__setitem__.assert_any_call(JWT_CLAIM_IDENTITA_ID, 99)
        fake_refresh.__setitem__.assert_any_call(
            JWT_CLAIM_RUOLO_APPLICATIVO, RUOLO_APPLICATIVO_CLIENTE
        )
        self.assertEqual(fake_refresh.__setitem__.call_count, 2)


class NamespaceSerializerConcreteTests(TestCase):
    """Verifica che le 3 sottoclassi concrete espongano esattamente il
    set atteso di ruoli applicativi. Invariante: nessuna sottoclasse
    deve mai includere ruoli non propri del suo namespace (rischio
    escalation inter-veste)."""

    def test_admin_serializer_porta(self):
        self.assertEqual(AdminTokenSerializer.porta, PORTA_LOGIN_ADMIN)
        self.assertEqual(ruoli_della_porta(PORTA_LOGIN_ADMIN), (RUOLO_APPLICATIVO_OPERATORE,))

    def test_portale_serializer_porta(self):
        self.assertEqual(PortaleTokenSerializer.porta, PORTA_LOGIN_PORTALE)
        ruoli = set(ruoli_della_porta(PORTA_LOGIN_PORTALE))
        self.assertEqual(
            ruoli,
            {RUOLO_APPLICATIVO_CLIENTE, RUOLO_APPLICATIVO_FORNITORE_PORTALE},
        )
        # Guard anti-escalation: portale NON puo' loggare operatori.
        self.assertNotIn(RUOLO_APPLICATIVO_OPERATORE, ruoli)

    # ⏸️ D2: la porta shop non apre nessuna veste.
    def test_shop_serializer_porta_senza_vesti(self):
        self.assertEqual(ShopTokenSerializer.porta, PORTA_LOGIN_SHOP)
        self.assertEqual(tuple(ruoli_della_porta(PORTA_LOGIN_SHOP)), ())


class PasswordComeDigitataTests(TestCase):
    """S-5: la password non si ripulisce dagli spazi, su nessuna porta."""

    # Scopo: Il campo di SimpleJWT e' un `CharField` e toglieva gli spazi ai
    # bordi: una password salvata con lo spazio non sarebbe piu' entrata.
    # Lo username resta ripulito (lo legge `_nome_tentato`, brief §13.3).
    def test_password_non_ripulita_su_ogni_porta(self):
        for cls in (AdminTokenSerializer, PortaleTokenSerializer, ShopTokenSerializer):
            with self.subTest(serializer=cls.__name__):
                ser = cls()
                self.assertEqual(ser.fields["password"].run_validation(" segreta "), " segreta ")
                self.assertEqual(ser.fields[ser.username_field].run_validation(" tid "), "tid")


class ChiaveIngressoPerPortaTests(TestCase):
    """L-4, D-9: la chiave d'ingresso e' della porta — il nome utente per
    admin, l'email per portale e shop. Il campo normalizza, e la ricerca della
    credenziale segue lo stesso valore (lookup, `authenticate` e impronta del
    freno leggono il campo)."""

    def test_admin_entra_col_nome_utente_esatto(self):
        ser = AdminTokenSerializer()
        self.assertEqual(ser.username_field, "username")
        # Il nome utente non si abbassa: `get_by_natural_key` e' esatto.
        self.assertEqual(ser.fields["username"].run_validation(" Tid "), "Tid")
        self.assertNotIn("email", ser.fields)

    def test_portale_e_shop_entrano_con_l_email_normalizzata(self):
        for cls in (PortaleTokenSerializer, ShopTokenSerializer):
            with self.subTest(serializer=cls.__name__):
                ser = cls()
                self.assertEqual(ser.username_field, "email")
                self.assertNotIn("username", ser.fields)
                self.assertEqual(ser.fields["email"].run_validation("  Ada@Example.IT "), "ada@example.it")

    @patch("apps.core.api.multi_veste_token_serializer.credenziale_per_nome_utente")
    def test_admin_trova_la_credenziale_per_nome_utente(self, mock_per_nome):
        AdminTokenSerializer.trova_credenziale("tid")
        mock_per_nome.assert_called_once_with("tid")

    @patch("apps.core.api.multi_veste_token_serializer.credenziale_per_email")
    def test_portale_e_shop_trovano_la_credenziale_per_email(self, mock_per_email):
        for cls in (PortaleTokenSerializer, ShopTokenSerializer):
            mock_per_email.reset_mock()
            cls.trova_credenziale("ada@example.it")
            mock_per_email.assert_called_once_with("ada@example.it")

    def test_authenticate_riceve_la_chiave_della_porta(self):
        """Il validate di SimpleJWT passa ad `authenticate` il campo della porta:
        `email=` arriva a `CredenzialePerEmailBackend`."""
        user = MagicMock(id=5, is_active=True)
        with patch("rest_framework_simplejwt.serializers.authenticate", return_value=user) as mock_auth, \
                patch.object(PortaleTokenSerializer, "_auth_repo") as repo:
            repo.list_vesti_della_porta.return_value = [
                {"id": 1, "ruolo_applicativo": RUOLO_APPLICATIVO_CLIENTE, "denominazione": "Ada"},
            ]
            ser = PortaleTokenSerializer(
                data={"email": " Ada@X.it ", "password": "p"},
                context=_contesto("/api/v1/portale/token/"),
            )
            self.assertTrue(ser.is_valid(), ser.errors)
        self.assertEqual(mock_auth.call_args.kwargs["email"], "ada@x.it")
        self.assertNotIn("username", mock_auth.call_args.kwargs)
