# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Indirizzo, contatto e conto bancario visti dalle rotte del PADRE, dal
#        percorso reale (URL -> catena dei permessi -> view -> service):
#        - la scheda del soggetto omette i figli BLOCCATI (D-SO-12);
#        - le nascite chiedono la scrittura sui figli, sempre (D-SO-14);
#        - la PATCH del soggetto chiede l'indirizzo solo se il corpo ne porta;
#        - i motivi del cambio di natura non nominano gli indirizzi bloccati;
#        - l'email proposta per l'invito non esce dai contatti bloccati;
#        - le rotte proprie dei figli seguono il figlio e non il soggetto.
# Note: Si mocka la lettura del livello per oggetto e il service/repository:
#       nessun DB. La catena dei permessi e' quella vera.
# ------------------------------------------------------------

"""
Indice test (1..8):
 1. test_la_scheda_passa_al_service_i_figli_bloccati
 2. test_la_nascita_senza_un_figlio_e_403
 3. test_la_patch_senza_indirizzi_non_chiede_l_indirizzo
 4. test_la_patch_con_indirizzi_chiede_l_indirizzo
 5. test_i_motivi_non_nominano_gli_indirizzi_bloccati
 6. test_lo_stato_accessi_dice_al_service_se_legge_i_contatti
 7. test_le_rotte_dei_figli_seguono_il_figlio
 8. test_il_tool_ai_omette_i_figli_bloccati
"""

import json
from unittest.mock import Mock, patch

from apps.anagrafiche.tests.api._ruolo_visibile import ruolo_del_path
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_RISOLUTORE = "apps.core.services.permissions_resolver.PermissionResolver"
_SVC = "apps.anagrafiche.api.views_soggetti.SoggettiService"
_SVC_INVITO = "apps.anagrafiche.api.views_invito_portale.InvitoPortaleService"
_ID = "00000000-0000-0000-0000-000000000001"
_SOGGETTO = f"/api/v1/anagrafiche/soggetti/{_ID}/"

_INDIRIZZO = ("anagrafiche", "indirizzo")
_CONTATTO = ("anagrafiche", "contatto")
_CONTO = ("anagrafiche", "conto_bancario")


