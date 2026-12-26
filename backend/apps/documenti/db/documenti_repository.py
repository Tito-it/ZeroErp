# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository per `documenti.template_documenti` e
#        `documenti.template_documenti_versioni`. Read (list/get) +
#        write (create/update template testata, Tranche E). Forward-compatibile
#        con comandi versione (Tranche F) e endpoint di generazione documento
#        (sorgente -> template applicabile, Tranche H/J).
#        Scope emittente passato dal service tramite lista whitelist
#        (`PermissionResolver.get_emittenti_pk_ids`); admin globale
#        riceve `None` e non filtra.
# ------------------------------------------------------------

from __future__ import annotations

import json
from typing import Any

from django.db import connection

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    limiti_pagina,
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    fetchone_scalar,
    row_to_dict,
    rows_to_list,
    sql_order_clause,
)
from apps.core.db.formati_file import sql_formati_ammessi
from apps.core.db.sql_write_helpers import (
    execute_dynamic_insert,
    execute_dynamic_update,
)
from apps.core.services.error_manager import ErrorManager


# Mappatura colonne ammesse per ORDER BY lato lista template.
# Whitelist anti-injection: i nomi vengono interpolati nella SQL e
# non possono provenire da input utente non validati.
# `attivo` e' NUCLEO: lo stato ordina sempre (regola di dominio, seed lista
# 'documenti.template_documenti'). Le quattro voci di decodifica restano nude
# perche' sono alias di output della SELECT (colonne di tabelle JOINte):
# ORDER BY le risolve per alias.
TEMPLATES_ORDER_COLUMNS: dict[str, str] = {
    "codice": "t.codice",
    "codice_interno": "t.codice_interno",
    "descrizione": "t.descrizione",
    "attivo": "t.attivo",
    "is_default": "t.is_default",
    "tipo_documento_output_descrizione": "tipo_documento_output_descrizione",
    "sorgente_tipo_descrizione": "sorgente_tipo_descrizione",
    "emittente_ragione_sociale": "emittente_ragione_sociale",
    # «Standard» e' una colonna della lista 24, ordinabile e filtrabile a
    # catalogo dal 2026-10-21 (K-9, D-8 di Tid, brief-db-modelli-documento-
    # standard): senza la voce qui la freccia della colonna rispondeva 400.
    "standard": "t.standard",
    "data_insert": "t.data_insert",
    "data_update": "t.data_update",
}


# Whitelist ORDER BY dei documenti generati di una sorgente (lista 84,
# `documenti.documenti_sorgente`). ⛔ Chiavata sul `campo_sorgente` FISICO del
# catalogo, che e' cio' che il frontend manda come `order_by`. «Originale»
# (`has_file_principale`) e le azioni NON ordinano a catalogo: fuori whitelist.
DOCUMENTI_SORGENTE_ORDER_COLUMNS: dict[str, str] = {
    "progressivo_sorgente": "d.progressivo_sorgente",
    "generato_at": "d.generato_at",
    "titolo": "d.titolo",
    "nome_file": "d.nome_file",
    "stato": "d.stato",
}

# Whitelist ORDER BY delle versioni di un template (lista 88,
# `documenti.template_versioni`). `valido_al` vuota = senza scadenza: sta IN
# CIMA al DESC, come in ogni lista con validita' del progetto (una versione
# aperta e' la piu' «lunga»). Lo dichiara il catalogo
# (`ui.lista_colonna.vuoto_ordinato_come_massimo`), non questa whitelist.
TEMPLATE_VERSIONI_ORDER_COLUMNS: dict[str, str] = {
    "versione": "v.versione",
    "titolo": "v.titolo",
    "stato": "v.stato",
    "valido_dal": "v.valido_dal",
    "valido_al": "v.valido_al",
    "attivo": "v.attivo",
    "data_update": "v.data_update",
}


# Whitelist colonne ammesse in INSERT (testata template).
# Audit (`data_insert/update`, `user_insert/update`) gestita dal DB.
# `tx_id` lasciata al default.
TEMPLATE_CREATE_COLUMNS: tuple[str, ...] = (
    "tipo_documento_output_id",
    "codice",
    "codice_interno",
    "descrizione",
    "sorgente_tipo_id",
    "context_builder_code",
    "file_name_pattern",
    "emittente_fiscale_id",
    "is_default",
    "attivo",
    "meta",
)


# Whitelist colonne ammesse in UPDATE.
# Immutabili dopo create: `tipo_documento_output_id`, `sorgente_tipo_id`,
# `emittente_fiscale_id` (la chiave logica del template e' (output, sorgente,
# emittente) — cambiarla equivale a creare un nuovo template).
# `codice` e `codice_interno` sono UPDATEable per consentire correzione
# tipi/normalizzazione, ma il service decide eventualmente di vincolarli.
TEMPLATE_UPDATE_COLUMNS: tuple[str, ...] = (
    "codice",
    "codice_interno",
    "descrizione",
    "context_builder_code",
    "file_name_pattern",
    "is_default",
    "attivo",
    "meta",
)


# Whitelist colonne ammesse in INSERT su template_documenti_versioni.
# `versione` non c'e': il numero di ogni versione nuova lo assegna il DB
# (trigger `trgfn_template_documenti_versioni_assegna_numero`, dal 2026-11-17;
# il lucchetto di colonna lo ferma dopo la nascita). `stato` sempre
# 'BOZZA' su create (transizione PUBBLICATA passa solo dal comando dedicato
# pubblica_versione). `validita` e' STORED generated column (PG 18) da
# `valido_dal`/`valido_al`, non scrivibile.
VERSIONE_CREATE_COLUMNS: tuple[str, ...] = (
    "template_documento_id",
    "stato",
    "titolo",
    "formato_template",
    "html_template",
    "css_template",
    "markdown_template",
    "render_engine_id",
    "page_format",
    "page_orientation",
    "margin_top_mm",
    "margin_right_mm",
    "margin_bottom_mm",
    "margin_left_mm",
    "valido_dal",
    "valido_al",
    "versione_contesto",
    "context_schema",
    "meta",
    "attivo",
    # L'origine di una copia dello standard: la scrive solo «personalizza»
    # sulla prima versione (brief-db-modelli-documento-standard §4.1 Q-5).
    # Che punti a una versione standard della stessa coppia lo controlla il
    # guard DB (E_DOCUMENTI_TEMPLATE_DERIVAZIONE_INVALIDA).
    "derivata_da_versione_id",
)


# Whitelist colonne ammesse in UPDATE su template_documenti_versioni.
# Immutabili escluse: `template_documento_id`, `versione`, `stato`.
# La transizione di stato passa solo dal comando dedicato pubblica_versione.
# Il trigger DB A1 (protect_pubblicata) blocca comunque l'update di
# html/css/render/layout/valido_* e di `stato` se OLD.stato e' PUBBLICATA o
# OBSOLETA (dal 20261114-04) — defense-in-depth.
# `versione_contesto` (la forma dei dati che la versione legge, NOT NULL senza
# default) e' nel suo `UPDATE OF` dal 20260930-17: si cambia solo in BOZZA.
VERSIONE_UPDATE_COLUMNS: tuple[str, ...] = (
    "titolo",
    "formato_template",
    "html_template",
    "css_template",
    "markdown_template",
    "render_engine_id",
    "page_format",
    "page_orientation",
    "margin_top_mm",
    "margin_right_mm",
    "margin_bottom_mm",
    "margin_left_mm",
    "valido_dal",
    "valido_al",
    "versione_contesto",
    "context_schema",
    "meta",
    "attivo",
)


# Mappatura colonne ammesse per ORDER BY lato lista asset.
# `attivo` e' NUCLEO (lo stato ordina sempre). ⛔ `valido_al` NON c'e' (D-4 di
# brief-db-lista-colonna-vuoto-in-ordine, Tid 2026-11-24): la lista di catalogo
# degli asset non ha la colonna, quindi il frontend non la puo' chiedere, e il
# suo `COALESCE(…, 'infinity')` era l'eccezione «vuoto come il massimo» scritta
# fuori dal catalogo.
# `asset_tipo_descrizione` ed `emittente_ragione_sociale` restano nude: sono
# alias di output della SELECT (colonne di tabelle JOINte).
ASSET_ORDER_COLUMNS: dict[str, str] = {
    "codice": "a.codice",
    "codice_interno": "a.codice_interno",
    "descrizione": "a.descrizione",
    "attivo": "a.attivo",
    "asset_tipo_descrizione": "asset_tipo_descrizione",
    "emittente_ragione_sociale": "emittente_ragione_sociale",
    "file_name": "a.file_name",
    "file_size_bytes": "a.file_size_bytes",
    "mime_type": "a.mime_type",
    "data_insert": "a.data_insert",
    "data_update": "a.data_update",
    "valido_dal": "a.valido_dal",
}


# Whitelist colonne ammesse in INSERT su documenti_generati (Tranche I).
# Audit (`data_*`/`user_*`) gestita dai trigger DB; `tx_id` popolata da
# `dbops.trgfn_tx_id_managed` (Decisione 76 — INSERT senza tx_id esplicito);
# `uid` default `uuidv7()` dal DDL; `stato` default `'GENERATO'`.
DOCUMENTO_GENERATO_CREATE_COLUMNS: tuple[str, ...] = (
    "tipo_documento_output_id",
    "template_documento_id",
    "template_versione_id",
    "sorgente_tipo_id",
    # ⭐ La chiave del documento nella colonna del `key_selector` del suo tipo
    #    (giro D.1 di brief-db-sorgente-documento-e-riga, 2026-11-07): l'una o
    #    l'altra, mai tutte e due (`chk_documenti_generati_sorgente_forma`).
    #    La coppia la dà `chiave_sorgente`.
    "sorgente_id",
    "sorgente_uid",
    "sorgente_riga",
    # La versione del documento letta a inizio stampa (`versione_sorgente`).
    "versione_sorgente",
    "progressivo_sorgente",
    "stato",
    "titolo",
    "nome_file",
    "context_json",
    "context_hash",
    "template_hash",
    "pdf_hash",
    "generato_da_user_id",
    "emittente_fiscale_id",
    "meta",
)


