# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Test unitari del building block `revoca_token`, nei due casi che le
#        view di revoca sessioni (testate in `test_sessioni_view`) non
#        esercitano: la revoca di TUTTI i token (cambio password, blocco della
#        credenziale), quella di UNA veste (D-5) e l'errore di scrittura che
#        deve propagare. Poi `chiudi_sessione` (la revoca di una sessione con
#        la riga LOGOUT) e `sessione_aperta` (B5, 2026-11-28).
#        Mock dei modelli SimpleJWT: compatibile CI.
# ------------------------------------------------------------

"""
Indice test eseguiti:
1) BloccaTuttiTests.test_senza_filtro_blocca_anche_illeggibili_e_salta_i_gia_bloccati
2) BloccaTuttiTests.test_errore_di_scrittura_propaga
3) BloccaVesteTests.test_per_veste_blocca_solo_i_token_di_quella_veste
4) BloccaVesteTests.test_per_veste_e_sid_insieme
5) ChiudiSessioneTests.test_chiude_solo_quel_sid_e_scrive_logout
6) ChiudiSessioneTests.test_sid_vuoto_non_chiude_niente
7) SessioneApertaTests.test_aperta_con_un_refresh_del_sid_non_bloccato
8) SessioneApertaTests.test_chiusa_quando_i_refresh_del_sid_sono_bloccati
9) SessioneApertaTests.test_sid_vuoto_non_e_una_sessione
10) RefreshRiusatoTests.test_riuso_solo_oltre_la_tolleranza_e_a_sessione_aperta (S-3)
"""

from __future__ import annotations

from contextlib import nullcontext
from datetime import UTC, datetime, timedelta
from unittest import TestCase
from unittest.mock import MagicMock, patch

from django.utils import timezone

from apps.core.services.revoca_token import (
    TOLLERANZA_RIUSO_REFRESH,
    blocca_token_sessioni,
    chiudi_sessione,
    refresh_riusato,
    sessione_aperta,
)

_MOD = "apps.core.services.revoca_token"


_FINE = datetime(2026, 12, 25, 20, 0, tzinfo=UTC)


# Scopo: Spegne il lucchetto (una transazione sul DB): questi test non ne hanno
#        uno. Il lucchetto vero lo prova `test_sessione_fine_e_riuso_db`.
def _senza_lucchetto(test: TestCase) -> MagicMock:
    patcher = patch(f"{_MOD}.lucchetto_sessioni", side_effect=lambda _u: nullcontext())
    test.addCleanup(patcher.stop)
    return patcher.start()


def _ot(token_id: int, token: str) -> MagicMock:
    ot = MagicMock()
    ot.id = token_id
    ot.token = token
    return ot


class BloccaTuttiTests(TestCase):

    def setUp(self) -> None:
        self.lucchetto = _senza_lucchetto(self)

    # 1) Con `vale_sid=None` non si decodifica: anche il token illeggibile
    #    viene bloccato, e quello gia' in blacklist conta ma non si riscrive.
    @patch(f"{_MOD}.BlacklistedToken")
    @patch(f"{_MOD}.OutstandingToken")
    def test_senza_filtro_blocca_anche_illeggibili_e_salta_i_gia_bloccati(
        self, MockOutstanding, MockBlacklisted
    ):
        MockOutstanding.objects.filter.return_value = [
            _ot(1, "non-e-un-jwt"),
            _ot(2, "altro"),
            _ot(3, "gia-bloccato"),
        ]
        MockBlacklisted.objects.filter.return_value.values_list.return_value = [3]

        self.assertEqual(blocca_token_sessioni(42), 3)

        MockOutstanding.objects.filter.assert_called_once_with(user_id=42)
        scritti = MockBlacklisted.objects.bulk_create.call_args.args[0]
        self.assertEqual(len(scritti), 2)
        # S-3: la revoca legge i token sotto il lucchetto della credenziale.
        self.lucchetto.assert_called_once_with(42)

    # 2) ⛔ Una revoca fallita non e' «best-effort»: la copia della
    #    disattivazione operatore la ingoiava, e l'operatore disattivato
    #    restava con le sessioni vive senza traccia.
    @patch(f"{_MOD}.BlacklistedToken")
    @patch(f"{_MOD}.OutstandingToken")
    def test_errore_di_scrittura_propaga(self, MockOutstanding, MockBlacklisted):
        MockOutstanding.objects.filter.return_value = [_ot(1, "t")]
        MockBlacklisted.objects.filter.return_value.values_list.return_value = []
        MockBlacklisted.objects.bulk_create.side_effect = RuntimeError("db giu'")

        with self.assertRaises(RuntimeError):
            blocca_token_sessioni(42)


