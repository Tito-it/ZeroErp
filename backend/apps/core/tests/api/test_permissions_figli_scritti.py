# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I permessi sugli oggetti FIGLI (D-SO-4, D-SO-12 e D-SO-14,
#        brief-db-be-fe-permessi-sotto-oggetti): la dichiarazione
#        `<metodo>_figli_scritti` nella catena di `ZeroERPPermission`, e i tre
#        BB `oggetto_concede`, `richiedi_livello_oggetto`, `oggetti_bloccati`.
# Note: Si mocka la sola lettura del livello (`PermissionResolver`): si prova
#       cio' che la catena DECIDE dato un livello. Quali rotte dichiarano i
#       figli lo presidia `test_catalogo_oggetti_rotte.py`.
# ------------------------------------------------------------

"""
Indice test (1..9):
 1. test_padre_e_figli_in_scrittura_passa
 2. test_un_figlio_non_scrivibile_nega_col_codice_del_guard
 3. test_senza_il_padre_il_diniego_e_del_padre
 4. test_super_admin_chiede_i_livelli_come_tutti
 5. test_i_figli_valgono_solo_sul_metodo_dichiarato
 6. test_la_decisione_sulla_classe_guarda_i_figli
 7. test_oggetto_concede_per_livello
 8. test_richiedi_livello_oggetto_solleva_permesso_negato
 9. test_oggetti_bloccati_tiene_solo_i_bloccati
"""

from unittest.mock import MagicMock, patch

from django.test import SimpleTestCase

from apps.core.api.permissions import (
    MotivoDiniego,
    ZeroERPPermission,
    oggetti_bloccati,
    oggetto_concede,
    richiedi_livello_oggetto,
)
from apps.core.services.service_errors import ServiceError
from apps.core.tests.api.test_permissions import _mock_request

_PADRE = ("anagrafiche", "soggetto")
_FIGLIO_A = ("anagrafiche", "indirizzo")
_FIGLIO_B = ("anagrafiche", "contatto")


# Scopo: una view vera (non un Mock), con la nascita dichiarata sul POST.
class _VistaNascita:
    action = None
    area_funzionale = "anagrafiche"
    model_permission = _PADRE
    post_figli_scritti = (_FIGLIO_A, _FIGLIO_B)


