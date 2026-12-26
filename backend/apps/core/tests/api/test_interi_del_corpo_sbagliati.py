# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Un intero del corpo JSON col TIPO sbagliato (lista, oggetto) e' un 400
#        sul campo, non un guasto. Dal 2026-12-25 un `TypeError` e' un 500 (B-10
#        di brief-be-fe-db-verifica-sicurezza-2026-12): gli endpoint che
#        facevano `int(payload...)` contavano sul 400 di prima, e ora leggono
#        l'intero col building block (`optional_int`, `require_positive_int`).
# Note: nessun DB: il rifiuto arriva prima del service. Dove il service si
#       chiama lo stesso, e' un mock.
# ------------------------------------------------------------
"""
Indice test eseguiti:
1) test_un_tipo_sbagliato_e_un_400_sul_campo — un endpoint per riga
2) test_la_sequenza_nulla_vale_zero — `null` come assente, prima era un errore
3) test_unita_di_misura_vuota_nell_anteprima — `""` resta «nessuna»
4) test_reparto_dell_operatore_di_tipo_sbagliato
5) test_codici_del_titolo_iva_di_tipo_sbagliato
"""
from __future__ import annotations

from typing import Any
from unittest.mock import MagicMock, Mock, patch

from apps.amm_software.services.amm_software_service import AmmSoftwareService
from apps.anagrafiche.services.titoli_iva_service import TitoliIvaService
from apps.core.services.service_errors import ServiceError
from apps.core.tests._helpers.jwt_mock import JwtMockedApiTest

_AUTH = "rest_framework_simplejwt.authentication.JWTAuthentication.authenticate"
_UUID = "00000000-0000-0000-0000-000000000001"

# (url, corpo valido senza il campo, campo)
_CASI: tuple[tuple[str, dict[str, Any], str], ...] = (
    ("/api/v1/pratiche/1/flussi/", {"template_flusso_id": 1}, "sequenza"),
    ("/api/v1/pratiche/definizioni/1/fork/", {}, "emittente_fiscale_id"),
    ("/api/v1/vendite/iva/resolve/", {"articolo_id": _UUID, "documento_tipo": "PREVENTIVO"}, "documento_id"),
    ("/api/v1/vendite/preventivi/", {}, "utility_id"),
    ("/api/v1/vendite/contratti/1/righe/preview-componenti/", {"articolo_id": _UUID}, "uom_operativa_id"),
    ("/api/v1/vendite/offerte/1/eccezioni/preview-componenti/", {"articolo_id": _UUID}, "uom_operativa_id"),
    ("/api/v1/vendite/preventivi/1/righe/suggerisci-prezzo/", {"articolo_id": _UUID}, "uom_id"),
)


@patch(_AUTH, return_value=(Mock(), None))
class InteriDelCorpoSbagliatiTests(JwtMockedApiTest):
    come_super_admin = True

    def _errore(self, url: str, corpo: dict[str, Any]) -> tuple[int, list[str] | None]:
        r = self.client.post(url, corpo, content_type="application/json")
        return r.status_code, r.json().get("error", {}).get("fields")

    def test_un_tipo_sbagliato_e_un_400_sul_campo(self, _auth) -> None:
        for sbagliato in ([1], {"a": 1}):
            for url, corpo, campo in _CASI:
                with self.subTest(url=url, sbagliato=sbagliato):
                    self.assertEqual(self._errore(url, {**corpo, campo: sbagliato}), (400, [campo]))
            with self.subTest("riga da evadere", sbagliato=sbagliato):
                self.assertEqual(
                    self._errore(
                        "/api/v1/vendite/ordini/1/genera-ddt/", {"righe": [{"ordine_riga_id": sbagliato}]},
                    ),
                    (400, ["ordine_riga_id"]),
                )

    @patch("apps.pratiche.api.views.pratiche_service.crea_flusso", return_value=5)
    def test_la_sequenza_nulla_vale_zero(self, crea, _auth) -> None:
        r = self.client.post(
            "/api/v1/pratiche/1/flussi/", {"template_flusso_id": 1, "sequenza": None},
            content_type="application/json",
        )
        self.assertEqual(r.status_code, 200, r.content)
        self.assertEqual(crea.call_args.kwargs["sequenza"], 0)

    @patch("apps.vendite.api.views_offerte.OfferteService")
    @patch("apps.vendite.api.views_contratti.ContrattiService")
    def test_unita_di_misura_vuota_nell_anteprima(self, contratti, offerte, _auth) -> None:
        contratti.return_value.preview_componenti_riga.return_value = []
        offerte.return_value.preview_componenti_eccezione.return_value = []
        for url, metodo in (
            (_CASI[4][0], contratti.return_value.preview_componenti_riga),
            (_CASI[5][0], offerte.return_value.preview_componenti_eccezione),
        ):
            for grezzo, atteso in (("", None), (None, None), ("7", 7)):
                with self.subTest(url=url, grezzo=grezzo):
                    r = self.client.post(
                        url, {"articolo_id": _UUID, "uom_operativa_id": grezzo}, content_type="application/json",
                    )
                    self.assertEqual(r.status_code, 200, r.content)
                    self.assertEqual(metodo.call_args.kwargs["uom_operativa_id"], atteso)

    def test_reparto_dell_operatore_di_tipo_sbagliato(self, _auth) -> None:
        servizio = AmmSoftwareService()
        servizio._repo = MagicMock()
        with self.assertRaises(ServiceError) as ctx:
            servizio.create_operatore({
                "soggetto_id": _UUID, "username": "u", "email": "u@a.it",
                "qualifica_id": 1, "unita_organizzativa_id": [1],
            })
        self.assertEqual(ctx.exception.context["field"], "unita_organizzativa_id")
        servizio._repo.crea_operatore.assert_not_called()

    def test_codici_del_titolo_iva_di_tipo_sbagliato(self, _auth) -> None:
        servizio = TitoliIvaService.__new__(TitoliIvaService)
        for campo, gesto in (
            ("ambito", lambda: servizio._normalizza_titolo({"ambito": ["TUTTO"]})),
            ("livello", lambda: TitoliIvaService._normalizza_ambito({"livello": ["ARTICOLO"]})),
        ):
            with self.subTest(campo), self.assertRaises(ServiceError) as ctx:
                gesto()
            self.assertEqual(ctx.exception.context["field"], campo)
