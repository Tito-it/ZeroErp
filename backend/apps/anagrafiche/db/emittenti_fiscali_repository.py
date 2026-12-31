# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository per gestione emittenti fiscali (ruolo EF).
#        CRUD emittenti, lista paginata via JOIN soggetti_ruoli + soggetti.
#        Accesso DB-first via cursor; la creazione e' la madre
#        anagrafiche.fn_crea_emittente_fiscale.
# ------------------------------------------------------------

from __future__ import annotations

import json
from typing import Any

from django.db import connection

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db.sql_write_helpers import esegui_verbo, execute_dynamic_insert, execute_dynamic_update
from apps.core.db._helpers import (
    colonna_ordinamento,
    sql_order_direction_lista,
    RicercaFull,
    add_ricerca_full_condition,
    sql_order_clause,
    sql_tiebreak_direction,
    fetch_paged_with_total,
    limiti_pagina,
    row_to_dict,
    rows_to_list,
)


# Whitelist colonne ammesse per ORDER BY: chiave = `campo_sorgente` del catalogo
# 'anagrafiche.emittenti_fiscali' (e' quello che `<ListaConfigurabile>` invia
# come sortField), valore = espressione SQL qualificata.
#
# `partita_iva` aggiunta il 2026-07-31 col seed del secondo lotto: per un
# emittente la P.IVA *e'* l'identificativo fiscale, quindi appartiene al nucleo
# sempre ordinabile. `valuta_iso` e `regime_fiscale_rf` restano fuori: nel seed
# sono `ordinabile=f`.
#
# `descrizione` rimossa il 2026-08-02 con la DROP della colonna
# (`20260802-22`, brief `brief-emittente-ragione-sociale-dal-soggetto.md`): il
# nome dell'emittente e' la ragione sociale del suo soggetto. Il seed della
# lista 18 ha tolto la colonna e il preset ordina ora per
# `ragione_sociale_completa` — il default qui sotto deve dire la stessa cosa,
# altrimenti la lista nasce ordinata diversamente da come si dichiara.
_EMITTENTI_ORDER_COLS: dict[str, str] = {
    "codice": "ef.codice",
    "ragione_sociale_completa": "s.ragione_sociale_completa",
    "partita_iva": "s.partita_iva",
    "attivo": "ef.attivo",
    # Il ritiro (T12): il vuoto «mai ritirata» va come il massimo, e lo dice il
    # catalogo (`vuoto_ordinato_come_massimo` della colonna 1169), non un
    # `COALESCE` qui (BB `applica_vuoti_come_massimo`).
    "obsoleto_dal": "ef.obsoleto_dal",
    "data_insert": "ef.data_insert",
}

# Colonna d'ordinamento di default: allineata all'`ordinamento_default` del
# preset `emittenti_fiscali_default` (seed `lista_preset`, riga 18).
_EMITTENTI_ORDER_DEFAULT = "ragione_sociale_completa"


# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo (`add_ricerca_full_condition`).
# ⭐ Emittenti: si cerca per id fiscale univoco, per uniformita' con le altre
#    anagrafiche (Tid, 2026-09-23). `partita_iva` tolta il 2026-09-24, dopo che
#    il seed l'ha spenta (brief DB §3.2): l'id fiscale univoco la contiene.
_RICERCA_EMITTENTI = RicercaFull("anagrafiche.emittenti_fiscali", {
    "codice": "ef.codice",
    "ragione_sociale_completa": "s.ragione_sociale_completa",
    "id_fiscale_univoco_cf_piva": "s.id_fiscale_univoco_cf_piva",
})
# Le porte di un'azienda (lista 116): si cerca nelle due forme dell'indirizzo,
# colonne semplici della tabella: l'alias lo mette il BB (`alias="p"`).
# ⚠️ Fino al 2026-12-04 (presidio `test_ricerca_full_db`) era una mappa con
#    `p.` scritto dentro: valeva solo con quell'alias, e il BB non lo sapeva.
_RICERCA_PORTE = RicercaFull("anagrafiche.emittenti_fiscali_porte", ("url", "indirizzo"))
# Whitelist ORDER BY della lista 116: chiave = `campo_sorgente` del catalogo.
PORTE_ORDER_COLUMNS: dict[str, str] = {
    "url": "p.url",
    "indirizzo": "p.indirizzo",
    "principale": "p.principale",
    "attivo": "p.attivo",
}
_RICERCA_EMITTENTE_BA = RicercaFull("anagrafiche.emittente_billing_account", {
    "billing_account_codice": "ba.codice",
    "billing_account_ragione_sociale": "s.ragione_sociale_completa",
    "id_fiscale_univoco": "s.id_fiscale_univoco_cf_piva",
})


