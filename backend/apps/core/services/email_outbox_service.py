# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2025 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Gestione bozze email (outbox): preparazione da template o da una
#        stampa, modifica, conferma e invio, annullamento, allegati.
#        Dal 2026-12-20 ogni scrittura passa dai VERBI del database
#        (`config.fn_email_bozza_*`, brief-db-email-documenti-stampati lotto
#        G): stato, permesso (`invia_email`), formati e limiti degli allegati
#        li giudica il DB. Qui restano il testo (template reso, D-32), i file
#        su disco e la spedizione.
# ------------------------------------------------------------

from __future__ import annotations

import logging
import os
import uuid
from collections.abc import Iterable
from datetime import datetime, timezone
from typing import Any

from django.db import transaction

from apps.core.db.email_repository import EmailRepository
from apps.core.services.email_allegati_storage import percorso_allegato, radice_allegati
from apps.core.services.email_service import EmailDispatchService
from apps.core.services.error_manager import ErrorManager
from apps.core.services.error_messages_fallback import USER_MESSAGE_FALLBACK
from apps.core.services.locale_formatters import format_date
from apps.core.services.payload_helpers import PayloadValidator
from apps.core.services.service_errors import ServiceError
from apps.core.services.testata_guard import o_not_found

logger = logging.getLogger("zeroerp.email")

E_OUTBOX = "E_OUTBOX"

# Campi della bozza che l'operatore puo' modificare (PATCH outbox): il
# contratto della rotta, da cui nasce lo schema OpenAPI. ⭐ La regola la fa
# rispettare il DB (`config.fn_email_bozza_modifica`, `E_CAMPO_NON_AMMESSO` su
# un campo fuori elenco): questo elenco la descrive, non la ripete.
# ⭐ `ambito` (dal 2026-12-21, D-36 … D-39): `REPARTO` o `OPERATORE`, e lo cambia
#    solo l'autore della bozza (`E_EMAIL_BOZZA_AMBITO_SOLO_AUTORE`). Reparto e
#    account NON si passano: li ricava il DB dall'ambito
#    (`config.fn_email_ambito_bozza`). ⚠️ Chi non ha un reparto e chiede
#    `REPARTO` resta `OPERATORE`: l'ambito vero e' quello della bozza riletta,
#    che `update_draft` rende.
DRAFT_EDITABILI: frozenset[str] = frozenset({
    "oggetto", "corpo_html", "corpo_testo", "destinatario", "destinatari_cc",
    "ambito",
})

# ⭐ Le condizioni che non sono dati errati (brief-db-codici-non-trovato-email-
#    e-permessi §2 e §4, 2026-10-08). Fuori perimetro RLS e inesistente escono
#    uguali: il 404 non rivela le bozze degli altri. Dal 2026-12-20 li solleva
#    il DB (`config.fn_email_bozza_prendi`) dentro ogni verbo: qui servono alle
#    sole letture.
E_EMAIL_BOZZA_NOT_FOUND = "E_EMAIL_BOZZA_NOT_FOUND"
E_EMAIL_ACCOUNT_NON_CONFIGURATO = "E_EMAIL_ACCOUNT_NON_CONFIGURATO"
# ⭐ Il pre-check della rotta `da-documento` usa il codice del DB
#    (`config.fn_email_bozza_da_documento`): la stampa non c'e' o non si vede.
E_EMAIL_DOCUMENTO_NON_TROVATO = "E_EMAIL_DOCUMENTO_NON_TROVATO"

# Il template della mail di una stampa (seed di primo impianto, D-24).
TEMPLATE_INVIO_DOCUMENTO = "INVIO_DOCUMENTO"


