# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository per gestione soggetti (PF/PG/ENTE).
#        CRUD soggetti, contatti, indirizzi soggetto, ruoli.
#        Accesso DB-first via cursor e funzioni PostgreSQL.
# ------------------------------------------------------------

from __future__ import annotations

import json
from datetime import date
from typing import Any

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    coerce_jsonb_dict,
    fetchone_scalar,
    jsonb_out,
    pattern_contiene,
    RicercaFull,
    add_ricerca_full_condition,
    sql_order_clause,
    fetch_paged_with_total,
    row_to_dict,
    rows_to_list,
    soglia_ricerca,
)
from apps.anagrafiche.db._helpers import (
    COLONNE_COPIA,
    COLONNE_INDIRIZZO_RESOLVED,
    JOIN_COPIA_SOGGETTO,
)
from apps.core.db.lookup_repository import SQL_TIPI_SOGGETTO_DETTAGLIO
from apps.core.db.parameter_repository import ParameterRepository
from apps.core.db.sql_write_helpers import execute_dynamic_update, sql_set_clause

from django.db import connection


# Whitelist colonne ammesse per ORDER BY: chiave = campo_sorgente inviato dal
# client, valore = espressione SQL qualificata. Qualificata perche' la lista
# joina tre tabelle che hanno tutte i campi audit: un `data_insert` nudo in
# ORDER BY sarebbe ambiguo (soggetti / tipi_soggetto_dettaglio / tipi_soggetto).
# `tipo_descrizione` resta nudo: e' un alias di output della SELECT.
#
# L'identificativo fiscale a video e' SEMPRE `id_fiscale_univoco_cf_piva` (la
# colonna GENERATED che sceglie fra CF e P.IVA): il catalogo la espone con
# `codice = 'codice_fiscale'` ma `campo_sorgente = id_fiscale_univoco_cf_piva`,
# ed e' il secondo che il frontend invia come sortField. `codice_fiscale` e
# `partita_iva` NON stanno qui: nudi non arrivano mai dalla lista, e tenerli
# reintrodurrebbe la chiave logica che il presidio vieta.
_SOGGETTI_ORDER_COLS: dict[str, str] = {
    "codice": "s.codice",
    "ragione_sociale_completa": "s.ragione_sociale_completa",
    "id_fiscale_univoco_cf_piva": "s.id_fiscale_univoco_cf_piva",
    "tipo_descrizione": "tipo_descrizione",
    "data_insert": "s.data_insert",
    # R-B7-1 del brief-db-accessi-area-clienti (2026-12-08).
    "da_verificare": "s.da_verificare",
}

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo (`add_ricerca_full_condition`).
# ⭐ L'id fiscale univoco e non CF e P.IVA separati (Tid, 2026-09-23): come
#    fornitori, clienti ed emittenti. Fino al 2026-09-24 la ricerca era scritta
#    a mano qui e cercava `codice_fiscale` e `partita_iva` nudi.
#    Nessun termine si perde: la colonna GENERATED porta `cf || ' ' || piva`
#    quando i due differiscono, altrimenti quello che c'e'.
_RICERCA_SOGGETTI = RicercaFull(
    "anagrafiche.soggetti", ("ragione_sociale_completa", "id_fiscale_univoco_cf_piva"),
)

# Scopo: clausola scope emittente sul ruolo CL (regola del 2: usata dalle
#        etichette qui sotto e da search_ruoli_lookup). Un ruolo CL
#        e' visibile a un operatore scoped solo se il soggetto ha un cliente il
#        cui BA e' visibile per i suoi emittenti. Richiede alias `sr`
#        (soggetti_ruoli) e `tr` (tipi_ruoli) nel contesto chiamante.
#        2 parametri posizionali: emittente_ids, emittente_ids (NULL = bypass).
# ⛔ «BA visibile» lo decide la composizione della policy dei BA —
#    `script.fn_scope_ef_perimetro` sopra `script.fn_get_ba_emittente_sr_id` —
#    come `billing_account_repository` e `istanze_utility_repository` (dal
#    2026-12-24; prima `script.fn_check_ba_visible_for_emittenti`, B-12).
# ⚠️ Il ramo `IS NULL` davanti NON e' il «tutti» del perimetro riscritto a
#    mano: dice che chi non ha restrizioni vede anche il ruolo CL SENZA
#    cliente, che la EXISTS da sola escluderebbe. Fino
#    al 2026-09-13 la regola stava qui INLINE — «mapping specifico, altrimenti
#    default se il BA non ha mapping» — in TRE copie (questa e una ricopiata
#    dentro la jsonb_agg di list_soggetti): dal changeSet `20260913-01` (D13)
#    la regola del DB ha tre livelli (in sessione un BA senza legame e'
#    dell'operatore che sta agendo) e le copie sarebbero rimaste alla vecchia,
#    in silenzio. Una regola, un posto: brief-db-ba-riserva-emittente-operatore-d13 §6.2.
# ⚠️ Il `JOIN billing_account` RESTA anche se la fn riceve l'id: `clienti` e
#    `billing_account` hanno entrambe la RLS e i filtri si sommano (api.md
#    §Enforcement RLS) — togliere il JOIN toglierebbe un cancello in silenzio.
_RUOLO_CL_SCOPE_SQL = """(
                 %s::bigint[] IS NULL
                 OR tr.codice_interno != 'CL'
                 OR EXISTS (
                     SELECT 1
                       FROM anagrafiche.clienti cl
                       JOIN anagrafiche.billing_account ba
                         ON ba.id = cl.billing_account_id
                      WHERE cl.soggetto_ruolo_id = sr.id
                        AND script.fn_scope_ef_perimetro(
                              %s::bigint[], script.fn_get_ba_emittente_sr_id(ba.id))
                 )
               )"""

# Scopo: i ruoli che si MOSTRANO come etichette di un soggetto (lista e scheda):
#        il ruolo CL con la clausola qui sopra, e i ruoli che sono una riga per
#        azienda, il fornitore e il reseller, solo a chi vede una loro riga
#        (Tid, 2026-12-27, brief-db-fornitore-per-azienda §9.6): l'etichetta non
#        dice a un'azienda da chi compra un'altra. Stessi alias e parametri.
#        La riga la dice `vw_soggetti_ruoli_stato` (security_invoker: vale la
#        RLS di fornitori e reseller): `attivo` NULL = non c'e' o non si vede.
# ⛔ Non nei lookup dei ruoli (pratica, destinatario del DDT): li' il ruolo si
#    sceglie, e gli altri ruoli si vedono da ogni emittente (guida
#    soggetti-e-ruoli-anagrafici).
_RUOLO_ETICHETTA_SCOPE_SQL = f"""(
                 {_RUOLO_CL_SCOPE_SQL}
                 AND (
                     %s::bigint[] IS NULL
                     OR tr.codice_interno NOT IN ('FO', 'RE')
                     OR EXISTS (
                         SELECT 1
                           FROM anagrafiche.vw_soggetti_ruoli_stato st
                          WHERE st.soggetto_ruolo_id = sr.id
                            AND st.attivo IS NOT NULL
                     )
                 )
               )"""  # noqa: S608 — solo costanti del modulo, valori come parametri

# Scopo: il soggetto non e' quello di un processo automatico (regola del 2:
#        lista e dettaglio dei soggetti). Senza natura, si mostra per
#        completarlo; ma il soggetto di un processo non ha natura per scelta
#        (il suo ruolo ha `config.tipi_ruoli.natura_richiesta = false`), non e'
#        un'anagrafica e non ha niente da completare (D-R-36/D-R-37 di
#        brief-db-reseller §6.6.11). Richiede l'alias `s` (soggetti).
# ⚠️ Chi una natura ce l'ha si vede sempre, qualunque ruolo abbia.
# ⛔ Mai il codice del ruolo: quale ruolo non chiede la natura lo dice il flag.
_SOGGETTO_NON_DI_PROCESSO_SQL = """(
                 s.tipo_soggetto_dettaglio_id IS NOT NULL
                 OR NOT EXISTS (
                     SELECT 1
                       FROM anagrafiche.soggetti_ruoli sr_np
                       JOIN config.tipi_ruoli tr_np ON tr_np.id = sr_np.tipo_ruolo_id
                      WHERE sr_np.soggetto_id = s.id
                        AND NOT tr_np.natura_richiesta
                 )
               )"""

# Scopo: le forniture del ruolo per le righe lookup contesto pratica (search +
#        restore by-id ne condividono la proiezione): conteggio dei billing
#        account del ruolo + il BA «unico» derivabile (id/codice valorizzati
#        SOLO se il conteggio e' 1 — il form non chiede niente). Il BA e' il
#        cliente a grana fine di cui la pratica parla (D-9 di
#        brief-db-istanza-nasce-col-ba): un ruolo CLIENTE ne ha uno per ogni
#        coppia (istanza, utility).
#        Perimetro per riga:
#        - riga con ruolo: i BA di quel ruolo (`ba.soggetto_ruolo_id`), con o
#          senza la riga cliente — coerente col filtro `soggetto_ruolo_id` del
#          lookup istanze. Per i ruoli non-CL il conteggio e' 0;
#        - riga "senza ruolo" ({sr_ref} NULL): 0. Un BA e' sempre di un ruolo e
#          la pratica lo accetta solo dal suo ruolo (regola 5,
#          E_PRATICHE_BA_NON_COERENTE); e un soggetto senza ruoli non ha
#          istanze (D-3: il ruolo CLIENTE nasce con la prima).
#        ⚠️ Fino al 2026-10-08 si contavano le ISTANZE legate al ruolo via
#        `clienti`: un ruolo col BA e senza la riga cliente (la fase del
#        preventivo) risultava senza forniture, e un'istanza con due utility
#        contava uno.
#        `{sr_ref}` = espressione del contesto chiamante ("sr.id",
#        "m.soggetto_ruolo_id", "NULL::bigint"). Da usare come
#        `LEFT JOIN LATERAL {tpl} forn ON true` + `_FORNITURE_SELECT`.
_FORNITURE_LATERAL_TPL = """(
                   SELECT COUNT(*)::int AS n_billing_account,
                          MAX(ba.id) AS _unico_id,
                          MAX(ba.codice) AS _unico_codice
                     FROM anagrafiche.billing_account ba
                    WHERE ba.soggetto_ruolo_id = {sr_ref}
               )"""