# Campi editabili sull'emittente (codice escluso: bloccato dal trigger lock_columns).
# `descrizione` tolta il 2026-08-02 con la DROP della colonna: il nome
# dell'emittente si cambia sul SOGGETTO, non qui.
# ⚠️ Whitelist RIGIDA del BB `execute_dynamic_update` (2026-09-26): e' anche la
#    base del contratto PATCH che `EmittentiFiscaliService` valida (400).
#    ⭐ `obsoleto_dal` dal 2026-11-29 (giro T12 di brief-db-revisione-anagrafiche,
#    §27.7): il RITIRO dell'azienda. Dalla data non nasce niente di nuovo
#    (rapporti, documenti d'origine, listini, magazzini); cio' che e' nato
#    prima arriva in fondo. `None` lo toglie (la riapertura). `attivo` resta
#    per la sola azienda vuota: spegnere un'azienda in uso il DB lo rifiuta
#    con `E_ATTIVO_BLOCK_SI_RITIRA`, campo `obsoleto_dal`.
EMITTENTE_UPDATE_ALLOWED: frozenset[str] = frozenset({
    "attivo",
    "obsoleto_dal",
    "regime_fiscale_rf",
    "bollo_auto",
    "bollo_soglia",
    "rounding_policy",
    "valuta_id",
})


# ⭐ LA CONFERMA DEL REGIME FISCALE (§10 di brief-db-esigibilita-iva-per-cassa-
#    emittente, applicato il 2026-10-02): data e autore li DERIVA il database.
#    Ogni `UPDATE OF regime_fiscale_rf`, anche con lo stesso valore, e' una
#    dichiarazione del regime e il trigger `trgfn_emittenti_fiscali_regime_
#    conferma` scrive `confermato_il`/`_da` (autore da `app.jwt_user`).
#    ⛔ Le due colonne di conferma non si scrivono da qui: il guard
#    `trgfn_emittenti_fiscali_guard_regime_conferma` le RIFIUTA
#    (`E_EMITTENTE_REGIME_CONFERMA_DERIVATA`). Restano fuori dalle whitelist
#    di create e update, e il BB le ferma prima di arrivare al DB.
#    ⚠️ Una INSERT non conferma mai (il default RF01 e un RF01 scelto sono
#    indistinguibili): chi crea dichiarando il regime fa poi un UPDATE del
#    regime nella stessa transazione (`EmittentiFiscaliService.crea_emittente`).


