# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le righe delle due matrici degli indirizzi (tipo di ruolo, natura) che
#        un test sul DB vero si COSTRUISCE, nella sua transazione annullata:
#        quali tipi un ruolo o una natura chiedono lo decide il test, non il seed.
# Note: ⭐ Estratto il 2026-12-27 da `test_indirizzi_obbligatori_db` (regola del
#       2). Dal giorno in cui il ruolo FO non chiede piu' nessun tipo, i test
#       che leggevano il requisito dal seed si saltavano da soli.
# ------------------------------------------------------------
from __future__ import annotations

from django.db import connection

# La tabella di ogni matrice, la colonna che porta il titolare della riga (tipo
# di ruolo, natura) e la sua tabella di codici.
_MATRICI: dict[str, tuple[str, str, str]] = {
    "ruolo": ("config.tipi_ruolo_tipi_indirizzo", "tipo_ruolo_id", "config.tipi_ruoli"),
    "natura": ("config.tipi_soggetto_dettaglio_tipi_indirizzo", "tipo_soggetto_dettaglio_id",
               "config.tipi_soggetto_dettaglio"),
}


# Scopo: Una riga di matrice nello stato voluto: cancellata (`obbligatorio`
#        None) o riscritta, col ripiego. Titolare e tipi per codice interno.
#        L'id non ha default.
def imposta_matrice(
    matrice: str, titolare: str, tipo: str, obbligatorio: bool | None, ripiego: str | None = None,
) -> None:
    tabella, colonna, codici = _MATRICI[matrice]
    with connection.cursor() as cur:
        cur.execute("SELECT codice_interno, id FROM config.tipi_indirizzi")
        tipi = dict(cur.fetchall())
        cur.execute(f"SELECT id FROM {codici} WHERE codice_interno = %s", [titolare])
        titolare_id = cur.fetchone()[0]
        cur.execute(
            f"DELETE FROM {tabella} WHERE {colonna} = %s AND tipo_indirizzo_id = %s",
            [titolare_id, tipi[tipo]],
        )
        if obbligatorio is None:
            return
        cur.execute(
            f"INSERT INTO {tabella} (id, {colonna}, tipo_indirizzo_id, obbligatorio,"
            "                        fallback_tipo_indirizzo_id, attivo)"
            f" SELECT COALESCE(max(id), 0) + 1, %s, %s, %s, %s, true FROM {tabella}",
            [titolare_id, tipi[tipo], obbligatorio, tipi[ripiego] if ripiego else None],
        )
