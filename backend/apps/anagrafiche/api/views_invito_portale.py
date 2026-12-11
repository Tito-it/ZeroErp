# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint admin-side per invitare al portale un cliente o un
#        fornitore. Vive in `apps/anagrafiche` per coerenza con il CRUD
#        dei rispettivi domini, ma delega al service `InvitoPortaleService`
#        dell'app portale (single source of truth).
# ⭐ Dal 2026-12-04 (brief-db-accessi-area-clienti §5.10.5) il cliente ha una
#    veste sola, CLIENTE, per azienda: gli endpoint dello shop (`invita-shop`,
#    `disattiva-shop`), che creavano e spegnevano la veste SHOP_CUSTOMER
#    ritirata, non ci sono piu'.
# ⭐ Gli accessi del portale sono una PARTE della scheda cliente o fornitore
#    (il tab «Accessi» del suo drawer): ogni view chiede l'oggetto, non la sola
#    area (brief-db-be-fe-catalogo-oggetti-permessi §1, dal 2026-09-28).
#    Prima un `BLOCCATO` sul cliente nascondeva il tab e lasciava aperta l'API.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.request import Request

from apps.anagrafiche.oggetti_permesso import OGGETTO_CONTATTO
from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import handle_post_json, utente_autenticato_id
from apps.core.api.payload_validators import optional_bool, optional_int, qp_str
from apps.core.services.service_errors import E_VALIDATION_INPUT
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.api.permissions import cache_permessi_richiesta, oggetto_concede
from apps.core.api.success_responses import success_response
from apps.portale.services.invito_portale_service import InvitoPortaleService

# Il corpo delle disattivazioni: la veste del referente da spegnere.
_CORPO = PayloadValidator(validation_code=E_VALIDATION_INPUT)

# Il consenso al riuso della credenziale, nel corpo dei due inviti.
# ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 11): la
#    credenziale dell'email la trova o la crea il DB (`fn_invita_veste`), e
#    una che c'e' la riusa solo col consenso. Fino ad allora la riusava il BE
#    in silenzio.
_RIUSA_HELP = (
    "Consenso al riuso: l'id della credenziale che l'email porta gia', "
    "confermato dall'operatore. Senza (o con un altro id) l'invito di un'email "
    "che ha gia' una credenziale risponde 409 `E_CREDENZIALE_DA_CONFERMARE`; "
    "una credenziale di un'altra persona fisica e' `E_CREDENZIALE_ALTRA_PERSONA`. "
    "Non serve al reinvio di una veste che la credenziale ha gia'."
)

# Lo schema del corpo delle due disattivazioni (una veste per referente, D-M7).
_DISATTIVA_REQ_FIELDS: dict[str, serializers.Field] = {
    "identita_id": serializers.IntegerField(
        help_text="La veste del referente da spegnere: una voce dell'elenco "
        "dello stato accessi. Una veste di un altro soggetto o di un altro "
        "tipo e' un 404 `E_VESTE_NON_TROVATA`."
    ),
}


class ClientiInvitaPortaleView(DomainAPIView):
    """POST admin: invita al portale il cliente (billing_account) indicato."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        summary="Invita un cliente al portale",
        request=inline_serializer(
            name="ClienteInvitaPortaleReq",
            fields={
                "email": serializers.CharField(
                    help_text="Email destinatario. Il DB crea la "
                    "credenziale se manca (riusa quella che c'e' col consenso, "
                    "`riusa_auth_user_id`), e la veste CLIENTE sull'azienda di "
                    "lavoro dell'operatore (spenta: la accende il link)."
                ),
                "riusa_auth_user_id": serializers.IntegerField(
                    required=False, help_text=_RIUSA_HELP,
                ),
                "reinvio": serializers.BooleanField(
                    required=False,
                    help_text="Se true, invalida token precedenti prima di "
                    "generare il nuovo invito.",
                ),
            },
        ),
        responses={200: inline_serializer(
            name="ClienteInvitaPortaleResp",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: Admin-only endpoint per invitare un cliente al portale.
    #        Input: email destinatario, flag reinvio, consenso al riuso della
    #        credenziale. Delega al service.
    def post(self, request: Request, cliente_id: int) -> JsonResponse:
        service = InvitoPortaleService()

        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            email = str(payload.get("email") or "")
            reinvio = optional_bool(payload, "reinvio", default=False)
            fn = (
                service.reinvia_invito_cliente
                if reinvio
                else service.invia_invito_cliente
            )
            return fn(
                cliente_id=cliente_id,
                email=email,
                invitato_da_user_id=utente_autenticato_id(request),
                operatore=request.user,
                riusa_auth_user_id=optional_int(payload, "riusa_auth_user_id"),
            )

        return handle_post_json(request, handler=_handler)


class FornitoriInvitaPortaleView(DomainAPIView):
    """POST admin: invita al portale il fornitore indicato."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "fornitore")

    @extend_schema(
        summary="Invita un fornitore al portale",
        request=inline_serializer(
            name="FornitoreInvitaPortaleReq",
            fields={
                "email": serializers.CharField(),
                "reinvio": serializers.BooleanField(required=False),
                "riusa_auth_user_id": serializers.IntegerField(
                    required=False, help_text=_RIUSA_HELP,
                ),
            },
        ),
        responses={200: inline_serializer(
            name="FornitoreInvitaPortaleResp",
            fields={"data": serializers.DictField()},
        )},
    )
    # Scopo: Admin-only endpoint per invitare un fornitore al portale.
    def post(self, request: Request, fornitore_id: int) -> JsonResponse:
        service = InvitoPortaleService()

        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            email = str(payload.get("email") or "")
            reinvio = optional_bool(payload, "reinvio", default=False)
            fn = (
                service.reinvia_invito_fornitore
                if reinvio
                else service.invia_invito_fornitore
            )
            return fn(
                fornitore_id=fornitore_id,
                email=email,
                invitato_da_user_id=utente_autenticato_id(request),
                riusa_auth_user_id=optional_int(payload, "riusa_auth_user_id"),
            )

        return handle_post_json(request, handler=_handler)


