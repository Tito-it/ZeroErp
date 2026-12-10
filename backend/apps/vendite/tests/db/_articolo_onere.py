# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: UN ARTICOLO-ONERE PER UN TEST SUL DB VERO:
#        `crea_articolo_onere(cur, etichetta=…) -> articolo_id`, dal builder
#        `dbops.fn_pgtap_crea_articolo`, con una causale onere costruita per
#        lui e la natura SERVIZIO_UNA_TANTUM (un onere non e' mai merce:
#        `catalogo.trgfn_articoli_guard_onere_natura`).
# Note: estratto il 2026-12-10 (regola del 2, ok Tid) da
#       `test_riga_posizione_db` e `test_date_consegna_righe_db`.
#       ⭐ La causale si costruisce, non si cerca nel seed: una causale ha un
#       solo articolo, e quelle del seed possono averlo gia'.
#       ⚠️ L'etichetta entra nei codici della causale e dell'articolo: due
#       oneri nella stessa transazione vogliono due etichette.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any


def crea_articolo_onere(cur: Any, *, etichetta: str) -> str:
    codice = f"BE-ONERE-{etichetta}"
    cur.execute(
        "INSERT INTO config.causali_onere (codice_interno, codice, descrizione) "
        "VALUES (%s, %s, %s) RETURNING id",
        [codice.replace("-", "_"), codice, f"Fixture BE: onere {etichetta}"],
    )
    causale_id = cur.fetchone()[0]
    cur.execute(
        "SELECT dbops.fn_pgtap_crea_articolo(%s, false, "
        "p_natura_vendita_id => (SELECT id FROM config.nature_vendita "
        "WHERE codice_interno = 'SERVIZIO_UNA_TANTUM'), p_causale_onere_id => %s)",
        [codice, causale_id],
    )
    return str(cur.fetchone()[0])
