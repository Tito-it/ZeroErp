from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request
from apps.core.api.openapi_params import parametri_finestra
from apps.core.api.base_views import DomainAPIView
from apps.core.api.permissions import richiedi_se_stesso_o_amministratore

from apps.core.api.error_responses import exception_to_error_response
from apps.core.api.payload_validators import pagina_da_query, qp_bool_optional, qp_iso_date_optional
from apps.core.api.success_responses import success_response
from apps.core.api.throttling import SearchBurstRateThrottle
from apps.core.services.lookup_service import fn_list_lookup_codici
from apps.core.services.permissions_resolver import PermissionResolver
from apps.core.services.service_errors import ServiceError
from apps.core.services.utente_per_id import utente_per_id

# Endpoint diagnostici core: utili per verificare contratto error envelope API.


class ApiDiagnosticsErrorEnvelope(DomainAPIView):
    skip_area_check = True
    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="kind",
                type=str,
                location=OpenApiParameter.QUERY,
                enum=["generic", "retryable", "not_found"],
                description="Tipo errore diagnostico da simulare.",
                required=False,
            )
        ],
        responses={
            500: inline_serializer(
                name="CoreDiagnosticsErrorEnvelopeResponse",
                fields={
                    "error": serializers.DictField(),
                    "meta": serializers.DictField(required=False),
                },
            )
        },
    )
    # Scopo: Gestisce la richiesta HTTP GET del relativo endpoint API.
    def get(self, request: Request) -> JsonResponse:
        kind = request.query_params.get("kind", "generic")

        if kind == "retryable":
            exc = ServiceError(
                code="E_DATABASE_RETRYABLE",
                message="Conflitto transazionale, riprovare.",
                retryable=True,
            )
        elif kind == "not_found":
            exc = ServiceError(
                code="E_PIPELINE_LOTTO_NOT_FOUND",
                message="Lotto pipeline non trovato.",
                detail="Lotto non trovato (diagnostica core).",
            )
        else:
            exc = ServiceError(
                code="E_GENERICO",
                message="Errore diagnostico core.",
                detail="Endpoint diagnostico error-envelope.",
            )

        return exception_to_error_response(exc)




class ApiLookupCodici(DomainAPIView):
    skip_area_check = True
    is_search_endpoint = True
    throttle_classes = [SearchBurstRateThrottle]

    @extend_schema(
        parameters=[
            OpenApiParameter(name="rel", type=str, location=OpenApiParameter.QUERY, required=True, description="Relazione config da interrogare (es. config.stati_sdi)."),
            OpenApiParameter(name="search", type=str, location=OpenApiParameter.QUERY, required=False, description="Ricerca libera su codice o descrizione (ILIKE, OR). Es. 'fat' restituisce tutti i record il cui codice o descrizione contiene 'fat'."),
            OpenApiParameter(name="order_col", type=str, location=OpenApiParameter.QUERY, required=False, enum=["codice", "descrizione"], description="Colonna di ordinamento (default: descrizione)."),
            OpenApiParameter(name="order_dir", type=str, location=OpenApiParameter.QUERY, required=False, enum=["asc", "desc"], description="Direzione ordinamento (default: asc)."),
            OpenApiParameter(name="attivo_only", type=bool, location=OpenApiParameter.QUERY, required=False, description="Filtra solo record attivi (default: true)."),
            OpenApiParameter(name="includi_obsoleti", type=bool, location=OpenApiParameter.QUERY, required=False, description="Includi voci di catalogo obsolete (obsoleto_dal <= oggi). Default: true (mostra tutto). Passare false nella selezione-per-il-nuovo per nascondere gli obsoleti."),
            *parametri_finestra(),
        ],
        responses={
            200: inline_serializer(
                name="CoreLookupCodiciResponse",
                fields={
                    "data": inline_serializer(
                        name="CoreLookupCodiciData",
                        fields={
                            "count": serializers.IntegerField(),
                            "results": serializers.ListField(child=serializers.DictField()),
                        },
                    ),
                    "meta": serializers.DictField(required=False),
                },
            )
        },
    )
    # Scopo: Restituisce via GET l'elenco paginato dei codici/descrizioni di una tabella config
    # con ricerca ILIKE opzionale su codice e descrizione.
    def get(self, request: Request) -> JsonResponse:
        rel = (request.query_params.get("rel") or "").strip()

        raw_search = request.query_params.get("search")
        search = raw_search.strip() or None if raw_search is not None else None

        order_col = request.query_params.get("order_col", "descrizione").strip() or "descrizione"
        order_dir = request.query_params.get("order_dir", "asc").strip() or "asc"

        attivo_only = qp_bool_optional(request.query_params.get("attivo_only"), "attivo_only", default=True)
        # Default true = comportamento storico (mostra tutto, anche gli obsoleti):
        # è il chiamante "selezione per il nuovo" a passare false per nasconderli.
        includi_obsoleti = qp_bool_optional(request.query_params.get("includi_obsoleti"), "includi_obsoleti", default=True)

        limit, offset = pagina_da_query(request.query_params)

        data = fn_list_lookup_codici(
            rel=rel,
            search=search,
            order_col=order_col,
            order_dir=order_dir,
            attivo_only=attivo_only,
            includi_obsoleti=includi_obsoleti,
            limit=limit,
            offset=offset,
        )
        return success_response(data)


