# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API admin edizioni workflow versionate (Fase 2 Slice 1a): lista
#        a catalogo `pratiche.definizioni_workflow` (dal 2026-10-31) + drift. AdminAPIView (super-admin). Read-only: le azioni write
#        (fork/nuova-versione/pubblica) arrivano in lockstep con la
#        conversione SECURITY DEFINER delle fn DB
#        (brief-db-accesso-be-definizioni-workflow.md §P1).
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import AdminAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.openapi_params import param_ricerca_full, parametri_ordinamento
from apps.core.api.payload_validators import corpo_oggetto, optional_int, parse_list_params, qp_int_optional
from apps.core.api.success_responses import success_response
from apps.core.services.list_helpers import pagina_con_totale
from apps.pratiche.db.definizioni_repository import LISTE_FIGLIE
from apps.pratiche.services import definizioni_service
from apps.ui.api.lista_figlia_views import build_lista_figlia_views


class ApiDefinizioniWorkflow(AdminAPIView):
    """GET la pagina della lista `pratiche.definizioni_workflow` (edizioni per
    tipo/emittente, drift in colonne piatte). Solo super-admin.

    Dal 2026-10-31 (brief-db-liste-datatable-grezze-secondo-giro riga 1) e' una
    lista a catalogo: pagina, ricerca, ordinamento dalla whitelist. ⚠️ La lista
    e' `multi_emittente`: la riga dice di chi e', e si apre anche su «Tutti».
    """

    is_search_endpoint = True
    lista_codice = "pratiche.definizioni_workflow"

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            OpenApiParameter(name="tipo_prestazione_id", type=int, required=False),
            OpenApiParameter(name="emittente_fiscale_id", type=int, required=False,
                             description="Filtra per emittente; assente = tutte, preset inclusi."),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
            *parametri_ordinamento(),
        ],
        responses={200: inline_serializer(
            name="PraticheDefinizioniListResp",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: Pagina delle edizioni workflow con drift (super-admin).
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        # Senza `order_by` vale l'ordinamento di partenza del repository (per
        # tipo, preset prima, versione DESC): nessuna colonna sola lo dice.
        p = parse_list_params(qp, default_order="")
        results, total = definizioni_service.list_definizioni(
            tipo_prestazione_id=qp_int_optional(qp.get("tipo_prestazione_id"), "tipo_prestazione_id"),
            emittente_fiscale_id=qp_int_optional(qp.get("emittente_fiscale_id"), "emittente_fiscale_id"),
            search=p["search"],
            order_by=p["order_by"],
            order_dir=p["order_dir"],
            limit=p["limit"],
            offset=p["offset"],
        )
        return success_response(pagina_con_totale(results, total))


class ApiDefinizioneDettaglio(AdminAPIView):
    """`GET /pratiche/definizioni/<id>/` — dettaglio editing di un'edizione:
    header (con drift) + steps ordinati. Base della UI editing BOZZA (Slice 2).
    Solo super-admin. 404 se l'id non esiste."""

    @extend_schema(
        responses={200: inline_serializer(
            name="PraticheDefinizioneDettaglioResp",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: dettaglio edizione (header + steps) per la UI editing.
    def get(self, request: Request, definizione_id: int) -> JsonResponse:
        dettaglio = definizioni_service.get_definizione_dettaglio(definizione_id)
        return success_response(dettaglio)


# --- Azioni ciclo di vita (Slice 1b) -----------------------------------------
# Co-requisito lockstep: fn DB a SECURITY DEFINER (brief-db-accesso §P1). Finché
# INVOKER, restituiscono E_DATABASE (permesso negato sulla DML). Idempotenti.

class ApiDefinizioneFork(AdminAPIView):
    """`POST /pratiche/definizioni/<id>/fork/` — crea l'edizione BOZZA di un
    emittente dalla definizione (di solito il preset), con provenance per il drift."""

    @extend_schema(
        request=inline_serializer(
            name="PraticheDefinizioneForkReq",
            fields={"emittente_fiscale_id": serializers.IntegerField()},
        ),
        responses={200: inline_serializer(
            name="PraticheDefinizioneForkResp",
            fields={"data": serializers.DictField()},
        )},
    )
    def post(self, request: Request, definizione_id: int) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return definizioni_service.fork_definizione(
                definizione_id, optional_int(payload, "emittente_fiscale_id") or 0,
            )
        return handle_post_json(request, handler=_handler, require_idempotency_key=True)


class ApiDefinizioneNuovaVersione(AdminAPIView):
    """`POST /pratiche/definizioni/<id>/nuova-versione/` — nuova versione BOZZA
    dello stesso scope (per editare una PUBBLICATA senza toccarla)."""

    @extend_schema(request=None, responses={200: inline_serializer(
        name="PraticheDefinizioneNuovaVersioneResp",
        fields={"data": serializers.DictField()},
    )})
    def post(self, request: Request, definizione_id: int) -> JsonResponse:
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            return definizioni_service.nuova_versione_definizione(definizione_id)
        return handle_post_json(request, handler=_handler, require_idempotency_key=True)


class ApiDefinizionePubblica(AdminAPIView):
    """`POST /pratiche/definizioni/<id>/pubblica/` — pubblica una BOZZA (→ PUBBLICATA;
    la precedente dello scope → RITIRATA)."""

    @extend_schema(request=None, responses={200: inline_serializer(
        name="PraticheDefinizionePubblicaResp",
        fields={"data": serializers.DictField()},
    )})
    def post(self, request: Request, definizione_id: int) -> JsonResponse:
        def _handler(_payload: dict[str, Any]) -> dict[str, Any]:
            return definizioni_service.pubblica_definizione(definizione_id)
        return handle_post_json(request, handler=_handler, require_idempotency_key=True)


# --- Editing strutturale step su BOZZA (Slice 2 anello 3) ---------------------
# CRUD dei campi core di uno step. L'immutabilità (edizione per-emittente emessa)
# è enforce dai guard DB (marker TEMPLATE_DEFINIZIONE_CONGELATA → banner). Solo super-admin.
_STEP_CORE_SCHEMA = inline_serializer(
    name="PraticheStepCoreReq",
    fields={
        "codice": serializers.CharField(),
        "descrizione": serializers.CharField(),
        "sequenza": serializers.IntegerField(required=False),
        "obbligatorio": serializers.BooleanField(required=False),
        "direzione": serializers.CharField(required=False),
        "modalita_esito": serializers.CharField(required=False),
        "esito_default": serializers.CharField(required=False, allow_null=True),
    },
)


class ApiDefinizioneSteps(AdminAPIView):
    """`POST /pratiche/definizioni/<id>/steps/` — crea uno step (campi core) nella BOZZA."""

    @extend_schema(request=_STEP_CORE_SCHEMA, responses={200: inline_serializer(
        name="PraticheStepCreateResp", fields={"data": serializers.DictField()},
    )})
    def post(self, request: Request, definizione_id: int) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return definizioni_service.create_step(definizione_id, dict(payload))
        return handle_post_json(request, handler=_handler)


class ApiDefinizioneStepDetail(AdminAPIView):
    """`PATCH/DELETE /pratiche/definizioni/<id>/steps/<step_id>/` — aggiorna i campi
    core o cancella (hard) uno step della BOZZA."""

    @extend_schema(request=_STEP_CORE_SCHEMA, responses={200: inline_serializer(
        name="PraticheStepUpdateResp", fields={"data": serializers.DictField()},
    )})
    def patch(self, request: Request, definizione_id: int, step_id: int) -> JsonResponse:
        return success_response(
            definizioni_service.update_step(definizione_id, step_id, corpo_oggetto(request))
        )

    @extend_schema(responses={200: inline_serializer(
        name="PraticheStepDeleteResp", fields={"data": serializers.DictField()},
    )})
    def delete(self, request: Request, definizione_id: int, step_id: int) -> JsonResponse:
        return success_response(definizioni_service.delete_step(definizione_id, step_id))


# --- Figli per-nodo di uno step su BOZZA (Slice 2 anello 4) -------------------
# Una coppia di view generiche parametrizzate da `child_kind` (canali /
# handler_eventi / competenze), passato dalla urlconf (allowlist fissa).
_FIGLIO_SCHEMA = inline_serializer(
    name="PraticheStepFiglioReq", fields={"__campi__": serializers.DictField()},
)


class ApiDefinizioneStepFigli(AdminAPIView):
    """`POST /pratiche/definizioni/<id>/steps/<step_id>/{canali|handler-eventi|competenze}/`
    — aggiunge un figlio per-nodo allo step della BOZZA."""

    @extend_schema(request=_FIGLIO_SCHEMA, responses={200: inline_serializer(
        name="PraticheStepFiglioCreateResp", fields={"data": serializers.DictField()},
    )})
    def post(self, request: Request, definizione_id: int, step_id: int,
             child_kind: str) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return definizioni_service.create_step_figlio(
                definizione_id, step_id, child_kind, dict(payload))
        return handle_post_json(request, handler=_handler)


class ApiDefinizioneStepFiglioDetail(AdminAPIView):
    """`PATCH/DELETE .../steps/<step_id>/<kind>/<row_id>/` — aggiorna o cancella
    (hard) un figlio per-nodo dello step della BOZZA."""

    @extend_schema(request=_FIGLIO_SCHEMA, responses={200: inline_serializer(
        name="PraticheStepFiglioUpdateResp", fields={"data": serializers.DictField()},
    )})
    def patch(self, request: Request, definizione_id: int, step_id: int,
              child_kind: str, row_id: int) -> JsonResponse:
        return success_response(definizioni_service.update_step_figlio(
            definizione_id, step_id, child_kind, row_id, corpo_oggetto(request)))

    @extend_schema(responses={200: inline_serializer(
        name="PraticheStepFiglioDeleteResp", fields={"data": serializers.DictField()},
    )})
    def delete(self, request: Request, definizione_id: int, step_id: int,
               child_kind: str, row_id: int) -> JsonResponse:
        return success_response(definizioni_service.delete_step_figlio(
            definizione_id, step_id, child_kind, row_id))


# --- Archi del grafo di una BOZZA (Slice 2 anello 5) -------------------------
# Gli archi vivono al livello edizione (collegano due step); `edge_kind` (prerequisiti
# / formule_tempo / regole_generazione) è passato dalla urlconf (allowlist fissa).
_ARCO_SCHEMA = inline_serializer(
    name="PraticheArcoReq", fields={"__campi__": serializers.DictField()},
)


class ApiDefinizioneArchi(AdminAPIView):
    """`POST /pratiche/definizioni/<id>/archi/{prerequisiti|formule-tempo|regole-generazione}/`
    — aggiunge un arco al grafo della BOZZA."""

    @extend_schema(request=_ARCO_SCHEMA, responses={200: inline_serializer(
        name="PraticheArcoCreateResp", fields={"data": serializers.DictField()},
    )})
    def post(self, request: Request, definizione_id: int, edge_kind: str) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return definizioni_service.create_arco(definizione_id, edge_kind, dict(payload))
        return handle_post_json(request, handler=_handler)


class ApiDefinizioneArcoDetail(AdminAPIView):
    """`PATCH/DELETE .../archi/<kind>/<row_id>/` — aggiorna o cancella (hard) un
    arco del grafo della BOZZA."""

    @extend_schema(request=_ARCO_SCHEMA, responses={200: inline_serializer(
        name="PraticheArcoUpdateResp", fields={"data": serializers.DictField()},
    )})
    def patch(self, request: Request, definizione_id: int, edge_kind: str,
              row_id: int) -> JsonResponse:
        return success_response(
            definizioni_service.update_arco(definizione_id, edge_kind, row_id, corpo_oggetto(request))
        )

    @extend_schema(responses={200: inline_serializer(
        name="PraticheArcoDeleteResp", fields={"data": serializers.DictField()},
    )})
    def delete(self, request: Request, definizione_id: int, edge_kind: str,
               row_id: int) -> JsonResponse:
        return success_response(definizioni_service.delete_arco(definizione_id, edge_kind, row_id))


# --- Le liste figlie di un'edizione (liste 120-126, R-C1, 2026-12-14) ---------
# I figli di un'edizione come liste configurabili dell'editor: pagina ed export
# dal BB `build_lista_figlia_views` sulla porta di amministrazione, su un
# percorso suo (`…/lista/`, `…/lista/export/`) e non su quello della risorsa,
# che resta il POST di creazione (decisione di Tid del 2026-09-28 per le liste
# figlie, confermata il 2026-12-14). Il padre e' la definizione (step, formule
# tempo, regole di generazione) o lo step (canali, handler di evento,
# competenze, prerequisiti): i prerequisiti sono una lista PER STEP, accanto
# agli altri figli dello step, e non un filtro su `archi/prerequisiti/`.
# ⚠️ `AdminAPIView`: nessun cancello di perimetro (le esenzioni del presidio
#    lo dicono); `lista_codice` da' la partenza (ordinamento e misura).


# Scopo: la coppia (lista, export) di una lista figlia di un'edizione. `tipo` =
#        chiave di `LISTE_FIGLIE`; il padre composto lo decide la lista.
def _coppia_figlia(tipo: str, schema_prefix: str, ordine_assente: str) -> tuple[type, type]:
    per_step = LISTE_FIGLIE[tipo].per_step
    return build_lista_figlia_views(
        schema_prefix=schema_prefix,
        operation_id=f"pratiche_definizione_{tipo}_lista",
        base=AdminAPIView,
        url_kwarg=("definizione_id", "step_id") if per_step else "definizione_id",
        pagina_call=(
            (lambda d, s, **kw: definizioni_service.pagina_figli_step(tipo, d, s, **kw))
            if per_step else
            (lambda d, **kw: definizioni_service.pagina_figli_definizione(tipo, d, **kw))
        ),
        colonne_ordinabili=LISTE_FIGLIE[tipo].ordine,
        ordine_assente=ordine_assente,
    )


_StepLista, _StepListaExport = _coppia_figlia("steps", "PraticheDefinizioneStep", "sequenza.")
_CanaliLista, _CanaliListaExport = _coppia_figlia("canali", "PraticheStepCanali", "codice del canale.")
_HandlerLista, _HandlerListaExport = _coppia_figlia(
    "handler_eventi", "PraticheStepHandlerEventi", "sequenza.")
_CompetenzeLista, _CompetenzeListaExport = _coppia_figlia(
    "competenze", "PraticheStepCompetenze", "unita' organizzativa.")
_PrerequisitiLista, _PrerequisitiListaExport = _coppia_figlia(
    "prerequisiti", "PraticheStepPrerequisiti", "codice dello step richiesto.")
_FormuleLista, _FormuleListaExport = _coppia_figlia(
    "formule_tempo", "PraticheDefinizioneFormuleTempo", "codice dello step di partenza.")
_RegoleLista, _RegoleListaExport = _coppia_figlia(
    "regole_generazione", "PraticheDefinizioneRegoleGenerazione", "codice dello step di origine.")


# ⭐ `lista_codice` come LETTERALE nel corpo della classe: e' la forma che
#    `test_perimetro_emittente_copertura` legge (vedi la factory).
# ⭐ `AdminAPIView` anche fra le basi, dopo quella della fabbrica (che ne deriva:
#    l'MRO non cambia). Il presidio legge le basi con `ast` e una base uscita da
#    una chiamata non la vede: senza, le sette liste risulterebbero «col
#    cancello» e le esenzioni motivate «da togliere».
class ApiDefinizioneStepListaView(_StepLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.definizione_step"


class ApiDefinizioneStepListaExportView(_StepListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.definizione_step"


class ApiStepCanaliListaView(_CanaliLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_canali"


class ApiStepCanaliListaExportView(_CanaliListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_canali"


class ApiStepHandlerEventiListaView(_HandlerLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_handler_eventi"


class ApiStepHandlerEventiListaExportView(_HandlerListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_handler_eventi"


class ApiStepCompetenzeListaView(_CompetenzeLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_competenze"


class ApiStepCompetenzeListaExportView(_CompetenzeListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_competenze"


class ApiStepPrerequisitiListaView(_PrerequisitiLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_prerequisiti"


class ApiStepPrerequisitiListaExportView(_PrerequisitiListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.step_prerequisiti"


class ApiDefinizioneFormuleTempoListaView(_FormuleLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.definizione_formule_tempo"


class ApiDefinizioneFormuleTempoListaExportView(_FormuleListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.definizione_formule_tempo"


class ApiDefinizioneRegoleGenerazioneListaView(_RegoleLista, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.definizione_regole_generazione"


class ApiDefinizioneRegoleGenerazioneListaExportView(_RegoleListaExport, AdminAPIView):  # type: ignore[valid-type, misc]  # base costruita da una fabbrica
    lista_codice = "pratiche.definizione_regole_generazione"
