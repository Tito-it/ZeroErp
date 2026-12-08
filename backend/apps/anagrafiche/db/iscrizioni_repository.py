# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: L'iscrizione da se' del cliente (brief-db-accessi-area-clienti
#        §5.15.16 A, guida `architettura-multi-face-auth` §8.2): i verbi del DB
#        che le pagine anonime chiamano. La domanda, la pagina del link, la
#        conferma, le utility che l'azienda tiene aperte.
# Note: ⛔ Tutti SENZA utente in sessione: i verbi lo pretendono (una sessione
#       aperta e' `E_SCRIPT_CHIAMATA_NON_VALIDA`). Le regole — porta, freno,
#       utility, dati del soggetto, token — sono del DB: qui si trasporta.
#       ⛔ Il token arriva gia' come HASH: il testo in chiaro non tocca il DB
#       (D-IC-2).
# ------------------------------------------------------------
from __future__ import annotations

import json
from datetime import date
from decimal import Decimal
from typing import Any

from django.db import connection

from apps.core.db._helpers import fetchone_scalar, row_to_dict, rows_to_list

# Gli argomenti facoltativi di `anagrafiche.fn_registra_iscrizione`, nell'ordine
# della firma: il service li legge dal corpo con lo stesso nome (senza `p_`).
# ⚠️ I due enum si passano col loro cast: senza, PostgreSQL non sceglie la firma.
_FACOLTATIVI: tuple[tuple[str, str], ...] = (
    ("utility_id", "integer"),
    # ⛔ `bpchar`, non `character`: `::character` e' `char(1)`, e taglia «IT» in «I».
    ("stato_iso2", "bpchar"),
    ("codice_fiscale", "text"),
    ("partita_iva", "text"),
    ("cognome", "text"),
    ("nome", "text"),
    ("sesso", "varchar"),
    ("data_nascita", "date"),
    ("comune_nascita_id", "integer"),
    ("ragione_sociale", "text"),
    ("referente", "text"),
    ("forma_giuridica_id", "bigint"),
    ("id_prov_iscri_rea", "integer"),
    ("iscrizione_rea", "varchar"),
    ("capitale_sociale", "numeric"),
    ("socio_unico", "anagrafiche.socio_unico_enum"),
    ("liquidazione", "anagrafiche.liquidazione_enum"),
    ("destinatario_fe", "varchar"),
    ("pec_fatturazione", "varchar"),
    ("codice_sdi", "varchar"),
    ("data_costituzione", "date"),
)
# Le chiavi del corpo il cui parametro del verbo ha un altro nome. La provincia
# REA: il corpo tiene il nome di `dati_societari.id_prov_iscri_rea` (il form e'
# quello dei dati societari), la domanda ha `provincia_rea_id` e il verbo
# `p_provincia_rea_id` (brief-db-accessi-area-clienti §5.15.19). La traduzione
# sta qui sola: il service e la view parlano la chiave del corpo.
_PARAMETRO_DEL_VERBO: dict[str, str] = {"id_prov_iscri_rea": "provincia_rea_id"}
CAMPI_FACOLTATIVI_ISCRIZIONE: tuple[str, ...] = tuple(nome for nome, _ in _FACOLTATIVI)
# Il tipo SQL di ciascuno: il service ne ricava come leggerlo dal corpo, cosi'
# un argomento nuovo si scrive in un posto solo.
TIPI_FACOLTATIVI_ISCRIZIONE: dict[str, str] = dict(_FACOLTATIVI)


class IscrizioniRepository:
    # Scopo: La domanda (`anagrafiche.fn_registra_iscrizione`). Rende
    #        `iscrizione_id` e `scadenza` (quella del link). L'azienda la dice la
    #        porta di `indirizzo`; i dati li giudica la nascita di prova del
    #        soggetto, col codice di ciascuna regola.
    def registra(
        self, *, indirizzo: str, email: str, tipo_soggetto_dettaglio_id: int,
        token_hash: str, provenienza: str, facoltativi: dict[str, Any],
        indirizzi: list[dict[str, Any]],
    ) -> dict[str, Any]:
        argomenti = ", ".join(
            f"p_{_PARAMETRO_DEL_VERBO.get(nome, nome)} := %s::{tipo}"
            for nome, tipo in _FACOLTATIVI if nome in facoltativi
        )
        valori: list[Any] = [indirizzo, email, tipo_soggetto_dettaglio_id, token_hash, provenienza]
        valori += [_valore(facoltativi[nome]) for nome, _ in _FACOLTATIVI if nome in facoltativi]
        valori.append(json.dumps(indirizzi, default=str))
        sql = f"""
            SELECT iscrizione_id, scadenza
              FROM anagrafiche.fn_registra_iscrizione(
                  p_indirizzo := %s, p_email := %s,
                  p_tipo_soggetto_dettaglio_id := %s::bigint,
                  p_token_hash := %s, p_provenienza := %s::inet,
                  {argomenti + ", " if argomenti else ""}p_indirizzi := %s::jsonb)
        """  # noqa: S608 — i nomi vengono da `_FACOLTATIVI` e `_PARAMETRO_DEL_VERBO`, i valori sono parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, valori)
            riga = row_to_dict(cursor)
        assert riga is not None
        return riga

    # Scopo: La pagina del link: la conferma chiedera' la password? Non consuma
    #        il token; un token che non vale e' `E_TOKEN`.
    def richiede_password(self, token_hash: str) -> bool:
        with connection.cursor() as cursor:
            cursor.execute("SELECT anagrafiche.fn_iscrizione_del_token(%s)", [token_hash])
            return bool(fetchone_scalar(cursor))

    # Scopo: La conferma (`anagrafiche.fn_conferma_iscrizione`): consuma il
    #        token e decide. Rende `esito` (`CONFERMATA`, `RICHIESTA`,
    #        `RIFIUTATA`), `auth_user_id`, `identita_id`. Se la conferma si
    #        ferma, il consumo si annulla col resto e il link resta buono.
    def conferma(self, *, token_hash: str, password_hash: str | None, ip: str | None) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT esito, auth_user_id, identita_id"
                "  FROM anagrafiche.fn_conferma_iscrizione(%s, %s, %s::inet)",
                [token_hash, password_hash, ip],
            )
            riga = row_to_dict(cursor)
        assert riga is not None
        return riga

    # Scopo: Le utility che l'azienda tiene aperte all'iscrizione, nell'ordine
    #        del DB (`utility_id`, `codice`, `descrizione`).
    def utility_aperte(self, emittente_soggetto_ruolo_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT utility_id, codice, descrizione"
                "  FROM anagrafiche.fn_utility_aperte_iscrizione(%s::bigint)",
                [emittente_soggetto_ruolo_id],
            )
            return rows_to_list(cursor)

    # Scopo: La PK dell'emittente fiscale di un'azienda (il suo soggetto-ruolo),
    #        per la cascata dei parametri. Dal risolutore del DB, che e'
    #        SECURITY DEFINER: risponde anche senza utente in sessione.
    def emittente_fiscale_id(self, emittente_soggetto_ruolo_id: int) -> int | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_resolve_emittente_fiscale_id('soggetto_ruolo', %s::bigint)",
                [emittente_soggetto_ruolo_id],
            )
            valore = fetchone_scalar(cursor)
        return int(valore) if valore is not None else None


# Date e decimali gia' letti dal service passano come testo: il cast della firma
# li riporta al tipo.
def _valore(v: Any) -> Any:
    if isinstance(v, (date, Decimal)):
        return str(v)
    return v
