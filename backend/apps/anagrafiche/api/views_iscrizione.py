# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le pagine ANONIME dell'iscrizione da se' (brief-db-accessi-area-
#        clienti §5.15.16 A1-A5, guida `architettura-multi-face-auth` §8.2):
#          1. POST /api/v1/auth/iscrizione/ — la domanda (manda l'email col link)
#          2. POST /api/v1/auth/iscrizione/link/ — la pagina del link: serve
#             la password?
#          3. POST /api/v1/auth/iscrizione/conferma/ — la conferma
#          4. GET  /api/v1/auth/iscrizione/modulo/ — il modulo della porta
#             (utility aperte, nature del cliente, stati, province, e per
#             natura tipi di indirizzo e forme giuridiche)
#          5. GET  /api/v1/auth/iscrizione/{comuni,codici-postali,stradario,
#             stradario-generale}/ — le ricerche geografiche del modulo
# Note: ⭐ Sul modello del reset della password: `AllowAny`, nessuna
#       autenticazione, un throttle per IP accanto al freno del DB. L'azienda la
#       dice la porta dell'indirizzo della richiesta (BB
#       `indirizzo_della_richiesta`), mai un campo del corpo.
#       ⛔ Il token del link sta nel corpo, mai nel percorso, che finisce nei
#       log (B-9 di brief-be-fe-db-verifica-sicurezza-2026-12).
#       ⛔ Nessuna sessione aperta sulla richiesta: i verbi la rifiutano.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from django.http import JsonResponse
from drf_spectacular.utils import OpenApiParameter, extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.permissions import AllowAny
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.anagrafiche.db.iscrizioni_repository import CAMPI_FACOLTATIVI_ISCRIZIONE
from apps.anagrafiche.services.iscrizione_service import IscrizioneService
from apps.core.api.constants import (
    LOOKUP_COMUNI_LIMIT,
    LOOKUP_MAX_LIMIT,
    LOOKUP_STRADARIO_LIMIT,
    MAX_LIMIT,
)
from apps.core.api.endpoint_helpers import handle_post_json
from apps.core.api.payload_validators import (
    parse_list_params,
    password_digitata,
    qp_int_optional,
)
from apps.core.api.success_responses import success_response
from apps.core.api.throttling import (
    ConfermaTokenRateThrottle,
    IscrizioneRateThrottle,
    ModuloIscrizioneRateThrottle,
    VerificaLinkIscrizioneRateThrottle,
)
from apps.core.services.list_helpers import pagina_con_totale
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.services.request_context import (
    get_client_ip,
    provenienza_obbligatoria,
    indirizzo_della_richiesta,
    richiesta_django,
)
from apps.core.services.service_errors import E_VALIDATION_INPUT

_DOMANDA_REQ = inline_serializer(
    name="IscrizioneDomandaReq",
    fields={
        "email": serializers.EmailField(max_length=254),
        "tipo_soggetto_dettaglio_id": serializers.IntegerField(),
        "indirizzi": serializers.ListField(child=serializers.DictField(), required=False),
        **{nome: serializers.CharField(required=False, allow_null=True) for nome in CAMPI_FACOLTATIVI_ISCRIZIONE},
    },
)
_MESSAGGIO_RESP = inline_serializer(
    name="IscrizioneMessaggioResp",
    fields={"data": inline_serializer(name="IscrizioneMessaggioData", fields={
        "message": serializers.CharField(),
    })},
)
_TOKEN_RESP = inline_serializer(
    name="IscrizioneTokenResp",
    fields={"data": inline_serializer(name="IscrizioneTokenData", fields={
        "valid": serializers.BooleanField(),
        "requires_password": serializers.BooleanField(),
    })},
)
_LINK_REQ = inline_serializer(
    name="IscrizioneLinkReq",
    fields={"token": serializers.CharField()},
)
_CONFERMA_REQ = inline_serializer(
    name="IscrizioneConfermaReq",
    fields={
        "token": serializers.CharField(),
        "new_password": serializers.CharField(required=False),
        "new_password_confirm": serializers.CharField(required=False),
    },
)
_CONFERMA_RESP = inline_serializer(
    name="IscrizioneConfermaResp",
    fields={"data": inline_serializer(name="IscrizioneConfermaData", fields={
        "esito": serializers.ChoiceField(choices=["CONFERMATA", "RICHIESTA", "RIFIUTATA"]),
        "message": serializers.CharField(),
    })},
)


