# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API della PROCEDURA DI RECUPERO DEI NUMERI di fattura, sotto il
#        registro di numerazione: due letture (la domanda), un verbo (il
#        gesto) e la lista dei recuperi fatti, con l'export. Brief:
#        brief-db-fattura-numerata-non-inviata §13.2 K-12, K-13 e K-20,
#        contratti ai §9, §13.3 e §13.6.
# ------------------------------------------------------------
#
# ⛔ QUESTE VIEW NON DECIDONO CHE COSA E' LIBERABILE. La domanda la fa il
#    database e la risposta esce com'e'; il gesto manda al verbo l'elenco che
#    l'operatore ha visto, e a rifiutare e' il verbo.
#
# ⚠️ LO SCOPE SUL REGISTRO E' A CARICO DELLE DUE LETTURE: sul registro non c'e'
#    la RLS, e la domanda risponde coi contatori (`RecuperoNumeriService.
#    _richiedi_registro`). Il verbo il suo perimetro lo controlla da se'.
#
# ⚠️ L'ANNO E' QUELLO DEL CONTATORE: `0` e' il contatore di un registro a
#    numerazione continua. E' obbligatorio, mai dedotto dalla data di oggi.

from typing import Any

from django.http import HttpResponse, JsonResponse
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
from apps.core.api.payload_validators import parse_list_params, qp_int_optional, qp_str
from apps.core.api.success_responses import success_response
from apps.core.services.error_manager import ErrorManager
from apps.core.services.list_helpers import pagina_con_totale
from apps.core.services.permissions_resolver import PermissionResolver
from apps.ui.api.export_helpers import build_export_response, parse_export_format
from apps.ui.services.lista_export_service import EXPORT_MAX_ROWS
from apps.vendite.db.recupero_numeri_repository import RECUPERI_ORDER_COLS
from apps.vendite.services.recupero_numeri_service import (
    ANNO_CONTATORE_MAX,
    AZIONE_RECUPERA_NUMERI,
    E_VENDITE_VALIDATION,
    RecuperoNumeriService,
)

_PARAM_ANNO = OpenApiParameter(
    name="anno", type=int, location=OpenApiParameter.QUERY, required=True,
    description="Anno del CONTATORE: 0 per un registro a numerazione continua.",
)
_PARAM_SERIE = OpenApiParameter(
    name="serie", type=str, location=OpenApiParameter.QUERY, required=False,
    description="Serie del contatore. Omessa o vuota: il contatore senza serie.",
)


# Scopo: il contatore (anno, serie) dalla query string, comune alle due letture.
# ⚠️ La serie NON passa da `qp_str`, che legge il vuoto come «assente»: qui il
#    vuoto e' un valore, la serie del contatore di un registro che non ne ha.
# ⛔ E non si ripulisce dagli spazi: e' un pezzo della CHIAVE del contatore
#    (`registro_id, anno, serie`), e la colonna non li vieta. Ripulita qui e
#    non nel gesto, un contatore dalla serie con uno spazio si sarebbe letto
#    come un altro (o come nessuno) e liberato col suo nome vero.
def _contatore_da_query(request: Request) -> tuple[int, str]:
    qp = request.query_params
    anno = qp_int_optional(qp.get("anno"), "anno", min_val=0, max_val=ANNO_CONTATORE_MAX)
    if anno is None:
        ErrorManager.raise_error(
            code=E_VENDITE_VALIDATION,
            message="L'anno del contatore è obbligatorio (0 per la numerazione continua).",
            context={"field": "anno"},
        )
    return anno, qp.get("serie") or ""