# Whitelist colonne ammesse in INSERT su documenti_generati_file.
# Audit + tx_id gestiti dal DB.
DOCUMENTO_GENERATO_FILE_CREATE_COLUMNS: tuple[str, ...] = (
    "documento_generato_id",
    "file_tipo_id",
    "mime_type",
    "file_name",
    "file_size_bytes",
    "storage_key",
    "sha256",
    "ordinamento",
    "is_principale",
    "meta",
)


# Whitelist colonne ammesse in INSERT su documenti_generati_eventi.
# Decisione 76: `tx_id` NON va passata esplicitamente (la popola
# l'automation regola 4). Append-only: niente UPDATE/DELETE colonne.
EVENTO_DOCUMENTO_CREATE_COLUMNS: tuple[str, ...] = (
    "documento_generato_id",
    "evento_tipo",
    "user_id",
    "esito",
    "messaggio",
    "detail",
    "meta",
)

# Colonne jsonb delle scritture dinamiche, dichiarate al BB (`jsonb=`).
# ⭐ Regola decisa da Tid il 2026-09-26: una STRINGA destinata a una colonna
#    jsonb e' TESTO JSON, non uno scalare stringa — dict/list il BB li
#    serializza da solo. Fino a quel giorno queste tre tabelle passavano da
#    `to_write_param` (sempre `json.dumps`): una stringa sarebbe diventata lo
#    scalare `"..."`. Oggi i chiamanti passano solo dict (`context_json` e'
#    il `json.loads` del contesto canonico, `detail`/`meta` letterali), quindi
#    nessun valore scritto cambia.
_DOCUMENTO_GENERATO_JSONB: tuple[str, ...] = ("context_json", "meta")
_DOCUMENTO_GENERATO_FILE_JSONB: tuple[str, ...] = ("meta",)
_EVENTO_DOCUMENTO_JSONB: tuple[str, ...] = ("detail", "meta")
_TEMPLATE_JSONB: tuple[str, ...] = ("meta",)
_ASSET_JSONB: tuple[str, ...] = ("meta",)
_VERSIONE_JSONB: tuple[str, ...] = ("context_schema", "meta")

# Colonne di `template_documenti_versioni` le cui stringhe NON si strippano
# (`letterali=` del BB, 2026-09-26): sono il CORPO del template, dove uno
# spazio o un a-capo ai bordi e' contenuto (un `<pre>`, un blocco markdown
# indentato), non rumore d'input.
_VERSIONE_LETTERALI: tuple[str, ...] = (
    "html_template",
    "css_template",
    "markdown_template",
)


# Whitelist colonne ammesse in INSERT su template_asset.
# Audit (`data_*`/`user_*`) gestiti dal DB; `validita` e' STORED generated
# column (PG 18) da `valido_dal`/`valido_al`, non scrivibile. `tx_id` lasciata al
# default.
ASSET_CREATE_COLUMNS: tuple[str, ...] = (
    "codice",
    "codice_interno",
    "descrizione",
    "asset_tipo_id",
    "mime_type",
    "file_name",
    "file_size_bytes",
    "storage_key",
    "sha256",
    "emittente_fiscale_id",
    "valido_dal",
    "valido_al",
    "attivo",
    "meta",
)


# Whitelist colonne ammesse in UPDATE su template_asset.
# **Immutabili dopo create** (trigger DB A4 protect_file): storage_key,
# sha256, file_size_bytes, mime_type, file_name.
# **Immutabili anagraficamente** (logica service): codice, codice_interno,
# asset_tipo_id, emittente_fiscale_id (la chiave logica e' (emittente, codice)).
# Modificabili: descrizione, valido_dal, valido_al, attivo, meta.
ASSET_UPDATE_COLUMNS: tuple[str, ...] = (
    "descrizione",
    "valido_dal",
    "valido_al",
    "attivo",
    "meta",
)


# Proiezione lista asset (no asset binario, no SQL pesante).
_ASSET_PROJECTION = """
    a.id,
    a.codice,
    a.codice_interno,
    a.descrizione,
    a.asset_tipo_id,
    tad.codice            AS asset_tipo_codice,
    tad.descrizione       AS asset_tipo_descrizione,
    tad.etichetta_key     AS asset_tipo_etichetta_key,
    a.mime_type,
    a.file_name,
    a.file_size_bytes,
    a.storage_key,
    a.sha256,
    a.emittente_fiscale_id,
    ef.codice             AS emittente_fiscale_codice,
    s_ef.ragione_sociale_completa
                          AS emittente_ragione_sociale,
    a.valido_dal,
    a.valido_al,
    a.attivo,
    a.data_insert,
    a.data_update
"""

_ASSET_PROJECTION_DETAIL = (
    _ASSET_PROJECTION + ",\n    a.meta,\n    a.user_insert,\n    a.user_update"
)

# Cosa si PUO' cercare nelle liste dei template e degli asset; cosa si cerca lo
# dice il catalogo della lista (`add_ricerca_full_condition`, brief-be-ricerca-
# full-liste-residue §2). Colonne semplici delle tabelle nel `FROM` (alias `t` e
# `a`), proiettate con lo stesso nome: forma a tupla.
# ⛔ Il `codice_interno` NON si cerca (Tid, 2026-09-23 — brief §7-bis): e' la
#    chiave immutabile del sistema, non il codice dell'operatore. Fino al
#    2026-09-24 la ricerca scritta a mano lo cercava; il catalogo non lo accende.
# ⭐ Senza 400 sotto soglia: template e asset sono tabelle di
#    CONFIGURAZIONE (Tid, 2026-09-24 — brief §6 e §13.3 a), come le altre
#    dell'area config. La soglia la dichiara il catalogo della lista
#    (`ricerca_min_caratteri`), non questo modulo.
_RICERCA_TEMPLATE_DOCUMENTI = RicercaFull("documenti.template_documenti", ("codice", "descrizione"))
_RICERCA_TEMPLATE_ASSET = RicercaFull("documenti.template_asset", ("codice", "descrizione", "file_name"))

# Cosa si PUO' cercare nei documenti generati di una sorgente (lista 84) e nelle
# versioni di un template (lista 88). Colonne semplici della tabella nel `FROM`,
# proiettate con lo stesso nome: forma a tupla, alias passato al BB.
_RICERCA_DOCUMENTI_SORGENTE = RicercaFull("documenti.documenti_sorgente", ("titolo", "nome_file"))
_RICERCA_TEMPLATE_VERSIONI = RicercaFull("documenti.template_versioni", ("titolo",))

# Quando un asset e' UTILIZZABILE nel render di oggi: lo dice il DB, nella
# vista `documenti.vw_template_asset_utilizzabili` (accesa e valida alla data
# operativa; sede unica della regola dal giro 4 di brief-db-revisione-documenti,
# D19). Qui la regola non si scrive: si chiede alla vista se l'asset `a` c'e'.
# ⭐ Una condizione sola, letta da due punti: la risoluzione di
#    `asset:<codice_interno>` nel render (`get_asset_per_render`) e il filtro
#    `utilizzabili` della lista, con cui l'editor dei template mostra gli asset
#    da richiamare. Se le due divergessero, l'editor proporrebbe un asset che
#    il render rifiuta.
_ASSET_UTILIZZABILE_OGGI = (
    "EXISTS (SELECT 1 FROM documenti.vw_template_asset_utilizzabili u"
    " WHERE u.template_asset_id = a.id)"
)

_ASSET_FROM = """
    FROM documenti.template_asset a
    JOIN documenti.tipi_asset_documento tad ON tad.id = a.asset_tipo_id
    JOIN anagrafiche.emittenti_fiscali ef ON ef.id = a.emittente_fiscale_id
    LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON sr_ef.id = ef.soggetto_ruolo_id
    LEFT JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr_ef.soggetto_id
"""


# Proiezione "list" — niente HTML/CSS/markdown (pesanti).
# Comune a list e get_template per uniformita' contratto.
_TEMPLATES_PROJECTION = """
    t.id,
    t.codice,
    t.codice_interno,
    t.descrizione,
    t.is_default,
    t.attivo,
    t.tipo_documento_output_id,
    tdo.codice           AS tipo_documento_output_codice,
    tdo.descrizione      AS tipo_documento_output_descrizione,
    tdo.etichetta_key    AS tipo_documento_output_etichetta_key,
    t.sorgente_tipo_id,
    s.codice             AS sorgente_tipo_codice,
    s.descrizione        AS sorgente_tipo_descrizione,
    t.context_builder_code,
    t.file_name_pattern,
    t.standard,
    t.emittente_fiscale_id,
    ef.codice            AS emittente_fiscale_codice,
    s_ef.ragione_sociale_completa
                         AS emittente_ragione_sociale,
    sc.stato             AS stato_scarto,
    t.data_insert,
    t.data_update
"""

_TEMPLATES_PROJECTION_DETAIL = (
    _TEMPLATES_PROJECTION
    + ",\n    t.meta,\n    t.user_insert,\n    t.user_update"
)