_FORNITURE_SELECT = """forn.n_billing_account,
       CASE WHEN forn.n_billing_account = 1 THEN forn._unico_id END AS billing_account_unico_id,
       CASE WHEN forn.n_billing_account = 1 THEN forn._unico_codice END AS billing_account_unico_codice"""

# ⛔ `MIN_SEARCH_LENGTH_SOGGETTI` non c'e' piu' (2026-09-26, brief-db-be-fe-
#    ricerca-soglia-per-lista §6 b, decisione di Tid): la soglia del resolver
#    soggetti e' quella del catalogo della lista che interroga — vedi
#    `get_config_resolver`.


# Whitelist delle colonne SCRIVIBILI dagli update (BB `sql_write_helpers`,
# politica RIGIDA dal 2026-09-26: una colonna fuori lista e' `RuntimeError`).
# ⚠️ Sono il perimetro del REPOSITORY, non il contratto dell'operatore: le
#    chiavi del payload le valida prima `SoggettiService` (400), che parte da
#    qui e puo' restringere.
SOGGETTO_UPDATE_COLS: frozenset[str] = frozenset({
    "cognome", "nome", "ragione_sociale", "codice_fiscale",
    "partita_iva", "sesso", "data_nascita", "comune_id",
    # I0/D8 (2026-08-29): regime fiscale della controparte.
    "split_payment", "cliente_pa",
    # La natura di dettaglio (2026-10-10, brief-db-dati-fiscali-e-societari-del-
    # soggetto §8.3): il drawer la offriva in modifica, ma fino a quel giorno la chiave non era nel
    # contratto e il cambio non arrivava mai al DB. Cosa la natura nuova
    # ammette (flag PA/split, forma giuridica, titoli IVA) lo giudicano i guard.
    "tipo_soggetto_dettaglio_id",
    # Lo stato (2026-12-08, brief-db-accessi-area-clienti §5.15.16 punto 8,
    # Q-BE-B8-1): fa parte dell'identificativo fiscale, e si corregge con CF e
    # P.IVA dentro la finestra. Chi puo' cambiarlo lo decide il guard del DB
    # (`trgfn_soggetti_guard_id_fiscale_immutabile`), che il form legge da
    # `non_editable_fields`.
    "stato_id",
})
# Alias frontend → colonna DB accettati da `update_soggetto`.
SOGGETTO_UPDATE_ALIAS: dict[str, str] = {"comune_nascita_id": "comune_id"}
# Il contrario, per gli errori: la colonna che il DB nomina, sulla chiave del
# corpo e del form (`campi_payload` di `translate_db_errors` e
# `campi_db_sul_corpo`). Il guard del codice fiscale nomina `comune_id`.
CAMPI_PAYLOAD_SOGGETTO: dict[str, str] = {col: chiave for chiave, col in SOGGETTO_UPDATE_ALIAS.items()}
# La riga di un contatto nella lista del RUOLO (alias `c` = contatti, `tc` =
# tipi_contatti): `utility_codice` e' la utility dell'istanza del contatto, dai
# dati precontrattuali o dal billing account.
_COLONNE_CONTATTO_RUOLO = """
    c.id, c.nominativo, c.email, c.telefono, c.cellulare,
    c.pec, c.note, c.tipo_contatto_id,
    tc.descrizione AS tipo_contatto_descrizione,
    c.unita_organizzativa_id, c.istanza_utility_id, c.is_default,
    (SELECT u.codice FROM config.utilities u
      WHERE u.id = COALESCE(
        (SELECT idp.utility_id FROM anagrafiche.istanze_dati_precontrattuali idp
          WHERE idp.istanza_utility_id = c.istanza_utility_id LIMIT 1),
        (SELECT ba.utility_id FROM anagrafiche.billing_account ba
          WHERE ba.istanza_utility_id = c.istanza_utility_id LIMIT 1)
      )) AS utility_codice"""
CONTATTO_UPDATE_COLS: frozenset[str] = frozenset({
    "nominativo", "email", "telefono", "cellulare", "pec",
    "tipo_contatto_id", "unita_organizzativa_id", "note",
})
INDIRIZZO_RUOLO_UPDATE_COLS: frozenset[str] = frozenset({
    "tipo_indirizzo_id", "istanza_utility_id", "indirizzo_dettaglio_id",
    "indirizzo_libero", "stato_id", "comune_id", "codice_postale_id",
    "administrative_area", "locality", "sublocality", "postal_code",
})

# BB (regola del 2, 2026-10-22, brief-db-dati-societari-in-creazione §6): la
# sezione «dati societari» come parametri nominati, con i cast agli enum. La
# passano TRE funzioni DB con gli STESSI nomi: il verbo
# `fn_scrivi_dati_societari` e le due porte di creazione `fn_crea_soggetto_pg`
# e `fn_crea_soggetto_pf` (dal `20261020-02/-03`). Fino a quel giorno il binding
# era scritto in due copie, e la DI ne avrebbe aggiunta una terza.
# ⚠️ Stato intero: una chiave assente vale NULL. Socio unico e liquidazione a
#    NULL valgono il default di `config.parameters`, risolto dal DB.
_DATI_SOCIETARI_CAST: dict[str, str] = {
    "forma_giuridica_id": "", "id_prov_iscri_rea": "", "iscrizione_rea": "",
    "capitale_sociale": "",
    "socio_unico": "::anagrafiche.socio_unico_enum",
    "liquidazione": "::anagrafiche.liquidazione_enum",
    "destinatario_fe": "", "pec_fatturazione": "", "codice_sdi": "",
    "data_costituzione": "::date",
}
# Le chiavi della sezione: il contratto da cui parte il service.
DATI_SOCIETARI_COLS: frozenset[str] = frozenset(_DATI_SOCIETARI_CAST)
_SQL_PARAMETRI_DATI_SOCIETARI = ",\n".join(
    f"p_{col} := %s{cast}" for col, cast in _DATI_SOCIETARI_CAST.items()
)


# Scopo: i valori della sezione, nell'ordine di `_SQL_PARAMETRI_DATI_SOCIETARI`.
#        `None` = nessuna sezione: tutti NULL.
def _parametri_dati_societari(dati_societari: dict[str, Any] | None) -> list[Any]:
    ds = dati_societari or {}
    return [ds.get(col) for col in _DATI_SOCIETARI_CAST]


# Le colonne del contatto appena creato che il repository restituisce: le
# stesse della RETURNING che c'era prima della madre (2026-10-18).
_CONTATTO_CREATO_COLS: tuple[str, ...] = (
    "id", "nominativo", "email", "telefono", "cellulare", "pec",
    "tipo_contatto_id", "unita_organizzativa_id", "note",
    "soggetto_ruolo_id", "istanza_utility_id",
)

# Le colonne dell'indirizzo di ruolo appena creato che il repository
# restituisce: la chiave, il ruolo e le colonne scrivibili (la stessa
# whitelist dell'update), forma estera compresa (2026-10-19).
_INDIRIZZO_RUOLO_CREATO_COLS: tuple[str, ...] = (
    "id", "soggetto_ruolo_id", *sorted(INDIRIZZO_RUOLO_UPDATE_COLS),
)


