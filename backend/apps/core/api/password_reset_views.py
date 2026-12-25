# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint pubblici per reset password dimenticata:
#        1. POST /password-reset-request/ — richiesta reset (invia email)
#        2. POST /password-reset-validate/ — verifica token
#        3. POST /password-reset-confirm/ — conferma con nuova password
#        Tutti non autenticati (AllowAny), con rate limiting.
# Note: ⛔ Il token viaggia nel corpo, mai nel percorso: il percorso finisce
#       in `dbops.request_log`, nei log applicativi e in quelli del server web
#       (B-9 di brief-be-fe-db-verifica-sicurezza-2026-12).
# ------------------------------------------------------------

from __future__ import annotations

import logging
from functools import partial
from typing import Any

from django.conf import settings
from django.contrib.auth.hashers import make_password
from django.contrib.auth.models import User
from django.db import transaction
from django.http import JsonResponse
from django.utils import timezone
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.permissions import AllowAny
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.core.api.dopo_la_risposta import dopo_la_risposta
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.payload_validators import password_digitata
from apps.core.api.throttling import (
    ConfermaTokenRateThrottle,
    PasswordResetRateThrottle,
    VerificaTokenRateThrottle,
)
from apps.core.db.auth_repository import AuthRepository
from apps.core.services.auth_constants import PORTA_LOGIN_ADMIN
from apps.core.services.auth_helpers import valida_nuova_password
from apps.core.services.credenziale_ingresso import credenziale_per_email, credenziale_per_nome_utente
from apps.core.services.email_service import EmailDispatchService
from apps.core.services.error_manager import ErrorManager
from apps.core.services.invito_veste import nome_azienda_nelle_email, nome_visualizzato
from apps.core.services.locale_formatters import format_datetime
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.services.porta_della_richiesta import porta_della_richiesta
from apps.core.services.request_context import get_client_ip, richiesta_django
from apps.core.services.revoca_token import blocca_token_sessioni
from apps.core.services.token_service import TokenService

logger = logging.getLogger("security")

E_RESET = "E_RESET_PASSWORD"
_RESET_SCADENZA_ORE = 1
_TEMPLATE_RESET = "RESET_PASSWORD"
_TEMPLATE_CONFERMA = "CAMBIO_PASSWORD_CONFERMA"

_auth_repo = AuthRepository()
_token_service = TokenService()
_email_service = EmailDispatchService()


# I corpi che i due gestori leggono. La richiesta risponde sempre lo stesso
# messaggio (anche senza `identificativo`): nessun dato su chi esiste.
_RESET_REQUEST_REQUEST = inline_serializer(
    name="CorePasswordResetRequestReq",
    fields={"identificativo": serializers.CharField(help_text="Nome utente o email")},
)

_RESET_VALIDATE_REQUEST = inline_serializer(
    name="CorePasswordResetValidateReq",
    fields={"token": serializers.CharField()},
)

_RESET_CONFIRM_REQUEST = inline_serializer(
    name="CorePasswordResetConfirmReq",
    fields={
        "token": serializers.CharField(),
        "new_password": serializers.CharField(),
        "new_password_confirm": serializers.CharField(),
    },
)


# Scopo: La credenziale di chi chiede il reset, dal nome utente O dall'email
# (L-4, D-9: chi entra dal portale o dallo shop conosce la sua email, non un
# nome utente). Con una «@» si cerca prima l'email (`credenziale_per_email`,
# la regola del login per email); se non trova niente, il nome utente esatto,
# perche' il modello non vieta una «@» in un nome utente. Vale per ogni
# credenziale: la prova e' il possesso dell'email a cui arriva il link, e
# restringere l'email ad alcune porte non proteggerebbe niente.
def _credenziale_del_reset(identificativo: str) -> User | None:
    if "@" in identificativo:
        user = credenziale_per_email(identificativo)
        if user is not None:
            return user
    return credenziale_per_nome_utente(identificativo)