# ⚠️ L'emittente e' in LEFT JOIN: il modello standard non ne ha uno
#    (`chk_template_documenti_standard_senza_emittente`), e un JOIN interno lo
#    toglierebbe da ogni lettura senza nessun errore.
# ⭐ «Allineamento allo standard» (`stato_scarto`, colonna della lista 24, K-9)
#    e' la lettura del DB `vw_template_personalizzati_scarto` (K-10): ALLINEATA,
#    STANDARD_AVANTI, CONTESTO_SUPERATO, ORIGINE_NON_DICHIARATA,
#    STANDARD_NON_STAMPA (lo standard di riferimento manca, e' spento o oggi non
#    stampa: la copia resta in vista con questo stato). In LEFT JOIN:
#    la vista ha una riga solo per il modello d'emittente attivo che stampa
#    oggi, e lo standard non ne ha (NULL = non e' una copia da confrontare).
#    Il BE non ricalcola niente: la regola e' della vista.
_TEMPLATES_FROM = """
    FROM documenti.template_documenti t
    JOIN documenti.tipi_documento_output tdo ON tdo.id = t.tipo_documento_output_id
    JOIN config.sorgenti s ON s.id = t.sorgente_tipo_id
    LEFT JOIN anagrafiche.emittenti_fiscali ef ON ef.id = t.emittente_fiscale_id
    LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON sr_ef.id = ef.soggetto_ruolo_id
    LEFT JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr_ef.soggetto_id
    LEFT JOIN documenti.vw_template_personalizzati_scarto sc
           ON sc.template_documento_id = t.id
"""

# Il perimetro di lettura dei modelli: quelli degli emittenti in whitelist,
# piu' gli standard, che servono a tutti (brief-db-modelli-documento-standard
# §6). Un parametro: la whitelist `bigint[]`.
_TEMPLATE_IN_SCOPE = "(t.standard OR t.emittente_fiscale_id = ANY(%s))"


# Proiezione "list" versioni — esclude html_template/css_template/markdown_template.
_VERSIONI_PROJECTION = """
    v.id,
    v.template_documento_id,
    v.versione,
    v.stato,
    v.titolo,
    v.formato_template,
    v.render_engine_id,
    re.codice_interno    AS render_engine_codice_interno,
    re.codice            AS render_engine_codice,
    re.descrizione       AS render_engine_descrizione,
    v.page_format,
    v.page_orientation,
    v.valido_dal,
    v.valido_al,
    v.versione_contesto,
    v.derivata_da_versione_id,
    v.attivo,
    v.data_insert,
    v.data_update
"""

_VERSIONI_PROJECTION_DETAIL = (
    _VERSIONI_PROJECTION
    + ",\n    v.html_template,\n    v.css_template,\n    v.markdown_template,"
    + "\n    v.margin_top_mm, v.margin_right_mm, v.margin_bottom_mm, v.margin_left_mm,"
    + "\n    v.context_schema, v.meta, v.user_insert, v.user_update"
)

_VERSIONI_FROM = """
    FROM documenti.template_documenti_versioni v
    JOIN documenti.render_engine_documento re ON re.id = v.render_engine_id
"""


# Scopo: la SORGENTE di una stampa, per tipo e chiave (id o uid): la parte del
#        filtro che vale per ogni documento suo, di testata o di riga.
# ⛔ Una sola delle due chiavi: la coppia viene da `chiave_sorgente`, e due
#    chiavi o nessuna sono un errore del chiamante, non un filtro vuoto.
def _filtro_sorgente(
    sorgente_tipo_id: int,
    sorgente_id: int | None,
    sorgente_uid: str | None,
    *,
    alias: str = "",
) -> tuple[list[str], list[Any]]:
    if (sorgente_id is None) == (sorgente_uid is None):
        raise ValueError(
            "il documento di una stampa ha UNA chiave: "
            f"sorgente_id={sorgente_id!r}, sorgente_uid={sorgente_uid!r}"
        )
    conditions = [f"{alias}sorgente_tipo_id = %s"]
    params: list[Any] = [int(sorgente_tipo_id)]
    if sorgente_id is not None:
        conditions.append(f"{alias}sorgente_id = %s")
        params.append(int(sorgente_id))
    else:
        conditions.append(f"{alias}sorgente_uid = %s::uuid")
        params.append(str(sorgente_uid))
    return conditions, params


# Scopo: Il DOCUMENTO di una stampa, in SQL: tipo, la chiave nella colonna del
#        `key_selector` del tipo (l'altra è NULL per CHECK, e non si guarda) e
#        la riga (`IS NULL` = la testata). Ritorna `(condizioni, params)`.
#        Un frammento, due usi: il progressivo e la lista delle stampe di un
#        documento devono contare lo STESSO insieme di righe.
def _filtro_documento_sorgente(
    sorgente_tipo_id: int,
    sorgente_id: int | None,
    sorgente_uid: str | None,
    sorgente_riga: int | None,
    *,
    alias: str = "",
) -> tuple[list[str], list[Any]]:
    conditions, params = _filtro_sorgente(
        sorgente_tipo_id, sorgente_id, sorgente_uid, alias=alias,
    )
    if sorgente_riga is None:
        conditions.append(f"{alias}sorgente_riga IS NULL")
    else:
        conditions.append(f"{alias}sorgente_riga = %s")
        params.append(int(sorgente_riga))
    return conditions, params


