# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository per config.token_monouso — token monouso generico
#        riutilizzabile per inviti, reset password, conferme.
#        Il token in chiaro NON viene mai salvato: solo hash SHA-256.
# ------------------------------------------------------------

from __future__ import annotations

import json
from typing import Any

from django.db import connection

from apps.core.db._helpers import fetchone_scalar, row_to_dict


class TokenRepository:
    """Accesso DB per config.token_monouso."""

    # Scopo: Inserisce un token monouso (hash SHA-256). ⛔ NON invalida i
    #        token precedenti: QUALI invalidare lo decide il chiamante, nella
    #        sua transazione (`invalidate_all` per tipo e credenziale,
    #        `invalidate_for_identita` per una veste). Fino al 2026-09-25 qui si
    #        invalidava per tipo e credenziale, e l'invito della veste fornitore
    #        portale spegneva quello pendente della veste cliente della stessa
    #        persona (stessi tipi di token).
    # ⭐ La veste dell'invito sta nella colonna `identita_id` (dal 2026-12-07,
    #    brief-db-accessi-area-clienti §5.15.16 punto 13): la FK composita la
    #    vuole della credenziale. Fino ad allora stava in `meta.identita_id`, e
    #    la copiava in colonna il ponte del DB (`trg_token_monouso_a01_…`), che
    #    si ritira dopo questo passaggio. `meta` non la porta piu'.
    def create(
        self,
        *,
        token_hash: str,
        tipo: str,
        auth_user_id: int,
        scadenza_iso: str,
        meta: dict[str, Any] | None = None,
        identita_id: int | None = None,
    ) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                """INSERT INTO config.token_monouso
                       (token_hash, tipo, auth_user_id, scadenza, meta, identita_id)
                   VALUES (%s, %s, %s, %s::timestamptz, %s::jsonb, %s)
                   RETURNING id""",
                [token_hash, tipo, auth_user_id, scadenza_iso, json.dumps(meta or {}), identita_id],
            )
            return fetchone_scalar(cursor)

    # Scopo: Cerca un token valido (non utilizzato, non scaduto) per hash e tipo.
    #        Ritorna il record o None.
    def find_valid(self, token_hash: str, tipo: str) -> dict[str, Any] | None:
        sql = """
            SELECT id, token_hash, tipo, auth_user_id, identita_id, scadenza,
                   utilizzato, meta, data_insert
              FROM config.token_monouso
             WHERE token_hash = %s
               AND tipo = %s
               AND utilizzato = false
               AND scadenza > now()
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [token_hash, tipo])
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
    # ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 12): fino
    #    ad allora il BE consumava con `consume` e accendeva con
    #    `AuthRepository.attiva_identita`, ritirata.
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

    # Scopo: Segna un token come utilizzato (consumato). Salva IP e timestamp.
    def consume(self, token_id: int, ip: str | None = None) -> bool:
        sql = """
            UPDATE config.token_monouso
               SET utilizzato = true,
                   utilizzato_at = now(),
                   ip_utilizzo = %s::inet
             WHERE id = %s AND utilizzato = false
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [ip, token_id])
            return cursor.rowcount > 0

    # Scopo: Invalida i token pendenti di UNA veste (senza consumarli): i tipi
    # della sua porta, la credenziale, e la colonna `identita_id` (fino al
    # 2026-12-07 la chiave del meta). ⭐ Per veste
    # e non per tipo: due vesti della stessa porta (cliente e fornitore
    # portale della stessa persona) condividono i tipi, e il reinvio
    # dell'una non deve spegnere l'invito pendente dell'altra. I token senza
    # veste non appartengono a nessuna, e l'attivazione li rifiuta
    # (`fn_accetta_invito_veste`, `E_TOKEN`): si spengono anch'essi.
    def invalidate_for_identita(
        self, tipi: list[str], auth_user_id: int, identita_id: int
    ) -> int:
        sql = """
            UPDATE config.token_monouso
               SET utilizzato = true, utilizzato_at = now()
             WHERE tipo = ANY(%s)
               AND auth_user_id = %s
               AND utilizzato = false
               AND (identita_id = %s OR identita_id IS NULL)
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [tipi, auth_user_id, identita_id])
            return cursor.rowcount

    # Scopo: Invalida tutti i token di un tipo per un utente (senza consumarli).
    def invalidate_all(self, tipo: str, auth_user_id: int) -> int:
        sql = """
            UPDATE config.token_monouso
               SET utilizzato = true, utilizzato_at = now()
             WHERE tipo = %s AND auth_user_id = %s AND utilizzato = false
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [tipo, auth_user_id])
            return cursor.rowcount