# Scopo: Da dove parte il link del reset (brief-db-accessi-area-clienti
# §5.14.6 punto 4, K-4): il link nasce da una richiesta, quindi dalla PORTA da
# cui la persona l'ha chiesta — l'`url` pubblico della porta che combacia
# (`porta`, da `porta_della_richiesta`), cosi' il cliente reimposta la password
# e rientra dalla porta che apre la sua veste.
# ⭐ Nessuna porta, nessun link — tranne che per l'operatore, che non entra da
#    una porta: la pagina senza porta e' la sua, e il link parte da
#    `FRONTEND_URL` solo se la credenziale ha una veste OPERATORE utilizzabile
#    (`list_vesti_della_porta` sulla porta di login admin, la regola del suo
#    login). Il cliente che chiede il reset fuori dalle porte non riceve niente:
#    da quella pagina non entrerebbe. None = nessun link.
# ⛔ Mai l'host della richiesta: lo sceglie il client (avvelenamento
#    dell'header `Host`). Le due basi sono un dato registrato: la porta nel DB,
#    `FRONTEND_URL` nella configurazione.
# ⚠️ Fino al 2026-12-04 il link era sempre `FRONTEND_URL`: il cliente del
#    portale lo riceveva verso una pagina che non e' una porta, e dopo il
#    reset il login rispondeva `E_PORTA_NON_TROVATA`. Lo stesso giorno, fino
#    alla verifica, fuori dalle porte lo riceveva chiunque.
def _base_del_link(porta: dict[str, Any] | None, auth_user_id: int) -> str | None:
    if porta is not None:
        return str(porta["url"])
    if _auth_repo.list_vesti_della_porta(auth_user_id, PORTA_LOGIN_ADMIN, ""):
        return str(settings.FRONTEND_URL)
    return None


# Scopo: L'azienda che firma le due email del reset: quella della porta da cui
# la persona agisce, o il prodotto fuori dalle porte (l'operatore).
def _azienda_della_porta(porta: dict[str, Any] | None) -> str:
    return nome_azienda_nelle_email(porta["emittente_soggetto_ruolo_id"] if porta else None)


# La risposta della richiesta, uguale che la credenziale esista o no.
_MESSAGGIO_RICHIESTA = (
    "Se l'utente esiste e ha un'email configurata, ricevera' un link per reimpostare la password."
)


# Scopo: Il lavoro di una richiesta di reset: cerca la credenziale, emette il
#        token e spedisce il link. Senza credenziale utilizzabile, o senza un
#        link da darle, non fa niente. Gira dopo la risposta.
def _spedisci_link_reset(identificativo: str, porta: dict[str, Any] | None) -> None:
    user = _credenziale_del_reset(identificativo)
    if user is None or not user.is_active or not user.email:
        return
    base_link = _base_del_link(porta, user.id)
    if base_link is None:
        # Nessun link, e quindi nessun token. Per id, mai il valore digitato:
        # puo' essere un'email, o una password finita nel campo sbagliato.
        logger.info("security.password_reset_senza_porta user_id=%s", user.id)
        return
    # Vale solo l'ultimo link chiesto: i precedenti li spegne il verbo. None =
    # credenziale spenta nel frattempo (Q-P26-2): nessuna email.
    token_plain = _token_service.emetti_reset(
        user.id,
        scadenza_ore=_RESET_SCADENZA_ORE,
        meta={"richiesto_da": "self-service"},
    )
    if token_plain is None:
        return
    _email_service.send_email(
        codice_template=_TEMPLATE_RESET,
        destinatario=user.email,
        variabili={
            "nome": nome_visualizzato(user.id, _auth_repo),
            "azienda": _azienda_della_porta(porta),
            "link": f"{base_link}/reset-password/{token_plain}",
            "scadenza_ore": str(_RESET_SCADENZA_ORE),
        },
        # Il reparto dell'operatore sceglie l'account mittente.
        unita_organizzativa_id=_auth_repo.get_unita_organizzativa_id(user.id),
        ambito="SISTEMA",
        auth_user_id=user.id,
    )
    logger.info("security.password_reset_requested user_id=%s", user.id)


class PasswordResetRequestView(APIView):
    """POST: richiesta reset password — invia email con link.
    Sempre 200, anche se email non esiste (sicurezza: non rivelare email registrate)."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [PasswordResetRateThrottle]

    @extend_schema(request=_RESET_REQUEST_REQUEST, summary="Richiesta reset password", responses={200: dict})
    # Scopo: Riceve nome utente o email e risponde sempre lo stesso messaggio;
    #        la ricerca, il token e l'email vengono dopo la risposta.
    # ⛔ Dopo, e non dentro la richiesta: con la credenziale trovata si apriva la
    #    sessione SMTP, e il tempo di risposta diceva chi esiste (B-6 di
    #    brief-be-fe-db-verifica-sicurezza-2026-12).
    def post(self, request: Request) -> JsonResponse:
        da_cercare: list[tuple[str, dict[str, Any] | None]] = []

        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            # ⛔ La porta PRIMA di tutto, e per tutti: un percorso di pagina
            #    sbagliato e' un rifiuto che non deve dipendere dall'esistenza
            #    di chi chiede (la risposta non rivela chi c'e').
            porta = porta_della_richiesta(request)
            # Un valore che non e' testo (numero, lista) vale come assente: la
            # risposta resta la stessa, mai un 500 su un endpoint pubblico.
            grezzo = payload.get("identificativo")
            identificativo = grezzo.strip() if isinstance(grezzo, str) else ""
            if identificativo:
                da_cercare.append((identificativo, porta))
            return {"message": _MESSAGGIO_RICHIESTA}

        risposta = handle_post_json(request, handler=_handler)
        for identificativo, porta in da_cercare:
            dopo_la_risposta(risposta, partial(_spedisci_link_reset, identificativo, porta))
        return risposta


class PasswordResetValidateView(APIView):
    """POST: verifica se un token reset e' ancora valido (senza consumarlo)."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [VerificaTokenRateThrottle]

    @extend_schema(request=_RESET_VALIDATE_REQUEST, summary="Verifica token reset password", responses={200: dict})
    # Scopo: Verifica validita' token senza consumarlo. Usato dal frontend
    #        per mostrare il form o un messaggio di errore/scadenza.
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            token = PayloadValidator(validation_code=E_RESET).optional_string(payload, "token") or ""
            if _token_service.reset_vale(token):
                return {"valid": True}
            return {"valid": False, "message": "Token non valido, scaduto o gia' utilizzato."}

        return handle_post_json(request, handler=_handler)


