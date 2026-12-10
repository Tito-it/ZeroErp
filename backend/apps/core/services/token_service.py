# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Servizio dei token monouso — genera il token, ne calcola l'hash e
#        chiama i verbi del DB: reset della password, invito di una veste.
#        Il token in chiaro esiste una volta sola, all'emissione: al DB arriva
#        l'hash SHA-256.
# ------------------------------------------------------------

from __future__ import annotations

import hashlib
import secrets
from datetime import datetime, timedelta, timezone
from typing import Any

from django.db import DatabaseError, transaction

from apps.core.db.token_repository import TokenRepository
from apps.core.services.db_error_fields import db_error_code

E_TOKEN = "E_TOKEN"  # noqa: S105 — codice errore, non un segreto


class TokenService:
    """I token monouso: emissione, lettura senza consumo, uso."""

    def __init__(self) -> None:
        self._repo = TokenRepository()

    # Scopo: Emette il link di reset della credenziale; i precedenti si
    #        spengono nello stesso verbo. Ritorna il token in chiaro (unica
    #        volta), o None se la credenziale e' spenta: nessun link da spedire.
    def emetti_reset(
        self, auth_user_id: int, *, scadenza_ore: int, meta: dict[str, Any] | None = None,
    ) -> str | None:
        token_plain, token_hash = self.nuova_coppia()
        emesso = self._repo.emetti_reset_password(
            auth_user_id=auth_user_id, token_hash=token_hash,
            scadenza=self._scadenza(scadenza_ore), meta=meta or {},
        )
        return token_plain if emesso else None

    # Scopo: La credenziale di un link di reset, senza consumarlo. Un link che
    #        non vale solleva `E_TOKEN` dal DB.
    def credenziale_del_reset(self, token: str) -> int:
        return self._repo.reset_del_token(self._hash(token))

    # Scopo: Il link di reset vale ancora? Per la pagina che lo apre.
    # ⛔ Solo `E_TOKEN` vuol dire «non vale»: un altro errore del DB risale, e
    #    non diventa un link scaduto. Il savepoint tiene viva la transazione di
    #    chi chiama dopo il rifiuto.
    def reset_vale(self, token: str) -> bool:
        try:
            with transaction.atomic():
                self.credenziale_del_reset(token)
        except DatabaseError as exc:
            if db_error_code(exc) != E_TOKEN:
                raise
            return False
        return True

    # Scopo: Conferma il reset con la password gia' cifrata: consumo, password,
    #        cambio obbligatorio e freni in un verbo solo. Ritorna la credenziale.
    def conferma_reset(self, token: str, *, password_hash: str, ip: str | None) -> int:
        return self._repo.conferma_reset_password(
            token_hash=self._hash(token), password_hash=password_hash, ip=ip,
        )

    # Scopo: Emette il link d'invito di una veste; i precedenti della stessa
    #        veste si spengono nello stesso verbo. Ritorna il token in chiaro
    #        (unica volta). `tipo` e' quello della porta (`PortaInvito`).
    def emetti_invito(
        self, identita_id: int, *, tipo: str, scadenza_ore: int, meta: dict[str, Any] | None = None,
    ) -> str:
        token_plain, token_hash = self.nuova_coppia()
        self._repo.emetti_invito_veste(
            identita_id=identita_id, token_hash=token_hash, tipo=tipo,
            scadenza=self._scadenza(scadenza_ore), meta=meta or {},
        )
        return token_plain

    # Scopo: Un link d'invito senza consumarlo: (auth_user_id, identita_id,
    #        tipo), o None se non vale per nessuno dei `tipi` o non porta una
    #        veste. Un suggerimento alla pagina: l'accettazione rilegge tutto.
    def invito_del_token(self, token: str, tipi: tuple[str, ...]) -> tuple[int, int, str] | None:
        riga = self._repo.invito_del_token(self._hash(token), list(tipi))
        if riga is None:
            return None
        return int(riga["auth_user_id"]), int(riga["identita_id"]), str(riga["tipo"])

    # Scopo: Il link dell'invito di una veste: consuma il token e accende la
    #        veste nella stessa transazione (`TokenRepository.accetta_invito_veste`,
    #        il verbo del DB). Ritorna (auth_user_id, identita_id, tipo).
    def accetta_invito_veste(
        self, token: str, tipi: tuple[str, ...], vesti: tuple[str, ...], ip: str | None,
    ) -> tuple[int, int, str]:
        riga = self._repo.accetta_invito_veste(self._hash(token), list(tipi), list(vesti), ip)
        return int(riga["auth_user_id"]), int(riga["identita_id"]), str(riga["tipo"])

    # Scopo: Un token nuovo: il testo in chiaro (per il link, una volta sola)
    #        e il suo hash (per il verbo del DB). La generazione ha una sede
    #        sola: la usano le due emissioni qui sopra e la domanda
    #        d'iscrizione (`anagrafiche.fn_registra_iscrizione`, D-IC-2).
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

    # Scopo: L'istante di scadenza fra `ore` ore, col fuso.
    @staticmethod
    def _scadenza(ore: int) -> datetime:
        return datetime.now(timezone.utc) + timedelta(hours=ore)
