# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le porte dell'azienda lette dal lato dell'accesso: la porta di un
#        indirizzo e l'url della porta principale di un'azienda
#        (brief-db-accessi-area-clienti §5.14.6, punti 3-5, 2026-12-04).
#        Le regole sono del DB, una sede ciascuna: qui si chiamano e basta.
#        ⛔ Il BE non legge `anagrafiche.emittenti_fiscali_porte` per decidere
#        quale porta combacia: sarebbe la seconda copia della regola di
#        `script.fn_porta_dell_indirizzo` (forma canonica, prefisso a una
#        barra, vince la piu' lunga). L'elenco delle porte di un'azienda per il
#        super admin sta in `EmittentiFiscaliPorteRepository`.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.db._helpers import fetchone_scalar, row_to_dict


class PorteRepository:
    """Le letture delle porte che servono all'accesso, ai link e alle loro email."""

    # Scopo: La porta accesa che combacia con un indirizzo (host, o host piu'
    #        percorso, com'e' arrivato), o None. Rende `porta_id`,
    #        `emittente_soggetto_ruolo_id`, `indirizzo` (la chiave), `url`
    #        (l'indirizzo pubblico) e `percorso` (`/Rossi`, scritto come
    #        nell'url; vuoto per una porta solo host). Si chiama anche senza
    #        utente in sessione.
    def porta_dell_indirizzo(self, indirizzo: str) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT porta_id, emittente_soggetto_ruolo_id,
                       indirizzo::text AS indirizzo, url::text AS url, percorso
                  FROM script.fn_porta_dell_indirizzo(%s)
                """,
                [indirizzo],
            )
            return row_to_dict(cursor)

    # Scopo: L'url pubblico della porta principale di un'azienda: da li'
    #        partono i link ai clienti che non nascono da una richiesta
    #        (l'invito). Senza porta principale il DB risponde
    #        `E_AZIENDA_SENZA_PORTA` (campo `emittente_soggetto_ruolo_id`), che
    #        risale tradotto dalla sua policy.
    def url_porta_principale(self, emittente_soggetto_ruolo_id: int) -> str:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_url_porta_principale(%s::bigint)::text",
                [emittente_soggetto_ruolo_id],
            )
            return str(fetchone_scalar(cursor))

    # Scopo: Il nome dell'azienda di una porta, per le email che partono da li'
    #        (`nome_azienda_nelle_email`): la ragione sociale completa del suo
    #        soggetto, o None se il soggetto non ha un nominativo. Tabelle
    #        senza RLS: vale anche dalle richieste anonime (l'iscrizione).
    def nome_azienda(self, emittente_soggetto_ruolo_id: int) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT s.ragione_sociale_completa
                  FROM anagrafiche.soggetti_ruoli sr
                  JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
                 WHERE sr.id = %s
                """,
                [emittente_soggetto_ruolo_id],
            )
            nome = fetchone_scalar(cursor)
            return str(nome) if nome else None
