# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le immagini e i testi di un articolo, cio' che il negozio dell'area
#        clienti mostra nella scheda: letture e chiamate ai verbi del catalogo.
# Note: ⭐ Sono dell'articolo, comuni a tutte le aziende. ⛔ Il permesso (scrittura
#       sull'articolo) sta nei verbi.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import row_to_dict, rows_to_list
from apps.core.db.sql_write_helpers import esegui_verbo


class ArticoliContenutiRepository:
    """Immagini e testi di un articolo."""

    # Scopo: le immagini, nel loro ordine. La chiave dello storage non esce.
    def list_immagini(self, articolo_id: str) -> list[dict[str, Any]]:
        return self._righe(
            """
            SELECT i.id, i.ordine, i.principale, i.file_name, i.file_size_bytes, i.sha256
              FROM catalogo.articoli_immagini i
             WHERE i.articolo_id = %s::uuid
             ORDER BY i.ordine, i.id
            """,
            [articolo_id],
        )

    # Scopo: il file di un'immagine di QUELL'articolo, o None.
    def get_immagine(self, articolo_id: str, immagine_id: int) -> dict[str, Any] | None:
        return self._riga(
            "SELECT id, articolo_id::text, storage_key, sha256 FROM catalogo.articoli_immagini "
            "WHERE id = %s AND articolo_id = %s::uuid",
            [immagine_id, articolo_id],
        )

    # Scopo: i formati ammessi, dal vocabolario del DB.
    def list_formati(self) -> list[dict[str, Any]]:
        return self._righe(
            """
            SELECT ff.mime_type, ff.estensione
              FROM config.articoli_immagini_formati a
              JOIN config.formati_file ff ON ff.id = a.formato_file_id
             ORDER BY ff.ordine, ff.id
            """,
            [],
        )

    # Scopo: aggiunge un'immagine in coda. Ritorna l'id.
    def aggiungi_immagine(
        self, articolo_id: str, *, mime_type: str, file_name: str, file_size_bytes: int,
        storage_key: str, sha256: str,
    ) -> int:
        return int(esegui_verbo(
            "SELECT catalogo.fn_aggiungi_immagine_articolo("
            "%s::uuid, %s::varchar, %s::text, %s::bigint, %s::text, %s::varchar)",
            [articolo_id, mime_type, file_name, file_size_bytes, storage_key, sha256],
        ))

    # Scopo: l'ordine di TUTTE le immagini, e quale e' la principale (None: la
    #        prima dell'elenco).
    def ordina_immagini(
        self, articolo_id: str, immagine_ids: list[int], principale_id: int | None,
    ) -> None:
        esegui_verbo(
            "SELECT catalogo.fn_ordina_immagini_articolo(%s::uuid, %s::bigint[], %s::bigint)",
            [articolo_id, immagine_ids, principale_id],
        )

    # Scopo: toglie un'immagine. Ritorna la chiave del file, da cancellare DOPO
    #        il commit.
    def togli_immagine(self, immagine_id: int) -> str:
        return esegui_verbo("SELECT catalogo.fn_togli_immagine_articolo(%s::bigint)", [immagine_id])

    # Scopo: i testi, accesi e spenti, nel loro ordine.
    def list_testi(self, articolo_id: str) -> list[dict[str, Any]]:
        return self._righe(
            """
            SELECT d.id, d.descrizione, d.ordine, d.attivo
              FROM vendite.articoli_descrizioni_aggiuntive d
             WHERE d.articolo_id = %s::uuid
             ORDER BY d.ordine, d.id
            """,
            [articolo_id],
        )

    # Scopo: un testo di QUELL'articolo, o None.
    def get_testo(self, articolo_id: str, testo_id: int) -> dict[str, Any] | None:
        return self._riga(
            "SELECT id, descrizione, ordine, attivo FROM vendite.articoli_descrizioni_aggiuntive "
            "WHERE id = %s AND articolo_id = %s::uuid",
            [testo_id, articolo_id],
        )

    # Scopo: aggiunge un testo (`testo_id` None) o lo corregge. Ritorna l'id.
    def scrivi_testo(
        self, articolo_id: str, testo_id: int | None, *, descrizione: str,
        ordine: int | None = None, attivo: bool | None = None,
    ) -> int:
        return int(esegui_verbo(
            "SELECT catalogo.fn_scrivi_testo_articolo("
            "%s::integer, %s::uuid, %s::varchar, %s::smallint, %s::boolean)",
            [testo_id, articolo_id, descrizione, ordine, attivo],
        ))

    # Scopo: toglie un testo.
    def togli_testo(self, testo_id: int) -> None:
        esegui_verbo("SELECT catalogo.fn_togli_testo_articolo(%s::integer)", [testo_id])

    @staticmethod
    def _righe(sql: str, params: list[Any]) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return rows_to_list(cursor)

    @staticmethod
    def _riga(sql: str, params: list[Any]) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return row_to_dict(cursor)
