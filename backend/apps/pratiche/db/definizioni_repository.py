# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Accesso in LETTURA alle edizioni di workflow versionate
#        (pratiche.workflow_definizioni) + drift (vw_definizioni_drift),
#        per la UI admin (Fase 2 Slice 1a). Letture gia' sbloccate a DB
#        (GRANT SELECT). Le azioni write (fork/nuova-versione/pubblica)
#        arrivano in lockstep con la conversione SECURITY DEFINER delle fn
#        DB — vedi brief-db-accesso-be-definizioni-workflow.md §P1.
# ------------------------------------------------------------
from __future__ import annotations

from collections.abc import Mapping
from typing import Any, NamedTuple

from django.db import connection

from apps.core.api.constants import MAX_LIMIT
from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    limiti_pagina,
    lista_paginata,
    rows_to_list,
    sql_order_clause,
)
from apps.core.db.sql_write_helpers import execute_dynamic_insert, sql_set_clause

# Campi "core" di uno step editabili in Slice 2 anello 3 — UNICA fonte di verità
# condivisa da repository (build SQL) e service (clean payload), così i due layer
# non possono divergere. Gli enum/default vivono nei CHECK/DEFAULT DB, non qui.
STEP_CORE_FIELDS: tuple[str, ...] = (
    "codice", "descrizione", "sequenza", "obbligatorio",
    "direzione", "modalita_esito", "esito_default",
)

# Colonne dell'INSERT di uno step: i campi core + le due chiavi imposte dal BE.
_STEP_INSERT_COLUMNS: tuple[str, ...] = (
    "definizione_id", "tipo_prestazione_id", *STEP_CORE_FIELDS,
)


# Whitelist ORDER BY della lista `pratiche.definizioni_workflow` (107): chiavi =
# `campo_sorgente` del catalogo, valori = colonne della subquery `d` (la SELECT
# condivisa col dettaglio, `_DEFINIZIONE_SELECT`).
DEFINIZIONI_ORDER_COLUMNS: dict[str, str] = {
    "tipo_prestazione_descrizione": "d.tipo_prestazione_descrizione",
    "emittente_display": "d.emittente_display",
    "versione": "d.versione",
    "stato": "d.stato",
    "versioni_indietro": "d.versioni_indietro",
}

# L'ordinamento di partenza (lo stesso del preset 107): per tipo, il preset di
# sistema prima delle edizioni d'emittente, la versione piu' recente in cima.
_DEFINIZIONI_ORDINE_DEFAULT = (
    "d.tipo_prestazione_descrizione ASC, d.emittente_fiscale_id ASC NULLS FIRST, d.versione DESC"
)

# Cosa si PUO' cercare (cosa si cerca lo dice il catalogo): nomi di uscita.
_RICERCA_DEFINIZIONI = RicercaFull(
    "pratiche.definizioni_workflow",
    {"tipo_prestazione_descrizione": "tp.descrizione", "descrizione": "wd.descrizione"},
)


# --- I figli di un'edizione: la riga UNA volta, per il dettaglio e per la lista
# ⭐ Un frammento `SELECT … FROM …` (senza WHERE) per tipo di figlio, con le
#    join dei campi a video. Lo leggono il dettaglio annidato dell'editor
#    (`list_*_definizione`, tutti i figli di un'edizione) e la lista
#    configurabile figlia (`list_figli_pagina`, i figli di UN padre): una riga
#    sola, e le due letture non possono divergere sulle colonne (2026-12-14,
#    R-C1 del piano-migrazione-primevue-5). I nomi di uscita sono i
#    `campo_sorgente` del catalogo (liste 120-126).
# ⚠️ Lo step di destinazione di una regola puo' stare in un'altra edizione (e
#    di un altro tipo): la join e' sull'id, non sulla definizione, ed e' LEFT
#    perche' la destinazione e' facoltativa (NULL = la pratica nasce senza
#    step di partenza).
_SELECT_STEP = """
    SELECT
        tf.id, tf.codice, tf.descrizione, tf.sequenza, tf.obbligatorio,
        tf.direzione, tf.attivo, tf.modalita_esito, tf.esito_default,
        tf.chiude_pratica, tf.ripetibilita, tf.azione_ui_id,
        au.azione_ui_key, tf.handler_id, hf.handler_key,
        (tf.handler_id IS NOT NULL)          AS has_handler
    FROM pratiche.template_flussi tf
    LEFT JOIN pratiche.azioni_ui au      ON au.id = tf.azione_ui_id
    LEFT JOIN pratiche.handler_flussi hf ON hf.id = tf.handler_id
"""

