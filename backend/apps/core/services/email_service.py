# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Servizio invio email generico per reparto/contesto.
#        Risolve account SMTP e template con fallback,
#        renderizza variabili, invia via SMTP o console (DEBUG),
#        logga ogni invio in config.email_log.
# ------------------------------------------------------------

from __future__ import annotations

import html
import logging
import re
import smtplib
from datetime import datetime, timezone
from email import encoders
from email.errors import MessageError
from email.mime.base import MIMEBase
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
from typing import Any

from django.conf import settings

from apps.core.db.email_repository import EmailRepository
from apps.core.services import crypto_service
from apps.core.services.email_allegati_storage import contenuto_allegato
from apps.core.services.error_manager import ErrorManager
from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.service_errors import ServiceError

logger = logging.getLogger("zeroerp.email")

# Le condizioni di configurazione che `E_EMAIL` accumulava e che non sono dati
# errati (brief-db-codici-non-trovato-email-e-permessi §12, 2026-10-09). La
# usano anche le bozze (`email_outbox_service`), che la importano da qui.
# ⚠️ Dal 2026-10-10 (R-7) `E_EMAIL` non ha piu' punti di sollevamento in questo
#    modulo: il template mancante era l'ultimo, e con lui e' uscito il
#    parametro `error_code` di `resolve_and_render`.
E_EMAIL_ACCOUNT_NON_CONFIGURATO = "E_EMAIL_ACCOUNT_NON_CONFIGURATO"
E_EMAIL_ACCOUNT_NOT_FOUND = "E_EMAIL_ACCOUNT_NOT_FOUND"
# Nessun template per questo invio, dopo il ripiego reparto -> sistema e
# lingua. TECNICO come l'account mancante: il codice del template lo sceglie
# il PROGRAMMA, e chi chiede la mail non puo' rimediare. ⚠️ Non e'
# `E_EMAIL_TEMPLATE_NOT_FOUND` (404), che e' l'id scelto dall'amministratore
# nel pannello (R-7 di brief-db-codici-non-trovato-email-e-permessi).
E_EMAIL_TEMPLATE_NON_CONFIGURATO = "E_EMAIL_TEMPLATE_NON_CONFIGURATO"

# Marker per account placeholder (seed iniziale senza SMTP reale).
# Esposto come pubblico: consumato anche da `email_views._derive_test_capability`
# (Fase 6). Centralizzare qui evita drift della definizione di "console mode".
SMTP_PLACEHOLDER_HOST = "smtp.example.com"
_SMTP_TIMEOUT_SEND = 30
_SMTP_TIMEOUT_TEST = 10

# ⭐ I TRE CANALI con cui un'email esce, e sono TRE di proposito: fino al
#    2026-09-11 erano DUE — «SMTP» e «console» — e in «console» ci cadevano due
#    situazioni opposte, l'una voluta e l'altra un guasto.
CANALE_SMTP = "SMTP"
CANALE_CONSOLE = "CONSOLE"
CANALE_NON_CONFIGURATO = "NON_CONFIGURATO"


# Scopo: «Questo account PUO' spedire?» — host assente o ancora quello del seed.
# ⛔ E' il predicato che `email_views._derive_test_capability` riscriveva a mano
#    (regola del 2): il commento sopra `SMTP_PLACEHOLDER_HOST` dichiarava di
#    centralizzare la definizione, ma la copia esisteva lo stesso.
def smtp_non_configurato(account: dict[str, Any]) -> bool:
    host = (account.get("smtp_host") or "").strip()
    return not host or host == SMTP_PLACEHOLDER_HOST


# Il messaggio che finisce in `config.email_log.errore`: deve dire che cos'e'
# successo E dove si rimedia, perche' chi lo legge sta guardando il giornale
# delle email e non il codice.
# ⛔ `conseguenza` NON e' un abbellimento: lo stesso predicato serve due percorsi
#    che hanno fatto due cose diverse. Sulla via dell'invio c'e' una mail che non
#    e' partita; sul pulsante «prova connessione» non c'e' nessuna mail — e
#    scriverlo lo stesso, come si e' fatto fino al 2026-09-11, e' un messaggio
#    che afferma un fatto mai avvenuto proprio nella schermata dove una persona
#    lo legge (finisce in `email_account.meta.last_test_message`).
_CONSEGUENZA_INVIO = "L'email NON e' stata spedita."
_CONSEGUENZA_TEST = "Non c'e' nessuna connessione da provare."


