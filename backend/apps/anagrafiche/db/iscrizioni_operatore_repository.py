# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le domande d'iscrizione dal lato dell'OPERATORE (R-B6-1 del
#        brief-db-accessi-area-clienti, §5.15.18): la coda (lista 117
#        `anagrafiche.iscrizioni` sulla vista `vw_iscrizioni_lista`), il
#        dettaglio di una domanda, l'approvazione e il rifiuto.
# Note: ⛔ CON l'utente in sessione, al contrario di `iscrizioni_repository`
#       (le pagine anonime): la vista e' `security_invoker` e la RLS della
#       tabella da' all'operatore le sole domande delle aziende del suo
#       perimetro. Qui non si filtra niente in piu'.
#       ⛔ Chi puo' decidere (livello `TUTTO` sul cliente, la domanda
#       dell'azienda di chi agisce, solo una `RICHIESTA`) lo dicono i verbi
#       `fn_approva_iscrizione` e `fn_rifiuta_iscrizione`. L'approvazione
#       chiede `TUTTO` anche su `indirizzo` e `contatto`, perche' li fa
#       nascere col cliente; il rifiuto no, non scrive niente di loro.
#       ⭐ Perche' «Approva» e «Rifiuta» sono spenti lo dice la vista
#       `anagrafiche.vw_iscrizioni_azioni` (R-B6-2, §5.15.18): il primo motivo
#       di `fn_check_decisione_iscrizione`, la stessa check che i due verbi
#       sollevano (l'azienda di lavoro, lo stato). Le colonne sono quelle del
#       registro `config.azioni_riga` (`APPROVA_ISCRIZIONE`,
#       `RIFIUTA_ISCRIZIONE`), e il FE le legge col BB `useAzioneRiga`: qui
#       si proiettano e basta. Il livello resta al permesso e al verbo.
# ------------------------------------------------------------
from __future__ import annotations

from typing import Any

from django.db import connection

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    row_to_dict,
    sql_order_clause,
)

# Whitelist dell'ORDER BY: chiave = `campo_sorgente` del catalogo
# `anagrafiche.iscrizioni` (lista 117), valore = la colonna della vista con
# l'alias `v`. `motivo_rifiuto` (il testo dell'operatore) non e' ordinabile.
_ISCRIZIONI_ORDER_COLS: dict[str, str] = {
    c: f"v.{c}"
    for c in (
        "ragione_sociale_completa", "data_insert", "stato", "emittente_ragione_sociale",
        "porta_url", "email", "natura_descrizione", "id_fiscale_univoco_cf_piva",
        "utility_descrizione", "motivo", "esito_at",
    )
}

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo.
_RICERCA_ISCRIZIONI = RicercaFull(
    "anagrafiche.iscrizioni",
    ("ragione_sociale_completa", "email", "id_fiscale_univoco_cf_piva", "motivo_rifiuto"),
)

# Gli stati di una domanda (`anagrafiche.iscrizioni.stato`): il filtro della
# coda li accetta tutti, la schermata parte da `RICHIESTA`.
STATI_ISCRIZIONE: tuple[str, ...] = ("IN_ATTESA", "RICHIESTA", "CONFERMATA", "RIFIUTATA")

# Le colonne della vista che la lista e il dettaglio portano.
_COLONNE_VISTA = """
    v.id, v.data_insert, v.stato, v.stato_key,
    v.porta_id, v.porta_url,
    v.emittente_soggetto_ruolo_id, v.emittente_ragione_sociale,
    v.utility_id, v.utility_descrizione,
    v.email, v.tipo_soggetto_dettaglio_id, v.natura_codice_interno, v.natura_descrizione,
    v.ragione_sociale_completa, v.codice_fiscale, v.partita_iva, v.id_fiscale_univoco_cf_piva,
    v.motivo, v.motivo_key, v.motivo_rifiuto, v.esito_at,
    v.soggetto_id, v.cliente_id,
    az.approvazione_blocco_reason, az.approvazione_blocco_reason_key,
    az.rifiuto_blocco_reason, az.rifiuto_blocco_reason_key
"""

# La superficie delle due azioni di riga, accanto alla vista della coda.
_JOIN_AZIONI = "LEFT JOIN anagrafiche.vw_iscrizioni_azioni az ON az.iscrizione_id = v.id"