_SELECT_CANALI = """
    SELECT tfc.id, tfc.template_flusso_id, tfc.canale_id, tfc.attivo,
           cp.codice AS canale_codice, cp.descrizione AS canale_descrizione,
           cp.codice_interno AS canale_codice_interno
    FROM pratiche.template_flussi_canali tfc
    JOIN pratiche.template_flussi tf ON tf.id = tfc.template_flusso_id
    LEFT JOIN config.canali_pratiche cp ON cp.id = tfc.canale_id
"""

# handler_params (jsonb) escluso: config di dettaglio, arriva con l'anello di
# editing dedicato.
_SELECT_HANDLER_EVENTI = """
    SELECT tfhe.id, tfhe.template_flusso_id, tfhe.evento, tfhe.esito_richiesto,
           tfhe.handler_id, hf.handler_key, tfhe.sequenza, tfhe.attivo
    FROM pratiche.template_flussi_handler_eventi tfhe
    JOIN pratiche.template_flussi tf ON tf.id = tfhe.template_flusso_id
    LEFT JOIN pratiche.handler_flussi hf ON hf.id = tfhe.handler_id
"""

_SELECT_COMPETENZE = """
    SELECT cf.id, cf.template_flusso_id, cf.unita_organizzativa_id,
           cf.risorsa_umana_id, cf.attivo,
           uo.descrizione AS unita_organizzativa_descrizione,
           sog.ragione_sociale_completa AS risorsa_umana_display
    FROM pratiche.competenze_flussi cf
    JOIN pratiche.template_flussi tf ON tf.id = cf.template_flusso_id
    LEFT JOIN config.unita_organizzative uo ON uo.id = cf.unita_organizzativa_id
    LEFT JOIN anagrafiche.risorse_umane ru ON ru.id = cf.risorsa_umana_id
    LEFT JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ru.soggetto_ruolo_id
    LEFT JOIN anagrafiche.soggetti sog ON sog.id = sr.soggetto_id
"""

_SELECT_PREREQUISITI = """
    SELECT tfp.id, tfp.template_flusso_id, tfp.prerequisito_id, tfp.esito_richiesto,
           pre.codice AS prerequisito_codice
    FROM pratiche.template_flussi_prerequisiti tfp
    JOIN pratiche.template_flussi tf ON tf.id = tfp.template_flusso_id
    LEFT JOIN pratiche.template_flussi pre ON pre.id = tfp.prerequisito_id
"""

_SELECT_FORMULE_TEMPO = """
    SELECT ft.id, ft.template_flusso_da_id, ft.template_flusso_a_id,
           ft.giorni_esecuzione, ft.giorni_warning, ft.giorni_critico,
           ft.attivo, ft.descrizione,
           tf.codice AS template_flusso_da_codice,
           tfa.codice AS template_flusso_a_codice
    FROM pratiche.formule_tempo ft
    JOIN pratiche.template_flussi tf ON tf.id = ft.template_flusso_da_id
    LEFT JOIN pratiche.template_flussi tfa ON tfa.id = ft.template_flusso_a_id
"""

_SELECT_REGOLE_GENERAZIONE = """
    SELECT rg.id, rg.template_flusso_origine_id, rg.template_flusso_dest_id,
           rg.tipo_prestazione_dest_id, rg.esito_richiesto, rg.auto,
           rg.attivo, rg.descrizione,
           tf.codice AS template_flusso_origine_codice,
           tpd.descrizione AS tipo_prestazione_dest_descrizione,
           tfd.codice AS template_flusso_dest_codice
    FROM pratiche.regole_generazione rg
    JOIN pratiche.template_flussi tf ON tf.id = rg.template_flusso_origine_id
    LEFT JOIN pratiche.tipi_prestazione tpd ON tpd.id = rg.tipo_prestazione_dest_id
    LEFT JOIN pratiche.template_flussi tfd ON tfd.id = rg.template_flusso_dest_id
"""

# Whitelist ORDER BY delle sette liste figlie (120-126): chiavi = `campo_sorgente`
# ordinabili del catalogo, valori = colonne della pagina (`q`, la SELECT avvolta
# da `lista_paginata`). Le legge anche `test_liste_configurabili_seed`.
STEP_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in (
        "sequenza", "codice", "descrizione", "obbligatorio", "direzione", "modalita_esito", "attivo",
    )
}
CANALI_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in ("canale_codice", "canale_descrizione", "canale_codice_interno", "attivo")
}
HANDLER_EVENTI_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in ("evento", "handler_key", "esito_richiesto", "sequenza", "attivo")
}
COMPETENZE_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in ("unita_organizzativa_descrizione", "risorsa_umana_display", "attivo")
}
PREREQUISITI_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in ("prerequisito_codice", "esito_richiesto")
}
FORMULE_TEMPO_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in (
        "template_flusso_da_codice", "template_flusso_a_codice",
        "giorni_esecuzione", "giorni_warning", "giorni_critico", "attivo",
    )
}
REGOLE_GENERAZIONE_ORDER_COLUMNS: dict[str, str] = {
    c: f"q.{c}" for c in (
        "template_flusso_origine_codice", "tipo_prestazione_dest_descrizione",
        "template_flusso_dest_codice", "esito_richiesto", "auto", "attivo",
    )
}

