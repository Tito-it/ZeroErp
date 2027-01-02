# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le fatture dell'area clienti viste dal cliente: una chiamata per
#        funzione `shop.fn_*` (brief-area-clienti-fatture-e-saldi §10.6).
# Note: ⛔ Qui non c'e' una regola. Quali fatture il cliente legge, i residui,
#       lo scaduto e lo stato del pagamento li decide il DB dalla veste della
#       sessione (GUC): nessuna funzione prende il cliente come argomento.
#       ⭐ Le funzioni rendono l'oggetto gia' composto: un campo in piu' domani
#       passa di qui senza toccare una riga.
# ------------------------------------------------------------

from __future__ import annotations

from datetime import date
from typing import Any

from apps.portale.db._helpers import un_oggetto, una_riga


class FattureRepository:
    """Letture e verbo del cliente sulle sue fatture."""

    # Scopo: quanto il cliente deve, quanto e' scaduto e quanto ha a credito,
    #        per valuta: `{alla_data, valute[]}`.
    def get_totali(self) -> dict[str, Any]:
        return un_oggetto("SELECT shop.fn_fatture_totali()", [])

    # Scopo: una pagina delle fatture, dalla piu' recente: `{totale_righe,
    #        righe[]}`. `filtro` None = tutte; il periodo e' sulla data della
    #        fattura, estremi compresi.
    # ⭐ `totale_righe` lo conta la funzione sui filtri, non sulla pagina: vale
    #    anche oltre l'ultima.
    def list_fatture(
        self, *, limit: int, offset: int, filtro: str | None = None,
        dal: date | None = None, al: date | None = None,
    ) -> dict[str, Any]:
        return un_oggetto(
            "SELECT shop.fn_fatture(%s::integer, %s::integer, %s::text, %s::date, %s::date)",
            [limit, offset, filtro, dal, al],
        )

    # Scopo: una fattura col dettaglio. Quella di un altro, quella non inviata e
    #        quella che non esiste: `E_FATTURA_NON_TROVATA`.
    def get_fattura(self, fattura_id: int) -> dict[str, Any]:
        return un_oggetto("SELECT shop.fn_fattura(%s::bigint)", [fattura_id])

    # Scopo: chiede la fattura per mail; rende `fattura_id` e i quattro campi
    #        `mail_*` gia' aggiornati. La manda il processo delle mail.
    def chiedi_mail(self, fattura_id: int) -> dict[str, Any]:
        return un_oggetto("SELECT shop.fn_fattura_chiedi_mail(%s::bigint)", [fattura_id])

    # Scopo: l'ultimo PDF valido di una fattura del cliente: `storage_key`,
    #        `file_name`, `mime_type`, `sha256`. Non lo produce.
    def get_pdf(self, fattura_id: int) -> dict[str, Any]:
        return una_riga(
            "SELECT p.storage_key, p.file_name, p.mime_type, p.sha256 "
            "FROM shop.fn_fattura_pdf(%s::bigint) p",
            [fattura_id],
        )