# Scopo: un refresh firmato con i claim dati, come lo legge il BB (senza
#        verificare la firma: la chiave qui non conta).
def _jwt(**claims) -> str:
    import jwt

    return jwt.encode(claims, "chiave-di-test-lunga-abbastanza-per-hs256-xxxxxxxx", algorithm="HS256")


class BloccaVesteTests(TestCase):

    def setUp(self) -> None:
        _senza_lucchetto(self)

    # 3) D-5: spegnere una veste chiude le SUE sessioni. Il token di un'altra
    #    veste della stessa credenziale, quello senza claim e quello
    #    illeggibile restano fuori.
    @patch(f"{_MOD}.BlacklistedToken")
    @patch(f"{_MOD}.OutstandingToken")
    def test_per_veste_blocca_solo_i_token_di_quella_veste(
        self, MockOutstanding, MockBlacklisted
    ):
        MockOutstanding.objects.filter.return_value = [
            _ot(1, _jwt(identita_id=7, sid="a")),
            _ot(2, _jwt(identita_id=8, sid="b")),
            _ot(3, _jwt(sid="c")),
            _ot(4, "non-e-un-jwt"),
            _ot(5, _jwt(identita_id="7", sid="d")),
        ]
        MockBlacklisted.objects.filter.return_value.values_list.return_value = []

        self.assertEqual(blocca_token_sessioni(42, identita_id=7), 2)

        scritti = MockBlacklisted.objects.bulk_create.call_args.args[0]
        self.assertEqual(
            sorted(MockBlacklisted.call_args_list[i].kwargs["token"].id for i in range(len(scritti))),
            [1, 5],
        )

    # 4) I due filtri insieme: devono valere tutti e due.
    @patch(f"{_MOD}.BlacklistedToken")
    @patch(f"{_MOD}.OutstandingToken")
    def test_per_veste_e_sid_insieme(self, MockOutstanding, MockBlacklisted):
        MockOutstanding.objects.filter.return_value = [
            _ot(1, _jwt(identita_id=7, sid="a")),
            _ot(2, _jwt(identita_id=7, sid="b")),
            _ot(3, _jwt(identita_id=8, sid="a")),
        ]
        MockBlacklisted.objects.filter.return_value.values_list.return_value = []

        self.assertEqual(blocca_token_sessioni(42, lambda s: s == "a", identita_id=7), 1)


class ChiudiSessioneTests(TestCase):

    # 5) La revoca e' della sola sessione del sid, e la riga LOGOUT porta il sid
    #    e il motivo; la request della view (DRF) diventa quella di Django.
    @patch(f"{_MOD}.session_audit_service")
    @patch(f"{_MOD}.blocca_token_sessioni")
    def test_chiude_solo_quel_sid_e_scrive_logout(self, blocca, audit):
        request = MagicMock()
        chiudi_sessione(42, "sid-a", request=request, dettaglio={"motivo": "X"})

        user_id, vale_sid = blocca.call_args.args
        self.assertEqual(user_id, 42)
        self.assertTrue(vale_sid("sid-a"))
        self.assertFalse(vale_sid("sid-b"))
        self.assertFalse(vale_sid(""))
        audit.record_logout.assert_called_once_with(
            user_id=42, request=request._request, jti="sid-a", dettaglio={"motivo": "X"},
        )

    # 6) Un sid vuoto non e' una sessione: il filtro `s == ""` chiuderebbe ogni
    #    token senza sid.
    @patch(f"{_MOD}.session_audit_service")
    @patch(f"{_MOD}.blocca_token_sessioni")
    def test_sid_vuoto_non_chiude_niente(self, blocca, audit):
        chiudi_sessione(42, "", request=MagicMock())
        blocca.assert_not_called()
        audit.record_logout.assert_not_called()