# ── La credenziale di un'email: il dialog del consenso al riuso ──────
# ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 11): il
#    dialog del consenso (`RiusoCredenzialeDialog`) chiede la credenziale con
#    il permesso dell'invito (il cliente o il fornitore), non con quello
#    dell'amministrazione (`/amm-software/operatori/credenziale-per-email/`).
#    Le vesti sono quelle del perimetro di chi chiede (Q-FE-C11-2): lo
#    decide la row level security, vedi
#    `InvitoPortaleService.get_credenziale_per_email`.
# ⛔ IL PERMESSO E' QUELLO DELL'INVITO, non della lettura del cliente: la
#    GET dichiara `get_accesso = "add"`, lo stesso tipo d'accesso che la POST
#    dell'invito chiede (`METHOD_REQUIRES['POST']`). La risposta dice lo
#    username di un'email qualunque: serve solo a chi sta per invitare, e un
#    operatore che il cliente lo legge soltanto non la ottiene (fino alla
#    /verifica del 2026-12-08 la GET chiedeva `view`).


def _credenziale_schema(nome: str) -> dict[str, Any]:
    return {
        "summary": "Credenziale di un'email (dialog del consenso al riuso)",
        "description": (
            "La credenziale che porta l'email, con username e le vesti che chi "
            "chiede puo' vedere (le vesti CLIENTE di un'altra azienda no: row "
            "level security). E' cio' che il pannello mostra sul 409 "
            "`E_CREDENZIALE_DA_CONFERMARE` dell'invito; confermato, l'invito si "
            "rimanda con `riusa_auth_user_id` = `auth_user_id` letto qui. "
            "`data.credenziale` e' null se l'email non ha credenziale (anche "
            "assente o vuota). Legge `script.fn_get_credenziale_per_email`, la "
            "stessa lettura del rifiuto."
        ),
        "parameters": [OpenApiParameter(
            name="email", type=str, required=False,
            description="L'email dell'invito. Assente o vuota = nessuna credenziale (null, nessun 400).",
        )],
        "responses": {200: inline_serializer(name=nome, fields={
            "data": inline_serializer(name=f"{nome}Data", fields={
                "credenziale": serializers.DictField(allow_null=True),
            }),
        })},
    }


# Scopo: La risposta delle due view: la credenziale dell'email della query.
def _credenziale_per_email(request: Request) -> JsonResponse:
    email = qp_str(request.query_params.get("email"))
    return success_response(
        {"credenziale": InvitoPortaleService().get_credenziale_per_email(email)}
    )


class ClientiCredenzialeInvitoView(DomainAPIView):
    """GET la credenziale di un'email, per il consenso al riuso dell'invito del cliente."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")
    # Il tipo d'accesso dell'invito, non della lettura (vedi sopra).
    get_accesso = "add"

    @extend_schema(**_credenziale_schema("ClienteCredenzialeInvitoResp"))
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        return _credenziale_per_email(request)


class FornitoriCredenzialeInvitoView(DomainAPIView):
    """GET la credenziale di un'email, per il consenso al riuso dell'invito del fornitore."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "fornitore")
    # Il tipo d'accesso dell'invito, non della lettura (vedi sopra).
    get_accesso = "add"

    @extend_schema(**_credenziale_schema("FornitoreCredenzialeInvitoResp"))
    def get(self, request: Request, fornitore_id: int) -> JsonResponse:
        return _credenziale_per_email(request)