# Cosa si PUO' cercare (cosa si cerca lo dice il catalogo): colonne della riga,
# cercate sull'alias `v` che avvolge il frammento.
_RICERCA_STEP = RicercaFull("pratiche.definizione_step", ("codice", "descrizione"))
_RICERCA_CANALI = RicercaFull("pratiche.step_canali", ("canale_codice", "canale_descrizione"))
_RICERCA_HANDLER_EVENTI = RicercaFull("pratiche.step_handler_eventi", ("handler_key",))
_RICERCA_COMPETENZE = RicercaFull(
    "pratiche.step_competenze", ("unita_organizzativa_descrizione", "risorsa_umana_display"),
)
_RICERCA_PREREQUISITI = RicercaFull("pratiche.step_prerequisiti", ("prerequisito_codice",))
_RICERCA_FORMULE_TEMPO = RicercaFull(
    "pratiche.definizione_formule_tempo", ("template_flusso_da_codice", "template_flusso_a_codice"),
)
_RICERCA_REGOLE_GENERAZIONE = RicercaFull(
    "pratiche.definizione_regole_generazione",
    ("template_flusso_origine_codice", "tipo_prestazione_dest_descrizione", "template_flusso_dest_codice"),
)


class ListaFigliaSpec(NamedTuple):
    """Una lista figlia di un'edizione: `select` = il frammento della riga;
    `padre` = l'espressione confrontata col padre (la definizione o lo step);
    `per_step` = il padre e' uno step (altrimenti la definizione); `ordine` =
    la whitelist; `default` = la colonna d'ordine senza richiesta e senza
    preset (la stessa del preset di sistema); `ricerca` = la dichiarazione."""
    select: str
    padre: str
    per_step: bool
    ordine: Mapping[str, str]
    default: str
    ricerca: RicercaFull


# Registro delle sette liste figlie — UNICA fonte condivisa repo↔service↔view.
# La chiave arriva SEMPRE dal codice (la view), mai da input utente: frammenti
# e colonne nella SQL sono costanti.
LISTE_FIGLIE: dict[str, ListaFigliaSpec] = {
    "steps": ListaFigliaSpec(
        _SELECT_STEP, "tf.definizione_id", False,
        STEP_ORDER_COLUMNS, "q.sequenza", _RICERCA_STEP,
    ),
    "canali": ListaFigliaSpec(
        _SELECT_CANALI, "tfc.template_flusso_id", True,
        CANALI_ORDER_COLUMNS, "q.canale_codice", _RICERCA_CANALI,
    ),
    "handler_eventi": ListaFigliaSpec(
        _SELECT_HANDLER_EVENTI, "tfhe.template_flusso_id", True,
        HANDLER_EVENTI_ORDER_COLUMNS, "q.sequenza", _RICERCA_HANDLER_EVENTI,
    ),
    "competenze": ListaFigliaSpec(
        _SELECT_COMPETENZE, "cf.template_flusso_id", True,
        COMPETENZE_ORDER_COLUMNS, "q.unita_organizzativa_descrizione", _RICERCA_COMPETENZE,
    ),
    "prerequisiti": ListaFigliaSpec(
        _SELECT_PREREQUISITI, "tfp.template_flusso_id", True,
        PREREQUISITI_ORDER_COLUMNS, "q.prerequisito_codice", _RICERCA_PREREQUISITI,
    ),
    "formule_tempo": ListaFigliaSpec(
        _SELECT_FORMULE_TEMPO, "tf.definizione_id", False,
        FORMULE_TEMPO_ORDER_COLUMNS, "q.template_flusso_da_codice", _RICERCA_FORMULE_TEMPO,
    ),
    "regole_generazione": ListaFigliaSpec(
        _SELECT_REGOLE_GENERAZIONE, "tf.definizione_id", False,
        REGOLE_GENERAZIONE_ORDER_COLUMNS, "q.template_flusso_origine_codice",
        _RICERCA_REGOLE_GENERAZIONE,
    ),
}


class ChildSpec(NamedTuple):
    """Descrittore di un tipo di figlio per-nodo di uno step (Slice 2 anello 4).
    `table` = tabella; `writable` = colonne scrivibili dal client (oltre a
    template_flusso_id, imposto dal BE); `required` = sottoinsieme obbligatorio
    (per un 400 parlante prima del NOT NULL DB)."""
    table: str
    writable: tuple[str, ...]
    required: tuple[str, ...]