class EmailOutboxService:
    """Gestione bozze email: preparazione, modifica, invio, annullamento, allegati."""

    def __init__(self) -> None:
        self._repo = EmailRepository()
        self._dispatch = EmailDispatchService()

    # Scopo: La bozza per id, o 404 `E_EMAIL_BOZZA_NOT_FOUND` (id inesistente
    #        o fuori perimetro RLS: per il client la stessa cosa). ⭐ Sede unica
    #        della lettura «bozza o non trovato» (regola del 2, ok Tid
    #        2026-10-09): la usano le view che leggono la bozza senza un verbo
    #        (dettaglio, lista allegati). ⛔ Un verbo NON la rilegge prima: lo
    #        stato e la visibilita' li controlla il verbo del DB.
    def get_bozza(self, outbox_id: int) -> dict[str, Any]:
        return o_not_found(
            self._repo.get_outbox(outbox_id),
            code=E_EMAIL_BOZZA_NOT_FOUND,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_BOZZA_NOT_FOUND],
            detail=f"email_outbox_id={outbox_id}",
        )

    # Scopo: Prepara una bozza email risolvendo template e account, pre-compilando
    #        oggetto e corpo con le variabili fornite (`config.fn_email_bozza_crea`).
    #        La bozza nasce DRAFT, di chi la crea: l'autore lo scrive il verbo.
    def prepare_draft(
        self,
        *,
        codice_template: str,
        destinatario: str,
        variabili: dict[str, Any],
        unita_organizzativa_id: int | None = None,
        tipo_prestazione_id: int | None = None,
        lingua: str = "it",
        # ⛔ Senza default, ed e' il punto: `SISTEMA` come ripiego rendeva
        #    indistinguibile «non dichiarato» da «di sistema», proprio sulla
        #    colonna su cui il database decide chi puo' leggere.
        ambito: str,
        emittente_fiscale_id: int | None = None,
        pratica_id: int | None = None,
        auth_user_id: int | None = None,
        destinatari_cc: list[str] | None = None,
        # La controparte a cui la mail e' diretta: la riconosce lo storico
        # delle mail della sua scheda.
        soggetto_ruolo_id: int | None = None,
    ) -> dict[str, Any]:
        # Risolvi template + account + renderizza (metodo condiviso con EmailDispatchService)
        template, account, oggetto, corpo_html, corpo_testo = self._dispatch.resolve_and_render(
            codice_template=codice_template,
            variabili=variabili,
            unita_organizzativa_id=unita_organizzativa_id,
            tipo_prestazione_id=tipo_prestazione_id,
            lingua=lingua,
        )

        outbox_id = self._repo.bozza_crea({
            "ambito": ambito,
            "destinatario": destinatario,
            "destinatari_cc": destinatari_cc,
            "oggetto": oggetto,
            "corpo_html": corpo_html,
            "corpo_testo": corpo_testo,
            "email_account_id": account["id"],
            "email_template_id": template["id"],
            "emittente_fiscale_id": emittente_fiscale_id,
            "unita_organizzativa_id": unita_organizzativa_id,
            "pratica_id": pratica_id,
            "auth_user_id": auth_user_id,
            "soggetto_ruolo_id": soggetto_ruolo_id,
            "contesto_json": variabili,
        })
        return self.get_bozza(outbox_id)

    # Scopo: La bozza della mail di una stampa (`POST /core/email/bozze/
    #        da-documento/`). Il BE rende il testo (D-32): risolve
    #        `INVIO_DOCUMENTO` con la sorgente del documento (D-10) e le sei
    #        variabili; azienda, controparte, ambito effettivo, destinatario
    #        predefinito e file della stampa li decide il verbo
    #        (`config.fn_email_bozza_da_documento`). Ritorna la bozza e i
    #        destinatari proposti, per il campo «a» del drawer.
    # ⚠️ `unita_organizzativa_id` e' il reparto di chi chiede: sceglie
    #    l'override del template per reparto, come in `prepare_draft`. Il
    #    reparto della BOZZA lo decide il verbo (REPARTO senza reparto →
    #    OPERATORE).
    # ⚠️ `documento_data` e' la data del documento nel formato delle date di
    #    stampa (BB `format_date`). Un tipo di documento senza data (D-35) la da'
    #    NULL: allora `{{documento_data}}` resta scritto nella bozza e
    #    l'operatore lo vede prima di confermare (`render_template` non tocca una
    #    variabile senza valore). Per questo il NULL NON passa dal formattatore,
    #    che lo renderebbe stringa vuota («del » nel testo, senza avviso).
    def da_documento(
        self,
        *,
        documento_generato_id: int,
        ambito: str,
        operatore: str,
        unita_organizzativa_id: int | None = None,
        lingua: str = "it",
    ) -> dict[str, Any]:
        dati = o_not_found(
            self._repo.dati_invio_documento(documento_generato_id),
            code=E_EMAIL_DOCUMENTO_NON_TROVATO,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_DOCUMENTO_NON_TROVATO],
            detail=f"documento_generato_id={documento_generato_id}",
        )
        variabili: dict[str, Any] = {
            "documento_tipo": dati["documento_tipo"],
            "documento_numero": dati["documento_numero"],
            "documento_data": (
                format_date(dati["documento_data"])
                if dati["documento_data"] is not None else None
            ),
            "controparte": dati["controparte"],
            "azienda": dati["azienda"],
            "operatore": operatore,
        }
        template, _account, oggetto, corpo_html, corpo_testo = self._dispatch.resolve_and_render(
            codice_template=TEMPLATE_INVIO_DOCUMENTO,
            variabili=variabili,
            unita_organizzativa_id=unita_organizzativa_id,
            lingua=lingua,
            sorgente_tipo_id=dati["sorgente_tipo_id"],
        )
        outbox_id = self._repo.bozza_da_documento(
            documento_generato_id=documento_generato_id,
            ambito=ambito,
            oggetto=oggetto,
            corpo_html=corpo_html,
            corpo_testo=corpo_testo,
            email_template_id=template["id"],
            contesto_json=variabili,
        )
        return {
            "bozza": self.get_bozza(outbox_id),
            "destinatari_proposti": self._repo.destinatari_proposti(documento_generato_id),
        }

    # Scopo: I contatti proposti per la mail di una stampa
    #        (`config.fn_email_destinatari_proposti`): prima la controparte col
    #        predefinito in testa. Lista vuota se la stampa non si vede.
    def destinatari_proposti(self, documento_generato_id: int) -> list[dict[str, Any]]:
        return self._repo.destinatari_proposti(documento_generato_id)

    # Scopo: Aggiorna campi editabili di una bozza DRAFT
    #        (`config.fn_email_bozza_modifica`).
    # ⭐ Le chiavi ammesse e lo stato li giudica il verbo (`E_CAMPO_NON_AMMESSO`,
    #    `E_EMAIL_NON_BOZZA`): un PATCH che «riesce» senza aver scritto il campo
    #    resta impossibile, e la regola ha una sede sola. Qui restano le due
    #    regole della ROTTA: `destinatari_cc` e' una lista di stringhe (o null),
    #    e un PATCH senza campi e' un 400 (Tid, 2026-10-20). Dal 2026-12-21
    #    `ambito` arriva al verbo in maiuscolo.
    # ⚠️ `outbox_id` e' positional-only: il corpo arriva come `**kwargs`, e un
    #    corpo `{"outbox_id": 1}` dava `TypeError: multiple values` — un 500.
    def update_draft(self, outbox_id: int, /, **kwargs: Any) -> dict[str, Any]:
        cc = kwargs.get("destinatari_cc")
        ErrorManager.require(
            cc is None or (isinstance(cc, list) and all(isinstance(x, str) for x in cc)),
            code=E_OUTBOX,
            message="I destinatari in copia devono essere una lista di indirizzi.",
            detail=f"destinatari_cc={cc!r}",
        )
        PayloadValidator(validation_code=E_OUTBOX).require_campi_da_aggiornare(kwargs)
        # L'ambito in maiuscolo, come la rotta che fa nascere la bozza
        # (`optional_upper`): `"reparto"` vale `REPARTO` in tutte e due. Solo
        # la forma: un valore che non e' una stringa, o fuori dominio, lo
        # giudica il verbo.
        if isinstance(kwargs.get("ambito"), str):
            kwargs["ambito"] = kwargs["ambito"].strip().upper()
        self._repo.bozza_modifica(outbox_id, kwargs)
        return self.get_bozza(outbox_id)

    # Scopo: Il gesto «invia»: `config.fn_email_bozza_conferma` fa nascere la
    #        riga del registro (con gli allegati copiati, D-29) e porta la bozza
    #        a READY; poi la riga si spedisce con la sede unica condivisa col
    #        job (`spedisci_riga_registro`), che chiude l'esito.
    # ⛔ La conferma NON sta in una transazione con lo SMTP: e' committata
    #    (autocommit) prima che la mail parta. Se l'applicazione cade dopo,
    #    la riga ha il suo tempo riservato (`email_invio_attesa_minuti`) e poi
    #    la prende il job: una mail confermata non resta ferma (D-21).
    # ⭐ L'esito della bozza lo scrive il DB a esito FINALE
    #    (`config.fn_email_chiudi_esito`, D-28): un primo fallimento con
    #    tentativi residui lascia la bozza READY («in invio») e la riga in
    #    coda; non c'e' un secondo «invia» possibile nel mezzo.
    # ⚠️ L'account e' quello che la conferma ha scritto sulla riga, risolto
    #    ADESSO per il reparto della mail (non quello della preparazione).
    def confirm_and_send(self, outbox_id: int) -> dict[str, Any]:
        log_id = self._repo.bozza_conferma(outbox_id)
        log = self._repo.get_log(log_id)
        # ⛔ Un controllo, non un `assert` (che con `-O` sparisce): la riga e'
        #    nata un'istruzione fa sotto la stessa RLS, e non vederla e' il
        #    patto rotto fra il verbo e la policy. La mail resta in coda per il
        #    job (D-21); qui si dice, non si prosegue con un `None`.
        if log is None:
            raise RuntimeError(f"email_log_id={log_id} appena nato e non visibile")
        account = self._repo.get_account_with_password(log["email_account_id"])
        ErrorManager.require(
            account is not None,
            code=E_EMAIL_ACCOUNT_NON_CONFIGURATO,
            message=USER_MESSAGE_FALLBACK[E_EMAIL_ACCOUNT_NON_CONFIGURATO],
            detail=f"email_log_id={log_id} email_account_id={log['email_account_id']}",
        )
        assert account is not None
        self._dispatch.spedisci_riga_registro(log_id, account, log)
        return self.get_bozza(outbox_id)

    # Scopo: Annulla una bozza DRAFT (`config.fn_email_bozza_annulla`): il
    #        verbo toglie gli allegati e rende i percorsi che nessun'altra riga
    #        cita piu'.
    # ⚠️ I file si cancellano DOPO il commit: se la transazione fallisce le
    #    righe restano, e devono trovare il loro file.
    def cancel_draft(self, outbox_id: int) -> dict[str, Any]:
        with transaction.atomic():
            file_paths = self._repo.bozza_annulla(outbox_id)
            transaction.on_commit(lambda: _delete_files(file_paths))
        return self.get_bozza(outbox_id)

    # Scopo: Aggiunge un file caricato a una bozza DRAFT: il file si scrive su
    #        disco, poi la riga col verbo (`config.fn_email_bozza_allega_file`).
    # ⭐ Formato (`config.email_formati_ammessi`, D-14), peso e numero
    #    (parametri `email_allegato_max_mb`, `email_allegati_max_numero`, D-26)
    #    e stato della bozza li giudica il DB. Ritirati il 2026-12-20
    #    `ALLOWED_MIME_TYPES` e i settings `EMAIL_ATTACHMENT_MAX_*`: una
    #    seconda copia delle regole, gia' divergente (il DB le ha per azienda).
    # ⚠️ Se il verbo rifiuta, il file appena scritto non ha chi lo punta: si
    #    toglie, e l'errore risale.
    def add_attachment(
        self,
        outbox_id: int,
        file_name: str,
        file_content: bytes,
        mime_type: str,
    ) -> dict[str, Any]:
        root = radice_allegati()
        now = datetime.now(timezone.utc)
        sub_dir = os.path.join(str(now.year), f"{now.month:02d}")
        abs_dir = os.path.join(root, sub_dir)
        os.makedirs(abs_dir, exist_ok=True)

        ext = os.path.splitext(file_name)[1] or ""
        unique_name = f"{uuid.uuid4().hex}{ext}"
        abs_path = os.path.join(abs_dir, unique_name)
        rel_path = os.path.join(sub_dir, unique_name)

        with open(abs_path, "wb") as f:
            f.write(file_content)

        try:
            allegato_id = self._repo.bozza_allega_file(
                outbox_id,
                nome_file=file_name,
                mime_type=mime_type,
                dimensione_bytes=len(file_content),
                file_path=rel_path,
            )
        except Exception:
            _delete_file(rel_path)
            raise

        return self._repo.get_allegato(allegato_id) or {}

    # Scopo: Allega a una bozza DRAFT un file di una stampa
    #        (`config.fn_email_bozza_allega_documento`): la riga cita il file
    #        della stampa, non lo copia. Idempotente.
    def add_documento(self, outbox_id: int, documento_generato_file_id: int) -> dict[str, Any]:
        allegato_id = self._repo.bozza_allega_documento(outbox_id, documento_generato_file_id)
        return self._repo.get_allegato(allegato_id) or {}

    # Scopo: Toglie un allegato da una bozza DRAFT
    #        (`config.fn_email_bozza_togli_allegato`). Il file si cancella solo
    #        se il verbo ne rende il percorso: un file ancora citato dalla
    #        storia di un invio, o quello di una stampa, resta dov'e'.
    # ⚠️ Il file si cancella DOPO il commit: se la transazione di chi chiama
    #    fallisce la riga torna, e deve trovare il suo file.
    def remove_attachment(self, allegato_id: int) -> None:
        file_path = self._repo.bozza_togli_allegato(allegato_id)
        if file_path:
            transaction.on_commit(lambda: _delete_file(file_path))


# Scopo: Elimina file fisico da storage (ignora errori se non esiste).
# ⛔ Il percorso si risolve col BB `percorso_allegato`, come il download e
#    l'invio: con un `os.path.join` nudo un `file_path` assoluto o con `..`
#    (il valore viene dal database) faceva cancellare un file FUORI dalla radice.
#    Un percorso rifiutato non si cancella: si scrive nel log e si prosegue,
#    come per un file gia' assente.
def _delete_file(rel_path: str | None) -> None:
    if not rel_path or not rel_path.strip():
        return
    try:
        abs_path = percorso_allegato(rel_path)
    except ServiceError:
        logger.warning("Allegato non cancellato, percorso fuori radice: %r", rel_path)
        return
    try:
        os.remove(abs_path)
    except OSError:
        pass


# Scopo: cancella i file di una lista di percorsi (dopo il commit della
#        cancellazione delle righe), uno per uno e best-effort come `_delete_file`.
def _delete_files(rel_paths: Iterable[str | None]) -> None:
    for rel_path in rel_paths:
        _delete_file(rel_path)
