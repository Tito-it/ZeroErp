# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository accesso DB per app Portale.
#        Risoluzione entita' origine (billing_account / fornitori) ->
#        soggetto_ruolo_id + dati anagrafici usati dal service invito.
#        Orchestra anche l'invito della veste (`anagrafiche.fn_invita_veste`,
#        che trova o crea la credenziale dell'email) per i flussi invito
#        portale.
# ------------------------------------------------------------

from __future__ import annotations

from typing import Any

from django.db import connection
from apps.core.db._helpers import row_to_dict, rows_to_list


# Il tipo di contatto che vince nell'email suggerita dell'invito: per codice
# (config.tipi_contatti.codice), mai per id.
TIPO_CONTATTO_PRINCIPALE = "PRINCIPALE"


class PortaleRepository:
    """Accesso DB per invito portale + creazione identita portale."""

    # Scopo: L'email da proporre nell'invito al portale, presa dai contatti
    #        del ruolo. I candidati li sceglie il BB del DB
    #        `script.fn_get_contatti` (un contatto per tipo: ruolo+istanza,
    #        poi ruolo, poi soggetto); qui si sceglie tra i tipi: prima il
    #        contatto PRINCIPALE, poi IL predefinito del BB
    #        `script.fn_get_contatto_default`. Nessuno dei due con email: None.
    # ⭐ Dal 2026-11-26 il predefinito lo sceglie il BB: ogni contesto ha il
    #    suo (brief-db-revisione-anagrafiche §22, D-T7b-4), e fra quello del
    #    ruolo e quello del soggetto vince il piu' specifico. Prima l'ORDER BY
    #    locale prendeva il predefinito con l'id piu' basso, cioe' di solito
    #    quello del SOGGETTO: l'invito andava a un'altra persona.
    # ⚠️ Il predefinito piu' specifico senza email NON ripiega su quello di un
    #    contesto meno specifico (Tid, 2026-11-26), e un contatto di un altro
    #    tipo, non predefinito, non si propone (Tid, 2026-11-21): l'operatore
    #    scrive l'email.
    def get_email_contatto_suggerita(
        self, soggetto_id: str, soggetto_ruolo_id: int,
    ) -> str | None:
        sql = """
            SELECT email FROM (
                SELECT NULLIF(btrim(c.email), '') AS email, 1 AS ordine
                  FROM script.fn_get_contatti(%s::uuid, %s::bigint) c
                  JOIN config.tipi_contatti tc ON tc.id = c.tipo_contatto_id
                 WHERE tc.codice = %s
                UNION ALL
                SELECT NULLIF(btrim(d.email), ''), 2
                  FROM script.fn_get_contatto_default(%s::uuid, %s::bigint) d
            ) candidati
             WHERE email IS NOT NULL
             ORDER BY ordine
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [
                str(soggetto_id), soggetto_ruolo_id, TIPO_CONTATTO_PRINCIPALE,
                str(soggetto_id), soggetto_ruolo_id,
            ])
            row = cursor.fetchone()
        return row[0] if row else None

    # Scopo: Risolve soggetto_ruolo_id + dati anagrafici di un cliente.
    # Il parametro e' cliente_id = PK di anagrafiche.clienti (coerente con
    # ClientiDetailView). Il soggetto_ruolo_id deriva direttamente da
    # clienti.soggetto_ruolo_id (ruolo CL del cliente, coerente con
    # il trigger guard_coerenza che pretende tipo CL per CLIENTE):
    # non si passa da billing_account.soggetto_ruolo_id per non dipendere
    # dal FK del BA, che semanticamente e' il holder e potrebbe divergere.
    # Ritorna None se il cliente non esiste.
    def get_cliente_info(self, cliente_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT cl.id                        AS cliente_id,
                   ba.id                        AS billing_account_id,
                   ba.codice                    AS ba_codice,
                   sr.id                        AS soggetto_ruolo_id,
                   s.id                         AS soggetto_id,
                   s.ragione_sociale_completa   AS ragione_sociale,
                   s.cognome                    AS cognome,
                   s.nome                       AS nome,
                   s.codice_fiscale             AS codice_fiscale
              FROM anagrafiche.clienti cl
              JOIN anagrafiche.soggetti_ruoli sr  ON sr.id = cl.soggetto_ruolo_id
              JOIN anagrafiche.billing_account ba ON ba.id = cl.billing_account_id
              JOIN anagrafiche.soggetti s         ON s.id = sr.soggetto_id
             WHERE cl.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [cliente_id])
            return row_to_dict(cursor)

    # Scopo: Risolve soggetto_ruolo_id + dati anagrafici di un fornitore.
    # Simmetrico a get_cliente_info per il ruolo FO.
    def get_fornitore_info(self, fornitore_id: int) -> dict[str, Any] | None:
        sql = """
            SELECT f.id                         AS fornitore_id,
                   sr.id                        AS soggetto_ruolo_id,
                   s.id                         AS soggetto_id,
                   s.ragione_sociale_completa   AS ragione_sociale,
                   s.cognome                    AS cognome,
                   s.nome                       AS nome,
                   s.codice_fiscale             AS codice_fiscale
              FROM anagrafiche.fornitori f
              JOIN anagrafiche.soggetti_ruoli sr ON sr.id = f.soggetto_ruolo_id
              JOIN anagrafiche.soggetti s        ON s.id = sr.soggetto_id
             WHERE f.id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [fornitore_id])
            return row_to_dict(cursor)

    # Scopo: La veste di UNA credenziale su un soggetto, per tipo e azienda:
    #        la quaterna (credenziale, ruolo anagrafico, tipo, azienda) che il DB
    #        rende unica sulle vesti accese
    #        (`uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo`). La
    #        usa l'invito: la veste da creare o da reinvitare.
    #        `emittente_soggetto_ruolo_id` e' l'azienda della veste CLIENTE,
    #        None per il fornitore (`IS NOT DISTINCT FROM`: None cerca la veste
    #        senza azienda). Ritorna `{identita_id, auth_user_id, attivo}` o None.
    # ⭐ Fino al 2026-11-28 si cercava per (ruolo anagrafico, tipo), e la veste
    #    di un altro referente dello stesso cliente era un errore («collegata a
    #    un altro utente»): era il divieto che D-M7 ha ritirato. Cercando per
    #    credenziale, la veste di un'altra persona non si trova per costruzione.
    # ⭐ L'azienda dal 2026-12-04 (brief-db-accessi-area-clienti §5.10.5, punto
    #    5): la veste CLIENTE e' per azienda, e quella della stessa persona su
    #    un'altra azienda e' un'altra veste.
    # ⚠️ Accese ce n'e' al piu' una (l'indice); spente il modello ne ammette
    #    piu' d'una sulla stessa quaterna: vince l'accesa, poi la piu' recente.
    def find_veste_credenziale(
        self,
        auth_user_id: int,
        soggetto_ruolo_id: int,
        ruolo_applicativo: str,
        emittente_soggetto_ruolo_id: int | None,
    ) -> dict[str, Any] | None:
        sql = """
            SELECT id               AS identita_id,
                   auth_user_id,
                   attivo
              FROM anagrafiche.identita_digitali
             WHERE auth_user_id = %s
               AND soggetto_ruolo_id = %s
               AND ruolo_applicativo = %s::config.ruolo_applicativo
               AND emittente_soggetto_ruolo_id IS NOT DISTINCT FROM %s::bigint
             ORDER BY attivo DESC, id DESC
             LIMIT 1
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [
                auth_user_id, soggetto_ruolo_id, ruolo_applicativo,
                emittente_soggetto_ruolo_id,
            ])
            return row_to_dict(cursor)

    # Scopo: Invita un'EMAIL su un ruolo col verbo del DB
    #        `anagrafiche.fn_invita_veste` (firma con l'email): il DB trova o
    #        crea la credenziale dell'email e crea la veste SPENTA (la accende
    #        il link dell'invito). Ritorna `identita_id`, `auth_user_id` e
    #        `riusata` (la credenziale c'era gia').
    #        `emittente_soggetto_ruolo_id`: l'azienda della veste CLIENTE (quella
    #        di lavoro dell'operatore), None per il fornitore.
    #        `riusa_auth_user_id`: il consenso al riuso, l'id della credenziale
    #        che l'operatore ha visto nel dialog; None al primo tentativo.
    #        `nome`/`cognome`: solo per una credenziale nuova.
    # ⛔ I rifiuti sono del DB: `E_PERMESSO_NEGATO`, `E_SCOPE_EMITTENTE`
    #    (permesso sul tipo e sull'azienda), `E_AZIENDA_SENZA_PORTA`,
    #    `E_CREDENZIALE_DA_CONFERMARE` (l'email ha una credenziale e il riuso
    #    non e' confermato, o la conferma dichiara un'altra credenziale),
    #    `E_CREDENZIALE_ALTRA_PERSONA` (la credenziale e' di un'altra persona
    #    fisica); `E_VESTE_AZIENDA_SENZA_CONTO` a fine transazione.
    # ⭐ Dal 2026-12-07 (brief-db-accessi-area-clienti §5.15.16 punto 11): fino
    #    ad allora la credenziale la creava il BE (`create_auth_user_portale`,
    #    con uno username suo) e l'invito la riusava in silenzio; la firma con
    #    `auth_user_id` del verbo esce di scena e la ritira il DB.
    def invita_veste(
        self,
        *,
        email: str,
        soggetto_ruolo_id: int,
        ruolo_applicativo: str,
        emittente_soggetto_ruolo_id: int | None,
        riusa_auth_user_id: int | None,
        nome: str | None,
        cognome: str | None,
    ) -> dict[str, Any]:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT identita_id, auth_user_id, riusata"
                "  FROM anagrafiche.fn_invita_veste("
                "p_email := %s::text, p_soggetto_ruolo_id := %s::bigint,"
                " p_ruolo_applicativo := %s::config.ruolo_applicativo,"
                " p_emittente_soggetto_ruolo_id := %s::bigint,"
                " p_riusa_auth_user_id := %s::integer,"
                " p_nome := %s::text, p_cognome := %s::text)",
                [
                    email, soggetto_ruolo_id, ruolo_applicativo,
                    emittente_soggetto_ruolo_id, riusa_auth_user_id, nome, cognome,
                ],
            )
            riga = row_to_dict(cursor)
        # Il verbo rende una riga o solleva.
        assert riga is not None
        return riga

    # Scopo: I REFERENTI di un soggetto per un tipo di veste, per la scheda
    #        accessi del cliente e del fornitore: una voce per veste, anche
    #        spenta, in ordine di nascita. Con `identita_id` la voce di quella
    #        veste sola, se e' di questo soggetto e di questo tipo (la
    #        disattivazione di un referente): lista vuota altrimenti.
    #        Ogni voce: `identita_id`, `auth_user_id`, `username`, `email`,
    #        `stato` e `token_scade_at` (`script.fn_stato_veste`),
    #        `utilizzabile` (`script.fn_veste_utilizzabile`), `attivo`,
    #        `valido_dal`, `valido_al`, `invito_inviato_at`,
    #        `emittente_soggetto_ruolo_id` e `azienda` (il codice
    #        dell'emittente; vuoti per il fornitore).
    # ⚠️ Le vesti CLIENTE sono sotto la row level security (§5.10.5, punto
    #    6): l'operatore legge quelle della sua azienda, il SUPER_ADMIN tutte.
    #    L'elenco non filtra da se'.
    # ⭐ Un elenco dal 2026-11-28 (giro 4, D-M7): un cliente o un fornitore ha
    #    piu' referenti, ognuno con la sua veste. Fino ad allora la lettura
    #    prendeva «la veste del ruolo e tipo» con `LIMIT 1`, e lo stato
    #    `NESSUNO` era del BE: ora la veste che non c'e' e' l'elenco vuoto.
    # ⛔ LO STATO E LA PORTA SI CALCOLANO SOLO A DB (A-7; D-G3-1 del giro 3):
    #    le stesse due funzioni servono la lista «Altri accessi»
    #    (`anagrafiche.vw_accessi_altri`). Sono due domande: lo stato e' il
    #    ciclo di vita dell'invito e della revoca, `utilizzabile` dice se la
    #    veste apre la porta oggi (una veste `ATTIVO` fuori dalle sue date no).
    # ⚠️ Il token della veste lo riconosce `fn_stato_veste` dalla colonna
    #    `identita_id` del token: la scrive solo l'emissione di un invito
    #    (`InvitoVeste.emetti`; fino al 2026-12-07 la chiave del meta).
    def list_referenti(
        self,
        soggetto_ruolo_id: int,
        ruolo_applicativo: str,
        *,
        identita_id: int | None = None,
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT idg.id               AS identita_id,
                   idg.auth_user_id,
                   u.username,
                   u.email,
                   sv.stato,
                   sv.token_scade_at,
                   script.fn_veste_utilizzabile(idg.id) AS utilizzabile,
                   idg.attivo,
                   idg.valido_dal,
                   idg.valido_al,
                   idg.invito_inviato_at,
                   idg.emittente_soggetto_ruolo_id,
                   ef.codice            AS azienda
              FROM anagrafiche.identita_digitali idg
              CROSS JOIN LATERAL script.fn_stato_veste(idg.id) sv
              LEFT JOIN django.auth_user u ON u.id = idg.auth_user_id
              LEFT JOIN anagrafiche.emittenti_fiscali ef
                     ON ef.soggetto_ruolo_id = idg.emittente_soggetto_ruolo_id
             WHERE idg.soggetto_ruolo_id = %s
               AND idg.ruolo_applicativo = %s::config.ruolo_applicativo
               AND (%s::bigint IS NULL OR idg.id = %s::bigint)
             ORDER BY idg.id
        """
        with connection.cursor() as cursor:
            cursor.execute(
                sql, [soggetto_ruolo_id, ruolo_applicativo, identita_id, identita_id],
            )
            return rows_to_list(cursor)
