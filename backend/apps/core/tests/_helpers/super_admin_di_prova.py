# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Il SUPER_ADMIN per la catena dei permessi in un test senza DB: il
#        patch di `PermissionResolver` con le risposte che il DB da' a lui
#        (privilegio, veste OPERATORE, `TUTTO` su aree e oggetti, ogni azione),
#        da usare come decoratore (di metodo o di classe) o come context manager. Va con
#        l'utente di `operatore_di_prova`.
# Note: ⭐ Regola del 2, ok Tid 2026-11-24 (D-J di
#       brief-db-porte-aperte-dalla-sola-guc §4.7). Il superuser Django non
#       concede piu' niente, e fino a quel giorno 77 file di test passavano la
#       catena con un `Mock()` nudo, il cui `is_superuser` e' vero: super
#       admin senza dirlo. Ora il test lo DICHIARA, nel solo modo che la catena
#       conosce.
#       ⭐ La catena non ha una scorciatoia per il SUPER_ADMIN (ritirata il
#       2026-12-21): chiede livelli e azioni al DB come per tutti, e li' lui ha
#       `TUTTO` e ogni azione accesa. Il finto risponde uguale. ⚠️ Un'area spenta
#       o fuori catalogo il DB la nega anche a lui: quel caso si prova sul DB
#       vero, non con questo finto.
#       ⚠️ Patch con `new`, non con `return_value`: il decoratore non aggiunge
#       un argomento al test, e la firma dei metodi resta quella di prima.
#       ⚠️ Una funzione che rende un patch NUOVO a ogni uso: un `_patch`
#       condiviso fra due test annidati si fermerebbe al primo `stop`.
#       ⚠️ Da decoratore di classe vale per i metodi `test*`, non per
#       `setUp`: e' il default di `unittest.mock`.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from unittest.mock import _patch, patch

from apps.core.services.permissions_resolver import PermissionResolver


def _sempre_si(*_args: Any, **_kwargs: Any) -> bool:
    return True


def _sempre_tutto(*_args: Any, **_kwargs: Any) -> str:
    return "TUTTO"


def _sempre_operatore(*_args: Any, **_kwargs: Any) -> str:
    return "OPERATORE"


# Scopo: il patch che fa rispondere SUPER_ADMIN a ogni utente del test, con
#        `TUTTO` su aree e oggetti e ogni azione concessa.
def super_admin_di_prova() -> _patch[Any]:
    return patch.multiple(
        PermissionResolver,
        is_super_admin=_sempre_si,
        get_ruolo_applicativo=_sempre_operatore,
        get_livello_area=_sempre_tutto,
        get_livello_oggetto=_sempre_tutto,
        check_azione=_sempre_si,
    )
