# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API views contatti a livello ruolo — CRUD contatti
#        con soggetto_ruolo_id. Le letture e le scritture stanno in
#        `SoggettiService` (dal 2026-12-02 anche la lista e la cancellazione,
#        che prima avevano l'SQL qui).
# ------------------------------------------------------------

from __future__ import annotations

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.success_responses import success_response
from apps.core.api.payload_validators import corpo_oggetto, qp_int_optional
from apps.anagrafiche.api.figli_ruolo import FigliDelRuoloAPIView
from apps.anagrafiche.services.soggetti_service import SoggettiService


# =================================================================
# Contatti ruolo — lista + crea
# =================================================================

class RuoloContattiView(FigliDelRuoloAPIView):
    """GET lista contatti del ruolo, POST crea contatto per il ruolo."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "contatto")

    @extend_schema(
        parameters=[
            OpenApiParameter(name="istanza_utility_id", type=int, required=False),
        ],
        responses={200: inline_serializer(name="RuoloContattiListResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista contatti con cascata a 3 livelli per tipo_contatto_id
    #        (`SoggettiService.get_contatti_ruolo`):
    #        1. Contatti ruolo + istanza specifica → VINCE (fonte='istanza')
    #        2. Contatti ruolo + istanza NULL      → fallback ruolo (fonte='ruolo')
    #           mostrati solo se tipo non coperto dal livello 1
    #        3. Contatti soggetto (ruolo NULL)      → fallback soggetto (fonte='soggetto')
    #           mostrati solo se tipo non coperto dai livelli 1 e 2
    #        Query param opzionale: istanza_utility_id (se assente, nessun filtro istanza).
    def get(self, request: Request, soggetto_ruolo_id: int) -> JsonResponse:
        # BB `qp_int_optional`: vuoto = assente, un non intero e' un 400 (fino al
        # 2026-10-09 `int()` grezzo, cioe' un 500).
        istanza_utility_id = qp_int_optional(
            request.query_params.get("istanza_utility_id"), "istanza_utility_id",
        )
        return success_response(
            SoggettiService().get_contatti_ruolo(soggetto_ruolo_id, istanza_utility_id)
        )

    @extend_schema(
        request=inline_serializer(name="RuoloContattoCreateReq", fields={
            "nominativo": serializers.CharField(),
            "email": serializers.CharField(required=False),
            "telefono": serializers.CharField(required=False),
            "tipo_contatto_id": serializers.IntegerField(),
            "istanza_utility_id": serializers.IntegerField(required=False),
        }),
        responses={200: inline_serializer(name="RuoloContattoCreateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Crea contatto associato al ruolo (`SoggettiService.create_contatto_ruolo`).
    def post(self, request: Request, soggetto_ruolo_id: int) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().create_contatto_ruolo(soggetto_ruolo_id, p),
        )


# =================================================================
# Contatto ruolo — dettaglio (PATCH, DELETE)
# =================================================================

class RuoloContattiDetailView(FigliDelRuoloAPIView):
    """PATCH aggiorna, DELETE elimina contatto del ruolo."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "contatto")

    @extend_schema(
        request=inline_serializer(name="RuoloContattoUpdateReq", fields={
            "nominativo": serializers.CharField(required=False),
            "email": serializers.CharField(required=False),
        }),
        responses={200: inline_serializer(name="RuoloContattoUpdateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Aggiorna contatto con ownership check sul ruolo.
    def patch(self, request: Request, soggetto_ruolo_id: int, contatto_id: int) -> JsonResponse:
        # Dal service (2026-09-26): e' li' che si validano le chiavi del payload.
        return success_response(
            SoggettiService().update_contatto_ruolo(soggetto_ruolo_id, contatto_id, corpo_oggetto(request))
        )

    @extend_schema(
        responses={200: inline_serializer(name="RuoloContattoDeleteResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Elimina contatto con ownership check sul ruolo
    #        (`SoggettiService.delete_contatto_ruolo`).
    def delete(self, request: Request, soggetto_ruolo_id: int, contatto_id: int) -> JsonResponse:
        return success_response(
            SoggettiService().delete_contatto_ruolo(soggetto_ruolo_id, contatto_id)
        )


# =================================================================
# Contatto ruolo — predefinito (POST, azione)
# =================================================================

class RuoloContattoPredefinitoView(FigliDelRuoloAPIView):
    """POST rende il contatto del ruolo il predefinito del suo contesto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "contatto")

    @extend_schema(
        request=None,
        responses={200: inline_serializer(name="RuoloContattoPredefinitoResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: «Rendi predefinito» (`SoggettiService.rendi_predefinito_contatto_ruolo`):
    #        il predefinito di prima nel contesto (ruolo, istanza) perde il
    #        segno da se' (DB). Corpo vuoto; serve l'Idempotency-Key.
    def post(self, request: Request, soggetto_ruolo_id: int, contatto_id: int) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda _p: SoggettiService().rendi_predefinito_contatto_ruolo(
                soggetto_ruolo_id, contatto_id,
            ),
        )
