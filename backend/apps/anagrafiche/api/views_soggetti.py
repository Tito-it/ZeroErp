# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: API views soggetti — view sottili, logica nel service.
#        CRUD soggetti, contatti, indirizzi soggetto, ruoli.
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
)
from apps.core.api.success_responses import success_response
from apps.anagrafiche.api.schema_indirizzo import campi_indirizzo_madre
from apps.anagrafiche.oggetti_permesso import (
    FIGLI_DEL_SOGGETTO,
    FIGLI_DELLA_NASCITA,
    OGGETTO_INDIRIZZO,
)
from apps.anagrafiche.services.soggetti_service import SoggettiService
from apps.core.api.permissions import (
    cache_permessi_richiesta,
    oggetti_bloccati,
    oggetto_concede,
    richiedi_livello_oggetto,
)
from apps.core.services.permissions_resolver import PermissionResolver
from apps.ui.api.export_helpers import build_export_response, parse_export_format
from apps.ui.services.lista_export_service import EXPORT_MAX_ROWS
from apps.core.services.list_helpers import pagina_con_totale


# Codice della lista nel registry `ui.lista_definizione`. Stabile per
# ambiente: usato sia per il filename del file generato sia per leggere
# il catalogo colonne (etichette, esportabile, tipo_colonna).
_LISTA_CODICE_SOGGETTI = "anagrafiche.soggetti"


# =================================================================
# Soggetti lista + crea
# =================================================================

