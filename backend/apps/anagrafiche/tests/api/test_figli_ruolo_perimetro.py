# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il cancello dei figli di un ruolo (`FigliDelRuoloAPIView`, D-VS-3):
#        ogni rotta sotto `ruoli/<soggetto_ruolo_id>/` nasce da li', e fuori
#        perimetro risponde 404 prima di toccare il figlio.
# Note: La regola SQL del perimetro e' provata sul DB vero in
#       `tests/db/test_figli_ruolo_perimetro_db.py`.
# ------------------------------------------------------------

"""
Indice test eseguiti:
 1. test_ogni_rotta_del_ruolo_ha_il_cancello — registro sulle rotte servite
 2. test_fuori_perimetro_404_su_ogni_metodo — nessun figlio letto ne' scritto
 3. test_il_cancello_riceve_ruolo_e_perimetro — id del path, emittenti di chi chiede
"""

from unittest.mock import Mock, patch

from django.test import SimpleTestCase

from apps.anagrafiche.api.figli_ruolo import FigliDelRuoloAPIView
from apps.anagrafiche.tests.api._ruolo_visibile import ruolo_del_path
from apps.core.api.rotte import rotte_servite
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_PARAMETRO = "<int:soggetto_ruolo_id>"


class RegistroFigliDelRuoloTests(SimpleTestCase):

    # 1. Una rotta nuova sul ruolo senza cancello riapre S-5 in silenzio.
    def test_ogni_rotta_del_ruolo_ha_il_cancello(self):
        del_ruolo = [r for r in rotte_servite() if f"ruoli/{_PARAMETRO}/" in r.percorso]
        self.assertGreaterEqual(len(del_ruolo), 10)
        scoperte = [
            r.percorso for r in del_ruolo if not issubclass(r.view, FigliDelRuoloAPIView)
        ]
        self.assertEqual(scoperte, [])


class FuoriPerimetroApiTests(JwtMockedApiTest):
    come_super_admin = True

    def setUp(self) -> None:
        super().setUp()
        auth = patch(_AUTH, return_value=(Mock(id=7, pk=7), None))
        auth.start()
        self.addCleanup(auth.stop)

    # 2. Il DB qui e' vietato: se la view andasse oltre il cancello, il test
    #    si romperebbe da se'.
    def test_fuori_perimetro_404_su_ogni_metodo(self):
        ruolo_del_path(self, visibile=False)
        base = "/api/v1/anagrafiche/ruoli/10/"
        for metodo, coda in (
            ("get", "contatti/"), ("post", "contatti/"), ("delete", "contatti/3/"),
            ("get", "indirizzi/"), ("post", "indirizzi/"), ("get", "indirizzi/tipi/"),
            ("patch", "indirizzi/3/"), ("post", "indirizzi/3/copia/"),
            ("post", "indirizzi-soggetto/3/copia/"),
            ("get", "conti-bancari/"), ("post", "conti-bancari/"),
            ("delete", "conti-bancari/3/"),
        ):
            with self.subTest(metodo=metodo, coda=coda):
                r = getattr(self.client, metodo)(
                    base + coda, data={} if metodo == "get" else "{}",
                    content_type="application/json",
                )
                self.assertEqual(r.status_code, 404)
                self.assertEqual(r.json()["error"]["code"], "E_ANAG_NOT_FOUND")

    # 3.
    def test_il_cancello_riceve_ruolo_e_perimetro(self):
        lettura = ruolo_del_path(self, visibile=False)
        with patch(
            "apps.anagrafiche.api.figli_ruolo.PermissionResolver.get_emittenti_sr_ids",
            return_value=[4, 5],
        ):
            self.client.get("/api/v1/anagrafiche/ruoli/10/conti-bancari/")
        lettura.assert_called_once_with(10, [4, 5])
