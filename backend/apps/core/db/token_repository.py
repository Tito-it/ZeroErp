# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository dei token monouso (inviti di una veste, reset della
#        password): solo i verbi del DB. Il token in chiaro NON arriva mai
#        qui: al DB va l'hash SHA-256.
# ⛔ Nessuna istruzione su `config.token_monouso` (Q-P26-1 (a), Tid 2026-12-10,
#    brief-db-accessi-area-clienti §5.15.16 F): un token scritto a mano vale
#    una password o una veste. L'app perde ogni privilegio sulla tabella: una
#    lettura nuova e' un verbo nuovo, si chiede al team DB.
# ------------------------------------------------------------

from __future__ import annotations

import json
from datetime import datetime
from typing import Any

from django.db import connection

from apps.core.db._helpers import fetchone_scalar, row_to_dict


class TokenRepository:
    """I verbi del DB sui token monouso."""

    # =================================================================
    # Il reset della password (anonimo: il permesso e' il token)
    # =================================================================

    # Scopo: Scrive il token di reset della credenziale e spegne i precedenti
    #        (`anagrafiche.fn_emetti_reset_password`): vale solo l'ultimo link.
    #        `False` = credenziale spenta o assente, e niente di scritto
    #        (Q-P26-2): chi chiama non spedisce e risponde come sempre.
    def emetti_reset_password(
        self, *, auth_user_id: int, token_hash: str, scadenza: datetime, meta: dict[str, Any],
    ) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_emetti_reset_password(%s, %s, %s, %s::jsonb)",
                [auth_user_id, token_hash, scadenza, json.dumps(meta)],
            )
            return bool(fetchone_scalar(cursor))

    # Scopo: La credenziale di un link di reset, senza consumarlo
    #        (`anagrafiche.fn_reset_del_token`). Un link che non vale, o di una
    #        credenziale spenta dopo l'emissione, e' `E_TOKEN` dal DB.
    def reset_del_token(self, token_hash: str) -> int:
        with connection.cursor() as cursor:
            cursor.execute("SELECT anagrafiche.fn_reset_del_token(%s)", [token_hash])
            return int(fetchone_scalar(cursor))

    # Scopo: La conferma del reset (`anagrafiche.fn_conferma_reset_password`):
    #        consuma il token, scrive la password gia' cifrata, spegne il cambio
    #        obbligatorio e azzera i freni di ogni provenienza (D-2), insieme.
    #        Il blocco dell'amministratore resta (D-B3). Ritorna la credenziale;
    #        le sessioni da chiudere sono del chiamante.
    def conferma_reset_password(self, *, token_hash: str, password_hash: str, ip: str | None) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_conferma_reset_password(%s, %s, %s::inet)",
                [token_hash, password_hash, ip],
            )
            return int(fetchone_scalar(cursor))

    # =================================================================
    # L'invito di una veste
    # =================================================================

    # Scopo: Scrive il token dell'invito di una veste
    #        (`anagrafiche.fn_emetti_invito_veste`, sull'amministratore della
    #        sessione): permesso, azienda e porta, segno della revoca tolto,
    #        link precedenti di QUELLA veste spenti (non quelli di un'altra
    #        veste della stessa credenziale). Ritorna l'id del token.
    # ⛔ Una veste gia' accesa non si invita (Q-P26-3): `E_INVITO_OPERATORE` o
    #    `E_INVITO_PORTALE` dal DB.
    def emetti_invito_veste(
        self, *, identita_id: int, token_hash: str, tipo: str, scadenza: datetime, meta: dict[str, Any],
    ) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_emetti_invito_veste(%s::bigint, %s, %s, %s, %s::jsonb)",
                [identita_id, token_hash, tipo, scadenza, json.dumps(meta)],
            )
            return int(fetchone_scalar(cursor))

    # Scopo: Credenziale, veste e tipo di un link d'invito, se e' di uno dei
    #        `tipi`, senza consumarlo (`anagrafiche.fn_invito_del_token`).
    #        None = il link non vale, o non porta una veste.
    def invito_del_token(self, token_hash: str, tipi: list[str]) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT auth_user_id, identita_id, tipo"
                "  FROM anagrafiche.fn_invito_del_token(%s, %s::text[])",
                [token_hash, tipi],
            )
            return row_to_dict(cursor)

    # Scopo: Il link dell'invito di una veste, col verbo del DB
    #        `anagrafiche.fn_accetta_invito_veste`: consuma il token (per hash
    #        e tipi della porta) e accende la veste per cui e' stato emesso, se
    #        e' fra `vesti`, nella stessa transazione. Rende `auth_user_id`,
    #        `identita_id` e `tipo` del token: credenziale e veste vengono dalle
    #        colonne del token, non dal chiamante.
    # ⛔ Ogni rifiuto e' del DB e risale com'e': `E_TOKEN` (non vale, senza
    #    veste, veste fuori dalla porta: la stessa risposta), `E_VESTE_REVOCATA`
    #    dal guard della tabella. Il consumo si annulla col rifiuto.
    def accetta_invito_veste(
        self, token_hash: str, tipi: list[str], vesti: list[str], ip: str | None,
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT auth_user_id, identita_id, tipo"
                "  FROM anagrafiche.fn_accetta_invito_veste("
                "%s, %s::text[], %s::config.ruolo_applicativo[], %s::inet)",
                [token_hash, tipi, vesti, ip],
            )
            riga = row_to_dict(cursor)
        # Il verbo rende una riga o solleva: zero righe e' un difetto del verbo.
        assert riga is not None
        return riga
