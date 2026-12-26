# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API view per parametri di sistema con risoluzione override.
#        Endpoint:
#        - GET    /api/v1/core/parameters/defaults/                — risoluzione N parametri
#        - GET    /api/v1/core/parameters/settings/                — lista parametri per utente con livelli
#        - GET    /api/v1/core/parameters/settings/personalizzazioni/ — per chi e' personalizzato un parametro (admin)
#        - POST   /api/v1/core/parameters/settings/override/       — upsert override personale o emittente
#        - DELETE /api/v1/core/parameters/settings/override/<id>/  — rimuovi override personale o emittente
#        Lo scope ('user'|'emittente') determina la fascia di applicazione.
#        Lo scope 'emittente' e' riservato agli amministratori. Lo e' anche
#        l'override personale di una soglia di autorizzazione, o di un altro
#        utente (S-2, D-VS-1 e D-VS-8).
# ------------------------------------------------------------

from __future__ import annotations

from django.contrib.auth.models import User
from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request


from apps.anagrafiche.services.billing_account_service import categoria_cliente_da_query
from apps.core.api.base_views import AdminAPIView, DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json, utente_autenticato
from apps.core.api.openapi_params import param_ricerca_full, parametri_ordinamento
from apps.core.api.payload_validators import parse_list_params, qp_int_optional, qp_str
from apps.core.api.permissions import IsAdminZeroERP
from apps.core.api.success_responses import success_response
from apps.core.db.parameter_repository import MAX_CODES
from apps.core.services.error_manager import ErrorManager
from apps.core.services.parameter_service import ParameterService, contesto_cascata
from apps.core.services.perimetro_emittente import emittente_per_scrivere
from apps.core.services.payload_helpers import (
    INTEGER_MAX,
    SIGNED_INT_RE,
    SMALLINT_MAX,
    SMALLINT_MIN,
    PayloadValidator,
)
from apps.core.services.utente_per_id import utente_per_id
from apps.core.services.list_helpers import pagina_con_totale


# Scope override consentiti dal payload del POST.
# - user:               override personale (qualunque utente, default). Di una soglia
#                       di autorizzazione, o di un altro utente (`django_user_id`):
#                       admin-only
# - emittente:          override per emittente (admin-only, l'emittente scelto in alto:
#                       BB `emittente_per_scrivere`)
# - categoria_cliente:  override per categoria cliente (admin-only, id esplicito
#                       nel payload/query param). Phase B 2026-05-19 cascata
#                       parametri (cf. migration 20260519-01).
SCOPE_USER = "user"
SCOPE_EMITTENTE = "emittente"
SCOPE_CATEGORIA_CLIENTE = "categoria_cliente"
ALLOWED_SCOPES = (SCOPE_USER, SCOPE_EMITTENTE, SCOPE_CATEGORIA_CLIENTE)

_CORPO = PayloadValidator(validation_code="E_PARAMETER_VALIDATION")


# Scopo: Verifica che l'utente corrente sia SUPER_ADMIN.
#        Riusa la logica di IsAdminZeroERP (l'argomento `view` non e' usato
#        dall'implementazione, quindi passare None e' sicuro per questo check).
def _is_admin(request: Request) -> bool:
    return IsAdminZeroERP().has_permission(request, view=None)


# Scopo: Verifica che l'operazione su scope='emittente' sia consentita e
#        restituisce l'emittente_fiscale_id da usare per l'override.
#        Solleva E_PERMISSION_DENIED se non admin. Centralizza il controllo
#        riusato da POST e DELETE.
# ⭐ L'emittente e' quello su cui SCRIVE chi agisce (BB `emittente_per_scrivere`):
#    l'emittente scelto in alto. In «tutti gli emittenti» 400
#    `E_EMITTENTE_NON_RISOLTO`.
# ⛔ Fino al 2026-11-25 veniva da `get_emittente_fiscale_id_for_user`, che per il
#    super admin (senza riga in `config.user_emittenti_fiscali`) ripiegava sempre
#    sul gestore globale: l'override per emittente si scriveva su quello anche con
#    un altro emittente scelto (E1-1 di brief-be-fe-BB-audit §6.1).
def _require_admin_emittente_id(request: Request) -> int:
    ErrorManager.require(
        _is_admin(request),
        code="E_PERMISSION_DENIED",
        message="Solo gli amministratori possono operare sugli override a livello emittente.",
    )
    return emittente_per_scrivere(
        utente_autenticato(request),
        function_name="core.views_parameters.override_emittente",
    )