# Registro dei figli per-nodo editabili — UNICA fonte condivisa repo↔service. La
# chiave (child_kind) arriva SEMPRE dalla urlconf (allowlist fissa), mai da input
# utente → i nomi tabella/colonna nella SQL dinamica sono sicuri. Enum/FK/NOT NULL
# restano validati dai constraint DB, non duplicati qui.
CHILD_SPECS: dict[str, ChildSpec] = {
    "canali": ChildSpec(
        "pratiche.template_flussi_canali",
        ("canale_id", "attivo"),
        ("canale_id",),
    ),
    "handler_eventi": ChildSpec(
        "pratiche.template_flussi_handler_eventi",
        ("evento", "esito_richiesto", "handler_id", "sequenza", "attivo"),
        ("evento", "handler_id"),
    ),
    "competenze": ChildSpec(
        "pratiche.competenze_flussi",
        ("unita_organizzativa_id", "risorsa_umana_id", "attivo"),
        ("unita_organizzativa_id", "risorsa_umana_id"),
    ),
}


class EdgeSpec(NamedTuple):
    """Descrittore di un arco del grafo (Slice 2 anello 5). Gli archi collegano
    due step. `anchor_col` = FK allo step "proprietario", usata per lo scoping
    ownership alla definizione (join a template_flussi). `in_def_cols` = FK che
    DEVONO puntare a step della stessa definizione (validate in create).
    `tipo_col` = colonna NOT NULL impostata dal BE = tipo della definizione."""
    table: str
    writable: tuple[str, ...]
    required: tuple[str, ...]
    anchor_col: str
    in_def_cols: tuple[str, ...]
    tipo_col: str | None


# Registro archi editabili — UNICA fonte condivisa repo↔service. `edge_kind` dalla
# urlconf (allowlist fissa) → SQL dinamica sicura. `regole_generazione` ha il dest
# potenzialmente cross-edizione: solo l'origine è validata in-definizione.
EDGE_SPECS: dict[str, EdgeSpec] = {
    "prerequisiti": EdgeSpec(
        "pratiche.template_flussi_prerequisiti",
        ("template_flusso_id", "prerequisito_id", "esito_richiesto"),
        ("template_flusso_id", "prerequisito_id"),
        "template_flusso_id",
        ("template_flusso_id", "prerequisito_id"),
        None,
    ),
    "formule_tempo": EdgeSpec(
        "pratiche.formule_tempo",
        ("template_flusso_da_id", "template_flusso_a_id", "giorni_esecuzione",
         "giorni_warning", "giorni_critico", "attivo", "descrizione"),
        ("template_flusso_da_id", "template_flusso_a_id",
         "giorni_esecuzione", "giorni_warning", "giorni_critico"),
        "template_flusso_da_id",
        ("template_flusso_da_id", "template_flusso_a_id"),
        "tipo_prestazione_id",
    ),
    "regole_generazione": EdgeSpec(
        "pratiche.regole_generazione",
        ("template_flusso_origine_id", "template_flusso_dest_id",
         "tipo_prestazione_dest_id", "esito_richiesto", "auto", "attivo", "descrizione"),
        ("template_flusso_origine_id", "tipo_prestazione_dest_id"),
        "template_flusso_origine_id",
        ("template_flusso_origine_id",),
        None,
    ),
}


