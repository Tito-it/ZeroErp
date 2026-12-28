# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint dell'agenda dell'operatore, letta dal pannello laterale.
#        Non passa dall'area `pratiche`: chi non puo' leggere le pratiche ha
#        comunque le sue richieste all'amministratore, e le attivita' le toglie
#        il database (Q-AG-5).
# ------------------------------------------------------------

from datetime import date

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import utente_autenticato
from apps.core.api.openapi_params import parametri_finestra
from apps.core.api.payload_validators import pagina_da_query, qp_iso_date_optional, qp_str_upper
from apps.core.api.success_responses import success_response
from apps.pratiche.services import agenda_service


class ApiAgenda(DomainAPIView):
    """GET l'agenda di chi e' collegato, o del suo reparto."""
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="vista", type=str, required=False, enum=list(agenda_service.VISTE),
                description="PERSONALE (partenza) o REPARTO, che chiede l'azione vedi_agenda_reparto.",
            ),
            OpenApiParameter(
                name="fascia", type=str, required=False, enum=list(agenda_service.FASCE),
                description="Solo le voci di quella fascia.",
            ),
            OpenApiParameter(
                name="dal", type=date, required=False,
                description="Con `al`: solo il lavoro che scade in quei giorni, estremi compresi.",
            ),
            OpenApiParameter(
                name="al", type=date, required=False, description="Vedi `dal`: vanno insieme.",
            ),
            *parametri_finestra(),
        ],
        responses={200: inline_serializer(
            name="AgendaResp",
            fields={"data": inline_serializer(name="AgendaData", fields={
                "vista": serializers.CharField(),
                "vista_reparto_disponibile": serializers.BooleanField(),
                "conteggi": inline_serializer(name="AgendaConteggio", many=True, fields={
                    "fascia": serializers.CharField(),
                    "giorni": serializers.IntegerField(allow_null=True),
                    "numero": serializers.IntegerField(),
                }),
                "count": serializers.IntegerField(),
                "results": serializers.ListField(child=serializers.DictField()),
            })},
        )},
    )
    # Scopo: Voci, conteggi per fascia e viste possibili, in una lettura sola.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        limit, offset = pagina_da_query(qp)
        return success_response(agenda_service.leggi(
            utente_autenticato(request),
            vista=qp_str_upper(qp.get("vista")),
            limit=limit,
            offset=offset,
            fascia=qp_str_upper(qp.get("fascia")),
            dal=qp_iso_date_optional(qp.get("dal"), "dal"),
            al=qp_iso_date_optional(qp.get("al"), "al"),
        ))
