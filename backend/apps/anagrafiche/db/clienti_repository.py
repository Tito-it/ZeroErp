# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository per gestione clienti.
#        CRUD clienti, creazione istanza/BA, lista paginata.
#        Accesso DB-first via cursor e funzioni PostgreSQL.
# ------------------------------------------------------------

from __future__ import annotations

import json
from typing import Any

from django.db import connection

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    sql_order_clause,
    fetch_paged_with_total,
    fetchone_scalar,
    row_to_dict,
    rows_to_list,
    sql_lateral_primo_motivo,
)


# Chi chiede il tipo di garanzia proposto (`p_chi` di
# `anagrafiche.fn_garanzia_tipo_proposto`): lo STESSO del DEFAULT della colonna
# `anagrafiche.clienti.garanzia_tipo`. Il lettore lo passa come nome di funzione
# alla cascata dei parametri, quindi da questo valore dipende un override per
# funzione: con un nome diverso il form proporrebbe un tipo e il DB, per chi non
# lo dice, ne scriverebbe un altro.
CHI_GARANZIA_TIPO_PROPOSTO = "anagrafiche.clienti.garanzia_tipo"


# Whitelist colonne ammesse per ORDER BY: chiave = `campo_sorgente` del catalogo
# 'anagrafiche.clienti' (e' quello che `<ListaConfigurabile>` invia come
# sortField), valore = la colonna della vista `anagrafiche.vw_clienti_lista`,
# qualificata con il suo alias `v`.
#
# L'identificativo fiscale a video e' SEMPRE `id_fiscale_univoco_cf_piva` (la
# colonna GENERATED che unifica CF e P.IVA). `codice_fiscale` e `partita_iva`
# nudi non sono esposti da nessuna colonna della lista: fuori dalla whitelist.
_CLIENTI_ORDER_COLS: dict[str, str] = {
    c: f"v.{c}"
    for c in (
        "ragione_sociale_completa", "id_fiscale_univoco_cf_piva",
        "soggetto_codice", "ba_codice", "utility_descrizione", "stato_descrizione",
        "data_attivazione", "data_sospensione", "data_riattivazione", "data_chiusura",
        # Il segno del soggetto nato da un'iscrizione e non ancora verificato
        # (R-B7-1 del brief-db-accessi-area-clienti, 2026-12-08).
        "da_verificare",
    )
}

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo (`add_ricerca_full_condition`).
# ⭐ Tupla con alias `v`: la lista legge la vista che il catalogo le dichiara
#    (`vista_sql = vw_clienti_lista`), quindi il `campo_sorgente` e' un nome di
#    colonna vero anche nel `WHERE`.
# ⭐ L'id fiscale univoco e non CF e P.IVA separati (Tid, 2026-09-23): come
#    fornitori, soggetti ed emittenti. Fino al 2026-09-24 la ricerca era scritta
#    a mano qui e cercava `codice_fiscale` e `partita_iva` nudi, che nessuna
#    colonna della lista mostra. Nessun termine si perde: la colonna GENERATED
#    porta `cf || ' ' || piva` quando i due differiscono, altrimenti quello che c'e'.
_RICERCA_CLIENTI = RicercaFull(
    "anagrafiche.clienti",
    ("ragione_sociale_completa", "ba_codice", "soggetto_codice", "id_fiscale_univoco_cf_piva"),
)


# Il primo motivo per cui il reseller del cliente non si cambia (`[]` = si
# cambia): la STESSA check che il guard a05 del billing account solleva
# (`anagrafiche.fn_check_ba_reseller_modificabile`, brief-db-reseller §6.5
# punto 2), cosi' pulsante e rifiuto non possono divergere. La check e'
# DEFINER: conta i documenti anche fuori dal perimetro di chi guarda.
_LATERAL_CAMBIA_RESELLER = sql_lateral_primo_motivo(
    "anagrafiche.fn_check_ba_reseller_modificabile(cl.billing_account_id)",
    "cambia_reseller",
)


