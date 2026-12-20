# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Fissa la decisione del 2026-09-12 sulle view in cui `skip_area_check`
#        era MUTO (dichiaravano anche `area_funzionale`), provandola dal
#        PERCORSO REALE: le classi vere passate a `ZeroERPPermission`, non un
#        mock con gli attributi giusti.
#
#        - `pagamenti` (saldo, rate, sistemazioni, export): vale lo SKIP. Un
#          operatore SENZA nessun livello su `pagamenti` le apre — e' cio' che
#          il commento su quelle view prometteva da mesi senza che fosse vero.
#        - outbox email: dal 2026-12-20 (D-30 di brief-db-email-documenti-
#          stampati) vale l'AZIONE `invia_email`, in lettura e in scrittura, e
#          nessun livello d'area: senza l'azione 403 anche con TUTTO su
#          `config`, con l'azione si apre anche con `config` BLOCCATO. Fino a
#          quel giorno valeva l'area `config` (LETTURA / TUTTO, Tid 2026-09-12).
#        - il LOG email (`EmailLogOperatoreListView`, sola lettura): vale lo
#          SKIP dal 2026-09-26 (Tid) — chi vede quale mail lo decide la RLS per
#          ambito, e un livello d'area sopra sarebbe una seconda regola.
#        - `RuoliConfigResolverView`: vale lo SKIP, come i lookup soggetti di
#          cui e' la configurazione — la apre chi apre un drawer, da qualunque
#          dominio, senza livello su `anagrafiche`.
#
#        - lo skip vale per la sola veste OPERATORE (Q-PROFILO-1, Tid
#          2026-12-12): il cliente non apre i lookup ne' i parametri, e apre il
#          proprio profilo, che dichiara `ogni_veste`.
#
#        `test_skip_area_check_registro.py` guarda gli ATTRIBUTI (nessuna view
#        li dichiara entrambi); qui si guarda il COMPORTAMENTO, perche' un
#        attributo tolto e' una promessa e la catena e' chi la mantiene.
# Note: Database MOCKATO (`PermissionResolver` intero): si prova cio' che la
#       catena DECIDE dato un livello, non come il livello viene risolto.
# ------------------------------------------------------------

"""
Indice test (0..N):
 0. test_il_saldo_fattura_si_apre_senza_nessun_livello_su_pagamenti
 1. test_le_quattro_view_pagamenti_non_chiedono_mai_il_livello_d_area
 2. test_leggere_l_outbox_vuole_l_azione_invia_email
 3. test_spedire_una_mail_vuole_l_azione_e_non_l_area
 4. test_la_configurazione_del_resolver_soggetti_si_apre_senza_anagrafiche
 5. test_il_log_email_si_legge_senza_nessun_livello_su_config
 6. test_il_cliente_apre_il_suo_profilo_e_nessun_lookup
"""

from unittest.mock import ANY, MagicMock, patch

from django.test import SimpleTestCase

from apps.anagrafiche.api.views_ruoli_config import RuoliConfigResolverView
from apps.core.api.email_views import (
    EmailLogOperatoreListView,
    EmailOutboxListView,
    EmailOutboxSendView,
)
from apps.core.api.permissions import ZeroERPPermission
from apps.anagrafiche.api.views_risorse_umane import RisorseUmaneLookupView
from apps.core.api.me_view import UserProfileView
from apps.core.api.views_parameters import ParameterSettingsView
from apps.core.services.auth_constants import (
    RUOLO_APPLICATIVO_CLIENTE,
    RUOLO_APPLICATIVO_OPERATORE,
)
from apps.core.tests.api.test_permissions import _mock_request
from apps.pagamenti.api.views import (
    ApiFatturaRateSaldo,
    ApiFatturaSaldo,
    ApiFatturaSistemazioni,
    ApiFatturaSistemazioniExport,
)

_VIEW_PAGAMENTI = (
    ApiFatturaSaldo,
    ApiFatturaRateSaldo,
    ApiFatturaSistemazioni,
    ApiFatturaSistemazioniExport,
)


# Scopo: il resolver mockato come lo vede la catena: operatore, non super
#        admin, con il livello d'area dato su QUALUNQUE area.
def _resolver(mock_resolver: MagicMock, livello: str) -> None:
    mock_resolver.get_ruolo_applicativo.return_value = RUOLO_APPLICATIVO_OPERATORE
    mock_resolver.is_super_admin.return_value = False
    mock_resolver.get_livello_area.return_value = livello
    mock_resolver.area_configurata.return_value = True


