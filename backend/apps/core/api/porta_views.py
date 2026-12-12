# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: `GET /api/v1/core/porta/` — la BASE della pagina, cioe' il percorso
#        della porta da cui si entra (P-PERCORSO-2 di brief-db-accessi-area-
#        clienti, approvata da Tid il 2026-12-04; §5.14.6 punto 5). Il
#        frontend la chiede all'avvio, prima di montare il router: su
#        `portale.it/Rossi/login` il router nasce con la base `/Rossi/` e
#        trova la rotta `/login`. Dice anche se la pagina E' di una porta
#        (`porta`, 2026-12-11): il form di login ne ricava il canale.
# Note: ⭐ Il prefisso e' un DATO, non una configurazione: le porte le apre e
#       le spegne il super admin a programma acceso, quindi non si fissa ne'
#       alla build ne' in Nginx.
#       ⭐ Anonima: rivela soltanto che un percorso e' una porta accesa, cioe'
#       cio' che vede chiunque apra quell'indirizzo; non l'azienda, non le
#       vesti. Una base sbagliata non apre niente: la porta la ricontrolla il
#       DB al login, e cio' che si vede lo decide la row level security.
#       ⭐ Senza porta, o con una porta solo host, la base e' `/`: e' la
#       pagina dell'operatore, che non entra da una porta, e qui non e' un
#       errore. ⚠️ Per questo la base da sola non dice se si e' su una porta:
#       lo dice `porta`.
# ------------------------------------------------------------

from __future__ import annotations

from django.http import JsonResponse
from drf_spectacular.utils import extend_schema, inline_serializer
from rest_framework import serializers
from rest_framework.permissions import AllowAny
from rest_framework.request import Request
from rest_framework.views import APIView

from apps.core.api.success_responses import success_response
from apps.core.api.throttling import PortaRateThrottle
from apps.core.services.porta_della_richiesta import porta_della_richiesta


# Scopo: La base della pagina dal percorso della porta: `/Rossi` → `/Rossi/`,
#        vuoto (porta solo host) o nessuna porta → `/`. Il percorso arriva dal
#        DB nella grafia dell'url pubblico (V-PO-2): la base e i link al
#        cliente scrivono lo stesso percorso.
def base_della_porta(porta: dict | None) -> str:
    percorso = str((porta or {}).get("percorso") or "")
    return f"{percorso.rstrip('/')}/"


class PortaDellaPaginaView(APIView):
    """GET: la base della pagina e se e' di una porta, dalla porta della richiesta."""

    permission_classes = [AllowAny]
    authentication_classes = []
    throttle_classes = [PortaRateThrottle]

    @extend_schema(
        summary="La base della pagina (la porta da cui si entra)",
        description=(
            "Anonima. Host della richiesta piu' il percorso della pagina "
            "(header `X-Pagina-Percorso`), confrontati dal DB con le porte "
            "accese (`script.fn_porta_dell_indirizzo`). `base`: il percorso "
            "della porta con la barra finale (`/Rossi/`), oppure `/` senza "
            "porta o per una porta solo host. `porta`: vero se la pagina e' "
            "di una porta accesa, anche solo host. Un percorso che non comincia "
            "con `/` e' 500 `E_AUTH_CHIAMATA_NON_VALIDA` (classe `TECNICO`)."
        ),
        responses={200: inline_serializer(
            name="CorePortaResp",
            fields={"data": inline_serializer(
                name="CorePortaData",
                fields={"base": serializers.CharField(), "porta": serializers.BooleanField()},
            )},
        )},
    )
    def get(self, request: Request) -> JsonResponse:
        porta = porta_della_richiesta(request)
        return success_response({"base": base_della_porta(porta), "porta": bool(porta)})
