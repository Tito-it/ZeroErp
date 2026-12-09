# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Building block repository per auth_user (Django) e per le vesti
# della credenziale.
# ⚠️ `crea_auth_user` (wrapper di anagrafiche.fn_crea_auth_user) ritirato il
# 2026-11-26 (Tid): nessun chiamante. Una credenziale nasce dalle madri del DB
# (`fn_crea_operatore`) o dall'invito del portale.
# Gestisce anche lo stato della credenziale (config.credenziali, P-1 del
# brief-db-blocco-login-per-credenziale): freno sui tentativi falliti per
# credenziale + provenienza, attesa crescente, cambio password obbligatorio.
# Per un nome che non trova una credenziale lo stesso freno vale sul nome
# tentato (config.nomi_tentati, R-7 §13): la chiave la sceglie il DB.
# ⛔ Nessun SQL diretto su quelle tabelle (chiuse all'app in scrittura): solo
# le funzioni del DB, che sono la sede unica di «riga assente = niente stato».
# Riusabile da qualsiasi dominio che necessiti un utente Django.
# ------------------------------------------------------------

from __future__ import annotations

from datetime import datetime
from typing import Any

from django.contrib.auth.hashers import is_password_usable
from django.db import connection

from apps.core.db._helpers import fetchone_scalar, jsonb_out, row_to_dict, rows_to_list
from apps.core.services.auth_constants import PORTA_LOGIN_PORTALE, ruoli_della_porta
from apps.core.types import CredenzialePerEmailRow

# Le colonne di una veste, lette da `get_identita_dettaglio` (a sessione
# aperta: dopo le GUC la credenziale vede le sue vesti). La domanda «vale?»
# passa invece dal DB, `get_veste_utilizzabile`.
_SELECT_VESTE = """
            SELECT id,
                   soggetto_ruolo_id,
                   ruolo_applicativo::text AS ruolo_applicativo,
                   attivo,
                   valido_dal,
                   valido_al,
                   invito_inviato_at
              FROM anagrafiche.identita_digitali"""