# ⛔ `CLIENTE_UPDATE_ALLOWED` RITIRATA il 2026-12-01 (T3 di
#    brief-db-revisione-anagrafiche, §33.6.1 riga 1; scelta (a) di Tid). Era la
#    copia BE dei campi editabili del cliente, nata quando la fn madre
#    `anagrafiche.fn_update_cliente` scartava in silenzio le chiavi estranee.
#    Da D-T3-6 la fn le rifiuta (`E_CAMPO_NON_AMMESSO`, 400 col campo): l'elenco
#    ha una sede sola, `c_ammesse` nella fn, come per la nascita
#    (`fn_crea_cliente`, dal 2026-10-18).


class ClientiRepository:
    """Accesso DB per clienti, istanze utilities e billing account."""

    # =================================================================
    # Helpers condivisi (riusabili da service per singoli step)
    # =================================================================

    # ⛔ `get_default_iva_id` RIMOSSA (2026-08-29, I0/D7-bis del brief
    #    brief-be-fe-iva-risolutore-e-regime-cliente): `anagrafiche.clienti.iva_id`
    #    non esiste piu'. Leggeva il parametro DEFAULT_IVA_ID per riempire una
    #    colonna NOT NULL senza default DB — cioe' faceva nascere ogni cliente con
    #    un codice IVA CHE NESSUNO AVEVA SCELTO, indistinguibile da uno scelto
    #    apposta. Il parametro di sistema resta a seed: qui muore il lettore.
    #    L'influenza del soggetto sull'IVA passa da un titolo documentato (D10),
    #    mai da un default appeso all'anagrafica.

    # Scopo: Verifica se l'utility ammette creazione manuale (richiede_pdp = false).
    def get_utility(self, utility_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT id, descrizione, codice, richiede_pdp
              FROM config.utilities
             WHERE id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [utility_id])
            return row_to_dict(cursor)

    # Scopo: Wrapper script.fn_check_user_can_create_ba. Vedi WIP refactor
    #        operatore-emittenti Q6 (la motivazione di dominio sta nel service).
    def check_user_can_create_ba(self, auth_user_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_check_user_can_create_ba(%s)",
                [auth_user_id],
            )
            row = cursor.fetchone()
        return bool(row[0]) if row else False

    # Scopo: Crea il cliente con la madre del DB `anagrafiche.fn_crea_cliente`:
    #        ruolo CL (get_or_create), la fornitura — un billing account NUOVO
    #        dal BB `fn_crea_billing_account` (istanza fittizia compresa, se non
    #        se ne indica una) oppure quello indicato —, la riga di clienti
    #        (senza stato: AT dalla data operativa), il contatto del ruolo se
    #        c'e' e gli indirizzi del ruolo. `billing_account` e `istanza` sono
    #        i campi del BA e dell'istanza NUOVI (`{}` con un BA esistente).
    #        Ritorna `(cliente_id, billing_account_id, istanza_utility_id,
    #        soggetto_ruolo_id)`.
    # ⭐ Dal 2026-10-18 (2b-2, lotto 5): fino ad allora i sei passi stavano nel
    #    service, ognuno con la sua INSERT.
    def crea_cliente(
        self, *,
        soggetto_id: str,
        utility_id: int,
        campi: dict[str, Any],
        billing_account: dict[str, Any],
        contatto: dict[str, Any] | None,
        indirizzi: list[dict[str, Any]],
        billing_account_id: int | None,
        istanza_utility_id: int | None,
        istanza: dict[str, Any],
    ) -> tuple[int, int, int, int]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT cliente_id, billing_account_id, istanza_utility_id, soggetto_ruolo_id
                  FROM anagrafiche.fn_crea_cliente(
                           p_soggetto_id        := %s::uuid,
                           p_utility_id         := %s::integer,
                           p_campi              := %s::jsonb,
                           p_billing_account    := %s::jsonb,
                           p_contatto           := %s::jsonb,
                           p_indirizzi          := %s::jsonb,
                           p_billing_account_id := %s::bigint,
                           p_istanza_utility_id := %s::bigint,
                           p_istanza            := %s::jsonb)
                """,
                [
                    soggetto_id, utility_id,
                    json.dumps(campi, default=str),
                    json.dumps(billing_account, default=str),
                    json.dumps(contatto) if contatto is not None else None,
                    json.dumps(indirizzi, default=str),
                    billing_account_id, istanza_utility_id,
                    json.dumps(istanza, default=str),
                ],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0]), int(row[1]), int(row[2]), int(row[3])

    # =================================================================
    # Validazione entita' esistenti
    # =================================================================

    # Scopo: Valida che un'istanza esista e appartenga al soggetto.
    # ⛔ Fino al 2026-10-08 leggeva anche `utility_id`, che su
    #    `istanze_utilities` NON esiste: la creazione di un cliente su un'istanza
    #    esistente rispondeva con un errore SQL (500), e i test col repository
    #    mockato non potevano vederlo. La utility e' del billing account: un'istanza
    #    ne ha uno per ogni utility (brief-db-istanza-nasce-col-ba, D-5).
    def get_istanza(self, istanza_utility_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT id, soggetto_id, fittizia, indirizzo_dettaglio_id
              FROM anagrafiche.istanze_utilities
             WHERE id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [istanza_utility_id])
            return row_to_dict(cursor)

    # Scopo: Valida che un billing account esista e appartenga all'istanza.
    def get_billing_account(self, billing_account_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT id, istanza_utility_id, soggetto_ruolo_id, utility_id, codice
              FROM anagrafiche.billing_account
             WHERE id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [billing_account_id])
            return row_to_dict(cursor)

    # =================================================================
    # Lista e dettaglio
    # =================================================================

    # Scopo: Lista paginata clienti con search e filtri.
    #        Join: clienti + istanza + BA + soggetto + utility + stato.
    #        Scope emittente fiscale: filtra i clienti i cui BA appartengono
    #        agli emittenti autorizzati per l'utente chiamante (refactor
    #        operatore-emittenti, follow-up BE-3.5). `emittente_ids=None`
    #        bypassa il filtro (admin globale, "0 emittenti");
    #        lista vuota ⇒ nessun risultato.
    # ⛔ Lo scope DELEGA alla composizione della policy dei BA —
    #    `script.fn_scope_ef_perimetro` sopra `script.fn_get_ba_emittente_sr_id`
    #    — come `billing_account_repository` e `istanze_utility_repository`
    #    (dal 2026-12-24; prima `script.fn_check_ba_visible_for_emittenti`, col
    #    NULL capovolto e il ramo «tutti» scritto a mano: B-12).
    #    Fino al 2026-09-13 la regola stava qui INLINE («mapping specifico,
    #    altrimenti default se il BA non ha mapping», per lasciare al planner
    #    il semi-join) e il commento la dichiarava «identica alla fn canonica»:
    #    dal changeSet `20260913-01` (D13) la regola del DB ha TRE livelli — in
    #    sessione un BA senza legame e' dell'operatore che sta agendo, non del
    #    default — e la copia inline sarebbe rimasta alla vecchia, in silenzio.
    #    Una regola, un posto: brief-db-ba-riserva-emittente-operatore-d13 §6.2.
    def list_clienti(
        self, *, search: str | None = None,
        utility_id: int | None = None,
        stato_cliente_id: int | None = None,
        da_verificare: bool | None = None,
        emittente_ids: list[int] | None = None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str = "ragione_sociale_completa", order_dir: str = "asc",
    ) -> tuple[list[dict[str, Any]], int]:
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=_CLIENTI_ORDER_COLS,
            default=_CLIENTI_ORDER_COLS["ragione_sociale_completa"],
            tiebreak="v.id",
        )
        conditions: list[str] = [
            "(%s::integer IS NULL OR v.utility_id = %s)",
            "(%s::integer IS NULL OR v.stato_cliente_id = %s)",
            "(%s::boolean IS NULL OR v.da_verificare = %s)",
            "script.fn_scope_ef_perimetro("
            "%s::bigint[], script.fn_get_ba_emittente_sr_id(v.billing_account_id))",
        ]
        params: list[Any] = [
            utility_id, utility_id,
            stato_cliente_id, stato_cliente_id,
            da_verificare, da_verificare,
            emittente_ids,
        ]
        # ⚠️ Sotto la soglia della lista (catalogo) il termine non filtra: fino al
        #    2026-09-24 la ricerca scritta a mano filtrava da un carattere (e
        #    senza `escape_ilike`: un `%` o un `_` facevano da jolly).
        add_ricerca_full_condition(conditions, params, search, _RICERCA_CLIENTI, alias="v")
        # ⭐ Dal 2026-09-24 la lista legge la VISTA che il catalogo le dichiara
        #    (`vista_sql = vw_clienti_lista`, `security_invoker`): fino a quel
        #    giorno questa query ne era una copia — stessi cinque join, stesse
        #    colonne — e il catalogo nominava una vista che la lista non leggeva
        #    (brief-be-ricerca-full-liste-residue §5.2). Una sola sede della
        #    forma della riga: una colonna nuova della lista si aggiunge alla vista.
        sql = f"""
            SELECT v.id,
                   v.billing_account_id,
                   v.istanza_utility_id,
                   v.soggetto_ruolo_id,
                   v.soggetto_id,
                   v.soggetto_codice,
                   v.ba_codice,
                   v.ragione_sociale_completa,
                   v.codice_fiscale,
                   v.partita_iva,
                   v.id_fiscale_univoco_cf_piva,
                   v.utility_descrizione,
                   v.utility_id,
                   v.stato_descrizione,
                   v.stato_codice_interno,
                   v.stato_codice,
                   v.data_attivazione,
                   v.data_chiusura,
                   v.data_sospensione,
                   v.data_riattivazione,
                   v.da_verificare,
                   COUNT(*) OVER () AS total_count
              FROM anagrafiche.vw_clienti_lista v
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: Le forniture non chiuse che un soggetto ha gia' con l'azienda su
    #        cui nascerebbe un cliente nuovo: quelle che un indirizzo dato «per
    #        tutte» (`tutte_le_forniture`) cambierebbe. Il form del cliente
    #        nuovo le nomina prima di chiederlo (D-F-7 di
    #        brief-db-fornitore-per-azienda §10.4).
    # ⭐ Le tre regole sono del DB, le stesse di `anagrafiche.fn_crea_cliente`:
    #    l'azienda della nascita (`fn_get_ba_nuovo_emittente_sr_id`), quella di
    #    ogni conto (`fn_get_ba_emittente_sr_id`) e «chiuso», che e' lo stato e
    #    non la data (`fn_stati_cliente_chiusi`).
    # ⚠️ La RLS non basta: in «Tutti gli emittenti» il super amministratore vede
    #    i conti di ogni azienda. Con un'azienda scelta la RLS restringe gia'.
    def list_altre_forniture(self, soggetto_id: str) -> list[dict[str, Any]]:
        sql = """
            SELECT v.id AS cliente_id,
                   v.ba_codice,
                   v.utility_id,
                   v.utility_descrizione,
                   v.stato_codice_interno,
                   v.stato_descrizione
              FROM anagrafiche.vw_clienti_lista v
             WHERE v.soggetto_id = %s::uuid
               AND v.stato_codice_interno <> ALL (anagrafiche.fn_stati_cliente_chiusi())
               AND script.fn_get_ba_emittente_sr_id(v.billing_account_id)
                   = (SELECT script.fn_get_ba_nuovo_emittente_sr_id(%s))
             ORDER BY v.utility_descrizione, v.ba_codice, v.id
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [soggetto_id, "anagrafiche.clienti_repository.list_altre_forniture"])
            return rows_to_list(cursor)

    # Scopo: Risolve la descrizione di un'utility per id (DEF-1, header
    #        filtri leggibili nell'export). Niente cache: lookup
    #        opportunistico (1-2 chiamate per richiesta export).
    def get_utility_descrizione(self, utility_id: int) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT descrizione FROM config.utilities WHERE id = %s",
                [utility_id],
            )
            row = cursor.fetchone()
            return row[0] if row else None

    # Scopo: Risolve la descrizione di uno stato cliente per id (DEF-1).
    def get_stato_cliente_descrizione(self, stato_id: int) -> str | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT descrizione_breve "
                "  FROM config.stati_cliente WHERE id = %s",
                [stato_id],
            )
            row = cursor.fetchone()
            return row[0] if row else None

    # Scopo: il tipo di garanzia PROPOSTO per un cliente nuovo, dal lettore del
    #        DEFAULT di colonna (`anagrafiche.fn_garanzia_tipo_proposto`, che
    #        legge il parametro `GARANZIA_TIPO_PROPOSTO` con la cascata di
    #        sessione) e con lo stesso `p_chi`: un override per funzione vale
    #        identico per il form e per il DB. ⛔ Non dal lettore dei parametri
    #        del backend: non passa la funzione, e il form mostrerebbe un tipo
    #        diverso da quello che il DB scrive per chi non lo dice.
    #        Fail-loud come la funzione (`E_CONFIG_MANCANTE`, `E_DEFAULT_ERRATO`).
    def get_garanzia_tipo_proposto(self) -> str:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_garanzia_tipo_proposto(%s)",
                [CHI_GARANZIA_TIPO_PROPOSTO],
            )
            # Una funzione scalare: una riga sempre, o un errore del DB.
            return cursor.fetchone()[0]

    # Scopo: Dettaglio completo di un cliente con dati istanza, BA, soggetto e FK descrizioni.
    def get_cliente(self, cliente_id: int) -> dict[str, Any] | None:
        sql = f"""
            SELECT cl.id,
                   cl.istanza_utility_id,
                   cl.billing_account_id,
                   cl.soggetto_ruolo_id,
                   cl.stato_cliente_id,
                   cl.utility_id,
                   cl.pdp_id,
                   cl.data_attivazione,
                   cl.data_sospensione,
                   cl.data_riattivazione,
                   cl.data_chiusura,
                   -- Stato evento corrente data-driven (Fase 4 refactor):
                   -- la fn DB risolve sosp vs riatt confrontando le date.
                   -- Pareggio = RIATTIVAZIONE. Niente logica nel frontend.
                   evt.data_evento_stato,
                   evt.tipo_evento_stato,
                   -- Pagamento — unico meccanismo: termine di catalogo +
                   -- modalita' (D-I). La coppia legacy tipo_gg_scadenza_ft /
                   -- nr_giorni_scadenza non si legge piu': le colonne cadono
                   -- con la 3a.5 del piano DB satelliti.
                   cl.termine_pagamento_id,
                   cl.modalita_pagamento_id,
                   -- ⛔ iva_id / cliente_pa / split_payment / codice_cig /
                   --    codice_cup / codice_commessa: colonne rimosse dal DB il
                   --    2026-08-29 (I0/I8). I due flag si leggono ora da
                   --    `anagrafiche.soggetti`, i tre codici da
                   --    `vendite.contratti`. Il dettaglio cliente NON ne tiene
                   --    una copia in sola lettura (Q2): un campo che ripete un
                   --    dato che vive altrove e' la premessa dell'errore che
                   --    questo cantiere sta chiudendo.
                   cl.servizio_da_fatturare,
                   -- Garanzia: il tipo e' il `codice_interno` di
                   -- `config.tipi_garanzia`; codice e descrizione dal catalogo,
                   -- anche per un tipo ritirato che il cliente tiene (la tendina
                   -- propone i soli tipi in uso, e senza queste due il campo
                   -- apparirebbe vuoto con un valore dentro).
                   cl.garanzia_tipo,
                   tg.codice AS garanzia_tipo_codice,
                   tg.descrizione AS garanzia_tipo_descrizione,
                   cl.garanzia_importo,
                   -- Soggetto
                   s.id AS soggetto_id,
                   s.ragione_sociale_completa,
                   s.codice_fiscale,
                   s.partita_iva,
                   s.tipo_soggetto_dettaglio_id,
                   -- Billing account
                   ba.codice AS ba_codice,
                   ba.fatturazione_ordini AS ba_fatturazione_ordini,
                   ba.parent_account_id AS ba_parent_account_id,
                   ba.valido_dal AS ba_valido_dal,
                   ba.valido_al AS ba_valido_al,
                   -- Categoria cliente (pricing v5 STADIO 2)
                   ba.categoria_cliente_id AS ba_categoria_cliente_id,
                   cc.codice AS ba_categoria_codice,
                   cc.descrizione AS ba_categoria_descrizione,
                   -- Reseller del billing account (brief-db-reseller §6.5):
                   -- la riga di `anagrafiche.resellers`, anche ritirata o
                   -- spenta (il picker non la propone piu', ma il cliente la
                   -- tiene). Sotto RLS del reseller: chi vede il billing
                   -- account e' dell'azienda del reseller (D-R-15).
                   ba.reseller_id AS ba_reseller_id,
                   rs.codice AS ba_reseller_codice,
                   rs.descrizione AS ba_reseller_descrizione,
                   rs.obsoleto_dal AS ba_reseller_obsoleto_dal,
                   -- Il pulsante «Cambia reseller»: famiglia 1 di api.md
                   -- §«Capability di riga» (flag, motivo e chiave dal verbo).
                   (cambia_reseller.reason IS NULL) AS can_cambia_reseller,
                   cambia_reseller.reason AS can_cambia_reseller_reason,
                   cambia_reseller.reason_key AS can_cambia_reseller_reason_key,
                   cambia_reseller.dettaglio AS can_cambia_reseller_dettaglio,
                   -- Istanza
                   iu.fittizia AS istanza_fittizia,
                   iu.indirizzo_dettaglio_id AS istanza_indirizzo_dettaglio_id,
                   iu.codice AS istanza_codice,
                   -- FK descrizioni
                   u.descrizione AS utility_descrizione,
                   sc.codice_interno AS stato_codice_interno,
                   sc.codice AS stato_codice,
                   sc.descrizione_breve AS stato_descrizione,
                   mp.descrizione AS modalita_pagamento_descrizione,
                   tp.descrizione AS termine_pagamento_descrizione
              FROM anagrafiche.clienti cl
              JOIN anagrafiche.istanze_utilities iu ON iu.id = cl.istanza_utility_id
              JOIN anagrafiche.soggetti s ON s.id = iu.soggetto_id
              JOIN anagrafiche.billing_account ba ON ba.id = cl.billing_account_id
              JOIN config.utilities u ON u.id = cl.utility_id
              JOIN config.stati_cliente sc ON sc.id = cl.stato_cliente_id
              LEFT JOIN config.modalita_pagamento mp ON mp.id = cl.modalita_pagamento_id
              LEFT JOIN config.termini_pagamento tp ON tp.id = cl.termine_pagamento_id
              LEFT JOIN config.tipi_garanzia tg ON tg.codice_interno = cl.garanzia_tipo
              LEFT JOIN anagrafiche.categorie_clienti cc ON cc.id = ba.categoria_cliente_id
              LEFT JOIN anagrafiche.resellers rs ON rs.id = ba.reseller_id
              {_LATERAL_CAMBIA_RESELLER}
              -- LATERAL: chiama fn_get_evento_stato_corrente_cliente per la riga corrente
              LEFT JOIN LATERAL anagrafiche.fn_get_evento_stato_corrente_cliente(cl.id)
                       AS evt(data_evento_stato, tipo_evento_stato) ON TRUE
             WHERE cl.id = %s
        """  # noqa: S608 — la LATERAL e' una costante di modulo, il valore e' un parametro
        with connection.cursor() as cursor:
            cursor.execute(sql, [cliente_id])
            return row_to_dict(cursor)

    # Scopo: Il picker del reseller di un billing account
    #        (`anagrafiche.fn_resellers_proponibili`): i reseller della sua
    #        azienda, accesi e non ritirati, per codice. INVOKER: vale la RLS
    #        del reseller. Billing account inesistente o fuori perimetro:
    #        nessuna riga.
    def list_resellers_proponibili(self, billing_account_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT reseller_id AS id, codice, descrizione
                  FROM anagrafiche.fn_resellers_proponibili(%s::bigint)
                """,
                [billing_account_id],
            )
            return rows_to_list(cursor)

    # Scopo: Il verbo del reseller (`anagrafiche.fn_assegna_reseller_billing_account`):
    #        da' `reseller_id` (None: lo toglie) alla famiglia intera del
    #        billing account in un'istruzione. I rifiuti sono dei guard del DB
    #        (documenti, famiglia, ritirato, spento, altra azienda: gli ultimi
    #        due al COMMIT). Ritorna quanti billing account ha scritto.
    def assegna_reseller(self, billing_account_id: int, reseller_id: int | None) -> int:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_assegna_reseller_billing_account(%s::bigint, %s::bigint)",
                [billing_account_id, reseller_id],
            )
            return int(fetchone_scalar(cursor))

    # Scopo: Aggiornamento atomico del cliente via funzione madre DB.
    #        Obiettivo: fondere in UNA sola statement SQL
    #        (anagrafiche.fn_update_cliente) la scrittura della categoria
    #        cliente sul billing_account e i campi editabili del cliente.
    #        Perimetro: o vanno a buon fine entrambe o rollback totale — niente
    #        piu' stato parziale con la categoria BA committata e l'UPDATE
    #        cliente fallito (fix analisi-fix-transazioni Classe A, finding #1;
    #        prima erano due UPDATE separati in autocommit).
    #        Risultato: dict {categoria_aggiornata, campi_aggiornati}. Il payload
    #        vuoto lo rifiuta il service PRIMA di chiamare qui (400).
    #        La fn e' SECURITY INVOKER: RLS e scope emittente su billing_account
    #        restano valutati come dal Python (vincolo invariante §2-bis).
    #
    #        Input:
    #          - ba_categoria_cliente_id: categoria da scrivere sul BA del
    #            cliente; None = categoria non toccata (colonna NOT NULL, mai a NULL).
    #          - cliente_fields: delta dei campi editabili. Le chiavi le decide
    #            la fn madre: una chiave che non ammette e'
    #            `E_CAMPO_NON_AMMESSO` (400, D-T3-6), e qui non se ne tiene
    #            una copia. Le stringhe vuote/whitespace sono normalizzate a
    #            NULL (la fn DB non normalizza: la disciplina null-vs-empty
    #            resta lato BE).
    #        ⚠️ Non e' il BB `execute_dynamic_update`: qui non si compone SQL,
    #           si spedisce un delta jsonb alla fn madre, che e' la whitelist.
    def update_cliente_atomico(
        self, cliente_id: int, *,
        ba_categoria_cliente_id: int | None,
        cliente_fields: dict[str, Any],
    ) -> dict[str, bool]:
        # Normalizzazione stringa-vuota -> None prima di serializzare il delta
        # in jsonb per la fn madre (che rifiuta da se' le chiavi estranee).
        # Empty -> NULL applicata a TUTTI i campi editabili: nessuno memorizza
        # legittimamente '' (interi, numerici, enum-char, codici opzionali), quindi
        # svuotare = azzerare. Evita una lista di colonne nullable da tenere in
        # sync col DB e protegge i cast tipati della fn (::integer/::numeric) dal
        # crash su '': i campi nullable si azzerano, i NOT NULL restano rifiutati
        # dal vincolo (input FE invalido, mai inviato dalle select).
        clean: dict[str, Any] = {}
        for k, v in cliente_fields.items():
            if isinstance(v, str) and not v.strip():
                v = None
            clean[k] = v
        with connection.cursor() as cursor:
            # Cast espliciti ai tipi dichiarati dalla fn: fn_update_cliente(
            # bigint, smallint, jsonb). psycopg invia gli int Python come int4;
            # int4->bigint e' implicito, ma int4->smallint (categoria_cliente_id)
            # e' un restringimento NON implicito -> senza ::smallint la
            # risoluzione dell'overload fallisce ("funzione non esiste") quando
            # la categoria e' un intero concreto (con NULL il tipo unknown si adatta).
            cursor.execute(
                """
                SELECT categoria_aggiornata, campi_aggiornati
                  FROM anagrafiche.fn_update_cliente(%s::bigint, %s::smallint, %s::jsonb)
                """,
                [cliente_id, ba_categoria_cliente_id, json.dumps(clean, default=str)],
            )
            row = cursor.fetchone()
            assert row is not None
        return {"categoria_aggiornata": bool(row[0]), "campi_aggiornati": bool(row[1])}
