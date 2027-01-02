# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte delle fatture dell'area clienti, `/api/v1/portale/fatture/*`
#        (brief-area-clienti-fatture-e-saldi §8): totali, elenco, dettaglio,
#        PDF e richiesta della mail. Una rotta per funzione `shop.fn_*`.
# Note: ⭐ Le fatture non sono del negozio: la pagina serve anche a chi non lo
#       ha, e nessuna rotta chiede il negozio aperto.
#       ⭐ Il cliente non sta nell'indirizzo: le fatture sono di tutti i clienti
#       della veste, e il DB la legge dalla sessione. La fattura di un altro
#       risponde come una che non esiste (404), mai 403.
#       ⛔ Qui non si somma e non si confrontano date: residui, scaduto e stato
#       del pagamento arrivano dal DB.
# ------------------------------------------------------------

from __future__ import annotations

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.request import Request

from apps.core.api.base_views import PortaleAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.openapi_params import parametri_finestra
from apps.core.api.payload_validators import pagina_da_query, qp_iso_date_optional, qp_str_upper
from apps.core.api.success_responses import success_response
from apps.portale.api._comuni import scarico, schema_elenco, schema_oggetto
from apps.portale.services.fatture_service import FILTRI_FATTURE, FattureService


class FattureTotaliView(PortaleAPIView):
    """GET di quanto resta da pagare e di quanto e' scaduto, per valuta."""

    @extend_schema(responses=schema_oggetto("PortaleFattureTotaliResponse"))
    def get(self, request: Request) -> JsonResponse:
        return success_response(FattureService().get_totali())


class FattureView(PortaleAPIView):
    """GET dell'elenco delle fatture, una pagina alla volta, coi filtri."""

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="filtro", type=str, required=False, enum=list(FILTRI_FATTURE),
                description="Quali fatture: tutte (anche senza il parametro), da pagare, scadute.",
            ),
            OpenApiParameter(
                name="data_da", type=str, required=False,
                description="Data della fattura, dal (compreso). Formato ISO `YYYY-MM-DD`.",
            ),
            OpenApiParameter(
                name="data_a", type=str, required=False,
                description="Data della fattura, al (compreso). Formato ISO `YYYY-MM-DD`.",
            ),
            *parametri_finestra(),
        ],
        responses=schema_elenco("PortaleFattureResponse"),
    )
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        limit, offset = pagina_da_query(qp)
        return success_response(FattureService().list_fatture(
            limit=limit, offset=offset,
            filtro=qp_str_upper(qp.get("filtro")),
            dal=qp_iso_date_optional(qp.get("data_da"), "data_da"),
            al=qp_iso_date_optional(qp.get("data_a"), "data_a"),
        ))


class FatturaView(PortaleAPIView):
    """GET del dettaglio di una fattura: rate, pagamenti, riepilogo IVA."""

    @extend_schema(responses=schema_oggetto("PortaleFatturaResponse"))
    def get(self, request: Request, fattura_id: int) -> JsonResponse:
        return success_response(FattureService().get_fattura(fattura_id))


class FatturaPdfView(PortaleAPIView):
    """GET del PDF di una fattura del cliente."""

    @extend_schema(responses={200: bytes})
    def get(self, request: Request, fattura_id: int) -> HttpResponse:
        return scarico(FattureService().pdf(fattura_id))


class FatturaChiediMailView(PortaleAPIView):
    """POST della richiesta «mandami la fattura per mail»: rende lo stato della
    richiesta. La mail la prepara il processo, al giro dopo."""

    @extend_schema(request=None, responses=schema_oggetto("PortaleFatturaChiediMailResponse"))
    def post(self, request: Request, fattura_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda _corpo: FattureService().chiedi_mail(fattura_id),
        )
