# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: «Per chi entri?» — la veste scelta dalla persona quando sulla stessa
#        porta ne ha piu' d'una (D-M8: un referente di piu' soggetti; un
#        cliente e un fornitore sulla porta del portale). B5 di
#        brief-db-accessi-area-clienti §5.5.8, D-BE4-1.
#          - `POST /api/v1/{admin|portale|shop}/token/veste/`: il passo della
#            SCELTA del login, con la sfida della scelta e `identita_id`.
#            Apre la sessione nella veste scelta.
#          - `GET|POST /api/v1/core/me/veste/`: in sessione, le altre vesti
#            della stessa porta e il cambio. Il cambio apre una sessione NUOVA
#            (`sid` nuovo) e chiude quella di prima (D-B5-2).
# Note: La sfida della scelta la consegna `auth_views.apri_sessione_o_scelta`
#       ad autenticazione finita (password, e codice se il secondo fattore e'
#       attivo). Non e' monouso, per decisione (D-B5-1): vedi
#       `sfida_secondo_fattore`.
#       Una veste alla volta per sessione: la visibilita' la decide il soggetto
#       della veste (RLS sulla GUC `app.current_identita_id`), e cambiare
#       soggetto e' sempre una sessione nuova (analisi-modello-area-clienti §9).
# ------------------------------------------------------------

from __future__ import annotations

import logging
from typing import Any

from django.contrib.auth.models import User
from django.http import HttpResponseBase, JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.permissions import AllowAny
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.core.api.auth_views import apri_sessione, voce_scelta_veste
from apps.core.api.base_views import DomainAPIView
from apps.core.api.endpoint_helpers import utente_autenticato
from apps.core.api.multi_veste_token_serializer import emetti_refresh_veste
from apps.core.api.refresh_cookie import handle_post_json_con_refresh
from apps.core.api.success_responses import success_response
from apps.core.api.throttling import SceltaVesteRateThrottle
from apps.core.db.auth_repository import AuthRepository
from apps.core.services import session_audit_service
from apps.core.api.jwt_audit_authentication import E_JWT_SENZA_SID
from apps.core.services.auth_constants import (
    JWT_CLAIM_RUOLO_APPLICATIVO,
    JWT_CLAIM_SID,
    PORTA_LOGIN_ADMIN,
    PORTA_LOGIN_PORTALE,
    PORTA_LOGIN_SHOP,
    porta_di_login,
)
from apps.core.services.auth_helpers import extract_identita_id_from_request
from apps.core.services.nome_tentato import digest_nome_tentato
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.services.request_context import (
    indirizzo_della_richiesta,
    provenienza_obbligatoria,
    richiesta_django,
    sid_corrente,
)
from apps.core.services.revoca_token import chiudi_sessione, lucchetto_sessioni, sessione_aperta
from apps.core.services.service_errors import E_VALIDATION_INPUT, ServiceError
from apps.core.services.sfida_secondo_fattore import (
    SPECIE_SCELTA,
    leggi_sfida,
    sfida_superata,
)

logger = logging.getLogger("security")

_auth_repo = AuthRepository()
_CORPO = PayloadValidator(validation_code=E_VALIDATION_INPUT)

E_VESTE_NON_TROVATA = "E_VESTE_NON_TROVATA"
E_SESSIONE_NOT_FOUND = "E_SESSIONE_NOT_FOUND"

_VOCE_VESTE = inline_serializer(
    name="CoreVesteSceltaVoce",
    fields={
        "identita_id": serializers.IntegerField(),
        "ruolo_applicativo": serializers.CharField(),
        "denominazione": serializers.CharField(help_text="Il soggetto della veste."),
    },
)


# Scopo: La veste `identita_id` fra le vesti UTILIZZABILI di `auth_user_id`
#        sulla porta, oppure None. Una lettura sola (`list_vesti_della_porta`,
#        con l'indirizzo della richiesta): la veste vale se e' della
#        credenziale, della porta e utilizzabile adesso, cioe' se sta
#        nell'elenco che il login avrebbe mostrato. Per il portale lo decide il
#        DB (`script.fn_vesti_della_porta`): il backend non filtra da se'.
def _veste_della_porta(
    auth_user_id: int, porta: str, identita_id: int, request: Any,
) -> dict[str, Any] | None:
    vesti = _auth_repo.list_vesti_della_porta(
        auth_user_id, porta, indirizzo_della_richiesta(request),
    )
    return next((v for v in vesti if int(v["id"]) == identita_id), None)