class SoggettiRepository:
    """Accesso DB per soggetti, contatti, indirizzi soggetto, ruoli."""

    # =================================================================
    # Lista e dettaglio soggetti
    # =================================================================

    # Scopo: Lista paginata soggetti con la ricerca libera del catalogo
    #        (`_RICERCA_SOGGETTI`) e filtro per tipo_soggetto_dettaglio_id.
    #        Il soggetto senza natura c'e', con le tre colonne della natura a
    #        NULL: va visto per completarlo (fino al 2026-12-21 la JOIN lo
    #        nascondeva). Fuori resta quello di un processo automatico.
    def list_soggetti(
        self, *, search: str | None = None,
        tipo_soggetto_dettaglio_id: int | None = None,
        da_verificare: bool | None = None,
        emittente_ids: list[int] | None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str = "ragione_sociale_completa", order_dir: str = "asc",
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=_SOGGETTI_ORDER_COLS,
            default=_SOGGETTI_ORDER_COLS["ragione_sociale_completa"],
            tiebreak="s.id",
        )
        # ⚠️ I tre parametri dello scope dei ruoli stanno nella SELECT (la
        #    subquery dei badge), quindi PRIMA di quelli del WHERE.
        params: list[Any] = [emittente_ids, emittente_ids, emittente_ids]
        conditions: list[str] = [
            "(%s::bigint IS NULL OR s.tipo_soggetto_dettaglio_id = %s)",
            "(%s::boolean IS NULL OR s.da_verificare = %s)",
            _SOGGETTO_NON_DI_PROCESSO_SQL,
        ]
        params.extend([
            tipo_soggetto_dettaglio_id, tipo_soggetto_dettaglio_id,
            da_verificare, da_verificare,
        ])
        # ⚠️ Sotto la soglia della lista (catalogo) il termine non filtra: fino al
        #    2026-09-24 la ricerca scritta a mano filtrava da un carattere.
        add_ricerca_full_condition(conditions, params, search, _RICERCA_SOGGETTI, alias="s")
        sql = f"""
            SELECT s.id, s.codice, s.ragione_sociale_completa, s.codice_fiscale,
                   s.partita_iva, s.id_fiscale_univoco_cf_piva,
                   s.cognome, s.nome, s.ragione_sociale,
                   s.da_verificare,
                   tsd.descrizione AS tipo_descrizione,
                   tsd.id AS tipo_soggetto_dettaglio_id,
                   ts.natura_soggetto,
                   (SELECT COALESCE(jsonb_agg(jsonb_build_object(
                       'soggetto_ruolo_id', sr.id,
                       'codice', tr.codice_interno,
                       'descrizione', tr.descrizione
                   ) ORDER BY tr.descrizione), '[]'::jsonb)
                    FROM anagrafiche.soggetti_ruoli sr
                    JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
                   WHERE sr.soggetto_id = s.id
                     AND {_RUOLO_ETICHETTA_SCOPE_SQL}
                   ) AS ruoli,
                   COUNT(*) OVER () AS total_count
              FROM anagrafiche.soggetti s
              LEFT JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = s.tipo_soggetto_dettaglio_id
              LEFT JOIN config.tipi_soggetto ts ON ts.id = tsd.tipo_soggetto_id
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        # ⚠️ Nessun conteggio di ripiego scritto a parte: i parametri dello scope
        #    stanno nella SELECT (prima di quelli del WHERE), e un conteggio
        #    senza SELECT dovrebbe sapere quanti sono — un `params[2:]` che si
        #    disallinea in silenzio al primo parametro in piu' dello scope. Il
        #    BB rilegge la stessa query con `LIMIT 1 OFFSET 0`.
        results, total_count = fetch_paged_with_total(sql, params, offset=offset)
        # `ruoli` (jsonb_agg) arriva decodificato dal lettore comune; il NULL
        # diventa lista vuota.
        for r in results:
            if r.get("ruoli") is None:
                r["ruoli"] = []
        return results, total_count

    # Scopo: Il codice fiscale proposto dai dati della persona, dalla sede unica
    #        dell'algoritmo (`script.fn_codice_fiscale_calcolato`, 8-bis del
    #        brief-db-accessi-area-clienti §5.15.17): le quattro parti e il
    #        carattere di controllo. Un dato che manca o non va e' un rifiuto
    #        `E_CF_CALCOLO_*` col campo (le colonne del soggetto: `comune_id`
    #        per il luogo); il chiamante lo porta sulle chiavi del corpo.
    # ⚠️ Rende il codice BASE: l'omocodia la assegna l'Agenzia delle entrate, e
    #    il duplicato lo dice il referto e, al salvataggio, il vincolo.
    def codice_fiscale_calcolato(
        self, *, cognome: str | None, nome: str | None, data_nascita: date | None,
        sesso: str | None, comune_id: int | None,
    ) -> str:
        sql = """
            SELECT script.fn_codice_fiscale_calcolato(
                p_cognome := %s, p_nome := %s, p_data_nascita := %s,
                p_sesso := %s, p_comune_id := %s)
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [cognome, nome, data_nascita, sesso, comune_id])
            return str(fetchone_scalar(cursor))

    # Scopo: I motivi per cui un codice fiscale non corrisponde ai dati della
    #        persona, dalla sede unica della regola
    #        (`script.fn_check_codice_fiscale_coerente`, la stessa che il guard
    #        dei soggetti solleva). Lista di `{codice, reason, dettaglio:
    #        {campo, atteso, letto}, valori}`, vuota se il codice torna o se la
    #        sua forma non e' quella di un codice di persona (la forma la giudica
    #        `script.fn_valida_codice_fiscale`). Non solleva: e' un referto.
    # ⚠️ Si confronta solo il dato presente: `None` su un dato vuol dire «niente
    #    da confrontare su quella parte», come nel guard.
    def motivi_codice_fiscale_incoerente(
        self,
        codice_fiscale: str,
        *,
        cognome: str | None,
        nome: str | None,
        data_nascita: date | None,
        sesso: str | None,
        comune_nascita_id: int | None,
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT script.fn_check_codice_fiscale_coerente(
                       %s, %s, %s, %s::date, %s::char(1), %s::int)
        """
        with connection.cursor() as cursor:
            cursor.execute(
                sql, [codice_fiscale, cognome, nome, data_nascita, sesso, comune_nascita_id],
            )
            motivi = jsonb_out(fetchone_scalar(cursor))
        return list(motivi or [])

    # Scopo: Verifica esistenza soggetto (query leggera, SELECT 1).
    def exists_soggetto(self, soggetto_id: str) -> bool:
        sql = "SELECT 1 FROM anagrafiche.soggetti WHERE id = %s::uuid"
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return cursor.fetchone() is not None

    # Scopo: Risolve la descrizione di un tipo_soggetto_dettaglio per id
    #        (DEF-1, header filtri leggibili nell'export). Lookup
    #        opportunistico senza cache: 1-2 chiamate per richiesta export.
    def get_tipo_soggetto_dettaglio_descrizione(self, tipo_id: int) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT descrizione FROM config.tipi_soggetto_dettaglio WHERE id = %s",
                [tipo_id],
            )
            row = cursor.fetchone()
            return row[0] if row else None

    # Scopo: Risolve la natura (l'enum `config.natura_soggetto_enum`: PF/PG/ENTE)
    #        dal tipo_soggetto_dettaglio_id. Stesso significato di
    #        `natura_soggetto` in lista, dettaglio e lookup (BB
    #        `SQL_TIPI_SOGGETTO_DETTAGLIO`).
    def get_natura_by_tipo_id(self, tipo_id: int) -> str | None:
        sql = """
            SELECT ts.natura_soggetto::text
              FROM config.tipi_soggetto_dettaglio tsd
              JOIN config.tipi_soggetto ts ON ts.id = tsd.tipo_soggetto_id
             WHERE tsd.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [tipo_id])
            row = cursor.fetchone()
            return str(row[0]) if row and row[0] else None

    # Scopo: Dettaglio completo soggetto con tipo, natura, comune nascita. Lo
    #        stesso perimetro della lista: il soggetto senza natura si apre (tipo
    #        e natura a NULL), quello di un processo automatico no.
    # ⛔ Le nature proponibili in modifica NON sono qui: le legge
    #    `nature_proponibili` dalla regola del DB (2026-11-15, K-3 di
    #    brief-db-cambio-natura-soggetto). Fino a quel giorno questa SELECT
    #    portava `tipi_modificabili_ids` («stessa macro-tipologia»), una
    #    seconda sede di una regola che il guard del cambio giudica da se'.
    def get_soggetto(self, soggetto_id: str) -> dict[str, Any] | None:
        sql = f"""
            SELECT s.id, s.ragione_sociale_completa, s.codice_fiscale,
                   s.partita_iva, s.cognome, s.nome, s.ragione_sociale,
                   -- Regime fiscale della controparte (I0/D8, 2026-08-29): saliti
                   -- da `anagrafiche.clienti`, che e' una riga PER FORNITURA e
                   -- ammetteva tre valori diversi per la stessa partita IVA. Un
                   -- ente E' o NON E' una PA: non lo e' per il gas e non per
                   -- l'acqua. ⚠️ NON sono un codice IVA e non entrano nel
                   -- risolutore (D4): non cambiano l'aliquota, cambiano CHI VERSA
                   -- l'imposta — in fattura elettronica sono l'EsigibilitaIVA.
                   s.split_payment, s.cliente_pa,
                   s.sesso, s.data_nascita::text, s.comune_id AS comune_nascita_id,
                   c.descrizione AS comune_nascita_descrizione,
                   p.sigla AS comune_nascita_provincia_sigla,
                   tsd.id AS tipo_soggetto_dettaglio_id,
                   tsd.descrizione AS tipo_descrizione,
                   ts.natura_soggetto,
                   -- Lo stato, parte dell'identificativo fiscale (punto 8).
                   s.stato_id,
                   st.codice_iso2 AS stato_iso2,
                   st.descrizione AS stato_descrizione,
                   -- Il segno della conferma di un'iscrizione (punto 7): lo
                   -- spegne solo `fn_verifica_soggetto`.
                   s.da_verificare
              FROM anagrafiche.soggetti s
              LEFT JOIN config.tipi_soggetto_dettaglio tsd ON tsd.id = s.tipo_soggetto_dettaglio_id
              LEFT JOIN config.tipi_soggetto ts ON ts.id = tsd.tipo_soggetto_id
              JOIN config.stati st ON st.id = s.stato_id
              LEFT JOIN config.comuni c ON c.id = s.comune_id
              LEFT JOIN config.province p ON p.id = c.provincia_id
             WHERE s.id = %s::uuid
               AND {_SOGGETTO_NON_DI_PROCESSO_SQL}
        """  # noqa: S608
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return row_to_dict(cursor)

    # =================================================================
    # Cambio di natura e dati societari: le regole del DB
    # =================================================================

    # Scopo: Le nature di dettaglio proponibili in modifica, una riga per
    #        natura (l'attuale compresa): `tipo_soggetto_dettaglio_id`,
    #        `ammessa`, `motivo_codice` (il primo), `motivi` (tutti).
    # ⭐ E' la stessa check del guard del cambio
    #    (`trgfn_soggetti_guard_cambio_natura`): il picker propone cio' che il
    #    guard accetta, e le due cose non possono divergere.
    # ⚠️ I motivi li calcola coi valori SALVATI di P.IVA e flag: una natura
    #    spenta solo da quei campi si accende correggendoli nello stesso
    #    salvataggio (lo dice `dettaglio.campo` di ciascun motivo).
    def nature_proponibili(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = """
            SELECT np.tipo_soggetto_dettaglio_id, np.ammessa,
                   np.motivo_codice, np.motivi
              FROM anagrafiche.fn_nature_proponibili_soggetto(%s::uuid) np
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return rows_to_list(cursor)

    # Scopo: I motivi per cui il soggetto non passerebbe alla natura data coi
    #        valori PROPOSTI di P.IVA e flag: array ordinato, `[]` = passa.
    #        E' la check che il guard solleva al PATCH (il primo motivo).
    def check_cambio_natura(
        self,
        soggetto_id: str,
        *,
        tipo_soggetto_dettaglio_id: int,
        partita_iva: str | None,
        cliente_pa: str | None,
        split_payment: str | None,
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT anagrafiche.fn_check_cambio_natura_soggetto(
                       %s::uuid, %s::bigint, %s::text, %s::char(1), %s::char(1))
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [
                soggetto_id, tipo_soggetto_dettaglio_id,
                partita_iva, cliente_pa, split_payment,
            ])
            return list(jsonb_out(fetchone_scalar(cursor)) or [])

    # Scopo: Gli indirizzi obbligatori che mancherebbero al soggetto e a ogni
    #        suo ruolo sulla natura PROPOSTA (R-7 di
    #        brief-db-fornitore-privato-indirizzi §13.4): la lettura del form
    #        del cambio di natura, dal requisito dei due guard. Una riga per
    #        requisito: `soggetto_ruolo_id` e `tipo_ruolo_id` NULL = il
    #        soggetto; il ripiego, se c'e', soddisfa il requisito al posto del
    #        tipo. Codici e descrizioni dai cataloghi, per il form.
    # ⚠️ `RETURNS TABLE`: `SELECT … FROM fn(…)`, non `SELECT fn(…)`, che
    #    consegnerebbe la tupla in un campo solo.
    def indirizzi_obbligatori_mancanti(
        self, soggetto_id: str, tipo_soggetto_dettaglio_id: int,
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT m.soggetto_ruolo_id,
                   m.tipo_ruolo_id,
                   tr.descrizione    AS ruolo_descrizione,
                   m.tipo_indirizzo_id,
                   ti.codice_interno AS tipo_indirizzo_codice_interno,
                   ti.descrizione    AS tipo_indirizzo_descrizione,
                   m.ripiego_tipo_indirizzo_id,
                   rp.codice_interno AS ripiego_tipo_indirizzo_codice_interno,
                   rp.descrizione    AS ripiego_tipo_indirizzo_descrizione
              FROM anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli(
                       %s::uuid, %s::bigint) WITH ORDINALITY AS m
              JOIN config.tipi_indirizzi ti ON ti.id = m.tipo_indirizzo_id
              LEFT JOIN config.tipi_indirizzi rp ON rp.id = m.ripiego_tipo_indirizzo_id
              LEFT JOIN config.tipi_ruoli tr ON tr.id = m.tipo_ruolo_id
             ORDER BY m.ordinality
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id, tipo_soggetto_dettaglio_id])
            return rows_to_list(cursor)

    # Scopo: I motivi per cui i dati societari non si possono eliminare
    #        (`[]` = si puo', o non c'e' niente da eliminare). La stessa check
    #        che il verbo `fn_elimina_dati_societari` solleva.
    def check_elimina_dati_societari(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = "SELECT anagrafiche.fn_check_elimina_dati_societari(%s::uuid)"
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return list(jsonb_out(fetchone_scalar(cursor)) or [])

    # Scopo: I motivi per cui la finestra di correzione dell'identificativo
    #        fiscale (CF, P.IVA, stato) e' chiusa per l'utente di sessione
    #        (`[]` = aperta). La stessa check che il guard dei soggetti solleva.
    def check_correzione_id_fiscale(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = "SELECT anagrafiche.fn_check_correzione_id_fiscale(%s::uuid)"
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return list(jsonb_out(fetchone_scalar(cursor)) or [])

    # Scopo: Elimina la riga dei dati societari col verbo del DB. Vero =
    #        eliminata, falso = non c'era niente da eliminare. La riga resta
    #        nello storico (la tabella e' nel registro dello storico, D-12).
    def elimina_dati_societari(self, soggetto_id: str) -> bool:
        sql = "SELECT anagrafiche.fn_elimina_dati_societari(%s::uuid)"
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return bool(fetchone_scalar(cursor))

    # =================================================================
    # La verifica del soggetto (brief-db-accessi-area-clienti, punto 7)
    # =================================================================

    # Scopo: I motivi per cui chi agisce non puo' verificare il soggetto, in
    #        ordine (`[]` = puo'). La stessa check che il verbo solleva.
    # ⚠️ Il livello `TUTTO` sul cliente non lo giudica la check: lo applica il
    #    verbo (`fn_guard_livello`), e il frontend nasconde il gesto senza.
    def check_verifica_soggetto(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = "SELECT anagrafiche.fn_check_verifica_soggetto(%s::uuid)"
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return list(jsonb_out(fetchone_scalar(cursor)) or [])

    # Scopo: Il verbo `fn_verifica_soggetto`: spegne `da_verificare`. Rende
    #        se il soggetto ERA da verificare (`false` = niente da fare).
    def verifica_soggetto(self, soggetto_id: str) -> bool:
        sql = "SELECT anagrafiche.fn_verifica_soggetto(%s::uuid)"
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return bool(fetchone_scalar(cursor))

    # =================================================================
    # Creazione soggetti
    # =================================================================

    # Scopo: Crea soggetto PF chiamando la funzione DB building block.
    #        Obiettivo: INSERT soggetto + contatto default + dati societari
    #        (la DI, policy OPTIONAL), tutto in funzione PG.
    # ⛔ `sesso` e `tipo_soggetto_dettaglio_id` senza default, come a DB: la
    #    natura e il sesso non si inventano (brief-db-sesso-senza-default D4).
    #    `sesso=None` e' un valore legittimo (DI, OPTIONAL): se la natura lo
    #    pretende, rifiuta il guard `trgfn_soggetti_guard_sesso_policy`.
    # ⚠️ `dati_societari` (2026-10-22, `20261020-03`): fino a quel giorno la porta
    #    non la riceveva, e la sezione di una DI si perdeva in silenzio. QUANDO
    #    si scrive (policy, sezione «presente») lo decide il DB
    #    (`fn_scrivi_dati_societari_alla_nascita`); per un privato una sezione
    #    presente e' un rifiuto del guard della natura.
    def crea_soggetto_pf(
        self, *, cognome: str, nome: str, codice_fiscale: str, email: str,
        sesso: str | None, tipo_soggetto_dettaglio_id: int,
        data_nascita: str | None = None,
        # None = il default di `config.parameters`, risolto dalla funzione DB.
        stato_iso2: str | None = None,
        comune_nascita_id: int | None = None,
        tipo_contatto_id: int | None = None,
        partita_iva: str | None = None,
        dati_societari: dict[str, Any] | None = None,
    ) -> str:
        sql = f"""
            SELECT anagrafiche.fn_crea_soggetto_pf(
                p_cognome           := %s,
                p_nome              := %s,
                p_codice_fiscale    := %s,
                p_email             := %s,
                p_data_nascita      := %s::date,
                p_sesso             := %s,
                p_stato_iso2        := %s,
                p_comune_nascita_id := %s,
                p_tipo_contatto_id  := %s,
                p_tipo_soggetto_dettaglio_id := %s,
                p_partita_iva       := %s,
                {_SQL_PARAMETRI_DATI_SOCIETARI}
            )
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [
                cognome, nome, codice_fiscale, email,
                data_nascita, sesso, stato_iso2, comune_nascita_id, tipo_contatto_id,
                tipo_soggetto_dettaglio_id, partita_iva,
                *_parametri_dati_societari(dati_societari),
            ])
            row = cursor.fetchone()
            assert row is not None
            return str(row[0])

    # Scopo: Crea soggetto PG chiamando la funzione DB building block.
    #        Obiettivo: INSERT soggetto + contatto default + dati societari
    #        (se policy REQUIRED o dati forniti). Non crea indirizzi ne' ruoli.
    # ⚠️ Dal 2026-10-22 (`20261020-02`) la sezione arriva intera, data di
    #    costituzione compresa: prima la funzione la passava al verbo a NULL.
    def crea_soggetto_pg(
        self, *, ragione_sociale: str, tipo_soggetto_dettaglio_id: int,
        email: str, codice_fiscale: str | None = None,
        partita_iva: str | None = None, stato_iso2: str | None = None,
        dati_societari: dict[str, Any] | None = None,
        tipo_contatto_id: int | None = None,
    ) -> str:
        sql = f"""
            SELECT anagrafiche.fn_crea_soggetto_pg(
                p_ragione_sociale            := %s,
                p_tipo_soggetto_dettaglio_id := %s,
                p_email                      := %s,
                p_codice_fiscale             := %s,
                p_partita_iva                := %s,
                p_stato_iso2                 := %s,
                p_tipo_contatto_id           := %s,
                {_SQL_PARAMETRI_DATI_SOCIETARI}
            )
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [
                ragione_sociale, tipo_soggetto_dettaglio_id, email,
                codice_fiscale, partita_iva, stato_iso2, tipo_contatto_id,
                *_parametri_dati_societari(dati_societari),
            ])
            row = cursor.fetchone()
            assert row is not None
            return str(row[0])

    # =================================================================
    # Aggiornamento soggetti
    # =================================================================

    # Scopo: Aggiorna campi modificabili di un soggetto.
    # Normalizza stringhe vuote a NULL per evitare conflitti con trigger
    # che controllano IS NOT NULL.
    # ⛔ CF e P.IVA NON si normalizzano qui (2026-11-26, brief-db-revisione-
    #    anagrafiche §20.7): maiuscole, spazi e vuoto → NULL li fa il DB da ogni
    #    strada (`trgfn_soggetti_normalize`). Qui sarebbe una seconda sede.
    # ⛔ Dal 2026-09-26 la scrittura passa dal BB `execute_dynamic_update`, con
    #    whitelist RIGIDA: una chiave fuori `SOGGETTO_UPDATE_COLS` (dopo l'alias)
    #    e' `RuntimeError`, non piu' uno scarto silenzioso. Il contratto
    #    dell'operatore lo valida PRIMA il service (400 `E_ANAG_VALIDAZIONE`).
    def update_soggetto(self, soggetto_id: str, data: dict[str, Any]) -> bool:
        # Campi dove stringa vuota deve diventare NULL.
        # ⚠️ `split_payment`/`cliente_pa` restano FUORI: sono `character(1)`
        #    NOT NULL con CHECK ('S','N'), quindi normalizzare a NULL
        #    trasformerebbe un valore sbagliato in una violazione di NOT NULL —
        #    un errore piu' oscuro di quello che gia' c'e'. Il valore lo valida
        #    il service prima di arrivare qui.
        # `sesso` (2026-10-09): il vuoto e' «non indicato», cioe' NULL — per la
        #    DI e' ammesso; `''` lo rifiuterebbe il CHECK `chk_soggetti_sesso`.
        _NULLABLE = {"sesso", "data_nascita", "comune_id"}
        # Copia con l'alias frontend → colonna DB applicato: `data` e' spesso
        # `request.data`, e non si muta l'input del chiamante.
        mapped = {SOGGETTO_UPDATE_ALIAS.get(k, k): v for k, v in data.items()}
        # Normalizza stringhe vuote a None per campi nullable
        for k in _NULLABLE:
            val = mapped.get(k)
            if isinstance(val, str) and not val.strip():
                mapped[k] = None
        if not mapped:
            return False
        # `id` e' uuid: il cast lo fa PostgreSQL sul literal del parametro.
        return execute_dynamic_update(
            "anagrafiche.soggetti", soggetto_id, mapped,  # type: ignore[arg-type]
            allowed=SOGGETTO_UPDATE_COLS,
        )

    # Scopo: Crea o aggiorna i dati societari del soggetto col verbo DB
    #        `anagrafiche.fn_scrivi_dati_societari` (STATO INTERO: un NULL scrive
    #        NULL dove la colonna lo ammette; socio unico e liquidazione NULL
    #        valgono il default di `config.parameters`).
    # Risultato: l'id della riga di `anagrafiche.dati_societari`.
    # ⛔ Mai un UPDATE diretto della tabella: dal `20261011-04` l'applicazione
    #    non ha piu' i privilegi di scrittura, e il verbo e' la porta
    #    (brief-db-dati-fiscali-e-societari-del-soggetto, B-5). Le regole
    #    (forma per natura, REA e capitale per forma, canale FE) stanno nei
    #    trigger della tabella e arrivano come errori di dominio col campo.
    def scrivi_dati_societari(
        self, soggetto_id: str, dati_societari: dict[str, Any],
    ) -> int:
        sql = f"""
            SELECT anagrafiche.fn_scrivi_dati_societari(
                p_soggetto_id        := %s::uuid,
                {_SQL_PARAMETRI_DATI_SOCIETARI}
            )
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id, *_parametri_dati_societari(dati_societari)])
            row = cursor.fetchone()
            assert row is not None
            return int(row[0])

    # =================================================================
    # Contatti
    # =================================================================

    # Scopo: I contatti DEL SOGGETTO (contesto senza ruolo), con `is_default`.
    # ⚠️ Fino al 2026-11-25 erano tutti i contatti del soggetto, anche quelli dei
    #    suoi ruoli, senza dire di chi fossero; da quando ogni contesto ha il
    #    suo predefinito (brief-db-revisione-anagrafiche §22) il drawer avrebbe
    #    mostrato piu' predefiniti. I contatti dei ruoli li legge la lista del
    #    ruolo, che porta anche questi con la loro `fonte` (decisione di Tid).
    def get_soggetto_contatti(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = """
            SELECT c.id, c.nominativo, c.email, c.telefono, c.cellulare,
                   c.pec, c.note, c.tipo_contatto_id,
                   tc.descrizione AS tipo_contatto_descrizione,
                   c.unita_organizzativa_id, c.is_default
              FROM anagrafiche.contatti c
              LEFT JOIN config.tipi_contatti tc ON tc.id = c.tipo_contatto_id
             WHERE c.soggetto_id = %s::uuid
               AND c.soggetto_ruolo_id IS NULL
             ORDER BY c.id
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return rows_to_list(cursor)

    # Scopo: Crea contatto per un soggetto. Se soggetto_ruolo_id fornito, il contatto
    #        e' specifico del ruolo; altrimenti e' a livello soggetto (fallback).
    # ⭐ Dal 2026-10-18 (2b-2, lotto 3) scrive la madre del DB
    #    `anagrafiche.fn_crea_contatto`: nominativo e tipo obbligatori
    #    (`E_CONTATTO_INCOMPLETO`, col campo), le chiavi assenti al DEFAULT.
    #    Le unicita' escono dai vincoli, tradotti per nome dal chiamante.
    #    Ritorna le stesse colonne di prima, non la riga intera.
    def crea_contatto(
        self, soggetto_id: str, *, nominativo: str, email: str | None = None,
        telefono: str | None = None, cellulare: str | None = None,
        pec: str | None = None, tipo_contatto_id: int | None = None,
        unita_organizzativa_id: int | None = None, note: str | None = None,
        soggetto_ruolo_id: int | None = None, istanza_utility_id: int | None = None,
    ) -> dict[str, Any]:
        campi = {
            k: v for k, v in {
                "nominativo": nominativo, "email": email, "telefono": telefono,
                "cellulare": cellulare, "pec": pec, "tipo_contatto_id": tipo_contatto_id,
                "unita_organizzativa_id": unita_organizzativa_id, "note": note,
                "istanza_utility_id": istanza_utility_id,
            }.items() if v is not None
        }
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_crea_contatto(%s::uuid, %s::bigint, %s::jsonb)",
                [soggetto_id, soggetto_ruolo_id, json.dumps(campi)],
            )
            row = cursor.fetchone()
        assert row is not None
        riga = coerce_jsonb_dict(row[0])
        return {k: riga.get(k) for k in _CONTATTO_CREATO_COLS}

    # Scopo: Aggiorna un contatto esistente con verifica ownership soggetto o ruolo.
    #        L'ownership del soggetto vale per i soli contatti del soggetto
    #        (senza ruolo): quelli di un ruolo si toccano dalla rotta del ruolo.
    #        SET composto dal BB `sql_set_clause` (whitelist RIGIDA
    #        `CONTATTO_UPDATE_COLS`, dal 2026-09-26): il WHERE di ownership lo
    #        scrive il metodo, per questo non e' `execute_dynamic_update`.
    def update_contatto(self, contatto_id: int, data: dict[str, Any],
                        soggetto_id: str | None = None,
                        soggetto_ruolo_id: int | None = None) -> bool:
        if not data:
            return False
        set_clause, values = sql_set_clause(data, allowed=CONTATTO_UPDATE_COLS)
        values.append(contatto_id)
        where = "WHERE id = %s"
        if soggetto_id is not None:
            where += " AND soggetto_id = %s::uuid AND soggetto_ruolo_id IS NULL"
            values.append(soggetto_id)
        if soggetto_ruolo_id is not None:
            where += " AND soggetto_ruolo_id = %s"
            values.append(soggetto_ruolo_id)
        sql = f"UPDATE anagrafiche.contatti SET {set_clause} {where}"  # noqa: S608 — SET da sql_set_clause (colonne in whitelist), WHERE letterale del metodo, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, values)
            return cursor.rowcount > 0

    # Scopo: Rende un contatto il predefinito del suo contesto (soggetto, ruolo,
    #        istanza), con l'ownership del soggetto o del ruolo. Scrive SOLO
    #        `is_default = true`: il segno al predefinito di prima lo toglie
    #        `trgfn_contatti_set_default_contatto` (il puntatore
    #        `soggetti.default_contatto_id` e' ritirato dal 2026-12-02, D-SP-3
    #        di brief-db-spegnimento-del-soggetto). A `false` non si scrive mai: il
    #        segno non si toglie, passa a un altro contatto
    #        (`E_CONTATTO_PREDEFINITO_OBBLIGATORIO`, D-T7b-2,
    #        brief-db-revisione-anagrafiche §22). Su un contatto che lo e'
    #        gia' e' una riscrittura uguale.
    def rendi_predefinito_contatto(
        self, contatto_id: int, *,
        soggetto_id: str | None = None, soggetto_ruolo_id: int | None = None,
    ) -> bool:
        if soggetto_id is None and soggetto_ruolo_id is None:
            raise ValueError("rendi_predefinito_contatto: ownership soggetto o ruolo obbligatoria")
        values: list[Any] = [contatto_id]
        where = "WHERE id = %s"
        if soggetto_id is not None:
            where += " AND soggetto_id = %s::uuid AND soggetto_ruolo_id IS NULL"
            values.append(soggetto_id)
        if soggetto_ruolo_id is not None:
            where += " AND soggetto_ruolo_id = %s"
            values.append(soggetto_ruolo_id)
        sql = f"UPDATE anagrafiche.contatti SET is_default = true {where}"  # noqa: S608 — WHERE letterale del metodo, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, values)
            return cursor.rowcount > 0

    # Scopo: I contatti che la lista del RUOLO puo' mostrare, livello per
    #        livello e in quest'ordine, ognuno con la sua `fonte`: 'istanza'
    #        (del ruolo per l'istanza chiesta; nessuno senza istanza), 'ruolo'
    #        (del ruolo senza istanza), 'soggetto' (del soggetto, senza ruolo).
    #        Quale vince per tipo lo decide `SoggettiService.get_contatti_ruolo`.
    # ⚠️ Fino al 2026-12-02 queste letture stavano nella view
    #    `RuoloContattiView.get`.
    def list_contatti_livelli_ruolo(
        self, soggetto_ruolo_id: int, soggetto_id: str, istanza_utility_id: int | None,
    ) -> list[dict[str, Any]]:
        livelli: list[tuple[str, str, list[Any]]] = []
        if istanza_utility_id is not None:
            livelli.append((
                "istanza",
                "c.soggetto_ruolo_id = %s AND c.istanza_utility_id = %s",
                [soggetto_ruolo_id, istanza_utility_id],
            ))
        livelli.append((
            "ruolo",
            "c.soggetto_ruolo_id = %s AND c.istanza_utility_id IS NULL",
            [soggetto_ruolo_id],
        ))
        livelli.append((
            "soggetto",
            "c.soggetto_id = %s::uuid AND c.soggetto_ruolo_id IS NULL",
            [soggetto_id],
        ))
        righe: list[dict[str, Any]] = []
        with connection.cursor() as cursor:
            for fonte, where, params in livelli:
                sql = f"""
                    SELECT {_COLONNE_CONTATTO_RUOLO}, %s AS fonte
                      FROM anagrafiche.contatti c
                      LEFT JOIN config.tipi_contatti tc ON tc.id = c.tipo_contatto_id
                     WHERE {where}
                     ORDER BY c.id
                """  # noqa: S608 — colonne costanti di modulo, WHERE letterali del metodo, valori come parametri
                cursor.execute(sql, [fonte, *params])
                righe.extend(rows_to_list(cursor))
        return righe

    # Scopo: Elimina un contatto con l'ownership del soggetto (i soli contatti
    #        del soggetto, senza ruolo) o del ruolo (anche per un'istanza).
    #        L'ultimo contatto del soggetto, di qualunque contesto, lo rifiuta
    #        il DB al COMMIT (`E_SOGGETTO_NO_CONTATTI`, D-SP-2 di
    #        brief-db-spegnimento-del-soggetto).
    # ⚠️ Fino al 2026-12-02 il contatto del ruolo lo cancellava la view
    #    `RuoloContattiDetailView.delete` con un suo SQL.
    def delete_contatto(
        self, contatto_id: int, *,
        soggetto_id: str | None = None, soggetto_ruolo_id: int | None = None,
    ) -> bool:
        if (soggetto_id is None) == (soggetto_ruolo_id is None):
            raise ValueError("delete_contatto: ownership di soggetto o di ruolo, una sola")
        if soggetto_id is not None:
            where = "soggetto_id = %s::uuid AND soggetto_ruolo_id IS NULL"
            owner: Any = soggetto_id
        else:
            where = "soggetto_ruolo_id = %s"
            owner = soggetto_ruolo_id
        sql = f"DELETE FROM anagrafiche.contatti WHERE id = %s AND {where}"  # noqa: S608 — WHERE letterale del metodo, valori come parametri
        with connection.cursor() as cursor:
            cursor.execute(sql, [contatto_id, owner])
            return cursor.rowcount > 0

    # =================================================================
    # Indirizzi soggetto
    # =================================================================

    # Scopo: La lista degli indirizzi del soggetto: la vista risolta (BB
    #        `COLONNE_INDIRIZZO_RESOLVED`, la stessa riga del livello soggetto
    #        della cascata del ruolo) col motivo di «Copia come…» (R-3).
    def get_soggetto_indirizzi(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = f"""
            SELECT {COLONNE_INDIRIZZO_RESOLVED}, {COLONNE_COPIA}
              FROM anagrafiche.vw_indirizzi_resolved_soggetto v
              {JOIN_COPIA_SOGGETTO}
             WHERE v.soggetto_id = %s::uuid
             ORDER BY v.tipo_indirizzo_id, v.indirizzo_id
        """  # noqa: S608 — colonne e join costanti di modulo, valore come parametro
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return rows_to_list(cursor)

    # Scopo: Crea un indirizzo del soggetto con la madre del DB
    #        `anagrafiche.fn_crea_indirizzo_soggetto(soggetto, indirizzo jsonb)`
    #        (firma dal 2026-10-18: la posizionale non c'e' piu'). Ritorna l'id
    #        della riga di `indirizzi_soggetti`.
    def crea_indirizzo_soggetto(self, soggetto_id: str, indirizzo: dict[str, Any]) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_crea_indirizzo_soggetto(%s::uuid, %s::jsonb)",
                [soggetto_id, json.dumps(indirizzo, default=str)],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0])

    # Scopo: Gli indirizzi di un soggetto dalla madre plurale del DB
    #        `anagrafiche.fn_crea_indirizzi_soggetto` (gemella di
    #        `fn_crea_indirizzi_ruolo`): con `copia_obbligatori` i tipi
    #        obbligatori del tipo di soggetto che mancano ricevono una copia del
    #        primo; un tipo che il soggetto ha gia' si salta; ogni riga dalla
    #        singolare. Ritorna quanti ne ha scritti.
    def crea_indirizzi_soggetto(
        self, soggetto_id: str, indirizzi: list[dict[str, Any]], *, copia_obbligatori: bool,
    ) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_crea_indirizzi_soggetto(%s::uuid, %s::jsonb, %s)",
                [soggetto_id, json.dumps(indirizzi, default=str), copia_obbligatori],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0])

    # Scopo: Elimina un'associazione indirizzo-soggetto per id.
    def delete_indirizzo_soggetto(self, indirizzo_soggetto_id: int, soggetto_id: str) -> bool:
        sql = """
            DELETE FROM anagrafiche.indirizzi_soggetti
             WHERE id = %s AND soggetto_id = %s::uuid
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [indirizzo_soggetto_id, soggetto_id])
            return cursor.rowcount > 0

    # =================================================================
    # Indirizzi ruolo (anagrafiche.indirizzi — con istanza_utility_id)
    # =================================================================

    # Scopo: Gli indirizzi di un ruolo dalla madre del DB
    #        `anagrafiche.fn_crea_indirizzi_ruolo` (auto-clone dei tipi
    #        obbligatori, salto dei tipi presenti, via risolta da
    #        `fn_create_indirizzo`). Ritorna quanti ne ha scritti.
    def crea_indirizzi_ruolo(self, soggetto_ruolo_id: int, indirizzi: list[dict[str, Any]]) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_crea_indirizzi_ruolo(%s::bigint, %s::jsonb)",
                [soggetto_ruolo_id, json.dumps(indirizzi, default=str)],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0])

    # Campi nullable dell'update indirizzi ruolo: stringa vuota -> NULL.
    _IND_RUOLO_NULLABLE = {
        "istanza_utility_id", "indirizzo_dettaglio_id", "indirizzo_libero",
        "stato_id", "comune_id", "codice_postale_id",
        "administrative_area", "locality", "sublocality", "postal_code",
    }

    # Scopo: Crea UN indirizzo del ruolo, anche di un'istanza, con la madre del
    #        DB `anagrafiche.fn_crea_indirizzo_ruolo(ruolo, indirizzo jsonb)`: la
    #        grammatica di `fn_indirizzo_elemento` (tipo per id o codice; forma
    #        libera, dettaglio gia' risolto o via da risolvere), piu' la chiave
    #        `istanza_utility_id`. Ritorna la riga scritta, riletta per id
    #        (`_INDIRIZZO_RUOLO_CREATO_COLS`).
    # ⭐ Dal 2026-10-19 (R-DB-16b, brief-db-processi-accensione-per-ambiente
    #    §6.16): fino ad allora la INSERT era qui, posizionale, senza i campi
    #    della forma estera, e la via la risolveva il backend prima di scrivere.
    # Scopo: I verbi della COPIA di un indirizzo in altri tipi (giro 3 di
    #        brief-db-copia-indirizzo-soggetto, R-1): una SELECT sola, tutto o
    #        niente; ritornano gli id delle righe nuove nell'ordine dei tipi.
    #        Ogni rifiuto e' del DB, col suo codice (P0001).
    def copia_indirizzo_soggetto(
        self, soggetto_id: str, indirizzo_soggetto_id: int, tipi: list[str],
    ) -> list[int]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_copia_indirizzo_soggetto(%s::uuid, %s::bigint, %s::text[])",
                [soggetto_id, indirizzo_soggetto_id, tipi],
            )
            return list(cursor.fetchone()[0])

    # ⭐ Le due copie verso il RUOLO portano la chiave di destinazione
    #    (brief-db-copia-indirizzo-destinazione, giro 1): `None` e' il ruolo,
    #    un id una sua istanza. La firma a tre argomenti non esiste piu'.
    def copia_indirizzo_ruolo(
        self, soggetto_ruolo_id: int, indirizzo_id: int, tipi: list[str],
        istanza_utility_id_destinazione: int | None,
    ) -> list[int]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_copia_indirizzo_ruolo(%s::bigint, %s::bigint, %s::text[], %s::bigint)",
                [soggetto_ruolo_id, indirizzo_id, tipi, istanza_utility_id_destinazione],
            )
            return list(cursor.fetchone()[0])

    def copia_indirizzo_soggetto_su_ruolo(
        self, soggetto_ruolo_id: int, indirizzo_soggetto_id: int, tipi: list[str],
        istanza_utility_id_destinazione: int | None,
    ) -> list[int]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_copia_indirizzo_soggetto_su_ruolo("
                "%s::bigint, %s::bigint, %s::text[], %s::bigint)",
                [soggetto_ruolo_id, indirizzo_soggetto_id, tipi, istanza_utility_id_destinazione],
            )
            return list(cursor.fetchone()[0])

    def crea_indirizzo_ruolo(
        self, soggetto_ruolo_id: int, indirizzo: dict[str, Any],
    ) -> dict[str, Any]:
        # Due istruzioni: la riga scritta dalla madre non e' visibile allo
        # snapshot dell'istruzione che la chiama.
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_crea_indirizzo_ruolo(%s::bigint, %s::jsonb)",
                [soggetto_ruolo_id, json.dumps(indirizzo, default=str)],
            )
            indirizzo_id = cursor.fetchone()[0]
            cursor.execute(
                f"SELECT {', '.join(_INDIRIZZO_RUOLO_CREATO_COLS)} "  # noqa: S608 — colonne da una tupla letterale del modulo, valore come parametro
                "FROM anagrafiche.indirizzi WHERE id = %s",
                [indirizzo_id],
            )
            result = row_to_dict(cursor)
        assert result is not None
        return result

    # Scopo: Aggiorna indirizzo ruolo con ownership check su soggetto_ruolo_id.
    #        SET dal BB `sql_set_clause` (whitelist RIGIDA
    #        `INDIRIZZO_RUOLO_UPDATE_COLS`, dal 2026-09-26); il WHERE di
    #        ownership lo scrive il metodo.
    def update_indirizzo_ruolo(
        self, indirizzo_id: int, soggetto_ruolo_id: int,
        data: dict[str, Any],
    ) -> bool:
        # Copia: `data` e' spesso `request.data`, non si muta l'input.
        valori = dict(data)
        # Normalizza stringhe vuote a None per campi nullable
        for k in self._IND_RUOLO_NULLABLE:
            val = valori.get(k)
            if isinstance(val, str) and not val.strip():
                valori[k] = None
        if not valori:
            return False
        set_clause, values = sql_set_clause(valori, allowed=INDIRIZZO_RUOLO_UPDATE_COLS)
        values.extend([indirizzo_id, soggetto_ruolo_id])
        sql = (
            f"UPDATE anagrafiche.indirizzi SET {set_clause} "  # noqa: S608 — SET da sql_set_clause (colonne in whitelist), WHERE letterale, valori come parametri
            "WHERE id = %s AND soggetto_ruolo_id = %s"
        )
        with connection.cursor() as cursor:
            cursor.execute(sql, values)
            return cursor.rowcount > 0

    # Scopo: Elimina indirizzo ruolo con ownership check su soggetto_ruolo_id.
    def delete_indirizzo_ruolo(
        self, indirizzo_id: int, soggetto_ruolo_id: int,
    ) -> bool:
        sql = """
            DELETE FROM anagrafiche.indirizzi
             WHERE id = %s AND soggetto_ruolo_id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [indirizzo_id, soggetto_ruolo_id])
            return cursor.rowcount > 0

    # =================================================================
    # Ruoli
    # =================================================================

    # Scopo: Lista ruoli assegnati a un soggetto, con filtro scope emittente
    #        sui ruoli CL, FO e RE (le etichette di list_soggetti).
    def get_soggetto_ruoli(
        self, soggetto_id: str, emittente_ids: list[int] | None,
    ) -> list[dict[str, Any]]:
        sql = f"""
            SELECT sr.id, sr.tipo_ruolo_id,
                   tr.codice_interno AS ruolo_codice_interno,
                   tr.descrizione AS ruolo_descrizione
              FROM anagrafiche.soggetti_ruoli sr
              JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
             WHERE sr.soggetto_id = %s::uuid
               AND {_RUOLO_ETICHETTA_SCOPE_SQL}
             ORDER BY tr.descrizione
        """  # noqa: S608
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id, emittente_ids, emittente_ids, emittente_ids])
            return rows_to_list(cursor)

    # Scopo: Il ruolo esiste, e chi e' in sessione puo' vederne i figli
    #        (contatti, indirizzi, conti)? La regola e' del DB, la stessa delle
    #        policy (`script.fn_ruolo_in_perimetro`): il ruolo cliente si vede se
    #        lo e' un suo BILLING ACCOUNT, anche prima che nasca il cliente; gli
    #        altri ruoli da ogni azienda.
    # ⛔ Non `_RUOLO_CL_SCOPE_SQL`, che chiede la riga `clienti`: nella fase del
    #    preventivo non c'e' ancora, e chi scrive il preventivo legge gli
    #    indirizzi del ruolo.
    # ⚠️ L'esistenza si chiede qui: su un ruolo che non c'e' la funzione risponde
    #    «si'», perche' non ha niente da nascondere.
    def ruolo_in_perimetro(self, soggetto_ruolo_id: int) -> bool:
        sql = """
            SELECT script.fn_ruolo_in_perimetro(sr.id)
              FROM anagrafiche.soggetti_ruoli sr
             WHERE sr.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_ruolo_id])
            row = cursor.fetchone()
        return bool(row and row[0])

    # Scopo: Lookup ricco per la selezione contesto pratica — una riga per
    #        soggetto_ruolo + una riga "senza ruolo" per i soggetti privi di
    #        qualunque ruolo (per esempio appena censiti: non hanno istanze,
    #        il ruolo CLIENTE nasce con la prima — D-3 di
    #        brief-db-istanza-nasce-col-ba). `n_billing_account` permette al FE
    #        di decidere se proporre la scelta della fornitura.
    def search_ruoli_lookup(
        self,
        *,
        q: str,
        tipo_ruolo: str | None,
        emittente_ids: list[int] | None,
        limit: int,
        con_ruolo: bool = False,
        solo_utilizzabili: bool = False,
    ) -> tuple[list[dict[str, Any]], int]:
        search_pattern = pattern_contiene(q)
        # Filtro tipo_ruolo: esclude per definizione le righe "senza ruolo"
        # (secondo ramo della UNION gated su tipo_ruolo IS NULL).
        # `con_ruolo`: le esclude senza restringere il tipo, per i campi che
        # salvano un soggetto_ruolo_id (es. destinatario del DDT): li' una riga
        # "senza ruolo" non ha niente da salvare.
        # `solo_utilizzabili`: i soli ruoli che si scelgono per il nuovo
        # (`utilizzabile` di `anagrafiche.vw_soggetti_ruoli_stato`: la
        # specializzazione accesa e non ritirata), per i picker di un ruolo di
        # cui il DB rifiuta lo spento (vettore della bolla, PSP del canale).
        # ⛔ La mappa «tipo di ruolo → tabella» sta solo nella vista (D-BE-1,
        #    Q-BE-1 di brief-db-revisione-anagrafiche §28): qui non si nomina
        #    nessuna specializzazione. Toglie anche le righe «senza ruolo».
        senza_ruolo_esclusa = con_ruolo or solo_utilizzabili
        cte = f"""
            WITH matches AS (
                SELECT s.id AS soggetto_id,
                       sr.id AS soggetto_ruolo_id,
                       tr.codice_interno AS ruolo_codice_interno,
                       tr.descrizione AS ruolo_descrizione,
                       s.ragione_sociale_completa,
                       s.id_fiscale_univoco_cf_piva AS id_fiscale,
                       s.codice AS soggetto_codice
                  FROM anagrafiche.soggetti s
                  JOIN anagrafiche.soggetti_ruoli sr ON sr.soggetto_id = s.id
                  JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
                 WHERE (s.ragione_sociale_completa ILIKE %s
                        OR s.codice_fiscale ILIKE %s
                        OR s.partita_iva ILIKE %s)
                   AND (%s::text IS NULL
                        OR tr.codice_interno = %s::text)
                   AND (NOT %s::boolean
                        OR EXISTS (
                            SELECT 1
                              FROM anagrafiche.vw_soggetti_ruoli_stato st
                             WHERE st.soggetto_ruolo_id = sr.id
                               AND st.utilizzabile))
                   AND {_RUOLO_CL_SCOPE_SQL}
                UNION ALL
                SELECT s.id, NULL::bigint, NULL::varchar, NULL::varchar,
                       s.ragione_sociale_completa,
                       s.id_fiscale_univoco_cf_piva,
                       s.codice
                  FROM anagrafiche.soggetti s
                 WHERE (s.ragione_sociale_completa ILIKE %s
                        OR s.codice_fiscale ILIKE %s
                        OR s.partita_iva ILIKE %s)
                   AND %s::text IS NULL
                   AND NOT %s::boolean
                   AND NOT EXISTS (
                       SELECT 1
                         FROM anagrafiche.soggetti_ruoli sr2
                        WHERE sr2.soggetto_id = s.id
                   )
            )
        """  # noqa: S608
        where_params = [
            search_pattern, search_pattern, search_pattern,
            tipo_ruolo, tipo_ruolo,
            solo_utilizzabili,
            emittente_ids, emittente_ids,
            search_pattern, search_pattern, search_pattern,
            tipo_ruolo,
            senza_ruolo_esclusa,
        ]

        count_sql = cte + "SELECT COUNT(*) FROM matches"  # noqa: S608
        data_sql = cte + f"""
            SELECT m.*,
                   {_FORNITURE_SELECT}
              FROM matches m
              LEFT JOIN LATERAL {_FORNITURE_LATERAL_TPL.format(sr_ref="m.soggetto_ruolo_id")} forn ON true
             ORDER BY m.ragione_sociale_completa ASC NULLS LAST,
                      m.ruolo_codice_interno ASC NULLS FIRST,
                      m.soggetto_ruolo_id ASC NULLS FIRST
             LIMIT %s
        """  # noqa: S608

        with connection.cursor() as cursor:
            cursor.execute(count_sql, where_params)
            row = cursor.fetchone()
            assert row is not None
            total_count = int(row[0])

            cursor.execute(data_sql, where_params + [limit])
            rows = rows_to_list(cursor)

        return rows, total_count

    # Scopo: Restore by-id per l'AutoComplete (feedback_autocomplete_restore):
    #        ricostruisce la riga lookup gia' selezionata quando un form riapre
    #        in edit. Due chiavi alternative: soggetto_ruolo_id per le righe
    #        ruolo, soggetto_id per le righe "senza ruolo" (riga a ruolo NULL,
    #        indipendentemente dai ruoli che il soggetto possiede).
    # Perimetro: la STESSA regola di scope della ricerca, non lo stesso
    #        insieme di righe.
    #        - Riga ruolo: `_RUOLO_CL_SCOPE_SQL`, identica alla ricerca.
    #        - Riga «senza ruolo»: il soggetto e' visibile se NESSUNO dei suoi
    #          ruoli e' fuori scope (lo scope tocca solo il ruolo CL: gli altri
    #          ruoli non nascondono niente). ⚠️ E' PIU' LARGO della ricerca, di
    #          proposito: la ricerca propone la riga «senza ruolo» solo ai
    #          soggetti privi di qualunque ruolo, mentre il restore ricostruisce
    #          una selezione GIA' FATTA, e il soggetto puo' aver preso ruoli
    #          dopo. Un soggetto scelto quando non aveva ruoli resta quindi
    #          ricostruibile dopo che e' diventato cliente, ma solo per chi quel
    #          cliente lo vede; con soli ruoli non-CL, per chiunque.
    #        `emittente_ids` obbligatorio: None e' il bypass, e va detto.
    # ⛔ Fino al 2026-10-08 nessuno dei due rami lo applicava e la view, con
    #    `skip_area_check`, non lo chiedeva: con un id si leggevano nome e CF
    #    di soggetti di qualunque emittente (D10-bis).
    # Risultato: riga lookup, o None se non trovata O fuori scope.
    def get_ruolo_lookup_by_id(
        self,
        *,
        soggetto_ruolo_id: int | None = None,
        soggetto_id: str | None = None,
        emittente_ids: list[int] | None,
    ) -> dict[str, Any] | None:
        if soggetto_ruolo_id is not None:
            sql = f"""
                SELECT s.id AS soggetto_id,
                       sr.id AS soggetto_ruolo_id,
                       tr.codice_interno AS ruolo_codice_interno,
                       tr.descrizione AS ruolo_descrizione,
                       s.ragione_sociale_completa,
                       s.id_fiscale_univoco_cf_piva AS id_fiscale,
                       s.codice AS soggetto_codice,
                       {_FORNITURE_SELECT}
                  FROM anagrafiche.soggetti_ruoli sr
                  JOIN anagrafiche.soggetti s ON s.id = sr.soggetto_id
                  JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
                  LEFT JOIN LATERAL {_FORNITURE_LATERAL_TPL.format(sr_ref="sr.id")} forn ON true
                 WHERE sr.id = %s
                   AND {_RUOLO_CL_SCOPE_SQL}
            """  # noqa: S608
            params: list[Any] = [soggetto_ruolo_id, emittente_ids, emittente_ids]
        else:
            sql = f"""
                SELECT s.id AS soggetto_id,
                       NULL::bigint AS soggetto_ruolo_id,
                       NULL::varchar AS ruolo_codice_interno,
                       NULL::varchar AS ruolo_descrizione,
                       s.ragione_sociale_completa,
                       s.id_fiscale_univoco_cf_piva AS id_fiscale,
                       s.codice AS soggetto_codice,
                       {_FORNITURE_SELECT}
                  FROM anagrafiche.soggetti s
                  LEFT JOIN LATERAL {_FORNITURE_LATERAL_TPL.format(sr_ref="NULL::bigint")} forn ON true
                 WHERE s.id = %s::uuid
                   AND NOT EXISTS (
                       SELECT 1
                         FROM anagrafiche.soggetti_ruoli sr
                         JOIN config.tipi_ruoli tr ON tr.id = sr.tipo_ruolo_id
                        WHERE sr.soggetto_id = s.id
                          AND NOT {_RUOLO_CL_SCOPE_SQL}
                   )
            """  # noqa: S608
            params = [soggetto_id, emittente_ids, emittente_ids]
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return row_to_dict(cursor)

    # Scopo: Verifica se un CF esiste gia' in anagrafica. Ritorna soggetto trovato o None.
    def find_by_codice_fiscale(self, codice_fiscale: str) -> dict[str, Any] | None:
        sql = """
            SELECT s.id, s.codice, s.ragione_sociale_completa, s.codice_fiscale
              FROM anagrafiche.soggetti s
             WHERE UPPER(TRIM(s.codice_fiscale)) = UPPER(TRIM(%s))
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [codice_fiscale])
            return row_to_dict(cursor)

    # Scopo: Verifica se una P.IVA esiste gia' in anagrafica. Ritorna soggetto trovato o None.
    def find_by_partita_iva(self, partita_iva: str) -> dict[str, Any] | None:
        sql = """
            SELECT s.id, s.codice, s.ragione_sociale_completa, s.partita_iva
              FROM anagrafiche.soggetti s
             WHERE UPPER(TRIM(s.partita_iva)) = UPPER(TRIM(%s))
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [partita_iva])
            return row_to_dict(cursor)

    # Scopo: Assegna ruolo a soggetto (get or create, idempotente).
    #        `codice_interno` e' gia' risolto dal chiamante
    #        (`resolve_tipo_ruolo`, sede unica della risoluzione); un
    #        codice sconosciuto passa com'e' e lo rifiuta la funzione DB col suo codice.
    def assign_ruolo(self, soggetto_id: str, codice_interno: str) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_get_or_create_soggetto_ruolo(%s::uuid, %s)",
                [soggetto_id, codice_interno],
            )
            row = cursor.fetchone()
            assert row is not None
            return int(row[0])

    # Scopo: Il TIPO RUOLO dal codice del payload, che puo' essere il codice
    #        (`CLIENTE`) o gia' il codice interno (`CL`): `{codice_interno,
    #        codice, descrizione}`, o None se sconosciuto. Il codice interno e'
    #        la chiave che il codice usa; codice e descrizione sono cio' che si
    #        mostra all'utente.
    # ⚠️ `codice` e `codice_interno` sono UNIQUE ciascuno, non fra loro: il
    #    codice di una riga puo' essere il codice interno di un'altra. Vince il
    #    `codice` (e' il campo del payload), e l'ORDER BY rende la scelta
    #    deterministica invece di lasciarla al `LIMIT 1`.
    # ⚠️ Il `codice` il DB lo salva normalizzato (automazione CODICE_MAIUSCOLO):
    #    il payload si confronta con `script.fn_codice_normalizzato`, la sede
    #    unica della forma — mai ricopiarne la formula. Il `codice_interno` e'
    #    fuori da quella regola e resta un confronto esatto.
    def resolve_tipo_ruolo(self, codice_ruolo: str) -> dict[str, Any] | None:
        sql = """
            SELECT codice_interno, codice, descrizione
              FROM config.tipi_ruoli
             WHERE codice = script.fn_codice_normalizzato(%s) OR codice_interno = %s
             ORDER BY (codice = script.fn_codice_normalizzato(%s)) DESC
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [codice_ruolo, codice_ruolo, codice_ruolo])
            return row_to_dict(cursor)

    # =================================================================
    # Dati societari
    # =================================================================

    # =================================================================
    # Config resolver per tipo ruolo
    # =================================================================

    # Scopo: Dato un codice tipo_ruolo, restituisce le nature ammesse,
    # i tipi_soggetto_dettaglio con i requisiti CF/PIVA, il default
    # tipo_soggetto_dettaglio (da config.parameters) e min_search_length.
    # Usato dal SoggettoResolver frontend per adattare form e ricerca.
    # contesto_cascata: il contesto della cascata dei parametri per chi agisce
    # (BB `contesto_cascata` (`core/services/parameter_service`): utente, gruppi, emittente), con
    # cui si risolve il default del tipo dettaglio (catena fn_get_parameter_full).
    # Assente = solo il default.
    # ⛔ Fino al 2026-11-25 riceveva il solo `emittente_fiscale_id`, e la view non
    #    lo passava: gli override per utente, gruppo ed emittente del default non
    #    arrivavano mai al form (E1-5 di brief-be-fe-BB-audit §6.4).
    def get_config_resolver(
        self, tipo_ruolo_codice: str,
        contesto_cascata: dict[str, Any] | None = None,
    ) -> dict[str, Any] | None:
        # 1. Recupera tipo_ruolo
        sql_ruolo = """
            SELECT tr.id, tr.codice_interno, tr.descrizione
              FROM config.tipi_ruoli tr
             WHERE tr.codice_interno = %s
        """
        # 2. Le nature di dettaglio che il ruolo ammette oggi, dal BB del DB
        #    `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, la sede unica
        #    della regola «natura ↔ ruolo»: la matrice delle macro-tipologie
        #    (`config.tipi_ruoli_nature_ammesse`) E il privato
        #    (`config.tipi_ruoli.privato_ammesso`, D-R-32 di brief-db-reseller
        #    §6.6.8, 2026-12-20). E' la stessa lettura del guard della nascita
        #    del ruolo, della check del cambio di natura e della domanda
        #    d'iscrizione. Un ruolo libero le ammette tutte; un ruolo vincolato
        #    con le righe della matrice tutte spente non ne ammette nessuna, e
        #    l'elenco e' vuoto.
        # ⛔ Fino al 2026-12-20 qui si leggeva la sola matrice
        #    (`fn_nature_ammesse_per_ruolo`) e le nature di dettaglio si
        #    filtravano per macro-tipologia: per il reseller, che ammette la
        #    persona fisica ma non il privato, il form proponeva il privato e
        #    il DB lo rifiutava al salvataggio. Nel BE la matrice non la legge
        #    piu' nessuno: la chiede il BB.
        # ⛔ Fino al 2026-12-09 c'era una query sulla matrice che leggeva
        #    «nessuna riga ATTIVA» come «ruolo libero»: con le righe tutte
        #    spente il form proponeva ogni natura, e il DB la rifiutava.
        sql_dettaglio = f"""
            {SQL_TIPI_SOGGETTO_DETTAGLIO}
              JOIN anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(
                       %s, script.fn_data_operativa()) n
                ON n.tipo_soggetto_dettaglio_id = tsd.id
             WHERE n.ammessa
             ORDER BY tsd.codice_interno
        """
        # 3. Le nature (l'enum) che hanno almeno una natura di dettaglio
        #    ammessa, nell'ordine dell'enum (il dominio). ⚠️ E' un riassunto
        #    per chi mostra, NON la regola: «persona fisica ammessa» non dice
        #    che il privato lo sia. Chi giudica un soggetto confronta la sua
        #    natura di dettaglio con `tipi_soggetto_dettaglio`.
        sql_nature = """
            SELECT ts.natura_soggetto
              FROM anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo(
                       %s, script.fn_data_operativa()) n
              JOIN config.tipi_soggetto ts ON ts.id = n.tipo_soggetto_id
             WHERE n.ammessa
             GROUP BY ts.natura_soggetto
             ORDER BY ts.natura_soggetto
        """
        with connection.cursor() as cursor:
            cursor.execute(sql_ruolo, [tipo_ruolo_codice])
            ruolo = row_to_dict(cursor)
            if not ruolo:
                return None

            # ⛔ Un elenco vuoto vuol dire «nessuna natura ammessa», non
            #    «nessun filtro»: il ruolo libero il BB lo rende gia' intero.
            cursor.execute(sql_nature, [ruolo["id"]])
            nature_ammesse = [n["natura_soggetto"] for n in rows_to_list(cursor)]

            cursor.execute(sql_dettaglio, [ruolo["id"]])
            dettagli = rows_to_list(cursor)

        # 4. Default tipo_soggetto_dettaglio per ruolo (codice_interno via
        # config.parameters, override gratuito per emittente). Usiamo
        # ruolo["codice_interno"] (validato dal DB) per costruire la chiave: evita
        # di propagare l'input utente raw nella stringa parametro.
        # Delega a ParameterRepository per coerenza con la firma di
        # script.fn_get_parameter_full.
        param_code = f"DEFAULT_TIPO_SOGGETTO_DETTAGLIO_{ruolo['codice_interno']}"
        # ⚠️ FACOLTATIVO (2026-10-11): il default e' una preferenza, non un
        #    obbligo — il seed lo dichiara per CL e FO, e il FE ripiega sul primo
        #    tipo ammesso. Con `get_parameter` un ruolo senza parametro
        #    (RIS_UMANA, EF) mandava in errore tutto il risolutore.
        default_codice = ParameterRepository().get_parameter_se_dichiarato(
            param_code, **(contesto_cascata or {}),
        )

        # Risolvi id dal codice_interno matchando i dettagli gia' caricati
        # (no extra query). Se il codice non e' tra i dettagli ammessi per
        # questo ruolo (config errata o cambio nature), default a None.
        default_id = next(
            (d["id"] for d in dettagli if d.get("codice_interno") == default_codice),
            None,
        ) if default_codice else None

        return {
            "tipo_ruolo": ruolo["codice_interno"],
            "tipo_ruolo_descrizione": ruolo["descrizione"],
            "nature_ammesse": nature_ammesse,
            "tipi_soggetto_dettaglio": dettagli,
            "default_tipo_soggetto_dettaglio_id": default_id,
            # ⭐ La soglia del catalogo della lista soggetti, non una costante:
            #    il resolver cerca con `listSoggetti`, cioe' con QUESTA lista, e
            #    il BB di ricerca filtra solo da `ricerca_min_caratteri` in su.
            #    Una soglia sua sarebbe una seconda sede dello stesso fatto — e
            #    se fosse piu' bassa di quella del catalogo, il resolver
            #    manderebbe termini che il BB ignora, e proporrebbe come
            #    suggerimenti i primi soggetti NON filtrati, senza errore.
            #    Il codice lista viene dalla dichiarazione che la ricerca usa.
            "min_search_length": soglia_ricerca(_RICERCA_SOGGETTI.lista_codice),
        }

    # Scopo: Recupera dati societari del soggetto (se esistono).
    # ⚠️ `data_costituzione` (2026-10-10): il verbo di scrittura riceve lo STATO
    #    INTERO, quindi il form deve poter rimandare tutto cio' che la riga ha.
    #    Un campo letto qui e non rimandato verrebbe azzerato al primo salvataggio.
    def get_dati_societari(self, soggetto_id: str) -> dict[str, Any] | None:
        sql = """
            SELECT ds.id, ds.forma_giuridica_id,
                   fg.descrizione AS forma_giuridica_descrizione,
                   fg.codice AS forma_giuridica_codice,
                   fg.rea_policy, fg.capitale_sociale_policy,
                   ds.id_prov_iscri_rea, ds.iscrizione_rea,
                   ds.capitale_sociale,
                   ds.socio_unico, ds.liquidazione,
                   ds.destinatario_fe, ds.pec_fatturazione, ds.codice_sdi,
                   ds.data_costituzione::text
              FROM anagrafiche.dati_societari ds
              LEFT JOIN config.forme_giuridiche fg ON fg.id = ds.forma_giuridica_id
             WHERE ds.soggetto_id = %s::uuid
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id])
            return row_to_dict(cursor)
