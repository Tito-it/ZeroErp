# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository per accesso DB a tabelle email
#        (config.email_account, config.email_template, config.email_log).
#        Chiama anche le funzioni PG di risoluzione con fallback.
# ------------------------------------------------------------

from __future__ import annotations

import json
from datetime import date
from typing import Any

from django.db import connection


from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.services.email_constants import AMBITO_SISTEMA
from apps.core.db._helpers import (
    predicato_giorno_operativo,
    fetch_paged_with_total,
    RicercaFull,
    add_ricerca_full_condition,
    fetchone_scalar,
    jsonb_out,
    row_to_dict,
    rows_to_list,
    sql_order_clause,
)
from apps.core.db.sql_write_helpers import campi_jsonb, esegui_verbo, execute_dynamic_update
from apps.core.services import crypto_service


# Whitelist ORDER BY delle tre liste email: chiave = `campo_sorgente` che il
# frontend invia come sortField, valore = espressione SQL qualificata. Le
# descrizioni delle UO restano nude perche' sono alias di output della SELECT.
#
# Prima del 2026-08-01 le tre liste NON sapevano ordinare: l'ORDER BY era
# cablato nel repository (`ea.codice`, `et.codice, et.lingua`,
# `el.data_insert DESC`) e le view non leggevano nemmeno `order_by`. La lista
# log lo INVIAVA gia' — lo store manda `order_by=data_insert` — e veniva
# ignorato in silenzio.
EMAIL_ACCOUNT_ORDER_COLUMNS: dict[str, str] = {  # alias: ea = config.email_account
    "codice": "ea.codice",
    "descrizione": "ea.descrizione",
    "email_from": "ea.email_from",
    "smtp_host": "ea.smtp_host",
    "unita_organizzativa_descrizione": "unita_organizzativa_descrizione",
    "attivo": "ea.attivo",
}

EMAIL_TEMPLATE_ORDER_COLUMNS: dict[str, str] = {  # alias: et = config.email_template
    "codice": "et.codice",
    "lingua": "et.lingua",
    "oggetto": "et.oggetto",
    "unita_organizzativa_descrizione": "unita_organizzativa_descrizione",
    "attivo": "et.attivo",
}

# alias: el = config.email_log, ea = account, et = template
EMAIL_LOG_ORDER_COLUMNS: dict[str, str] = {
    "data_insert": "el.data_insert",
    "destinatario": "el.destinatario",
    "oggetto": "el.oggetto",
    "stato": "el.stato",
    "ambito": "el.ambito",
    "tentativi": "el.tentativi",
    "inviato_at": "el.inviato_at",
    "account_codice": "account_codice",
    "template_codice": "template_codice",
    "allegati_count": "allegati_count",
}


# Cosa si PUO' cercare nelle tre liste email; cosa si cerca lo dice il catalogo
# della lista (`add_ricerca_full_condition`, brief-be-ricerca-full-liste-residue
# §2), letto a ogni ricerca. Colonne semplici della tabella nel `FROM` (alias
# `ea`, `et`, `el`), proiettate con lo stesso nome: forma a tupla.
# ⭐ Soglie (brief §6): account e template sono tabelle di CONFIGURAZIONE e
#    cercano da un carattere (Tid, 2026-09-23); il log e' un registro, non
#    configurazione, e resta alla soglia di progetto (sotto soglia il termine
#    non filtra — prima del 2026-09-24 filtrava da un carattere). Le soglie le
#    dichiara il catalogo di ciascuna lista (`ricerca_min_caratteri`).
_RICERCA_EMAIL_ACCOUNT = RicercaFull("config.email_account", ("codice", "descrizione", "email_from"))
_RICERCA_EMAIL_TEMPLATE = RicercaFull("config.email_template", ("codice", "oggetto"))
_RICERCA_EMAIL_LOG = RicercaFull("config.email_log", ("destinatario", "oggetto"))


# Il filtro dello storico «le mail che allegano una stampa di QUESTO documento»
# (`list_logs`): un `EXISTS` sugli allegati `DOCUMENTO` della riga del registro
# (alias `el`), col documento detto da tipo e chiave. Due letterali, uno per
# colonna della chiave: l'uguaglianza passa dagli indici della sorgente.
_STAMPE_DEL_DOCUMENTO_PER_ID = (
    "EXISTS (SELECT 1"
    "          FROM config.email_allegato a"
    "          JOIN documenti.documenti_generati_file f"
    "            ON f.id = a.documento_generato_file_id"
    "          JOIN documenti.documenti_generati d"
    "            ON d.id = f.documento_generato_id"
    "         WHERE a.email_log_id = el.id"
    "           AND d.sorgente_tipo_id = %s"
    "           AND d.sorgente_id = %s)"
)
_STAMPE_DEL_DOCUMENTO_PER_UID = (
    "EXISTS (SELECT 1"
    "          FROM config.email_allegato a"
    "          JOIN documenti.documenti_generati_file f"
    "            ON f.id = a.documento_generato_file_id"
    "          JOIN documenti.documenti_generati d"
    "            ON d.id = f.documento_generato_id"
    "         WHERE a.email_log_id = el.id"
    "           AND d.sorgente_tipo_id = %s"
    "           AND d.sorgente_uid = %s::uuid)"
)


# ⛔ Le tre liste ordinano col BB `sql_order_clause` (2026-09-26, regola del
#    2): qui c'era `_email_order_clause`, una sua copia locale con lo spareggio
#    scritto a mano in ogni query e FISSO (`el.id DESC` anche ordinando ASC) —
#    il difetto che il BB corregge dal 2026-08-03.


