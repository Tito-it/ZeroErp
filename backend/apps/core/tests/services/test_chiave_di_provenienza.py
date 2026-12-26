# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La chiave dei freni per provenienza (S-10 di
#        brief-be-fe-db-verifica-sicurezza-2026-12): un IPv6 conta per la sua
#        rete /64, un IPv4 per se stesso, qualunque sia la forma in cui arriva.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_ipv6_della_stessa_rete_una_chiave_sola
2) test_ipv4_resta_intero_anche_in_forma_ipv6
3) test_il_freno_del_login_riceve_la_rete
4) test_il_throttle_conta_per_rete
5) test_il_registro_tiene_l_indirizzo_intero
"""
from __future__ import annotations

from django.test import RequestFactory, SimpleTestCase, override_settings

from apps.core.api.throttling import _ClientIpIdentMixin
from apps.core.services.request_context import (
    chiave_di_provenienza,
    get_client_ip,
    provenienza_obbligatoria,
)

_A = "2001:db8:1:2:aaaa::1"
_B = "2001:db8:1:2:ffff:1:2:3"
_RETE = "2001:db8:1:2::"


@override_settings(TRUSTED_PROXY_COUNT=0)
class ChiaveDiProvenienzaTests(SimpleTestCase):

    def _richiesta(self, ip: str):
        return RequestFactory().get("/", REMOTE_ADDR=ip)

    def test_ipv6_della_stessa_rete_una_chiave_sola(self) -> None:
        self.assertEqual(chiave_di_provenienza(_A), _RETE)
        self.assertEqual(chiave_di_provenienza(_B), _RETE)
        self.assertNotEqual(chiave_di_provenienza("2001:db8:1:3::1"), _RETE)

    def test_ipv4_resta_intero_anche_in_forma_ipv6(self) -> None:
        self.assertEqual(chiave_di_provenienza("203.0.113.7"), "203.0.113.7")
        self.assertEqual(chiave_di_provenienza("::ffff:203.0.113.7"), "203.0.113.7")

    def test_il_freno_del_login_riceve_la_rete(self) -> None:
        self.assertEqual(provenienza_obbligatoria(self._richiesta(_B)), _RETE)

    def test_il_throttle_conta_per_rete(self) -> None:
        # `get_ident` non usa lo stato: il costruttore di DRF vuole uno scope.
        mixin = _ClientIpIdentMixin.__new__(_ClientIpIdentMixin)
        self.assertEqual(mixin.get_ident(self._richiesta(_A)), _RETE)
        self.assertEqual(mixin.get_ident(self._richiesta("non-un-ip")), "ip-sconosciuto")

    def test_il_registro_tiene_l_indirizzo_intero(self) -> None:
        self.assertEqual(get_client_ip(self._richiesta(_B)), _B)
