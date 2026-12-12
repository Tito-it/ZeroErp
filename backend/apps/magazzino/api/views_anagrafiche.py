# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API delle tre ANAGRAFICHE di `magazzino` — magazzini, ubicazioni
#        (sotto `magazzini/<id>/ubicazioni/`), lotti (`lotti/?articolo_id=`):
#        lista offset-based + export, crea, dettaglio + PATCH.
# Note: Grammatica URL di `api.md`: il metodo dice l'operazione, il path la
#       risorsa. Nessuna azione di dominio: disattivare e' un `PATCH
#       {attivo: false}` (e il DB decide, con i suoi `block_deact`).
#
#       ⚠️ Le POST che creano pretendono l'`Idempotency-Key` (il client la
#       manda da `idem()` in `api/magazzino.js`): un doppio click non fa due
#       magazzini.
#
#       ⚠️ Le liste sono OFFSET-based (`limit`/`offset`, `{count, results}`),
#       la lingua di `<ListaConfigurabile>`; `order_by`/`order_dir` passano
#       GREZZI (api.md §parse_list_params), come in `views.py`.
#
#       ⭐ `lista_codice` sulle tre liste: il perimetro e' l'emittente del
#       magazzino (per le ubicazioni, via il magazzino) e del lotto. Il lotto e'
#       dell'azienda dal 2026-11-22 (brief-db-magazzino-lotto-dell-azienda,
#       R-1): prima era esente, «figlio dell'articolo».
#
#       ⏳ R-4 di brief-db-magazzino-tutte-le-scritture-dal-verbo (l'oggetto del
#       permesso dichiarato sulle view) NON e' fatta: gli oggetti di magazzino
#       non sono a catalogo (`config.area_model_overrides`), e il presidio
#       `test_catalogo_oggetti_rotte` vuole BE, FE e catalogo allineati. Oggi
#       il verbo, senza override possibili sull'oggetto, risponde come l'area.
#
#       Piano: piano-be-fe-magazzino-anagrafiche-fuori-dal-pannello-config §4-6.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema
from rest_framework.request import Request

from apps.anagrafiche.oggetti_permesso import OGGETTO_INDIRIZZO
from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import get_scope_user_id, handle_post_json
from apps.core.api.payload_validators import (
    corpo_oggetto,
    parse_list_params,
    qp_bool_optional,
    qp_int_optional,
    qp_str,
)
from apps.core.api.permissions import cache_permessi_richiesta, richiedi_livello_oggetto
from apps.core.api.success_responses import success_response
from apps.magazzino.api._comuni import (
    AREA,
    PARAM_FORMATO,
    RISPOSTA_GENERICA,
    RISPOSTE_EXPORT,
    filtri_label,
)
from apps.magazzino.db.anagrafiche_magazzino_repository import (
    LOTTI_SORT_COLUMNS,
    MAGAZZINI_SORT_COLUMNS,
    UBICAZIONI_SORT_COLUMNS,
)
from apps.magazzino.services import anagrafiche_magazzino_service as svc
from apps.magazzino.types import MagazzinoRow
from apps.core.api.schema_da_contratto import schema_da_contratto
from apps.magazzino.api._schema_magazzino import TIPI_MAGAZZINO
from apps.ui.api.export_helpers import build_export_response, parse_export_format
from apps.ui.services.lista_export_service import EXPORT_MAX_ROWS
from apps.core.api.openapi_params import param_ricerca_full, parametri_finestra, parametri_ordinamento

# I codici delle liste a catalogo, in costanti di modulo: li leggono la lista,
# l'export e il presidio di copertura del perimetro (che risolve un `Name`
# dello stesso modulo, non un `Attribute` di un'altra classe). Per i lotti il
# codice va SOLO a `build_export_response`, non come attributo di classe —
# vedi la nota in testa (perimetro_emittente = false).
_LISTA_MAGAZZINI = "magazzino.magazzini"
_LISTA_UBICAZIONI = "magazzino.ubicazioni"
_LISTA_LOTTI = "magazzino.lotti"