class DefinizioniRepository:
    """Accesso alle edizioni di workflow versionate: lettura (lista/dettaglio +
    figli/archi), editing strutturale della BOZZA (step) e azioni ciclo di vita
    (wrapper sulle fn DB). L'immutabilità delle edizioni emesse è enforce dai guard
    DB, non qui."""

    # SELECT condiviso lista↔dettaglio (header edizione + drift): una sola fonte,
    # così le due letture non possono divergere sulle colonne. Le clausole
    # WHERE/ORDER BY le aggiunge il metodo chiamante.
    #
    # `emittente_display` viene dalla ragione sociale del SOGGETTO dell'emittente
    # (`ragione_sociale_completa`, la stessa che la fattura congela), non da
    # `emittenti_fiscali.descrizione`: quella colonna è un'etichetta interna che
    # diverge dal nome dell'azienda ed è in via di eliminazione (brief
    # `brief-emittente-ragione-sociale-dal-soggetto.md`). Niente fallback su
    # `descrizione`: la vista è piena su tutti i soggetti_ruoli.
    # `ragione_sociale_completa` — e non `ragione_sociale` — perché sulle persone
    # fisiche la seconda è vuota (il nome sta in nome/cognome).
    _DEFINIZIONE_SELECT = """
        SELECT
            wd.id,
            wd.tipo_prestazione_id,
            tp.descrizione                       AS tipo_prestazione_descrizione,
            wd.emittente_fiscale_id,
            s_ef.ragione_sociale_completa        AS emittente_display,
            wd.versione,
            wd.stato,
            wd.descrizione,
            wd.preset_origine_id,
            wd.versione_origine,
            drift.versioni_indietro,
            drift.preset_corrente_id,
            drift.versione_preset_corrente
        FROM pratiche.workflow_definizioni wd
        JOIN pratiche.tipi_prestazione tp ON tp.id = wd.tipo_prestazione_id
        LEFT JOIN anagrafiche.emittenti_fiscali ef ON ef.id = wd.emittente_fiscale_id
        LEFT JOIN anagrafiche.soggetti_ruoli sr_ef ON sr_ef.id = ef.soggetto_ruolo_id
        LEFT JOIN anagrafiche.soggetti s_ef ON s_ef.id = sr_ef.soggetto_id
        LEFT JOIN pratiche.vw_definizioni_drift drift ON drift.definizione_id = wd.id
    """

    # Scopo: helper interno — esegue una SELECT e ritorna list[dict].
    def _rows(self, sql: str, params: dict[str, Any]) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return rows_to_list(cursor)

    # Scopo: la pagina della lista `pratiche.definizioni_workflow` (107): edizioni
    # per (tipo [, emittente]) col drift in colonne piatte (`versioni_indietro`
    # e' il `campo_sorgente` del catalogo). Preset = emittente_fiscale_id NULL;
    # il drift c'e' solo sulle edizioni forkate (LEFT JOIN → NULL).
    # ⚠️ Lista `multi_emittente`: la riga dice di chi e' (`emittente_display`),
    #    e la lista si apre anche su «Tutti». Fino al 2026-10-31 era la
    #    collezione intera, senza pagina ne' ricerca.
    def list_definizioni(
        self,
        *,
        tipo_prestazione_id: int | None = None,
        emittente_fiscale_id: int | None = None,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int,
        offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        conditions: list[str] = []
        params: list[Any] = []
        if tipo_prestazione_id is not None:
            conditions.append("wd.tipo_prestazione_id = %s")
            params.append(tipo_prestazione_id)
        if emittente_fiscale_id is not None:
            conditions.append("wd.emittente_fiscale_id = %s")
            params.append(emittente_fiscale_id)
        add_ricerca_full_condition(conditions, params, search, _RICERCA_DEFINIZIONI, alias="wd")
        where = ("WHERE " + " AND ".join(conditions)) if conditions else ""
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=DEFINIZIONI_ORDER_COLUMNS, default_clause=_DEFINIZIONI_ORDINE_DEFAULT,
            tiebreak="d.id",
        )
        sql = f"""
            SELECT d.*, COUNT(*) OVER () AS total_count
              FROM ({self._DEFINIZIONE_SELECT} {where}) d
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — WHERE da clausole letterali/BB add_ricerca_full_condition, ORDER BY da whitelist DEFINIZIONI_ORDER_COLUMNS, valori come parametri
        return fetch_paged_with_total(sql, [*params, safe_limit, safe_offset])

    # Scopo: header singolo di un'edizione per id (stessi campi della lista, drift
    # incluso) per il dettaglio editing (Slice 2). None se l'id non esiste.
    def get_definizione(self, definizione_id: int) -> dict[str, Any] | None:
        rows = self._rows(
            self._DEFINIZIONE_SELECT + " WHERE wd.id = %(id)s",
            {"id": definizione_id},
        )
        return rows[0] if rows else None

    # Scopo: step (template_flussi) di un'edizione, in ordine di sequenza, con i
    # display fields via JOIN (azione UI + handler key). Base del dettaglio editing
    # (Slice 2 anello 1). I figli per-nodo (canali/handler_eventi/competenze) e gli
    # archi (prerequisiti/formule/regole) arrivano negli anelli successivi.
    def list_steps_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_STEP + " WHERE tf.definizione_id = %(id)s ORDER BY tf.sequenza, tf.id",
            {"id": definizione_id},
        )

    # --- Figli per-nodo di un'edizione (Slice 2 anello 2) ---------------------
    # Tutti i figli/archi di una definizione in una query per tipo (no N+1); il
    # service li annida per step. Scoping via JOIN a template_flussi sul lato "nodo".

    # Scopo: canali per step (display via config.canali_pratiche).
    def list_canali_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_CANALI + """
            WHERE tf.definizione_id = %(id)s
            ORDER BY tfc.template_flusso_id, cp.codice
            """,
            {"id": definizione_id},
        )

    # Scopo: handler-eventi per step (display via handler_flussi).
    def list_handler_eventi_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_HANDLER_EVENTI + """
            WHERE tf.definizione_id = %(id)s
            ORDER BY tfhe.template_flusso_id, tfhe.sequenza, tfhe.id
            """,
            {"id": definizione_id},
        )

    # Scopo: competenze per step (display unità + risorsa umana).
    def list_competenze_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_COMPETENZE + """
            WHERE tf.definizione_id = %(id)s
            ORDER BY cf.template_flusso_id, uo.descrizione
            """,
            {"id": definizione_id},
        )

    # --- Archi (grafo) di un'edizione (Slice 2 anello 2) ----------------------
    # Riferiscono step per id, e portano anche il CODICE degli step agli estremi
    # (dal 2026-12-14: i frammenti sono quelli della lista configurabile, che
    # li mostra; fino ad allora il FE li ricavava dall'array steps).

    # Scopo: prerequisiti (arco step→prerequisito, esito richiesto), scope via il nodo.
    def list_prerequisiti_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_PREREQUISITI + """
            WHERE tf.definizione_id = %(id)s
            ORDER BY tfp.template_flusso_id, tfp.prerequisito_id
            """,
            {"id": definizione_id},
        )

    # Scopo: formule tempo (arco da→a con soglie giorni), scope via il nodo "da".
    def list_formule_tempo_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_FORMULE_TEMPO + """
            WHERE tf.definizione_id = %(id)s
            ORDER BY ft.template_flusso_da_id, ft.template_flusso_a_id
            """,
            {"id": definizione_id},
        )

    # Scopo: regole generazione (arco origine→dest cross-pratica), scope via il
    # nodo "origine". Il dest puo' appartenere a un'altra edizione/tipo.
    def list_regole_generazione_definizione(self, definizione_id: int) -> list[dict[str, Any]]:
        return self._rows(
            _SELECT_REGOLE_GENERAZIONE + """
            WHERE tf.definizione_id = %(id)s
            ORDER BY rg.template_flusso_origine_id, rg.template_flusso_dest_id
            """,
            {"id": definizione_id},
        )

    # Scopo: la PAGINA di una lista figlia di un'edizione (liste 120-126, dal
    # 2026-12-14, R-C1): i figli di UN padre — la definizione o lo step, come
    # dice `LISTE_FIGLIE[tipo].per_step` — con ricerca dal catalogo, ordine dalla
    # whitelist e pagina da `lista_paginata`. Il padre si verifica PRIMA, nel
    # service (`pagina_dopo_testata`): qui un padre inesistente e' una pagina
    # vuota. `max_limit` lo alza solo l'export.
    def list_figli_pagina(
        self,
        tipo: str,
        padre_id: int,
        *,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int,
        offset: int,
        max_limit: int = MAX_LIMIT,
    ) -> tuple[list[dict[str, Any]], int]:
        spec = LISTE_FIGLIE[tipo]
        safe_limit, safe_offset = limiti_pagina(limit, offset, tetto=max_limit)
        conditions: list[str] = []
        params: list[Any] = [padre_id]
        add_ricerca_full_condition(conditions, params, search, spec.ricerca, alias="v")
        where = ("WHERE " + " AND ".join(conditions)) if conditions else ""
        select_sql = (
            f"SELECT v.* FROM ({spec.select} WHERE {spec.padre} = %s) v {where}"  # noqa: S608 — frammento e padre da LISTE_FIGLIE costante, ricerca dal BB, valori come parametri
        )
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=spec.ordine, default=spec.default, tiebreak="q.id",
        )
        return lista_paginata(
            select_sql=select_sql, params=params, order_clause=ordinamento,
            limit=safe_limit, offset=safe_offset,
        )

    # --- Write step su BOZZA (Slice 2 anello 3) -------------------------------
    # DML diretta su template_flussi; l'immutabilita' (edizione per-emittente gia'
    # emessa) e' garantita dai guard DB (514), non da logica Python. Solo i campi
    # STEP_CORE_FIELDS per questo giro; handler/azione_ui/chiude_pratica in un anello
    # dopo. I nomi colonna nell'SQL vengono SEMPRE da STEP_CORE_FIELDS (allowlist
    # fissa) — mai da input utente — quindi la costruzione dinamica è sicura.

    # Scopo: crea uno step nella BOZZA. definizione_id + tipo_prestazione_id
    # SEMPRE espliciti (il trigger di default non deve re-parentare al preset), e
    # imposti DOPO `data`: le chiavi del BE vincono.
    # ⛔ BB `execute_dynamic_insert` dal 2026-09-26: una chiave fuori
    #    STEP_CORE_FIELDS e' RuntimeError, non piu' uno scarto silenzioso. Il
    #    service passa solo `_clean_writable(STEP_CORE_FIELDS, ...)`.
    def create_step(
        self, definizione_id: int, tipo_prestazione_id: int, data: dict[str, Any],
    ) -> int:
        riga = execute_dynamic_insert(
            "pratiche.template_flussi",
            {
                **data,
                "definizione_id": definizione_id,
                "tipo_prestazione_id": tipo_prestazione_id,
            },
            allowed=_STEP_INSERT_COLUMNS,
        )
        return int(riga["id"])

    # Scopo: aggiorna i campi core di uno step, scoping su (id, definizione_id)
    # per ownership atomica. Ritorna il numero di righe toccate (0 = non nello scope
    # → 404 lato service). Precondizione (garantita dal service): `data` contiene
    # almeno un campo core; violarla è un errore di programmazione, non un no-op —
    # dal 2026-09-26 lo dice `sql_set_clause` con un RuntimeError (prima era un
    # ValueError, che l'ErrorTranslator avrebbe servito come 400 «dato errato»).
    def update_step(
        self, definizione_id: int, step_id: int, data: dict[str, Any],
    ) -> int:
        clausola, params = sql_set_clause(data, allowed=STEP_CORE_FIELDS)
        sql = (
            f"UPDATE pratiche.template_flussi SET {clausola} "  # noqa: S608 — colonne verificate da sql_set_clause (allowlist STEP_CORE_FIELDS), valori come parametri
            f"WHERE id = %s AND definizione_id = %s"
        )
        with connection.cursor() as cursor:
            cursor.execute(sql, [*params, step_id, definizione_id])
            return cursor.rowcount

    # Scopo: hard DELETE di uno step (BOZZA senza pratiche pinnate). Scoping su
    # (id, definizione_id). Ritorna il numero di righe cancellate.
    def delete_step(self, definizione_id: int, step_id: int) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "DELETE FROM pratiche.template_flussi "
                "WHERE id = %(id)s AND definizione_id = %(definizione_id)s",
                {"id": step_id, "definizione_id": definizione_id},
            )
            return cursor.rowcount

    # --- Write figli per-nodo su BOZZA (Slice 2 anello 4) ---------------------
    # CRUD generico dei figli (canali/handler_eventi/competenze) parametrizzato da
    # CHILD_SPECS. Ownership doppia riga→step→definizione via JOIN a template_flussi;
    # l'immutabilità (edizione emessa) è enforce dal guard figli DB (514).

    # Scopo: True se lo step appartiene alla definizione (ownership pre-insert).
    def step_in_definizione(self, definizione_id: int, step_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT 1 FROM pratiche.template_flussi "
                "WHERE id = %s AND definizione_id = %s",
                [step_id, definizione_id],
            )
            return cursor.fetchone() is not None

    # Scopo: crea un figlio sotto lo step. template_flusso_id imposto dal BE
    # (dopo `data`: vince). Colonne ammesse = spec.writable + template_flusso_id;
    # fuori lista e' RuntimeError (BB, 2026-09-26).
    def create_child(self, child_kind: str, step_id: int, data: dict[str, Any]) -> int:
        spec = CHILD_SPECS[child_kind]
        riga = execute_dynamic_insert(
            spec.table,
            {**data, "template_flusso_id": step_id},
            allowed=("template_flusso_id", *spec.writable),
        )
        return int(riga["id"])

    # Scopo: aggiorna un figlio, scoping (row, step, definizione) via JOIN. Ritorna
    # le righe toccate (0 = fuori scope → 404 lato service). SET dal BB
    # `sql_set_clause` (whitelist spec.writable, RuntimeError fuori lista o vuoto).
    def update_child(
        self, child_kind: str, definizione_id: int, step_id: int, row_id: int,
        data: dict[str, Any],
    ) -> int:
        spec = CHILD_SPECS[child_kind]
        clausola, params = sql_set_clause(data, allowed=spec.writable)
        sql = f"""
            UPDATE {spec.table} AS c SET {clausola}
            FROM pratiche.template_flussi tf
            WHERE c.id = %s
              AND c.template_flusso_id = %s
              AND tf.id = c.template_flusso_id
              AND tf.definizione_id = %s
        """  # noqa: S608 — tabella da CHILD_SPECS costante, colonne verificate da sql_set_clause, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, [*params, row_id, step_id, definizione_id])
            return cursor.rowcount

    # Scopo: hard DELETE di un figlio, scoping (row, step, definizione) via JOIN.
    def delete_child(
        self, child_kind: str, definizione_id: int, step_id: int, row_id: int,
    ) -> int:
        spec = CHILD_SPECS[child_kind]
        sql = f"""
            DELETE FROM {spec.table} AS c
            USING pratiche.template_flussi tf
            WHERE c.id = %(row_id)s
              AND c.template_flusso_id = %(step_id)s
              AND tf.id = c.template_flusso_id
              AND tf.definizione_id = %(definizione_id)s
        """  # noqa: S608 — tabella/colonne da CHILD_SPECS costante, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, {
                "row_id": row_id, "step_id": step_id, "definizione_id": definizione_id,
            })
            return cursor.rowcount

    # --- Write archi del grafo su BOZZA (Slice 2 anello 5) --------------------
    # CRUD generico degli archi (prerequisiti/formule_tempo/regole_generazione)
    # parametrizzato da EDGE_SPECS. Ownership via anchor_col→definizione (JOIN);
    # immutabilità enforce dal guard figli DB (514). Le colonne inserite/aggiornate
    # provengono SEMPRE dall'allowlist dello spec (mai da input utente).

    # Scopo: crea un arco. `data` è già curato dal service (writable + tipo auto-set).
    # Colonne ammesse = spec.writable + tipo_col; fuori lista e' RuntimeError (BB,
    # 2026-09-26 — prima scartata in silenzio).
    def create_edge(self, edge_kind: str, data: dict[str, Any]) -> int:
        spec = EDGE_SPECS[edge_kind]
        allowed = spec.writable + ((spec.tipo_col,) if spec.tipo_col else ())
        riga = execute_dynamic_insert(spec.table, data, allowed=allowed)
        return int(riga["id"])

    # Scopo: aggiorna un arco (solo colonne writable), scoping anchor→definizione.
    # SET dal BB `sql_set_clause` (RuntimeError fuori lista o vuoto).
    def update_edge(
        self, edge_kind: str, definizione_id: int, row_id: int, data: dict[str, Any],
    ) -> int:
        spec = EDGE_SPECS[edge_kind]
        clausola, params = sql_set_clause(data, allowed=spec.writable)
        sql = f"""
            UPDATE {spec.table} AS e SET {clausola}
            FROM pratiche.template_flussi tf
            WHERE e.id = %s
              AND tf.id = e.{spec.anchor_col}
              AND tf.definizione_id = %s
        """  # noqa: S608 — tabella/anchor_col da EDGE_SPECS costante, colonne verificate da sql_set_clause, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, [*params, row_id, definizione_id])
            return cursor.rowcount

    # Scopo: hard DELETE di un arco, scoping anchor→definizione.
    def delete_edge(self, edge_kind: str, definizione_id: int, row_id: int) -> int:
        spec = EDGE_SPECS[edge_kind]
        sql = f"""
            DELETE FROM {spec.table} AS e
            USING pratiche.template_flussi tf
            WHERE e.id = %(row_id)s
              AND tf.id = e.{spec.anchor_col}
              AND tf.definizione_id = %(definizione_id)s
        """  # noqa: S608 — tabella/colonne da EDGE_SPECS costante, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, {"row_id": row_id, "definizione_id": definizione_id})
            return cursor.rowcount

    # --- Azioni ciclo di vita (Slice 1b) --------------------------------------
    # Wrapper 1:1 sulle fn DB (che restano l'unica sede di logica/validazione).
    # Nota lockstep: finché le fn sono SECURITY INVOKER la DML interna su
    # workflow_definizioni fallisce col ruolo web (permesso negato) → il DB deve
    # convertirle a SECURITY DEFINER (brief-db-accesso-be-definizioni-workflow §P1).

    def _call_scalar(self, sql: str, params: list) -> int:
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return int(cursor.fetchone()[0])

    # Scopo: crea l'edizione BOZZA di un emittente da una definizione (di solito il
    # preset), con provenance per il drift. Ritorna l'id della nuova BOZZA.
    def fork_definizione(self, definizione_id: int, emittente_fiscale_id: int) -> int:
        return self._call_scalar(
            "SELECT pratiche.fn_fork_definizione(%s, %s)",
            [definizione_id, emittente_fiscale_id],
        )

    # Scopo: crea una nuova versione BOZZA dello stesso scope di una definizione.
    def nuova_versione_definizione(self, definizione_id: int) -> int:
        return self._call_scalar(
            "SELECT pratiche.fn_nuova_versione_definizione(%s)",
            [definizione_id],
        )

    # Scopo: pubblica una BOZZA (→ PUBBLICATA; la precedente dello scope → RITIRATA).
    def pubblica_definizione(self, definizione_id: int) -> int:
        return self._call_scalar(
            "SELECT pratiche.fn_pubblica_definizione(%s)",
            [definizione_id],
        )
