# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le domande d'iscrizione per l'operatore (R-B6-1 del
#        brief-db-accessi-area-clienti): la coda (lista 117
#        `anagrafiche.iscrizioni`), il dettaglio, «Approva» e «Rifiuta».
# Note: Tutte sotto il cliente: i due verbi chiedono `TUTTO` sul cliente,
#       la lettura il livello di lettura. Il perimetro lo da' la RLS.
# ------------------------------------------------------------
from __future__ import annotations

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.anagrafiche.oggetti_permesso import FIGLI_DELLA_NASCITA
from apps.anagrafiche.services.iscrizioni_operatore_service import IscrizioniOperatoreService
from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json, utente_autenticato_id
from apps.core.api.openapi_params import param_ricerca_full, parametri_ordinamento
from apps.core.api.payload_validators import parse_list_params
from apps.core.api.success_responses import success_response
from apps.core.services.list_helpers import pagina_con_totale


class IscrizioniView(DomainAPIView):
    """GET: la coda delle domande d'iscrizione."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")
    is_search_endpoint = True
    lista_codice = "anagrafiche.iscrizioni"

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            OpenApiParameter(
                name="stato", type=str, required=False,
                description="IN_ATTESA | RICHIESTA | CONFERMATA | RIFIUTATA (assente = tutte)",
            ),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
            *parametri_ordinamento(),
        ],
        responses={200: inline_serializer(name="IscrizioniListResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista paginata delle domande del perimetro di chi legge.
    def get(self, request: Request) -> JsonResponse:
        p = parse_list_params(request.query_params, default_order="data_insert")
        results, total = IscrizioniOperatoreService().list_iscrizioni(
            search=p["search"],
            stato=request.query_params.get("stato") or None,
            limit=p["limit"], offset=p["offset"],
            order_by=p["order_by"], order_dir=p["order_dir"],
        )
        return success_response(pagina_con_totale(results, total))


class IscrizioneDetailView(DomainAPIView):
    """GET: una domanda con i dati dichiarati e gli indirizzi."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        responses={200: inline_serializer(name="IscrizioneDetailResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Il dettaglio. 404 `E_ISCRIZIONE_NON_TROVATA` se non c'e' o non e'
    #        nel perimetro.
    def get(self, request: Request, iscrizione_id: int) -> JsonResponse:
        return success_response(IscrizioniOperatoreService().get_iscrizione(iscrizione_id))


class IscrizioneApprovaView(DomainAPIView):
    """POST: approva la domanda; se la veste nasce spenta, l'invito."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")
    # Approvare fa nascere il soggetto (contatto e indirizzi della domanda) e il
    # ruolo cliente con la copia dell'indirizzo: serve la scrittura su ogni
    # figlio (D-SO-4), anche quando la domanda aggancia un soggetto che c'e'.
    post_figli_scritti = FIGLI_DELLA_NASCITA

    @extend_schema(
        request=None,
        responses={200: inline_serializer(name="IscrizioneApprovaResp", fields={
            "data": inline_serializer(name="IscrizioneApprovaData", fields={
                "esito": serializers.ChoiceField(choices=["CONFERMATA", "RIFIUTATA"]),
                "invito": serializers.DictField(allow_null=True),
            }),
        })},
    )
    # Scopo: Il verbo `fn_approva_iscrizione` e, se serve, l'invito. `esito`
    #        `RIFIUTATA` = la veste era revocata.
    def post(self, request: Request, iscrizione_id: int) -> JsonResponse:
        return success_response(
            IscrizioniOperatoreService().approva(iscrizione_id, invitato_da_user_id=utente_autenticato_id(request)),
        )


class IscrizioneRifiutaView(DomainAPIView):
    """POST: rifiuta la domanda col motivo dell'operatore."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        request=inline_serializer(name="IscrizioneRifiutaReq", fields={
            "motivo": serializers.CharField(),
        }),
        responses={200: inline_serializer(name="IscrizioneRifiutaResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Il verbo `fn_rifiuta_iscrizione`. Motivo vuoto:
    #        `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO` col campo `motivo`.
    def post(self, request: Request, iscrizione_id: int) -> JsonResponse:
        svc = IscrizioniOperatoreService()
        return handle_post_json(request, handler=lambda payload: svc.rifiuta(iscrizione_id, payload))