class ApiRecuperoNumeriPunti(DomainAPIView):
    """GET /api/v1/vendite/registri/<id>/recupero-numeri/punti/ — da dove si può ripartire."""

    area_funzionale = "vendite"

    @extend_schema(
        operation_id="vendite_recupero_numeri_punti",
        parameters=[_PARAM_ANNO, _PARAM_SERIE],
        responses={200: inline_serializer(
            name="VenditeRecuperoNumeriPuntiResp", fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: I punti di partenza di un contatore, dall'ultimo numero
    #        all'indietro: `{registro, anno, serie, punti: [...]}`. Ogni punto
    #        ha la forma della domanda (§9): `numero_da`, `liberabile`,
    #        `lotti_ids`, `fatture_ids`, `contatori`, `motivi`, `avvisi`.
    #        L'elenco si ferma al primo punto non liberabile, che c'e' coi
    #        suoi motivi; vuoto = niente da liberare.
    def get(self, request: Request, registro_id: int) -> JsonResponse:
        anno, serie = _contatore_da_query(request)
        result = RecuperoNumeriService().punti_di_partenza(
            registro_id,
            PermissionResolver.get_emittenti_sr_ids(request.user),
            anno=anno, serie=serie,
        )
        return success_response(result)


class ApiRecuperoNumeriInsieme(DomainAPIView):
    """GET /api/v1/vendite/registri/<id>/recupero-numeri/insieme/ — che cosa libera un punto."""

    area_funzionale = "vendite"

    @extend_schema(
        operation_id="vendite_recupero_numeri_insieme",
        parameters=[
            _PARAM_ANNO, _PARAM_SERIE,
            OpenApiParameter(
                name="numero_da", type=int, location=OpenApiParameter.QUERY, required=True,
                description=(
                    "Il numero da cui ripartire. ⚠️ La risposta dice quello da "
                    "cui si parte DAVVERO: a metà di un lotto si scende al suo "
                    "primo numero."
                ),
            ),
        ],
        responses={200: inline_serializer(
            name="VenditeRecuperoNumeriInsiemeResp", fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: L'insieme di un punto, nella forma della domanda, più `fatture` e
    #        `lotti`: gli stessi id di `fatture_ids` e `lotti_ids` coi campi
    #        per riconoscerli a video. L'elenco da confermare col gesto resta
    #        `fatture_ids`.
    def get(self, request: Request, registro_id: int) -> JsonResponse:
        anno, serie = _contatore_da_query(request)
        numero_da = qp_int_optional(request.query_params.get("numero_da"), "numero_da", min_val=1)
        if numero_da is None:
            ErrorManager.raise_error(
                code=E_VENDITE_VALIDATION,
                message="Il numero di partenza è obbligatorio.",
                context={"field": "numero_da"},
            )
        result = RecuperoNumeriService().insieme(
            registro_id,
            PermissionResolver.get_emittenti_sr_ids(request.user),
            anno=anno, serie=serie, numero_da=numero_da,
        )
        return success_response(result)


class ApiRecuperoNumeri(DomainAPIView):
    """POST /api/v1/vendite/registri/<id>/recupero-numeri/ — libera i numeri."""

    area_funzionale = "vendite"
    # ⭐ Il permesso lo chiede comunque il verbo (`E_PERMESSO_NEGATO`): la
    #    dichiarazione serve al cancello della rotta, e senza il pulsante non
    #    si spegne (§13.2 K-13).
    post_permission = AZIONE_RECUPERA_NUMERI

    @extend_schema(
        operation_id="vendite_recupero_numeri",
        parameters=[
            OpenApiParameter(
                name="Idempotency-Key", type=str, location=OpenApiParameter.HEADER,
                required=True,
                description="Chiave idempotenza obbligatoria per endpoint write.",
            ),
        ],
        request=inline_serializer(name="VenditeRecuperoNumeriReq", fields={
            "anno": serializers.IntegerField(
                help_text="Anno del contatore: 0 per la numerazione continua.",
            ),
            "serie": serializers.CharField(required=False, allow_blank=True),
            "numero_da": serializers.IntegerField(),
            "motivo": serializers.CharField(
                help_text="Obbligatorio: resta nella traccia del recupero.",
            ),
            "fatture_attese": serializers.ListField(
                child=serializers.IntegerField(),
                help_text=(
                    "I `fatture_ids` dell'insieme che l'operatore ha confermato. "
                    "Se sotto i lucchetti l'insieme è un altro: "
                    "E_RECUPERO_INSIEME_CAMBIATO, si rilegge e si conferma di nuovo."
                ),
            ),
            "dichiarata_nessuna_copia": serializers.BooleanField(
                required=False, default=False,
                help_text=(
                    "L'operatore dichiara che nessun cliente ha più una copia delle fatture. "
                    "Serve quando gli `avvisi` portano PDF_USCITO: senza, "
                    "E_RECUPERO_COPIA_NON_DICHIARATA. Resta nella traccia."
                ),
            ),
        }),
        responses={200: inline_serializer(
            name="VenditeRecuperoNumeriResp",
            fields={
                "data": inline_serializer(
                    name="VenditeRecuperoNumeriData",
                    fields={
                        "recupero_id": serializers.IntegerField(),
                        "numero_da": serializers.IntegerField(),
                        "lotti_ids": serializers.ListField(child=serializers.IntegerField()),
                        "fatture_ids": serializers.ListField(child=serializers.IntegerField()),
                        "contatori": serializers.ListField(child=serializers.DictField()),
                        "avvisi": serializers.ListField(child=serializers.DictField()),
                    },
                ),
                "meta": serializers.DictField(required=False),
            },
        )},
    )
    # Scopo: Il gesto. Una transazione, tutto o niente: i rifiuti sono quelli
    #        del verbo (§13.3), con lo stesso codice e la stessa frase che la
    #        domanda dà in `motivi`.
    def post(self, request: Request, registro_id: int) -> JsonResponse:
        # Scopo: Legge il corpo e chiama il verbo.
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return RecuperoNumeriService().recupera(registro_id, payload)

        return handle_post_json(request, handler=_handler, require_idempotency_key=True)


# ── La lista dei recuperi fatti (K-20, §13.6) ──
#
# ⚠️ La vista è `security_invoker`: il perimetro lo applicano le policy della
#    traccia con l'identità della richiesta, e lo scope applicativo si somma.
# ⚠️ La lista ha il perimetro dell'azienda e non è certificata multi-emittente
#    (`lista_codice` accende il cancello): chi vede più aziende ne sceglie una.
# ⛔ Sola lettura, e nessuna azione di riga: la traccia non si corregge.

_LISTA_RECUPERI = "vendite.recuperi_numeri"


class ApiRecuperiNumeriList(DomainAPIView):
    """GET /api/v1/vendite/registri/recuperi-numeri/ — i recuperi fatti, uno per riga."""

    area_funzionale = "vendite"
    is_search_endpoint = True
    lista_codice = _LISTA_RECUPERI

    @extend_schema(
        operation_id="vendite_recuperi_numeri_list",
        parameters=[
            param_ricerca_full(),
            *parametri_ordinamento(
                RECUPERI_ORDER_COLS,
                senza="data_recupero",
                verso="desc (i recuperi più recenti prima)",
                nota="Una colonna fuori whitelist dà l'ordine di partenza, non un 400.",
            ),
            *parametri_finestra(),
        ],
        responses={200: inline_serializer(
            name="VenditeRecuperiNumeriListResp",
            fields={
                "data": inline_serializer(
                    name="VenditeRecuperiNumeriListData",
                    fields={
                        "count": serializers.IntegerField(),
                        "results": serializers.ListField(child=serializers.DictField()),
                    },
                ),
                "meta": serializers.DictField(required=False),
            },
        )},
    )
    # Scopo: La pagina dei recuperi fatti: una riga per atto, con il registro,
    #        il contatore, la coda liberata, i conti dell'insieme, il motivo e
    #        chi lo ha confermato.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp, default_order="")
        results, total = RecuperoNumeriService().lista_recuperi(
            get_scope_user_id(request),
            search=p["search"],
            order_by=qp_str(qp.get("order_by")),
            order_dir=qp_str(qp.get("order_dir")),
            limit=p["limit"],
            offset=p["offset"],
        )
        return success_response(pagina_con_totale(results, total))


class ApiRecuperiNumeriExport(DomainAPIView):
    """GET /api/v1/vendite/registri/recuperi-numeri/export/?formato=csv|xlsx

    La STESSA lista, con la stessa ricerca e lo stesso ordinamento. Colonne,
    ordine e visibilità vengono dalla configurazione dell'operatore sul
    catalogo `vendite.recuperi_numeri`.

    ⚠️ Il parametro è `formato` e non `format`, che è della content-negotiation
    di DRF e intercetterebbe la chiamata prima della view.
    """

    area_funzionale = "vendite"
    is_search_endpoint = True
    lista_codice = _LISTA_RECUPERI

    @extend_schema(
        operation_id="vendite_recuperi_numeri_export",
        parameters=[
            OpenApiParameter(
                name="formato", type=str, location=OpenApiParameter.QUERY,
                required=False, description="csv (default) | xlsx",
            ),
            param_ricerca_full(),
            *parametri_ordinamento(
                "Stessa whitelist del GET di lista.", senza="data_recupero", verso="desc",
            ),
        ],
        responses={
            (200, "text/csv"): bytes,
            (200, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"): bytes,
        },
    )
    # Scopo: Il file (CSV/XLSX) dei recuperi fatti.
    # ⚠️ `EXPORT_MAX_ROWS + 1`: distingue «ci stanno tutti» da «sono più del
    #    limite» prima di serializzare, invece di troncare in silenzio.
    def get(self, request: Request) -> HttpResponse:
        # Formato PRIMA della query: su formato invalido non si paga il fetch.
        fmt = parse_export_format(request)
        qp = request.query_params
        results, total = RecuperoNumeriService().lista_recuperi(
            get_scope_user_id(request),
            search=qp_str(qp.get("search")),
            order_by=qp_str(qp.get("order_by")),
            order_dir=qp_str(qp.get("order_dir")),
            limit=EXPORT_MAX_ROWS + 1,
            offset=0,
        )
        return build_export_response(
            request,
            lista_codice=_LISTA_RECUPERI,
            results=results,
            total=total,
            # La ricerca libera la dichiara il BB dell'export.
            filtri_applicati={},
            fmt=fmt,
        )
