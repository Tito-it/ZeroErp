# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API della CORREZIONE di una fattura numerata: apri e chiudi. Che cosa
#        si puo' correggere lo dice il dettaglio della fattura (`correzione`).
#        Brief: brief-db-be-correzione-fattura-numerata §7.9.
# ------------------------------------------------------------

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.vendite.services.correzione_fattura_service import (
    AZIONE_CORREGGI_FATTURA,
    CorrezioneFatturaService,
)

_IDEMPOTENCY = OpenApiParameter(
    name="Idempotency-Key", type=str, location=OpenApiParameter.HEADER, required=True,
    description="Chiave idempotenza obbligatoria per endpoint write.",
)


class ApiFatturaCorrezioneApri(DomainAPIView):
    """POST /api/v1/vendite/fatture/<id>/correzione/apri/

    Svuota la fattura e la rimette in bozza col suo numero e la sua data. Il
    lavoro resta riservato a lei finché la correzione non si chiude.
    """

    area_funzionale = "vendite"
    model_permission = ("vendite", "fattura")
    # Il permesso lo chiede comunque il verbo; la dichiarazione serve al
    # cancello della rotta.
    post_permission = AZIONE_CORREGGI_FATTURA

    @extend_schema(
        operation_id="vendite_fattura_correzione_apri",
        parameters=[_IDEMPOTENCY],
        request=inline_serializer(name="VenditeFatturaCorrezioneApriReq", fields={
            "motivo": serializers.CharField(
                help_text="Obbligatorio: resta nella traccia della correzione.",
            ),
        }),
        responses={200: inline_serializer(
            name="VenditeFatturaCorrezioneApriResp",
            fields={"data": inline_serializer(
                name="VenditeFatturaCorrezioneApriData",
                fields={
                    "correzione_id": serializers.IntegerField(),
                    "fattura_id": serializers.IntegerField(),
                },
            )},
        )},
    )
    # Scopo: apre la correzione. I rifiuti sono quelli del verbo.
    def post(self, request: Request, fattura_id: int) -> JsonResponse:
        # Scopo: Legge il corpo e chiama il verbo.
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return CorrezioneFatturaService().apri(fattura_id, payload)

        return handle_post_json(request, handler=_handler, require_idempotency_key=True)


class ApiFatturaCorrezioneChiudi(DomainAPIView):
    """POST /api/v1/vendite/fatture/<id>/correzione/chiudi/

    Rigenera la fattura dalle sorgenti e la riporta nel suo lotto. Tutto o
    niente: a un rifiuto la correzione resta aperta.
    """

    area_funzionale = "vendite"
    model_permission = ("vendite", "fattura")
    post_permission = AZIONE_CORREGGI_FATTURA

    @extend_schema(
        operation_id="vendite_fattura_correzione_chiudi",
        parameters=[_IDEMPOTENCY],
        request=None,
        responses={200: inline_serializer(
            name="VenditeFatturaCorrezioneChiudiResp",
            fields={"data": inline_serializer(
                name="VenditeFatturaCorrezioneChiudiData",
                fields={
                    "correzione_id": serializers.IntegerField(),
                    "fattura_id": serializers.IntegerField(),
                    "stato_doc_fiscale_id": serializers.IntegerField(),
                    "fattura_sdi_id": serializers.IntegerField(allow_null=True),
                    "attivita": serializers.IntegerField(),
                    "righe_scoperte": serializers.IntegerField(
                        help_text="Righe che il plafond non ha coperto per intero.",
                    ),
                    "stampa_accodata": serializers.BooleanField(),
                },
            )},
        )},
    )
    # Scopo: rigenera e chiude.
    def post(self, request: Request, fattura_id: int) -> JsonResponse:
        # Scopo: Il corpo non porta niente: la fattura sta nella rotta.
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            return CorrezioneFatturaService().chiudi(fattura_id)

        return handle_post_json(request, handler=_handler, require_idempotency_key=True)