class PasswordResetConfirmView(APIView):
    """POST: conferma reset con nuova password (consuma token)."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ConfermaTokenRateThrottle]

    @extend_schema(request=_RESET_CONFIRM_REQUEST, summary="Conferma reset password", responses={200: dict})
    # Scopo: Consuma token, imposta nuova password, blacklista token JWT,
    #        invia email di conferma, ritorna messaggio (senza nuovi token).
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            # Un token che non e' testo e' un 400 col campo, non un 500.
            token = PayloadValidator(validation_code=E_RESET).optional_string(payload, "token") or ""
            new_password = password_digitata(payload, "new_password")
            new_password_confirm = password_digitata(payload, "new_password_confirm")

            ErrorManager.require(bool(token), code=E_RESET, message="Token obbligatorio.")
            # ⛔ La porta PRIMA di consumare il link: un percorso di pagina
            #    sbagliato si rifiuta qui. Letta dentro il `try` dell'email,
            #    farebbe sparire l'avviso del cambio password a comando.
            porta = porta_della_richiesta(request)

            # Di chi e' il link, SENZA consumarlo. Un link che non vale, o di
            # una credenziale spenta dopo l'emissione, e' `E_TOKEN` dal DB.
            auth_user_id = _token_service.credenziale_del_reset(token)

            # Trova utente
            user = User.objects.filter(id=auth_user_id).first()
            ErrorManager.require(user is not None, code=E_RESET, message="Utente non trovato.")
            assert user is not None

            # Valida nuova password PRIMA di consumare il token
            valida_nuova_password(new_password, new_password_confirm, user=user, code=E_RESET)

            # Un verbo solo: consumo, password, cambio obbligatorio spento,
            # tentativi azzerati (`fn_conferma_reset_password`). Le sessioni,
            # tabelle di Django, si chiudono nella stessa transazione: se
            # falliscono, il link resta valido e la password quella di prima.
            # ⭐ D-2: chi dimostra di possedere l'email ha superato la prova
            # che il freno protegge — i tentativi si azzerano su TUTTE le
            # provenienze. ⛔ Il blocco dell'admin resta (D-B3): il reset
            # dimostra il possesso dell'email, non annulla una decisione.
            ip = get_client_ip(richiesta_django(request))
            with transaction.atomic():
                _token_service.conferma_reset(
                    token, password_hash=make_password(new_password), ip=ip,
                )
                blocca_token_sessioni(auth_user_id)

            # Invia email conferma
            uo_id = _auth_repo.get_unita_organizzativa_id(auth_user_id)
            try:
                _email_service.send_email(
                    codice_template=_TEMPLATE_CONFERMA,
                    destinatario=user.email,
                    variabili={
                        "nome": nome_visualizzato(user.id, _auth_repo),
                        "azienda": _azienda_della_porta(porta),
                        # Ora dell'AZIENDA, formato del BB: fino al 2026-10-09
                        # l'email scriveva l'ora UTC (B-6).
                        "data_cambio": format_datetime(timezone.now()),
                    },
                    unita_organizzativa_id=uo_id,
                    ambito="SISTEMA",
                    auth_user_id=auth_user_id,
                )
            except Exception:
                logger.exception("Errore invio email conferma reset per user_id=%s", auth_user_id)

            logger.info("security.password_reset_confirmed user_id=%s", auth_user_id)
            return {"message": "Password reimpostata con successo. Effettua il login con la nuova password."}

        return handle_post_json(request, handler=_handler)

