# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Servizio token monouso generico — generazione, validazione, consumo.
#        Riutilizzabile per inviti, reset password, conferme email.
#        Il token in chiaro viene ritornato una sola volta al momento
#        della creazione. In DB si salva solo l'hash SHA-256.
# ------------------------------------------------------------

from __future__ import annotations

import hashlib
import secrets
from datetime import datetime, timedelta, timezone
from typing import Any

from apps.core.db.token_repository import TokenRepository
from apps.core.services.error_manager import ErrorManager

E_TOKEN = "E_TOKEN"  # noqa: S105 — codice errore, non un segreto


class TokenService:
    """Gestione token monouso: create, validate, consume, invalidate."""

    def __init__(self) -> None:
        self._repo = TokenRepository()

    # Scopo: Genera un token casuale e ne salva l'hash SHA-256 in DB.
    #        ⚠️ NON invalida i token precedenti: lo fa il chiamante, nella
    #        stessa transazione (invalidate_all per tipo e credenziale,
    #        invalidate_for_identita per una veste).
    #        `identita_id`: la veste dell'invito, in colonna (dal 2026-12-07;
    #        prima nel meta). Gli altri token non ne hanno.
    #        Ritorna il token in chiaro (unica volta — non recuperabile).
    def create(
        self,
        *,
        tipo: str,
        auth_user_id: int,
        scadenza_ore: int = 24,
        meta: dict[str, Any] | None = None,
        identita_id: int | None = None,
    ) -> str:
        token_plain, token_hash = self.nuova_coppia()

        scadenza = datetime.now(timezone.utc) + timedelta(hours=scadenza_ore)

        self._repo.create(
            token_hash=token_hash,
            tipo=tipo,
            auth_user_id=auth_user_id,
            scadenza_iso=scadenza.isoformat(),
            meta=meta,
            identita_id=identita_id,
        )

        return token_plain

    # Scopo: Valida un token senza consumarlo. Ritorna (auth_user_id, meta) o None.
    def validate(self, token: str, tipo: str) -> tuple[int, dict[str, Any]] | None:
        token_hash = self._hash(token)
        row = self._repo.find_valid(token_hash, tipo)
        if not row:
            return None
        return row["auth_user_id"], row.get("meta") or {}

    # Scopo: Valida il token di un invito senza consumarlo. Ritorna
    #        (auth_user_id, identita_id) o None; `identita_id` e' None per un
    #        token che non porta una veste (l'attivazione lo rifiuta).
    def validate_veste(self, token: str, tipo: str) -> tuple[int, int | None] | None:
        row = self._repo.find_valid(self._hash(token), tipo)
        if not row:
            return None
        identita_id = row.get("identita_id")
        return row["auth_user_id"], int(identita_id) if identita_id is not None else None

    # Scopo: Consuma un token (segna come utilizzato). Ritorna auth_user_id.
    #        Lancia ServiceError se il token non e' valido.
    def consume(self, token: str, tipo: str, ip: str | None = None) -> int:
        token_hash = self._hash(token)
        row = self._repo.find_valid(token_hash, tipo)
        ErrorManager.require(
            row is not None,
            code=E_TOKEN,
            message="Token non valido, scaduto o gia' utilizzato.",
        )
        assert row is not None

        consumed = self._repo.consume(row["id"], ip=ip)
        ErrorManager.require(consumed, code=E_TOKEN, message="Impossibile consumare il token.")

        return row["auth_user_id"]

    # Scopo: Il link dell'invito di una veste: consuma il token e accende la
    #        veste nella stessa transazione (`TokenRepository.accetta_invito_veste`,
    #        il verbo del DB). Ritorna (auth_user_id, identita_id, tipo).
    def accetta_invito_veste(
        self, token: str, tipi: tuple[str, ...], vesti: tuple[str, ...], ip: str | None,
    ) -> tuple[int, int, str]:
        riga = self._repo.accetta_invito_veste(self._hash(token), list(tipi), list(vesti), ip)
        return int(riga["auth_user_id"]), int(riga["identita_id"]), str(riga["tipo"])

    # Scopo: Invalida tutti i token di un tipo per un utente.
    def invalidate_all(self, tipo: str, auth_user_id: int) -> int:
        return self._repo.invalidate_all(tipo, auth_user_id)

    # Scopo: Invalida i token pendenti di una sola veste (tipi della porta +
    # la colonna `identita_id`). Vedi TokenRepository.invalidate_for_identita.
    def invalidate_for_identita(
        self, tipi: tuple[str, ...], auth_user_id: int, identita_id: int
    ) -> int:
        return self._repo.invalidate_for_identita(list(tipi), auth_user_id, identita_id)

    # Scopo: Un token nuovo: il testo in chiaro (per il link, una volta sola)
    #        e il suo hash (per il DB). La generazione ha una sede sola: la usa
    #        `create`, e il BE la chiama da se' quando il token lo scrive un verbo
    #        del DB, che riceve solo l'hash (la domanda d'iscrizione,
    #        `anagrafiche.fn_registra_iscrizione`, D-IC-2).
    @classmethod
    def nuova_coppia(cls) -> tuple[str, str]:
        # 32 bytes casuali → 64 caratteri hex
        token_plain = secrets.token_hex(32)
        return token_plain, cls._hash(token_plain)

    # Scopo: L'hash di un token in chiaro, per i verbi del DB che lo cercano
    #        da se' (il link della domanda d'iscrizione).
    @classmethod
    def hash_di(cls, token: str) -> str:
        return cls._hash(token)

    # Scopo: Calcola SHA-256 di un token in chiaro.
    @staticmethod
    def _hash(token: str) -> str:
        return hashlib.sha256(token.encode()).hexdigest()
