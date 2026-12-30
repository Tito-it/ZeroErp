# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le azioni «conferma la vendita» (ordini e bolle) e «fai ripartire la
#        conferma per mail» (ordini del negozio): le colonne delle viste di
#        azione unite alle righe di una pagina o al dettaglio, e i tre verbi
#        (brief-negozio-area-clienti §13.4 richiesta 5).
# Note: ⭐ Si leggono DOPO la paginazione, per le sole chiavi della pagina: ogni
#       riga delle viste chiama le funzioni di controllo.
#       ⛔ Una riga che la vista non rende ha comunque le colonne, a NULL. Un
#       ordine che non nasce dal negozio non ha una conferma per mail:
#       `conferma_mail_stato` e' NULL, e il motivo vuoto li' NON vuol dire
#       «ammessa». Chi mostra il gesto guarda prima lo stato.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import rows_to_list
from apps.core.db.sql_write_helpers import esegui_verbo

# Le colonne comuni di «conferma la vendita»: le due viste le chiamano uguale.
_COLONNE_VENDITA: tuple[str, ...] = (
    "cliente_sospeso", "vendita_confermata_at", "vendita_confermata_da",
    "vendita_conferma_blocco_reason", "vendita_conferma_blocco_reason_key",
)
_COLONNE_ORDINE = _COLONNE_VENDITA + (
    "conferma_mail_stato", "conferma_mail_ultimo_errore",
    "riparti_blocco_reason", "riparti_blocco_reason_key",
)
_COLONNE_DDT = _COLONNE_VENDITA + ("vendita_confermata",)

_SQL_ORDINI = """
    SELECT v.ordine_id AS id, v.cliente_sospeso, v.vendita_confermata_at,
           cr.username AS vendita_confermata_da,
           v.vendita_conferma_blocco_reason, v.vendita_conferma_blocco_reason_key,
           m.conferma_mail_stato, m.conferma_mail_ultimo_errore,
           m.riparti_blocco_reason, m.riparti_blocco_reason_key
      FROM vendite.vw_ordini_vendita_azioni v
      LEFT JOIN shop.vw_ordini_conferma_mail_azioni m ON m.ordine_id = v.ordine_id
      LEFT JOIN script.fn_credenziali() cr ON cr.auth_user_id = v.vendita_confermata_da_auth_user_id
     WHERE v.ordine_id = ANY(%s::bigint[])
"""
_SQL_DDT = """
    SELECT v.ddt_id AS id, v.cliente_sospeso, v.vendita_confermata, v.vendita_confermata_at,
           cr.username AS vendita_confermata_da,
           v.vendita_conferma_blocco_reason, v.vendita_conferma_blocco_reason_key
      FROM vendite.vw_ddt_vendita_azioni v
      LEFT JOIN script.fn_credenziali() cr ON cr.auth_user_id = v.vendita_confermata_da_auth_user_id
     WHERE v.ddt_id = ANY(%s::bigint[])
"""


# Scopo: completa in place le righe (con `id`) con le colonne delle azioni.
def unisci_azioni_ordini(righe: list[dict[str, Any]]) -> None:
    _unisci(righe, _SQL_ORDINI, _COLONNE_ORDINE)


def unisci_azioni_ddt(righe: list[dict[str, Any]]) -> None:
    _unisci(righe, _SQL_DDT, _COLONNE_DDT)


def _unisci(righe: list[dict[str, Any]], sql: str, colonne: tuple[str, ...]) -> None:
    if not righe:
        return
    with connection.cursor() as cursor:
        cursor.execute(sql, [[riga["id"] for riga in righe]])
        azioni = {a["id"]: a for a in rows_to_list(cursor)}
    for riga in righe:
        trovate = azioni.get(riga["id"], {})
        riga.update({colonna: trovate.get(colonna) for colonna in colonne})


# Scopo: i tre verbi. Permesso, perimetro e motivi li dicono loro.
def conferma_vendita_ordine(ordine_id: int) -> None:
    esegui_verbo("SELECT vendite.fn_ordine_conferma_vendita(%s::bigint)", [ordine_id])


def conferma_vendita_ddt(ddt_id: int) -> None:
    esegui_verbo("SELECT vendite.fn_ddt_conferma_vendita(%s::bigint)", [ddt_id])


def riparti_conferma_mail(ordine_id: int) -> None:
    esegui_verbo("SELECT shop.fn_conferma_mail_riparti(%s::bigint)", [ordine_id])