def _motivo_non_configurato(
    account: dict[str, Any], *, conseguenza: str = _CONSEGUENZA_INVIO,
) -> str:
    codice = account.get("codice") or account.get("codice_interno") or "?"
    return (
        f"SMTP non configurato per l'account '{codice}': smtp_host vale "
        f"'{account.get('smtp_host') or ''}'. {conseguenza} "
        f"Configurare l'account da Amm. Software → Email accounts."
    )


# Scopo: La sessione SMTP dell'account, aperta e AUTENTICATA: connessione,
#        TLS (STARTTLS) o SSL, login. ⭐ Sede unica per l'invio (`_send_smtp`) e
#        per il pulsante «prova connessione» (`test_connection`): erano due
#        copie, e il difetto sotto andava corretto in tutte e due.
#
# 🔴 Perche' il login non e' un semplice `server.login()` (2026-11-17):
#    `smtplib.login` prova uno dopo l'altro i metodi di autenticazione che il
#    server annuncia. Gmail rifiuta il primo (`AUTH PLAIN` → `535 5.7.8
#    Username and Password not accepted`) e, al secondo (`AUTH LOGIN`), CHIUDE
#    la connessione. `smtplib` lascia uscire la chiusura e il 535 si perde: il
#    giornale e il drawer dicevano «Connection unexpectedly closed», che sembra
#    un guasto di rete, su quella che era una password sbagliata.
# ⇒ Si ascolta ogni rifiuto (`auth` dell'istanza, che `login` chiama) e, se il
#    server poi chiude, si rilancia il PRIMO rifiuto vero. La logica di scelta
#    dei metodi resta quella di `smtplib`: non la si riscrive.
# ⚠️ La sessione restituita e' di chi chiama, che la chiude (`quit`). Se invece
#    STARTTLS o il login falliscono, la chiude questa funzione prima di
#    sollevare: chi chiama non riceve mai una sessione a meta'.
def apri_sessione_smtp(
    account: dict[str, Any], password: str, *, timeout: int,
) -> smtplib.SMTP:
    if account.get("smtp_use_ssl"):
        server: smtplib.SMTP = smtplib.SMTP_SSL(
            account["smtp_host"], account["smtp_port"], timeout=timeout,
        )
    else:
        server = smtplib.SMTP(account["smtp_host"], account["smtp_port"], timeout=timeout)

    rifiuti: list[smtplib.SMTPAuthenticationError] = []
    auth_originale = server.auth

    def _auth_che_ricorda(*args: Any, **kwargs: Any) -> Any:
        try:
            return auth_originale(*args, **kwargs)
        except smtplib.SMTPAuthenticationError as exc:
            rifiuti.append(exc)
            raise

    server.auth = _auth_che_ricorda  # type: ignore[method-assign]
    try:
        if not account.get("smtp_use_ssl") and account.get("smtp_use_tls"):
            server.starttls()
        server.login(account["smtp_username"], password)
    except smtplib.SMTPServerDisconnected as exc:
        _chiudi_sessione(server)
        if rifiuti:
            raise rifiuti[0] from exc
        raise
    except BaseException:
        _chiudi_sessione(server)
        raise
    return server


# Chiusura best-effort: la connessione puo' essere gia' caduta, e l'esito e'
# gia' deciso da chi chiama.
def _chiudi_sessione(server: smtplib.SMTP) -> None:
    try:
        server.quit()
    except (smtplib.SMTPException, OSError):
        pass


# Scopo: L'errore SMTP detto a chi lo legge — il giornale delle email
#        (`email_log.errore`) e il drawer dell'account (`last_test_message`).
# ⭐ Le credenziali rifiutate si dicono per quello che sono, col codice e il
#    testo del server; su Gmail si aggiunge la causa di gran lunga piu'
#    frequente (la password dell'account al posto della password per le app).
# ⚠️ `str()` di un `SMTPResponseException` e' la tupla `(535, b'...')`: si
#    compone qui il testo leggibile, non lo si lascia a chi chiama.
_HOST_GMAIL = ("smtp.gmail.com", "smtp.googlemail.com")


def descrivi_errore_smtp(exc: BaseException, account: dict[str, Any]) -> str:
    if isinstance(exc, smtplib.SMTPResponseException):
        testo = exc.smtp_error
        if isinstance(testo, bytes):
            testo = testo.decode("utf-8", errors="replace")
        risposta = f"{exc.smtp_code} {' '.join(str(testo).split())}"
        if isinstance(exc, smtplib.SMTPAuthenticationError):
            messaggio = f"Credenziali SMTP rifiutate dal server ({risposta})."
            host = (account.get("smtp_host") or "").strip().lower()
            if host in _HOST_GMAIL:
                messaggio += (
                    " Con Gmail serve una password per le app (16 caratteri), "
                    "non la password dell'account."
                )
            return messaggio
        return f"Errore SMTP: {risposta}"
    return f"Errore SMTP: {exc}"