# Scopo: Verifica che l'operazione su scope='categoria_cliente' sia consentita
#        e ritorna l'id categoria estratto dal payload (POST) o dal query
#        param (DELETE). Solleva E_PERMISSION_DENIED se non admin,
#        E_PARAMETER_VALIDATION se id assente o non positivo.
def _require_admin_categoria_cliente_id(
    request: Request, *, raw_id: int | str | None,
) -> int:
    ErrorManager.require(
        _is_admin(request),
        code="E_PERMISSION_DENIED",
        message=(
            "Solo gli amministratori possono operare sugli override "
            "a livello categoria cliente."
        ),
    )
    cat_id: int | None = None
    if isinstance(raw_id, int) and not isinstance(raw_id, bool):
        cat_id = raw_id
    elif isinstance(raw_id, str) and SIGNED_INT_RE.fullmatch(raw_id.strip()):
        # La forma del BB (cifre ASCII): rifiuta "--5", "++1", "1.0" e "٣".
        # Fino al 2026-11-24 era una copia locale con `\d`, che ammetteva le
        # cifre non ASCII (brief-be-fe-BB-audit §2.3).
        cat_id = int(raw_id.strip())
    ErrorManager.require(
        cat_id is not None and cat_id > 0,
        code="E_PARAMETER_VALIDATION",
        message="categoria_cliente_id deve essere un intero positivo.",
        context={"categoria_cliente_id": raw_id},
    )
    assert cat_id is not None
    return cat_id


# Scopo: L'utente su cui agisce una richiesta sui livelli personali: quello
#        indicato, o chi chiama. Un altro utente lo indica solo chi amministra
#        (D-VS-8), e deve esistere: senza la domanda, un id sbagliato arriverebbe
#        alla FK del DB.
def _utente_indicato(request: Request, indicato: int | None) -> User:
    chiamante = utente_autenticato(request)
    if indicato is None or indicato == chiamante.id:
        return chiamante
    ErrorManager.require(
        _is_admin(request),
        code="E_PERMISSION_DENIED",
        message="Solo gli amministratori possono operare sui parametri di un altro utente.",
    )
    utente = utente_per_id(indicato) if indicato <= INTEGER_MAX else None
    ErrorManager.require(
        utente is not None,
        code="E_PARAMETER_VALIDATION",
        message="L'utente indicato non esiste.",
        context={"field": "django_user_id"},
    )
    assert utente is not None
    return utente


# Scopo: Una soglia di autorizzazione (quanto sconto senza approvazione) non la
#        scrive l'interessato: l'override personale e' di chi amministra (S-2,
#        D-VS-1). ⭐ La regola e' del DB
#        (`config.trgfn_parameter_overrides_guard_soglia`, E_PERMESSO_NEGATO):
#        qui il rifiuto arriva prima, con la frase del dominio.
def _richiedi_admin_su_soglia(request: Request, *, soglia: bool) -> None:
    ErrorManager.require(
        not soglia or _is_admin(request),
        code="E_PERMISSION_DENIED",
        message="Questo parametro e' una soglia di autorizzazione: lo cambia solo un amministratore.",
    )


# Scopo: Normalizza e valida lo scope ricevuto da payload o query string.
#        Default 'user' se assente. Solleva E_PARAMETER_VALIDATION se non valido.
def _parse_scope(raw: str | None) -> str:
    scope = (raw or SCOPE_USER).strip().lower()
    ErrorManager.require(
        scope in ALLOWED_SCOPES,
        code="E_PARAMETER_VALIDATION",
        message=f"Scope override non valido: '{scope}'.",
    )
    return scope


# Scopo: il contesto della cascata per l'utente della richiesta: il BB
#        `contesto_cascata` (`core/services/parameter_service`) (utente, gruppi, emittente di chi
#        agisce). La cascade override (user → group → emittente → default) e'
#        identity-based, non un filtro di scope: per i filtri di scope dati usare
#        `get_scope_user_id` (apps/core/api/endpoint_helpers.py).
# ⛔ Fino al 2026-11-25 l'emittente era `get_emittente_fiscale_id_for_user`: al
#    super admin rispondeva sempre il gestore globale (E1-1 di
#    brief-be-fe-BB-audit §6.1). Dal 2026-11-25 il contesto lo costruisce il BB
#    (E1-5), e questa funzione resta il suo adattatore per le view.
def get_user_context(request: Request) -> dict:
    return contesto_cascata(utente_autenticato(request))


