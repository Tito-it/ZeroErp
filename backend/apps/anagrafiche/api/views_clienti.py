# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API views clienti — view sottili, logica nel service.
#        Lista paginata, dettaglio, creazione cliente.
#        Ref: docs/it/dev/work-in-progress/sviluppo-gestione-clienti.md
# ------------------------------------------------------------

from __future__ import annotations

from django.http import HttpResponse, JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.openapi_params import param_ricerca_full, parametri_ordinamento
from apps.core.api.payload_validators import (
    corpo_oggetto,
    parse_list_params,
    qp_bool_optional,
    qp_int_optional,
    qp_uuid_optional,
)
from apps.core.api.success_responses import success_response
from apps.core.services.permissions_resolver import PermissionResolver
from apps.anagrafiche.api.schema_indirizzo import campi_indirizzo_madre
from apps.anagrafiche.error_codes import E_ANAG_VALIDAZIONE
from apps.anagrafiche.oggetti_permesso import FIGLI_DELLA_NASCITA
from apps.anagrafiche.services.clienti_service import ClientiService
from apps.ui.api.export_helpers import build_export_response, parse_export_format
from apps.ui.services.lista_export_service import EXPORT_MAX_ROWS
from apps.core.services.error_manager import ErrorManager
from apps.core.services.list_helpers import collezione_completa, pagina_con_totale


# =================================================================
# Clienti lista + crea
# =================================================================

class ClientiView(DomainAPIView):
    """GET lista paginata, POST crea cliente."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")
    # La nascita scrive anche i figli: serve la scrittura su ognuno (D-SO-4).
    post_figli_scritti = FIGLI_DELLA_NASCITA
    is_search_endpoint = True
    lista_codice = "anagrafiche.clienti"

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            OpenApiParameter(name="utility_id", type=int, required=False),
            OpenApiParameter(name="stato_cliente_id", type=int, required=False),
            OpenApiParameter(name="da_verificare", type=bool, required=False),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
            *parametri_ordinamento(),
        ],
        responses={200: inline_serializer(name="ClientiListResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista paginata clienti con search e filtri utility/stato.
    #        Applica scope emittente fiscale (refactor operatore-emittenti,
    #        BE-3.5): un operatore vede solo i clienti dei BA del proprio
    #        emittente; admin globale/"0 emittenti" bypassano
    #        (emittente_ids = None).
    def get(self, request: Request) -> JsonResponse:
        p = parse_list_params(request.query_params, default_order="ragione_sociale_completa")
        utility_id = qp_int_optional(request.query_params.get("utility_id"), "utility_id", min_val=0)
        stato_id = qp_int_optional(request.query_params.get("stato_cliente_id"), "stato_cliente_id", min_val=0)
        da_verificare = qp_bool_optional(request.query_params.get("da_verificare"), "da_verificare")
        # sr_ids perche' la query filtra su
        # emittenti_fiscali_billing_account.emittente_soggetto_ruolo_id
        cache: dict = {}
        emittente_ids = PermissionResolver.get_emittenti_sr_ids(request.user, cache=cache)
        svc = ClientiService()
        results, total = svc.list_clienti(
            search=p["search"],
            utility_id=utility_id,
            stato_cliente_id=stato_id,
            da_verificare=da_verificare,
            emittente_ids=emittente_ids,
            limit=p["limit"], offset=p["offset"],
            order_by=p["order_by"], order_dir=p["order_dir"],
        )
        return success_response(pagina_con_totale(results, total))

    @extend_schema(
        request=inline_serializer(name="ClienteCreateReq", fields={
            "soggetto_id": serializers.UUIDField(),
            "utility_id": serializers.IntegerField(),
            "istanza_utility_id": serializers.IntegerField(required=False),
            "billing_account_id": serializers.IntegerField(required=False),
            "indirizzo_dettaglio_id": serializers.IntegerField(required=False),
            "termine_pagamento_id": serializers.IntegerField(required=False),
            "modalita_pagamento_id": serializers.IntegerField(required=False),
            "ba_fatturazione_ordini": serializers.CharField(required=False),
            "ba_parent_account_id": serializers.IntegerField(required=False),
            "indirizzi": serializers.ListField(required=False, child=inline_serializer(
                name="ClienteCreateIndirizzo", fields=campi_indirizzo_madre(
                    tutte_le_forniture=serializers.BooleanField(
                        required=False,
                        help_text="Se il soggetto e' gia' cliente: `true` scrive l'indirizzo su ogni "
                                  "sua fornitura non chiusa con la stessa azienda; assente o `false`, "
                                  "sulla sola fornitura nuova.",
                    ),
                ),
            )),
        }),
        responses={200: inline_serializer(name="ClienteCreateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Crea cliente completo (istanza + BA + cliente in transazione atomica).
    #        Passa auth_user_id al service per il guard refactor
    #        operatore-emittenti (Q6: admin globale non crea BA).
    def post(self, request: Request) -> JsonResponse:
        # DomainAPIView garantisce richiesta autenticata via ZeroERPPermission.
        auth_user_id = request.user.id
        svc = ClientiService()
        return handle_post_json(
            request,
            handler=lambda payload: svc.crea_cliente(
                payload, auth_user_id=auth_user_id
            ),
        )


# =================================================================
# Cliente nuovo: i valori proposti al form
# =================================================================

class ClientiFormDefaultsView(DomainAPIView):
    """GET dei valori che il form di un cliente nuovo propone."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        responses={200: inline_serializer(name="ClienteFormDefaultsResp", fields={
            "data": inline_serializer(name="ClienteFormDefaults", fields={
                "garanzia_tipo": serializers.CharField(
                    help_text="Il `codice_interno` di `config.tipi_garanzia` proposto "
                              "(parametro GARANZIA_TIPO_PROPOSTO), lo stesso che il DB "
                              "scrive se la creazione non lo indica.",
                ),
            }),
        })},
    )
    # Scopo: il tipo di garanzia proposto per un cliente nuovo, dal lettore del
    #        DEFAULT della colonna (vedi `ClientiService.form_defaults`).
    def get(self, request: Request) -> JsonResponse:
        return success_response(ClientiService().form_defaults())