class PermessiFigliApiTests(JwtMockedApiTest):

    def setUp(self) -> None:
        super().setUp()
        ruolo_del_path(self)
        # Un operatore con TUTTO ovunque; ogni test abbassa i figli che prova.
        self.livelli: dict[tuple[str, str], str] = {}
        utente = Mock(id=7, pk=7, is_authenticated=True, is_superuser=False)
        for nome, valore in (
            ("is_super_admin", {"return_value": False}),
            ("get_ruolo_applicativo", {"return_value": "OPERATORE"}),
            ("get_area_schema_db", {"return_value": "anagrafiche"}),
            ("area_configurata", {"return_value": True}),
            ("get_emittenti_sr_ids", {"return_value": [1]}),
            ("get_livello_area", {"return_value": "TUTTO"}),
            ("get_livello_oggetto", {"side_effect": self._livello}),
        ):
            self._apri(patch(f"{_RISOLUTORE}.{nome}", **valore))
        self._apri(patch("apps.core.api.permissions.load_user_cache", return_value={}))
        self._apri(patch("apps.core.api.permissions.save_user_cache"))
        self._apri(patch(_AUTH, return_value=(utente, None)))

    def _apri(self, patcher):
        mock = patcher.start()
        self.addCleanup(patcher.stop)
        return mock

    def _livello(self, _user, app_label, model_name, *_args, **_kwargs) -> str:
        return self.livelli.get((app_label, model_name), "TUTTO")

    def _json(self, metodo: str, url: str, corpo: dict):
        return getattr(self.client, metodo)(
            url, data=json.dumps(corpo), content_type="application/json",
        )

    # 1.
    def test_la_scheda_passa_al_service_i_figli_bloccati(self):
        self.livelli = {_INDIRIZZO: "BLOCCATO", _CONTATTO: "LETTURA", _CONTO: "BLOCCATO"}
        with patch(_SVC, autospec=True) as svc:
            svc.return_value.get_soggetto.return_value = {"id": _ID}
            resp = self.client.get(_SOGGETTO)
        self.assertEqual(resp.status_code, 200, resp.content)
        self.assertEqual(
            svc.return_value.get_soggetto.call_args.kwargs["figli_bloccati"],
            frozenset({_INDIRIZZO, _CONTO}),
        )

    # 2. Sempre, anche se il corpo non porta i figli: il corpo qui e' vuoto.
    def test_la_nascita_senza_un_figlio_e_403(self):
        recapiti = (_INDIRIZZO, _CONTATTO)
        casi = [(url, figlio) for figlio in recapiti for url in (
            "/api/v1/anagrafiche/soggetti/",
            "/api/v1/anagrafiche/clienti/",
            "/api/v1/anagrafiche/fornitori/",
            "/api/v1/anagrafiche/vettori/",
            "/api/v1/pagamenti/psp/",
            "/api/v1/anagrafiche/iscrizioni/5/approva/",
        )]
        casi.append((f"{_SOGGETTO}ruoli/", _INDIRIZZO))
        for url, figlio in casi:
            with self.subTest(url=url, figlio=figlio):
                self.livelli = {figlio: "LETTURA"}
                resp = self._json("post", url, {})
                self.assertEqual(resp.status_code, 403, resp.content)
                self.assertEqual(resp.json()["error"]["code"], "E_PERMESSO_NEGATO")

    # 3.
    def test_la_patch_senza_indirizzi_non_chiede_l_indirizzo(self):
        self.livelli = {_INDIRIZZO: "LETTURA"}
        for corpo in ({"cognome": "Rossi"}, {"cognome": "Rossi", "indirizzi": []}):
            with self.subTest(corpo=corpo), patch(_SVC, autospec=True) as svc:
                svc.return_value.update_soggetto.return_value = {"updated": True}
                resp = self._json("patch", _SOGGETTO, corpo)
                self.assertEqual(resp.status_code, 200, resp.content)
                svc.return_value.update_soggetto.assert_called_once()

    # 4.
    def test_la_patch_con_indirizzi_chiede_l_indirizzo(self):
        self.livelli = {_INDIRIZZO: "LETTURA"}
        for corpo in ({"indirizzi": [{"x": 1}]}, {"indirizzi_ruoli": [{"x": 1}]}):
            with self.subTest(corpo=corpo), patch(_SVC, autospec=True) as svc:
                resp = self._json("patch", _SOGGETTO, corpo)
                self.assertEqual(resp.status_code, 403, resp.content)
                self.assertEqual(resp.json()["error"]["code"], "E_PERMESSO_NEGATO")
                svc.return_value.update_soggetto.assert_not_called()

    # 5.
    def test_i_motivi_non_nominano_gli_indirizzi_bloccati(self):
        for livello, attesi in (("LETTURA", [{"tipo": "RES"}]), ("BLOCCATO", [])):
            with self.subTest(livello=livello), patch(_SVC, autospec=True) as svc:
                self.livelli = {_INDIRIZZO: livello}
                svc.return_value.motivi_cambio_natura.return_value = {
                    "motivi": [{"codice": "X"}], "indirizzi_mancanti": [{"tipo": "RES"}],
                }
                resp = self._json("post", f"{_SOGGETTO}cambio-natura/motivi/", {})
                self.assertEqual(resp.status_code, 200, resp.content)
                self.assertEqual(resp.json()["data"]["indirizzi_mancanti"], attesi)
                self.assertEqual(resp.json()["data"]["motivi"], [{"codice": "X"}])

    # 6.
    def test_lo_stato_accessi_dice_al_service_se_legge_i_contatti(self):
        casi = (
            ("/api/v1/anagrafiche/clienti/5/stato-accessi/", "get_stato_accessi_cliente"),
            ("/api/v1/anagrafiche/fornitori/5/stato-accessi/", "get_stato_accessi_fornitore"),
        )
        for livello, legge in (("LETTURA", True), ("BLOCCATO", False)):
            for url, metodo in casi:
                with self.subTest(url=url, livello=livello), patch(_SVC_INVITO, autospec=True) as svc:
                    self.livelli = {_CONTATTO: livello}
                    getattr(svc.return_value, metodo).return_value = {"portale": []}
                    resp = self.client.get(url)
                    self.assertEqual(resp.status_code, 200, resp.content)
                    self.assertIs(
                        getattr(svc.return_value, metodo).call_args.kwargs["legge_contatti"], legge,
                    )

    # 7. Il soggetto resta a TUTTO: le rotte del figlio chiudono lo stesso.
    def test_le_rotte_dei_figli_seguono_il_figlio(self):
        casi = (
            (_INDIRIZZO, f"{_SOGGETTO}indirizzi/"),
            (_INDIRIZZO, "/api/v1/anagrafiche/ruoli/10/indirizzi/"),
            (_CONTATTO, f"{_SOGGETTO}contatti/"),
            (_CONTATTO, "/api/v1/anagrafiche/ruoli/10/contatti/"),
        )
        for figlio, url in casi:
            with self.subTest(url=url):
                self.livelli = {figlio: "BLOCCATO"}
                self.assertEqual(self.client.get(url).status_code, 403)
                self.livelli = {figlio: "LETTURA"}
                self.assertEqual(self._json("post", url, {}).status_code, 403)

    # 8. L'assistente risponde come la rotta gemella.
    def test_il_tool_ai_omette_i_figli_bloccati(self):
        from apps.ai_assistant.tools.anagrafiche_tools import DettaglioSoggettoTool

        self.livelli = {_CONTATTO: "BLOCCATO"}
        richiesta = Mock(user=Mock(id=7), _permessi_cache=None)
        with patch(
            "apps.anagrafiche.services.soggetti_service.SoggettiService", autospec=True,
        ) as svc:
            svc.return_value.get_soggetto.return_value = {"id": _ID}
            DettaglioSoggettoTool().execute({"soggetto_id": _ID}, richiesta)
        self.assertEqual(
            svc.return_value.get_soggetto.call_args.kwargs["figli_bloccati"],
            frozenset({_CONTATTO}),
        )