class FigliScrittiTests(SimpleTestCase):

    def setUp(self) -> None:
        super().setUp()
        patcher = patch("apps.core.api.permissions.PermissionResolver", autospec=True)
        self.resolver = patcher.start()
        self.addCleanup(patcher.stop)

    # Scopo: i livelli per oggetto, al posto del database.
    def _con_livelli(self, livelli: dict, *, super_admin: bool = False) -> MagicMock:
        resolver = self.resolver
        resolver.is_super_admin.return_value = super_admin
        resolver.get_ruolo_applicativo.return_value = "OPERATORE"
        resolver.get_area_schema_db.return_value = "anagrafiche"
        resolver.area_configurata.return_value = True
        resolver.get_livello_oggetto.side_effect = (
            lambda user, app_label, model_name, area, cache=None: livelli[(app_label, model_name)]
        )
        return resolver

    def _permesso(self, metodo: str) -> tuple[bool, ZeroERPPermission]:
        perm = ZeroERPPermission()
        return perm.has_permission(_mock_request(method=metodo), _VistaNascita()), perm

    # 1.
    def test_padre_e_figli_in_scrittura_passa(self):
        self._con_livelli({_PADRE: "TUTTO", _FIGLIO_A: "TUTTO", _FIGLIO_B: "TUTTO"})
        self.assertTrue(self._permesso("POST")[0])

    # 2.
    def test_un_figlio_non_scrivibile_nega_col_codice_del_guard(self):
        for livello in ("LETTURA", "BLOCCATO"):
            for figlio in (_FIGLIO_A, _FIGLIO_B):
                with self.subTest(livello=livello, figlio=figlio):
                    livelli = {_PADRE: "TUTTO", _FIGLIO_A: "TUTTO", _FIGLIO_B: "TUTTO", figlio: livello}
                    self._con_livelli(livelli)
                    with self.assertLogs("apps.core.api.permissions", "WARNING") as log:
                        concesso, perm = self._permesso("POST")
                    self.assertFalse(concesso)
                    self.assertEqual(perm.code, "E_PERMESSO_NEGATO")
                    self.assertIn(".".join(figlio), log.output[0])

    # 3. Chi non ha il padre non riceve il diniego di un figlio.
    def test_senza_il_padre_il_diniego_e_del_padre(self):
        self._con_livelli({_PADRE: "LETTURA", _FIGLIO_A: "BLOCCATO", _FIGLIO_B: "BLOCCATO"})
        concesso, perm = self._permesso("POST")
        self.assertFalse(concesso)
        self.assertNotEqual(perm.code, "E_PERMESSO_NEGATO")

    # 4.
    # Il DB gli risponde TUTTO, salvo su un'area spenta: li' e' chiuso anche a
    # lui, e la catena non deve deciderlo prima di chiedere (Q-S-23).
    def test_super_admin_chiede_i_livelli_come_tutti(self):
        self._con_livelli(
            {_PADRE: "TUTTO", _FIGLIO_A: "TUTTO", _FIGLIO_B: "TUTTO"}, super_admin=True,
        )
        self.assertTrue(self._permesso("POST")[0])
        self._con_livelli(
            {_PADRE: "TUTTO", _FIGLIO_A: "TUTTO", _FIGLIO_B: "BLOCCATO"}, super_admin=True,
        )
        self.assertFalse(self._permesso("POST")[0])

    # 5.
    def test_i_figli_valgono_solo_sul_metodo_dichiarato(self):
        self._con_livelli({_PADRE: "TUTTO", _FIGLIO_A: "BLOCCATO", _FIGLIO_B: "BLOCCATO"})
        self.assertTrue(self._permesso("GET")[0])

    # 6. La strada dei tool dell'assistente AI: la classe, senza richiesta.
    def test_la_decisione_sulla_classe_guarda_i_figli(self):
        self._con_livelli({_PADRE: "TUTTO", _FIGLIO_A: "TUTTO", _FIGLIO_B: "LETTURA"})
        esito = ZeroERPPermission.valuta(
            _mock_request().user, _VistaNascita, method="POST", cache={},
        )
        self.assertFalse(esito.consentito)
        self.assertEqual(esito.motivo, MotivoDiniego.FIGLIO_NON_SCRIVIBILE)
        self.assertEqual(esito.oggetto, _FIGLIO_B)

    # 7.
    def test_oggetto_concede_per_livello(self):
        attesi = {"TUTTO": (True, True), "LETTURA": (True, False), "BLOCCATO": (False, False)}
        for livello, (legge, scrive) in attesi.items():
            with self.subTest(livello=livello):
                self._con_livelli({_FIGLIO_A: livello})
                user = _mock_request().user
                self.assertIs(oggetto_concede(user, _FIGLIO_A, "view", cache={}), legge)
                self.assertIs(oggetto_concede(user, _FIGLIO_A, "add", cache={}), scrive)

    # 8.
    def test_richiedi_livello_oggetto_solleva_permesso_negato(self):
        self._con_livelli({_FIGLIO_A: "LETTURA", _FIGLIO_B: "TUTTO"})
        user = _mock_request().user
        richiedi_livello_oggetto(user, _FIGLIO_B, "add", cache={})
        with self.assertRaises(ServiceError) as ctx:
            richiedi_livello_oggetto(user, _FIGLIO_A, "add", cache={})
        self.assertEqual(ctx.exception.code, "E_PERMESSO_NEGATO")
        self.assertIn("in scrittura", ctx.exception.detail)
        # In lettura si chiede la lettura, e il diniego lo dice.
        self._con_livelli({_FIGLIO_A: "BLOCCATO"})
        with (
            self.assertLogs("apps.core.api.permissions", "WARNING") as log,
            self.assertRaises(ServiceError) as ctx,
        ):
            richiedi_livello_oggetto(user, _FIGLIO_A, "view", cache={})
        self.assertIn("in lettura", ctx.exception.detail)
        self.assertIn("reason=livello_insufficiente", log.output[0])

    # 9. In LETTURA il figlio si legge: non va omesso.
    def test_oggetti_bloccati_tiene_solo_i_bloccati(self):
        self._con_livelli({_FIGLIO_A: "BLOCCATO", _FIGLIO_B: "LETTURA"})
        self.assertEqual(
            oggetti_bloccati(_mock_request().user, (_FIGLIO_A, _FIGLIO_B), cache={}),
            frozenset({_FIGLIO_A}),
        )
