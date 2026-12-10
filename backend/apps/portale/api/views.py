# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Endpoint namespace `/api/v1/portale/*` — flussi auth portale
#        (attivazione invito) + futuri endpoint MVP (me, billing-account,
#        fatture, scadenze, ordini-ricevuti, pagamenti). Gli endpoint
#        pubblici (attivazione-validate + attivazione) non richiedono JWT:
#        sono il building block `attivazione_veste_views` sulla porta
#        PORTALE. Le rotte autenticate, quando ci saranno, stanno su PortaleAPIView.
# ------------------------------------------------------------

from __future__ import annotations

from apps.core.api.attivazione_veste_views import (
    AttivazioneVesteValidateView,
    AttivazioneVesteView,
)
from apps.core.services.invito_veste import PORTA_PORTALE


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