# ── Schemi OpenAPI dei corpi: le chiavi dal contratto del service ──────────
_MAGAZZINO_CREATE_REQUEST = schema_da_contratto(
    "MagazzinoMagazzinoCreateReq", svc.CREATE_KEYS_MAGAZZINO, tipi=TIPI_MAGAZZINO,
    obbligatorie=("codice", "descrizione", "indirizzo_dettaglio_id"),
)
_MAGAZZINO_UPDATE_REQUEST = schema_da_contratto(
    "MagazzinoMagazzinoUpdateReq", svc.UPDATE_KEYS_MAGAZZINO, tipi=TIPI_MAGAZZINO,
)
_UBICAZIONE_CREATE_REQUEST = schema_da_contratto(
    "MagazzinoUbicazioneCreateReq", svc.CREATE_KEYS_UBICAZIONE, tipi=TIPI_MAGAZZINO,
    obbligatorie=("codice", "tipo_id"),
)
_UBICAZIONE_UPDATE_REQUEST = schema_da_contratto(
    "MagazzinoUbicazioneUpdateReq", svc.UPDATE_KEYS_UBICAZIONE, tipi=TIPI_MAGAZZINO,
)
_LOTTO_CREATE_REQUEST = schema_da_contratto(
    "MagazzinoLottoCreateReq", svc.CREATE_KEYS_LOTTO, tipi=TIPI_MAGAZZINO,
    obbligatorie=("articolo_id", "codice", "data_arrivo"),
)
_LOTTO_UPDATE_REQUEST = schema_da_contratto(
    "MagazzinoLottoUpdateReq", svc.UPDATE_KEYS_LOTTO, tipi=TIPI_MAGAZZINO,
)


# ⛔ Nessun 400 sotto soglia (brief-db-be-fe-ricerca-soglia-per-lista §6 a,
#    Tid 2026-09-26): il termine corto lo ignora il BB, sulla soglia del
#    catalogo della lista.
_PARAM_SEARCH = param_ricerca_full()
_PARAM_ATTIVO = OpenApiParameter(
    name="attivo", type=bool, location=OpenApiParameter.QUERY, required=False,
    description="Assente = tutte, spente comprese; `true` = solo attive.",
)


# Scopo: i filtri comuni alle tre liste: ricerca libera e flag attivo.
def _filtri_anagrafica(qp) -> dict:
    search = qp_str(qp.get("search"))
    return {
        "search": search,
        "attivo": qp_bool_optional(qp.get("attivo"), "attivo"),
    }


# Scopo: l'ordinamento GREZZO dalla query string (il service valida).
def _ordinamento(qp) -> dict:
    return {"order_by": qp_str(qp.get("order_by")), "order_dir": qp_str(qp.get("order_dir"))}


# ══════════════════════════════════════════════════════════════════
#  Magazzini
# ══════════════════════════════════════════════════════════════════

# Scopo: chi sceglie l'indirizzo del magazzino lo prende dall'anagrafica, e la
#        risposta glielo mostra: serve LETTURA su `indirizzo`, come il pulsante
#        «Scegli» (D-SO-16, brief-db-be-fe-permessi-sotto-oggetti). Un PATCH che
#        non lo tocca non lo chiede.
# ⚠️ Il corpo porta l'id del CIVICO (`indirizzi_dettaglio`), che da solo e'
#    stradario e segue l'area Anagrafiche: qui conta il gesto, non la tabella.
def _richiedi_scelta_indirizzo(request: Request, payload: dict[str, Any]) -> None:
    if payload.get("indirizzo_dettaglio_id") is None:
        return
    with cache_permessi_richiesta(request) as cache:
        richiedi_livello_oggetto(request.user, OGGETTO_INDIRIZZO, "view", cache=cache)