class IscrizioneDomandaView(APIView):
    """POST: la domanda d'iscrizione da se' (anonima). Sempre la stessa
    risposta, tranne gli errori dei dati."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [IscrizioneRateThrottle]

    @extend_schema(operation_id="auth_iscrizione_domanda", summary="Domanda d'iscrizione da se'", request=_DOMANDA_REQ, responses={200: _MESSAGGIO_RESP})
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return IscrizioneService().registra(
                payload,
                indirizzo=indirizzo_della_richiesta(request),
                provenienza=provenienza_obbligatoria(request),
            )

        return handle_post_json(request, handler=_handler)


# Scopo: Il token del link, dal corpo. Un token che non e' testo e' un 400 col
#        campo; assente vale vuoto, e lo rifiuta il DB come ogni link che non vale.
def _token_del_link(payload: dict[str, Any]) -> str:
    return PayloadValidator(validation_code=E_VALIDATION_INPUT).optional_string(payload, "token") or ""


class IscrizioneLinkView(APIView):
    """POST: la pagina del link (serve la password?), senza consumarlo."""

    permission_classes = [AllowAny]
    authentication_classes = []
    # ⛔ Un contatore suo, piu' largo di quello della conferma: la pagina
    #    ri-verifica il link dopo ogni conferma fallita, e con uno solo ogni
    #    conferma fallita contava doppio. Il limite c'e' perche' un link non
    #    valido scrive nel giornale degli errori del DB (2026-12-10).
    throttle_classes = [VerificaLinkIscrizioneRateThrottle]

    @extend_schema(operation_id="auth_iscrizione_link", summary="Il link della domanda: serve la password?", request=_LINK_REQ, responses={200: _TOKEN_RESP})
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return IscrizioneService().richiede_password(_token_del_link(payload))

        return handle_post_json(request, handler=_handler)


class IscrizioneConfermaView(APIView):
    """POST: la conferma della domanda (consuma il link)."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ConfermaTokenRateThrottle]

    @extend_schema(operation_id="auth_iscrizione_conferma", summary="Conferma della domanda d'iscrizione", request=_CONFERMA_REQ, responses={200: _CONFERMA_RESP})
    def post(self, request: Request) -> JsonResponse:
        def _handler(payload: dict[str, Any]) -> dict[str, Any]:
            return IscrizioneService().conferma(
                _token_del_link(payload),
                password=password_digitata(payload, "new_password"),
                password_confirm=password_digitata(payload, "new_password_confirm"),
                ip=get_client_ip(richiesta_django(request)),
            )

        return handle_post_json(request, handler=_handler)


_MODULO_RESP = inline_serializer(
    name="IscrizioneModuloResp",
    fields={"data": inline_serializer(name="IscrizioneModuloData", fields={
        "utilities": serializers.ListField(child=serializers.DictField()),
        "nature": serializers.ListField(child=serializers.DictField()),
        "default_tipo_soggetto_dettaglio_id": serializers.IntegerField(allow_null=True),
        "per_natura": serializers.DictField(child=serializers.DictField()),
        "stati": serializers.ListField(child=serializers.DictField()),
        "province": serializers.ListField(child=serializers.DictField()),
    })},
)
_PAGINA_RESP = inline_serializer(
    name="IscrizionePaginaResp",
    fields={"data": inline_serializer(name="IscrizionePaginaData", fields={
        "count": serializers.IntegerField(),
        "results": serializers.ListField(child=serializers.DictField()),
    })},
)
_RISULTATI_RESP = inline_serializer(
    name="IscrizioneRisultatiResp",
    fields={"data": inline_serializer(name="IscrizioneRisultatiData", fields={
        "results": serializers.ListField(child=serializers.DictField()),
    })},
)
_P_SEARCH = OpenApiParameter(name="search", type=str, required=False)
_P_LIMIT = OpenApiParameter(name="limit", type=int, required=False)
_P_COMUNE = OpenApiParameter(name="comune_id", type=int, required=False)