class AuditSceltaVesteTokenView(APIView):
    """Base astratta del passo della scelta: le sottoclassi fissano la
    `porta`, che deve essere quella della sfida."""

    permission_classes = [AllowAny]
    authentication_classes: list[Any] = []
    throttle_classes = [SceltaVesteRateThrottle]
    porta: str = ""

    @extend_schema(
        request=inline_serializer(
            name="CoreSceltaVesteTokenReq",
            fields={
                "sfida": serializers.CharField(help_text="La sfida della scelta."),
                "identita_id": serializers.IntegerField(help_text="La veste scelta, dall'elenco."),
            },
        ),
        responses={
            200: inline_serializer(
                name="CoreSceltaVesteTokenResp",
                fields={
                    "access": serializers.CharField(),
                    "password_change_required": serializers.BooleanField(required=False),
                },
            ),
        },
        summary="Login, passo della scelta: per chi si entra",
    )
    # Scopo: Chiude il login sulla veste scelta. Flusso: provenienza → sfida
    #        della scelta → credenziale attiva → blocco dell'amministratore →
    #        veste ancora fra quelle della porta → sessione.
    def post(self, request: Request) -> HttpResponseBase:
        if not self.porta:
            raise RuntimeError(
                "AuditSceltaVesteTokenView e' astratta: usa le sottoclassi per porta."
            )
        django_request = richiesta_django(request)

        def _handler(payload: dict[str, Any]) -> tuple[dict[str, Any], str]:
            provenienza = provenienza_obbligatoria(django_request)
            sfida = leggi_sfida(
                payload.get("sfida"), porta=self.porta, provenienza=provenienza,
                specie=SPECIE_SCELTA,
            )
            identita_id = _CORPO.require_positive_int(payload, "identita_id")
            user = User.objects.filter(id=sfida.auth_user_id, is_active=True).first()
            if user is None:
                raise sfida_superata("credenziale assente o disattivata")
            digest = digest_nome_tentato(user.get_username())
            # Un blocco dell'amministratore arrivato dopo la password (o dopo
            # il codice) vale anche qui: si ricontrolla come al secondo passo.
            _auth_repo.check_blocco_login(user.id, nome_digest=digest, provenienza=provenienza)
            veste = _veste_della_porta(user.id, self.porta, identita_id, django_request)
            if veste is None:
                raise sfida_superata("veste scelta non fra quelle utilizzabili della porta")
            return apri_sessione(
                user=user,
                identita=veste,
                digest=digest,
                provenienza=provenienza,
                django_request=django_request,
                secondo_fattore=sfida.secondo_fattore,
            )

        return handle_post_json_con_refresh(request, _handler)


class AdminSceltaVesteTokenView(AuditSceltaVesteTokenView):
    """Scelta della veste di /api/v1/admin/token/. L'operatore e' uno per
    credenziale (indice del giro 4), quindi la scelta qui non nasce: la
    rotta c'e' perche' le porte sono simmetriche, e la regola sta nel DB."""

    porta = PORTA_LOGIN_ADMIN


class PortaleSceltaVesteTokenView(AuditSceltaVesteTokenView):
    """Scelta della veste di /api/v1/portale/token/."""

    porta = PORTA_LOGIN_PORTALE


class ShopSceltaVesteTokenView(AuditSceltaVesteTokenView):
    """Scelta della veste di /api/v1/shop/token/ (⏸️ nessuna veste, D2)."""

    porta = PORTA_LOGIN_SHOP