class ApiMagazziniList(DomainAPIView):
    """GET lista / POST crea — /api/v1/magazzino/magazzini/."""

    area_funzionale = AREA
    is_search_endpoint = True
    lista_codice = _LISTA_MAGAZZINI

    @extend_schema(
        operation_id="magazzino_magazzini_list",
        parameters=[_PARAM_SEARCH, _PARAM_ATTIVO, *parametri_ordinamento(MAGAZZINI_SORT_COLUMNS, senza="codice.", verso="asc; desc sulle colonne data"), *parametri_finestra()],
        responses={200: RISPOSTA_GENERICA},
    )
    # Scopo: I magazzini del perimetro, paginati.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp)
        return success_response(svc.list_magazzini(
            auth_user_id=get_scope_user_id(request),
            **_filtri_anagrafica(qp), **_ordinamento(qp),
            limit=p["limit"], offset=p["offset"],
        ))

    @extend_schema(request=_MAGAZZINO_CREATE_REQUEST, operation_id="magazzino_magazzini_create", responses={200: RISPOSTA_GENERICA})
    # Scopo: Crea un magazzino (l'emittente lo mette il DB dalla GUC).
    def post(self, request: Request) -> JsonResponse:
        def _crea(payload: dict[str, Any]) -> MagazzinoRow:
            _richiedi_scelta_indirizzo(request, payload)
            return svc.crea_magazzino(payload)

        return handle_post_json(request, handler=_crea, require_idempotency_key=True)


class ApiMagazziniExport(DomainAPIView):
    """GET /api/v1/magazzino/magazzini/export/ — CSV/XLSX."""

    area_funzionale = AREA
    lista_codice = _LISTA_MAGAZZINI

    @extend_schema(
        operation_id="magazzino_magazzini_export",
        parameters=[PARAM_FORMATO, _PARAM_SEARCH, _PARAM_ATTIVO, *parametri_ordinamento(MAGAZZINI_SORT_COLUMNS, verso="asc; desc sulle colonne data"), *parametri_finestra()],
        responses=RISPOSTE_EXPORT,
    )
    # Scopo: Il file dei magazzini: il DATASET, non la pagina.
    def get(self, request: Request) -> HttpResponse:
        fmt = parse_export_format(request)
        qp = request.query_params
        filtri = _filtri_anagrafica(qp)
        dati = svc.list_magazzini(
            auth_user_id=get_scope_user_id(request), **filtri, **_ordinamento(qp),
            limit=EXPORT_MAX_ROWS + 1, offset=0,
        )
        return build_export_response(
            request, lista_codice=self.lista_codice,
            results=dati["results"], total=dati["count"],
            filtri_applicati=filtri_label(filtri) or None, fmt=fmt,
        )


class ApiMagazzinoDetail(DomainAPIView):
    """GET dettaglio / PATCH — /api/v1/magazzino/magazzini/<id>/."""

    area_funzionale = AREA

    @extend_schema(operation_id="magazzino_magazzini_detail", responses={200: RISPOSTA_GENERICA})
    # Scopo: Il magazzino; 404 no-leak fuori perimetro.
    def get(self, request: Request, magazzino_id: int) -> JsonResponse:
        return success_response(svc.get_magazzino(magazzino_id))

    @extend_schema(request=_MAGAZZINO_UPDATE_REQUEST, operation_id="magazzino_magazzini_update", responses={200: RISPOSTA_GENERICA})
    # Scopo: Aggiorna per delta (compreso `attivo`: disattiva/riattiva).
    def patch(self, request: Request, magazzino_id: int) -> JsonResponse:
        payload = corpo_oggetto(request)
        _richiedi_scelta_indirizzo(request, payload)
        return success_response(svc.aggiorna_magazzino(magazzino_id, payload))


# ══════════════════════════════════════════════════════════════════
#  Ubicazioni (figlie del magazzino)
# ══════════════════════════════════════════════════════════════════

_PARAM_PARENT = OpenApiParameter(
    name="parent_id", type=int, location=OpenApiParameter.QUERY, required=False,
    description="Solo le figlie dirette di questa ubicazione.",
)


