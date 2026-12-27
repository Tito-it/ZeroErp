# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint della richiesta all'amministratore.
#        Chi chiede (invia, ritira, segna letta, le mie) non passa dall'area
#        `pratiche`: chi e' fermato chiede comunque, e agisce solo sulle sue
#        richieste. Chi risponde passa dalla porta del SUPER_ADMIN.
# ------------------------------------------------------------

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import AdminAPIView, DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json, utente_autenticato_id
from apps.core.api.openapi_params import parametri_finestra
from apps.core.api.payload_validators import pagina_da_query, qp_bool_optional
from apps.core.api.schema_da_contratto import Tipi, data, schema_da_contratto, testo
from apps.core.api.success_responses import success_response
from apps.core.services.list_helpers import pagina_con_totale
from apps.pratiche.services import richieste_amministratore_service as service

_TIPI: Tipi = {
    "target_tipo": (testo, False),
    "target_chiave": (testo, False),
    "codice_rifiuto": (testo, False),
    "campo": (testo, True),
    "nota": (testo, True),
    "data_scadenza": (data, True),
    "esito": (testo, False),
    "risposta": (testo, False),
}

_PARAMETRI_LISTA = [
    OpenApiParameter(
        name="anche_concluse", type=bool, required=False,
        description="true: anche le richieste concluse. Assente: solo quelle da seguire.",
    ),
    *parametri_finestra(),
]
_RISPOSTA_LISTA = {200: inline_serializer(
    name="RichiesteAmministratoreListResp",
    fields={"data": inline_serializer(name="RichiesteAmministratoreListData", fields={
        "count": serializers.IntegerField(),
        "results": serializers.ListField(child=serializers.DictField()),
    })},
)}
_RISPOSTA_ESITO = {200: inline_serializer(
    name="RichiestaAmministratoreEsitoResp",
    fields={"data": inline_serializer(name="RichiestaAmministratoreEsitoData", fields={
        "status": serializers.CharField(),
    })},
)}


class ApiRichiesteAmministratore(DomainAPIView):
    """GET le proprie richieste, POST ne invia una."""
    skip_area_check = True

    @extend_schema(parameters=_PARAMETRI_LISTA, responses=_RISPOSTA_LISTA)
    # Scopo: Le richieste di chi chiama, prima le risposte da leggere.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        limit, offset = pagina_da_query(qp)
        righe, totale = service.list_mie(
            utente_autenticato_id(request),
            anche_concluse=bool(qp_bool_optional(qp.get("anche_concluse"), "anche_concluse")),
            limit=limit,
            offset=offset,
        )
        return success_response(pagina_con_totale(righe, totale))

    @extend_schema(
        request=schema_da_contratto(
            "RichiestaAmministratoreInviaRequest", service.CAMPI_INVIO,
            tipi=_TIPI, obbligatorie=service.CAMPI_INVIO_OBBLIGATORI,
        ),
        responses={200: inline_serializer(
            name="RichiestaAmministratoreInviaResp",
            fields={"data": inline_serializer(name="RichiestaAmministratoreInviaData", fields={
                "pratica_id": serializers.IntegerField(),
                "gia_aperta": serializers.BooleanField(),
            })},
        )},
    )
    # Scopo: Invia la richiesta sull'oggetto del rifiuto.
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(request, handler=service.invia)


class ApiRichiestaAmministratoreRitira(DomainAPIView):
    """POST ritira una propria richiesta non ancora in lavorazione."""
    skip_area_check = True

    @extend_schema(request=None, responses=_RISPOSTA_ESITO)
    # Scopo: Ritira la richiesta di chi chiama.
    def post(self, request: Request, pratica_id: int) -> JsonResponse:
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            service.ritira(pratica_id)
            return {"status": "ok"}

        return handle_post_json(request, handler=_handler)


class ApiRichiestaAmministratoreLetta(DomainAPIView):
    """POST segna letta la risposta a una propria richiesta."""
    skip_area_check = True

    @extend_schema(
        request=None,
        responses={200: inline_serializer(
            name="RichiestaAmministratoreLettaResp",
            fields={"data": inline_serializer(name="RichiestaAmministratoreLettaData", fields={
                "risposta_letta_il": serializers.DateTimeField(),
            })},
        )},
    )
    # Scopo: Segna letta la risposta; ripeterlo non sposta la data.
    def post(self, request: Request, pratica_id: int) -> JsonResponse:
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            return {"risposta_letta_il": service.segna_letta(pratica_id)}

        return handle_post_json(request, handler=_handler)


class ApiRichiesteAmministratoreTutteLeAziende(AdminAPIView):
    """GET le richieste di ogni azienda, qualunque sia quella scelta."""

    @extend_schema(parameters=_PARAMETRI_LISTA, responses=_RISPOSTA_LISTA)
    # Scopo: Le richieste da chiudere, per scadenza.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        limit, offset = pagina_da_query(qp)
        righe, totale = service.list_di_tutte_le_aziende(
            anche_concluse=bool(qp_bool_optional(qp.get("anche_concluse"), "anche_concluse")),
            limit=limit,
            offset=offset,
        )
        return success_response(pagina_con_totale(righe, totale))


class ApiRichiestaAmministratoreChiudi(AdminAPIView):
    """POST risponde a una richiesta dell'azienda aperta."""

    @extend_schema(
        request=schema_da_contratto(
            "RichiestaAmministratoreChiudiRequest", service.CAMPI_CHIUSURA,
            tipi=_TIPI, obbligatorie=service.CAMPI_CHIUSURA,
        ),
        responses=_RISPOSTA_ESITO,
    )
    # Scopo: Chiude la richiesta con un esito e una risposta.
    def post(self, request: Request, pratica_id: int) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            service.chiudi(pratica_id, payload)
            return {"status": "ok"}

        return handle_post_json(request, handler=_handler)