class EmittentiFiscaliRepository:
    """Accesso DB per emittenti fiscali."""

    # =================================================================
    # Lookup
    # =================================================================

    # Scopo: Risolve il `soggetto_ruolo_id` dell'emittente fiscale dato il
    # suo `id` (PK reale). Single source of truth per i caller cross-dominio
    # (vendite/preventivi/contratti) che devono passare lo sr_id alle fn
    # pricing/componenti (che lavorano su soggetto_ruolo_id, non sulla PK
    # `emittenti_fiscali.id`). Vedi memoria `feedback_emittente_pk_vs_soggetto_ruolo`.
    # Ritorna None se l'id non esiste. Estratto da
    # `*Repository.get_emittente_sr_id_by_fiscale_id` duplicato simmetrico
    # (Fase H residue 2026-05-14): i repo sorgente ora delegano qui.
    def get_sr_id_by_fiscale_id(self, fiscale_id: int) -> int | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT soggetto_ruolo_id FROM anagrafiche.emittenti_fiscali "
                "WHERE id = %s",
                [fiscale_id],
            )
            row = cursor.fetchone()
            return int(row[0]) if row else None

    # =================================================================
    # Creazione
    # =================================================================

    # Scopo: Crea l'emittente fiscale di un soggetto con la madre del DB
    #        `anagrafiche.fn_crea_emittente_fiscale`: il ruolo EF (creato se
    #        manca) e la riga, in un'istruzione. `campi` sono le chiavi
    #        opzionali (le assenti al DEFAULT; una chiave estranea la rifiuta
    #        il DB, `E_CAMPO_NON_AMMESSO`). Un regime indicato e' CONFERMATO dal
    #        verbo. Registri e mapping di default nascono dai trigger.
    #        Ritorna `(emittente_fiscale_id, soggetto_ruolo_id)`.
    # ⭐ Dal 2026-10-18 (2b-2 del brief-db-processi-accensione-per-ambiente):
    #    fino ad allora la saga ruolo + INSERT + UPDATE di conferma era scritta
    #    qui e nel builder pgTAP; la madre e' la sede unica.
    def crea_emittente_fiscale(
        self, soggetto_id: str, codice: str, campi: dict[str, Any],
    ) -> tuple[int, int]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT emittente_fiscale_id, soggetto_ruolo_id
                  FROM anagrafiche.fn_crea_emittente_fiscale(%s::uuid, %s, %s::jsonb)
                """,
                [soggetto_id, codice, json.dumps(campi, default=str)],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0]), int(row[1])

    # =================================================================
    # Lista e dettaglio
    # =================================================================

    # Scopo: Lista paginata emittenti fiscali con search e filtro attivo.
    #        Join con soggetti_ruoli e soggetti per display fields.
    def list_emittenti_fiscali(
        self, *,
        search: str | None = None,
        attivo: bool | None = None,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
        order_by: str = _EMITTENTI_ORDER_DEFAULT,
        order_dir: str = "asc",
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=_EMITTENTI_ORDER_COLS,
            default=_EMITTENTI_ORDER_COLS[_EMITTENTI_ORDER_DEFAULT],
            tiebreak="ef.id",
        )
        conditions: list[str] = ["(%s::boolean IS NULL OR ef.attivo = %s)"]
        params: list[Any] = [attivo, attivo]
        add_ricerca_full_condition(conditions, params, search, _RICERCA_EMITTENTI)
        sql = f"""
            SELECT ef.id,
                   ef.uid,
                   ef.soggetto_ruolo_id,
                   ef.codice,
                   ef.attivo,
                   ef.obsoleto_dal::text AS obsoleto_dal,
                   script.fn_e_obsoleto(ef.obsoleto_dal) AS ritirato,
                   ef.regime_fiscale_rf,
                   ef.bollo_auto,
                   ef.bollo_soglia,
                   ef.rounding_policy,
                   ef.valuta_id,
                   v.iso_code AS valuta_iso,
                   sr.soggetto_id,
                   s.ragione_sociale_completa,
                   s.codice_fiscale,
                   s.partita_iva,
                   s.id_fiscale_univoco_cf_piva,
                   ef.data_insert,
                   ef.data_update,
                   COUNT(*) OVER () AS total_count
              FROM anagrafiche.emittenti_fiscali ef
              JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
              JOIN anagrafiche.soggetti s        ON s.id  = sr.soggetto_id
              LEFT JOIN config.valute v          ON v.id  = ef.valuta_id
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: Dettaglio completo di un emittente fiscale con dati soggetto e valuta.
    def get_emittente(self, emittente_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT ef.id,
                   ef.uid,
                   ef.soggetto_ruolo_id,
                   ef.codice,
                   ef.attivo,
                   -- Il ritiro (giro T12): la data scritta, e se OGGI l'azienda
                   -- e' ritirata, calcolato dal DB alla data operativa
                   -- (`script.fn_e_obsoleto`), come per il conto bancario.
                   ef.obsoleto_dal::text AS obsoleto_dal,
                   script.fn_e_obsoleto(ef.obsoleto_dal) AS ritirato,
                   ef.regime_fiscale_rf,
                   -- Il codice a video del regime: il catalogo lo tiene
                   -- distinto da `codice_interno` (BB FE `voceDalDettaglio`, forma `VOCE_REGIME_FISCALE`).
                   rf.codice              AS regime_fiscale_codice,
                   rf.descrizione         AS regime_fiscale_descrizione,
                   ef.regime_fiscale_confermato_il,
                   ef.regime_fiscale_confermato_da,
                   ef.bollo_auto,
                   ef.bollo_soglia,
                   ef.rounding_policy,
                   ef.valuta_id,
                   v.iso_code             AS valuta_iso,
                   v.descrizione          AS valuta_descrizione,
                   ef.brand_meta,
                   -- Soggetto
                   sr.soggetto_id,
                   s.ragione_sociale_completa,
                   s.codice_fiscale,
                   s.partita_iva,
                   -- Audit
                   ef.data_insert,
                   ef.data_update
              FROM anagrafiche.emittenti_fiscali ef
              JOIN anagrafiche.soggetti_ruoli sr ON sr.id = ef.soggetto_ruolo_id
              JOIN anagrafiche.soggetti s        ON s.id  = sr.soggetto_id
              LEFT JOIN config.valute v          ON v.id  = ef.valuta_id
              -- FK `fk_emittenti_fiscali_regimi_fiscali` + NOT NULL: la riga
              -- c'e' sempre; LEFT per non perdere l'emittente se un domani no.
              LEFT JOIN config.regimi_fiscali rf ON rf.codice_interno = ef.regime_fiscale_rf
             WHERE ef.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [emittente_id])
            return row_to_dict(cursor)

    # =================================================================
    # Aggiornamento
    # =================================================================

    # ⛔ `regime_fiscale_rf` NON c'e' piu' (2026-10-01): e' NOT NULL con FK al
    #    catalogo, e un vuoto portato a NULL diventava un 23502. Lo valida il
    #    service, che rifiuta il vuoto con 400 sul campo.
    _UPDATE_NULLABLE = {
        "obsoleto_dal",
        "rounding_policy",
        "bollo_soglia",
        "valuta_id",
    }

    # Scopo: Aggiorna campi editabili di un emittente fiscale (delta update).
    #        Il campo codice e' bloccato dal trigger DB (lock_columns) e va escluso.
    #        BB `execute_dynamic_update` (2026-09-26): whitelist RIGIDA
    #        `EMITTENTE_UPDATE_ALLOWED`, le chiavi le valida prima il service (400).
    #        ⭐ Se `data` porta `regime_fiscale_rf` la UPDATE lo nomina, e il
    #        database lo registra come conferma (vedi sopra).
    def update_emittente(self, emittente_id: int, data: dict[str, Any]) -> bool:
        # Copia: non si muta l'input del chiamante.
        valori = dict(data)
        # Normalizza stringhe vuote a None per campi nullable
        for k in self._UPDATE_NULLABLE:
            val = valori.get(k)
            if isinstance(val, str) and not val.strip():
                valori[k] = None
        return execute_dynamic_update(
            "anagrafiche.emittenti_fiscali", emittente_id, valori,
            allowed=EMITTENTE_UPDATE_ALLOWED,
        )

    # =================================================================
    # Risoluzione id <-> soggetto_ruolo_id
    # =================================================================

    # Scopo: Risolve soggetto_ruolo_id da emittente_id (per metodi sub-resource).
    def get_soggetto_ruolo_id(self, emittente_id: int) -> int | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT soggetto_ruolo_id FROM anagrafiche.emittenti_fiscali WHERE id = %s",
                [emittente_id],
            )
            row = cursor.fetchone()
            return row[0] if row else None

    # Scopo: Restituisce la P.IVA del soggetto base (None se non valorizzata).
    #        Usato per validare che l'emittente fiscale sia legato a un soggetto
    #        con P.IVA valida (requisito legale per emissione fattura SDI).
    def get_soggetto_partita_iva(self, soggetto_id: str) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT partita_iva FROM anagrafiche.soggetti WHERE id = %s",
                [soggetto_id],
            )
            row = cursor.fetchone()
            if not row:
                return None
            piva = row[0]
            if isinstance(piva, str):
                piva = piva.strip()
                return piva or None
            return piva