class SoggettiView(DomainAPIView):
    """GET lista, POST crea soggetto completo."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")
    # La nascita scrive anche i figli: serve la scrittura su ognuno (D-SO-4).
    post_figli_scritti = FIGLI_DELLA_NASCITA
    is_search_endpoint = True
    lista_codice = "anagrafiche.soggetti"

    @extend_schema(
        parameters=[
            param_ricerca_full(),
            OpenApiParameter(name="tipo_soggetto_dettaglio_id", type=int, required=False),
            OpenApiParameter(name="da_verificare", type=bool, required=False),
            OpenApiParameter(name="limit", type=int, required=False),
            OpenApiParameter(name="offset", type=int, required=False),
            *parametri_ordinamento(),
        ],
        responses={200: inline_serializer(name="SoggettiListResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista paginata soggetti con search e filtro tipo.
    #        Scope emittente: filtra i badge ruolo CL in base all'emittente
    #        dell'operatore (un operatore non vede il badge CL se il soggetto
    #        ha clienti solo su altri emittenti).
    def get(self, request: Request) -> JsonResponse:
        p = parse_list_params(request.query_params, default_order="ragione_sociale_completa")
        tipo_id = qp_int_optional(request.query_params.get("tipo_soggetto_dettaglio_id"), "tipo_soggetto_dettaglio_id", min_val=0)
        da_verificare = qp_bool_optional(request.query_params.get("da_verificare"), "da_verificare")
        cache: dict = {}
        emittente_ids = PermissionResolver.get_emittenti_sr_ids(request.user, cache=cache)
        svc = SoggettiService()
        results, total = svc.list_soggetti(
            search=p["search"], tipo_soggetto_dettaglio_id=tipo_id,
            da_verificare=da_verificare,
            emittente_ids=emittente_ids,
            limit=p["limit"], offset=p["offset"],
            order_by=p["order_by"], order_dir=p["order_dir"],
        )
        return success_response(pagina_con_totale(results, total))

    @extend_schema(
        request=inline_serializer(name="SoggettoCreateReq", fields={
            "tipo_soggetto_dettaglio_id": serializers.IntegerField(),
            "cognome": serializers.CharField(required=False),
            "nome": serializers.CharField(required=False),
            "ragione_sociale": serializers.CharField(required=False),
            "codice_fiscale": serializers.CharField(),
            "partita_iva": serializers.CharField(required=False),
            # Gli indirizzi del soggetto, alla madre plurale del DB
            # `fn_crea_indirizzi_soggetto`; `auto_clone` (assente = vero) copia
            # il primo sui tipi obbligatori che mancano.
            "indirizzi": serializers.ListField(
                child=inline_serializer(name="SoggettoCreateIndirizzo", fields=campi_indirizzo_madre()),
                required=False,
            ),
            "auto_clone": serializers.BooleanField(required=False, default=True),
        }),
        responses={200: inline_serializer(name="SoggettoCreateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Crea soggetto completo (PF o PG + contatto + indirizzo).
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(request, handler=SoggettiService().create_soggetto)


# =================================================================
# Soggetto dettaglio + aggiornamento
# =================================================================

class SoggettiDetailView(DomainAPIView):
    """GET dettaglio, PATCH aggiorna soggetto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")

    @extend_schema(
        responses={200: inline_serializer(name="SoggettoDetailResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Dettaglio soggetto con contatti, indirizzi, ruoli.
    #        Scope emittente: filtra ruoli CL per emittente operatore.
    #        I figli BLOCCATI per chi legge escono vuoti (D-SO-12): il blocco
    #        vale da qualunque porta, anche dalla scheda del padre.
    def get(self, request: Request, soggetto_id: str) -> JsonResponse:
        with cache_permessi_richiesta(request) as cache:
            emittente_ids = PermissionResolver.get_emittenti_sr_ids(request.user, cache=cache)
            bloccati = oggetti_bloccati(request.user, FIGLI_DEL_SOGGETTO, cache=cache)
        return success_response(SoggettiService().get_soggetto(
            soggetto_id, emittente_ids, figli_bloccati=bloccati,
        ))

    @extend_schema(
        request=inline_serializer(name="SoggettoUpdateReq", fields={
            "cognome": serializers.CharField(required=False),
            "nome": serializers.CharField(required=False),
            "codice_fiscale": serializers.CharField(required=False),
            # Regime fiscale della controparte (I0/D8, 2026-08-29): 'S' o 'N'.
            # Saliti da `anagrafiche.clienti`, che li teneva su una riga per
            # fornitura. Non sono un codice IVA e non entrano nel risolutore.
            "cliente_pa": serializers.CharField(required=False),
            "split_payment": serializers.CharField(required=False),
            # Col cambio di natura (R-7, brief-db-fornitore-privato-indirizzi
            # §13.4): gli indirizzi che la natura nuova chiede, scritti dopo la
            # riga nella stessa transazione. Senza la natura sono un 400.
            "indirizzi": serializers.ListField(
                child=inline_serializer(name="SoggettoUpdateIndirizzo", fields=campi_indirizzo_madre()),
                required=False,
            ),
            "indirizzi_ruoli": serializers.ListField(
                child=inline_serializer(name="SoggettoUpdateIndirizziRuolo", fields={
                    "soggetto_ruolo_id": serializers.IntegerField(),
                    "indirizzi": serializers.ListField(
                        child=inline_serializer(name="SoggettoUpdateIndirizzoRuolo", fields=campi_indirizzo_madre()),
                    ),
                }),
                required=False,
            ),
        }),
        responses={200: inline_serializer(name="SoggettoUpdateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Aggiorna campi soggetto. Gli indirizzi li scrive solo col cambio
    #        di natura: la scrittura sull'indirizzo si chiede quando il corpo
    #        ne porta, e non si dichiara sulla view come nelle nascite, o chi
    #        ha gli indirizzi in lettura non cambierebbe piu' nemmeno un nome
    #        (D-SO-14, l'eccezione).
    def patch(self, request: Request, soggetto_id: str) -> JsonResponse:
        payload = corpo_oggetto(request)
        if payload.get("indirizzi") or payload.get("indirizzi_ruoli"):
            with cache_permessi_richiesta(request) as cache:
                richiedi_livello_oggetto(request.user, OGGETTO_INDIRIZZO, "add", cache=cache)
        result = SoggettiService().update_soggetto(soggetto_id, payload)
        return success_response(result)


# =================================================================
# Cambio di natura: i motivi, e l'eliminazione dei dati societari
# =================================================================

class SoggettoCambioNaturaMotiviView(DomainAPIView):
    """POST: i motivi per cui il soggetto non passerebbe alla natura proposta."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")
    # Una LETTURA che viaggia in POST, come `valida-cf-piva`: il corpo porta la
    # P.IVA proposta, che non va in una query string (finirebbe nei log delle
    # richieste). Permesso di lettura e niente `Idempotency-Key`.
    post_accesso = "view"

    @extend_schema(
        request=inline_serializer(name="SoggettoCambioNaturaMotiviReq", fields={
            "tipo_soggetto_dettaglio_id": serializers.IntegerField(),
            # Assenti = i valori salvati del soggetto (lettura per presenza).
            "partita_iva": serializers.CharField(required=False, allow_null=True),
            "cliente_pa": serializers.CharField(required=False),
            "split_payment": serializers.CharField(required=False),
        }),
        responses={200: inline_serializer(name="SoggettoCambioNaturaMotiviResp", fields={
            "data": inline_serializer(name="SoggettoCambioNaturaMotiviData", fields={
                "motivi": serializers.ListField(child=serializers.DictField()),
                # Gli indirizzi obbligatori che mancherebbero sulla natura
                # proposta (`soggetto_ruolo_id` null = il soggetto): il ripiego,
                # se c'e', vale al posto del tipo.
                "indirizzi_mancanti": serializers.ListField(
                    child=inline_serializer(name="SoggettoCambioNaturaIndirizzoMancante", fields={
                        "soggetto_ruolo_id": serializers.IntegerField(allow_null=True),
                        "tipo_ruolo_id": serializers.IntegerField(allow_null=True),
                        "ruolo_descrizione": serializers.CharField(allow_null=True),
                        "tipo_indirizzo_id": serializers.IntegerField(),
                        "tipo_indirizzo_codice_interno": serializers.CharField(),
                        "tipo_indirizzo_descrizione": serializers.CharField(),
                        "ripiego_tipo_indirizzo_id": serializers.IntegerField(allow_null=True),
                        "ripiego_tipo_indirizzo_codice_interno": serializers.CharField(allow_null=True),
                        "ripiego_tipo_indirizzo_descrizione": serializers.CharField(allow_null=True),
                    }),
                ),
            }),
        })},
    )
    # Scopo: Tutti i motivi, in ordine (`[]` = il cambio passa): la stessa
    #        check che il guard solleva al PATCH, dove arriva solo il primo.
    #        Con l'indirizzo BLOCCATO `indirizzi_mancanti` esce vuoto (D-SO-12):
    #        il cambio che ne chiede non lo puo' fare chi non li scrive, e lo
    #        rifiuta il guard degli obbligatori al salvataggio.
    def post(self, request: Request, soggetto_id: str) -> JsonResponse:
        with cache_permessi_richiesta(request) as cache:
            legge_indirizzi = oggetto_concede(
                request.user, OGGETTO_INDIRIZZO, "view", cache=cache,
            )

        def _motivi(payload: dict) -> dict:
            esito = SoggettiService().motivi_cambio_natura(soggetto_id, payload)
            return esito if legge_indirizzi else {**esito, "indirizzi_mancanti": []}

        return handle_post_json(request, handler=_motivi)


class SoggettoDatiSocietariView(DomainAPIView):
    """DELETE: elimina a mano i dati societari del soggetto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")

    @extend_schema(
        responses={200: inline_serializer(name="SoggettoDatiSocietariDeleteResp", fields={
            "data": inline_serializer(name="SoggettoDatiSocietariDeleteData", fields={
                "eliminati": serializers.BooleanField(),
            }),
        })},
    )
    # Scopo: Il verbo `fn_elimina_dati_societari`. 409
    #        `E_DATI_SOCIETARI_NON_ELIMINABILI` se la natura li richiede; la
    #        riga eliminata resta nello storico.
    def delete(self, request: Request, soggetto_id: str) -> JsonResponse:
        return success_response(SoggettiService().elimina_dati_societari(soggetto_id))


class SoggettoVerificaView(DomainAPIView):
    """POST: verifica il soggetto nato da un'iscrizione (spegne `da_verificare`)."""
    area_funzionale = "anagrafiche"
    # Il verbo chiede `TUTTO` sul cliente (`fn_guard_livello`): la view lo
    # dichiara, e il gesto si nasconde a chi non ce l'ha.
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        request=None,
        responses={200: inline_serializer(name="SoggettoVerificaResp", fields={
            "data": inline_serializer(name="SoggettoVerificaData", fields={
                "verificato": serializers.BooleanField(),
            }),
        })},
    )
    # Scopo: Il verbo `fn_verifica_soggetto`. 403
    #        `E_SOGGETTO_VERIFICA_FUORI_AZIENDA` se l'azienda di chi agisce non
    #        ha un conto del soggetto.
    def post(self, request: Request, soggetto_id: str) -> JsonResponse:
        return success_response(SoggettiService().verifica_soggetto(soggetto_id))


# =================================================================
# Contatti di un soggetto
# =================================================================

class SoggettiContattiView(DomainAPIView):
    """GET lista contatti, POST crea contatto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "contatto")

    @extend_schema(
        responses={200: inline_serializer(name="SoggettoContattiResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista contatti del soggetto.
    def get(self, request: Request, soggetto_id: str) -> JsonResponse:
        return success_response({"results": SoggettiService().get_soggetto_contatti(soggetto_id)})

    @extend_schema(
        request=inline_serializer(name="ContattoCreateReq", fields={
            "nominativo": serializers.CharField(),
            "email": serializers.CharField(required=False),
            "telefono": serializers.CharField(required=False),
        }),
        responses={200: inline_serializer(name="ContattoCreateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Crea contatto per il soggetto.
    def post(self, request: Request, soggetto_id: str) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().create_contatto(soggetto_id, p),
        )


# =================================================================
# Contatto dettaglio (PATCH)
# =================================================================

class SoggettiContattiDetailView(DomainAPIView):
    """PATCH aggiorna contatto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "contatto")

    @extend_schema(
        request=inline_serializer(name="ContattoUpdateReq", fields={
            "nominativo": serializers.CharField(required=False),
            "email": serializers.CharField(required=False),
        }),
        responses={200: inline_serializer(name="ContattoUpdateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Aggiorna contatto con verifica ownership soggetto.
    def patch(self, request: Request, soggetto_id: str, contatto_id: int) -> JsonResponse:
        result = SoggettiService().update_contatto(contatto_id, corpo_oggetto(request), soggetto_id=soggetto_id)
        return success_response(result)

    @extend_schema(
        responses={200: inline_serializer(name="ContattoDeleteResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Elimina contatto con verifica ownership soggetto.
    def delete(self, request: Request, soggetto_id: str, contatto_id: int) -> JsonResponse:
        return success_response(
            SoggettiService().delete_contatto(soggetto_id, contatto_id)
        )


# =================================================================
# Contatto predefinito (POST, azione)
# =================================================================

class SoggettiContattoPredefinitoView(DomainAPIView):
    """POST rende il contatto il predefinito del suo contesto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "contatto")

    @extend_schema(
        request=None,
        responses={200: inline_serializer(name="ContattoPredefinitoResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: «Rendi predefinito»: il predefinito di prima perde il segno da se'
    #        (DB). Corpo vuoto; serve l'Idempotency-Key come ogni POST.
    def post(self, request: Request, soggetto_id: str, contatto_id: int) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda _p: SoggettiService().rendi_predefinito_contatto(soggetto_id, contatto_id),
        )


# =================================================================
# Indirizzi soggetto
# =================================================================

class SoggettiIndirizziView(DomainAPIView):
    """GET lista indirizzi, POST crea indirizzo soggetto."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "indirizzo")

    @extend_schema(
        responses={200: inline_serializer(name="SoggettoIndirizziResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista indirizzi layer soggetto.
    def get(self, request: Request, soggetto_id: str) -> JsonResponse:
        return success_response({"results": SoggettiService().get_soggetto_indirizzi(soggetto_id)})

    @extend_schema(
        request=inline_serializer(name="IndirizzoSoggettoCreateReq", fields=campi_indirizzo_madre()),
        responses={200: inline_serializer(name="IndirizzoSoggettoCreateResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Crea indirizzo layer soggetto.
    def post(self, request: Request, soggetto_id: str) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().create_indirizzo_soggetto(soggetto_id, p),
        )


class SoggettiIndirizziTipiView(DomainAPIView):
    """GET i tipi di indirizzo proponibili per il soggetto (picker)."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "indirizzo")

    @extend_schema(
        responses={200: inline_serializer(name="SoggettoIndirizziTipiResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Il picker dei tipi di «Aggiungi» e della copia: ogni tipo, gli
    #        esclusi col loro motivo (`ammesso`, `reason_key`, `reason_valori`).
    def get(self, request: Request, soggetto_id: str) -> JsonResponse:
        return success_response({
            "results": SoggettiService().get_tipi_indirizzo_proponibili_soggetto(soggetto_id),
        })


class SoggettiIndirizziCopiaView(DomainAPIView):
    """POST copia un indirizzo del soggetto in altri tipi («Copia come…»)."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "indirizzo")

    @extend_schema(
        request=inline_serializer(name="IndirizzoSoggettoCopiaReq", fields={
            "tipi_indirizzo_codice_interno": serializers.ListField(child=serializers.CharField()),
        }),
        responses={200: inline_serializer(name="IndirizzoSoggettoCopiaResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Il verbo `anagrafiche.fn_copia_indirizzo_soggetto`: tutto o niente,
    #        `{"ids": [...]}` nell'ordine dei tipi (R-1).
    def post(self, request: Request, soggetto_id: str, indirizzo_soggetto_id: int) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().copia_indirizzo_soggetto(
                soggetto_id, indirizzo_soggetto_id, p,
            ),
        )


class SoggettiIndirizziDetailView(DomainAPIView):
    """PUT sostituisce indirizzo (replace), DELETE elimina."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "indirizzo")

    @extend_schema(
        request=inline_serializer(name="ReplaceIndirizzoReq", fields=campi_indirizzo_madre()),
        responses={200: inline_serializer(name="ReplaceIndirizzoResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Sostituisce indirizzo soggetto (delete vecchio + create nuovo).
    def put(self, request: Request, soggetto_id: str, indirizzo_soggetto_id: int) -> JsonResponse:
        return success_response(SoggettiService().replace_indirizzo_soggetto(
            soggetto_id, indirizzo_soggetto_id, corpo_oggetto(request)
        ))

    @extend_schema(
        responses={200: inline_serializer(name="DeleteIndirizzoResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Elimina associazione indirizzo soggetto.
    def delete(self, request: Request, soggetto_id: str, indirizzo_soggetto_id: int) -> JsonResponse:
        return success_response(
            SoggettiService().delete_indirizzo_soggetto(soggetto_id, indirizzo_soggetto_id)
        )


# =================================================================
# Ruoli soggetto
# =================================================================

class SoggettiRuoliLookupView(DomainAPIView):
    """GET lookup ricco soggetti-ruoli per la selezione contesto pratica.

    Una riga per soggetto_ruolo ("Rossi Srl — Cliente", "Rossi Srl —
    Fornitore") + una riga "senza ruolo" per i soggetti privi di qualunque
    ruolo (non hanno istanze: il ruolo CLIENTE nasce con la prima —
    brief-db-istanza-nasce-col-ba, D-3). `n_billing_account` per riga pilota
    la scelta della fornitura (il BA) nel drawer pratiche.
    """

    # Lookup cross-dominio: consumato dal drawer pratiche. Stesso pattern dei
    # lookup BA/istanze (skip_area_check + JWT + throttling search + scope
    # emittente sul ruolo CL lato repository).
    skip_area_check = True
    is_search_endpoint = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="q",
                type=str,
                required=True,
                description="Termine di ricerca (min 2 char). Matcha ragione sociale, CF, P.IVA.",
            ),
            OpenApiParameter(
                name="tipo_ruolo",
                type=str,
                required=False,
                description="Filtra per codice tipo ruolo (CL, FO, ...). Esclude le righe 'senza ruolo'.",
            ),
            OpenApiParameter(
                name="con_ruolo",
                type=bool,
                required=False,
                description=(
                    "true = solo righe con un ruolo, di qualunque tipo (esclude le righe "
                    "'senza ruolo'). Assente o false: nessun filtro."
                ),
            ),
            OpenApiParameter(
                name="solo_utilizzabili",
                type=bool,
                required=False,
                description=(
                    "true = solo i ruoli che si scelgono per il nuovo (`utilizzabile` di "
                    "anagrafiche.vw_soggetti_ruoli_stato: la specializzazione accesa e non "
                    "ritirata); esclude le righe 'senza ruolo'. Assente o false: nessun filtro."
                ),
            ),
            OpenApiParameter(
                name="limit",
                type=int,
                required=False,
                description="Numero massimo risultati (default 20, max 50).",
            ),
        ],
        responses={200: inline_serializer(
            name="SoggettiRuoliLookupResp",
            fields={
                "data": serializers.DictField(),
                "meta": serializers.DictField(required=False),
            },
        )},
    )
    # Scopo: GET lookup contesto pratica — scope emittente + delega a service.
    def get(self, request: Request) -> JsonResponse:
        q = request.query_params.get("q", "")
        tipo_ruolo = request.query_params.get("tipo_ruolo") or None
        # Filtro del chiamante, non perimetro: assente = nessun filtro.
        con_ruolo = qp_bool_optional(request.query_params.get("con_ruolo"), "con_ruolo")
        solo_utilizzabili = qp_bool_optional(
            request.query_params.get("solo_utilizzabili"), "solo_utilizzabili",
        )

        raw_limit = request.query_params.get("limit")
        limit_kwargs: dict = {}
        if raw_limit is not None and raw_limit != "":
            parsed_limit = qp_int_optional(raw_limit, "limit")
            if parsed_limit is not None:
                limit_kwargs["limit"] = parsed_limit

        cache: dict = {}
        emittente_ids = PermissionResolver.get_emittenti_sr_ids(request.user, cache=cache)

        result = SoggettiService().search_ruoli_lookup(
            q=q,
            tipo_ruolo=tipo_ruolo,
            emittente_ids=emittente_ids,
            con_ruolo=bool(con_ruolo),
            solo_utilizzabili=bool(solo_utilizzabili),
            **limit_kwargs,
        )
        return success_response(result)


class SoggettiRuoliLookupByIdView(DomainAPIView):
    """GET restore by-id del lookup contesto pratica.

    Ricostruisce la riga lookup gia' selezionata quando un form riapre in
    edit (pattern feedback_autocomplete_restore, gemello di
    BillingAccountLookupByIdView). Chiavi alternative in query string:
    `soggetto_ruolo_id` (riga ruolo) oppure `soggetto_id` (riga "senza
    ruolo") — esattamente una delle due.
    """

    # Lookup cross-dominio (restore): stesso ragionamento della search.
    # Solo lettura di un record gia' selezionato in precedenza.
    # ⛔ Con lo skip la catena non guarda piu' niente: il perimetro e' lo
    #    scope emittente, lo stesso della search. Fino al 2026-10-08 qui non
    #    c'era, e con un id si leggevano nome e CF di soggetti di qualunque
    #    emittente (D10-bis).
    skip_area_check = True

    @extend_schema(
        parameters=[
            OpenApiParameter(
                name="soggetto_ruolo_id",
                type=int,
                required=False,
                description="Restore di una riga ruolo. Alternativo a soggetto_id.",
            ),
            OpenApiParameter(
                name="soggetto_id",
                type=str,
                required=False,
                description="Restore di una riga 'senza ruolo' (UUID soggetto). Alternativo a soggetto_ruolo_id.",
            ),
        ],
        responses={200: inline_serializer(
            name="SoggettiRuoliLookupByIdResp",
            fields={
                "data": serializers.DictField(),
                "meta": serializers.DictField(required=False),
            },
        )},
    )
    # Scopo: GET restore riga lookup — parsing chiavi alternative + delega.
    def get(self, request: Request) -> JsonResponse:
        raw_sr_id = request.query_params.get("soggetto_ruolo_id")
        soggetto_ruolo_id = None
        if raw_sr_id is not None and raw_sr_id != "":
            soggetto_ruolo_id = qp_int_optional(raw_sr_id, "soggetto_ruolo_id")
        soggetto_id = request.query_params.get("soggetto_id") or None

        emittente_ids = PermissionResolver.get_emittenti_sr_ids(request.user, cache={})
        result = SoggettiService().get_ruoli_lookup_by_id(
            soggetto_ruolo_id=soggetto_ruolo_id,
            soggetto_id=soggetto_id,
            emittente_ids=emittente_ids,
        )
        return success_response(result)


class SoggettiRuoliView(DomainAPIView):
    """GET lista ruoli, POST assegna ruolo."""
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")
    # Il ruolo nasce coi suoi indirizzi (copia degli obbligatori), senza
    # contatti: serve la scrittura sull'indirizzo (D-SO-4).
    post_figli_scritti = (OGGETTO_INDIRIZZO,)

    @extend_schema(
        responses={200: inline_serializer(name="SoggettoRuoliResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Lista ruoli assegnati al soggetto con scope emittente su CL.
    def get(self, request: Request, soggetto_id: str) -> JsonResponse:
        cache: dict = {}
        emittente_ids = PermissionResolver.get_emittenti_sr_ids(request.user, cache=cache)
        return success_response({"results": SoggettiService().get_soggetto_ruoli(soggetto_id, emittente_ids)})

    @extend_schema(
        request=inline_serializer(name="RuoloAssignReq", fields={
            "codice_ruolo": serializers.CharField(),
            # Indirizzi DEL RUOLO (stessa forma della creazione soggetto): per i
            # ruoli con indirizzi obbligatori (CL, FO, GE) sono necessari.
            "indirizzi": serializers.ListField(
                child=inline_serializer(name="RuoloAssignIndirizzo", fields=campi_indirizzo_madre()),
                required=False,
            ),
        }),
        responses={200: inline_serializer(name="RuoloAssignResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Assegna ruolo al soggetto (idempotente).
    def post(self, request: Request, soggetto_id: str) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().assign_ruolo(soggetto_id, p),
        )


class ValidaCFPIVAView(DomainAPIView):
    """POST validazione CF (coerenza coi dati della persona + duplicato) e P.IVA (duplicato).

    La coerenza la dice il DB (`script.fn_check_codice_fiscale_coerente`):
    ogni motivo e' un `errors[]` con `field`, `campo`, `codice` e `message`.
    """
    area_funzionale = "anagrafiche"
    # Una LETTURA che viaggia in POST: permesso di lettura e niente
    # `Idempotency-Key` (brief-be-verifica-documentazione-api §A5).
    post_accesso = "view"

    @extend_schema(
        request=inline_serializer(name="ValidaCFPIVAReq", fields={
            "codice_fiscale": serializers.CharField(required=False),
            "partita_iva": serializers.CharField(required=False),
            "cognome": serializers.CharField(required=False),
            "nome": serializers.CharField(required=False),
            "sesso": serializers.CharField(required=False),
            "data_nascita": serializers.DateField(required=False),
            "comune_nascita_id": serializers.IntegerField(required=False),
        }),
        responses={200: inline_serializer(name="ValidaCFPIVAResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Validazione CF/PIVA con feedback immediato (errori + warning duplicati).
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().valida_cf_piva(p),
        )


class SoggettiExportView(DomainAPIView):
    """GET /api/v1/anagrafiche/soggetti/export/?formato=csv|xlsx

    Genera un file CSV o Excel con i soggetti filtrati dalla query string
    (stessi parametri del list endpoint: search, tipo_soggetto_dettaglio_id).
    Hard cap 10.000 righe — sopra solleva E_UI_EXPORT_LIMIT_EXCEEDED
    (422). Usa il renderer generico `ListaExportService` (DEF-1) e il
    catalogo colonne registrato in `ui.lista_colonna` per coerenza con
    quanto l'utente vede nella DataTable.

    Pattern endpoint dedicato (DEF-8 gemello clienti): path separato
    `/export/` invece di parametro su list endpoint, per chiarezza
    semantica e throttle indipendente.

    NB: il parametro si chiama `formato` (italiano) NON `format`. `format`
    e' un magic query parameter di DRF (content-negotiation
    URL_FORMAT_OVERRIDE) che intercetterebbe la chiamata prima della view.
    """
    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "soggetto")
    is_search_endpoint = True
    lista_codice = "anagrafiche.soggetti"

    @extend_schema(
        parameters=[
            OpenApiParameter(name="formato", type=str, required=False,
                             description="csv (default) | xlsx"),
            param_ricerca_full(),
            OpenApiParameter(name="tipo_soggetto_dettaglio_id", type=int, required=False),
            OpenApiParameter(name="da_verificare", type=bool, required=False),
            *parametri_ordinamento(),
        ],
        responses={
            (200, "text/csv"): bytes,
            (200, "application/vnd.openxmlformats-officedocument.spreadsheetml.sheet"): bytes,
        },
    )
    # Scopo: Restituisce il file di export. Validazione formato lato view
    #        (la decodifica a 422 e' fatta dal service render). Riusa
    #        `SoggettiService.list_soggetti` con `limit=EXPORT_MAX_ROWS+1`
    #        per intercettare overflow: se il dataset filtrato supera il
    #        cap, blocca senza serializzare.
    def get(self, request: Request) -> HttpResponse:
        fmt = parse_export_format(request)

        p = parse_list_params(
            request.query_params,
            default_order="ragione_sociale_completa",
        )
        tipo_id = qp_int_optional(request.query_params.get("tipo_soggetto_dettaglio_id"), "tipo_soggetto_dettaglio_id", min_val=0)
        da_verificare = qp_bool_optional(request.query_params.get("da_verificare"), "da_verificare")
        cache: dict = {}
        emittente_ids = PermissionResolver.get_emittenti_sr_ids(
            request.user, cache=cache,
        )

        svc = SoggettiService()
        results, total = svc.list_soggetti(
            search=p["search"],
            tipo_soggetto_dettaglio_id=tipo_id,
            da_verificare=da_verificare,
            emittente_ids=emittente_ids,
            limit=EXPORT_MAX_ROWS + 1,
            offset=0,
            order_by=p["order_by"],
            order_dir=p["order_dir"],
        )
        filtri_applicati = svc.resolve_filtri_export_label(
            tipo_soggetto_dettaglio_id=tipo_id,
            da_verificare=da_verificare,
        )
        return build_export_response(
            request,
            lista_codice=_LISTA_CODICE_SOGGETTI,
            results=results,
            total=total,
            filtri_applicati=filtri_applicati,
            fmt=fmt,
        )


class GeneraCFView(DomainAPIView):
    """POST genera codice fiscale italiano da dati anagrafici."""
    area_funzionale = "anagrafiche"
    # Una LETTURA che viaggia in POST: permesso di lettura e niente
    # `Idempotency-Key` (brief-be-verifica-documentazione-api §A5).
    post_accesso = "view"

    @extend_schema(
        request=inline_serializer(name="GeneraCFReq", fields={
            "cognome": serializers.CharField(),
            "nome": serializers.CharField(),
            "data_nascita": serializers.DateField(),
            "sesso": serializers.CharField(),
            "comune_nascita_id": serializers.IntegerField(),
        }),
        responses={200: inline_serializer(name="GeneraCFResp", fields={"data": serializers.DictField()})},
    )
    # Scopo: Genera CF italiano da cognome, nome, data nascita, sesso, comune.
    def post(self, request: Request) -> JsonResponse:
        return handle_post_json(
            request,
            handler=lambda p: SoggettiService().genera_cf(p),
        )