class ParameterDefaultsView(DomainAPIView):
    """Risolve N parametri di sistema con override per l'utente loggato."""

    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="codes",
                type=str,
                location=OpenApiParameter.QUERY,
                description="Codici parametro separati da virgola (es. DEFAULT_IVA_ID,DEFAULT_CURRENCY).",
                required=True,
            ),
        ],
        responses={
            200: inline_serializer(
                name="ParameterDefaultsResponse",
                fields={
                    "data": serializers.DictField(
                        child=serializers.CharField(),
                        help_text="Mappa {code: valore_risolto}",
                    ),
                },
            )
        },
    )
    # Scopo: Restituisce i valori risolti (con override utente) per i codici richiesti.
    #        I codici non trovati vengono esclusi dal risultato.
    def get(self, request: Request) -> JsonResponse:
        raw_codes = request.query_params.get("codes", "")
        codes = [c.strip() for c in raw_codes.split(",") if c.strip()]
        if not codes:
            return success_response({})
        codes = codes[:MAX_CODES]

        svc = ParameterService()
        ctx = get_user_context(request)
        defaults = svc.get_defaults(codes, **ctx)
        return success_response(defaults)


class ParameterSettingsView(DomainAPIView):
    """La pagina della lista `config.parametri_impostazioni`: i parametri con i
    valori a ogni livello di scope per l'utente loggato (dal 2026-10-31 a
    catalogo: pagina, ricerca, ordinamento; prima la lista intera)."""

    skip_area_check = True
    is_search_endpoint = True
    lista_codice = "config.parametri_impostazioni"

    @extend_schema(
        summary="Lista parametri con livelli override",
        description=(
            "Restituisce tutti i parametri di sistema con i valori a ogni livello "
            "(default, emittente, gruppo, categoria_cliente, utente) e il valore "
            "risolto finale. Cascata: user > categoria_cliente > group > emittente > default. "
            "`ammette_override` dice la famiglia: a false il parametro vale per tutti, i "
            "livelli sono null, il valore risolto e' il default e l'override e' rifiutato "
            "(400 E_PARAMETER_OVERRIDE_NON_AMMESSO). "
            "`soglia_autorizzazione` a true: il parametro e' un permesso, e i suoi override, "
            "anche il personale, li scrive solo chi amministra."
        ),
        parameters=[
            OpenApiParameter(
                name="categoria_cliente_id", type=int,
                location=OpenApiParameter.QUERY, required=False,
                description=(
                    "Smallint opzionale: se valorizzato attiva il livello "
                    "categoria_cliente fra user e group, valorizzando "
                    "`categoria_cliente_value` e `categoria_cliente_override_id` "
                    "nelle righe risultato. Non numerico o <= 0 → 400 "
                    "E_VALIDATION_INPUT."
                ),
            ),
            OpenApiParameter(
                name="billing_account_id", type=int,
                location=OpenApiParameter.QUERY, required=False,
                description=(
                    "Alternativa a categoria_cliente_id: deriva la categoria dal "
                    "BA indicato via anagrafiche.billing_account.categoria_cliente_id. "
                    "Ignorato se categoria_cliente_id e' valorizzato (priorita' al "
                    "valore esplicito). Non numerico o <= 0 → 400 "
                    "E_VALIDATION_INPUT; BA inesistente o fuori scope → 404 "
                    "E_ANAG_NOT_FOUND."
                ),
            ),
            OpenApiParameter(
                name="django_user_id", type=int,
                location=OpenApiParameter.QUERY, required=False,
                description=(
                    "Admin: i livelli gruppo e utente, e il valore risolto, di questo "
                    "utente invece che di chi chiama. Un altro utente da non admin → 403 "
                    "E_PERMISSION_DENIED; inesistente → 400 E_PARAMETER_VALIDATION."
                ),
            ),
            OpenApiParameter(
                name="code", type=str,
                location=OpenApiParameter.QUERY, required=False,
                description="Il solo parametro con questo codice (uguaglianza esatta).",
            ),
            param_ricerca_full(),
            OpenApiParameter(name="limit", type=int, location=OpenApiParameter.QUERY, required=False),
            OpenApiParameter(name="offset", type=int, location=OpenApiParameter.QUERY, required=False),
            *parametri_ordinamento("`code` | `description`.", senza="code"),
        ],
        responses={
            200: inline_serializer(
                name="ParameterSettingsResponse",
                fields={"data": serializers.DictField(help_text="Pagina della lista parametri con livelli override")},
            )
        },
    )
    # Scopo: Restituisce una pagina della lista parametri con i valori a ogni
    #        livello di scope e il valore risolto finale per l'utente corrente.
    #        L'emittente e' quello di chi agisce (`get_user_context`). In «tutti
    #        gli emittenti» la lista e' sbarrata dal cancello di `lista_codice`;
    #        None resta solo all'operatore senza emittente, che di override per
    #        emittente non ne ha (il LEFT JOIN su NULL non trova niente, ed e'
    #        la risposta giusta).
    #        Post brief DB 2026-05-19 (migration 20260519-01): accetta
    #        `categoria_cliente_id` come query param (esplicito) oppure
    #        `billing_account_id` (deriva la categoria dal BA col BB
    #        `categoria_cliente_da_query`: BA che non risulta → 404).
    #        Priorita': esplicito > derivato. Se nessuno dei due, il livello
    #        categoria resta NULL nelle righe (`categoria_cliente_value` NULL).
    def get(self, request: Request) -> JsonResponse:
        svc = ParameterService()
        ctx = get_user_context(request)
        qp = request.query_params

        django_user_id = ctx["django_user_id"]
        group_ids = ctx["group_ids"]
        emittente_fiscale_id = ctx["emittente_fiscale_id"]
        # I livelli di un altro utente (D-VS-8): cambiano utente e gruppi.
        # L'emittente resta quello su cui sta lavorando chi amministra.
        indicato = _utente_indicato(request, qp_int_optional(
            qp.get("django_user_id"), "django_user_id", min_val=1, max_val=INTEGER_MAX,
        ))
        if indicato.id != django_user_id:
            django_user_id = indicato.id
            group_ids = list(indicato.groups.values_list("id", flat=True))

        # Risoluzione categoria_cliente_id: esplicito > derivato da BA.
        # Guard `> 0`: rifiuta 0/negativi invece di passarli in silenzio al DB
        # (LEFT JOIN no-match, l'utente non capirebbe perche'
        # categoria_cliente_value resta null). Non numerico o <= 0 →
        # ValueError → 400 E_VALIDATION_INPUT, come `billing_account_id` qui
        # sotto: un query string malformato e' un dato di input (api.md
        # §Query params), non un valore di parametro di configurazione
        # (`E_PARAMETER_VALIDATION`, che restava qui fino al 2026-10-08).
        # ⚠️ Tetto smallint: il valore arriva al `%s::smallint` di
        # `script.fn_list_parameters_for_user` (oltre, un 500).
        categoria_cliente_id = qp_int_optional(
            qp.get("categoria_cliente_id"), "categoria_cliente_id",
            min_val=SMALLINT_MIN, max_val=SMALLINT_MAX,
        )
        if categoria_cliente_id is not None:
            if categoria_cliente_id <= 0:
                raise ValueError("categoria_cliente_id_invalid")
        else:
            # BA che non risulta (inesistente o fuori scope RLS) → 404, F-6.
            categoria_cliente_id = categoria_cliente_da_query(qp.get("billing_account_id"))

        p = parse_list_params(qp, default_order="code")
        results, total = svc.list_parameters_for_user(
            django_user_id=django_user_id,
            group_ids=group_ids,
            emittente_fiscale_id=emittente_fiscale_id,
            categoria_cliente_id=categoria_cliente_id,
            code=qp_str(qp.get("code")),
            search=p["search"],
            order_by=p["order_by"],
            order_dir=p["order_dir"],
            limit=p["limit"],
            offset=p["offset"],
        )
        return success_response(pagina_con_totale(results, total))