class DocumentiRepository:
    """Accesso DB read-only per template documenti e versioni."""

    # Scopo: Lista paginata template con scope emittente, search, filtri base.
    #        Ordinamento whitelisted con `id` come tiebreaker (paginazione
    #        deterministica, vedi frontend-standards REGOLA CRITICA).
    def list_templates(
        self,
        *,
        attivo: bool | None,
        tipo_documento_output_id: int | None,
        sorgente_tipo_id: int | None,
        emittente_fiscale_id: int | None,
        search: str | None,
        emittente_ids_scope: list[int] | None,
        order_by: str,
        standard: bool | None = None,
        order_dir: str,
        limit: int,
        offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        if order_by not in TEMPLATES_ORDER_COLUMNS:
            ErrorManager.raise_error(
                code="E_DOCUMENTI_VALIDATION",
                message=f"Colonna di ordinamento non valida: '{order_by}'.",
                detail=f"ammesse={sorted(TEMPLATES_ORDER_COLUMNS.keys())!r}",
            )
        # ⛔ Direzione dal BB (`sql_order_clause`), non da un confronto scritto
        #    qui: fino al 2026-09-26 `"DESC" if order_dir.lower() == "desc" else
        #    "ASC"` trasformava in ASC, in silenzio, qualunque valore estraneo.
        #    Ora `?order_dir=giu` e' un 400, e i NULL stanno dove starebbe lo
        #    zero come in ogni altra lista. La colonna e' gia' stata verificata
        #    sopra col codice di dominio, e `default` e' il `default_order` della
        #    view.
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=TEMPLATES_ORDER_COLUMNS, default="t.codice", tiebreak="t.id",
        )

        conditions: list[str] = []
        params: list[Any] = []

        if attivo is not None:
            conditions.append("t.attivo = %s")
            params.append(attivo)
        if tipo_documento_output_id is not None:
            conditions.append("t.tipo_documento_output_id = %s")
            params.append(tipo_documento_output_id)
        if sorgente_tipo_id is not None:
            conditions.append("t.sorgente_tipo_id = %s")
            params.append(sorgente_tipo_id)
        if emittente_fiscale_id is not None:
            conditions.append("t.emittente_fiscale_id = %s")
            params.append(emittente_fiscale_id)
        if standard is not None:
            # «Solo gli standard» / «solo i modelli delle aziende» (D-8).
            conditions.append("t.standard = %s")
            params.append(standard)
        if emittente_ids_scope is not None:
            # Scope operatore: lista whitelist degli emittenti autorizzati.
            # Lista vuota = nessun emittente -> i soli standard.
            conditions.append(_TEMPLATE_IN_SCOPE)
            params.append(list(emittente_ids_scope))
        # Un punto solo: la stessa condizione serve count e pagina.
        add_ricerca_full_condition(conditions, params, search, _RICERCA_TEMPLATE_DOCUMENTI, alias="t")

        where_clause = ("WHERE " + " AND ".join(conditions)) if conditions else ""

        count_sql = f"""
            SELECT COUNT(*)
            {_TEMPLATES_FROM}
            {where_clause}
        """
        data_sql = f"""
            SELECT {_TEMPLATES_PROJECTION}
            {_TEMPLATES_FROM}
            {where_clause}
            ORDER BY {ordinamento}
            LIMIT %s OFFSET %s
        """

        with connection.cursor() as cursor:
            cursor.execute(count_sql, params)
            row = cursor.fetchone()
            assert row is not None
            total = int(row[0])

            cursor.execute(data_sql, params + [safe_limit, safe_offset])
            results = rows_to_list(cursor)

        return results, total

    # Scopo: Con che cosa stampa ogni azienda (lista Modelli documento,
    #        brief-db-modelli-documento-standard §6 e §10.3 K-5): una riga per
    #        azienda attiva × (tipo di documento, sorgente) con un modello
    #        standard o suo, con l'esito della risoluzione — EMITTENTE (il suo
    #        predefinito), STANDARD (si usa lo standard), SENZA_PREDEFINITO (ha
    #        modelli suoi che stampano ma nessuno predefinito: la stampa si
    #        ferma), NON_RISOLTO (non stampa nemmeno lo standard) — e il
    #        modello che stampa. Piu' le descrizioni per la lettura a video.
    #        Ordine: azienda, documento, sorgente, con gli id come tiebreak.
    # ⭐ La regola non e' qui: e' `documenti.fn_template_esito_risoluzione`, la
    #    stessa della stampa, che la vista `vw_template_risoluzione_emittente`
    #    applica alle righe. Il BE aggiunge il PERIMETRO delle aziende (la
    #    vista non ha RLS: le aziende e i modelli non ne hanno) e le
    #    decodifiche.
    # ⚠️ Solo le aziende attive: un'azienda spenta non stampa, e il suo esito
    #    sarebbe rumore nel pannello che dice dove la stampa si ferma.
    def list_risoluzione_emittenti(
        self,
        *,
        emittente_ids_scope: list[int] | None,
        emittente_fiscale_id: int | None = None,
    ) -> list[dict[str, Any]]:
        conditions = ["ef.attivo"]
        params: list[Any] = []
        if emittente_ids_scope is not None:
            conditions.append("r.emittente_fiscale_id = ANY(%s)")
            params.append(list(emittente_ids_scope))
        if emittente_fiscale_id is not None:
            conditions.append("r.emittente_fiscale_id = %s")
            params.append(int(emittente_fiscale_id))
        sql = f"""
            SELECT r.emittente_fiscale_id,
                   ef.codice                     AS emittente_fiscale_codice,
                   s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
                   r.tipo_documento_output_id,
                   tdo.descrizione               AS tipo_documento_output_descrizione,
                   tdo.etichetta_key             AS tipo_documento_output_etichetta_key,
                   r.sorgente_tipo_id,
                   so.descrizione                AS sorgente_tipo_descrizione,
                   r.esito,
                   r.template_documento_id,
                   t.codice                      AS template_codice,
                   r.template_versione_id,
                   r.modelli_stampabili
              FROM documenti.vw_template_risoluzione_emittente r
              JOIN anagrafiche.emittenti_fiscali ef ON ef.id = r.emittente_fiscale_id
              LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON sr_ef.id = ef.soggetto_ruolo_id
              LEFT JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr_ef.soggetto_id
              JOIN documenti.tipi_documento_output tdo ON tdo.id = r.tipo_documento_output_id
              JOIN config.sorgenti so ON so.id = r.sorgente_tipo_id
              LEFT JOIN documenti.template_documenti t ON t.id = r.template_documento_id
             WHERE {" AND ".join(conditions)}
             ORDER BY s_ef.ragione_sociale_completa, r.emittente_fiscale_id,
                      tdo.descrizione, so.descrizione,
                      r.tipo_documento_output_id, r.sorgente_tipo_id
        """  # noqa: S608 — WHERE da condizioni letterali, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return rows_to_list(cursor)

    # Scopo: Dettaglio singolo template. Ritorna None se non esiste o non
    #        rispetta lo scope emittente (il service traduce in 404).
    def get_template(
        self,
        template_id: int,
        *,
        emittente_ids_scope: list[int] | None,
    ) -> dict[str, Any] | None:
        conditions = ["t.id = %s"]
        params: list[Any] = [int(template_id)]
        if emittente_ids_scope is not None:
            conditions.append(_TEMPLATE_IN_SCOPE)
            params.append(list(emittente_ids_scope))
        where_clause = " AND ".join(conditions)

        sql = f"""
            SELECT {_TEMPLATES_PROJECTION_DETAIL}
            {_TEMPLATES_FROM}
            WHERE {where_clause}
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            results = rows_to_list(cursor)
        return results[0] if results else None

    # Scopo: Lista paginata delle versioni di un template (lista
    #        configurabile `documenti.template_versioni`, 88): proiezione
    #        leggera, senza html/css/markdown. Filtri opzionali `attivo` e
    #        `stato`, ricerca sul titolo, ordinamento dalla whitelist
    #        `TEMPLATE_VERSIONI_ORDER_COLUMNS`; di partenza `versione DESC`
    #        (la piu' recente in cima, come il preset a catalogo).
    # ⭐ Fino al 2026-09-27 non era paginata («il ciclo BOZZA→PUBBLICATA→
    #    OBSOLETA ha cardinalita' contenuta»): e' una previsione sui DATI, e le
    #    previsioni sui dati non decidono la forma di una lista. Pagina e
    #    totale escono da UNA query (`fetch_paged_with_total`).
    def list_versioni(
        self,
        template_documento_id: int,
        *,
        attivo: bool | None,
        stato: str | None,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=TEMPLATE_VERSIONI_ORDER_COLUMNS,
            default="v.versione", default_desc=True, tiebreak="v.id",
        )

        conditions = ["v.template_documento_id = %s"]
        params: list[Any] = [int(template_documento_id)]
        if attivo is not None:
            conditions.append("v.attivo = %s")
            params.append(attivo)
        if stato is not None:
            conditions.append("v.stato = %s")
            params.append(stato)
        add_ricerca_full_condition(
            conditions, params, search, _RICERCA_TEMPLATE_VERSIONI, alias="v",
        )
        from_where = f"{_VERSIONI_FROM} WHERE {' AND '.join(conditions)}"

        return fetch_paged_with_total(
            f"""
            SELECT {_VERSIONI_PROJECTION},
                   COUNT(*) OVER () AS total_count
            {from_where}
            ORDER BY {ordinamento}
            LIMIT %s OFFSET %s
            """,  # ORDER BY da sql_order_clause su whitelist TEMPLATE_VERSIONI_ORDER_COLUMNS, WHERE da condizioni letterali + add_ricerca_full_condition (espressioni dichiarate nel repo), valori come parametri
            params + [safe_limit, safe_offset],
            fallback_count_sql=f"SELECT COUNT(*) {from_where}",  # stesso FROM/WHERE della pagina
            fallback_params=params,
            offset=safe_offset,
        )

    # Scopo: Dettaglio versione singola (incluso payload HTML/CSS/markdown).
    #        Filtro implicito su template_documento_id per defense-in-depth:
    #        evita che un id versione orfano di altro template venga
    #        servito tramite path di un template diverso.
    def get_versione(
        self,
        template_documento_id: int,
        versione_id: int,
    ) -> dict[str, Any] | None:
        sql = f"""
            SELECT {_VERSIONI_PROJECTION_DETAIL}
            {_VERSIONI_FROM}
            WHERE v.id = %s AND v.template_documento_id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [int(versione_id), int(template_documento_id)])
            results = rows_to_list(cursor)
        return results[0] if results else None

    # =================================================================
    # Mutazioni testata template (Tranche E)
    # =================================================================

    # Scopo: INSERT testata template col BB `execute_dynamic_insert`, whitelist
    #        TEMPLATE_CREATE_COLUMNS. Eventuali violazioni UNIQUE/CHECK/FK
    #        vengono propagate al service che le mappa via map_integrity_error.
    #        ⛔ Dal 2026-09-26 una chiave fuori whitelist e' `RuntimeError`, non
    #        piu' uno scarto silenzioso: il service valida le chiavi del payload
    #        (`validate_allowed_keys`, 400) prima di arrivare qui.
    #        ⚠️ Fino a quel giorno `meta` (dict da `optional_meta`) arrivava
    #        nudo al cursor: psycopg non adatta un dict, quindi ogni create con
    #        `meta` era un 500. Il BB lo serializza (`::jsonb`).
    def create_template(self, data: dict[str, Any]) -> int:
        riga = execute_dynamic_insert(
            "documenti.template_documenti", data,
            allowed=TEMPLATE_CREATE_COLUMNS, jsonb=_TEMPLATE_JSONB,
        )
        return int(riga["id"])

    # Scopo: UPDATE testata template sui soli campi presenti in `data` (BB
    #        `execute_dynamic_update`). Ritorna True se almeno una riga
    #        aggiornata, False se id assente (il service traduce in 404) o
    #        `data` vuoto. Le immutabili (output/sorgente/emittente) sono escluse
    #        dalla whitelist TEMPLATE_UPDATE_COLUMNS: il service le rifiuta con
    #        un 400 parlante, qui sarebbero `RuntimeError`.
    def update_template(self, template_id: int, data: dict[str, Any]) -> bool:
        return execute_dynamic_update(
            "documenti.template_documenti", int(template_id), data,
            allowed=TEMPLATE_UPDATE_COLUMNS, jsonb=_TEMPLATE_JSONB,
        )

    # =================================================================
    # Mutazioni versione template (Tranche F)
    # =================================================================

    # Scopo: «Personalizza» (brief-db-modelli-documento-standard §10.3 K-6):
    #        la funzione madre del DB crea il modello dell'emittente da uno
    #        standard e la sua bozza v1, copiata dalla versione con cui lo
    #        standard stampa OGGI (chiesta alla porta unica, D-9), con
    #        `derivata_da_versione_id`. Tutto o niente. Ritorna l'id del
    #        modello nuovo.
    #        `None` negli argomenti facoltativi = decide il DB: codice, codice
    #        interno e descrizione dello standard; predefinita se l'emittente
    #        non ha gia' un suo predefinito attivo per la coppia (D-6).
    #        Rifiuti del DB: E_DOCUMENTI_PERSONALIZZA_NON_STANDARD (il modello
    #        e' gia' di un'azienda), E_DOCUMENTI_TEMPLATE_NON_STAMPABILE (lo
    #        standard oggi non stampa); le unicita' di codice e predefinito
    #        arrivano come IntegrityError, che traduce il service.
    # ⛔ Fino al 2026-10-21 lo faceva il service in una sua transazione,
    #    scegliendo la versione con `get_ultima_versione_pubblicata` (PUBBLICATA,
    #    attiva, numero piu' alto): una terza definizione del riferimento,
    #    diversa sia da «puo' stampare» sia dalla vista dello scarto.
    def personalizza_template_standard(
        self,
        template_standard_id: int,
        *,
        emittente_fiscale_id: int,
        codice: str | None,
        codice_interno: str | None,
        descrizione: str | None,
        is_default: bool | None,
    ) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT documenti.fn_personalizza_template_standard(
                    p_template_standard_id => %s,
                    p_emittente_fiscale_id => %s,
                    p_codice               => %s,
                    p_codice_interno       => %s,
                    p_descrizione          => %s,
                    p_is_default           => %s
                )
                """,
                [
                    int(template_standard_id), int(emittente_fiscale_id),
                    codice, codice_interno, descrizione, is_default,
                ],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0])

    # Scopo: Copia una versione (qualunque stato) in una BOZZA nuova del
    #        modello `template_documento_id`, col numero successivo: il BB del
    #        DB `documenti.fn_crea_bozza_da_versione` (§10.3 K-6), sede unica
    #        dei campi che una copia riprende (corpo, motore, pagina, forma dei
    #        dati, `context_schema`, `meta`; non le date). Le sostituzioni del
    #        clone: titolo, date, attivo, meta (`None` = quello dell'origine,
    #        per le date = senza data). Ritorna l'id della bozza.
    # ⛔ Fino al 2026-10-21 l'elenco dei campi copiati stava nel BE
    #    (`dati_bozza_copiata`) e il numero lo calcolava `next_versione_num`:
    #    con «personalizza» nel DB, l'elenco sarebbe finito in due posti.
    def crea_bozza_da_versione(
        self,
        versione_origine_id: int,
        *,
        template_documento_id: int,
        titolo: str | None = None,
        valido_dal: Any = None,
        valido_al: Any = None,
        attivo: bool | None = None,
        meta: dict[str, Any] | None = None,
    ) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT documenti.fn_crea_bozza_da_versione(
                    p_versione_origine_id   => %s,
                    p_template_documento_id => %s,
                    p_titolo                => %s,
                    p_valido_dal            => %s::date,
                    p_valido_al             => %s::date,
                    p_attivo                => %s,
                    p_meta                  => %s::jsonb
                )
                """,
                [
                    int(versione_origine_id), int(template_documento_id),
                    titolo, valido_dal, valido_al, attivo,
                    json.dumps(meta) if meta is not None else None,
                ],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0])

    # Scopo: INSERT versione template (BB `execute_dynamic_insert`) sulle
    #        colonne di VERSIONE_CREATE_COLUMNS. `validita` (daterange) e'
    #        STORED generated column (PG 18) calcolata da `valido_dal`/
    #        `valido_al`. Eventuali violazioni unique/check vengono propagate
    #        al service. None scrive NULL (il clone azzera le date cosi').
    # ⭐ 2026-09-26: migrato sul BB con `letterali=` sui corpi del template
    #    (`_VERSIONE_LETTERALI`): uno spazio ai bordi di un HTML/CSS/markdown e'
    #    contenuto, e il CLONE copia il testo del sorgente cosi' com'e'.
    #    `context_schema`/`meta` in `jsonb=`: dal payload arrivano dict (fino a
    #    quel giorno andavano nudi al cursor, che non li sa adattare: 500); dal
    #    clone arriva il TESTO letto dal DB (la connessione Django rende il
    #    jsonb come stringa), che e' testo JSON e passa cosi' com'e'.
    #    ⛔ Una chiave fuori whitelist e' `RuntimeError`, non piu' uno scarto
    #    silenzioso: il service valida le chiavi del payload (400) e compone
    #    da se' `template_documento_id`/`versione`/`stato`.
    def create_versione(self, data: dict[str, Any]) -> int:
        riga = execute_dynamic_insert(
            "documenti.template_documenti_versioni", data,
            allowed=VERSIONE_CREATE_COLUMNS, jsonb=_VERSIONE_JSONB,
            letterali=_VERSIONE_LETTERALI,
        )
        return int(riga["id"])

    # Scopo: UPDATE versione sui soli campi presenti in `data` (BB
    #        `execute_dynamic_update`, stesse `jsonb`/`letterali` del create).
    #        False se `data` vuoto o id assente. Il trigger DB A1
    #        (protect_pubblicata) blocca l'update se OLD.stato='PUBBLICATA'
    #        — defense-in-depth: il service controlla lo stato, ma il DB
    #        rifiuta comunque le modifiche. Le immutabili (template, numero,
    #        stato) sono fuori da VERSIONE_UPDATE_COLUMNS: `RuntimeError`.
    def update_versione(self, versione_id: int, data: dict[str, Any]) -> bool:
        return execute_dynamic_update(
            "documenti.template_documenti_versioni", int(versione_id), data,
            allowed=VERSIONE_UPDATE_COLUMNS, jsonb=_VERSIONE_JSONB,
            letterali=_VERSIONE_LETTERALI,
        )

    # Scopo: Hard DELETE versione. Il trigger DB A2 (block_delete) rifiuta
    #        l'operazione se OLD.stato in ('PUBBLICATA','OBSOLETA') o se
    #        esiste almeno un documento_generato che la referenzia. Il
    #        service mappa l'IntegrityError -> E_DOCUMENTI_VERSIONE_DELETE_BLOCKED.
    def delete_versione(self, versione_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "DELETE FROM documenti.template_documenti_versioni WHERE id = %s",
                [int(versione_id)],
            )
            return cursor.rowcount > 0

    # Scopo: Delega alla funzione DB atomica la transizione BOZZA -> PUBBLICATA.
    #        La funzione blocca le versioni dello stesso template, auto-chiude
    #        eventuali PUBBLICATE precedenti sovrapposte e poi pubblica la BOZZA.
    #        Il vincolo EXCLUDE resta guardrail finale contro overlap residui.
    #        `versione_contesto` e' la forma dei dati che il builder del
    #        template produce (`CONTEXT_VERSION`): obbligatoria e senza default
    #        a DB, la versione si pubblica solo se dichiara di leggere quella
    #        (E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA, 20260930-21).
    def pubblica_versione(
        self,
        versione_id: int,
        *,
        valido_dal: Any,
        valido_al: Any,
        versione_contesto: int,
    ) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT versione_id
                  FROM documenti.fn_pubblica_template_documento_versione(
                    p_versione_id       => %s,
                    p_valido_dal        => %s,
                    p_versione_contesto => %s,
                    p_valido_al         => %s
                  )
                """,
                [int(versione_id), valido_dal, int(versione_contesto), valido_al],
            )
            return cursor.fetchone() is not None

    # Scopo: Il patto fra una versione di template e la forma dei dati, chiesto
    #        al DB PRIMA del render: `documenti.fn_guard_versione_contesto`
    #        solleva se la versione non legge `versione_contesto` (la forma che
    #        il builder produce). E' la stessa funzione che il trigger
    #        sull'INSERT di `documenti_generati` chiama sul contesto congelato:
    #        chiederla prima evita un PDF generato e poi rifiutato. La regola non
    #        si ricopia in Python (confronto sul `versione_contesto` letto): una
    #        funzione, tre chiamanti.
    def guard_versione_contesto(
        self, template_versione_id: int, versione_contesto: int,
    ) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT documenti.fn_guard_versione_contesto(%s, %s)",
                [int(template_versione_id), int(versione_contesto)],
            )

    # =================================================================
    # Asset documentali (Tranche G)
    # =================================================================

    # Scopo: Lista paginata asset con scope emittente e filtri base.
    #        Ordinamento whitelisted con `id` come tiebreaker.
    def list_asset(
        self,
        *,
        attivo: bool | None,
        asset_tipo_id: int | None,
        emittente_fiscale_id: int | None,
        search: str | None,
        emittente_ids_scope: list[int] | None,
        utilizzabili: bool | None = None,
        order_by: str,
        order_dir: str,
        limit: int,
        offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        if order_by not in ASSET_ORDER_COLUMNS:
            ErrorManager.raise_error(
                code="E_DOCUMENTI_VALIDATION",
                message=f"Colonna di ordinamento non valida: '{order_by}'.",
                detail=f"ammesse={sorted(ASSET_ORDER_COLUMNS.keys())!r}",
            )
        # ⛔ Direzione dal BB, come `list_templates` (2026-09-26): prima un
        #    valore estraneo diventava ASC in silenzio.
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=ASSET_ORDER_COLUMNS, default="a.codice", tiebreak="a.id",
        )

        conditions: list[str] = []
        params: list[Any] = []

        if attivo is not None:
            conditions.append("a.attivo = %s")
            params.append(attivo)
        # Filtro (lo sceglie il client, assente = nessun filtro): True = solo
        # gli asset che il render accetta oggi, False = solo quelli che rifiuta.
        if utilizzabili is not None:
            conditions.append(
                _ASSET_UTILIZZABILE_OGGI if utilizzabili
                else f"NOT {_ASSET_UTILIZZABILE_OGGI}"
            )
        if asset_tipo_id is not None:
            conditions.append("a.asset_tipo_id = %s")
            params.append(asset_tipo_id)
        if emittente_fiscale_id is not None:
            conditions.append("a.emittente_fiscale_id = %s")
            params.append(emittente_fiscale_id)
        if emittente_ids_scope is not None:
            conditions.append("a.emittente_fiscale_id = ANY(%s)")
            params.append(list(emittente_ids_scope))
        # Un punto solo: la stessa condizione serve count e pagina.
        add_ricerca_full_condition(conditions, params, search, _RICERCA_TEMPLATE_ASSET, alias="a")

        where_clause = ("WHERE " + " AND ".join(conditions)) if conditions else ""

        count_sql = f"""
            SELECT COUNT(*)
            {_ASSET_FROM}
            {where_clause}
        """
        data_sql = f"""
            SELECT {_ASSET_PROJECTION}
            {_ASSET_FROM}
            {where_clause}
            ORDER BY {ordinamento}
            LIMIT %s OFFSET %s
        """

        with connection.cursor() as cursor:
            cursor.execute(count_sql, params)
            row = cursor.fetchone()
            assert row is not None
            total = int(row[0])

            cursor.execute(data_sql, params + [safe_limit, safe_offset])
            results = rows_to_list(cursor)

        return results, total

    # Scopo: L'asset che un template richiama nel render con
    #        `asset:<codice_interno>` (brief-be-documenti-risorse-esterne-render-pdf).
    #        La chiave e' `(emittente del template, codice_interno)`, la stessa
    #        del vincolo `uq_template_asset_emittente_codice_interno`: al piu'
    #        una riga, e il `codice_interno` non si modifica (lock automatico),
    #        quindi un asset rinominato non rompe i template che lo citano.
    #        `solo_validi`: generazione e anteprima vedono solo gli asset
    #        attivi e validi oggi; la ristampa fedele passa False, perche'
    #        l'asset e' immutabile e non si cancella, e quello di allora resta
    #        quello giusto anche se oggi e' scaduto (decisione Tid 2026-10-01).
    #        «Utilizzabile oggi» e' `_ASSET_UTILIZZABILE_OGGI`, la vista del DB,
    #        la stessa condizione del filtro `utilizzabili` della lista.
    def get_asset_per_render(
        self,
        emittente_fiscale_id: int,
        codice_interno: str,
        *,
        solo_validi: bool,
    ) -> dict[str, Any] | None:
        conditions = ["a.emittente_fiscale_id = %s", "a.codice_interno = %s"]
        if solo_validi:
            conditions.append(_ASSET_UTILIZZABILE_OGGI)
        sql = f"""
            SELECT a.id, a.storage_key, a.mime_type, a.sha256
            FROM documenti.template_asset a
            WHERE {" AND ".join(conditions)}
        """  # noqa: S608 — WHERE da condizioni letterali, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, [int(emittente_fiscale_id), codice_interno])
            results = rows_to_list(cursor)
        return results[0] if results else None

    # Scopo: Dettaglio asset. Ritorna None se inesistente o fuori scope
    #        (il service traduce in 404 unificato).
    def get_asset(
        self,
        asset_id: int,
        *,
        emittente_ids_scope: list[int] | None,
    ) -> dict[str, Any] | None:
        conditions = ["a.id = %s"]
        params: list[Any] = [int(asset_id)]
        if emittente_ids_scope is not None:
            conditions.append("a.emittente_fiscale_id = ANY(%s)")
            params.append(list(emittente_ids_scope))
        where_clause = " AND ".join(conditions)

        sql = f"""
            SELECT {_ASSET_PROJECTION_DETAIL}
            {_ASSET_FROM}
            WHERE {where_clause}
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            results = rows_to_list(cursor)
        return results[0] if results else None

    # Scopo: INSERT asset col BB `execute_dynamic_insert`, whitelist
    #        ASSET_CREATE_COLUMNS. `validita` (daterange) e' STORED generated
    #        column (PG 18) calcolata da `valido_dal`/`valido_al`. Il vincolo
    #        unique (emittente_fiscale_id, sha256) garantisce dedup natural:
    #        re-upload dello stesso file -> IntegrityError mappato.
    #        ⚠️ Lo strip del BB tocca anche `sha256`/`storage_key`/`file_name`:
    #        li calcola il service (digest esadecimale, chiave composta, nome
    #        gia' ripulito da `_sanitize_file_name`), nessuno ha spazi ai bordi.
    #        `meta` come in `create_template` (prima del 2026-09-26: 500).
    def create_asset(self, data: dict[str, Any]) -> int:
        riga = execute_dynamic_insert(
            "documenti.template_asset", data,
            allowed=ASSET_CREATE_COLUMNS, jsonb=_ASSET_JSONB,
        )
        return int(riga["id"])

    # Scopo: Il tipo di una risorsa per id: `{id, codice_interno, formati}`,
    #        coi formati che ammette (BB `sql_formati_ammessi`, lista
    #        `[{mime_type, estensione, etichetta_key}]`). Il service ne prende
    #        l'estensione del file; il formato lo giudica il DB alla nascita
    #        della risorsa (`E_DOCUMENTI_FORMATO_NON_AMMESSO`).
    #        ⚠️ Niente `attivo` dal 2026-11-16 (giro 2 di
    #        brief-db-revisione-documenti, D16): un tipo c'e' o non c'e'.
    # Risultato: dict, o None se l'id non esiste.
    def get_tipo_asset(self, asset_tipo_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                SELECT t.id, t.codice_interno,
                       {sql_formati_ammessi("documenti.tipi_asset_documento")} AS formati
                  FROM documenti.tipi_asset_documento t
                 WHERE t.id = %s
                """,  # noqa: S608 — frammento costante del BB sql_formati_ammessi, valori come parametri
                [int(asset_tipo_id)],
            )
            return row_to_dict(cursor)

    # Scopo: UPDATE asset sui soli campi metadati editabili (no file).
    #        Il trigger DB A4 (protect_file) blocca comunque qualsiasi
    #        UPDATE su storage_key/sha256/file_size/mime/file_name come
    #        guardrail finale: ASSET_UPDATE_COLUMNS le esclude per design, e dal
    #        2026-09-26 passarle qui e' `RuntimeError` (BB), non uno scarto
    #        silenzioso: il service le rifiuta prima con un 400.
    def update_asset_metadati(
        self, asset_id: int, data: dict[str, Any]
    ) -> bool:
        return execute_dynamic_update(
            "documenti.template_asset", int(asset_id), data,
            allowed=ASSET_UPDATE_COLUMNS, jsonb=_ASSET_JSONB,
        )

    # =================================================================
    # Resolve template + versione per render (Tranche I)
    # =================================================================

    # Scopo: Il modello e la versione con cui si stampa un documento della
    #        sorgente per l'emittente del documento, chiesti alla porta unica
    #        del DB: `documenti.fn_risolvi_template_applicabile`
    #        (brief-db-modelli-documento-standard §10.3 K-2). Senza
    #        `template_documento_id` il DB lo SCEGLIE coi due livelli (strada B,
    #        §4.1 Q-2): il predefinito dell'emittente se ha modelli suoi che
    #        possono stampare, se no il predefinito standard. Con
    #        `template_documento_id` il DB lo VERIFICA: adatto al documento
    #        (sorgente, tipo, emittente oppure standard) e stampabile oggi.
    #        Ritorna `{template_documento_id, livello, template_versione_id}`,
    #        livello `EMITTENTE` | `STANDARD` | `INDICATO`; ogni rifiuto lo
    #        solleva la funzione, col suo codice (SENZA_PREDEFINITO,
    #        NON_RISOLTO, AMBIGUO, NON_COERENTE, NON_STAMPABILE).
    # ⭐ Modello E versione: «puo' stampare» e' scritto una volta sola, nella
    #    vista `vw_template_versioni_stampabili` che la funzione legge.
    #    Ricercare la versione qui con filtri nostri ne farebbe una seconda
    #    copia, ed e' successo: fino al 2026-10-21 il modello indicato passava
    #    da `get_versione_pubblicata_attiva`, che non guardava se il modello
    #    era attivo (un modello spento indicato a mano stampava ancora) e
    #    usava il giorno del BE invece di `script.fn_data_operativa()`.
    # ⛔ La regola non si ricopia qui: fino al 2026-10-19 il BE la scriveva da
    #    se' (`ORDER BY t.id LIMIT 1`, cioe' l'id piu' basso quando il tipo
    #    mancava) e con una seconda query (`count_templates_attivi_no_default`)
    #    ne ricopiava i filtri per scegliere il messaggio.
    #    Il perimetro non si rifa': l'emittente e' quello del documento, che il
    #    chiamante ha gia' verificato nella whitelist, e il modello indicato lo
    #    legge il chiamante dentro lo scope prima di chiederlo qui.
    def risolvi_template_applicabile(
        self,
        *,
        sorgente_tipo_id: int,
        emittente_fiscale_id: int,
        tipo_documento_output_id: int | None,
        template_documento_id: int | None = None,
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT template_documento_id, livello, template_versione_id
                  FROM documenti.fn_risolvi_template_applicabile(%s, %s, %s, %s)
                """,
                [
                    int(sorgente_tipo_id),
                    int(emittente_fiscale_id),
                    int(tipo_documento_output_id) if tipo_documento_output_id is not None else None,
                    int(template_documento_id) if template_documento_id is not None else None,
                ],
            )
            results = rows_to_list(cursor)
        # La funzione restituisce una riga o solleva: zero righe e' il patto del
        # DB rotto. RuntimeError e non `assert`: il patto lo tiene il DB, non
        # questo file, e il controllo resta acceso anche con `python -O`.
        if not results:
            raise RuntimeError("fn_risolvi_template_applicabile senza riga e senza errore")
        return results[0]

    # Scopo: La chiave da scrivere per un documento citato da una stampa: da
    #        tipo e una chiave QUALSIASI del documento (id o uid, in testo) la
    #        coppia `(sorgente_id, sorgente_uid)`, con la sola colonna del
    #        `key_selector` del tipo valorizzata. Wrapper di
    #        `script.fn_sorgente_chiave`, il BB DB che scrive la provenienza:
    #        quale colonna tocca a un tipo lo sa il catalogo, non questo file.
    # ⛔ Solleva (dal DB) su un documento che non esiste o non si vede
    #    (`E_SORG_NOT_FOUND`, INVOKER), su un tipo spento (`E_SORG_CONF`), su una
    #    chiave malformata (`E_SORG_FORMATO`).
    def chiave_sorgente(
        self, *, sorgente_tipo_id: int, chiave: str,
    ) -> tuple[int | None, str | None]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT sorgente_id, sorgente_uid::text"
                "  FROM script.fn_sorgente_chiave(%s, %s::text)",
                [int(sorgente_tipo_id), str(chiave)],
            )
            row = cursor.fetchone()
        # ROWS 1: la funzione solleva, non torna vuota. Zero righe e' il patto
        # del DB rotto: RuntimeError e non `assert`, come
        # `risolvi_template_applicabile` — il controllo resta acceso con `python -O`.
        if row is None:
            raise RuntimeError("fn_sorgente_chiave senza riga e senza errore")
        return (None if row[0] is None else int(row[0])), row[1]

    # Scopo: La versione del documento da stampare, da `documenti.fn_versione_
    #        sorgente`: per una fattura cresce a ogni correzione aperta o chiusa
    #        e a ogni recupero del numero, per gli altri documenti vale 0. Si
    #        riscrive com'e' in `versione_sorgente`, senza interpretarla: al
    #        salvataggio il DB la rilegge e, se e' cambiata, rifiuta la stampa
    #        (`E_DOCUMENTI_SORGENTE_CAMBIATA`).
    # ⛔ Va letta PRIMA del documento: dopo, un cambio avvenuto durante le
    #    letture passerebbe per gia' visto.
    def versione_sorgente(self, *, sorgente_tipo_id: int, sorgente_id: int) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT documenti.fn_versione_sorgente(%s, %s)",
                [int(sorgente_tipo_id), int(sorgente_id)],
            )
            return int(fetchone_scalar(cursor))

    # Scopo: Calcola il prossimo progressivo per (tipo, chiave del documento,
    #        riga) — la chiave della stampa del giro D.1, una per documento
    #        (`uq_documenti_generati_sorgente_progressivo`, `NULLS NOT
    #        DISTINCT`). Race window protetta dall'unique: se due chiamate
    #        concorrenti calcolano lo stesso N, l'INSERT del secondo solleva
    #        IntegrityError che il service mappa.
    def next_progressivo_sorgente(
        self,
        *,
        sorgente_tipo_id: int,
        sorgente_id: int | None,
        sorgente_uid: str | None,
        sorgente_riga: int | None,
    ) -> int:
        conditions, params = _filtro_documento_sorgente(
            sorgente_tipo_id, sorgente_id, sorgente_uid, sorgente_riga,
        )
        sql = (
            "SELECT COALESCE(MAX(progressivo_sorgente), 0) + 1"  # noqa: S608 — frammenti costanti del modulo, valori come parametri
            "  FROM documenti.documenti_generati"
            f" WHERE {' AND '.join(conditions)}"
        )
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            row = cursor.fetchone()
            assert row is not None
            return int(row[0])

    # Scopo: INSERT documento generato col BB `execute_dynamic_insert`,
    #        whitelist DOCUMENTO_GENERATO_CREATE_COLUMNS. Ritorna (id, uid). I
    #        trigger DB calcolano `tx_id` (Decisione 76), audit, validita e
    #        coerenza testata; il CHECK A coerenza blocca incongruenze
    #        (output/template/versione/sorgente_tipo/emittente).
    #        ⛔ Dal 2026-09-26 una chiave fuori whitelist e' `RuntimeError`: i
    #        dict li compone l'orchestratore (`document_generation_service`),
    #        mai dal payload del client.
    #        ⚠️ Lo strip del BB tocca anche gli hash (`context_hash`,
    #        `template_hash`, `pdf_hash`): digest esadecimali calcolati dal
    #        service, senza spazi ai bordi — lo strip non li cambia.
    def create_documento_generato(
        self, data: dict[str, Any]
    ) -> tuple[int, str]:
        riga = execute_dynamic_insert(
            "documenti.documenti_generati", data,
            allowed=DOCUMENTO_GENERATO_CREATE_COLUMNS,
            jsonb=_DOCUMENTO_GENERATO_JSONB,
            returning="id, uid",
        )
        return int(riga["id"]), str(riga["uid"])

    # Scopo: INSERT file persistito collegato al documento generato (BB
    #        `execute_dynamic_insert`). Ritorna l'id riga. Vincoli rilevanti
    #        DDL: `is_principale` partial-unique per documento (un solo
    #        principale per doc), unique `(documento_generato_id, file_tipo_id,
    #        ordinamento)`.
    def create_documento_generato_file(self, data: dict[str, Any]) -> int:
        riga = execute_dynamic_insert(
            "documenti.documenti_generati_file", data,
            allowed=DOCUMENTO_GENERATO_FILE_CREATE_COLUMNS,
            jsonb=_DOCUMENTO_GENERATO_FILE_JSONB,
        )
        return int(riga["id"])

    # Scopo: INSERT evento timeline append-only (BB `execute_dynamic_insert`).
    #        Decisione 76: NO `tx_id` esplicito (la popola l'automation regola
    #        4) — fuori da EVENTO_DOCUMENTO_CREATE_COLUMNS, quindi passarla qui
    #        e' `RuntimeError` (fino al 2026-09-26 veniva scartata in silenzio).
    #        Il caller passa `evento_tipo` ∈ {GENERATO, SCARICATO, ...} (set
    #        chiuso dal CHECK DB). I guard DB A5/A6 bloccano UPDATE/DELETE
    #        successivi.
    def emit_evento_documento(self, data: dict[str, Any]) -> int:
        riga = execute_dynamic_insert(
            "documenti.documenti_generati_eventi", data,
            allowed=EVENTO_DOCUMENTO_CREATE_COLUMNS,
            jsonb=_EVENTO_DOCUMENTO_JSONB,
        )
        return int(riga["id"])

    # Scopo: Lookup tipo file per codice_interno (es. 'PDF_FINALE'). Match
    #        sulla colonna IMMUTABILE codice_interno (non `codice`, che e'
    #        l'etichetta a video mutabile). Usato dall'orchestratore per
    #        ottenere l'`id` da passare a
    #        `create_documento_generato_file.file_tipo_id` senza hardcodare ID
    #        numerici (memoria feedback_no_hardcoded_ids).
    #        Restituisce `{id, codice, formati}`: i formati che il tipo
    #        ammette (BB `sql_formati_ammessi`), che il servizio della stampa
    #        controlla sugli allegati prima del render.
    #        ⚠️ Niente `attivo` dal 2026-11-16 (giro 2 di
    #        brief-db-revisione-documenti, D16): un tipo c'e' o non c'e'.
    def get_tipo_file_documento_by_codice(
        self, codice: str
    ) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                SELECT t.id, t.codice,
                       {sql_formati_ammessi("documenti.tipi_file_documento")} AS formati
                  FROM documenti.tipi_file_documento t
                 WHERE t.codice_interno = %s
                """,  # noqa: S608 — frammento costante del BB sql_formati_ammessi, valori come parametri
                [codice],
            )
            return row_to_dict(cursor)

    # =================================================================
    # Lista documenti generati per sorgente (Tranche K). Il lookup della
    # sorgente per codice sta in `apps.config.db.sorgenti_repository`.
    # =================================================================

    # Scopo: Lista paginata documenti generati per una sorgente specifica
    #        (lista configurabile `documenti.documenti_sorgente`, 84).
    #        Filtra sul documento (tipo + la chiave del suo `key_selector`,
    #        `_filtro_documento_sorgente`) e sulla riga (NULL = testata). Scope emittente whitelist via `ANY(%s)`.
    #        Ordinamento dalla whitelist `DOCUMENTI_SORGENTE_ORDER_COLUMNS`;
    #        di partenza `generato_at DESC, id DESC` (timeline naturale per
    #        l'utente: piu' recenti in alto), tiebreaker `id` nello stesso
    #        verso per una paginazione deterministica.
    # ⭐ Dal 2026-09-27 pagina e totale escono da UNA query (`COUNT(*) OVER ()`
    #    via `fetch_paged_with_total`): prima erano due, con due copie dello
    #    stesso WHERE. Il ripiego del conteggio scatta solo sulla pagina oltre
    #    l'ultima, con lo stesso FROM/WHERE della pagina.
    def list_documenti_per_sorgente(
        self,
        *,
        sorgente_tipo_id: int,
        sorgente_id: int | None,
        sorgente_uid: str | None,
        sorgente_riga: int | None,
        emittente_ids_scope: list[int] | None,
        limit: int,
        offset: int,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        # ⚠️ Il default e' la colonna DATA e ripiega DESC anche lui: una
        #    lista che si apre senza ordinamento deve mostrare l'ultimo
        #    documento emesso, come faceva la query scritta a mano.
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=DOCUMENTI_SORGENTE_ORDER_COLUMNS,
            default="d.generato_at", default_desc=True, tiebreak="d.id",
        )

        conditions, params = _filtro_documento_sorgente(
            sorgente_tipo_id, sorgente_id, sorgente_uid, sorgente_riga, alias="d.",
        )
        if emittente_ids_scope is not None:
            conditions.append("d.emittente_fiscale_id = ANY(%s)")
            params.append(list(emittente_ids_scope))
        # Un punto solo: la stessa condizione serve pagina e ripiego del conto.
        add_ricerca_full_condition(
            conditions, params, search, _RICERCA_DOCUMENTI_SORGENTE, alias="d",
        )
        from_where = (
            "FROM documenti.documenti_generati d "
            f"WHERE {' AND '.join(conditions)}"
        )

        # ⭐ La capability «Invia per email» (D-31, lotto H di
        #    brief-db-email-documenti-stampati): `invia_email_blocco_reason` e
        #    `_key` dalla superficie del DB `documenti.vw_documenti_generati_
        #    azioni`, che chiama `script.fn_check_invia_email_documento` per
        #    riga. ⚠️ Si innesta SOPRA la pagina (BB `sql_lateral_primo_motivo`,
        #    «costo»): sotto la `COUNT(*) OVER ()` girerebbe per ogni riga
        #    filtrata, non per le sole mostrate. L'ordine della pagina lo porta
        #    `_pos`, che si toglie dalle righe.
        # ⭐ `superata` (K-16 di brief-db-fattura-numerata-non-inviata): la
        #    stampa porta un dato che il documento non ha piu'. La regola e'
        #    del DB (`documenti.fn_documento_generato_superato`), innestata
        #    sopra la pagina come la capability, per lo stesso costo.
        # ⛔ Il permesso `invia_email` non e' un motivo: nasconde l'azione
        #    (lo decide la UI dal profilo), qui non entra.
        righe, totale = fetch_paged_with_total(
            f"""
            SELECT p.*,
                   documenti.fn_documento_generato_superato(p.id) AS superata,
                   az.invia_email_blocco_reason,
                   az.invia_email_blocco_reason_key
              FROM (
            SELECT
                ROW_NUMBER() OVER (ORDER BY {ordinamento}) AS _pos,
                d.id,
                d.uid::text AS uid,
                d.tipo_documento_output_id,
                d.template_documento_id,
                d.template_versione_id,
                d.sorgente_tipo_id,
                d.sorgente_id,
                d.sorgente_uid::text AS sorgente_uid,
                d.sorgente_riga,
                d.progressivo_sorgente,
                d.stato,
                d.titolo,
                d.nome_file,
                d.pdf_hash,
                d.generato_da_user_id,
                d.generato_at,
                d.emittente_fiscale_id,
                -- Il file originale esiste? La persistenza dei file e' iniziata
                -- il 2026-07-21: i documenti anteriori NON hanno il file, e per
                -- loro «Scarica originale» risponderebbe 404. Il flag permette
                -- alla UI di disabilitare l'azione CON LA RAGIONE invece di
                -- lasciarla fallire (brief ristampa-fedele §5.2.2), e di
                -- proporre al suo posto la ristampa fedele, che per quei
                -- documenti e' l'unico percorso possibile. E' anche la colonna
                -- «Originale» della lista (campo_sorgente `has_file_principale`).
                EXISTS (
                    SELECT 1
                      FROM documenti.documenti_generati_file f
                     WHERE f.documento_generato_id = d.id
                       AND f.is_principale = true
                ) AS has_file_principale,
                COUNT(*) OVER () AS total_count
            {from_where}
            ORDER BY {ordinamento}
            LIMIT %s OFFSET %s
                   ) p
              LEFT JOIN documenti.vw_documenti_generati_azioni az
                ON az.documento_generato_id = p.id
             ORDER BY p._pos
            """,  # noqa: S608 — ORDER BY da sql_order_clause su whitelist DOCUMENTI_SORGENTE_ORDER_COLUMNS, WHERE da condizioni letterali + add_ricerca_full_condition (espressioni dichiarate nel repo), valori come parametri
            params + [safe_limit, safe_offset],
            fallback_count_sql=f"SELECT COUNT(*) {from_where}",  # stesso FROM/WHERE della pagina
            fallback_params=params,
            offset=safe_offset,
        )
        for riga in righe:
            riga.pop("_pos", None)
        return righe, totale

    # Scopo: Dettaglio documento generato per id, con scope emittente.
    #        Ritorna None se inesistente o fuori scope (il service traduce
    #        in 404 unificato, no leak). Proiezione completa per audit.
    # ⛔ La SORGENTE (tipo e chiave) e' obbligatoria, qui e nello snapshot
    #    (2026-12-25, S-4 di brief-be-fe-db-verifica-sicurezza-2026-12): il
    #    permesso della rotta e' quello della sorgente nel path, e col solo id
    #    chi legge un preventivo scaricava il PDF di una fattura che gli e'
    #    bloccata. Il documento di un'altra sorgente e' un 404 come gli altri.
    def get_documento_generato(
        self,
        documento_id: int,
        *,
        sorgente_tipo_id: int,
        sorgente_id: int | None,
        sorgente_uid: str | None,
        emittente_ids_scope: list[int] | None,
    ) -> dict[str, Any] | None:
        conditions, params = _filtro_sorgente(
            sorgente_tipo_id, sorgente_id, sorgente_uid, alias="d.",
        )
        conditions.append("d.id = %s")
        params.append(int(documento_id))
        if emittente_ids_scope is not None:
            conditions.append("d.emittente_fiscale_id = ANY(%s)")
            params.append(list(emittente_ids_scope))
        where_clause = " AND ".join(conditions)

        sql = f"""
            SELECT
                d.id,
                d.uid::text AS uid,
                d.tipo_documento_output_id,
                d.template_documento_id,
                d.template_versione_id,
                d.sorgente_tipo_id,
                d.sorgente_id,
                d.sorgente_uid::text AS sorgente_uid,
                d.sorgente_riga,
                d.progressivo_sorgente,
                d.stato,
                d.titolo,
                d.nome_file,
                d.context_hash,
                d.template_hash,
                d.pdf_hash,
                d.generato_da_user_id,
                d.generato_at,
                d.emittente_fiscale_id,
                d.meta
              FROM documenti.documenti_generati d
             WHERE {where_clause}
        """  # noqa: S608
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            results = rows_to_list(cursor)
        return results[0] if results else None

    # Scopo: Snapshot CONGELATO di un documento generato: la testata + il
    #        `context_json` con cui fu stampato. Separato da
    #        `get_documento_generato` perche' il context puo' essere grande e
    #        serve SOLO alla ristampa fedele — le altre letture (download,
    #        liste, allegati) non devono pagarlo.
    #        ⚠️ E' la lettura portante della ristampa fedele: il contesto si
    #        LEGGE, non si ricostruisce (un contesto ricostruito e' un
    #        documento nuovo travestito da vecchio). Immutabilita' garantita a
    #        DB da `trgfn_documenti_generati_protect_snapshot`.
    def get_documento_generato_snapshot(
        self,
        documento_id: int,
        *,
        sorgente_tipo_id: int,
        sorgente_id: int | None,
        sorgente_uid: str | None,
        emittente_ids_scope: list[int] | None,
    ) -> dict[str, Any] | None:
        conditions, params = _filtro_sorgente(
            sorgente_tipo_id, sorgente_id, sorgente_uid, alias="d.",
        )
        conditions.append("d.id = %s")
        params.append(int(documento_id))
        if emittente_ids_scope is not None:
            conditions.append("d.emittente_fiscale_id = ANY(%s)")
            params.append(list(emittente_ids_scope))
        where_clause = " AND ".join(conditions)

        sql = f"""
            SELECT
                d.id,
                d.uid::text AS uid,
                d.template_documento_id,
                d.template_versione_id,
                d.sorgente_tipo_id,
                d.sorgente_id,
                d.sorgente_uid::text AS sorgente_uid,
                d.sorgente_riga,
                d.stato,
                d.titolo,
                d.nome_file,
                d.context_json,
                d.context_hash,
                d.template_hash,
                d.pdf_hash,
                d.generato_at,
                d.emittente_fiscale_id
              FROM documenti.documenti_generati d
             WHERE {where_clause}
        """  # noqa: S608
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            results = rows_to_list(cursor)
        # ⭐ `context_json` arriva decodificato dal lettore comune: fino al
        #    2026-10-28 arrivava testo, e la ristampa fedele rifiutava OGNI
        #    documento («senza contesto congelato»). I test del service lo
        #    passavano gia' decodificato, e non lo vedevano.
        return results[0] if results else None

    # Scopo: Versione template per id SENZA filtri di stato ne' di template.
    #        E' la lettura della ristampa fedele: la versione pinnata sul
    #        documento va caricata **anche se OBSOLETA o non piu' attiva** —
    #        e' esattamente quella con cui il documento nacque. La stampa
    #        nuova invece legge la versione che le dice la porta unica
    #        (`risolvi_template_applicabile`), e `get_versione` la lega al
    #        suo modello: tutte e due non servono qui.
    #        Nessun rischio di leak: l'id arriva da una riga di
    #        `documenti_generati` gia' passata per lo scope emittente.
    def get_versione_by_id(self, versione_id: int) -> dict[str, Any] | None:
        sql = f"""
            SELECT {_VERSIONI_PROJECTION_DETAIL}
            {_VERSIONI_FROM}
            WHERE v.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [int(versione_id)])
            results = rows_to_list(cursor)
        return results[0] if results else None

    # Scopo: Recupera la riga `documenti_generati_file` principale del
    #        documento (`is_principale=true`, partial-unique per design v1
    #        garantisce al massimo 1 risultato). Ritorna metadati necessari
    #        al download: storage_key + mime_type + file_name + file_size.
    def get_documento_generato_file_principale(
        self, documento_generato_id: int,
    ) -> dict[str, Any] | None:
        sql = """
            SELECT
                f.id,
                f.documento_generato_id,
                f.file_tipo_id,
                f.mime_type,
                f.file_name,
                f.file_size_bytes,
                f.storage_key,
                f.sha256,
                f.is_principale
              FROM documenti.documenti_generati_file f
             WHERE f.documento_generato_id = %s
               AND f.is_principale = true
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [int(documento_generato_id)])
            results = rows_to_list(cursor)
        return results[0] if results else None

    # Scopo: Prossimo `ordinamento` globale per i file di un documento.
    #        Usato per accodare allegati (file secondari) dopo il principale:
    #        principale = 1, primo allegato = 2, ecc. Calcolo MAX+1 su tutti
    #        i file del documento (non per file_tipo) per ordering leggibile.
    def get_next_file_ordinamento(self, documento_generato_id: int) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT COALESCE(MAX(ordinamento), 0) + 1
                  FROM documenti.documenti_generati_file
                 WHERE documento_generato_id = %s
                """,
                [int(documento_generato_id)],
            )
            row = cursor.fetchone()
            assert row is not None
            return int(row[0])

    # Scopo: Lista di tutti i file di un documento generato (principale +
    #        allegati), ordinata per `ordinamento`. Usata dalla UI per
    #        elencare gli allegati e offrirne il download per id.
    def list_documento_generato_files(
        self, documento_generato_id: int,
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT
                f.id,
                f.documento_generato_id,
                f.file_tipo_id,
                tf.codice          AS file_tipo_codice,
                f.mime_type,
                f.file_name,
                f.file_size_bytes,
                f.storage_key,
                f.sha256,
                f.ordinamento,
                f.is_principale
              FROM documenti.documenti_generati_file f
              JOIN documenti.tipi_file_documento tf ON tf.id = f.file_tipo_id
             WHERE f.documento_generato_id = %s
             ORDER BY f.ordinamento ASC, f.id ASC
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [int(documento_generato_id)])
            return rows_to_list(cursor)

    # Scopo: Recupera una singola riga file (principale o allegato) per id,
    #        nel contesto di un documento. Ritorna metadati per il download.
    #        Filtra anche su `documento_generato_id` (defense-in-depth: il
    #        caller verifica lo scope sul documento, qui evitiamo cross-doc).
    def get_documento_generato_file(
        self, documento_generato_id: int, file_id: int,
    ) -> dict[str, Any] | None:
        sql = """
            SELECT
                f.id,
                f.documento_generato_id,
                f.file_tipo_id,
                f.mime_type,
                f.file_name,
                f.file_size_bytes,
                f.storage_key,
                f.sha256,
                f.is_principale
              FROM documenti.documenti_generati_file f
             WHERE f.documento_generato_id = %s
               AND f.id = %s
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [int(documento_generato_id), int(file_id)])
            results = rows_to_list(cursor)
        return results[0] if results else None
