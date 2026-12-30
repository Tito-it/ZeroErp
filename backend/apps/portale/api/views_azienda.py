# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'azienda che concede l'accesso all'area clienti, per la barra in
#        alto: il nome e il logo (`/api/v1/portale/azienda/`).
# Note: ⭐ L'azienda viene dalla veste della sessione, mai dalla richiesta. Se
#       il logo si vede lo dice la row level security della tabella.
# ------------------------------------------------------------

from __future__ import annotations

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.anagrafiche.services.soggetti_immagini_service import SoggettiImmaginiService
from apps.core.api.base_views import PortaleAPIView
from apps.core.api.risposta_miniatura import etag_noti, risposta_miniatura
from apps.core.api.success_responses import success_response


class AziendaDellAreaView(PortaleAPIView):
    """GET: il nome dell'azienda e l'impronta del suo logo."""

    @extend_schema(responses={200: inline_serializer(
        name="PortaleAziendaResponse",
        fields={"data": inline_serializer(
            name="PortaleAziendaData",
            fields={
                "nome": serializers.CharField(),
                "immagine_sha256": serializers.CharField(allow_null=True),
            },
        )},
    )})
    def get(self, request: Request) -> JsonResponse:
        azienda = SoggettiImmaginiService().azienda_della_sessione()
        return success_response({
            "nome": azienda["nome"], "immagine_sha256": azienda["immagine_sha256"],
        })


class AziendaDellAreaLogoView(PortaleAPIView):
    """GET: la miniatura del logo dell'azienda."""

    @extend_schema(responses={200: bytes, 304: None})
    # Scopo: la miniatura PNG, con `ETag`; 404 se l'azienda non ha un logo.
    def get(self, request: Request) -> HttpResponse:
        service = SoggettiImmaginiService()
        return risposta_miniatura(service.miniatura(
            service.azienda_della_sessione()["soggetto_id"], etag_noti=etag_noti(request),
        ))
