# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint degli eventi dell'agenda. Come il resto dell'agenda non
#        passano dall'area `pratiche`: ognuno scrive i suoi, e chi ne legge uno
#        lo decide il database.
# ------------------------------------------------------------

from datetime import date
from typing import Any
from uuid import UUID

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.payload_validators import qp_iso_date_optional, qp_str_upper
from apps.core.api.schema_da_contratto import Tipi, data, intero, schema_da_contratto, testo
from apps.core.api.success_responses import success_response
from apps.pratiche.services import eventi_agenda_service as service
from apps.pratiche.services.agenda_service import VISTE


# Scopo: un istante e una lista di interi, le due forme che il BB non ha.
def _istante(**kw: Any) -> serializers.Field:
    return serializers.DateTimeField(**kw)


def _interi(**kw: Any) -> serializers.Field:
    return serializers.ListField(child=serializers.IntegerField(), **kw)


_TIPI: Tipi = {
    "titolo": (testo, False),
    "visibilita": (testo, False),
    "note": (testo, True),
    "inizio": (_istante, True),
    "fine": (_istante, True),
    "giorno_dal": (data, True),
    "giorno_al": (data, True),
    "ripeti_unita": (testo, True),
    "ripeti_ogni": (intero, True),
    "ripeti_giorni": (_interi, True),
    "ripeti_fino_al": (data, True),
    "billing_account_id": (intero, True),
    "pratica_id": (intero, True),
}
_RISPOSTA_UID = {200: inline_serializer(
    name="EventoAgendaSalvatoResp",
    fields={"data": inline_serializer(name="EventoAgendaSalvatoData", fields={
        "evento_uid": serializers.UUIDField(),
    })},
)}


class ApiEventiAgenda(DomainAPIView):
    """GET gli eventi di un periodo, POST ne crea uno."""
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="dal", type=date, required=True,
                description="Primo giorno del periodo, che dura al massimo un anno.",
            ),
            OpenApiParameter(name="al", type=date, required=True, description="Ultimo giorno, compreso."),
            OpenApiParameter(
                name="vista", type=str, required=False, enum=list(VISTE),
                description="PERSONALE (partenza): i propri e i condivisi. REPARTO: i soli condivisi, "
                            "con l'azione vedi_agenda_reparto.",
            ),
        ],
        responses={200: inline_serializer(
            name="EventiAgendaResp",
            fields={"data": inline_serializer(name="EventiAgendaData", fields={
                "count": serializers.IntegerField(),
                "results": serializers.ListField(child=serializers.DictField()),
            })},
        )},
    )
    # Scopo: Una riga per occorrenza, in ordine.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        return success_response(service.leggi(
            dal=qp_iso_date_optional(qp.get("dal"), "dal"),
            al=qp_iso_date_optional(qp.get("al"), "al"),
            vista=qp_str_upper(qp.get("vista")),
        ))

    @extend_schema(
        request=schema_da_contratto(
            "EventoAgendaCreaRequest", service.CAMPI_EVENTO,
            tipi=_TIPI, obbligatorie=service.CAMPI_EVENTO_OBBLIGATORI,
        ),
        responses=_RISPOSTA_UID,
    )
    # Scopo: Crea un evento di chi chiama.
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda payload: {"evento_uid": service.crea(payload)})


class ApiEventoAgendaDetail(DomainAPIView):
    """PUT riscrive un proprio evento, DELETE lo elimina."""
    skip_area_check = True

    @extend_schema(
        request=schema_da_contratto(
            "EventoAgendaRiscriviRequest", service.CAMPI_EVENTO,
            tipi=_TIPI, obbligatorie=service.CAMPI_EVENTO_OBBLIGATORI,
        ),
        responses=_RISPOSTA_UID,
    )
    # Scopo: Riscrive l'evento intero. PUT e non PATCH: un campo assente non
    #        resta com'era, e il service lo rifiuta.
    def put(self, request: Request, evento_uid: UUID) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda payload: {"evento_uid": service.riscrivi(str(evento_uid), payload)})

    @extend_schema(responses={200: inline_serializer(
        name="EventoAgendaEliminaResp",
        fields={"data": inline_serializer(name="EventoAgendaEliminaData", fields={
            "deleted": serializers.BooleanField(),
        })},
    )})
    # Scopo: Elimina l'evento, con tutta la serie.
    def delete(self, _request: Request, evento_uid: UUID) -> JsonResponse:
        service.elimina(str(evento_uid))
        return success_response({"deleted": True})


class ApiEventoAgendaSalta(DomainAPIView):
    """POST toglie una data da un proprio evento che si ripete."""
    skip_area_check = True

    @extend_schema(
        request=schema_da_contratto(
            "EventoAgendaSaltaRequest", {"giorno"},
            tipi={"giorno": (data, False)}, obbligatorie={"giorno"},
        ),
        responses={200: inline_serializer(
            name="EventoAgendaSaltaResp",
            fields={"data": inline_serializer(name="EventoAgendaSaltaData", fields={
                "serie_continua": serializers.BooleanField(),
            })},
        )},
    )
    # Scopo: Salta una data; `serie_continua` falso: era l'ultima, e l'evento
    #        non c'e' piu'.
    def post(self, request: Request, evento_uid: UUID) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda payload: {"serie_continua": service.salta(str(evento_uid), payload)})