class DecisioneSkipAreaTests(SimpleTestCase):
    def setUp(self) -> None:
        self.perm = ZeroERPPermission()

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_il_saldo_fattura_si_apre_senza_nessun_livello_su_pagamenti(self, mock_resolver):
        """Il venditore senza `pagamenti` vede se la fattura e' pagata."""
        _resolver(mock_resolver, "BLOCCATO")
        for view_cls in _VIEW_PAGAMENTI:
            with self.subTest(view=view_cls.__name__):
                self.assertTrue(self.perm.has_permission(_mock_request(method="GET"), view_cls()))

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_le_quattro_view_pagamenti_non_chiedono_mai_il_livello_d_area(self, mock_resolver):
        """Lo skip e' ATTIVO: la catena non risolve nemmeno l'area.

        ⚠️ E' la differenza fra «passa perche' ha TUTTO» e «passa perche' non
        si guarda»: con l'area dichiarata il primo test sarebbe stato verde per
        un operatore largo e rosso per uno stretto, e questo lo avrebbe detto.
        """
        _resolver(mock_resolver, "TUTTO")
        for view_cls in _VIEW_PAGAMENTI:
            with self.subTest(view=view_cls.__name__):
                self.perm.has_permission(_mock_request(method="GET"), view_cls())
        mock_resolver.get_livello_area.assert_not_called()
        mock_resolver.get_livello_oggetto.assert_not_called()

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_leggere_l_outbox_vuole_l_azione_invia_email(self, mock_resolver):
        """Le bozze si leggono con `invia_email`: TUTTO su `config` non basta."""
        _resolver(mock_resolver, "TUTTO")
        mock_resolver.check_azione.return_value = False
        self.assertFalse(self.perm.has_permission(_mock_request(method="GET"), EmailOutboxListView()))
        mock_resolver.check_azione.assert_called_with(ANY, "invia_email", cache=ANY)

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_spedire_una_mail_vuole_l_azione_e_non_l_area(self, mock_resolver):
        """Con l'azione si spedisce anche con `config` BLOCCATO (D-30, D-33)."""
        _resolver(mock_resolver, "BLOCCATO")
        mock_resolver.check_azione.return_value = True
        self.assertTrue(self.perm.has_permission(_mock_request(method="POST"), EmailOutboxSendView()))
        mock_resolver.get_livello_area.assert_not_called()
        mock_resolver.check_azione.return_value = False
        self.assertFalse(self.perm.has_permission(_mock_request(method="POST"), EmailOutboxSendView()))

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_la_configurazione_del_resolver_soggetti_si_apre_senza_anagrafiche(self, mock_resolver):
        """Chi apre un drawer in vendite non ha bisogno di `anagrafiche` per il resolver."""
        _resolver(mock_resolver, "BLOCCATO")
        self.assertTrue(self.perm.has_permission(_mock_request(method="GET"), RuoliConfigResolverView()))
        mock_resolver.get_livello_area.assert_not_called()

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_il_log_email_si_legge_senza_nessun_livello_su_config(self, mock_resolver):
        """Le proprie mail le legge chiunque: il perimetro lo tiene la RLS.

        ⚠️ Nello stesso test la controprova sull'outbox: aprire il log non deve
        aver aperto le bozze, che vogliono l'azione `invia_email`.
        """
        _resolver(mock_resolver, "BLOCCATO")
        mock_resolver.check_azione.return_value = False
        self.assertTrue(self.perm.has_permission(_mock_request(method="GET"), EmailLogOperatoreListView()))
        mock_resolver.get_livello_area.assert_not_called()
        self.assertFalse(self.perm.has_permission(_mock_request(method="GET"), EmailOutboxListView()))

    @patch("apps.core.api.permissions.PermissionResolver")
    def test_il_cliente_apre_il_suo_profilo_e_nessun_lookup(self, mock_resolver):
        """Le view vere, con una veste CLIENTE in sessione (Q-PROFILO-1).

        ⚠️ I dipendenti e i parametri sono i dati che un cliente leggeva il
        2026-12-11, prima della decisione.
        """
        _resolver(mock_resolver, "BLOCCATO")
        mock_resolver.get_ruolo_applicativo.return_value = RUOLO_APPLICATIVO_CLIENTE
        for view_cls in (RisorseUmaneLookupView, ParameterSettingsView, RuoliConfigResolverView, *_VIEW_PAGAMENTI):
            with self.subTest(view=view_cls.__name__):
                self.assertFalse(self.perm.has_permission(_mock_request(method="GET"), view_cls()))
        self.assertTrue(self.perm.has_permission(_mock_request(method="GET"), UserProfileView()))