class EmailRepository:
    """Accesso DB per config.email_account, config.email_template, config.email_log."""

    # ⭐ L'audit lo scrive il DB: `email_account`, `email_template` ed
    #    `email_outbox` montano `script.trgfn_audit_data_user_generic` (BEFORE
    #    INSERT/UPDATE, utente da `app.jwt_user`). Nessun UPDATE qui nomina
    #    `data_update` o `user_update`: riscriverli sarebbe la stessa regola su
    #    due livelli (2026-11-08, censimento di BE11 di brief-db-revisione-dbops).
    # ⛔ Nessun DELETE su account e template: si spengono (`attivo = false`),
    #    anche dopo aver spedito. Il DB rifiuta ogni cancellazione
    #    (`dbops.automation_delete_block` → `E_DELETE_NOT_ALLOWED`; sulla riga
    #    nata dal seed prima `E_SEED_RIGA_NON_CANCELLABILE`): un metodo che
    #    risponde solo con un errore sarebbe un contratto falso (Tid 2026-11-19,
    #    Q24 di brief-db-seed-primo-impianto-non-si-riscrive §16.14).
    # ⭐ Lista e dettaglio di account e template leggono il segno del seed
    #    dalla vista accanto alla tabella (`config.vw_email_{account,template}_seed`,
    #    LEFT JOIN sull'id): `nata_dal_seed` e `campi_del_software`, i campi che
    #    il form spegne. Vengono dalle stesse funzioni del guard che rifiuta
    #    (`E_SEED_COLONNA_DEL_SOFTWARE`): qui nessun predicato sul registro e
    #    nessun elenco di colonne, o il campo spento e il rifiuto divergono.

    # -------------------------------------------------------
    # Email Account — CRUD + risoluzione
    # -------------------------------------------------------

    # Scopo: Lista account email con filtri opzionali, paginazione e conteggio.
    def list_accounts(
        self,
        *,
        search: str | None = None,
        attivo_only: bool = True,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
        order_by: str | None = None,
        order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        conditions: list[str] = []
        params: list[Any] = []

        if attivo_only:
            conditions.append("ea.attivo IS TRUE")
        add_ricerca_full_condition(
            conditions, params, search, _RICERCA_EMAIL_ACCOUNT, alias="ea",
        )

        where = " AND ".join(conditions) if conditions else "TRUE"
        order_clause = sql_order_clause(
            order_by, order_dir,
            colonne=EMAIL_ACCOUNT_ORDER_COLUMNS, default="ea.codice", tiebreak="ea.id",
        )
        sql = f"""
            SELECT ea.id, ea.codice, ea.descrizione,
                   ea.unita_organizzativa_id,
                   uo.descrizione AS unita_organizzativa_descrizione,
                   ea.smtp_host, ea.smtp_port, ea.smtp_use_tls, ea.smtp_use_ssl,
                   ea.smtp_username, ea.email_from, ea.email_reply_to,
                   ea.attivo,
                   seed.nata_dal_seed, seed.campi_del_software,
                   COUNT(*) OVER() AS total_count
              FROM config.email_account ea
              LEFT JOIN config.unita_organizzative uo ON uo.id = ea.unita_organizzativa_id
              LEFT JOIN config.vw_email_account_seed seed ON seed.email_account_id = ea.id
             WHERE {where}
             ORDER BY {order_clause}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: Dettaglio singolo account per ID con password crittografata (uso interno service).
    # ⚠️ Legge anche gli account SPENTI, e porta `attivo`: un account che ha
    #    spedito si spegne e non si cancella (Q24), quindi l'id scritto su un
    #    log puo' essere di un account spento. Decide il chiamante — il rilancio
    #    risolve un account acceso, il test di connessione prova quello chiesto.
    def get_account_with_password(self, account_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT id, codice, smtp_host, smtp_port, smtp_use_tls, smtp_use_ssl,
                   smtp_username, smtp_password_encrypted, email_from, email_reply_to,
                   attivo
              FROM config.email_account
             WHERE id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [account_id])
            return row_to_dict(cursor)

    # Scopo: Dettaglio singolo account email per ID (senza password in chiaro).
    #        Include flag `has_smtp_password` (derivato da smtp_password_encrypted IS NOT NULL)
    #        e `meta` jsonb decodificato — usati dalla view detail per derivare
    #        capability `can_test` e ultimo esito test (Fase 6).
    def get_account(self, account_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT ea.id, ea.codice, ea.descrizione,
                   ea.unita_organizzativa_id,
                   uo.descrizione AS unita_organizzativa_descrizione,
                   ea.smtp_host, ea.smtp_port, ea.smtp_use_tls, ea.smtp_use_ssl,
                   ea.smtp_username, ea.email_from, ea.email_reply_to,
                   ea.attivo,
                   ea.smtp_password_encrypted IS NOT NULL AS has_smtp_password,
                   ea.meta,
                   seed.nata_dal_seed, seed.campi_del_software
              FROM config.email_account ea
              LEFT JOIN config.unita_organizzative uo ON uo.id = ea.unita_organizzativa_id
              LEFT JOIN config.vw_email_account_seed seed ON seed.email_account_id = ea.id
             WHERE ea.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [account_id])
            return row_to_dict(cursor)

    # Scopo: Crea un nuovo account email. La password SMTP viene crittografata.
    def create_account(
        self,
        *,
        codice: str,
        descrizione: str,
        smtp_host: str,
        smtp_port: int,
        smtp_use_tls: bool,
        smtp_use_ssl: bool,
        smtp_username: str,
        smtp_password: str,
        email_from: str,
        email_reply_to: str | None = None,
        unita_organizzativa_id: int | None = None,
        attivo: bool = True,
    ) -> int:
        encrypted_pw = crypto_service.encrypt(smtp_password) if smtp_password else None
        # `codice_interno` e' la chiave logica IMMUTABILE (NOT NULL, lockata,
        # nessun default DB): qui il `codice` e' MUTABILE (in _ACCOUNT_UPDATE_COLS),
        # quindi codice_interno va fissato = codice alla create e poi resta stabile
        # anche se il codice viene rinominato. Senza, l'INSERT viola NOT NULL
        # (colonna aggiunta dal DB in 20260629-05, vedi analisi-hardcoded-codice.md §4 #2).
        sql = """
            INSERT INTO config.email_account
                (codice, codice_interno, descrizione, unita_organizzativa_id,
                 smtp_host, smtp_port, smtp_use_tls, smtp_use_ssl,
                 smtp_username, smtp_password_encrypted,
                 email_from, email_reply_to, attivo)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s)
            RETURNING id
        """
        params = [
            codice, codice, descrizione, unita_organizzativa_id,
            smtp_host, smtp_port, smtp_use_tls, smtp_use_ssl,
            smtp_username, encrypted_pw,
            email_from, email_reply_to, attivo,
        ]
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return fetchone_scalar(cursor)

    # Colonne aggiornabili — whitelist per prevenire SQL injection da kwargs
    _ACCOUNT_UPDATE_COLS = frozenset({
        "codice", "descrizione", "unita_organizzativa_id",
        "smtp_host", "smtp_port", "smtp_use_tls", "smtp_use_ssl",
        "smtp_username", "email_from", "email_reply_to", "attivo",
    })

    # Scopo: Aggiorna un account email (BB `execute_dynamic_update`, dal
    #        2026-09-26). Se smtp_password fornita, la ri-crittografa: la
    #        password in chiaro NON passa dal BB (lo strip la cambierebbe), ci
    #        passa il cifrato, che non ha spazi ai bordi.
    #        ⛔ Whitelist RIGIDA: una chiave fuori `_ACCOUNT_UPDATE_COLS` e'
    #        RuntimeError (fino a quel giorno veniva scartata in silenzio). La
    #        PATCH admin compone i kwargs da una lista letterale di campi.
    #        `smtp_password_encrypted` NON e' un kwarg ammesso: la scrive solo
    #        questo metodo, dalla password in chiaro.
    def update_account(self, account_id: int, **kwargs: Any) -> bool:
        raw_pw = kwargs.pop("smtp_password", None)
        values: dict[str, Any] = dict(kwargs)
        allowed: frozenset[str] = self._ACCOUNT_UPDATE_COLS
        if raw_pw:
            if "smtp_password_encrypted" in values:
                raise RuntimeError(
                    "update_account: smtp_password_encrypted non e' un kwarg ammesso"
                )
            values["smtp_password_encrypted"] = crypto_service.encrypt(raw_pw)
            allowed = allowed | {"smtp_password_encrypted"}
        return execute_dynamic_update(
            "config.email_account", account_id, values,
            allowed=allowed,
        )

    # Scopo: Persiste in `email_account.meta` l'esito dell'ultimo test SMTP.
    #        outcome ∈ {"SUCCESS", "FAILED"}; tested_at ISO-8601 UTC.
    #        message: testo opzionale (es. errore SMTP). Usa jsonb_set
    #        per non sovrascrivere altre chiavi presenti in meta.
    def update_account_last_test(
        self,
        account_id: int,
        *,
        outcome: str,
        tested_at: str,
        message: str | None = None,
    ) -> bool:
        sql = """
            UPDATE config.email_account
               SET meta = COALESCE(meta, '{}'::jsonb)
                          || jsonb_build_object(
                              'last_test_outcome', %s::text,
                              'last_test_at', %s::text,
                              'last_test_message', %s::text
                          )
             WHERE id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [outcome, tested_at, message, account_id])
            return cursor.rowcount > 0

    # Scopo: Risolve account email per reparto con fallback via funzione PG.
    def resolve_account(self, unita_organizzativa_id: int | None = None) -> dict[str, Any] | None:
        sql = "SELECT config.fn_resolve_email_account(%s) AS result"
        with connection.cursor() as cursor:
            cursor.execute(sql, [unita_organizzativa_id])
            row = cursor.fetchone()
            if row and row[0]:
                return jsonb_out(row[0])
        return None

    # -------------------------------------------------------
    # Email Template — CRUD + risoluzione
    # -------------------------------------------------------

    # Scopo: Lista template email con filtri, paginazione e conteggio.
    def list_templates(
        self,
        *,
        search: str | None = None,
        codice: str | None = None,
        attivo_only: bool = True,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
        order_by: str | None = None,
        order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        conditions: list[str] = []
        params: list[Any] = []

        if attivo_only:
            conditions.append("et.attivo IS TRUE")
        if codice:
            # Il codice a DB e' normalizzato (CODICE_MAIUSCOLO): il filtro
            # dell'operatore si confronta con la stessa funzione del trigger.
            conditions.append("et.codice = script.fn_codice_normalizzato(%s)")
            params.append(codice)
        add_ricerca_full_condition(
            conditions, params, search, _RICERCA_EMAIL_TEMPLATE, alias="et",
        )

        where = " AND ".join(conditions) if conditions else "TRUE"
        # Default storico a due chiavi (`codice, lingua`): un template esiste in
        # piu' lingue, e separarle a video renderebbe la lista illeggibile.
        order_clause = sql_order_clause(
            order_by, order_dir,
            colonne=EMAIL_TEMPLATE_ORDER_COLUMNS,
            default_clause="et.codice ASC, et.lingua ASC", tiebreak="et.id",
        )
        sql = f"""
            SELECT et.id, et.codice,
                   et.unita_organizzativa_id,
                   uo.descrizione AS unita_organizzativa_descrizione,
                   et.tipo_prestazione_id,
                   et.lingua, et.oggetto,
                   et.variabili_disponibili,
                   et.attivo,
                   seed.nata_dal_seed, seed.campi_del_software,
                   COUNT(*) OVER() AS total_count
              FROM config.email_template et
              LEFT JOIN config.unita_organizzative uo ON uo.id = et.unita_organizzativa_id
              LEFT JOIN config.vw_email_template_seed seed ON seed.email_template_id = et.id
             WHERE {where}
             ORDER BY {order_clause}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: Dettaglio singolo template email per ID (incluso corpo).
    def get_template(self, template_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT et.id, et.codice,
                   et.unita_organizzativa_id,
                   uo.descrizione AS unita_organizzativa_descrizione,
                   et.tipo_prestazione_id,
                   et.lingua, et.oggetto, et.corpo_html, et.corpo_testo,
                   et.variabili_disponibili,
                   et.attivo,
                   seed.nata_dal_seed, seed.campi_del_software
              FROM config.email_template et
              LEFT JOIN config.unita_organizzative uo ON uo.id = et.unita_organizzativa_id
              LEFT JOIN config.vw_email_template_seed seed ON seed.email_template_id = et.id
             WHERE et.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [template_id])
            return row_to_dict(cursor)

    # Scopo: Crea un nuovo template email.
    def create_template(
        self,
        *,
        codice: str,
        oggetto: str,
        corpo_html: str,
        corpo_testo: str | None = None,
        lingua: str = "it",
        unita_organizzativa_id: int | None = None,
        tipo_prestazione_id: int | None = None,
        variabili_disponibili: list[str] | None = None,
        attivo: bool = True,
    ) -> int:
        sql = """
            INSERT INTO config.email_template
                (codice, unita_organizzativa_id, tipo_prestazione_id,
                 lingua, oggetto, corpo_html, corpo_testo,
                 variabili_disponibili, attivo)
            VALUES (%s, %s, %s, %s, %s, %s, %s, %s::jsonb, %s)
            RETURNING id
        """
        params = [
            codice, unita_organizzativa_id, tipo_prestazione_id,
            lingua, oggetto, corpo_html, corpo_testo,
            json.dumps(variabili_disponibili or []),
            attivo,
        ]
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return fetchone_scalar(cursor)

    _TEMPLATE_UPDATE_COLS = frozenset({
        "codice", "oggetto", "corpo_html", "corpo_testo", "lingua",
        "unita_organizzativa_id", "tipo_prestazione_id",
        "variabili_disponibili", "attivo",
    })

    # Scopo: Aggiorna un template email. `variabili_disponibili` (lista) va a
    #        ::jsonb via il BB (niente pre-dump manuale); whitelist colonne.
    def update_template(self, template_id: int, **kwargs: Any) -> bool:
        return execute_dynamic_update(
            "config.email_template", template_id, kwargs,
            allowed=self._TEMPLATE_UPDATE_COLS,
        )

    # Scopo: Risolve template email per codice/reparto/tipo/lingua/tipo di
    #        documento con fallback PG. La precedenza fra le dimensioni la dice
    #        la funzione (D-22: il tipo di documento prima del reparto).
    # ⭐ `sorgente_tipo_id` e' la quinta dimensione (lotto F, 2026-12-20): il
    #    testo dell'`INVIO_DOCUMENTO` per tipo di documento. Si passa sempre,
    #    anche NULL: la firma e' una.
    def resolve_template(
        self,
        codice: str,
        unita_organizzativa_id: int | None = None,
        tipo_prestazione_id: int | None = None,
        lingua: str = "it",
        sorgente_tipo_id: int | None = None,
    ) -> dict[str, Any] | None:
        sql = "SELECT config.fn_resolve_email_template(%s, %s, %s, %s, %s::bigint) AS result"
        with connection.cursor() as cursor:
            cursor.execute(
                sql, [codice, unita_organizzativa_id, tipo_prestazione_id, lingua, sorgente_tipo_id],
            )
            row = cursor.fetchone()
            if row and row[0]:
                return jsonb_out(row[0])
        return None

    # -------------------------------------------------------
    # Email Log — Insert + consultazione
    # -------------------------------------------------------

    # Scopo: Inserisce un record nel log email: dal 2026-12-20 le sole mail
    #        di SISTEMA (`config.fn_accoda_email_sistema`).
    def insert_log(
        self,
        *,
        email_account_id: int | None,
        email_template_id: int | None,
        destinatario: str,
        destinatari_cc: list[str] | None = None,
        oggetto: str,
        corpo_inviato_html: str | None = None,
        corpo_inviato_testo: str | None = None,
        stato: str = "PENDING",
        # ⛔ Nessun default, come su `create_outbox` (2026-09-05). `ambito`
        #    classifica A CHI APPARTIENE l'email, ed e' la colonna su cui il
        #    database sta per montare una policy di lettura: un valore di
        #    RIPIEGO non puo' fare da cancello di sicurezza, o basta un campo
        #    dimenticato per classificare come segreta una riga qualunque.
        #    Prerequisito dichiarato dal team DB per la policy su
        #    `config.email_log` (brief residui §1-nonies).
        ambito: str,
        unita_organizzativa_id: int | None = None,
        pratica_id: int | None = None,
        auth_user_id: int | None = None,
        contesto_json: dict[str, Any] | None = None,
        # ⭐ Le due colonne che reggono la visibilita' di una mail che non e' di
        #    sistema (brief-db-email-visibilita-per-ambito, D-5):
        #    - `emittente_fiscale_id`: l'azienda. Obbligatoria fuori da
        #      `SISTEMA` (`chk_email_log_ambito_emittente`, dal 2026-09-05) —
        #      e fino al 2026-09-25 questo INSERT NON la scriveva: ogni mail
        #      `OPERATORE`/`REPARTO` sul log veniva rifiutata;
        #    - `creato_da_user_id`: CHI L'HA SCRITTA, obbligatorio per
        #      `OPERATORE` (`chk_email_log_operatore_creatore`). ⛔ Non e'
        #      `auth_user_id`, che e' l'utente DI CUI la mail parla. Dalla bozza
        #      si copia il suo autore; in un invio diretto e' chi fa la
        #      richiesta. ⛔ Non un DEFAULT dal GUC: un super admin che spedisce
        #      la bozza di un altro ne diventerebbe l'autore.
        #    Sulla porta di sistema non passano: una mail `SISTEMA` non ha ne'
        #    azienda ne' autore.
        emittente_fiscale_id: int | None = None,
        creato_da_user_id: int | None = None,
    ) -> int:
        # ⛔ LE EMAIL DI SISTEMA PASSANO DA UNA PORTA LORO, e non e' una
        #    preferenza di stile: dal 2026-09-05 `config.email_log` ha la RLS
        #    accesa, e la policy ammette in scrittura solo il super admin o
        #    l'identita' tecnica di `send_pending_emails`. Un reset password
        #    nasce su un endpoint NON autenticato — nessuna sessione, nessuna
        #    GUC — e un invito puo' partire da un admin che super admin non e':
        #    misurato il 2026-09-05, entrambi venivano RIFIUTATI.
        # ⭐ `config.fn_accoda_email_sistema` e' `SECURITY DEFINER` e sa scrivere
        #    UNA COSA SOLA: `ambito='SISTEMA'`, emittente `NULL`. Non prende
        #    l'ambito come parametro proprio per non essere una porta di
        #    servizio con cui scrivere qualunque riga aggirando la policy.
        # ⚠️ Il bivio guarda LA RIGA, non il chiamante: `_send_smtp` e
        #    `spedisci_riga_registro` arrivano qui sia dal percorso senza sessione sia
        #    dal worker, che l'identita' ce l'ha. E' l'ambito a decidere.
        if ambito == AMBITO_SISTEMA:
            with connection.cursor() as cursor:
                cursor.execute(
                    """
                    SELECT config.fn_accoda_email_sistema(
                        p_destinatario           => %s,
                        p_oggetto                => %s,
                        p_corpo_html             => %s,
                        p_corpo_testo            => %s,
                        p_email_account_id       => %s,
                        p_email_template_id      => %s,
                        p_auth_user_id           => %s,
                        p_contesto_json          => %s::jsonb,
                        p_unita_organizzativa_id => %s,
                        p_destinatari_cc         => %s,
                        p_pratica_id             => %s)
                    """,
                    [
                        destinatario, oggetto, corpo_inviato_html, corpo_inviato_testo,
                        email_account_id, email_template_id, auth_user_id,
                        json.dumps(contesto_json or {}),
                        unita_organizzativa_id, destinatari_cc, pratica_id,
                    ],
                )
                return fetchone_scalar(cursor)

        # ⛔ LA MAIL D'AZIENDA NON NASCE QUI (2026-12-20, lotto G di
        #    brief-db-email-documenti-stampati): la sua riga del registro la
        #    scrive solo `config.fn_email_bozza_conferma`, insieme alla bozza
        #    READY e alla copia degli allegati (`bozza_conferma`). Fuori dalla
        #    bozza si spediscono solo mail di sistema (W18): una chiamata qui
        #    con un altro ambito e' il patto rotto, non un input.
        raise RuntimeError(
            f"una mail d'azienda (ambito={ambito!r}) nasce dalla conferma della bozza, "
            "non da insert_log"
        )

    # Scopo: Aggiorna stato di un record log email (SENT, FAILED, RETRY,
    #        SIMULATA). ⚠️ L'elenco autorevole e' il `CHECK`
    #        `chk_email_log_stato`, specchiato in
    #        `email_constants.STATI_EMAIL_LOG`: qui si dice
    #        cosa passa di qua, non cosa e' ammesso.
    #
    # ⛔ `ambito` NON ha un default, e serve a scegliere la porta — non a
    #    descrivere la riga. Su una `SISTEMA` l'UPDATE diretto e' rifiutato
    #    dalla policy per lo stesso motivo per cui lo era l'INSERT: chi ha
    #    appena spedito un reset password non ha una sessione.
    # ⭐ `config.fn_chiudi_email_sistema` tocca SOLO righe `SISTEMA` e SOLO i
    #    campi dell'esito. ⚠️ Se la riga non e' di sistema **solleva**, e quel
    #    rifiuto NON va trasformato in un ripiego sull'UPDATE diretto: dice che
    #    qualcuno sta usando la porta di sistema per l'email di un'azienda, ed e'
    #    il solo posto in cui quel difetto si vede.
    # ⭐ L'ACCOUNT SEGUE L'INVIO (brief-db-seed-primo-impianto-non-si-riscrive
    #    §16.16, R5): `email_account_id` e' l'account da cui la mail e' partita
    #    in questo tentativo, e si scrive con ogni esito — anche un FAILED e' un
    #    tentativo partito da li'. `None` lascia la colonna com'e', sulle due
    #    porte allo stesso modo (`COALESCE`, come `inviato_at` nella funzione).
    def update_log_stato(
        self,
        log_id: int,
        stato: str,
        *,
        ambito: str,
        errore: str | None = None,
        inviato_at: str | None = None,
        email_account_id: int | None = None,
    ) -> bool:
        if ambito == AMBITO_SISTEMA:
            with connection.cursor() as cursor:
                cursor.execute(
                    "SELECT config.fn_chiudi_email_sistema("
                    "%s, %s, %s, %s::timestamptz, %s::integer)",
                    [log_id, stato, errore, inviato_at, email_account_id],
                )
                return bool(fetchone_scalar(cursor))

        # ⭐ Dal 2026-12-20 (D-16 di brief-db-email-documenti-stampati) l'esito
        #    di una mail d'azienda passa da `config.fn_email_chiudi_esito`: il
        #    registro e' immutabile fuori dalle colonne dell'esito (R-6), una
        #    riga arrivata a un esito finale non cambia piu'
        #    (`E_EMAIL_LOG_ESITO_CHIUSO`), e il verbo porta con se' la bozza
        #    (READY finche' il job ha tentativi, D-28) e l'evento
        #    `INVIATO_EMAIL` sui documenti allegati (D-12, D-17, D-18). La
        #    chiamano l'operatore che ha `invia_email` e il processo d'invio.
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT config.fn_email_chiudi_esito("
                "%s::bigint, %s, %s, %s::timestamptz, %s::integer)",
                [log_id, stato, errore, inviato_at, email_account_id],
            )
            return bool(fetchone_scalar(cursor))

    # Scopo: Lista log email con filtri, paginazione e conteggio.
    # ⭐ I filtri dello storico (brief-db-email-documenti-stampati §7, analisi
    #    §3.2, 2026-12-20) sono FILTRI, non permessi: le righe che si vedono le
    #    decide la RLS (D-4: vedere il documento non da' la sua mail).
    #    - `soggetto_ruolo_id`: lo storico della controparte (la colonna che il
    #      verbo della conferma copia dalla bozza);
    #    - `documento_generato_id`: le mail che allegano un file di quella stampa;
    #    - `sorgente_tipo_id` + chiave della sorgente: le mail che allegano una
    #      qualunque stampa di quel documento (tutte le stampe di un ordine). La
    #      chiave e' il testo dell'id o dell'uid del documento, risolta con
    #      `script.fn_sorgente_chiave` secondo il `key_selector` (BB
    #      `DocumentiRepository.chiave_sorgente`);
    #    - `creato_da_user_id`: «solo le mie» (l'autore, R-4).
    # ⛔ I due filtri del documento passano da `EXISTS` sugli allegati
    #    `DOCUMENTO` del registro: la riga del registro e' cio' che e' partito,
    #    e i suoi allegati sono storia (D-20).
    def list_logs(
        self,
        *,
        search: str | None = None,
        stato: str | None = None,
        ambito: str | None = None,
        unita_organizzativa_id: int | None = None,
        pratica_id: int | None = None,
        soggetto_ruolo_id: int | None = None,
        documento_generato_id: int | None = None,
        sorgente_tipo_id: int | None = None,
        sorgente_chiave: str | None = None,
        creato_da_user_id: int | None = None,
        data_da: date | None = None,
        data_a: date | None = None,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
        order_by: str | None = None,
        order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        conditions: list[str] = []
        params: list[Any] = []

        if stato:
            conditions.append("el.stato = %s")
            params.append(stato)
        if ambito:
            conditions.append("el.ambito = %s")
            params.append(ambito)
        if unita_organizzativa_id is not None:
            conditions.append("el.unita_organizzativa_id = %s")
            params.append(unita_organizzativa_id)
        if pratica_id is not None:
            conditions.append("el.pratica_id = %s")
            params.append(pratica_id)
        if soggetto_ruolo_id is not None:
            conditions.append("el.soggetto_ruolo_id = %s")
            params.append(soggetto_ruolo_id)
        if creato_da_user_id is not None:
            conditions.append("el.creato_da_user_id = %s")
            params.append(creato_da_user_id)
        if documento_generato_id is not None:
            conditions.append(
                "EXISTS (SELECT 1"
                "          FROM config.email_allegato a"
                "          JOIN documenti.documenti_generati_file f"
                "            ON f.id = a.documento_generato_file_id"
                "         WHERE a.email_log_id = el.id"
                "           AND f.documento_generato_id = %s)"
            )
            params.append(documento_generato_id)
        if sorgente_tipo_id is not None:
            # ⚠️ La chiave e' obbligatoria col tipo: un tipo senza documento
            #    sarebbe «tutte le mail di tutti gli ordini», che nessuno storico
            #    chiede. Lo garantisce la view; qui e' il patto.
            if sorgente_chiave is None:
                raise RuntimeError("filtro per sorgente senza la chiave del documento")
            # ⭐ La chiave del documento la risolve il DB PRIMA della query,
            #    col BB `DocumentiRepository.chiave_sorgente`
            #    (`script.fn_sorgente_chiave`: id o uid secondo il tipo), come
            #    la scrive la stampa. Una chiave che il tipo non riconosce, o un
            #    documento che non si vede, e' un errore del DB, non una lista
            #    vuota.
            # ⛔ Non dentro la query, con `IS NOT DISTINCT FROM` sulle due
            #    colonne (com'era fino al 2026-12-20): quel confronto non usa
            #    un indice, e l'`EXISTS` scorreva TUTTE le stampe del tipo. Con
            #    l'uguaglianza sulla sola colonna valorizzata passa dagli
            #    indici della sorgente (EXPLAIN come applicazione, stesso giorno).
            # ⚠️ L'import e' nel corpo: `core` non dipende da `documenti` al
            #    caricamento (come `contenuto_allegato`).
            from apps.documenti.db.documenti_repository import DocumentiRepository

            sorgente_id, sorgente_uid = DocumentiRepository().chiave_sorgente(
                sorgente_tipo_id=sorgente_tipo_id, chiave=sorgente_chiave,
            )
            # Una sola delle due colonne e' valorizzata (`key_selector`).
            if sorgente_id is not None:
                conditions.append(_STAMPE_DEL_DOCUMENTO_PER_ID)
                params.extend([sorgente_tipo_id, sorgente_id])
            else:
                conditions.append(_STAMPE_DEL_DOCUMENTO_PER_UID)
                params.extend([sorgente_tipo_id, sorgente_uid])
        # Giorni dell'AZIENDA, `data_a` incluso (BB, brief un-solo-fuso-aziendale B-4).
        giorno_sql, giorno_params = predicato_giorno_operativo("el.data_insert", data_da, data_a)
        conditions.append(giorno_sql)
        params.extend(giorno_params)
        add_ricerca_full_condition(conditions, params, search, _RICERCA_EMAIL_LOG, alias="el")

        where = " AND ".join(conditions) if conditions else "TRUE"
        # Default `data_insert DESC`: un log si legge dal piu' recente.
        order_clause = sql_order_clause(
            order_by, order_dir,
            colonne=EMAIL_LOG_ORDER_COLUMNS, default="el.data_insert", default_desc=True, tiebreak="el.id",
        )
        # `emittente_ragione_sociale` e' la colonna 872 del catalogo (lista
        # `config.email_log`, D-4 del brief perimetro-emittente-cataloghi-
        # globali, 2026-09-18). ⚠️ Dal 2026-12-20 (D-15 di
        # brief-db-email-documenti-stampati) la posta d'azienda si vede dentro
        # UN'azienda scelta, anche dal super admin: la lista resta certificata
        # multi-emittente (scelta (a) di Tid, §7-bis), perche' senza azienda il
        # DB le da' le sole righe `SISTEMA`, che un emittente non ce l'hanno.
        # ⭐ `allegati_count` (2026-12-21, la colonna «Allegati» dello storico):
        #    le righe del TENTATIVO, cioe' cio' che e' partito, non quelle della
        #    bozza. Passa da `ix_email_allegato_log_id`, e la RLS degli allegati
        #    segue quella della mail.
        sql = f"""
            SELECT el.id, el.destinatario, el.destinatari_cc, el.oggetto,
                   el.stato, el.errore, el.tentativi, el.inviato_at,
                   el.ambito, el.rispondi_a, el.unita_organizzativa_id, el.pratica_id,
                   el.auth_user_id, el.creato_da_user_id, el.soggetto_ruolo_id,
                   el.email_outbox_id, el.data_insert,
                   ea.codice AS account_codice,
                   et.codice AS template_codice,
                   el.emittente_fiscale_id,
                   s_ef.ragione_sociale_completa AS emittente_ragione_sociale,
                   (SELECT COUNT(*)
                      FROM config.email_allegato a
                     WHERE a.email_log_id = el.id) AS allegati_count,
                   COUNT(*) OVER() AS total_count
              FROM config.email_log el
              LEFT JOIN config.email_account ea ON ea.id = el.email_account_id
              LEFT JOIN config.email_template et ON et.id = el.email_template_id
              LEFT JOIN anagrafiche.emittenti_fiscali ef
                     ON ef.id = el.emittente_fiscale_id
              LEFT JOIN anagrafiche.soggetti_ruoli sr_ef
                     ON sr_ef.id = ef.soggetto_ruolo_id
              LEFT JOIN anagrafiche.soggetti s_ef
                     ON s_ef.id = sr_ef.soggetto_id
             WHERE {where}
             ORDER BY {order_clause}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: Dettaglio singolo log email per ID (con corpo inviato).
    # ⭐ Dal 2026-12-20 porta anche autore, controparte, bozza d'origine e
    #    azienda: il dettaglio dello storico (FE) e il job leggono la stessa riga.
    # ⭐ `rispondi_a` (2026-12-31, R-17): l'indirizzo a cui si risponde a una
    #    mail d'azienda (`AZIENDA`); NULL sulle altre. Chi spedisce lo legge da
    #    qui (`EmailDispatchService.spedisci_riga_registro`).
    def get_log(self, log_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT el.id, el.destinatario, el.destinatari_cc, el.oggetto,
                   el.corpo_inviato_html, el.corpo_inviato_testo,
                   el.stato, el.errore, el.tentativi, el.max_tentativi,
                   el.inviato_at, el.ambito, el.rispondi_a,
                   el.unita_organizzativa_id, el.pratica_id,
                   el.auth_user_id, el.creato_da_user_id, el.soggetto_ruolo_id,
                   el.email_outbox_id, el.emittente_fiscale_id, el.email_account_id,
                   el.contesto_json, el.data_insert,
                   ea.codice AS account_codice, ea.email_from AS account_email_from,
                   et.codice AS template_codice
              FROM config.email_log el
              LEFT JOIN config.email_account ea ON ea.id = el.email_account_id
              LEFT JOIN config.email_template et ON et.id = el.email_template_id
             WHERE el.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [log_id])
            return row_to_dict(cursor)

    # -------------------------------------------------------
    # Email Outbox — la bozza passa dai VERBI del database
    # -------------------------------------------------------
    # ⭐ Dal 2026-12-20 (brief-db-email-documenti-stampati lotto G, R-5 e D-9
    #    dell'analisi) nessuna riga di `config.email_outbox`, di
    #    `config.email_allegato` o del registro d'azienda si scrive da qui con
    #    un INSERT/UPDATE/DELETE: ogni gesto e' un verbo, che nella prima riga
    #    chiede `invia_email` e lavora sotto la RLS di chi chiama. Le colonne
    #    ammesse, lo stato e l'autore li dice il verbo: un campo in piu' e' un
    #    rifiuto del DB (`E_CAMPO_NON_AMMESSO`), non uno scarto silenzioso.
    # ⛔ Ritirati lo stesso giorno: `create_outbox`, `update_outbox`,
    #    `update_outbox_stato`, `create_allegato`, `delete_allegato`,
    #    `delete_allegati_by_outbox`, `copy_allegati_to_log`,
    #    `update_log_outbox_link`. Il registro di una mail d'azienda nasce solo
    #    da `bozza_conferma`.

    # Scopo: La nascita di una bozza dai campi (`config.fn_email_bozza_crea`).
    #        Ritorna l'id. Stato `DRAFT` e autore li scrive il verbo.
    def bozza_crea(self, campi: dict[str, Any]) -> int:
        return int(esegui_verbo(
            "SELECT config.fn_email_bozza_crea(%s::jsonb)", [campi_jsonb(campi)],
        ))

    # Scopo: La bozza di un documento stampato
    #        (`config.fn_email_bozza_da_documento`): azienda, controparte,
    #        ambito, destinatario proposto e file della stampa li decide il
    #        verbo; oggetto e corpo li rende chi chiama (D-32). Ritorna l'id.
    def bozza_da_documento(
        self,
        *,
        documento_generato_id: int,
        ambito: str,
        oggetto: str,
        corpo_html: str,
        corpo_testo: str | None,
        email_template_id: int | None,
        contesto_json: dict[str, Any],
    ) -> int:
        return int(esegui_verbo(
            "SELECT config.fn_email_bozza_da_documento("
            "%s::bigint, %s, %s, %s, %s, %s::integer, %s::jsonb)",
            [documento_generato_id, ambito, oggetto, corpo_html, corpo_testo,
             email_template_id, campi_jsonb(contesto_json)],
        ))

    # Scopo: Modifica i campi dell'operatore di una bozza DRAFT
    #        (`config.fn_email_bozza_modifica`).
    def bozza_modifica(self, outbox_id: int, campi: dict[str, Any]) -> None:
        esegui_verbo(
            "SELECT config.fn_email_bozza_modifica(%s::bigint, %s::jsonb)",
            [outbox_id, campi_jsonb(campi)],
        )

    # Scopo: Il gesto «invia» (`config.fn_email_bozza_conferma`): la bozza
    #        passa READY e nasce la riga del registro con la copia degli
    #        allegati, tutto in un passo. Ritorna l'id della riga, che chi
    #        chiama spedisce e chiude con `update_log_stato`.
    def bozza_conferma(self, outbox_id: int) -> int:
        return int(esegui_verbo(
            "SELECT config.fn_email_bozza_conferma(%s::bigint)", [outbox_id],
        ))

    # Scopo: Annulla una bozza DRAFT (`config.fn_email_bozza_annulla`).
    #        Ritorna i percorsi dei file che nessun'altra riga cita piu': solo
    #        quelli si cancellano dal disco.
    def bozza_annulla(self, outbox_id: int) -> list[str]:
        percorsi = esegui_verbo(
            "SELECT config.fn_email_bozza_annulla(%s::bigint)", [outbox_id],
        )
        return list(percorsi or [])

    # Scopo: Aggiunge a una bozza DRAFT la riga di un file gia' scritto su
    #        disco (`config.fn_email_bozza_allega_file`). Formato e limiti li
    #        giudica il DB. Ritorna l'id dell'allegato.
    def bozza_allega_file(
        self,
        outbox_id: int,
        *,
        nome_file: str,
        mime_type: str,
        dimensione_bytes: int,
        file_path: str,
        origine: str = "UPLOAD",
    ) -> int:
        return int(esegui_verbo(
            "SELECT config.fn_email_bozza_allega_file("
            "%s::bigint, %s, %s, %s::bigint, %s, %s)",
            [outbox_id, nome_file, mime_type, dimensione_bytes, file_path, origine],
        ))

    # Scopo: Allega a una bozza DRAFT un file di una stampa
    #        (`config.fn_email_bozza_allega_documento`): lo cita, non lo copia.
    #        Idempotente. Ritorna l'id dell'allegato.
    def bozza_allega_documento(self, outbox_id: int, documento_generato_file_id: int) -> int:
        return int(esegui_verbo(
            "SELECT config.fn_email_bozza_allega_documento(%s::bigint, %s::bigint)",
            [outbox_id, documento_generato_file_id],
        ))

    # Scopo: Toglie un allegato da una bozza DRAFT
    #        (`config.fn_email_bozza_togli_allegato`). Ritorna il percorso del
    #        file da cancellare, o None se un'altra riga lo cita ancora (o
    #        l'allegato e' una stampa, che non ha un file della mail).
    def bozza_togli_allegato(self, allegato_id: int) -> str | None:
        percorso = esegui_verbo(
            "SELECT config.fn_email_bozza_togli_allegato(%s::bigint)", [allegato_id],
        )
        return str(percorso) if percorso else None

    # Scopo: I contatti a cui si propone di scrivere la mail di un documento
    #        (`config.fn_email_destinatari_proposti`): prima la controparte col
    #        predefinito in testa, poi le altre parti; niente PEC (D-7).
    def destinatari_proposti(self, documento_generato_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT parte, soggetto_ruolo_id, contatto_id, nominativo, email, predefinito"
                "  FROM config.fn_email_destinatari_proposti(%s::bigint)",
                [documento_generato_id],
            )
            return rows_to_list(cursor)

    # Scopo: I dati con cui si rende il template `INVIO_DOCUMENTO` di una
    #        stampa (D-32): il tipo di sorgente (per la risoluzione del
    #        template), il tipo di documento (`config.sorgenti.etichetta`), il
    #        numero e la data (`script.fn_sorgente_documento`, dalle colonne
    #        che il catalogo dichiara: `label_selector`, `data_selector`), la
    #        controparte e l'azienda (ragione sociale).
    #        None se la stampa non c'e' o chi chiede non la vede.
    # ⭐ Le fonti sono quelle che il DB dichiara, non lo snapshot della stampa
    #    (`context_json` non ha una forma comune ai tipi di documento).
    # ⚠️ `documento_data` e' un `date`, ed e' NULL per i tipi di documento che
    #    non dichiarano una data (D-35: evento di un asset, attivita' a consumo,
    #    la mail stessa).
    def dati_invio_documento(self, documento_generato_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT d.id AS documento_generato_id,
                   d.sorgente_tipo_id,
                   s.etichetta AS documento_tipo,
                   sd.documento_numero,
                   sd.documento_data,
                   so_c.ragione_sociale_completa AS controparte,
                   so_e.ragione_sociale_completa AS azienda
              FROM documenti.documenti_generati d
              JOIN config.sorgenti s ON s.id = d.sorgente_tipo_id
              LEFT JOIN LATERAL script.fn_sorgente_documento(
                        d.sorgente_tipo_id, d.sorgente_id, d.sorgente_uid) sd ON true
              LEFT JOIN LATERAL script.fn_get_sorgente_controparte_sr_id(
                        d.sorgente_tipo_id, d.sorgente_id, d.sorgente_uid) c ON true
              LEFT JOIN anagrafiche.soggetti_ruoli sr_c ON sr_c.id = c.soggetto_ruolo_id
              LEFT JOIN anagrafiche.soggetti so_c ON so_c.id = sr_c.soggetto_id
              LEFT JOIN anagrafiche.emittenti_fiscali ef ON ef.id = d.emittente_fiscale_id
              LEFT JOIN anagrafiche.soggetti_ruoli sr_e ON sr_e.id = ef.soggetto_ruolo_id
              LEFT JOIN anagrafiche.soggetti so_e ON so_e.id = sr_e.soggetto_id
             WHERE d.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [documento_generato_id])
            return row_to_dict(cursor)

    # Scopo: Dettaglio bozza outbox per ID con allegati.
    def get_outbox(self, outbox_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT eo.id, eo.destinatario, eo.destinatari_cc,
                   eo.oggetto, eo.corpo_html, eo.corpo_testo,
                   eo.stato, eo.ambito, eo.rispondi_a,
                   eo.unita_organizzativa_id, eo.pratica_id,
                   eo.auth_user_id, eo.creato_da_user_id,
                   eo.emittente_fiscale_id, eo.soggetto_ruolo_id,
                   eo.email_account_id, eo.email_template_id,
                   eo.email_log_id, eo.inviato_at,
                   eo.contesto_json, eo.data_insert,
                   ea.codice AS account_codice, ea.email_from AS account_email_from
              FROM config.email_outbox eo
              LEFT JOIN config.email_account ea ON ea.id = eo.email_account_id
             WHERE eo.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [outbox_id])
            result = row_to_dict(cursor)
        if result:
            result["allegati"] = self.list_allegati_by_outbox(outbox_id)
        return result

    # Scopo: Lista bozze outbox con filtri e paginazione.
    # ⛔ Chi vede quali bozze NON si filtra qui: lo decide la RLS
    #    (`rls_email_outbox_ambito` → `script.fn_scope_email_ambito`). Fino al
    #    2026-09-25 c'era un parametro `creato_da_user_id` che la view usava
    #    come perimetro — una seconda sede della regola, e sbagliata: nascondeva
    #    ai colleghi le bozze di REPARTO che il modello da' a loro.
    # ⭐ `creato_da_user_id` torna il 2026-12-20, ma come FILTRO «solo le mie»
    #    chiesto dal client: con `consulta_email_tutte` la lista e' quella di
    #    tutti (analisi §6.3), e il filtro non restringe un perimetro, sceglie.
    def list_outbox(
        self,
        *,
        unita_organizzativa_id: int | None = None,
        stato: str | None = None,
        pratica_id: int | None = None,
        creato_da_user_id: int | None = None,
        limit: int = DEFAULT_LIMIT,
        offset: int = 0,
    ) -> tuple[list[dict[str, Any]], int]:
        conditions: list[str] = []
        params: list[Any] = []

        if unita_organizzativa_id is not None:
            conditions.append("eo.unita_organizzativa_id = %s")
            params.append(unita_organizzativa_id)
        if stato:
            conditions.append("eo.stato = %s")
            params.append(stato)
        if pratica_id is not None:
            conditions.append("eo.pratica_id = %s")
            params.append(pratica_id)
        if creato_da_user_id is not None:
            conditions.append("eo.creato_da_user_id = %s")
            params.append(creato_da_user_id)

        where = " AND ".join(conditions) if conditions else "TRUE"
        sql = f"""
            SELECT eo.id, eo.destinatario, eo.oggetto, eo.stato,
                   eo.ambito, eo.pratica_id, eo.soggetto_ruolo_id,
                   eo.creato_da_user_id, eo.data_insert,
                   ea.codice AS account_codice,
                   COUNT(*) OVER() AS total_count
              FROM config.email_outbox eo
              LEFT JOIN config.email_account ea ON ea.id = eo.email_account_id
             WHERE {where}
             ORDER BY eo.data_insert DESC, eo.id DESC
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # -------------------------------------------------------
    # Email Allegato — letture
    # -------------------------------------------------------
    # ⭐ Un allegato ha il file in UNO di due posti (`chk` di forma, lotto B):
    #    `file_path` (origini `UPLOAD`, `TEMPLATE`: lo storage delle mail) o
    #    `documento_generato_file_id` (origine `DOCUMENTO`: il file della
    #    stampa, letto con la sua `storage_key` dallo storage dei documenti).
    #    Le letture portano tutti e due, e chi legge il file sceglie col BB
    #    `contenuto_allegato` (`email_allegati_storage`).
    _SELECT_ALLEGATO = """
        SELECT a.id, a.email_outbox_id, a.email_log_id,
               a.nome_file, a.mime_type, a.dimensione_bytes, a.file_path,
               a.origine, a.documento_generato_file_id,
               f.documento_generato_id, f.storage_key,
               a.data_insert
          FROM config.email_allegato a
          LEFT JOIN documenti.documenti_generati_file f
                 ON f.id = a.documento_generato_file_id
    """

    # Scopo: Lista allegati per una bozza outbox.
    def list_allegati_by_outbox(self, outbox_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                self._SELECT_ALLEGATO + " WHERE a.email_outbox_id = %s ORDER BY a.id",
                [outbox_id],
            )
            return rows_to_list(cursor)

    # Scopo: Lista allegati per un log email (cio' che e' partito con quel tentativo).
    def list_allegati_by_log(self, log_id: int) -> list[dict[str, Any]]:
        with connection.cursor() as cursor:
            cursor.execute(
                self._SELECT_ALLEGATO + " WHERE a.email_log_id = %s ORDER BY a.id",
                [log_id],
            )
            return rows_to_list(cursor)

    # Scopo: Dettaglio singolo allegato per ID.
    def get_allegato(self, allegato_id: int) -> dict[str, Any] | None:
        with connection.cursor() as cursor:
            cursor.execute(self._SELECT_ALLEGATO + " WHERE a.id = %s", [allegato_id])
            return row_to_dict(cursor)