class ApiUbicazioniList(DomainAPIView):
    """GET lista / POST crea — /api/v1/magazzino/magazzini/<id>/ubicazioni/."""

    area_funzionale = AREA
    is_search_endpoint = True
    lista_codice = _LISTA_UBICAZIONI

    @extend_schema(
        operation_id="magazzino_ubicazioni_list",
        parameters=[_PARAM_SEARCH, _PARAM_ATTIVO, _PARAM_PARENT, *parametri_ordinamento(UBICAZIONI_SORT_COLUMNS, senza="codice.", verso="asc; desc sulle colonne data"), *parametri_finestra()],
        responses={200: RISPOSTA_GENERICA},
    )
    # Scopo: Le ubicazioni del magazzino, paginate (404 sulla testata prima).
    def get(self, request: Request, magazzino_id: int) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp)
        return success_response(svc.list_ubicazioni(
            magazzino_id,
            **_filtri_anagrafica(qp), **_ordinamento(qp),
            parent_id=qp_int_optional(qp.get("parent_id"), "parent_id"),
            limit=p["limit"], offset=p["offset"],
        ))

    @extend_schema(request=_UBICAZIONE_CREATE_REQUEST, operation_id="magazzino_ubicazioni_create", responses={200: RISPOSTA_GENERICA})
    # Scopo: Crea un'ubicazione nel magazzino del path.
    def post(self, request: Request, magazzino_id: int) -> JsonResponse:
        return handle_post_json(
            request, handler=lambda p: svc.crea_ubicazione(magazzino_id, p), require_idempotency_key=True,
        )


class ApiUbicazioniExport(DomainAPIView):
    """GET /api/v1/magazzino/magazzini/<id>/ubicazioni/export/ — CSV/XLSX."""

    area_funzionale = AREA
    lista_codice = _LISTA_UBICAZIONI

    @extend_schema(
        operation_id="magazzino_ubicazioni_export",
        parameters=[PARAM_FORMATO, _PARAM_SEARCH, _PARAM_ATTIVO, _PARAM_PARENT, *parametri_ordinamento(UBICAZIONI_SORT_COLUMNS, verso="asc; desc sulle colonne data"), *parametri_finestra()],
        responses=RISPOSTE_EXPORT,
    )
    # Scopo: Il file delle ubicazioni del magazzino.
    def get(self, request: Request, magazzino_id: int) -> HttpResponse:
        fmt = parse_export_format(request)
        qp = request.query_params
        filtri = {**_filtri_anagrafica(qp), "parent_id": qp_int_optional(qp.get("parent_id"), "parent_id")}
        dati = svc.list_ubicazioni(
            magazzino_id, **filtri, **_ordinamento(qp), limit=EXPORT_MAX_ROWS + 1, offset=0,
        )
        return build_export_response(
            request, lista_codice=self.lista_codice,
            results=dati["results"], total=dati["count"],
            filtri_applicati=filtri_label({"magazzino_id": magazzino_id, **filtri}) or None, fmt=fmt,
        )


class ApiUbicazioneDetail(DomainAPIView):
    """GET dettaglio / PATCH — /api/v1/magazzino/magazzini/<id>/ubicazioni/<uid>/."""

    area_funzionale = AREA

    @extend_schema(operation_id="magazzino_ubicazioni_detail", responses={200: RISPOSTA_GENERICA})
    # Scopo: L'ubicazione del magazzino; 404 sulla coppia.
    def get(self, request: Request, magazzino_id: int, ubicazione_id: int) -> JsonResponse:
        return success_response(svc.get_ubicazione(magazzino_id, ubicazione_id))

    @extend_schema(request=_UBICAZIONE_UPDATE_REQUEST, operation_id="magazzino_ubicazioni_update", responses={200: RISPOSTA_GENERICA})
    # Scopo: Aggiorna per delta; la risorsa e' la COPPIA (magazzino, ubicazione).
    def patch(self, request: Request, magazzino_id: int, ubicazione_id: int) -> JsonResponse:
        return success_response(
            svc.aggiorna_ubicazione(magazzino_id, ubicazione_id, corpo_oggetto(request))
        )


