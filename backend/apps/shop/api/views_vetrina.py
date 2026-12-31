# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: La vetrina del negozio dell'area clienti, per l'operatore:
#        `/api/v1/negozio/vetrina/` (gli articoli in vendita) e
#        `/api/v1/negozio/categorie/`.
# Note: ⭐ Area `shop`: leggere chiede il livello di lettura, scrivere quello
#       di scrittura, lo stesso che pretendono i verbi del DB
#       (`shop.fn_guard_scrittura_negozio`). ⛔ La riga e la categoria comuni a
#       tutte le aziende le scrive il solo super admin, e lo dice il verbo.
#       ⭐ «In vendita» e' una PUT sulla coppia (articolo, azienda): scrive lo
#       stato finale, e ripeterla non cambia niente.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import get_scope_user_id, handle_post_json
from apps.core.api.openapi_params import (
    param_ricerca_full,
    parametri_finestra,
    parametri_ordinamento,
)
from apps.core.api.payload_validators import (
    corpo_oggetto,
    parse_list_params,
    qp_bool_optional,
    qp_int_optional,
)
from apps.core.api.schema_da_contratto import (
    Tipi,
    booleano,
    intero,
    lista_di_interi,
    schema_da_contratto,
    testo,
    uuid,
)
from apps.core.api.success_responses import success_response
from apps.shop.api._comuni import AREA
from apps.shop.db.vetrina_repository import CATEGORIE_ORDER_COLS, VENDIBILI_ORDER_COLS
from apps.shop.services.vetrina_service import (
    CHIAVI_CATEGORIA,
    CHIAVI_CATEGORIA_NUOVA,
    CHIAVI_VENDIBILE,
    VetrinaService,
)

_LISTA_VENDIBILI = "shop.articoli_vendibili"
_LISTA_CATEGORIE = "shop.categorie"

_TIPI: Tipi = {
    "articolo_id": (uuid, False),
    "generale": (booleano, False),
    "emittente_soggetto_ruolo_id": (intero, True),
    "vendibile": (booleano, False),
    "omaggio": (booleano, False),
    "categoria_ids": (lista_di_interi, True),
    "codice": (testo, False),
    "descrizione": (testo, False),
    "ordine": (intero, False),
    "attivo": (booleano, False),
}


def _risposta(nome: str) -> dict:
    return {200: inline_serializer(name=nome, fields={"data": serializers.DictField()})}


def _param_bool(nome: str, descrizione: str) -> OpenApiParameter:
    return OpenApiParameter(name=nome, type=bool, required=False, description=descrizione)


class ApiNegozioVetrina(DomainAPIView):
    """GET: gli articoli in vendita. PUT: mette in vendita, o toglie."""

    area_funzionale = AREA
    lista_codice = _LISTA_VENDIBILI

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            _param_bool("vendibile", "Assente = tutte le righe; `true` = le sole in vendita."),
            *parametri_finestra(),
            *parametri_ordinamento(VENDIBILI_ORDER_COLS),
        ],
        responses=_risposta("NegozioVetrinaListResp"),
    )
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp, default_order="articolo_descrizione")
        return success_response(VetrinaService().list_vendibili(
            auth_user_id=get_scope_user_id(request),
            vendibile=qp_bool_optional(qp.get("vendibile"), "vendibile"),
            **p,
        ))

    @extend_schema(
        request=schema_da_contratto(
            "NegozioVetrinaScriviReq", CHIAVI_VENDIBILE, tipi=_TIPI,
            obbligatorie=("articolo_id", "vendibile"),
        ),
        responses=_risposta("NegozioVetrinaScriviResp"),
    )
    def put(self, request: Request) -> JsonResponse:
        return success_response(
            VetrinaService().scrivi_vendibile(request.user, corpo_oggetto(request))
        )


class ApiNegozioCategorie(DomainAPIView):
    """GET: le categorie del negozio. POST: ne crea una."""

    area_funzionale = AREA
    lista_codice = _LISTA_CATEGORIE

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            _param_bool("attivo", "Assente = tutte, spente comprese; `true` = le sole accese."),
            *parametri_finestra(),
            *parametri_ordinamento(CATEGORIE_ORDER_COLS),
        ],
        responses=_risposta("NegozioCategorieListResp"),
    )
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp, default_order="ordine")
        return success_response(VetrinaService().list_categorie(
            auth_user_id=get_scope_user_id(request),
            attivo=qp_bool_optional(qp.get("attivo"), "attivo"),
            **p,
        ))

    @extend_schema(
        request=schema_da_contratto(
            "NegozioCategoriaCreaReq", CHIAVI_CATEGORIA_NUOVA, tipi=_TIPI,
            obbligatorie=("codice", "descrizione"),
        ),
        responses=_risposta("NegozioCategoriaCreaResp"),
    )
    def post(self, request: Request) -> JsonResponse:
        def _crea(corpo: dict[str, Any]) -> dict[str, Any]:
            return VetrinaService().crea_categoria(request.user, corpo)

        return handle_post_json(request, handler=_crea, require_idempotency_key=True)


class ApiNegozioCategoria(DomainAPIView):
    """PUT: codice, nome, ordine e acceso/spento di una categoria."""

    area_funzionale = AREA

    @extend_schema(
        request=schema_da_contratto(
            "NegozioCategoriaModificaReq", CHIAVI_CATEGORIA, tipi=_TIPI,
            obbligatorie=("codice", "descrizione"),
        ),
        responses=_risposta("NegozioCategoriaModificaResp"),
    )
    def put(self, request: Request, categoria_id: int) -> JsonResponse:
        return success_response(
            VetrinaService().modifica_categoria(categoria_id, corpo_oggetto(request))
        )


class ApiNegozioCategorieSceglibili(DomainAPIView):
    """GET: le categorie accese fra cui scegliere per una riga in vendita."""

    area_funzionale = AREA

    @extend_schema(
        parameters=[
            _param_bool("generale", "`true`: la riga e' comune a tutte le aziende, e prende le sole categorie comuni."),
            OpenApiParameter(
                name="emittente_soggetto_ruolo_id", type=int, required=False,
                description="L'azienda della riga che si riscrive. Assente: l'azienda su cui si sta lavorando.",
            ),
        ],
        responses=_risposta("NegozioCategorieSceglibiliResp"),
    )
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        return success_response(VetrinaService().list_categorie_sceglibili(
            request.user,
            generale=qp_bool_optional(qp.get("generale"), "generale") or False,
            emittente_sr_id=qp_int_optional(
                qp.get("emittente_soggetto_ruolo_id"), "emittente_soggetto_ruolo_id",
            ),
        ))