class SessioneApertaTests(TestCase):

    def _token_vivi(self, MockOutstanding, vivi: list[tuple[int, str]]) -> None:
        MockOutstanding.objects.filter.return_value.values_list.return_value = [
            (i, t, _FINE) for i, t in vivi
        ]

    # 7) Un refresh del sid, non scaduto e non bloccato: la sessione e' aperta.
    #    La risposta e' quando finisce.
    @patch(f"{_MOD}.BlacklistedToken")
    @patch(f"{_MOD}.OutstandingToken")
    def test_aperta_con_un_refresh_del_sid_non_bloccato(self, MockOutstanding, MockBlacklisted):
        self._token_vivi(MockOutstanding, [(1, _jwt(sid="a")), (2, _jwt(sid="b"))])
        MockBlacklisted.objects.filter.return_value.values_list.return_value = [1]

        self.assertEqual(sessione_aperta(42, "b"), _FINE)

    # 8) I refresh del sid sono tutti in blacklist (logout, cambio di veste gia'
    #    fatto): la sessione e' chiusa, anche se quella di un altro sid e' viva.
    @patch(f"{_MOD}.BlacklistedToken")
    @patch(f"{_MOD}.OutstandingToken")
    def test_chiusa_quando_i_refresh_del_sid_sono_bloccati(self, MockOutstanding, MockBlacklisted):
        self._token_vivi(MockOutstanding, [(1, _jwt(sid="a")), (2, _jwt(sid="a")), (3, _jwt(sid="b"))])
        MockBlacklisted.objects.filter.return_value.values_list.return_value = [1, 2]

        self.assertIsNone(sessione_aperta(42, "a"))

    # 9) Senza sid non c'e' una sessione da cercare: niente query.
    @patch(f"{_MOD}.OutstandingToken")
    def test_sid_vuoto_non_e_una_sessione(self, MockOutstanding):
        self.assertIsNone(sessione_aperta(42, ""))
        MockOutstanding.objects.filter.assert_not_called()


class RefreshRiusatoTests(TestCase):

    # 10) D-VS-2: un refresh ruotato da piu' della tolleranza, a sessione
    #     aperta, e' un riuso. Entro la tolleranza (due schede insieme), a
    #     sessione chiusa (logout, revoca) o mai ruotato, no.
    @patch(f"{_MOD}.sessione_aperta")
    @patch(f"{_MOD}.BlacklistedToken")
    def test_riuso_solo_oltre_la_tolleranza_e_a_sessione_aperta(self, MockBlacklisted, aperta):
        vecchio = TOLLERANZA_RIUSO_REFRESH + timedelta(seconds=5)
        casi = (
            ("ruotato da tempo, sessione aperta", vecchio, _FINE, True),
            ("due schede insieme", timedelta(seconds=1), _FINE, False),
            ("sessione chiusa", vecchio, None, False),
            ("mai ruotato", None, _FINE, False),
        )
        primo = MockBlacklisted.objects.filter.return_value.values_list.return_value.first
        for nome, eta, fine, atteso in casi:
            with self.subTest(nome):
                primo.return_value = None if eta is None else timezone.now() - eta
                aperta.return_value = fine
                self.assertIs(refresh_riusato(42, "a", "jti-1"), atteso)
        MockBlacklisted.objects.filter.assert_called_with(token__jti="jti-1", token__user_id=42)