class _LetturaModuloView(APIView):
    """Le letture anonime del modulo: da una porta accesa, sotto throttle."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [ModuloIscrizioneRateThrottle]


class IscrizioneModuloView(_LetturaModuloView):
    """GET: il modulo della porta, in una lettura sola."""

    @extend_schema(operation_id="auth_iscrizione_modulo", summary="Il modulo d'iscrizione della porta", responses={200: _MODULO_RESP})
    def get(self, request: Request) -> JsonResponse:
        return success_response(IscrizioneService().modulo(indirizzo=indirizzo_della_richiesta(request)))


class IscrizioneComuniView(_LetturaModuloView):
    """GET: la ricerca dei comuni (come `lookup/comuni/`)."""

    @extend_schema(operation_id="auth_iscrizione_comuni", summary="Comuni per il modulo d'iscrizione",
                   parameters=[_P_SEARCH, _P_LIMIT, OpenApiParameter(name="offset", type=int, required=False)],
                   responses={200: _PAGINA_RESP})
    def get(self, request: Request) -> JsonResponse:
        p = parse_list_params(request.query_params, default_limit=LOOKUP_COMUNI_LIMIT, max_limit=LOOKUP_MAX_LIMIT)
        results, totale = IscrizioneService().comuni(
            indirizzo=indirizzo_della_richiesta(request),
            search=p["search"], limit=p["limit"], offset=p["offset"],
        )
        return success_response(pagina_con_totale(results, totale))


class IscrizioneCodiciPostaliView(_LetturaModuloView):
    """GET: i codici postali di un comune (come `codici-postali/?comune_id=`)."""

    @extend_schema(operation_id="auth_iscrizione_codici_postali", summary="Codici postali di un comune, per il modulo d'iscrizione",
                   parameters=[OpenApiParameter(name="comune_id", type=int, required=True), _P_LIMIT],
                   responses={200: _PAGINA_RESP})
    def get(self, request: Request) -> JsonResponse:
        # ⛔ Il comune e' obbligatorio: senza, la lettura non filtra e rende
        #    i codici postali di tutti i comuni.
        comune_id = qp_int_optional(request.query_params.get("comune_id"), "comune_id", min_val=1)
        if comune_id is None:
            raise ValueError("comune_id_invalid")
        # Tutti i CAP del comune in una pagina: la pagina piena dello standard.
        p = parse_list_params(request.query_params, default_limit=MAX_LIMIT, max_limit=MAX_LIMIT)
        results, totale = IscrizioneService().codici_postali(
            indirizzo=indirizzo_della_richiesta(request), comune_id=comune_id, limit=p["limit"],
        )
        return success_response(pagina_con_totale(results, totale))


class IscrizioneStradarioView(_LetturaModuloView):
    """GET: lo stradario di un comune (come `search/stradario/`)."""

    @extend_schema(operation_id="auth_iscrizione_stradario", summary="Stradario di un comune, per il modulo d'iscrizione",
                   parameters=[_P_COMUNE, _P_SEARCH, _P_LIMIT],
                   responses={200: _RISULTATI_RESP})
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp, default_limit=LOOKUP_STRADARIO_LIMIT, max_limit=LOOKUP_MAX_LIMIT)
        results = IscrizioneService().stradario(
            indirizzo=indirizzo_della_richiesta(request),
            comune_id=qp_int_optional(qp.get("comune_id"), "comune_id", min_val=0),
            search=p["search"], limit=p["limit"],
        )
        return success_response({"results": results})


class IscrizioneStradarioGeneraleView(_LetturaModuloView):
    """GET: lo stradario generale (come `search/stradario-generale/`)."""

    @extend_schema(operation_id="auth_iscrizione_stradario_generale", summary="Stradario generale, per il modulo d'iscrizione",
                   parameters=[_P_SEARCH, _P_LIMIT, OpenApiParameter(name="toponomastica_id", type=int, required=False)],
                   responses={200: _RISULTATI_RESP})
    def get(self, request: Request) -> JsonResponse:
        qp = request.query_params
        p = parse_list_params(qp, default_limit=LOOKUP_STRADARIO_LIMIT, max_limit=LOOKUP_MAX_LIMIT)
        results = IscrizioneService().stradario_generale(
            indirizzo=indirizzo_della_richiesta(request),
            search=p["search"],
            toponomastica_id=qp_int_optional(qp.get("toponomastica_id"), "toponomastica_id", min_val=0),
            limit=p["limit"],
        )
        return success_response({"results": results})