class VesteDiSessioneView(DomainAPIView):
    """Le altre vesti della porta della sessione, e il cambio di veste."""

    # Non e' un'area funzionale: e' l'identita' con cui si lavora, e serve a
    # chiunque abbia una sessione, su qualunque porta (come `/core/me/`).
    skip_area_check = True
    # Su se' stessi: vale per ogni veste, anche il cliente (Q-PROFILO-1).
    ogni_veste = True

    @extend_schema(
        summary="Le altre vesti con cui si puo' entrare dalla porta della sessione",
        description=(
            "Le vesti utilizzabili della credenziale sulla porta della sessione, tolta "
            "quella della sessione: l'elenco di «Entra per un altro soggetto». Vuoto "
            "quando la persona ha una veste sola (sempre, per l'operatore)."
        ),
        responses={
            200: inline_serializer(
                name="CoreVesteDiSessioneResponse",
                fields={
                    "data": inline_serializer(
                        name="CoreVesteDiSessione",
                        fields={
                            "identita_id": serializers.IntegerField(
                                allow_null=True, help_text="La veste della sessione.",
                            ),
                            "altre": serializers.ListField(child=_VOCE_VESTE),
                        },
                    ),
                },
            ),
        },
    )
    # Scopo: Le opzioni del cambio, dal DB.
    def get(self, request: Request) -> JsonResponse:
        user = utente_autenticato(request)
        attuale = extract_identita_id_from_request(request)
        return success_response({
            "identita_id": attuale,
            "altre": [voce_scelta_veste(v) for v in self._altre_vesti(user.id, request, attuale)],
        })

    @extend_schema(
        summary="Entra per un altro soggetto: una sessione nuova nella veste scelta",
        description=(
            "Apre una sessione NUOVA (`sid` nuovo) nella veste `identita_id`, che deve essere "
            "della credenziale, della stessa porta della sessione e utilizzabile oggi, e chiude "
            "quella della richiesta (i suoi refresh in blacklist, riga LOGOUT). Il corpo porta "
            "l'access nuovo, il refresh va nel cookie. Il client sostituisce l'access e riparte "
            "dal boot."
        ),
        request=inline_serializer(
            name="CoreVesteDiSessioneRequest",
            fields={"identita_id": serializers.IntegerField()},
        ),
        responses={200: dict},
    )
    # Scopo: Il cambio di veste in sessione (D-B5-2: la sessione di prima si
    #        chiude).
    # ⛔ La sessione della richiesta dev'essere ancora APERTA
    #    (`sessione_aperta`, sotto lock nella stessa transazione). L'access di
    #    una sessione chiusa vale fino alla sua scadenza: senza la domanda, un
    #    secondo invio (doppio click, ripresa del client) apriva una terza
    #    sessione e lasciava aperta la seconda, e l'access rimasto dopo un
    #    logout apriva una sessione nuova, cioe' un refresh lungo da un access
    #    breve. La `Idempotency-Key` della base non lo impedisce: la base ne
    #    controlla solo la presenza, e il client ne genera una per chiamata.
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> tuple[dict[str, Any], str]:
            identita_id = _CORPO.require_positive_int(payload, "identita_id")
            user = utente_autenticato(request)
            attuale = extract_identita_id_from_request(request)
            sid_vecchio = sid_corrente(request)
            # `JwtAuditAuthentication` rifiuta gia' un token senza `sid`: qui
            # e' una difesa, con lo stesso codice, perche' senza `sid` non c'e'
            # una sessione da chiudere.
            if not sid_vecchio:
                raise ServiceError(
                    code=E_JWT_SENZA_SID,
                    message="Sessione non valida: accedere di nuovo.",
                    detail="cambio di veste da una richiesta senza sid",
                )
            veste = next(
                (v for v in self._altre_vesti(user.id, request, attuale) if int(v["id"]) == identita_id),
                None,
            )
            if veste is None:
                raise ServiceError(
                    code=E_VESTE_NON_TROVATA,
                    message="L'accesso indicato non esiste.",
                    detail=f"identita_id={identita_id} non fra le altre vesti della porta",
                )
            with lucchetto_sessioni(user.id):
                fine = sessione_aperta(user.id, sid_vecchio)
                if fine is None:
                    raise ServiceError(
                        code=E_SESSIONE_NOT_FOUND,
                        message="Sessione non trovata o gia' revocata.",
                        detail="cambio di veste da una sessione gia' chiusa",
                    )
                refresh = emetti_refresh_veste(user, veste, fine=fine)
                chiudi_sessione(
                    user.id, sid_vecchio, request=request, dettaglio={"cambio_veste_a": identita_id},
                )
                session_audit_service.record_login(
                    user_id=user.id,
                    request=richiesta_django(request),
                    jti=str(refresh[JWT_CLAIM_SID]),
                    dettaglio={"cambio_veste_da": attuale},
                )
            logger.info(
                "security.cambio_veste user_id=%s da=%s a=%s", user.id, attuale, identita_id,
            )
            return {"access": str(refresh.access_token)}, str(refresh)

        return handle_post_json_con_refresh(request, _handler)

    # Scopo: Le vesti utilizzabili della credenziale sulla porta della veste
    #        di sessione, tolta quella di sessione. La porta si legge dalla
    #        veste del token (`ruolo_applicativo`): una sessione resta sulla
    #        sua porta, e sul portale dentro l'azienda dell'indirizzo della
    #        richiesta (lo decide il DB). Una veste che non entra da nessuna
    #        porta non ha altre.
    @staticmethod
    def _altre_vesti(auth_user_id: int, request: Request, attuale: int | None) -> list[dict[str, Any]]:
        auth = getattr(request, "auth", None)
        ruolo = auth.get(JWT_CLAIM_RUOLO_APPLICATIVO) if auth else None
        porta = porta_di_login(ruolo)
        if porta is None:
            return []
        vesti = _auth_repo.list_vesti_della_porta(
            auth_user_id, porta, indirizzo_della_richiesta(request),
        )
        return [v for v in vesti if int(v["id"]) != attuale]