class IscrizioniOperatoreRepository:
    """Le domande d'iscrizione per l'operatore: lista, dettaglio, decisione."""

    # Scopo: La coda delle domande, paginata, con la ricerca del catalogo e il
    #        filtro sullo stato.
    def list_iscrizioni(
        self, *, search: str | None = None, stato: str | None = None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str = "data_insert", order_dir: str = "asc",
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=_ISCRIZIONI_ORDER_COLS,
            # Una coda di lavoro: la domanda piu' vecchia per prima.
            default=_ISCRIZIONI_ORDER_COLS["data_insert"],
            tiebreak="v.id",
        )
        conditions: list[str] = ["(%s::varchar IS NULL OR v.stato = %s)"]
        params: list[Any] = [stato, stato]
        add_ricerca_full_condition(conditions, params, search, _RICERCA_ISCRIZIONI, alias="v")
        sql = f"""
            SELECT {_COLONNE_VISTA},
                   COUNT(*) OVER () AS total_count
              FROM anagrafiche.vw_iscrizioni_lista v
              {_JOIN_AZIONI}
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — colonne e ordinamento dalle whitelist, i valori sono parametri
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: Una domanda con tutto cio' che la persona ha dichiarato: la riga
    #        della vista, i dati della tabella con le descrizioni (comune di
    #        nascita, forma giuridica, provincia REA, stato) e gli indirizzi,
    #        ciascuno col suo tipo, comune e stato decodificati. None = non
    #        c'e', o non e' nel perimetro di chi legge (la RLS non distingue).
    def get_iscrizione(self, iscrizione_id: int) -> dict[str, Any] | None:
        sql = f"""
            SELECT {_COLONNE_VISTA},
                   i.stato_id, st.descrizione AS stato_nazione_descrizione,
                   i.cognome, i.nome, i.sesso, i.data_nascita,
                   i.comune_nascita_id, cn.descrizione AS comune_nascita_descrizione,
                   i.ragione_sociale, i.referente,
                   i.forma_giuridica_id, fg.descrizione AS forma_giuridica_descrizione,
                   i.provincia_rea_id, pr.sigla AS provincia_rea_sigla,
                   pr.descrizione AS provincia_rea_descrizione,
                   i.iscrizione_rea, i.capitale_sociale,
                   i.socio_unico, i.liquidazione,
                   i.destinatario_fe, i.pec_fatturazione, i.codice_sdi,
                   i.data_costituzione,
                   COALESCE((
                       SELECT jsonb_agg(e.ind || jsonb_build_object(
                                  'tipo_indirizzo_descrizione', ti.descrizione,
                                  'comune_descrizione', co.descrizione,
                                  'stato_descrizione', si.descrizione)
                              ORDER BY e.n)
                         FROM jsonb_array_elements(i.indirizzi) WITH ORDINALITY AS e(ind, n)
                         LEFT JOIN config.tipi_indirizzi ti
                                ON ti.id = (e.ind->>'tipo_indirizzo_id')::integer
                         LEFT JOIN config.comuni co
                                ON co.id = (e.ind->>'comune_id')::integer
                         LEFT JOIN config.stati si
                                ON si.id = (e.ind->>'stato_id')::integer
                   ), '[]'::jsonb) AS indirizzi
              FROM anagrafiche.vw_iscrizioni_lista v
              JOIN anagrafiche.iscrizioni i ON i.id = v.id
              {_JOIN_AZIONI}
              LEFT JOIN config.stati st ON st.id = i.stato_id
              LEFT JOIN config.comuni cn ON cn.id = i.comune_nascita_id
              LEFT JOIN config.forme_giuridiche fg ON fg.id = i.forma_giuridica_id
              LEFT JOIN config.province pr ON pr.id = i.provincia_rea_id
             WHERE v.id = %s
        """  # noqa: S608 — le colonne sono una costante del modulo
        with connection.cursor() as cursor:
            cursor.execute(sql, [iscrizione_id])
            return row_to_dict(cursor)

    # Scopo: Il verbo `anagrafiche.fn_approva_iscrizione`: crea o aggancia
    #        soggetto, cliente, credenziale e veste come la conferma. Rende
    #        `esito` (`CONFERMATA`, o `RIFIUTATA` se la veste e' revocata),
    #        `auth_user_id`, `identita_id`, `serve_invito` (la veste e' nata
    #        spenta su una credenziale nuova: il BE manda l'invito).
    def approva(self, iscrizione_id: int) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT esito, auth_user_id, identita_id, serve_invito"
                "  FROM anagrafiche.fn_approva_iscrizione(%s::bigint)",
                [iscrizione_id],
            )
            riga = row_to_dict(cursor)
        assert riga is not None
        return riga

    # Scopo: Il verbo `anagrafiche.fn_rifiuta_iscrizione`: chiude la domanda
    #        `RIFIUTATA` col testo dell'operatore (`motivo_rifiuto`). Un testo
    #        vuoto e' `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO` (campo `motivo`).
    def rifiuta(self, iscrizione_id: int, motivo: str | None) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_rifiuta_iscrizione(%s::bigint, %s::text)",
                [iscrizione_id, motivo],
            )

    # Scopo: Il codice del conto del cliente nato dalla domanda, per l'etichetta
    #        dell'invito («Cliente <codice>», come l'invito del portale).
    def codice_conto_del_cliente(self, cliente_id: int) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT ba.codice"
                "  FROM anagrafiche.clienti c"
                "  JOIN anagrafiche.billing_account ba ON ba.id = c.billing_account_id"
                " WHERE c.id = %s",
                [cliente_id],
            )
            riga = cursor.fetchone()
        return str(riga[0]) if riga and riga[0] is not None else None
