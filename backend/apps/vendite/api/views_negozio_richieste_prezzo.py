# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le richieste di prezzo del negozio dell'area clienti, per l'operatore:
#        `/api/v1/vendite/negozio/richieste-prezzo/`.
# Note: ⭐ Sta sotto l'area vendite perche' il permesso sul negozio e' quello delle
#       vendite (P-23 di brief-negozio-area-clienti). Decidere, e far ripartire
#       l'avviso, chiede l'azione `prezzo_override_manuale`, la stessa che
#       pretendono i verbi.
# ------------------------------------------------------------
from __future__ import annotations

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import get_scope_user_id, handle_post_json
from apps.core.api.openapi_params import (
    param_ricerca_full,
    parametri_finestra,
    parametri_ordinamento,
)
from apps.core.api.payload_validators import parse_list_params, qp_str_upper
from apps.core.api.schema_da_contratto import Tipi, data, decimale, schema_da_contratto, testo
from apps.core.api.success_responses import success_response
from apps.vendite.db.negozio_richieste_prezzo_repository import RICHIESTE_PREZZO_ORDER_COLS
from apps.vendite.services._approvazioni_prezzo_constants import AZIONE_OVERRIDE_PREZZO
from apps.vendite.services.negozio_richieste_prezzo_service import (
    CHIAVI_RIFIUTO,
    CHIAVI_RISPOSTA,
    STATI_RICHIESTA,
    NegozioRichiestePrezzoService,
)

_TIPI: Tipi = {"prezzo": (decimale, False), "valido_fino": (data, False), "motivo": (testo, False)}


def _risposta(nome: str) -> dict:
    return {200: inline_serializer(name=nome, fields={"data": serializers.DictField()})}


class ApiNegozioRichiestePrezzoList(DomainAPIView):
    """GET: la coda delle richieste di prezzo."""

    area_funzionale = "vendite"
    lista_codice = "shop.richieste_prezzo"

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            OpenApiParameter(
                name="stato", type=str, required=False,
                description=" | ".join(STATI_RICHIESTA) + " (assente = tutte)",
            ),
            *parametri_finestra(),
            *parametri_ordinamento(RICHIESTE_PREZZO_ORDER_COLS),
        ],
        responses=_risposta("NegozioRichiestePrezzoListResp"),
    )
    def get(self, request: Request) -> JsonResponse:
        p = parse_list_params(request.query_params, default_order="prezzo_chiesto_at")
        return success_response(NegozioRichiestePrezzoService().list_richieste(
            auth_user_id=get_scope_user_id(request),
            stato=qp_str_upper(request.query_params.get("stato")),
            **p,
        ))


class ApiNegozioRichiestaPrezzoRispondi(DomainAPIView):
    """POST: da' il prezzo chiesto dal cliente."""

    area_funzionale = "vendite"
    post_permission = AZIONE_OVERRIDE_PREZZO

    @extend_schema(
        request=schema_da_contratto(
            "NegozioRichiestaPrezzoRispondiReq", CHIAVI_RISPOSTA, tipi=_TIPI, obbligatorie=CHIAVI_RISPOSTA,
        ),
        responses=_risposta("NegozioRichiestaPrezzoRispondiResp"),
    )
    def post(self, request: Request, riga_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda corpo: NegozioRichiestePrezzoService().rispondi(riga_id, corpo),
        )


class ApiNegozioRichiestaPrezzoRifiuta(DomainAPIView):
    """POST: rifiuta la richiesta, col motivo."""

    area_funzionale = "vendite"
    post_permission = AZIONE_OVERRIDE_PREZZO

    @extend_schema(
        request=schema_da_contratto(
            "NegozioRichiestaPrezzoRifiutaReq", CHIAVI_RIFIUTO, tipi=_TIPI, obbligatorie=CHIAVI_RIFIUTO,
        ),
        responses=_risposta("NegozioRichiestaPrezzoRifiutaResp"),
    )
    def post(self, request: Request, riga_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda corpo: NegozioRichiestePrezzoService().rifiuta(riga_id, corpo),
        )


class ApiNegozioRichiestaPrezzoRipartiAvviso(DomainAPIView):
    """POST: fa ripartire l'avviso per mail rimasto fallito."""

    area_funzionale = "vendite"
    post_permission = AZIONE_OVERRIDE_PREZZO

    @extend_schema(request=None, responses=_risposta("NegozioRichiestaPrezzoRipartiAvvisoResp"))
    def post(self, request: Request, riga_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda _corpo: NegozioRichiestePrezzoService().riparti_avviso(riga_id),
        )
