# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il SECONDO PASSO del login (brief sicurezza §3.4-bis, T-2):
#        `POST /api/v1/{admin|portale|shop}/token/secondo-fattore/` con la
#        sfida del primo passo e un codice dell'app di autenticazione, oppure
#        un codice di recupero. Riuscito, apre la sessione nella veste che il
#        primo passo aveva gia' risolto: access nel corpo, refresh nel cookie.
#        Se il primo passo non l'aveva risolta (piu' vesti utilizzabili sulla
#        porta), le vesti si rileggono adesso: una sola → la sessione; piu'
#        d'una → la SCELTA, con la sfida della scelta e l'elenco dei soggetti,
#        che si mostra solo a chi ha anche il codice (D-BE4-1, B5 di
#        brief-db-accessi-area-clienti §5.5.8).
# Note: Freno della credenziale anche qui (D-T2 del brief DB): blocco
#       ricontrollato (un blocco dell'admin arrivato fra i due passi vale), e
#       un codice sbagliato, ripresentato o di recupero non valido conta come
#       un tentativo fallito, come una password sbagliata. Il SUCCESSO sul
#       freno si registra solo qui (`chiudi_accesso_riuscito`): la password
#       giusta del primo passo non azzera i tentativi del codice.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.contrib.auth.models import User
from django.http import HttpResponseBase
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.permissions import AllowAny
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.core.api.auth_views import apri_sessione_o_scelta
from apps.core.api.refresh_cookie import handle_post_json_con_refresh
from apps.core.api.throttling import SecondoFattoreRateThrottle
from apps.core.db.auth_repository import AuthRepository
from apps.core.db.secondo_fattore_repository import STATO_DEVICE_ATTIVO
from apps.core.services.auth_constants import PORTA_LOGIN_ADMIN, PORTA_LOGIN_PORTALE, PORTA_LOGIN_SHOP
from apps.core.services.nome_tentato import digest_nome_tentato
from apps.core.services.request_context import (
    indirizzo_della_richiesta,
    provenienza_obbligatoria,
    richiesta_django,
)
from apps.core.services.secondo_fattore_service import SecondoFattoreService
from apps.core.services.sfida_secondo_fattore import (
    SPECIE_CODICE,
    Sfida,
    leggi_sfida,
    sfida_superata,
)


_auth_repo = AuthRepository()
_secondo_fattore = SecondoFattoreService()

_RICHIESTA = inline_serializer(
    name="CoreSecondoFattoreTokenReq",
    fields={
        "sfida": serializers.CharField(),
        "codice": serializers.CharField(required=False),
        "codice_recupero": serializers.CharField(required=False),
    },
)
_RISPOSTA = inline_serializer(
    name="CoreSecondoFattoreTokenResp",
    fields={
        "access": serializers.CharField(
            required=False, help_text="La sessione aperta. Assente con la scelta della veste.",
        ),
        "password_change_required": serializers.BooleanField(required=False),
        "codici_recupero_rimasti": serializers.IntegerField(required=False),
        "veste_da_scegliere": serializers.BooleanField(
            required=False,
            help_text="Vero quando la persona ha piu' vesti sulla porta: nessuna sessione, "
            "si sceglie con POST …/token/veste/.",
        ),
        "sfida": serializers.CharField(required=False, help_text="La sfida della scelta."),
        "scade_in_secondi": serializers.IntegerField(required=False),
        "vesti": serializers.ListField(
            child=serializers.DictField(),
            required=False,
            help_text="identita_id, ruolo_applicativo, denominazione del soggetto.",
        ),
    },
)


