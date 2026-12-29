# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API admin della matrice utility / tipi di listino
#        (config.listini_tipologie_utilities): tutte le coppie in una lettura,
#        e l'accensione o lo spegnimento di una. Riservate al SUPER_ADMIN.
# Note: ⭐ Non e' una lista configurabile: e' una matrice limitata dal catalogo
#       (utility per tipi di listino), consegnata intera e senza paginazione
#       (frontend-standards §«Regola zero della lista», eccezioni).
# ------------------------------------------------------------

from __future__ import annotations

from django.http import JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.config.services.utilities_tipi_listino_service import (
    UtilitiesTipiListinoService,
)
from apps.core.api.base_views import AdminAPIView
from apps.core.api.payload_validators import corpo_oggetto
from apps.core.api.success_responses import success_response
from apps.core.services.list_helpers import collezione_completa


class UtilitiesTipiListinoView(AdminAPIView):
    """GET tutte le coppie utility / tipo di listino (admin only)."""

    @extend_schema(
        responses={200: inline_serializer(
            name="ConfigUtilitiesTipiListinoListResp",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: La matrice intera, comprese le coppie mai scritte (`id` null).
    def get(self, request: Request) -> JsonResponse:
        del request
        return success_response(
            collezione_completa(UtilitiesTipiListinoService().list_coppie()),
        )


class UtilitiesTipiListinoCoppiaView(AdminAPIView):
    """PUT stato di una coppia utility / tipo di listino (admin only)."""

    @extend_schema(
        request=inline_serializer(
            name="ConfigUtilitiesTipiListinoPutReq",
            fields={"attivo": serializers.BooleanField()},
        ),
        responses={200: inline_serializer(
            name="ConfigUtilitiesTipiListinoPutResp",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: Ammette o spegne il tipo di listino per l'utility. PUT sulla chiave
    #        naturale: crea la coppia se manca, e ripeterla non cambia niente.
    def put(self, request: Request, utility_id: int, tipologia_id: int) -> JsonResponse:
        return success_response(
            UtilitiesTipiListinoService().imposta_coppia(
                utility_id, tipologia_id, corpo_oggetto(request),
            ),
        )
