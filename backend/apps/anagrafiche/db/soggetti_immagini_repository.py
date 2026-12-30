# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'immagine del soggetto (logo di un'azienda, foto di una persona):
#        letture di `anagrafiche.soggetti_immagini` e chiamate ai due verbi.
# Note: ⛔ Il permesso sta nei verbi (`anagrafiche.fn_check_immagine_soggetto_
#       modificabile`), chi vede che cosa sta nella RLS della tabella: qui non
#       si ripete nessuna delle due regole. Senza il contesto della richiesta
#       (GUC) la tabella risponde zero righe.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import fetchone_scalar, jsonb_out, row_to_dict, rows_to_list


class SoggettiImmaginiRepository:
    """Lettura e scrittura dell'immagine di un soggetto."""

    # Scopo: il file dell'immagine di un soggetto, o None se non ne ha una o se
    #        chi legge non la vede.
    def get(self, soggetto_id: str) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT mime_type, file_name, storage_key, sha256
                  FROM anagrafiche.soggetti_immagini
                 WHERE soggetto_id = %s::uuid
                """,
                [soggetto_id],
            )
            return row_to_dict(cursor)

    # Scopo: il soggetto della veste della sessione («io»), o None se la
    #        sessione non ha una veste utilizzabile. La stessa lettura con cui
    #        la check del DB riconosce «la propria» immagine.
    def get_soggetto_della_sessione(self) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT sr.soggetto_id::text
                  FROM script.fn_veste_della_sessione(
                           script.fn_identita_di_sessione('api.immagine_propria'),
                           script.fn_utente_di_sessione('api.immagine_propria')) v
                  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = v.soggetto_ruolo_id
                """
            )
            row = cursor.fetchone()
        return row[0] if row else None

    # Scopo: l'azienda che concede l'accesso alla veste della sessione,
    #        `{soggetto_id, nome, immagine_sha256}`; None se la sessione non ha
    #        una veste utilizzabile o la veste non ha un'azienda. L'impronta e'
    #        None anche quando la sessione non vede l'immagine (RLS).
    def get_azienda_della_sessione(self) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT s.id::text AS soggetto_id,
                       s.ragione_sociale_completa AS nome,
                       si.sha256 AS immagine_sha256
                  FROM script.fn_veste_della_sessione(
                           script.fn_identita_di_sessione('api.azienda_della_sessione'),
                           script.fn_utente_di_sessione('api.azienda_della_sessione')) v
                  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = v.emittente_soggetto_ruolo_id
                  JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
                  LEFT JOIN anagrafiche.soggetti_immagini si ON si.soggetto_id = s.id
                """
            )
            return row_to_dict(cursor)

    # Scopo: i formati ammessi, dal vocabolario del DB: `[{mime_type,
    #        estensione}]`. Il verbo li fa valere, qui si leggono per
    #        riconoscere il file prima di riscriverlo.
    def list_formati(self) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT ff.mime_type, ff.estensione
                  FROM config.soggetti_immagini_formati a
                  JOIN config.formati_file ff ON ff.id = a.formato_file_id
                 ORDER BY ff.ordine, ff.id
                """
            )
            return rows_to_list(cursor)

    # Scopo: i motivi per cui chi agisce non puo' cambiare l'immagine
    #        (`[]` = puo'). La stessa check che i verbi sollevano.
    def check_modificabile(self, soggetto_id: str) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_check_immagine_soggetto_modificabile(%s::uuid)",
                [soggetto_id],
            )
            return list(jsonb_out(fetchone_scalar(cursor)) or [])

    # Scopo: mette o sostituisce l'immagine. Ritorna la chiave dello storage di
    #        prima, None se non c'era: quel file lo cancella chi chiama, DOPO
    #        il commit.
    def imposta(
        self, soggetto_id: str, *, mime_type: str, file_name: str,
        file_size_bytes: int, storage_key: str, sha256: str,
    ) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_imposta_immagine_soggetto("
                "%s::uuid, %s::varchar, %s::text, %s::bigint, %s::text, %s::varchar)",
                [soggetto_id, mime_type, file_name, file_size_bytes, storage_key, sha256],
            )
            return fetchone_scalar(cursor)

    # Scopo: toglie l'immagine. Ritorna la chiave tolta, None se non c'era.
    def togli(self, soggetto_id: str) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_togli_immagine_soggetto(%s::uuid)", [soggetto_id],
            )
            return fetchone_scalar(cursor)