# ══════════════════════════════════════════════════════════════════
#  Lotti (dell'articolo e dell'azienda)
# ══════════════════════════════════════════════════════════════════

_PARAM_ARTICOLO = OpenApiParameter(
    name="articolo_id", type=str, location=OpenApiParameter.QUERY, required=True,
    description="L'articolo (uuid), OBBLIGATORIO: i lotti si leggono per articolo.",
)


class ApiLottiList(DomainAPIView):
    """GET lista / POST crea — /api/v1/magazzino/lotti/?articolo_id=."""

    area_funzionale = AREA
    is_search_endpoint = True
    lista_codice = _LISTA_LOTTI

    @extend_schema(
        operation_id="magazzino_lotti_list",
        parameters=[_PARAM_ARTICOLO, _PARAM_SEARCH, _PARAM_ATTIVO, *parametri_ordinamento(LOTTI_SORT_COLUMNS, senza="data_arrivo DESC.", verso="asc; desc sulle colonne data"), *parametri_finestra()],
        responses={200: RISPOSTA_GENERICA},
    )
    # Scopo: I lotti dell'articolo, paginati.
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp)
        return success_response(svc.list_lotti(
            auth_user_id=get_scope_user_id(request),
            articolo_id=qp.get("articolo_id"),
            **_filtri_anagrafica(qp), **_ordinamento(qp),
            limit=p["limit"], offset=p["offset"],
        ))

    @extend_schema(request=_LOTTO_CREATE_REQUEST, operation_id="magazzino_lotti_create", responses={200: RISPOSTA_GENERICA})
    # Scopo: Crea un lotto (`articolo_id` nel payload).
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(request, handler=svc.crea_lotto, require_idempotency_key=True)


class ApiLottiExport(DomainAPIView):
    """GET /api/v1/magazzino/lotti/export/?articolo_id= — CSV/XLSX."""

    area_funzionale = AREA
    lista_codice = _LISTA_LOTTI

    @extend_schema(
        operation_id="magazzino_lotti_export",
        parameters=[PARAM_FORMATO, _PARAM_ARTICOLO, _PARAM_SEARCH, _PARAM_ATTIVO, *parametri_ordinamento(LOTTI_SORT_COLUMNS, verso="asc; desc sulle colonne data"), *parametri_finestra()],
        responses=RISPOSTE_EXPORT,
    )
    # Scopo: Il file dei lotti dell'articolo.
    def get(self, request: Request) -> HttpResponse:
        fmt = parse_export_format(request)
        qp = request.query_params
        filtri = {"articolo_id": qp.get("articolo_id"), **_filtri_anagrafica(qp)}
        dati = svc.list_lotti(
            auth_user_id=get_scope_user_id(request), **filtri, **_ordinamento(qp),
            limit=EXPORT_MAX_ROWS + 1, offset=0,
        )
        return build_export_response(
            request, lista_codice=self.lista_codice,
            results=dati["results"], total=dati["count"],
            filtri_applicati=filtri_label(filtri) or None, fmt=fmt,
        )


class ApiLottoDetail(DomainAPIView):
    """GET dettaglio / PATCH — /api/v1/magazzino/lotti/<id>/."""

    area_funzionale = AREA

    @extend_schema(operation_id="magazzino_lotti_detail", responses={200: RISPOSTA_GENERICA})
    # Scopo: Il lotto; 404 no-leak fuori perimetro.
    def get(self, request: Request, lotto_id: int) -> JsonResponse:
        return success_response(svc.get_lotto(lotto_id))

    @extend_schema(request=_LOTTO_UPDATE_REQUEST, operation_id="magazzino_lotti_update", responses={200: RISPOSTA_GENERICA})
    # Scopo: Aggiorna per delta.
    def patch(self, request: Request, lotto_id: int) -> JsonResponse:
        return success_response(svc.aggiorna_lotto(lotto_id, corpo_oggetto(request)))