class ParameterPersonalizzazioniView(AdminAPIView):
    """Per chi e' personalizzato un parametro: gli utenti e le categorie cliente
    con un valore loro. Solo `SUPER_ADMIN`: nomina ogni utente."""

    @extend_schema(
        summary="Utenti e categorie cliente con un valore loro per un parametro",
        parameters=[
            OpenApiParameter(
                name="code", type=str, location=OpenApiParameter.QUERY, required=True,
                description="Codice del parametro (uguaglianza esatta).",
            ),
        ],
        responses={
            200: inline_serializer(
                name="ParameterPersonalizzazioniResponse",
                fields={"data": inline_serializer(
                    name="ParameterPersonalizzazioniData",
                    fields={
                        "utenti": serializers.ListField(child=serializers.DictField()),
                        "categorie_cliente": serializers.ListField(child=serializers.DictField()),
                    },
                )},
            )
        },
    )
    # Scopo: Gli override accesi del parametro, per utente e per categoria.
    def get(self, request: Request) -> JsonResponse:
        return success_response(
            ParameterService().list_personalizzazioni(request.query_params.get("code")),
        )


class ParameterOverrideView(DomainAPIView):
    """Crea/aggiorna un override per un parametro a scope personale, emittente
    o categoria_cliente.

    Scope ammessi:
    - "user"               → override personale (default per qualunque utente). Di una
                             soglia di autorizzazione, o di un altro utente
                             (`django_user_id`), solo per gli admin
    - "emittente"          → override valido per tutti gli utenti dell'emittente
                             scelto in alto (riservato agli admin; in «tutti
                             gli emittenti» 400 E_EMITTENTE_NON_RISOLTO)
    - "categoria_cliente"  → override valido per tutti gli utenti che operano
                             su BA della categoria indicata (riservato agli admin,
                             id passato nel payload). Phase B 2026-05-19.
    """

    skip_area_check = True

    @extend_schema(
        summary="Crea o aggiorna override parametro",
        request=inline_serializer(
            name="ParameterOverrideRequest",
            fields={
                "parameter_code": serializers.CharField(
                    help_text=(
                        "Codice del parametro da sovrascrivere. Un parametro che "
                        "vale per tutti (ammette_override false nella lista) e' "
                        "rifiutato dal DB: 400 E_PARAMETER_OVERRIDE_NON_AMMESSO."
                    ),
                ),
                "value": serializers.CharField(
                    help_text="Nuovo valore dell'override",
                ),
                "scope": serializers.ChoiceField(
                    choices=list(ALLOWED_SCOPES),
                    required=False,
                    help_text=(
                        "Scope: 'user' (default), 'emittente' (admin: l'emittente "
                        "scelto in alto; in «tutti gli emittenti» 400 "
                        "E_EMITTENTE_NON_RISOLTO), 'categoria_cliente' (admin, "
                        "richiede categoria_cliente_id)."
                    ),
                ),
                "categoria_cliente_id": serializers.IntegerField(
                    required=False,
                    help_text="Obbligatorio se scope='categoria_cliente'",
                ),
                "django_user_id": serializers.IntegerField(
                    required=False,
                    help_text=(
                        "Solo con scope='user': l'utente a cui vale l'override. Assente = "
                        "chi chiama; un altro utente solo da admin (403 E_PERMISSION_DENIED)."
                    ),
                ),
            },
        ),
        responses={
            200: inline_serializer(
                name="ParameterOverrideResponse",
                fields={
                    "data": serializers.DictField(
                        help_text="ID dell'override creato/aggiornato + scope",
                    ),
                },
            )
        },
    )
    # Scopo: Crea o aggiorna un override per il parametro indicato.
    #        Lo scope determina la fascia di applicazione.
    def post(self, request: Request) -> JsonResponse:
        svc = ParameterService()

        def handler(payload: dict) -> dict:
            scope = _parse_scope(payload.get("scope"))
            raw_value = payload.get("value")
            # ⛔ Un override senza valore e' un 400 sul campo, non un override
            #    vuoto: fino al 2026-10-21 `value` assente o `null` diventava `""`
            #    e si scriveva, con un 200 (brief-be-verifica-documentazione-api
            #    §B6). La stringa vuota ESPLICITA resta un valore.
            ErrorManager.require(
                raw_value is not None,
                code="E_PARAMETER_VALIDATION",
                message="Valore dell'override obbligatorio.",
                context={"field": "value"},
            )
            # ⛔ Il valore di un parametro e' TESTO (la colonna e il drawer):
            #    `str()` su un JSON qualunque scriveva `true` come "True" e un
            #    oggetto come "{'a': 1}", con un 200.
            ErrorManager.require(
                isinstance(raw_value, str),
                code="E_PARAMETER_VALIDATION",
                message="Il valore dell'override dev'essere una stringa.",
                detail=f"value={type(raw_value).__name__}",
                context={"field": "value"},
            )
            assert isinstance(raw_value, str)
            value = raw_value
            parameter_code = payload.get("parameter_code", "")
            # Un codice non stringa arrivava a `.strip()` nel service: un 500.
            ErrorManager.require(
                isinstance(parameter_code, str),
                code="E_PARAMETER_VALIDATION",
                message="Codice parametro non valido.",
                context={"field": "parameter_code"},
            )

            if scope == SCOPE_EMITTENTE:
                emittente_fiscale_id = _require_admin_emittente_id(request)
                override_id = svc.upsert_emittente_override(
                    parameter_code=parameter_code,
                    emittente_fiscale_id=emittente_fiscale_id,
                    value=value,
                )
            elif scope == SCOPE_CATEGORIA_CLIENTE:
                categoria_cliente_id = _require_admin_categoria_cliente_id(
                    request, raw_id=payload.get("categoria_cliente_id"),
                )
                override_id = svc.upsert_categoria_cliente_override(
                    parameter_code=parameter_code,
                    categoria_cliente_id=categoria_cliente_id,
                    value=value,
                )
            else:
                utente = _utente_indicato(
                    request, _CORPO.optional_positive_int(payload, "django_user_id"),
                )
                _richiedi_admin_su_soglia(
                    request, soglia=svc.e_soglia_autorizzazione(parameter_code),
                )
                override_id = svc.upsert_user_override(
                    parameter_code=parameter_code,
                    django_user_id=utente.id,
                    value=value,
                )

            return {"override_id": override_id, "scope": scope}

        return handle_post_json(request, handler=handler)


