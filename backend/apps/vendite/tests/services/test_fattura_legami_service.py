# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il pannello dei legami della fattura (get_fattura_legami, GET
#        /vendite/fatture/<id>/legami/; brief-db-fattura-numerata-non-inviata
#        §7, K-3): il cancello della testata, il trasporto delle risposte del
#        DB senza ricalcolo, e il binding del lettore sul DB vero.
#
# Indice test:
#   1. test_id_non_valido
#   2. test_legami_non_letti_se_testata_none: 404, e la funzione non si chiama
#   3. test_scope_propagato_alla_testata
#   4. test_le_risposte_del_db_si_trasportano: i contatori contano le risposte
#      arrivate, anche quando contraddicono cio' che `chi_disfa` farebbe
#      pensare (il pannello non ha una sua regola)
#   5. test_nessun_legame_non_e_un_errore
#   6. test_api_risponde_la_forma_del_service
#   7. test_il_lettore_gira_sul_db_vero (opt-in ZEROERP_TEST_DB_E2E=1): la
#      SELECT nomina colonne che la funzione da' davvero
#   8. test_uscita_dal_lotto_gira_sul_db_vero (opt-in): idem per la lettura
#      della bozza vuota uscita dal lotto (K-15)
# ------------------------------------------------------------
from unittest import TestCase
from unittest.mock import Mock, patch

from django.test import Client

from apps.core.services.service_errors import ServiceError
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest
from apps.core.tests.db_e2e import richiedi_db_provvisto
from apps.vendite.db.vendite_repository import VenditeRepository
from apps.vendite.services.vendite_service import get_fattura_legami

_REPO = "apps.vendite.services.vendite_service.VenditeRepository"
_AUTH = patch(
    "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate",
    return_value=(Mock(), None),
)


def _riga(tipo: str, *, chi_disfa: str, ferma_pulizia: bool, ferma_recupero: bool) -> dict:
    return {
        "tipo": tipo, "famiglia": "ATTO_DI_PASSO", "descrizione": tipo.lower(),
        "tabella": "vendite.fatture", "record_id": 1, "tramite_id": None,
        "stato": None, "controparte_fattura_id": None,
        "controparte_numero_documento": None, "controparte_stato": None,
        "nel_gruppo": False, "chi_disfa": chi_disfa, "come_si_disfa": "—",
        "ferma_pulizia": ferma_pulizia, "ferma_recupero": ferma_recupero,
    }


class FatturaLegamiServiceTests(TestCase):
    # 1.
    def test_id_non_valido(self) -> None:
        with self.assertRaises(ServiceError) as ctx:
            get_fattura_legami(fattura_id=0, auth_user_id=7)
        self.assertEqual(ctx.exception.code, "E_VENDITE_VALIDATION")

    # 2. La funzione legge sotto la RLS: su una fattura fuori scope direbbe
    #    «nessun legame», che non e' «non la vedi».
    @patch(_REPO, autospec=True)
    def test_legami_non_letti_se_testata_none(self, repo_cls) -> None:
        repo = repo_cls.return_value
        repo.get_fattura_testata.return_value = None
        with self.assertRaises(ServiceError) as ctx:
            get_fattura_legami(fattura_id=7, auth_user_id=7)
        self.assertEqual(ctx.exception.code, "E_FATTURA_NON_TROVATA")
        repo.list_fattura_legami.assert_not_called()

    # 3.
    @patch(_REPO, autospec=True)
    def test_scope_propagato_alla_testata(self, repo_cls) -> None:
        repo = repo_cls.return_value
        repo.get_fattura_testata.return_value = {"id": 7}
        repo.list_fattura_legami.return_value = []
        get_fattura_legami(fattura_id=7, auth_user_id=99)
        repo.get_fattura_testata.assert_called_once_with(7, auth_user_id=99)
        repo.list_fattura_legami.assert_called_once_with(7)

    # 4. ⛔ Nessuna regola qui: una riga con `chi_disfa` che «non dovrebbe»
    #    fermare ma che il DB dice ferma si conta come ferma, e viceversa.
    @patch(_REPO, autospec=True)
    def test_le_risposte_del_db_si_trasportano(self, repo_cls) -> None:
        righe = [
            _riga("RIGA", chi_disfa="CASCATA", ferma_pulizia=True, ferma_recupero=False),
            _riga("INCASSO", chi_disfa="NON_DA_QUI", ferma_pulizia=False, ferma_recupero=False),
            _riga("NUMERO", chi_disfa="RECUPERO", ferma_pulizia=True, ferma_recupero=True),
        ]
        repo = repo_cls.return_value
        repo.get_fattura_testata.return_value = {"id": 7}
        repo.list_fattura_legami.return_value = righe
        data = get_fattura_legami(fattura_id=7, auth_user_id=7)
        self.assertEqual(
            (data["fattura_id"], data["legami"], data["fermano_pulizia"], data["fermano_recupero"]),
            (7, 3, 2, 1),
        )
        self.assertEqual(data["righe"], righe)

    # 5.
    @patch(_REPO, autospec=True)
    def test_nessun_legame_non_e_un_errore(self, repo_cls) -> None:
        repo = repo_cls.return_value
        repo.get_fattura_testata.return_value = {"id": 7}
        repo.list_fattura_legami.return_value = []
        data = get_fattura_legami(fattura_id=7, auth_user_id=7)
        self.assertEqual((data["legami"], data["righe"]), (0, []))


class FatturaLegamiApiTests(JwtMockedApiTest):
    come_super_admin = True

    # 6.
    @_AUTH
    @patch(_REPO, autospec=True)
    def test_api_risponde_la_forma_del_service(self, repo_cls, _auth) -> None:
        repo = repo_cls.return_value
        repo.get_fattura_testata.return_value = {"id": 7}
        repo.list_fattura_legami.return_value = [
            _riga("NUMERO", chi_disfa="RECUPERO", ferma_pulizia=True, ferma_recupero=False),
        ]
        resp = Client().get("/api/v1/vendite/fatture/7/legami/")
        self.assertEqual(resp.status_code, 200, resp.content)
        data = resp.json()["data"]
        self.assertEqual((data["legami"], data["fermano_pulizia"], data["fermano_recupero"]), (1, 1, 0))
        self.assertEqual(data["righe"][0]["tipo"], "NUMERO")


class FatturaLegamiDbTests(TestCase):
    @classmethod
    def setUpClass(cls) -> None:
        super().setUpClass()
        richiedi_db_provvisto()

    # 7. Un mock non vede una colonna rinominata: la SELECT si esegue davvero.
    #    Un id che non esiste da' il gruppo vuoto, e basta a provare il binding.
    def test_il_lettore_gira_sul_db_vero(self) -> None:
        self.assertEqual(VenditeRepository().list_fattura_legami(-1), [])

    # 8.
    def test_uscita_dal_lotto_gira_sul_db_vero(self) -> None:
        self.assertIsNone(VenditeRepository().get_fattura_uscita_dal_lotto(-1))
