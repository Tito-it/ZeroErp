# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte dell'immagine del soggetto (brief-db-be-fe-immagine-del-
#        soggetto §4.2). Tre porte sullo stesso service:
#        - `soggetti/<id>/immagine/`: di un soggetto qualunque, col livello
#          sul soggetto come il resto della sua scheda;
#        - `immagine-propria/`: di chi e' collegato, dalla sessione;
#        - `emittenti-fiscali/<id>/logo/`: di un'azienda in cui si lavora.
# Note: ⭐ Le ultime due non chiedono l'area anagrafiche: la barra in alto la
#       vede ogni operatore. Chi scrive lo decide comunque il verbo del DB.
# ------------------------------------------------------------

from __future__ import annotations

from uuid import UUID

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.parsers import MultiPartParser
from rest_framework.request import Request

from apps.anagrafiche.services.soggetti_immagini_service import SoggettiImmaginiService
from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import utente_autenticato_id
from apps.core.api.risposta_miniatura import etag_noti, risposta_miniatura
from apps.core.api.success_responses import success_response

_CARICA_REQUEST = {
    "multipart/form-data": inline_serializer(
        name="SoggettoImmagineRequest", fields={"file": serializers.FileField()},
    )
}
_RESPONSE = {
    200: inline_serializer(
        name="SoggettoImmagineResponse",
        fields={
            "data": inline_serializer(
                name="SoggettoImmagineData",
                fields={"immagine_sha256": serializers.CharField(allow_null=True)},
            ),
        },
    )
}


# Scopo: le tre operazioni, uguali per un soggetto qualunque e per il proprio:
#        cambia solo di chi e' l'immagine (`_soggetto`).
class _ImmagineBaseView(DomainAPIView):
    parser_classes = [MultiPartParser]

    def _soggetto(self) -> str:
        raise NotImplementedError

    @extend_schema(responses={200: bytes, 304: None})
    # Scopo: la miniatura PNG, con `ETag`.
    def get(self, request: Request, **_kwargs) -> HttpResponse:
        return risposta_miniatura(
            SoggettiImmaginiService().miniatura(self._soggetto(), etag_noti=etag_noti(request))
        )

    @extend_schema(request=_CARICA_REQUEST, responses=_RESPONSE)
    # Scopo: carica l'immagine, o sostituisce quella che c'e'.
    def put(self, request: Request, **_kwargs) -> JsonResponse:
        return success_response(
            SoggettiImmaginiService().imposta(self._soggetto(), request.FILES.get("file"))
        )

    @extend_schema(responses=_RESPONSE)
    # Scopo: toglie l'immagine.
    def delete(self, request: Request, **_kwargs) -> JsonResponse:
        return success_response(SoggettiImmaginiService().togli(self._soggetto()))


class SoggettoImmagineView(_ImmagineBaseView):
    """GET / PUT / DELETE dell'immagine di un soggetto."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")

    def _soggetto(self) -> str:
        soggetto_id: UUID = self.kwargs["soggetto_id"]
        return str(soggetto_id)


class ImmaginePropriaView(_ImmagineBaseView):
    """GET / PUT / DELETE dell'immagine di chi e' collegato."""

    skip_area_check = True
    # Su se' stessi: il cliente vede la propria. Cambiarla e' del solo
    # operatore, e lo dice il verbo.
    ogni_veste = True

    def _soggetto(self) -> str:
        return SoggettiImmaginiService().soggetto_della_sessione()


class EmittenteLogoView(DomainAPIView):
    """GET del logo di un'azienda nel perimetro dell'operatore."""

    skip_area_check = True

    @extend_schema(responses={200: bytes, 304: None})
    # Scopo: la miniatura del logo; fuori perimetro 404, prima dell'`ETag`.
    def get(self, request: Request, emittente_fiscale_id: int) -> HttpResponse:
        service = SoggettiImmaginiService()
        soggetto_id = service.soggetto_dell_azienda(
            utente_autenticato_id(request), emittente_fiscale_id,
        )
        return risposta_miniatura(service.miniatura(soggetto_id, etag_noti=etag_noti(request)))
