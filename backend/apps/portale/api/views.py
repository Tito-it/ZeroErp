# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint namespace `/api/v1/portale/*` — flussi auth portale
#        (attivazione invito) + futuri endpoint MVP (me, billing-account,
#        fatture, scadenze, ordini-ricevuti, pagamenti). Gli endpoint
#        pubblici (attivazione-validate + attivazione) non richiedono JWT:
#        sono il building block `attivazione_veste_views` sulla porta
#        PORTALE. Gli endpoint autenticati usano PortaleAPIView.
# ------------------------------------------------------------

from __future__ import annotations

from django.http import JsonResponse
from drf_spectacular.utils import extend_schema
from rest_framework.request import Request

from apps.core.api.attivazione_veste_views import (
    AttivazioneVesteValidateView,
    AttivazioneVesteView,
)
from apps.core.api.base_views import PortaleAPIView
from apps.core.services.invito_veste import PORTA_PORTALE
from apps.shop.api.views import SHOP_STUB_RESPONSE_SCHEMA, shop_not_available_response


class AttivazionePortaleValidateView(AttivazioneVesteValidateView):
    """GET: verifica se un token attivazione portale e' ancora valido
    (no consume). Dice alla pagina se chiedere la password (§8.4.2)."""

    porta = PORTA_PORTALE


class AttivazionePortaleView(AttivazioneVesteView):
    """POST: attivazione portale cliente/fornitore (con password o con un clic)."""

    porta = PORTA_PORTALE
    messaggio_con_password = (
        "Account portale attivato con successo. "  # noqa: S105 — testo del messaggio, non una password
        "Effettua il login con la nuova password."
    )
    messaggio_cross = (
        "Accesso portale attivato. "
        "Effettua il login con le tue credenziali esistenti."
    )


class ProfileActivateShopView(PortaleAPIView):
    """POST /api/v1/portale/profile/activate-shop/ — SPENTA: risponde 501
    `E_SHOP_NON_DISPONIBILE` («registrazione chiusa»).

    ⏸️ Dal 2026-12-04 (brief-db-accessi-area-clienti §5.10.5 punto 7, D-VC-7 b):
    il gesto creava, accesa, una veste SHOP_CUSTOMER sul soggetto del cliente,
    e quel tipo di veste e' ritirato. La veste del cliente e' CLIENTE, per
    azienda, e la invita l'amministratore. Risponde «registrazione chiusa»
    fino all'iscrizione; il ritiro del codice e' del passo dopo l'iscrizione, e
    che cosa diventa lo shop e' la decisione D2 di Tid.
    """

    skip_area_check = True

    @extend_schema(
        request=None,
        summary="Attivazione dello shop dal portale (spenta: registrazione chiusa)",
        responses={501: SHOP_STUB_RESPONSE_SCHEMA},
    )
    def post(self, request: Request) -> JsonResponse:
        return shop_not_available_response(
            "Registrazione allo shop chiusa: l'accesso del cliente lo attiva "
            "l'amministratore dell'azienda."
        )