# =================================================================
# Sotto-tabella: emittenti_fiscali_billing_account (mapping BA -> emittente)
# =================================================================


class EmittentiFiscaliBillingAccountRepository:
    """Accesso DB per il mapping BA -> emittente fiscale.

    Regole:
      - Il default globale e' il record con billing_account_id IS NULL e is_default = true.
      - Esiste al piu' UN default (UNIQUE INDEX su is_default WHERE is_default).
      - Ogni BA puo' essere mappato a un solo emittente (UNIQUE su billing_account_id).
      - is_default e billing_account_id sono vincolati da un CHECK: True+NULL oppure False+NOT NULL.
    """

    # Whitelist ORDER BY: chiave = `campo_sorgente` del catalogo
    # 'anagrafiche.emittente_billing_account', valore = espressione qualificata.
    _ORDER_COLS: dict[str, str] = {
        "billing_account_codice": "ba.codice",
        "billing_account_ragione_sociale": "s.ragione_sociale_completa",
        "id_fiscale_univoco": "s.id_fiscale_univoco_cf_piva",
        "is_default": "m.is_default",
        "data_insert": "m.data_insert",
    }

    # Scopo: Lista paginata dei collegamenti BA di un emittente, con search su
    #        ragione_sociale_completa, codice BA e id_fiscale_univoco_cf_piva.
    #        IN CONSULTAZIONE dal 2026-11-27 (D-T4-3, Tid §26.2): niente piu'
    #        motivo di rimozione per riga (la LATERAL su
    #        `script.fn_check_ba_cambio_emittente`), perche' nessuna riga si
    #        toglie.
    def list_by_emittente(
        self,
        emittente_soggetto_ruolo_id: int,
        *,
        search: str | None = None,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
        order_by: str = "billing_account_codice",
        order_dir: str = "asc",
    ) -> tuple[list[dict[str, Any]], int]:
        order_col = (
            colonna_ordinamento(order_by, self._ORDER_COLS)
            or self._ORDER_COLS["billing_account_codice"]
        )
        direction = sql_order_direction_lista(
            order_by, order_dir, colonne=self._ORDER_COLS, default=order_col,
        )
        tiebreak_dir = sql_tiebreak_direction(direction)
        # Default-first e' il prefisso fisso dell'ordinamento (la riga default
        # in testa qualunque colonna si ordini). Se pero' l'operatore ordina
        # PROPRIO per is_default — colonna del catalogo, `ordinabile=t` — il
        # prefisso vincerebbe sempre sulla direzione scelta (freccia che non
        # ordina): in quel caso l'unica chiave e' la sua, con la sua direzione.
        order_prefix = "" if order_col == "m.is_default" else "m.is_default DESC, "
        conditions: list[str] = ["m.emittente_soggetto_ruolo_id = %s"]
        params: list[Any] = [emittente_soggetto_ruolo_id]
        add_ricerca_full_condition(conditions, params, search, _RICERCA_EMITTENTE_BA)
        sql = f"""
            SELECT m.id,
                   m.billing_account_id,
                   m.is_default,
                   ba.codice                   AS billing_account_codice,
                   s.ragione_sociale_completa   AS billing_account_ragione_sociale,
                   s.id_fiscale_univoco_cf_piva AS id_fiscale_univoco,
                   m.data_insert,
                   m.data_update,
                   COUNT(*) OVER ()            AS total_count
              FROM anagrafiche.emittenti_fiscali_billing_account m
              LEFT JOIN anagrafiche.billing_account ba ON ba.id = m.billing_account_id
              LEFT JOIN anagrafiche.soggetti_ruoli sr  ON sr.id = ba.soggetto_ruolo_id
              LEFT JOIN anagrafiche.soggetti s         ON s.id  = sr.soggetto_id
             WHERE {" AND ".join(conditions)}
             ORDER BY {order_prefix}{order_col} {direction}, m.id {tiebreak_dir}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        rows, total = fetch_paged_with_total(sql, params, offset=offset)
        return rows, total

    # Scopo: Rende l'emittente l'azienda PREDEFINITA (la riga
    #        `billing_account_id` NULL, `is_default`): l'azienda in cui nascono i
    #        billing account creati senza sessione. La riga si SPOSTA, non si
    #        cancella e ricrea: il DB rifiuta la cancellazione di ogni
    #        collegamento, anche questo (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`: «la
    #        predefinita si cambia modificandola», giro 6). Ritorna l'id della
    #        riga, None se la predefinita non c'e'.
    # ⛔ Niente INSERT di ripiego: appena esiste un emittente la predefinita e'
    #    obbligatoria (la porta il bootstrap del primo emittente, e
    #    `trgfn_emittenti_fiscali_default_guard` la esige al COMMIT), quindi
    #    «non c'e'» e' uno stato che il modello esclude. Crearla qui rifarebbe
    #    in silenzio il lavoro del bootstrap; il None lo fa dire al service.
    def imposta_predefinita(self, emittente_soggetto_ruolo_id: int) -> int | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                UPDATE anagrafiche.emittenti_fiscali_billing_account
                   SET emittente_soggetto_ruolo_id = %s
                 WHERE is_default
                RETURNING id
                """,
                [emittente_soggetto_ruolo_id],
            )
            row = cursor.fetchone()
        return None if row is None else int(row[0])

    # Scopo: Riepilogo dei mapping per un emittente, indipendente da paginazione/search.
    #        Usato dal FE per disabilitare il pulsante "default" senza dipendere dalla
    #        pagina corrente: vedi analisi-refactor.frontend-amm-software (A8/C3).
    #        ⭐ `emittente_con_data_ritiro` (giro T12, D-T12-4 (1)): il gestore globale
    #        non si sposta su un'azienda ritirata (oggi o con una data futura:
    #        la data e il gestore non stanno sulla stessa azienda), e il
    #        pulsante si spegne prima del rifiuto del DB. Il predicato e' quello
    #        del guard: una data di ritiro scritta, `obsoleto_dal IS NOT NULL`.
    #        ⚠️ Dal giro T12 la query parte dall'AZIENDA, non dai collegamenti:
    #        senza l'azienda non torna nessuna riga (prima i COUNT ne davano
    #        sempre una). `None` = azienda che non c'e', e il service la dice 404.
    def summary_by_emittente(
        self,
        emittente_soggetto_ruolo_id: int,
    ) -> dict[str, Any] | None:
        sql = """
            SELECT
                (SELECT COUNT(*) FILTER (WHERE is_default)
                   FROM anagrafiche.emittenti_fiscali_billing_account
                  WHERE emittente_soggetto_ruolo_id = ef.soggetto_ruolo_id) AS default_count,
                (SELECT COUNT(*) FILTER (WHERE NOT is_default)
                   FROM anagrafiche.emittenti_fiscali_billing_account
                  WHERE emittente_soggetto_ruolo_id = ef.soggetto_ruolo_id) AS specifici_count,
                ef.obsoleto_dal IS NOT NULL                            AS con_data_ritiro
              FROM anagrafiche.emittenti_fiscali ef
             WHERE ef.soggetto_ruolo_id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [emittente_soggetto_ruolo_id])
            row = cursor.fetchone()
            if row is None:
                return None
            return {
                "has_default": bool(row[0]),
                "count_specifici": int(row[1]),
                "emittente_con_data_ritiro": bool(row[2]),
            }


# =================================================================
# Sotto-tabella: emittenti_fiscali_utilities (le utility che l'azienda gestisce)
# =================================================================


# I parametri d'importo della riga, tutti facoltativi: NULL = valgono la policy
# dell'azienda e i valori di sistema (`anagrafiche.fn_parametri_importo_utility`).
# ⛔ `attivo` non c'e' (2026-11-27, brief-db-utility-gestite-dall-emittente
#    D-U-11): la riga non ha uno stato suo. Dal giro T12 (2026-11-29, D-U-14 a)
#    la colonna e il suo CHECK non esistono piu' nemmeno a DB. L'utility si
#    toglie all'azienda cancellando la riga (D-U-9).
UTILITIES_PARAMETRI: frozenset[str] = frozenset({
    "minimo_soglia_min",
    "minimo_soglia_max",
    "arrotondamento_importi_dec",
    "metodo_arrotondamento_importi",
})
# Il segno `aperta_iscrizione` (brief-db-accessi-area-clienti §5.15.16 punto 9,
# 2026-12-08): l'azienda apre l'utility a chi si iscrive da se'. Sta sulla riga
# ma NON e' un parametro d'importo: e' NOT NULL (default false), non ha un
# valore «di sistema» da ereditare, e il «togli i parametri» non lo tocca.
# Un'utility che chiede il PDP non si apre: lo rifiuta il guard del DB
# (`E_UTILITY_PDP_NON_APRIBILE`, campo `aperta_iscrizione`).
# `aperta_negozio` (brief-negozio-area-clienti G-10, 2026-12-30): su
# quell'utility l'azienda ha il negozio dell'area clienti. Stessa natura, ma
# ⛔ nessun guard sul PDP: il negozio serve anche chi ha il contatore.
UTILITIES_SEGNI: frozenset[str] = frozenset({"aperta_iscrizione", "aperta_negozio"})
UTILITIES_UPDATE_ALLOWED: frozenset[str] = UTILITIES_PARAMETRI | UTILITIES_SEGNI


class EmittentiFiscaliUtilitiesRepository:
    """Accesso DB alle utility che un'azienda (emittente fiscale) gestisce.

    Modello (brief-db-utility-gestite-dall-emittente, 2026-11-27): una riga =
    l'azienda GESTISCE l'utility e tratta solo quelle; i parametri d'importo
    sulla stessa riga sono facoltativi. Vincoli, tutti del DB:
      - UNIQUE (emittente_soggetto_ruolo_id, utility_id); le due colonne sono
        ferme (`E_UTILITY_GESTITA_IMMUTABILE`, dal 2026-12-14; prima
        `E_CODICE_NON_MODIFICABILE`)
      - la riga nasce solo sotto un emittente acceso e non ritirato
        (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`, giro T12) e su un'utility che la
        matrice `config.utilities_tipi_ruolo` ammette per `EF` (fail-closed)
      - la cancellazione e' rifiutata (`23503`, FK `*_utility_gestita`) finche'
        un billing account o un documento usa la coppia
    """

    # Scopo: Le utility dell'azienda come le vede il drawer «Gestisci utilities»:
    #        TUTTE quelle che la matrice ammette oggi per l'emittente fiscale,
    #        gestite o no. ⭐ La regola (ammesse, gestita, parametri effettivi)
    #        e' del BB del DB `anagrafiche.fn_utilities_emittente`, sede unica
    #        (R-2 del brief): fino al 2026-11-27 la riscriveva qui una copia
    #        applicativa (`LookupRepository.list_entity_utility_matrix`, ritirata).
    #        Della riga si leggono in piu' i valori SCRITTI, che il form modifica:
    #        il BB da' gli effettivi, e un NULL scritto («vale il sistema») e un
    #        valore uguale a quello di sistema non sono la stessa cosa.
    def list_by_emittente(self, emittente_soggetto_ruolo_id: int) -> list[dict[str, Any]]:
        sql = """
            SELECT b.utility_id,
                   b.codice                          AS utility_codice,
                   b.descrizione                     AS utility_descrizione,
                   b.gestita,
                   b.riga_id                         AS record_id,
                   b.personalizzata,
                   COALESCE(e.aperta_iscrizione, false) AS aperta_iscrizione,
                   COALESCE(e.aperta_negozio, false) AS aperta_negozio,
                   e.minimo_soglia_min,
                   e.minimo_soglia_max,
                   e.arrotondamento_importi_dec,
                   e.metodo_arrotondamento_importi,
                   b.minimo_soglia_min               AS effettivo_minimo_soglia_min,
                   b.minimo_soglia_max               AS effettivo_minimo_soglia_max,
                   b.arrotondamento_importi_dec      AS effettivo_arrotondamento_importi_dec,
                   b.metodo_arrotondamento_importi   AS effettivo_metodo_arrotondamento_importi
              FROM anagrafiche.fn_utilities_emittente(%s) b
              LEFT JOIN anagrafiche.emittenti_fiscali_utilities e ON e.id = b.riga_id
             ORDER BY b.descrizione, b.utility_id
        """
        # ⚠️ L'ORDER BY sta QUI: quello interno al BB non vale per la query che
        #    lo legge (il JOIN puo' riordinare). Per descrizione, come la combo
        #    e come la matrice ritirata (2026-11-28, /verifica).
        with connection.cursor() as cursor:
            cursor.execute(sql, [emittente_soggetto_ruolo_id])
            return rows_to_list(cursor)

    # Scopo: Attiva l'utility per l'azienda (inserisce la riga). I parametri
    #        sono facoltativi: quelli a None si omettono e restano NULL.
    def create_record(
        self,
        *,
        emittente_soggetto_ruolo_id: int,
        utility_id: int,
        parametri: dict[str, Any] | None = None,
    ) -> int:
        # BB `execute_dynamic_insert`: `skip_none=True` omette i parametri vuoti.
        riga = execute_dynamic_insert(
            "anagrafiche.emittenti_fiscali_utilities",
            {
                "emittente_soggetto_ruolo_id": emittente_soggetto_ruolo_id,
                "utility_id": utility_id,
                **(parametri or {}),
            },
            allowed=UTILITIES_UPDATE_ALLOWED | {"emittente_soggetto_ruolo_id", "utility_id"},
            skip_none=True,
        )
        return riga["id"]

    # Scopo: Aggiorna campi editabili (delta update). utility_id e' immutabile (PK logica).
    #        BB `execute_dynamic_update` (2026-09-26): whitelist RIGIDA
    #        `UTILITIES_UPDATE_ALLOWED`, le chiavi le valida prima il service.
    def update_record(self, record_id: int, data: dict[str, Any]) -> bool:
        # Ogni parametro e' facoltativo: la stringa vuota e' «nessun valore».
        clean = {
            k: (None if isinstance(v, str) and not v.strip() else v)
            for k, v in data.items()
        }
        return execute_dynamic_update(
            "anagrafiche.emittenti_fiscali_utilities", record_id, clean,
            allowed=UTILITIES_UPDATE_ALLOWED,
        )

    # Scopo: Toglie l'utility all'azienda (cancella la riga). Il DB la rifiuta
    #        (`23503`) finche' un billing account o un documento la usa (D-U-9).
    def delete_record(self, record_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "DELETE FROM anagrafiche.emittenti_fiscali_utilities WHERE id = %s",
                [record_id],
            )
            return cursor.rowcount > 0

    # Scopo: Verifica appartenenza del record all'emittente atteso (sicurezza sub-resource).
    def belongs_to_emittente(self, record_id: int, emittente_soggetto_ruolo_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT 1 FROM anagrafiche.emittenti_fiscali_utilities
                 WHERE id = %s AND emittente_soggetto_ruolo_id = %s
                """,
                [record_id, emittente_soggetto_ruolo_id],
            )
            return cursor.fetchone() is not None




class EmittentiFiscaliPorteRepository:
    """Le porte di un'azienda (`anagrafiche.emittenti_fiscali_porte`).

    Gli indirizzi (un host, o un host piu' un percorso) da cui entrano i
    clienti dell'azienda: il login del portale sceglie le vesti CLIENTE
    dall'azienda della porta (`script.fn_vesti_della_porta`). L'applicazione
    la LEGGE; la scrivono solo i verbi del super admin
    (`anagrafiche.fn_crea_porta_emittente`, `anagrafiche.fn_modifica_porta_emittente`),
    che portano l'indirizzo nelle sue due forme e rifiutano quello non valido
    o gia' di un'altra porta. Una porta non si cancella: si spegne
    (brief-db-accessi-area-clienti §5.10.5, punto 3, 2026-12-04).
    ⭐ Le due forme dello stesso indirizzo (§5.14, D-PO-1): `url` e' quello
    pubblico, che il super admin scrive e che va nei link; `indirizzo` e' la
    chiave del confronto, che ne deriva. ⛔ Il verbo di modifica riceve
    l'`url`: rimandargli la chiave riscriverebbe l'url senza `www.` e senza la
    porta TCP.
    """

    # Scopo: La pagina della lista `anagrafiche.emittenti_fiscali_porte` (116,
    #        brief-db-accessi-area-clienti §5.14.6 punto 2): le porte
    #        dell'azienda, accese e spente, con ricerca e ordinamento dal
    #        catalogo. Senza ordinamento chiesto, per chiave (il preset).
    def list_by_emittente(
        self,
        emittente_soggetto_ruolo_id: int,
        *,
        search: str | None = None,
        order_by: str | None = None,
        order_dir: str | None = None,
        limit: int,
        offset: int,
    ) -> tuple[list[dict[str, Any]], int]:
        safe_limit, safe_offset = limiti_pagina(limit, offset)
        conditions = ["p.emittente_soggetto_ruolo_id = %s"]
        params: list[Any] = [emittente_soggetto_ruolo_id]
        add_ricerca_full_condition(conditions, params, search, _RICERCA_PORTE, alias="p")
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=PORTE_ORDER_COLUMNS, default="p.indirizzo", tiebreak="p.id",
        )
        sql = f"""
            SELECT p.id, p.url, p.indirizzo, p.principale, p.attivo,
                   p.data_insert, p.data_update,
                   COUNT(*) OVER () AS total_count
              FROM anagrafiche.emittenti_fiscali_porte p
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608 — WHERE dal BB add_ricerca_full_condition, ORDER BY da whitelist PORTE_ORDER_COLUMNS
        return fetch_paged_with_total(sql, [*params, safe_limit, safe_offset])

    # Scopo: Una porta dell'azienda, o None se non c'e' o e' di un'altra.
    #        Serve al service prima del verbo di modifica, che su un id
    #        sconosciuto risponde come a una chiamata sbagliata, non con un 404,
    #        e che vuole url e stato anche quando la modifica ne cambia uno solo.
    def get_porta(self, porta_id: int, emittente_soggetto_ruolo_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT id, url, indirizzo, principale, attivo
                  FROM anagrafiche.emittenti_fiscali_porte
                 WHERE id = %s AND emittente_soggetto_ruolo_id = %s
                """,
                [porta_id, emittente_soggetto_ruolo_id],
            )
            return row_to_dict(cursor)

    # Scopo: Apre una porta accesa dell'azienda; ritorna l'id. L'indirizzo
    #        passa com'e': le due forme le decide il DB, e la prima porta
    #        dell'azienda nasce principale.
    def crea_porta(self, emittente_soggetto_ruolo_id: int, indirizzo: str) -> int:
        return int(esegui_verbo(
            "SELECT anagrafiche.fn_crea_porta_emittente(%s::bigint, %s::text)",
            [emittente_soggetto_ruolo_id, indirizzo],
        ))

    # Scopo: Corregge l'indirizzo di una porta, la accende o la spegne, ne
    #        decide il titolo di principale: il verbo vuole indirizzo e stato;
    #        `principale` None lascia il titolo com'e'.
    def modifica_porta(
        self, porta_id: int, indirizzo: str, attivo: bool, principale: bool | None,
    ) -> None:
        esegui_verbo(
            "SELECT anagrafiche.fn_modifica_porta_emittente("
            "%s::bigint, %s::text, %s::boolean, %s::boolean)",
            [porta_id, indirizzo, attivo, principale],
        )
