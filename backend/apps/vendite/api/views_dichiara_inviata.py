# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API di «Dichiara inviata», sulla fattura e sul lotto. Se la fattura si
#        puo' dichiarare lo dice il suo dettaglio (`dichiara_inviata.motivi`);
#        se si puo' il lotto, la sua capability (azione `dichiara_inviate`).
#        Brief: brief-area-clienti-fatture-e-saldi §8 punto 11 e §10.8.
# ------------------------------------------------------------

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.vendite.services.dichiara_inviata_service import (
    AZIONE_DICHIARA_INVIATE,
    DichiaraInviataService,
)

_IDEMPOTENCY = OpenApiParameter(
    name="Idempotency-Key", type=str, location=OpenApiParameter.HEADER, required=True,
    description="Chiave idempotenza obbligatoria per endpoint write.",
)


# Scopo: i campi di una fattura dichiarata: il tentativo SDI scritto.
def _campi_dichiarata() -> dict[str, serializers.Field]:
    return {
        "fattura_id": serializers.IntegerField(),
        "fattura_sdi_id": serializers.IntegerField(),
        "tentativo_num": serializers.IntegerField(),
    }


class ApiFatturaDichiaraInviata(DomainAPIView):
    """POST /api/v1/vendite/fatture/<id>/dichiara-inviata/

    L'operatore dichiara che la fattura e' uscita dall'azienda. Non si torna
    indietro: il numero non si libera piu' e il cliente la legge.
    """

    area_funzionale = "vendite"
    model_permission = ("vendite", "fattura")
    # Il permesso lo chiede comunque il verbo; la dichiarazione serve al
    # cancello della rotta.
    post_permission = AZIONE_DICHIARA_INVIATE

    @extend_schema(
        operation_id="vendite_fattura_dichiara_inviata",
        parameters=[_IDEMPOTENCY],
        request=None,
        responses={200: inline_serializer(
            name="VenditeFatturaDichiaraInviataResp",
            fields={"data": inline_serializer(
                name="VenditeFatturaDichiaraInviataData", fields=_campi_dichiarata(),
            )},
        )},
    )
    # Scopo: dichiara inviata la fattura. I rifiuti sono quelli del verbo.
    def post(self, request: Request, fattura_id: int) -> JsonResponse:
        # Scopo: Il corpo non porta niente: la fattura sta nella rotta.
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            return DichiaraInviataService().dichiara_fattura(fattura_id)

        return handle_post_json(request, handler=_handler, require_idempotency_key=True)


class ApiLottoDichiaraInviate(DomainAPIView):
    """POST /api/v1/vendite/lotti/<id>/dichiara-inviate/

    Dichiara inviate le fatture del lotto che si possono ancora dichiarare:
    quelle gia' inviate restano come sono, ogni altro motivo ferma l'intera
    dichiarazione. `fatture` porta le sole dichiarate ora.
    """

    area_funzionale = "vendite"
    model_permission = ("vendite", "fattura")
    post_permission = AZIONE_DICHIARA_INVIATE

    @extend_schema(
        operation_id="vendite_lotto_dichiara_inviate",
        parameters=[_IDEMPOTENCY],
        request=None,
        responses={200: inline_serializer(
            name="VenditeLottoDichiaraInviateResp",
            fields={"data": inline_serializer(
                name="VenditeLottoDichiaraInviateData",
                fields={
                    "lotto_id": serializers.IntegerField(),
                    "fatture": serializers.ListField(child=inline_serializer(
                        name="VenditeLottoDichiaraInviateFattura", fields=_campi_dichiarata(),
                    )),
                },
            )},
        )},
    )
    # Scopo: dichiara inviate le fatture del lotto. Quali, lo sceglie il verbo.
    def post(self, request: Request, lotto_id: int) -> JsonResponse:
        # Scopo: Il corpo non porta niente: il lotto sta nella rotta.
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            return DichiaraInviataService().dichiara_lotto(lotto_id)

        return handle_post_json(request, handler=_handler, require_idempotency_key=True)