# Scopo: L'utente consultato dall'audit dei permessi, o 404.
#        `user_id` arriva dall'URL: un id che non esiste e' un «non trovato»
#        (E-4 di analisi-be-difetti-emersi-verifica-doc-api-core). Fino al
#        2026-10-08 le due view (audit e i permessi effettivi, ritirati il
#        2026-12-01) lo scrivevano ciascuna per conto suo con
#        `E_CORE_VALIDATION` (DATO_ERRATO), cioe' 400.
def _utente_target(user_id: int):
    utente = utente_per_id(user_id)
    if utente is None:
        raise ServiceError(
            code="E_AMM_UTENTE_NOT_FOUND",
            message="Utente non trovato.",
            detail=f"Nessun utente con id={user_id}.",
            context={"user_id": user_id},
        )
    return utente


class ApiPermessiAudit(DomainAPIView):
    skip_area_check = True
    @extend_schema(
        parameters=[
            OpenApiParameter(name="data_da", type=str, location=OpenApiParameter.QUERY, required=False, description="Filtro data inizio (YYYY-MM-DD)."),
            OpenApiParameter(name="data_a", type=str, location=OpenApiParameter.QUERY, required=False, description="Filtro data fine (YYYY-MM-DD)."),
            OpenApiParameter(name="tabella", type=str, location=OpenApiParameter.QUERY, required=False, description="Filtro singola tabella sorgente (es. user_override_aree)."),
            *parametri_finestra(),
        ],
        responses={
            200: inline_serializer(
                name="CorePermessiAuditResponse",
                fields={
                    "data": inline_serializer(
                        name="CorePermessiAuditData",
                        fields={
                            "user_id": serializers.IntegerField(),
                            "count": serializers.IntegerField(),
                            "results": serializers.ListField(child=serializers.DictField()),
                        },
                    ),
                    "meta": serializers.DictField(required=False),
                },
            )
        },
    )
    # Scopo: Restituisce via GET la timeline audit delle modifiche ai permessi di un utente.
    # Interroga le 8 tabelle storico permessi (5 per utente + 3 per reparto) con
    # filtri opzionali e paginazione. L'elenco e' `PermissionsAuditRepository`.
    # Solo SUPER_ADMIN puo' consultare altri utenti.
    def get(self, request: Request, user_id: int) -> JsonResponse:
        from apps.core.db.permissions_audit_repository import PermissionsAuditRepository

        # La policy «se stesso o amministratore»: il BB condiviso.
        richiedi_se_stesso_o_amministratore(
            request.user, user_id, cache={},
            detail="Solo un amministratore (SUPER_ADMIN) puo' consultare l'audit permessi di un altro utente.",
        )

        target_user = _utente_target(user_id)

        # Scopo: Parse query params.
        data_da = qp_iso_date_optional(request.query_params.get("data_da"), "data_da")
        data_a = qp_iso_date_optional(request.query_params.get("data_a"), "data_a")
        tabella = request.query_params.get("tabella")
        if tabella:
            tabella = tabella.strip() or None
        if tabella and tabella not in PermissionsAuditRepository._VALID_TABLE_NAMES:
            raise ServiceError(
                code="E_CORE_VALIDATION",
                message="Tabella non valida.",
                detail=f"Tabella '{tabella}' non riconosciuta. Valori ammessi: {sorted(PermissionsAuditRepository._VALID_TABLE_NAMES)}.",
            )
        # ⛔ La finestra dal BB (dal 2026-10-21 un dialetto solo, `limit`/
        #    `offset`): fuori dai limiti la riporta `limiti_pagina`, illeggibile
        #    e' un 400 (prima `page=0` dava un OFFSET negativo, F-4).
        limit, offset = pagina_da_query(request.query_params)

        # Scopo: Risolve UO dell'utente target per includere tabelle reparto.
        target_cache: dict = {}
        uo_id = PermissionResolver.get_unita_organizzativa_id(
            target_user, cache=target_cache
        )

        repo = PermissionsAuditRepository()
        result = repo.list_audit_events(
            auth_user_id=user_id,
            uo_id=uo_id,
            data_da=data_da,
            data_a=data_a,
            tabella=tabella,
            limit=limit,
            offset=offset,
        )
        result["user_id"] = user_id
        return success_response(result)