class ParameterOverrideDeleteView(DomainAPIView):
    """Rimuove un override (personale, emittente o categoria_cliente).

    Lo scope viene passato come query string ?scope=user|emittente|categoria_cliente
    (default 'user'). Gli scope 'emittente' e 'categoria_cliente' richiedono ruolo admin.
    Per scope='categoria_cliente' serve anche `?categoria_cliente_id=<id>`.
    Con scope='user', `?django_user_id=<id>` indica un altro utente (admin); la
    personalizzazione di una soglia di autorizzazione la toglie solo un admin.
    """

    skip_area_check = True

    @extend_schema(
        summary="Rimuovi override parametro",
        parameters=[
            OpenApiParameter(
                name="scope",
                type=str,
                location=OpenApiParameter.QUERY,
                description=(
                    "Scope dell'override: 'user' (default), 'emittente' (l'emittente "
                    "scelto in alto; in «tutti gli emittenti» 400 "
                    "E_EMITTENTE_NON_RISOLTO), 'categoria_cliente'."
                ),
                required=False,
            ),
            OpenApiParameter(
                name="categoria_cliente_id",
                type=int,
                location=OpenApiParameter.QUERY,
                description="Obbligatorio se scope='categoria_cliente'.",
                required=False,
            ),
            OpenApiParameter(
                name="django_user_id",
                type=int,
                location=OpenApiParameter.QUERY,
                description=(
                    "Solo con scope='user': l'utente dell'override. Assente = chi chiama; "
                    "un altro utente solo da admin."
                ),
                required=False,
            ),
        ],
        responses={
            200: inline_serializer(
                name="ParameterOverrideDeleteResponse",
                fields={
                    "data": serializers.DictField(
                        help_text="Conferma eliminazione",
                    ),
                },
            )
        },
    )
    # Scopo: Rimuove un override per il parametro indicato.
    def delete(self, request: Request, override_id: int) -> JsonResponse:
        svc = ParameterService()
        scope = _parse_scope(request.query_params.get("scope"))

        if scope == SCOPE_EMITTENTE:
            emittente_fiscale_id = _require_admin_emittente_id(request)
            svc.delete_emittente_override(
                override_id=override_id,
                emittente_fiscale_id=emittente_fiscale_id,
            )
        elif scope == SCOPE_CATEGORIA_CLIENTE:
            categoria_cliente_id = _require_admin_categoria_cliente_id(
                request, raw_id=request.query_params.get("categoria_cliente_id"),
            )
            svc.delete_categoria_cliente_override(
                override_id=override_id,
                categoria_cliente_id=categoria_cliente_id,
            )
        else:
            utente = _utente_indicato(request, qp_int_optional(
                request.query_params.get("django_user_id"), "django_user_id",
                min_val=1, max_val=INTEGER_MAX,
            ))
            # Togliere l'override restrittivo messo dall'amministratore alza la
            # soglia quanto scriverne uno piu' alto.
            _richiedi_admin_su_soglia(request, soglia=svc.e_override_di_soglia(override_id))
            svc.delete_user_override(override_id=override_id, django_user_id=utente.id)

        return success_response({"deleted": True, "scope": scope})
