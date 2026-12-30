# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte delle immagini e dei testi di un articolo
#        (brief-negozio-area-clienti §13.4 richiesta 6), sotto
#        `articoli/<id>/immagini/` e `articoli/<id>/testi/`.
# Note: ⭐ Ogni scrittura risponde con l'elenco riletto: l'ordine e la principale
#       li decide il DB, e una riga sola non li direbbe.
# ------------------------------------------------------------

from __future__ import annotations

from uuid import UUID

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.parsers import MultiPartParser
from rest_framework.request import Request

from apps.catalogo.services.articoli_contenuti_service import TESTO_MAX, ArticoliContenutiService
from apps.core.api.base_views import DomainAPIView
from apps.core.api.payload_validators import corpo_oggetto
from apps.core.api.risposta_miniatura import etag_noti, risposta_miniatura
from apps.core.api.success_responses import success_response


def _elenco(nome: str, campi: dict[str, serializers.Field]) -> serializers.Serializer:
    return inline_serializer(
        name=f"{nome}Response",
        fields={
            "data": inline_serializer(
                name=f"{nome}Data",
                fields={
                    "count": serializers.IntegerField(),
                    "results": inline_serializer(name=f"{nome}Item", many=True, fields=campi),
                },
            ),
        },
    )


_IMMAGINI = _elenco("ArticoloImmagini", {
    "id": serializers.IntegerField(),
    "ordine": serializers.IntegerField(),
    "principale": serializers.BooleanField(),
    "file_name": serializers.CharField(),
    "file_size_bytes": serializers.IntegerField(),
    "sha256": serializers.CharField(),
})
_TESTI = _elenco("ArticoloTesti", {
    "id": serializers.IntegerField(),
    "descrizione": serializers.CharField(),
    "ordine": serializers.IntegerField(),
    "attivo": serializers.BooleanField(),
})


def _testo_request(nome: str, *, obbligatorio: bool) -> serializers.Serializer:
    return inline_serializer(name=nome, fields={
        "descrizione": serializers.CharField(required=obbligatorio, max_length=TESTO_MAX),
        "ordine": serializers.IntegerField(required=False, allow_null=True),
        "attivo": serializers.BooleanField(required=False, allow_null=True),
    })


class _ContenutiBaseView(DomainAPIView):
    area_funzionale = "catalogo"
    model_permission = ("catalogo", "articolo")


class ApiArticoloImmagini(_ContenutiBaseView):
    """GET dell'elenco, POST di un'immagine nuova (multipart, campo `file`)."""

    parser_classes = [MultiPartParser]

    @extend_schema(responses=_IMMAGINI)
    def get(self, request: Request, articolo_id: UUID) -> JsonResponse:
        return success_response(ArticoliContenutiService().list_immagini(str(articolo_id)))

    @extend_schema(
        request={"multipart/form-data": inline_serializer(
            name="ArticoloImmagineRequest", fields={"file": serializers.FileField()},
        )},
        responses={201: _IMMAGINI},
    )
    # Scopo: l'immagine va in coda; la prima di un articolo e' la principale.
    def post(self, request: Request, articolo_id: UUID) -> JsonResponse:
        return success_response(
            ArticoliContenutiService().aggiungi_immagine(str(articolo_id), request.FILES.get("file")),
            status=201,
        )


class ApiArticoloImmaginiOrdine(_ContenutiBaseView):
    """PUT dell'ordine di tutte le immagini e della principale."""

    @extend_schema(
        request=inline_serializer(name="ArticoloImmaginiOrdineRequest", fields={
            "immagine_ids": serializers.ListField(child=serializers.IntegerField()),
            "principale_id": serializers.IntegerField(required=False, allow_null=True),
        }),
        responses=_IMMAGINI,
    )
    def put(self, request: Request, articolo_id: UUID) -> JsonResponse:
        return success_response(
            ArticoliContenutiService().ordina_immagini(str(articolo_id), corpo_oggetto(request))
        )


class ApiArticoloImmagine(_ContenutiBaseView):
    """DELETE di un'immagine."""

    @extend_schema(responses=_IMMAGINI)
    def delete(self, request: Request, articolo_id: UUID, immagine_id: int) -> JsonResponse:
        return success_response(
            ArticoliContenutiService().togli_immagine(str(articolo_id), immagine_id)
        )


class ApiArticoloImmagineMiniatura(_ContenutiBaseView):
    """GET della miniatura PNG, con `ETag`."""

    @extend_schema(responses={200: bytes, 304: None})
    def get(self, request: Request, articolo_id: UUID, immagine_id: int) -> HttpResponse:
        return risposta_miniatura(ArticoliContenutiService().miniatura(
            str(articolo_id), immagine_id, etag_noti=etag_noti(request),
        ))


class ApiArticoloTesti(_ContenutiBaseView):
    """GET dell'elenco, POST di un testo nuovo."""

    @extend_schema(responses=_TESTI)
    def get(self, request: Request, articolo_id: UUID) -> JsonResponse:
        return success_response(ArticoliContenutiService().list_testi(str(articolo_id)))

    @extend_schema(
        request=_testo_request("ArticoloTestoCreateRequest", obbligatorio=True),
        responses={201: _TESTI},
    )
    def post(self, request: Request, articolo_id: UUID) -> JsonResponse:
        return success_response(
            ArticoliContenutiService().aggiungi_testo(str(articolo_id), corpo_oggetto(request)),
            status=201,
        )


class ApiArticoloTesto(_ContenutiBaseView):
    """PATCH / DELETE di un testo."""

    @extend_schema(
        request=_testo_request("ArticoloTestoUpdateRequest", obbligatorio=False), responses=_TESTI,
    )
    def patch(self, request: Request, articolo_id: UUID, testo_id: int) -> JsonResponse:
        return success_response(ArticoliContenutiService().modifica_testo(
            str(articolo_id), testo_id, corpo_oggetto(request),
        ))

    @extend_schema(responses=_TESTI)
    def delete(self, request: Request, articolo_id: UUID, testo_id: int) -> JsonResponse:
        return success_response(ArticoliContenutiService().togli_testo(str(articolo_id), testo_id))
