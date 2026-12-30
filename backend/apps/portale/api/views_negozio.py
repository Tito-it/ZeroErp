# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le rotte del negozio dell'area clienti, `/api/v1/portale/negozio/*`
#        (brief-negozio-area-clienti §4.5 e §5.2): una rotta per funzione
#        `shop.fn_*` del cliente.
# Note: ⭐ Il cliente scelto sta nell'indirizzo (`clienti/<id>/…`), e il DB lo
#       controlla contro la veste a ogni chiamata: quello di un altro risponde
#       come uno che non esiste. «I miei ordini» non lo prendono: sono di tutti
#       i clienti della veste.
#       ⭐ Mettere un articolo e scegliere la consegna sono PUT: scrivono lo
#       stato finale («tre pezzi»), e ripeterle non cambia niente.
# ------------------------------------------------------------

from __future__ import annotations

from uuid import UUID

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import PortaleAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.openapi_params import parametri_finestra
from apps.core.api.payload_validators import (
    corpo_oggetto,
    pagina_da_query,
    qp_int_optional,
    qp_str,
)
from apps.core.api.schema_da_contratto import Tipi, decimale, intero, schema_da_contratto, testo
from apps.core.api.success_responses import success_response
from apps.portale.services.negozio_service import (
    CHIAVI_CONFERMA,
    CHIAVI_CONSEGNA,
    CHIAVI_METTI,
    NegozioService,
)

_TIPI: Tipi = {
    "uom_id": (intero, True),
    "quantita": (decimale, False),
    "origine": (testo, False),
    "indirizzo_id": (intero, False),
    "carrello_id": (intero, False),
    "versione": (intero, False),
    "totale_visto": (decimale, False),
}


# Scopo: lo schema di una risposta che rende un oggetto composto dal DB.
def _oggetto(nome: str) -> dict:
    return {200: inline_serializer(name=nome, fields={"data": serializers.DictField()})}


# Scopo: lo schema di un elenco, `{count, results}`.
def _elenco(nome: str) -> dict:
    return {200: inline_serializer(name=nome, fields={
        "data": inline_serializer(name=f"{nome}Data", fields={
            "count": serializers.IntegerField(),
            "results": serializers.ListField(child=serializers.DictField()),
        }),
    })}


class NegozioClientiView(PortaleAPIView):
    """GET dei clienti della veste per cui il negozio e' aperto."""

    @extend_schema(responses=_elenco("NegozioClientiResponse"))
    def get(self, request: Request) -> JsonResponse:
        return success_response(NegozioService().list_clienti())


class NegozioCategorieView(PortaleAPIView):
    """GET delle categorie con almeno un articolo in vista."""

    @extend_schema(responses=_elenco("NegozioCategorieResponse"))
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        return success_response(NegozioService().list_categorie(cliente_id))


class NegozioCatalogoView(PortaleAPIView):
    """GET di una pagina del catalogo, col prezzo del cliente."""

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="search", type=str, required=False,
                description="Contiene, su codice o descrizione, senza maiuscole.",
            ),
            OpenApiParameter(name="categoria_id", type=int, required=False),
            *parametri_finestra(),
        ],
        responses=_elenco("NegozioCatalogoResponse"),
    )
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        qp = request.query_params
        limit, offset = pagina_da_query(qp)
        return success_response(NegozioService().list_catalogo(
            cliente_id,
            ricerca=qp_str(qp.get("search")),
            categoria_id=qp_int_optional(qp.get("categoria_id"), "categoria_id"),
            limit=limit, offset=offset,
        ))


class NegozioArticoloView(PortaleAPIView):
    """GET della scheda di un articolo."""

    @extend_schema(responses=_oggetto("NegozioArticoloResponse"))
    def get(self, request: Request, cliente_id: int, articolo_id: UUID) -> JsonResponse:
        return success_response(NegozioService().get_articolo(cliente_id, str(articolo_id)))


class NegozioIndirizziConsegnaView(PortaleAPIView):
    """GET degli indirizzi fra cui scegliere la consegna."""

    @extend_schema(responses=_elenco("NegozioIndirizziConsegnaResponse"))
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        return success_response(NegozioService().list_indirizzi_consegna(cliente_id))


class NegozioCarrelloView(PortaleAPIView):
    """GET del carrello aperto del cliente."""

    @extend_schema(responses=_oggetto("NegozioCarrelloResponse"))
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        return success_response(NegozioService().get_carrello(cliente_id))


class NegozioCarrelloArticoloView(PortaleAPIView):
    """PUT della quantita' di un articolo nel carrello; zero lo toglie."""

    @extend_schema(
        request=schema_da_contratto(
            "NegozioCarrelloMettiRequest", CHIAVI_METTI, tipi=_TIPI, obbligatorie=("quantita",),
        ),
        responses=_oggetto("NegozioCarrelloMettiResponse"),
    )
    def put(self, request: Request, cliente_id: int, articolo_id: UUID) -> JsonResponse:
        return success_response(
            NegozioService().metti(cliente_id, str(articolo_id), corpo_oggetto(request))
        )


class NegozioCarrelloConsegnaView(PortaleAPIView):
    """PUT dell'indirizzo di consegna del carrello."""

    @extend_schema(
        request=schema_da_contratto(
            "NegozioCarrelloConsegnaRequest", CHIAVI_CONSEGNA, tipi=_TIPI,
            obbligatorie=CHIAVI_CONSEGNA,
        ),
        responses=_oggetto("NegozioCarrelloConsegnaResponse"),
    )
    def put(self, request: Request, cliente_id: int) -> JsonResponse:
        return success_response(
            NegozioService().scegli_consegna(cliente_id, corpo_oggetto(request))
        )


class NegozioCarrelloChiediPrezzoView(PortaleAPIView):
    """POST della richiesta di prezzo di una riga."""

    @extend_schema(request=None, responses=_oggetto("NegozioCarrelloChiediPrezzoResponse"))
    def post(self, request: Request, cliente_id: int, riga_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda _corpo: NegozioService().chiedi_prezzo(cliente_id, riga_id),
        )


class NegozioCarrelloConfermaView(PortaleAPIView):
    """POST della conferma: dal carrello nasce un ordine confermato."""

    @extend_schema(
        request=schema_da_contratto(
            "NegozioCarrelloConfermaRequest", CHIAVI_CONFERMA, tipi=_TIPI,
            obbligatorie=CHIAVI_CONFERMA,
        ),
        responses=_oggetto("NegozioCarrelloConfermaResponse"),
    )
    def post(self, request: Request, cliente_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda corpo: NegozioService().conferma(cliente_id, corpo),
            require_idempotency_key=True,
        )


class NegozioOrdiniView(PortaleAPIView):
    """GET di «I miei ordini», una pagina alla volta."""

    @extend_schema(parameters=parametri_finestra(), responses=_elenco("NegozioOrdiniResponse"))
    def get(self, request: Request) -> JsonResponse:
        limit, offset = pagina_da_query(request.query_params)
        return success_response(NegozioService().list_ordini(limit=limit, offset=offset))


class NegozioOrdineView(PortaleAPIView):
    """GET del dettaglio di un ordine."""

    @extend_schema(responses=_oggetto("NegozioOrdineResponse"))
    def get(self, request: Request, ordine_id: int) -> JsonResponse:
        return success_response(NegozioService().get_ordine(ordine_id))