class AuthRepository:
    """Building block: operazioni atomiche su auth_user."""

    # Scopo: La credenziale di un'email, senza distinguere maiuscole e
    # minuscole. La regola vive nel DB (`script.fn_get_auth_user_id_for_email`,
    # P-2): la stessa della madre dell'operatore, cosi' portale, shop e
    # operatore riconoscono la stessa persona. Due credenziali con la stessa
    # email → `E_CREDENZIALE_EMAIL_AMBIGUA` dal DB (prima un `LIMIT 1` ne
    # sceglieva una a caso). Email vuota o sconosciuta → None.
    # ⭐ Sede unica (regola del 2, 2026-10-06): la leggono l'invito del
    # portale, il login per email di portale e shop (L-4) e il reset password.
    # Fino a quel giorno stava in `PortaleRepository`.
    def find_auth_user_id_per_email(self, email: str) -> int | None:
        with connection.cursor() as cursor:
            cursor.execute("SELECT script.fn_get_auth_user_id_for_email(%s)", [email])
            auth_user_id = fetchone_scalar(cursor)
            return int(auth_user_id) if auth_user_id is not None else None

    # Scopo: Dice se il nome tentato puo' provare ad entrare da questa provenienza.
    # Solleva dal DB, nell'ordine: E_CREDENZIALE_BLOCCATA (blocco dell'admin),
    # E_UTENTE_BLOCCATO (freno su questa provenienza), E_LOGIN_ATTESA (attesa
    # crescente). La chiave la sceglie il DB (R-7, brief §13.1): la credenziale
    # se `auth_user_id` c'e', altrimenti l'impronta del nome — quindi si chiama
    # SEMPRE, anche per un nome che non trova niente. `nome_digest` = 32 byte
    # (`nome_tentato.digest_nome_tentato`), obbligatorio anche con la
    # credenziale; `provenienza` = IP fidato del chiamante (`get_client_ip`),
    # obbligatorio: il DB rifiuta NULL.
    def check_blocco_login(
        self, auth_user_id: int | None, *, nome_digest: bytes, provenienza: str,
    ) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_check_blocco_login(%s, %s::bytea, %s::inet)",
                [auth_user_id, nome_digest, provenienza],
            )

    # Scopo: Registra l'esito di un tentativo di login per chiave + provenienza.
    # Successo → azzera la credenziale e la SOLA coppia da cui si e' entrati
    # (un successo senza credenziale e' una chiamata non valida).
    # Fallimento → conta sulla coppia (freno) e sulla chiave (attesa): la
    # credenziale se c'e', altrimenti il nome tentato, con gli stessi numeri.
    # Ritorna { bloccato, minuti_rimanenti, tentativi, attesa_secondi }.
    def registra_tentativo_login(
        self,
        auth_user_id: int | None,
        *,
        nome_digest: bytes,
        provenienza: str,
        successo: bool,
    ) -> dict:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_registra_tentativo_login(%s, %s::bytea, %s::inet, %s)",
                [auth_user_id, nome_digest, provenienza, successo],
            )
            row = cursor.fetchone()
            if not row or not row[0]:
                return {
                    "bloccato": False, "minuti_rimanenti": 0,
                    "tentativi": 0, "attesa_secondi": 0,
                }
            # ⛔ `jsonb_out` e NON `coerce_jsonb_dict`, ed e' una scelta di
            #    SICUREZZA. Questo esito decide se un account e' bloccato, e il
            #    chiamante lo legge con `result.get("bloccato")`: il ripiego a
            #    `{}` del gemello darebbe `None` — cioe' «non bloccato» — su un
            #    JSON che non si e' saputo leggere. Un fail-OPEN silenzioso su
            #    un percorso di autenticazione. Qui un decode error deve
            #    esplodere: il login si rifiuta, che e' il verso giusto.
            return jsonb_out(row[0])

    # Scopo: Azzera i tentativi falliti della credenziale su TUTTE le provenienze
    # (D-2): lo chiama il reset password riuscito. Non tocca il blocco
    # dell'admin (D-B3) ne' il cambio password obbligatorio. L'accesso
    # riuscito non passa di qui: lo fa `registra_tentativo_login(successo=True)`
    # sulla sola coppia da cui si e' entrati.
    def azzera_tentativi_credenziale(self, auth_user_id: int) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_azzera_tentativi_credenziale(%s)",
                [auth_user_id],
            )

    # Scopo: Legge l'obbligo di cambio password della CREDENZIALE (D-7):
    # la password e' una sola, per tutte le vesti. Riga assente = False,
    # e quel default vive solo nella funzione del DB.
    def get_deve_cambiare_password(self, auth_user_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_get_deve_cambiare_password(%s)",
                [auth_user_id],
            )
            return bool(fetchone_scalar(cursor))

    # Scopo: I fatti che servono al cancello degli obblighi (brief sicurezza
    # §3.4-bis, T-0), in UNA andata e ritorno perche' il cancello gira a ogni
    # richiesta col Bearer: il cambio password obbligatorio, l'obbligo del
    # secondo fattore col suo motivo, lo stato del device. Le tre funzioni
    # rispondono sempre con una riga, anche a riga assente: il significato
    # dell'assenza resta loro. Il segreto del device NON si legge qui.
    def get_fatti_obblighi(self, auth_user_id: int) -> dict[str, Any]:
        sql = """
            SELECT script.fn_get_deve_cambiare_password(%(id)s) AS deve_cambiare_password,
                   o.obbligatorio                               AS totp_obbligatorio,
                   o.motivo                                     AS totp_motivo,
                   d.stato                                      AS totp_stato
              FROM script.fn_totp_obbligatorio(%(id)s) o
             CROSS JOIN script.fn_get_totp_device(%(id)s) d
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, {"id": auth_user_id})
            row = row_to_dict(cursor)
        assert row is not None
        return row

    # Scopo: Recupera unita_organizzativa_id dell'operatore via helper DB
    # script.fn_get_uo_id_for_user (post multi-face §13.3.7).
    def get_unita_organizzativa_id(self, auth_user_id: int) -> int | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_get_uo_id_for_user(%s)",
                [auth_user_id],
            )
            row = cursor.fetchone()
            return row[0] if row and row[0] is not None else None

    # Scopo: Segna sulla veste `identita_id` che la mail dell'invito e'
    # partita (`invito_inviato_at`), col verbo del DB
    # `anagrafiche.fn_segna_invito_inviato`. Ritorna il momento scritto.
    # ⭐ Dal 2026-11-27 (passo 3c di brief-db-accessi-area-clienti §5.3.8)
    #    l'app non aggiorna piu' le vesti: era l'ultimo `UPDATE` diretto della
    #    tabella nel backend. Il permesso lo controlla il verbo, per tipo di
    #    veste, dall'utente della sessione (`E_PERMESSO_NEGATO`); una veste
    #    che non c'e' e' `E_VESTE_NON_TROVATA`. Il verbo scrive o solleva: non
    #    c'e' un «non scritto» da ritornare.
    # ⚠️ Il filtro sulla credenziale che stava nell'`UPDATE` non serve piu':
    #    `identita_id` viene dall'emissione dell'invito, lato server, e non
    #    dalla richiesta.
    def segna_invito_inviato(self, identita_id: int) -> datetime:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_segna_invito_inviato(%s::bigint)", [identita_id]
            )
            return fetchone_scalar(cursor)

    # Scopo: Le vesti UTILIZZABILI che una PORTA DI LOGIN apre alla
    # credenziale, ciascuna con la denominazione del suo soggetto, in ordine di
    # denominazione e poi di id. `indirizzo` e' quello della richiesta
    # (`indirizzo_della_richiesta`): lo legge solo la porta del portale.
    #   - portale: le decide il DB dall'indirizzo, `script.fn_vesti_della_porta`
    #     (le vesti CLIENTE dell'azienda della porta e il fornitore; porta
    #     sconosciuta o spenta: `E_PORTA_NON_TROVATA`). Il backend non le
    #     filtra da se' (punto 4 del §5.10.5 di brief-db-accessi-area-clienti);
    #   - admin: le vesti OPERATORE della credenziale (`ruoli_della_porta`);
    #   - shop: nessuna, finche' D2 non decide che cosa diventa (RUOLI_SHOP).
    # ⭐ Un ELENCO, non «la prima» (B5 di brief-db-accessi-area-clienti
    #    §5.5.8, 2026-11-28): sui portali una persona puo' essere referente di
    #    piu' soggetti (D-M8) e di cliente e fornitore insieme, e al login
    #    sceglie per chi entra (D-BE4-1). L'operatore resta uno per credenziale
    #    (indice del giro 4): per lui l'elenco ha al piu' una voce.
    # ⭐ «Utilizzabile» lo decide il DB, `script.fn_veste_utilizzabile`
    #    (brief-db-veste-utilizzabile): accesa, nelle sue date, soggetto attivo
    #    e, per l'operatore umano, rapporto attivo e nelle sue date.
    # ⛔ Le vesti sono sotto la row level security (dal 2026-12-03, GR-8): al
    #    login la sessione non ha ancora un utente, e le vesti CLIENTE dalla
    #    tabella non si vedrebbero. Per il portale le legge la funzione del DB
    #    coi diritti del proprietario; la tabella si legge solo per i tipi che
    #    la policy mostra a tutti (`rls_identita_digitali_non_cliente`).
    # Lista vuota = nessuna veste utilizzabile sulla porta (la view traduce in
    # 403 E_VESTE_NON_ATTIVA: spenta e fuori date hanno lo stesso esito, D-4).
    def list_vesti_della_porta(
        self,
        auth_user_id: int,
        porta: str,
        indirizzo: str,
    ) -> list[dict[str, Any]]:
        if porta == PORTA_LOGIN_PORTALE:
            sql = """
                SELECT v.identita_id AS id,
                       v.soggetto_ruolo_id,
                       v.ruolo_applicativo::text AS ruolo_applicativo,
                       v.emittente_soggetto_ruolo_id,
                       btrim(coalesce(s.ragione_sociale_completa, '')) AS denominazione
                  FROM script.fn_vesti_della_porta(%s, %s) v
                  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = v.soggetto_ruolo_id
                  JOIN anagrafiche.soggetti s        ON s.id  = sr.soggetto_id
                 ORDER BY denominazione, v.identita_id
            """
            params: list[Any] = [auth_user_id, indirizzo]
        else:
            ruoli = ruoli_della_porta(porta)
            # Short-circuit: senza ruoli ammessi non esiste veste valida; niente
            # DB (evita anche `ANY(ARRAY[]::text[])`, che vorrebbe un cast).
            if not ruoli:
                return []
            sql = """
                SELECT idg.id,
                       idg.soggetto_ruolo_id,
                       idg.ruolo_applicativo::text AS ruolo_applicativo,
                       idg.emittente_soggetto_ruolo_id,
                       btrim(coalesce(s.ragione_sociale_completa, '')) AS denominazione
                  FROM anagrafiche.identita_digitali idg
                  JOIN anagrafiche.soggetti_ruoli sr ON sr.id = idg.soggetto_ruolo_id
                  JOIN anagrafiche.soggetti s        ON s.id  = sr.soggetto_id
                 WHERE idg.auth_user_id = %s
                   AND idg.ruolo_applicativo::text = ANY(%s)
                   AND script.fn_veste_utilizzabile(idg.id)
                 ORDER BY denominazione, idg.id
            """
            params = [auth_user_id, list(ruoli)]
        with connection.cursor() as cursor:
            cursor.execute(sql, params)
            return rows_to_list(cursor)

    # Scopo: Ritorna i dettagli di una singola identita digitale per
    # l'auth_user specificato. Post modello 1:N: /me/ (§8.3.6) usa questo
    # helper per esporre solo la "veste" del JWT corrente invece di
    # risolvere ambiguamente una delle N identita attive dell'utente.
    # Il filtro auth_user_id e' guard anti-tampering (defense-in-depth):
    # se un client passasse un identita_id altrui (non ha senso con JWT
    # firmato, ma comunque) non riceverebbe dati di altri utenti.
    # ⛔ E' una LETTURA, non dice se la veste vale: per quello
    #    `get_veste_utilizzabile`.
    def get_identita_dettaglio(
        self, identita_id: int, auth_user_id: int
    ) -> dict[str, Any] | None:
        # NB: auth_user_id non viene ritornato nel dict (e' gia' esposto
        # altrove nel /me/ via `profile.utente.auth_user_id`); filtra
        # solo come guard anti-tampering.
        sql = f"""
            {_SELECT_VESTE}
             WHERE id = %s AND auth_user_id = %s
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [identita_id, auth_user_id])
            return row_to_dict(cursor)

    # Scopo: La veste di una sessione, se e' della credenziale ed e'
    # UTILIZZABILE oggi; altrimenti None. `{id, ruolo_applicativo,
    # soggetto_ruolo_id, emittente_soggetto_ruolo_id}`: i campi che servono a
    # chi la riapre (`emetti_refresh_veste`) o ne chiede solo l'esistenza.
    # E' la sola domanda «questa veste lascia ancora lavorare?» per i punti
    # che la fanno a sessione aperta: refresh, secondo passo del secondo
    # fattore, cambio password. Ogni richiesta la fa in `set_jwt_gucs`, con la
    # stessa funzione del DB.
    # ⛔ Dal DB, `script.fn_veste_della_sessione` (punto 11 del §5.10.5 di
    #    brief-db-accessi-area-clienti, 2026-12-04), mai dalla tabella: qui la
    #    sessione non ha ancora le GUC, e la veste CLIENTE sotto la row level
    #    security non si vedrebbe. La funzione risponde coi diritti del
    #    proprietario e dice la stessa regola (`script.fn_veste_utilizzabile`).
    # ⚠️ Un guasto della lettura PROPAGA: non e' una prova che la veste valga.
    def get_veste_utilizzabile(
        self, identita_id: int, auth_user_id: int
    ) -> dict[str, Any] | None:
        sql = """
            SELECT identita_id AS id,
                   ruolo_applicativo::text AS ruolo_applicativo,
                   soggetto_ruolo_id,
                   emittente_soggetto_ruolo_id
              FROM script.fn_veste_della_sessione(%s, %s)
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [identita_id, auth_user_id])
            return row_to_dict(cursor)

    # Scopo: Le vesti di una credenziale per un ruolo, attive o spente, in
    # ordine di id. Serve all'invito, che lavora su una veste SPENTA (regola
    # unica: la veste nasce spenta e la accende l'attivazione). Una lista, non
    # «la prima»: il modello ammette piu' vesti spente sullo stesso ruolo
    # (l'unique vale solo WHERE attivo), e decide il chiamante cosa farne.
    def find_identita_per_ruolo(
        self, auth_user_id: int, ruolo_applicativo: str
    ) -> list[dict[str, Any]]:
        sql = """
            SELECT id,
                   soggetto_ruolo_id,
                   ruolo_applicativo::text AS ruolo_applicativo,
                   attivo
              FROM anagrafiche.identita_digitali
             WHERE auth_user_id = %s
               AND ruolo_applicativo::text = %s
             ORDER BY id
        """
        with connection.cursor() as cursor:
            cursor.execute(sql, [auth_user_id, ruolo_applicativo])
            return rows_to_list(cursor)

    # Scopo: Nome, cognome, username di una credenziale e la ragione sociale
    # completa del suo soggetto (stringhe, mai None), per le variabili e il
    # saluto delle email. None se la credenziale non esiste.
    # Il soggetto (quello della veste OPERATORE, poi delle vesti attive, a
    # parita' la piu' vecchia) lo dice il DB, `script.fn_denominazione_della_
    # credenziale`: la regola e' sua dal 2026-12-04 (punto 11 del §5.10.5 di
    # brief-db-accessi-area-clienti). Senza vesti: stringa vuota.
    # ⛔ Non dalla tabella delle vesti: e' sotto la row level security, e la
    #    leggono anche le richieste anonime (il reset della password) e
    #    l'operatore che invita una persona con vesti su un'altra azienda. La
    #    funzione risponde coi diritti del proprietario; `django.auth_user` non
    #    ha RLS.
    def get_nomi_credenziale(self, auth_user_id: int) -> dict[str, str] | None:
        with connection.cursor() as cursor:
            cursor.execute(
                """
                SELECT au.first_name, au.last_name, au.username,
                       script.fn_denominazione_della_credenziale(au.id)
                  FROM django.auth_user au
                 WHERE au.id = %s
                """,
                [auth_user_id],
            )
            row = cursor.fetchone()
        if not row:
            return None
        return {
            "first_name": row[0] or "",
            "last_name": row[1] or "",
            "username": row[2] or "",
            "ragione_sociale_completa": (row[3] or "").strip(),
        }

    # Scopo: Dice se la credenziale ha una password VERA, cioe' scelta dalla
    # persona (attivando un invito, col reset, col cambio). E' il
    # discriminante dei due flussi d'invito, uguale per ogni veste: senza →
    # la persona la sceglie all'attivazione; con → attiva con un clic. Una
    # credenziale nata da un invito o dalla creazione dell'operatore ha il
    # segnaposto non utilizzabile, e lo tiene finche' non si attiva.
    def auth_user_ha_password(self, auth_user_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT password FROM django.auth_user WHERE id = %s",
                [auth_user_id],
            )
            row = cursor.fetchone()
        return bool(row) and is_password_usable(row[0])

    # Scopo: La credenziale che porta un'email, con username e vesti, per il
    #        dialog di conferma del riuso (B-20): la creazione dell'operatore
    #        e l'invito del portale (in core dal 2026-12-07, regola del 2,
    #        Q-BE-C11-1 del brief-db-accessi-area-clienti; prima in
    #        `AmmSoftwareRepository`). Sede unica della lettura:
    #        `script.fn_get_credenziale_per_email`, la stessa che la madre usa
    #        per il rifiuto E_CREDENZIALE_DA_CONFERMARE. Email assente, vuota o
    #        di nessuno -> None (zero righe: lo decide il DB, non qui); due
    #        credenziali con la stessa email -> E_CREDENZIALE_EMAIL_AMBIGUA
    #        dal DB. `vesti` e' jsonb: fuori dall'ORM arriva `str`, lo decodifica
    #        `jsonb_out` (BB, esplode su un JSON malformato).
    def get_credenziale_per_email(self, email: str | None) -> CredenzialePerEmailRow | None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT auth_user_id, username, vesti"
                "  FROM script.fn_get_credenziale_per_email(%s)",
                [email],
            )
            row = cursor.fetchone()
        if row is None:
            return None
        return {"auth_user_id": int(row[0]), "username": row[1], "vesti": jsonb_out(row[2])}

    # Scopo: Revoca una veste: la spegne e ci scrive il segno della revoca
    # (quando, chi), col verbo del DB `anagrafiche.fn_revoca_veste`. Ritorna
    # se la veste era accesa prima della chiamata.
    # ⭐ La sede unica dello spegnimento dell'amministratore (regola del 2, ok
    #    Tid 2026-11-26, R2-a del brief-db-accessi-area-clienti §4.1): la
    #    usano «Disabilita» dell'operatore e la disattivazione di portale e
    #    shop. Fino a quel giorno ognuno aveva il suo `UPDATE … SET attivo =
    #    false`, che non lasciava il segno: un link d'invito vecchio
    #    riaccendeva la veste.
    # ⛔ Il segno si mette anche su una veste GIA' SPENTA (invito pendente):
    #    e' il caso che la revoca copre. Il permesso, per tipo di veste, lo
    #    decide il DB (`fn_guard_gestione_veste`) sull'utente della sessione.
    # ⚠️ Non chiude sessioni ne' token: lo fa il chiamante nella stessa
    #    transazione (`InvitoVeste.chiudi_veste_spenta`).
    def revoca_veste(self, identita_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_revoca_veste(%s::bigint)", [identita_id]
            )
            row = cursor.fetchone()
        return bool(row and row[0])

    # Scopo: Toglie il segno della revoca dalla coppia (credenziale, ruolo
    # anagrafico, veste) di `identita_id`, col verbo del DB
    # `anagrafiche.fn_togli_revoca_veste`. La veste resta spenta: la accende
    # il link dell'invito. Idempotente; ritorna se ha tolto un segno.
    # ⭐ Lo chiama solo `InvitoVeste.emetti` (R2-b, ok Tid 2026-11-26): il
    #    nuovo invito dell'amministratore e' l'unico gesto che riapre una veste
    #    revocata. Le accensioni dal lato del cliente (il pulsante «Attiva
    #    shop») non lo chiamano, e il DB le rifiuta con `E_VESTE_REVOCATA`.
    def togli_revoca_veste(self, identita_id: int) -> bool:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT anagrafiche.fn_togli_revoca_veste(%s::bigint)", [identita_id]
            )
            row = cursor.fetchone()
        return bool(row and row[0])

    # Scopo: Imposta l'obbligo di cambio password della CREDENZIALE (D-7).
    # Chiamanti: cambio/reset/attivazione (False).
    # Credenziale inesistente → E_CREDENZIALE_NON_TROVATA dal DB.
    def set_deve_cambiare_password(self, auth_user_id: int, valore: bool) -> None:
        with connection.cursor() as cursor:
            cursor.execute(
                "SELECT script.fn_imposta_deve_cambiare_password(%s, %s)",
                [auth_user_id, valore],
            )
