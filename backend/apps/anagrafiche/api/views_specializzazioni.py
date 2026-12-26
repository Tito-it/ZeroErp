# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le BASI delle view di una specializzazione semplice (vettore, PSP,
#        reseller):
#        lista paginata e creazione, dettaglio e PATCH, export. Sottili: la
#        logica sta in `SpecializzazioniService`.
# Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30). Basi e non una
#       factory di classi: ogni dominio dichiara le sue view con
#       `lista_codice`, `area_funzionale` e `model_permission` LETTERALI,
#       perche' i presidi del perimetro e dell'export li leggono dal sorgente
#       (`test_perimetro_emittente_copertura`). La coerenza fra il letterale e
#       la sorgente della specializzazione la controlla `__init_subclass__`,
#       all'import: due nomi della stessa lista non possono divergere.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any, ClassVar

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.anagrafiche.oggetti_permesso import FIGLI_DELLA_NASCITA
from apps.anagrafiche.services.specializzazioni_service import (
    Specializzazione,
    SpecializzazioniService,
)
from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.openapi_params import param_ricerca_full, parametri_ordinamento
from apps.core.api.payload_validators import (
    corpo_oggetto,
    parse_list_params,
    qp_bool_optional,
)
from apps.core.api.success_responses import success_response
from apps.core.services.locale_formatters import format_bool
from apps.core.services.list_helpers import pagina_con_totale
from apps.ui.api.export_helpers import build_export_response, parse_export_format
from apps.ui.services.lista_export_service import EXPORT_MAX_ROWS


_ORDINE_DI_RIPIEGO = "ragione_sociale_completa"

_RISPOSTA = inline_serializer(
    name="SpecializzazioneResp", fields={"data": serializers.DictField()},
)
_CREA = inline_serializer(name="SpecializzazioneCreateReq", fields={
    "soggetto_id": serializers.UUIDField(),
    "codice": serializers.CharField(
        required=False, help_text="Facoltativo: vuoto, lo genera il database.",
    ),
    "descrizione": serializers.CharField(),
    "contatto": serializers.DictField(required=False),
    "indirizzi": serializers.ListField(child=serializers.DictField(), required=False),
})
_AGGIORNA = inline_serializer(name="SpecializzazioneUpdateReq", fields={
    "descrizione": serializers.CharField(required=False),
    "attivo": serializers.BooleanField(required=False),
    "obsoleto_dal": serializers.DateField(
        required=False, allow_null=True,
        help_text="Solo per chi si ritira (il reseller): la data del ritiro, "
                  "null per rimetterlo in uso. Per le altre e' un 400.",
    ),
})


class _SpecializzazioneBase(DomainAPIView):
    """Base comune: la specializzazione servita e il controllo del letterale."""

    spec: ClassVar[Specializzazione]

    def __init_subclass__(cls, **kwargs: Any) -> None:
        super().__init_subclass__(**kwargs)
        if cls.__name__.startswith("Specializzazione"):
            return
        attesa = cls.spec.sorgente.lista_codice
        dichiarata = getattr(cls, "lista_codice", None)
        if dichiarata is not None and dichiarata != attesa:
            raise TypeError(
                f"{cls.__name__}: lista_codice {dichiarata!r} diverso dalla "
                f"lista della specializzazione {attesa!r}",
            )

    # Scopo: il service della specializzazione, uno per richiesta.
    def _service(self) -> SpecializzazioniService:
        return SpecializzazioniService(self.spec)

    # Scopo: la pagina della lista con i parametri della query string.
    def _pagina(self, request: Request, *, limit: int | None = None, offset: int | None = None,
                attivo: bool | None = None) -> tuple[list[dict[str, Any]], int]:
        p = parse_list_params(request.query_params, default_order=_ORDINE_DI_RIPIEGO)
        return self._service().lista(
            search=p["search"], attivo=attivo,
            limit=p["limit"] if limit is None else limit,
            offset=p["offset"] if offset is None else offset,
            order_by=p["order_by"], order_dir=p["order_dir"],
        )


class SpecializzazioneListaView(_SpecializzazioneBase):
    """GET lista paginata, POST nascita su un soggetto esistente."""

    is_search_endpoint = True
    # La nascita scrive anche i figli: serve la scrittura su ognuno (D-SO-4).
    post_figli_scritti = FIGLI_DELLA_NASCITA

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            OpenApiParameter(name="attivo", type=bool, required=False),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
            *parametri_ordinamento(),
        ],
        responses={200: _RISPOSTA},
    )
    # Scopo: la lista con ricerca e il filtro facoltativo su `attivo`.
    def get(self, request: Request) -> JsonResponse:
        attivo = qp_bool_optional(request.query_params.get("attivo"), "attivo")
        results, total = self._pagina(request, attivo=attivo)
        return success_response(pagina_con_totale(results, total))

    @extend_schema(request=_CREA, responses={200: _RISPOSTA})
    # Scopo: la nascita: il ruolo e la riga in un colpo solo, dalla madre del DB.
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(request, handler=self._service().crea)


class SpecializzazioneDettaglioView(_SpecializzazioneBase):
    """GET dettaglio, PATCH di `descrizione`, `attivo` (e `obsoleto_dal` per chi
    si ritira)."""

    @extend_schema(responses={200: _RISPOSTA})
    # Scopo: il dettaglio dalla vista della lista.
    def get(self, request: Request, specializzazione_id: int) -> JsonResponse:
        return success_response(self._service().dettaglio(specializzazione_id))

    @extend_schema(request=_AGGIORNA, responses={200: _RISPOSTA})
    # Scopo: la PATCH; i rifiuti (PSP con canali accesi, reseller nominato,
    #        descrizione vuota) dal DB.
    def patch(self, request: Request, specializzazione_id: int) -> JsonResponse:
        return success_response(
            self._service().aggiorna(specializzazione_id, corpo_oggetto(request)),
        )


class SpecializzazioneExportView(_SpecializzazioneBase):
    """GET `…/export/?formato=csv|xlsx`: la lista filtrata, sul catalogo colonne
    della stessa lista (`build_export_response`). Hard cap `EXPORT_MAX_ROWS`.
    ⚠️ Il parametro si chiama `formato`, non `format` (magic parameter DRF)."""

    is_search_endpoint = True

    @extend_schema(
        parameters=[
            OpenApiParameter(name="formato", type=str, required=False,
                             description="csv (default) | xlsx"),
            param_ricerca_full(),
            OpenApiParameter(name="attivo", type=bool, required=False),
            *parametri_ordinamento(),
        ],
        responses={
            (200, "text/csv"): bytes,
            (200, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"): bytes,
        },
    )
    # Scopo: il file della lista che l'operatore sta guardando; oltre il cap
    #        (`EXPORT_MAX_ROWS + 1` letti) blocca senza serializzare.
    def get(self, request: Request) -> HttpResponse:
        fmt = parse_export_format(request)
        attivo = qp_bool_optional(request.query_params.get("attivo"), "attivo")
        results, total = self._pagina(
            request, limit=EXPORT_MAX_ROWS + 1, offset=0, attivo=attivo,
        )
        lista_codice = self.spec.sorgente.lista_codice
        assert lista_codice is not None
        # L'etichetta del booleano e' quella delle celle (BB `format_bool`).
        filtri = {} if attivo is None else {"Attivo": format_bool(attivo)}
        return build_export_response(
            request,
            lista_codice=lista_codice,
            results=results,
            total=total,
            filtri_applicati=filtri,
            fmt=fmt,
        )