# =================================================================
# Cliente nuovo: le forniture che il soggetto ha gia'
# =================================================================

class ClientiAltreFornitureView(DomainAPIView):
    """GET delle forniture non chiuse che un soggetto ha gia' con l'azienda di lavoro."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        parameters=[OpenApiParameter(name="soggetto_id", type=str, required=True)],
        responses={200: inline_serializer(name="ClienteAltreFornitureResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: il form di un cliente nuovo chiede se l'indirizzo vale anche per
    #        queste (vedi `ClientiRepository.list_altre_forniture`).
    def get(self, request: Request) -> JsonResponse:
        soggetto_id = qp_uuid_optional(request.query_params.get("soggetto_id"), "soggetto_id")
        ErrorManager.require(
            soggetto_id is not None, code=E_ANAG_VALIDAZIONE,
            message="soggetto_id obbligatorio.", context={"field": "soggetto_id"},
        )
        assert soggetto_id is not None
        return success_response(collezione_completa(ClientiService().list_altre_forniture(soggetto_id)))


# =================================================================
# Cliente dettaglio
# =================================================================

class ClientiDetailView(DomainAPIView):
    """GET dettaglio, PATCH aggiorna cliente."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        responses={200: inline_serializer(name="ClienteDetailResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Dettaglio completo di un cliente.
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        svc = ClientiService()
        data = svc.get_cliente(cliente_id)
        return success_response(data)

    @extend_schema(
        # ⚠️ Descrive il contratto, non lo valida: le chiavi le giudica la fn
        #    madre `anagrafiche.fn_update_cliente` (`E_CAMPO_NON_AMMESSO`). Fino al
        #    2026-12-01 mancavano `servizio_da_fatturare` e `ba_categoria_cliente_id`.
        request=inline_serializer(name="ClienteUpdateReq", fields={
            "modalita_pagamento_id": serializers.IntegerField(required=False, allow_null=True),
            "termine_pagamento_id": serializers.IntegerField(required=False, allow_null=True),
            "servizio_da_fatturare": serializers.BooleanField(required=False),
            "garanzia_tipo": serializers.CharField(required=False, allow_null=True),
            "garanzia_importo": serializers.FloatField(required=False, allow_null=True),
            "ba_categoria_cliente_id": serializers.IntegerField(required=False, allow_null=True),
        }),
        responses={200: inline_serializer(name="ClienteUpdateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Aggiorna campi editabili del cliente (pagamento, garanzia, servizio).
    #        ⛔ `iva_id`, `cliente_pa` e `split_payment` sono usciti il 2026-08-29
    #        (I0/D7-bis/D8): le prime due colonne non esistono piu' su
    #        `anagrafiche.clienti`, i due flag vivono ora su `anagrafiche.soggetti`
    #        e si aggiornano dalla PATCH del soggetto.
    def patch(self, request: Request, cliente_id: int) -> JsonResponse:
        svc = ClientiService()
        result = svc.update_cliente(cliente_id, corpo_oggetto(request))
        return success_response(result)


# =================================================================
# Reseller del cliente (brief-db-reseller §6.5, punti 2 e 3)
# =================================================================
# ⭐ Il reseller si da' dopo la nascita del cliente (D-R-29): il form di
#    creazione non lo chiede. Sotto-risorsa del cliente: il pulsante sta nel
#    suo drawer, e il permesso e' quello del cliente.

class ClientiResellerLookupView(DomainAPIView):
    """GET i reseller che il cliente puo' prendere (picker)."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        summary="Reseller proponibili per il cliente",
        description=(
            "I reseller dell'azienda del billing account del cliente, accesi e "
            "non ritirati, per codice (`anagrafiche.fn_resellers_proponibili`). "
            "Il reseller che il cliente ha gia' non torna se e' ritirato: lo "
            "mostra il dettaglio del cliente (`ba_reseller_*`)."
        ),
        responses={200: inline_serializer(
            name="ClienteResellerLookupResp",
            fields={"data": inline_serializer(
                name="ClienteResellerLookupData",
                fields={"results": serializers.ListField(child=serializers.DictField())},
            )},
        )},
    )
    # Scopo: Il picker del reseller, nell'envelope dei lookup (`results`).
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        return success_response({"results": ClientiService().lookup_resellers(cliente_id)})


class ClientiResellerView(DomainAPIView):
    """POST da' o toglie il reseller del cliente (la famiglia del suo BA)."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")
    # ⚠️ Il gesto MODIFICA un cliente che c'e', come il PATCH del dettaglio:
    #    senza, la POST chiederebbe `add` (METHOD_REQUIRES), e chi puo' solo
    #    creare clienti cambierebbe il reseller, chi puo' modificarli no.
    post_accesso = "change"

    @extend_schema(
        summary="Da' o toglie il reseller del cliente",
        description=(
            "`anagrafiche.fn_assegna_reseller_billing_account` sul billing account "
            "del cliente: scrive padre e figli insieme. Si puo' finche' il "
            "cliente non ha documenti (`can_cambia_reseller` nel dettaglio; "
            "altrimenti 409 `E_BA_RESELLER_CON_STORIA`). Rifiuti: reseller di "
            "un'altra azienda (`E_BA_RESELLER_ALTRA_AZIENDA`), ritirato "
            "(`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`), spento "
            "(`E_ATTIVO_PADRE_NON_ATTIVO`), famiglia con reseller diversi "
            "(`E_ALBERO_RESELLER_MISTO`)."
        ),
        request=inline_serializer(name="ClienteResellerReq", fields={
            "reseller_id": serializers.IntegerField(
                allow_null=True,
                help_text="Id della riga di `anagrafiche.resellers`; null toglie il reseller.",
            ),
        }),
        responses={200: inline_serializer(
            name="ClienteResellerResp",
            fields={"data": inline_serializer(
                name="ClienteResellerData",
                fields={"billing_account_aggiornati": serializers.IntegerField()},
            )},
        )},
    )
    # Scopo: Il verbo del reseller, con l'Idempotency-Key.
    def post(self, request: Request, cliente_id: int) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda payload: ClientiService().assegna_reseller(cliente_id, payload),
            require_idempotency_key=True,
        )


# =================================================================
# Export lista clienti — DEF-1 (CSV / Excel)
# =================================================================

# Codice della lista nel registry `ui.lista_definizione`. Stabile per
# ambiente: usato sia per il filename del file generato sia per leggere
# il catalogo colonne (etichette, esportabile, tipo_colonna).
_LISTA_CODICE_CLIENTI = "anagrafiche.clienti"


class ClientiExportView(DomainAPIView):
    """GET /api/v1/anagrafiche/clienti/export/?formato=csv|xlsx

    Genera un file CSV o Excel con i clienti filtrati dalla query string
    (stessi parametri del list endpoint: search, utility_id, stato).
    Hard cap 10.000 righe — sopra solleva E_UI_EXPORT_LIMIT_EXCEEDED
    (422). Usa il renderer generico `ListaExportService` (DEF-1) e il
    catalogo colonne registrato in `ui.lista_colonna` per coerenza con
    quanto l'utente vede nella DataTable.

    Pattern endpoint dedicato (decisione 2 _def.md): path separato
    `/export/` invece di parametro su list endpoint, per chiarezza
    semantica e throttle indipendente.

    NB: il parametro si chiama `formato` (italiano) NON `format`. `format`
    e' un magic query parameter di DRF (content-negotiation
    URL_FORMAT_OVERRIDE): se non ha un renderer registrato per il valore
    passato, DRF risponde 404 PRIMA di entrare nella view, mascherando
    l'endpoint. Pattern documentato: usare nomi italiani per query param
    custom evita collisioni con DRF default.
    """
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")
    is_search_endpoint = True
    lista_codice = "anagrafiche.clienti"

    @extend_schema(
        parameters=[
            OpenApiParameter(name="formato", type=str, required=False,
                             description="csv (default) | xlsx"),
            param_ricerca_full(),
            OpenApiParameter(name="utility_id", type=int, required=False),
            OpenApiParameter(name="stato_cliente_id", type=int, required=False),
            OpenApiParameter(name="da_verificare", type=bool, required=False),
            *parametri_ordinamento(),
        ],
        responses={
            (200, "text/csv"): bytes,
            (200, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"): bytes,
        },
    )
    # Scopo: Restituisce il file di export. Validazione formato lato
    #        view (la decodifica a 422 e' fatta dal service render).
    #        Riusa `ClientiService.list_clienti` con `limit=EXPORT_MAX_ROWS+1`
    #        per intercettare overflow: se il dataset "filtrato" supera
    #        il cap, il service renderer rifiuta con messaggio parlante.
    def get(self, request: Request) -> HttpResponse:
        fmt = parse_export_format(request)

        # Stessi filtri del list endpoint, niente paginazione.
        # `limit=EXPORT_MAX_ROWS+1` per intercettare l'overflow: il guard
        # limite e la coda render+response vivono in `build_export_response`.
        p = parse_list_params(
            request.query_params,
            default_order="ragione_sociale_completa",
        )
        utility_id = qp_int_optional(request.query_params.get("utility_id"), "utility_id", min_val=0)
        stato_id = qp_int_optional(request.query_params.get("stato_cliente_id"), "stato_cliente_id", min_val=0)
        da_verificare = qp_bool_optional(request.query_params.get("da_verificare"), "da_verificare")
        cache: dict = {}
        emittente_ids = PermissionResolver.get_emittenti_sr_ids(
            request.user, cache=cache,
        )

        svc = ClientiService()
        results, total = svc.list_clienti(
            search=p["search"],
            utility_id=utility_id,
            stato_cliente_id=stato_id,
            da_verificare=da_verificare,
            emittente_ids=emittente_ids,
            limit=EXPORT_MAX_ROWS + 1,
            offset=0,
            order_by=p["order_by"],
            order_dir=p["order_dir"],
        )
        filtri_applicati = svc.resolve_filtri_export_label(
            utility_id=utility_id,
            stato_cliente_id=stato_id,
            da_verificare=da_verificare,
        )
        return build_export_response(
            request,
            lista_codice=_LISTA_CODICE_CLIENTI,
            results=results,
            total=total,
            filtri_applicati=filtri_applicati,
            fmt=fmt,
        )