# Scopo: L'oggetto come intestazione: una riga sola. Un a capo (nel template,
#        nel valore di una variabile o scritto in una bozza) diventa uno spazio.
# ⛔ Senza, `as_string` rifiuta il messaggio e la mail non parte. Si fa dove il
#    messaggio si compone, che e' il passaggio di ogni mail, comprese quelle
#    gia' nel registro (B-14 di brief-be-fe-db-verifica-sicurezza-2026-12).
def oggetto_su_una_riga(oggetto: str) -> str:
    return " ".join(r.strip() for r in oggetto.splitlines() if r.strip())


class EmailDispatchService:
    """Servizio invio email con risoluzione account/template per reparto."""

    def __init__(self) -> None:
        self._repo = EmailRepository()

    # Scopo: Renderizza un template sostituendo le variabili {{chiave}} con i valori.
    def render_template(self, testo: str, variabili: dict[str, Any]) -> str:
        def _replace(match: re.Match) -> str:
            key = match.group(1).strip()
            val = variabili.get(key)
            return str(val) if val is not None else match.group(0)

        return re.sub(r"\{\{(\s*\w+\s*)\}\}", _replace, testo)

    # Scopo: Renderizza un CORPO HTML: come `render_template`, coi valori resi
    #        testo (escape HTML). I valori sono dati (la ragione sociale di chi si
    #        iscrive, il nome dell'azienda): «Rossi & Figli» si legge com'e', e un
    #        tag scritto in un nome non diventa markup della mail (Tid, 2026-12-11).
    # ⛔ Per ogni variabile, senza eccezioni: il markup sta nel template. Oggetto e
    #    corpo testo restano su `render_template`: li' l'escape si leggerebbe.
    def render_html(self, testo: str, variabili: dict[str, Any]) -> str:
        return self.render_template(
            testo, {k: None if v is None else html.escape(str(v)) for k, v in variabili.items()},
        )

    # Scopo: Con quale canale esce DAVVERO questa email: SMTP, console (stampata
    #        a video) oppure nessuno, perche' l'account non e' configurato.
    #
    # ⛔ FINO AL 2026-09-11 I CANALI ERANO DUE, e in «console» cadevano due
    #    situazioni opposte: lo sviluppo dichiarato (`DEBUG`), dove stampare a
    #    video E' il comportamento voluto, e un account rimasto col placeholder
    #    del seed su un host di esercizio, dove e' un GUASTO DI CONFIGURAZIONE.
    #    Entrambe finivano marcate `SENT`, cioe' indistinguibili da una consegna.
    # 🔴 Il caso e' successo davvero: il 2026-09-10 il digest dei presidi e' stato
    #    dichiarato «inviato» su un host con `DEBUG = False` e
    #    `smtp_host = smtp.example.com`, e nessuno avrebbe potuto accorgersene —
    #    il giornale diceva SENT e nessun presidio guarda oltre.
    # ⇒ Il terzo canale non aggiunge un caso: SEPARA due casi che c'erano gia'.
    def canale_invio(self, account: dict[str, Any]) -> str:
        if smtp_non_configurato(account):
            # ⚠️ In DEBUG resta console: senza SMTP lo sviluppo deve poter girare.
            #    Fuori da DEBUG e' configurazione che manca, e si dice.
            return CANALE_CONSOLE if settings.DEBUG else CANALE_NON_CONFIGURATO
        return CANALE_CONSOLE if settings.DEBUG else CANALE_SMTP

    # Scopo: Determina se un account e' in console mode (stampa a video).
    # ⚠️ Resta come nome storico e delega al canale: NON risponde piu' vero su un
    #    account col placeholder fuori da DEBUG — li' il canale e' `NON_CONFIGURATO`.
    def is_console_mode(self, account: dict[str, Any]) -> bool:
        return self.canale_invio(account) == CANALE_CONSOLE

    # Scopo: L'account da cui spedire per il reparto (con ripiego su SISTEMA),
    #        o 500 `E_EMAIL_ACCOUNT_NON_CONFIGURATO`: manca la configurazione, e
    #        chi chiede la mail non puo' rimediare. ⭐ Sede unica della regola
    #        (regola del 2, ok Tid 2026-10-09): la usano la preparazione di ogni
    #        mail (`resolve_and_render`) e l'invio di una bozza
    #        (`EmailOutboxService.confirm_and_send`). ⚠️ Il rilancio batch
    #        (`send_pending_emails`) NON passa di qui, di proposito: lui non
    #        rifiuta, segna la mail `FAILED` e prosegue con le altre.
    def account_di_invio(self, unita_organizzativa_id: int | None) -> dict[str, Any]:
        account = self._repo.resolve_account(unita_organizzativa_id)
        ErrorManager.require(
            account is not None,
            code=E_EMAIL_ACCOUNT_NON_CONFIGURATO,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_ACCOUNT_NON_CONFIGURATO],
            detail=f"unita_organizzativa_id={unita_organizzativa_id}",
        )
        assert account is not None
        return account

    # Scopo: Risolve template e account con fallback, renderizza le variabili.
    #        Usato da send_email e da EmailOutboxService.prepare_draft.
    #        Ritorna (template, account, oggetto, corpo_html, corpo_testo).
    def resolve_and_render(
        self,
        *,
        codice_template: str,
        variabili: dict[str, Any],
        unita_organizzativa_id: int | None = None,
        tipo_prestazione_id: int | None = None,
        lingua: str = "it",
        # ⭐ La sorgente del documento (D-10): il testo di `INVIO_DOCUMENTO`
        #    puo' avere un override per tipo di documento.
        sorgente_tipo_id: int | None = None,
    ) -> tuple[dict[str, Any], dict[str, Any], str, str, str | None]:
        # 1. Risolvi template con fallback
        template = self._repo.resolve_template(
            codice_template,
            unita_organizzativa_id=unita_organizzativa_id,
            tipo_prestazione_id=tipo_prestazione_id,
            lingua=lingua,
            sorgente_tipo_id=sorgente_tipo_id,
        )
        ErrorManager.require(
            template is not None,
            code=E_EMAIL_TEMPLATE_NON_CONFIGURATO,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_TEMPLATE_NON_CONFIGURATO],
            detail=(
                f"codice_template={codice_template!r} "
                f"unita_organizzativa_id={unita_organizzativa_id} lingua={lingua!r} "
                f"sorgente_tipo_id={sorgente_tipo_id}"
            ),
        )
        assert template is not None

        # 2. Risolvi account SMTP con fallback
        account = self.account_di_invio(unita_organizzativa_id)

        # 3. Renderizza oggetto e corpo
        oggetto = self.render_template(template["oggetto"], variabili)
        corpo_html = self.render_html(template["corpo_html"], variabili)
        corpo_testo = None
        if template.get("corpo_testo"):
            corpo_testo = self.render_template(template["corpo_testo"], variabili)

        return template, account, oggetto, corpo_html, corpo_testo

    # Scopo: Invia un'email risolvendo account e template con fallback per reparto.
    #        In modalita' DEBUG con account senza smtp_host, logga in console.
    #        Obiettivo: un unico punto di invio per tutto il sistema.
    #        Crea sempre un record in config.email_log. Ritorna (log_id, successo).
    def send_email(
        self,
        *,
        codice_template: str,
        destinatario: str,
        variabili: dict[str, Any],
        unita_organizzativa_id: int | None = None,
        tipo_prestazione_id: int | None = None,
        lingua: str = "it",
        # ⛔ Nessun default, come su `create_outbox` (2026-09-05). `ambito`
        #    classifica A CHI APPARTIENE l'email, ed e' la colonna su cui il
        #    database sta per montare una policy di lettura: un valore di
        #    RIPIEGO non puo' fare da cancello di sicurezza, o basta un campo
        #    dimenticato per classificare come segreta una riga qualunque.
        #    Prerequisito dichiarato dal team DB per la policy su
        #    `config.email_log` (brief residui §1-nonies).
        ambito: str,
        pratica_id: int | None = None,
        auth_user_id: int | None = None,
        destinatari_cc: list[str] | None = None,
        # ⭐ Per una mail che non e' di sistema: l'azienda e CHI la manda — in
        #    un invio diretto, l'utente della richiesta. Vedi `insert_log`.
        emittente_fiscale_id: int | None = None,
        creato_da_user_id: int | None = None,
    ) -> tuple[int, bool]:
        template, account, oggetto, corpo_html, corpo_testo = self.resolve_and_render(
            codice_template=codice_template,
            variabili=variabili,
            unita_organizzativa_id=unita_organizzativa_id,
            tipo_prestazione_id=tipo_prestazione_id,
            lingua=lingua,
        )

        return self.send_raw(
            account=account,
            destinatario=destinatario,
            destinatari_cc=destinatari_cc,
            oggetto=oggetto,
            corpo_html=corpo_html,
            corpo_testo=corpo_testo,
            email_template_id=template["id"],
            ambito=ambito,
            unita_organizzativa_id=unita_organizzativa_id,
            pratica_id=pratica_id,
            auth_user_id=auth_user_id,
            contesto_json=variabili,
            emittente_fiscale_id=emittente_fiscale_id,
            creato_da_user_id=creato_da_user_id,
        )

    # Scopo: Invia email da dati gia' renderizzati (usato sia da send_email che da outbox).
    #        Crea log, tenta invio, aggiorna stato. Ritorna (log_id, successo).
    def send_raw(
        self,
        *,
        account: dict[str, Any],
        destinatario: str,
        destinatari_cc: list[str] | None = None,
        oggetto: str,
        corpo_html: str,
        corpo_testo: str | None = None,
        # ⛔ L'account del log NON e' un parametro: e' `account["id"]`, cioe'
        #    l'account con cui la mail parte. Fino al 2026-11-20 arrivava anche
        #    come `email_account_id` separato — lo stesso dato da due fonti, che
        #    un chiamante poteva far divergere scrivendo sul log un account
        #    diverso da quello che spediva.
        email_template_id: int | None = None,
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
        emittente_fiscale_id: int | None = None,
        creato_da_user_id: int | None = None,
        # ⛔ Niente allegati, dal 2026-12-20: `send_raw` spedisce le sole mail
        #    di SISTEMA (invii diretti: inviti, reset, digest). La mail di una
        #    bozza nasce dalla conferma (`config.fn_email_bozza_conferma`) e si
        #    spedisce con `spedisci_riga_registro`, coi suoi allegati.
    ) -> tuple[int, bool]:
        # Crea record log con stato PENDING
        log_id = self._repo.insert_log(
            email_account_id=account["id"],
            email_template_id=email_template_id,
            destinatario=destinatario,
            destinatari_cc=destinatari_cc,
            oggetto=oggetto,
            corpo_inviato_html=corpo_html,
            corpo_inviato_testo=corpo_testo,
            stato="PENDING",
            ambito=ambito,
            unita_organizzativa_id=unita_organizzativa_id,
            pratica_id=pratica_id,
            auth_user_id=auth_user_id,
            contesto_json=contesto_json,
            emittente_fiscale_id=emittente_fiscale_id,
            creato_da_user_id=creato_da_user_id,
        )

        # Invio
        canale = self.canale_invio(account)
        if canale == CANALE_NON_CONFIGURATO:
            self._registra_non_configurato(log_id, account, ambito)
            return log_id, False
        if canale == CANALE_CONSOLE:
            self._send_console(
                account, destinatario, destinatari_cc, oggetto, corpo_html,
                corpo_testo,
            )
            # ⭐ `SIMULATA`, non `SENT` — il residuo dichiarato qui e' CHIUSO
            #    (team DB, 2026-09-11: `chk_email_log_stato` ammette il quinto
            #    valore). La mail e' stata stampata, non consegnata, e adesso il
            #    giornale lo dice. Il nome parla dell'ESITO e non del canale:
            #    `_send_console` e' *un* modo di non spedire, e un secondo modo
            #    non chiedera' un sesto valore (brief §7.1).
            # ⛔ `inviato_at` resta NULL, ed e' l'altra meta': e' l'unica colonna
            #    che data una CONSEGNA, e scriverla qui sposterebbe la bugia di
            #    una casella invece di toglierla. Il momento della stampa e' gia'
            #    in `data_insert`.
            self._repo.update_log_stato(
                log_id, "SIMULATA", ambito=ambito, email_account_id=account["id"],
            )
            return log_id, True

        success = self._send_smtp(
            account, destinatario, destinatari_cc, oggetto, corpo_html,
            corpo_testo, log_id, ambito,
        )
        return log_id, success

    # Scopo: Invia email via SMTP reale, aggiorna log con esito. Ritorna True se successo.
    # ⚠️ `ambito` arriva fin qui perche' l'esito dell'invio si scrive su
    #    `config.email_log`, e su una riga `SISTEMA` quella scrittura passa da
    #    una porta diversa (vedi `EmailRepository.update_log_stato`). Non e' un
    #    parametro descrittivo: sceglie la porta.
    def _send_smtp(
        self,
        account: dict[str, Any],
        destinatario: str,
        destinatari_cc: list[str] | None,
        oggetto: str,
        corpo_html: str,
        corpo_testo: str | None,
        log_id: int,
        ambito: str,
        allegati: list[dict[str, Any]] | None = None,
        rispondi_a: str | None = None,
    ) -> bool:
        server: smtplib.SMTP | smtplib.SMTP_SSL | None = None
        try:
            encrypted_pw = account.get("smtp_password_encrypted")
            if not encrypted_pw:
                self._repo.update_log_stato(
                    log_id, "FAILED", ambito=ambito,
                    errore="Password SMTP non configurata per l'account.",
                    email_account_id=account["id"],
                )
                return False
            password = crypto_service.decrypt(encrypted_pw)

            corpo = MIMEMultipart("alternative")
            if corpo_testo:
                corpo.attach(MIMEText(corpo_testo, "plain", "utf-8"))
            corpo.attach(MIMEText(corpo_html, "html", "utf-8"))
            # ⭐ Con allegati il messaggio e' `mixed`: il corpo alternativo
            #    (testo + HTML) e poi i file. Senza, resta il solo corpo.
            # ⛔ Un file che non si legge fa FALLIRE l'invio (OSError, ramo
            #    sotto): una mail che parte senza l'allegato promesso e'
            #    peggio di una che non parte e lo dice nel log.
            msg = self._componi_con_allegati(corpo, allegati) if allegati else corpo
            msg["Subject"] = oggetto_su_una_riga(oggetto)
            msg["From"] = account["email_from"]
            msg["To"] = destinatario
            if destinatari_cc:
                msg["Cc"] = ", ".join(destinatari_cc)
            # ⭐ A chi si risponde: l'indirizzo della RIGA, se lo porta (la mail
            #    d'azienda, R-17: parte dalla casella di sistema ma chi risponde
            #    scrive all'azienda), altrimenti quello dell'account.
            rispondi = rispondi_a or account.get("email_reply_to")
            if rispondi:
                msg["Reply-To"] = rispondi

            all_recipients = [destinatario] + (destinatari_cc or [])

            server = apri_sessione_smtp(account, password, timeout=_SMTP_TIMEOUT_SEND)
            server.sendmail(account["email_from"], all_recipients, msg.as_string())

            now = datetime.now(timezone.utc).isoformat()
            self._repo.update_log_stato(
                log_id, "SENT", ambito=ambito, inviato_at=now,
                email_account_id=account["id"],
            )
            logger.info("Email inviata: log_id=%s dest=%s", log_id, destinatario)
            return True

        # ⚠️ `ServiceError` e' il path di un allegato fuori dalla radice
        #    (`percorso_allegato`): la mail non parte, e il log lo dice invece
        #    di restare PENDING. `MessageError` e' un'intestazione che il modulo
        #    `email` rifiuta di comporre (un a capo nel mittente o nel
        #    destinatario): non e' un `ValueError`.
        except (smtplib.SMTPException, MessageError, OSError, ValueError, ServiceError) as exc:
            errore = descrivi_errore_smtp(exc, account) if isinstance(exc, smtplib.SMTPException) else str(exc)
            self._repo.update_log_stato(
                log_id, "FAILED", ambito=ambito, errore=errore[:500],
                email_account_id=account["id"],
            )
            logger.exception("Errore invio email: log_id=%s dest=%s", log_id, destinatario)
            return False
        finally:
            if server:
                _chiudi_sessione(server)

    # Scopo: Il messaggio `mixed` — il corpo alternativo seguito dai file
    #        allegati, letti col BB `contenuto_allegato` (il disco delle mail o,
    #        per un allegato `DOCUMENTO`, lo storage dei documenti).
    def _componi_con_allegati(
        self, corpo: MIMEMultipart, allegati: list[dict[str, Any]],
    ) -> MIMEMultipart:
        msg = MIMEMultipart("mixed")
        msg.attach(corpo)
        for allegato in allegati:
            contenuto = contenuto_allegato(allegato)
            principale, _, secondario = (
                allegato.get("mime_type") or "application/octet-stream"
            ).partition("/")
            parte = MIMEBase(principale, secondario or "octet-stream")
            parte.set_payload(contenuto)
            encoders.encode_base64(parte)
            parte.add_header("Content-Disposition", "attachment", filename=allegato["nome_file"])
            msg.attach(parte)
        return msg

    # Scopo: Registra sul giornale che l'email NON e' partita perche' l'account
    #        non e' configurato — con il motivo e la strada per rimediare.
    # ⛔ `FAILED` e non `SENT`, ed e' il punto di tutta questa modifica: una mail
    #    che non e' partita deve leggersi diversa da una consegnata. `FAILED` e'
    #    gia' nel vocabolario del `CHECK`, quindi questo ramo non aspetta nessuno.
    # ⭐ E TORNA IN CODA — ed e' un BENE, non un difetto. La `SELECT` di
    #    `send_pending_emails` ripesca anche i `FAILED` finche'
    #    `tentativi < max_tentativi` (default 3), e `tentativi` lo incrementa
    #    l'UPDATE dell'esito da ENTRAMBE le strade (`update_log_stato` e, per
    #    l'ambito SISTEMA, `config.fn_chiudi_email_sistema`) — quindi la riga si
    #    ferma da se' dopo tre giri.
    #    ⇒ Il ripescaggio e' il RECUPERO: se l'SMTP viene configurato entro quei
    #    tre tick, la mail parte da sola. E' esattamente il caso capitato il
    #    2026-09-11, dove il digest era stato accodato prima dell'SMTP.
    # ⚠️ Questo commento diceva l'opposto — «non torna in coda» — leggendo il
    #    commento in testa a `send_pending_emails`, che nomina «PENDING o RETRY»
    #    e OMETTE `FAILED`. La SELECT vera dice altro: *un commento non e' una
    #    fonte, e l'ho scoperto fidandomene.*
    # ⚠️ IL LIMITE VERO sta a valle e NON e' di questo ramo: esaurito il terzo
    #    tentativo la riga e' terminale, e un rilancio a mano non esiste —
    #    `spedisci_riga_registro` la spedisce solo alla conferma e dal command,
    #    che non la ripesca piu'. Sulle mail d'azienda la bozza torna `DRAFT` e
    #    l'operatore la rimanda (D-28); su quelle di SISTEMA no. Vale
    #    per QUALUNQUE mail fallita, non per il solo placeholder: e' la politica
    #    di retry del giornale, che esisteva prima di questa modifica.
    #    ⇒ Il rimedio, se si vuole, e' un verbo «rilancia» sul giornale email —
    #    il service c'e' gia', manca la rotta. E' lavoro di backend, non una
    #    richiesta al team DB.
    def _registra_non_configurato(
        self, log_id: int, account: dict[str, Any], ambito: str,
    ) -> None:
        motivo = _motivo_non_configurato(account)
        logger.error("Email NON inviata: log_id=%s %s", log_id, motivo)
        self._repo.update_log_stato(
            log_id, "FAILED", ambito=ambito, errore=motivo,
            email_account_id=account["id"],
        )

    # Scopo: Logga email in console (modalita' DEBUG senza SMTP reale).
    def _send_console(
        self,
        account: dict[str, Any],
        destinatario: str,
        destinatari_cc: list[str] | None,
        oggetto: str,
        corpo_html: str,
        corpo_testo: str | None,
        allegati: list[dict[str, Any]] | None = None,
        rispondi_a: str | None = None,
    ) -> None:
        separator = "=" * 60
        logger.info(
            "\n%s\nEMAIL (console mode)\n%s\n"
            "Da:       %s\nA:        %s\nCC:       %s\nRisposta: %s\nOggetto:  %s\n"
            "Allegati: %s\n"
            "%s\n%s\n%s",
            separator, separator,
            account.get("email_from", "N/D"),
            destinatario,
            ", ".join(destinatari_cc) if destinatari_cc else "(nessuno)",
            rispondi_a or account.get("email_reply_to") or "(al mittente)",
            oggetto,
            ", ".join(a["nome_file"] for a in allegati) if allegati else "(nessuno)",
            "-" * 60,
            corpo_testo or "(solo HTML)",
            separator,
        )

    # Scopo: Spedisce una riga del registro (`config.email_log`) e ne chiude
    #        l'esito: la sede unica dell'invio di una mail gia' registrata.
    #        La chiamano la conferma della bozza (`EmailOutboxService.
    #        confirm_and_send`, subito dopo `config.fn_email_bozza_conferma`) e
    #        il job (`send_pending_emails`, per i tentativi successivi). Prima
    #        del 2026-12-20 si chiamava `retry_log_entry` e la usava il solo job:
    #        la conferma ne aveva una copia sua.
    # ⚠️ L'ambito si legge dal `log_detail` che il chiamante ha gia' in mano
    #    (`get_log` lo consegna): serve a scegliere la porta con cui si
    #    scrive l'esito, non a descrivere la riga.
    # ⭐ Gli allegati si rileggono dal REGISTRO: le copie le ha fatte la conferma,
    #    prima del primo tentativo (D-29). Il processo li vede perche' la policy
    #    degli allegati passa da quella del log, che gli da' le mail del suo
    #    perimetro. Un allegato `DOCUMENTO` si legge dallo storage dei documenti
    #    (`contenuto_allegato`).
    # ⭐ Sulle mail d'azienda l'esito lo chiude `config.fn_email_chiudi_esito`
    #    (via `update_log_stato`): e' il DB a dire se `FAILED` e' finale o torna
    #    in coda, e a esito finale porta con se' la bozza e l'evento sul
    #    documento (D-28). Qui non si tocca la bozza.
    # ⭐ `rispondi_a` viene dalla riga (2026-12-31, R-17): lo ha la sola mail
    #    d'azienda, e vince sul «rispondi a» dell'account che la spedisce.
    def spedisci_riga_registro(self, log_id: int, account: dict[str, Any], log_detail: dict[str, Any]) -> bool:
        ambito = log_detail["ambito"]
        canale = self.canale_invio(account)
        if canale == CANALE_NON_CONFIGURATO:
            # ⛔ Ritentare su un account che non puo' spedire non e' un tentativo:
            #    e' lo stesso guasto una seconda volta. Si dice, e si torna False.
            self._registra_non_configurato(log_id, account, ambito)
            return False
        allegati = self._repo.list_allegati_by_log(log_id)
        if canale == CANALE_CONSOLE:
            self._send_console(
                account,
                log_detail["destinatario"],
                log_detail.get("destinatari_cc"),
                log_detail["oggetto"],
                log_detail.get("corpo_inviato_html", ""),
                log_detail.get("corpo_inviato_testo"),
                allegati,
                rispondi_a=log_detail.get("rispondi_a"),
            )
            # ⭐ Stesso esito del gemello in `send_raw`: stampata, non spedita.
            #    ⛔ `inviato_at` NULL (brief §7.1) — e qui la riga potrebbe gia'
            #    averne uno da un tentativo precedente: `fn_chiudi_email_sistema`
            #    fa `COALESCE(p_inviato_at, l.inviato_at)`, quindi NON passarlo
            #    conserva quello vecchio invece di sovrascriverlo con una data
            #    che descriverebbe una consegna mai avvenuta.
            self._repo.update_log_stato(
                log_id, "SIMULATA", ambito=ambito, email_account_id=account["id"],
            )
            return True
        return self._send_smtp(
            account,
            log_detail["destinatario"],
            log_detail.get("destinatari_cc"),
            log_detail["oggetto"],
            log_detail.get("corpo_inviato_html", ""),
            log_detail.get("corpo_inviato_testo"),
            log_id,
            ambito,
            allegati,
            rispondi_a=log_detail.get("rispondi_a"),
        )

    # Scopo: Testa la connessione SMTP di un account (senza inviare email).
    def test_connection(self, account_id: int) -> dict[str, Any]:
        account = self._repo.get_account_with_password(account_id)
        # L'id lo sceglie l'amministratore (endpoint di test SMTP): 404 come il
        # dettaglio dell'account.
        ErrorManager.require(
            account is not None,
            code=E_EMAIL_ACCOUNT_NOT_FOUND,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_ACCOUNT_NOT_FOUND],
            detail=f"email_account_id={account_id}",
        )
        assert account is not None

        canale = self.canale_invio(account)
        if canale == CANALE_NON_CONFIGURATO:
            # ⛔ Rispondeva `success: True` — ed e' il verde che ha ingannato di
            #    persona il 2026-09-10: «test connessione OK» su un account che
            #    non poteva spedire nulla. Un test che non prova niente non
            #    risponde OK.
            # ⚠️ La CONSEGUENZA e' quella del test, non quella dell'invio: qui
            #    nessuna mail e' in gioco, e questo messaggio lo legge un
            #    amministratore nel drawer (`meta.last_test_message`).
            return {
                "success": False,
                "message": _motivo_non_configurato(
                    account, conseguenza=_CONSEGUENZA_TEST,
                ),
            }
        if canale == CANALE_CONSOLE:
            return {"success": True, "message": "Console mode (DEBUG) — nessun test SMTP necessario."}

        encrypted_pw = account.get("smtp_password_encrypted")
        if not encrypted_pw:
            return {"success": False, "message": "Password SMTP non configurata per l'account."}

        server: smtplib.SMTP | smtplib.SMTP_SSL | None = None
        try:
            password = crypto_service.decrypt(encrypted_pw)
            server = apri_sessione_smtp(account, password, timeout=_SMTP_TIMEOUT_TEST)
            return {"success": True, "message": "Connessione SMTP riuscita."}
        except Exception as exc:
            return {"success": False, "message": descrivi_errore_smtp(exc, account)}
        finally:
            if server:
                _chiudi_sessione(server)