class AuditSecondoFattoreTokenView(APIView):
    """Base astratta del secondo passo: le sottoclassi fissano la `porta`,
    che deve essere quella della sfida."""

    permission_classes = [AllowAny]
    authentication_classes: list[Any] = []
    # Un contatore suo, non quello del login: vedi SecondoFattoreRateThrottle.
    throttle_classes = [SecondoFattoreRateThrottle]
    porta: str = ""

    @extend_schema(
        request=_RICHIESTA,
        responses={200: _RISPOSTA},
        summary="Login, secondo passo: codice del secondo fattore",
    )
    # Scopo: Chiude il login a due passi. Flusso: provenienza → sfida →
    #        credenziale, veste e device ancora validi → blocco → codice (o
    #        codice di recupero) → sessione nella veste della sfida, o la
    #        scelta della veste.
    def post(self, request: Request) -> HttpResponseBase:
        if not self.porta:
            raise RuntimeError(
                "AuditSecondoFattoreTokenView e' astratta: usa le sottoclassi per porta."
            )
        django_request = richiesta_django(request)

        def _handler(payload: dict[str, Any]) -> tuple[dict[str, Any], str | None]:
            provenienza = provenienza_obbligatoria(django_request)
            sfida = leggi_sfida(
                payload.get("sfida"), porta=self.porta, provenienza=provenienza,
                specie=SPECIE_CODICE,
            )
            return self._chiudi(sfida, payload, provenienza, django_request)

        return handle_post_json_con_refresh(request, _handler)

    # Scopo: La parte che segue una sfida valida: rilegge cio' che puo' essere
    #        cambiato fra i due passi, verifica la prova e apre la sessione (o
    #        consegna la scelta della veste: refresh None).
    def _chiudi(
        self, sfida: Sfida, payload: dict[str, Any], provenienza: str, django_request: Any,
    ) -> tuple[dict[str, Any], str | None]:
        user = User.objects.filter(id=sfida.auth_user_id, is_active=True).first()
        if user is None:
            raise sfida_superata("credenziale assente o disattivata")
        digest = digest_nome_tentato(user.get_username())

        # La veste deve valere ANCHE al secondo passo: fra i due passi puo'
        # essere stata spenta o essere uscita dalle sue date. Decide il DB.
        # Senza veste nella sfida (piu' vesti al primo passo) si rileggono
        # le vesti della porta: ne puo' essere rimasta una sola, o nessuna.
        if sfida.identita_id is not None:
            identita = _auth_repo.get_veste_utilizzabile(sfida.identita_id, user.id)
            vesti = [identita] if identita is not None else []
        else:
            vesti = _auth_repo.list_vesti_della_porta(
                user.id, self.porta, indirizzo_della_richiesta(django_request),
            )
        if not vesti:
            raise sfida_superata("veste della sfida non piu' utilizzabile")
        device = _secondo_fattore.device(user.id)
        if device["stato"] != STATO_DEVICE_ATTIVO:
            raise sfida_superata("secondo fattore non piu' attivo")

        prova = _secondo_fattore.verifica_prova(
            user,
            device,
            codice=payload.get("codice"),
            codice_recupero=payload.get("codice_recupero"),
            provenienza=provenienza,
        )
        rimasti = prova.recupero_rimasti

        dati, refresh = apri_sessione_o_scelta(
            user=user,
            vesti=vesti,
            porta=self.porta,
            digest=digest,
            provenienza=provenienza,
            django_request=django_request,
            secondo_fattore=prova.tipo,
        )
        # Quanti codici di recupero restano lo si dice subito, anche con la
        # scelta: il codice e' gia' stato consumato.
        if rimasti is not None:
            dati["codici_recupero_rimasti"] = rimasti
        return dati, refresh


class AdminSecondoFattoreTokenView(AuditSecondoFattoreTokenView):
    """Secondo passo di /api/v1/admin/token/."""

    porta = PORTA_LOGIN_ADMIN


class PortaleSecondoFattoreTokenView(AuditSecondoFattoreTokenView):
    """Secondo passo di /api/v1/portale/token/."""

    porta = PORTA_LOGIN_PORTALE


class ShopSecondoFattoreTokenView(AuditSecondoFattoreTokenView):
    """Secondo passo di /api/v1/shop/token/."""

    porta = PORTA_LOGIN_SHOP