# ── Stato + disattivazione veste (§6.2.4 + §6.2.6) ──────────────────


# Scopo: chi legge vede i contatti? Con `contatto` BLOCCATO l'email proposta
#        dall'anagrafica si omette (D-SO-12/13,
#        brief-db-be-fe-permessi-sotto-oggetti): la rotta e' del cliente o del
#        fornitore, l'email e' del contatto.
def _legge_contatti(request: Request) -> bool:
    with cache_permessi_richiesta(request) as cache:
        return oggetto_concede(request.user, OGGETTO_CONTATTO, "view", cache=cache)


class ClientiStatoAccessiView(DomainAPIView):
    """GET admin: i referenti del cliente (vesti CLIENTE)."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        summary="Stato accessi portale del cliente",
        description=(
            "`portale`: i referenti, una voce per veste CLIENTE (anche "
            "spenta) con `identita_id`, `username`, `email`, `stato` "
            "(`script.fn_stato_veste`), `utilizzabile` "
            "(`script.fn_veste_utilizzabile`), date, invito, "
            "`emittente_soggetto_ruolo_id` e `azienda` (il codice "
            "dell'emittente). Le vesti di un'altra azienda l'operatore non le "
            "vede (row level security). Elenco vuoto: nessuno invitato. `email_suggerita`: l'email da proporre "
            "nell'invito (il primo referente, poi il contatto PRINCIPALE del "
            "ruolo, poi quello di default), o null; con i contatti bloccati "
            "per chi legge, solo quella del primo referente."
        ),
        responses={200: inline_serializer(
            name="ClienteStatoAccessiResp",
            fields={"data": serializers.DictField()},
        )},
    )
    def get(self, request: Request, cliente_id: int) -> JsonResponse:
        stato = InvitoPortaleService().get_stato_accessi_cliente(
            cliente_id, legge_contatti=_legge_contatti(request),
        )
        return success_response(stato)


class FornitoriStatoAccessiView(DomainAPIView):
    """GET admin: i referenti del fornitore (veste FORNITORE_PORTALE)."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "fornitore")

    @extend_schema(
        summary="Stato accesso portale del fornitore",
        description=(
            "`portale`: i referenti, una voce per veste (stessa forma del "
            "cliente). `email_suggerita`: l'email da proporre nell'invito (il "
            "primo referente, poi il contatto PRINCIPALE del ruolo, poi quello "
            "di default), o null; con i contatti bloccati per chi legge, solo "
            "quella del primo referente."
        ),
        responses={200: inline_serializer(
            name="FornitoreStatoAccessiResp",
            fields={"data": serializers.DictField()},
        )},
    )
    def get(self, request: Request, fornitore_id: int) -> JsonResponse:
        stato = InvitoPortaleService().get_stato_accessi_fornitore(
            fornitore_id, legge_contatti=_legge_contatti(request),
        )
        return success_response(stato)


class ClientiDisattivaPortaleView(DomainAPIView):
    """POST admin: revoca la veste CLIENTE di un referente del cliente."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "cliente")

    @extend_schema(
        request=inline_serializer(name="ClienteDisattivaPortaleReq", fields=_DISATTIVA_REQ_FIELDS),
        summary="Disattiva l'accesso portale di un referente del cliente",
        responses={200: inline_serializer(
            name="ClienteDisattivaPortaleResp",
            fields={"data": serializers.DictField()},
        )},
    )
    def post(self, request: Request, cliente_id: int) -> JsonResponse:
        service = InvitoPortaleService()

        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return service.disattiva_veste_cliente(
                cliente_id=cliente_id,
                identita_id=_CORPO.require_positive_int(payload, "identita_id"),
                disattivato_da_user_id=utente_autenticato_id(request),
            )

        return handle_post_json(request, handler=_handler)


class FornitoriDisattivaPortaleView(DomainAPIView):
    """POST admin: revoca la veste FORNITORE_PORTALE di un referente del fornitore."""

    area_funzionale = "anagrafiche"
    model_permission = ("anagrafiche", "fornitore")

    @extend_schema(
        request=inline_serializer(name="FornitoreDisattivaPortaleReq", fields=_DISATTIVA_REQ_FIELDS),
        summary="Disattiva l'accesso portale di un referente del fornitore",
        responses={200: inline_serializer(
            name="FornitoreDisattivaPortaleResp",
            fields={"data": serializers.DictField()},
        )},
    )
    def post(self, request: Request, fornitore_id: int) -> JsonResponse:
        service = InvitoPortaleService()

        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return service.disattiva_veste_fornitore(
                fornitore_id=fornitore_id,
                identita_id=_CORPO.require_positive_int(payload, "identita_id"),
                disattivato_da_user_id=utente_autenticato_id(request),
            )

        return handle_post_json(request, handler=_handler)
