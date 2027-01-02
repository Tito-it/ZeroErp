# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le mail dell'area clienti al cliente (processo `invia_conferme_negozio`):
#        la conferma di un ordine nato dal carrello, con la stampa allegata,
#        l'avviso che una richiesta di prezzo ha una risposta o un rifiuto
#        (brief-negozio-area-clienti §3.5), e la fattura che il cliente ha
#        chiesto di ricevere (brief-area-clienti-fatture-e-saldi §8 punto 15).
# Note: ⭐ Il lavoro e' lo stato scritto sul carrello e sulla riga, non una coda
#       (`shop.fn_invio_lavoro`): un giro che cade non perde niente. E qui non si
#       spedisce: si conferma la bozza, e la posta la fa `send_pending_emails`.
#       ⭐ Il cliente riceve UNA mail. La bozza nasce e si lega alla riga in una
#       transazione; si conferma e si segna partita in un'altra. Se il giro cade
#       fra le due, quello dopo riparte da quella bozza.
#       ⭐ La stampa sta FUORI dalle transazioni: scrive un file. Se poi la
#       bozza non nasce, il giro dopo usa quella stampa invece di farne un'altra.
#       ⛔ La stampa di una FATTURA non si produce mai: si allega quella che il
#       cliente scaricherebbe, e la sceglie il lavoro (`documento_generato_id`).
#       Se non puo' piu' uscire e' un tentativo non riuscito.
#       ⛔ Un errore resta della sua mail: la riga lo conta, e dopo i tentativi
#       dell'azienda diventa «fallita». Le altre mail vanno avanti.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from collections.abc import Callable, Mapping
from typing import Any

from django.contrib.auth.models import AbstractBaseUser
from django.db import transaction

from apps.config.db.sorgenti_repository import SorgentiRepository
from apps.config.sorgenti import SORGENTE_ORDINE_VENDITA
from apps.core.db.email_repository import EmailRepository
from apps.core.db.processi_repository import ProcessiRepository
from apps.core.services.db_error_fields import db_error_code, diagnostica_db
from apps.core.services.email_constants import AMBITO_AZIENDA
from apps.core.services.email_outbox_service import EmailOutboxService
from apps.core.services.email_service import EmailDispatchService
from apps.core.services.fan_out import messaggio_eccezione
from apps.core.services.giro_per_azienda import giro_per_azienda
from apps.core.services.invito_veste import nome_azienda_nelle_email
from apps.core.services.locale_formatters import CURRENCY_SYMBOL, format_date
from apps.core.services.processi import PROCESSO_INVIA_CONFERME_NEGOZIO
from apps.core.services.service_errors import ServiceError
from apps.core.services.utente_per_id import utente_per_id
from apps.documenti.services.context_builders._number_formatting import format_misura
from apps.documenti.services.document_generation_service import DocumentGenerationService
from apps.portale.db.negozio_repository import NegozioInvioRepository

logger = logging.getLogger(__name__)

LIMITE_PER_AZIENDA = 50

TIPO_CONFERMA = "CONFERMA"
TIPO_FATTURA = "FATTURA"
TEMPLATE_CONFERMA = "NEGOZIO_CONFERMA_ORDINE"
TEMPLATE_FATTURA = "PORTALE_FATTURA_RICHIESTA"
# L'esito della richiesta di prezzo (`shop.fn_invio_lavoro`) → il testo.
TEMPLATE_AVVISO = {"RISPOSTA": "NEGOZIO_PREZZO_RISPOSTA", "RIFIUTO": "NEGOZIO_PREZZO_RIFIUTO"}

# ⭐ L'ambito della bozza: la mail del negozio e' dell'AZIENDA (R-17 del brief,
#    §20; Tid, 2026-12-31), non dell'utente tecnico che la prepara: la vede chi
#    lavora dentro quell'azienda, e chi risponde scrive all'azienda.
# ⛔ `rispondi_a` non si passa: lo scrive il DB dal contatto predefinito
#    dell'azienda (`E_CAMPO_NON_AMMESSO` a chi lo manda). Se l'azienda non lo
#    ha, la bozza non nasce (`E_EMAIL_AZIENDA_SENZA_INDIRIZZO`): e' un
#    tentativo non riuscito di questa mail, come gli altri.
AMBITO = AMBITO_AZIENDA

# Come e' finita una mail in questo giro.
PARTITA = "partite"
RIPROVA = "da_riprovare"
FALLITA = "fallite"
SUPERATA = "superate"
CHIAVI_ESITO = ("lette", PARTITA, RIPROVA, FALLITA, SUPERATA)

# Fra la lettura del lavoro e il suo turno la riga e' cambiata: il cliente l'ha
# tolta, o ha confermato il carrello. Non c'e' piu' niente da mandare, e non e'
# un errore.
_CODICI_SUPERATA = frozenset({"E_SHOP_INVIO_NON_TROVATO", "E_SHOP_INVIO_NON_DA_FARE"})


class _MailNonPreparabile(Exception):
    """Un motivo che l'operatore legge cosi' com'e' accanto all'ordine."""


class NegozioInvioService:
    """Prepara e conferma le mail dell'area clienti di UN'azienda.

    Gira dentro l'identita' del suo utente tecnico (`giro_per_azienda`).
    """

    def __init__(
        self,
        *,
        utente_tecnico: AbstractBaseUser,
        emittente_soggetto_ruolo_id: int | None,
        repo: NegozioInvioRepository | None = None,
        documenti: DocumentGenerationService | None = None,
        bozze: EmailOutboxService | None = None,
        testi: EmailDispatchService | None = None,
        email_repo: EmailRepository | None = None,
        sorgenti: SorgentiRepository | None = None,
    ) -> None:
        self._utente = utente_tecnico
        self._emittente_sr_id = emittente_soggetto_ruolo_id
        self._repo = repo or NegozioInvioRepository()
        self._documenti = documenti or DocumentGenerationService()
        self._bozze = bozze or EmailOutboxService()
        self._testi = testi or EmailDispatchService()
        self._email_repo = email_repo or EmailRepository()
        self._sorgenti = sorgenti or SorgentiRepository()

    # Scopo: tutte le mail da fare dell'azienda, una per una. Rende i contatori
    #        `CHIAVI_ESITO`.
    def lavora(
        self, *, limite: int = LIMITE_PER_AZIENDA,
        on_mail: Callable[[dict[str, Any], str, str | None], None] | None = None,
    ) -> dict[str, int]:
        lavoro = self._repo.list_lavoro(limite)
        conto = {**dict.fromkeys(CHIAVI_ESITO, 0), "lette": len(lavoro)}
        for voce in lavoro:
            esito, errore = self._manda(voce)
            conto[esito] += 1
            if on_mail is not None:
                on_mail(voce, esito, errore)
        return conto

    # Scopo: una mail, dalla riga di lavoro alla bozza confermata.
    def _manda(self, voce: dict[str, Any]) -> tuple[str, str | None]:
        tipo, lavoro_id = voce["tipo"], voce["id"]
        try:
            email_id = voce["email_id"] or self._prepara(voce)
            with transaction.atomic():
                self._email_repo.bozza_conferma(email_id)
                self._repo.segna_partito(tipo, lavoro_id)
            return PARTITA, None
        except Exception as exc:  # isolamento per mail voluto
            return self._registra_errore(voce, exc)

    # Scopo: il testo e la bozza, legata alla riga prima di confermarla.
    # ⛔ Senza un indirizzo non si prepara niente: una bozza nata senza
    #    destinatario resterebbe legata alla riga, e l'indirizzo aggiunto dopo
    #    in anagrafica non la raggiungerebbe.
    def _prepara(self, voce: dict[str, Any]) -> int:
        if not voce["destinatario"]:
            raise _MailNonPreparabile("Il cliente non ha un contatto predefinito con un indirizzo email.")
        if voce["tipo"] == TIPO_CONFERMA:
            documento_id = self._stampa(voce)
            with transaction.atomic():
                email_id = self._bozza_da_stampa(documento_id, template=TEMPLATE_CONFERMA, documento="ordine")
                self._repo.lega_bozza(voce["tipo"], voce["id"], email_id)
        elif voce["tipo"] == TIPO_FATTURA:
            if not voce["documento_generato_id"]:
                raise _MailNonPreparabile("La stampa della fattura non può più uscire.")
            with transaction.atomic():
                email_id = self._bozza_da_stampa(
                    int(voce["documento_generato_id"]), template=TEMPLATE_FATTURA, documento="fattura",
                )
                self._repo.lega_bozza(voce["tipo"], voce["id"], email_id)
        else:
            with transaction.atomic():
                email_id = self._bozza_avviso(voce)
                self._repo.lega_bozza(voce["tipo"], voce["id"], email_id)
        return email_id

    # Scopo: la stampa dell'ordine: l'ultima, se si puo' ancora spedire;
    #        altrimenti una nuova, col pezzo che usa «Emetti».
    def _stampa(self, voce: dict[str, Any]) -> int:
        sorgente = self._sorgenti.get_sorgente_attiva(SORGENTE_ORDINE_VENDITA)
        if sorgente is None:
            raise _MailNonPreparabile(f"La sorgente {SORGENTE_ORDINE_VENDITA} non è attiva.")
        tipo_id, ordine_id = int(sorgente["id"]), int(voce["ordine_id"])
        ultime = self._documenti.list_documenti_per_sorgente(
            self._utente, sorgente_tipo_id=tipo_id, sorgente_id=ordine_id, limit=1,
        )["results"]
        if ultime and not ultime[0]["superata"] and ultime[0]["invia_email_blocco_reason"] is None:
            return int(ultime[0]["id"])
        emittente = int(voce["emittente_fiscale_id"])
        return int(self._documenti.genera_documento(
            self._utente, emittente_fiscale_id=emittente, emittente_scope=[emittente],
            sorgente_tipo_id=tipo_id, sorgente_id=ordine_id,
        )["id"])

    # Scopo: la bozza di una mail che porta la stampa di un documento: la
    #        conferma d'ordine, la fattura chiesta dal cliente. Azienda,
    #        controparte, destinatario e allegati li mette il verbo, dalla
    #        stampa. `documento` e' il prefisso delle variabili del testo
    #        (`ordine_numero`, `fattura_data`).
    # ⛔ Il destinatario non si passa: quando la bozza la scrive il processo il
    #    verbo usa la stessa regola del lavoro (D-F21).
    def _bozza_da_stampa(self, documento_id: int, *, template: str, documento: str) -> int:
        dati = self._email_repo.dati_invio_documento(documento_id)
        if dati is None:
            raise _MailNonPreparabile("La stampa del documento non si trova.")
        variabili = {
            f"{documento}_numero": dati["documento_numero"],
            f"{documento}_data": format_date(dati["documento_data"]),
            "azienda": dati["azienda"],
        }
        template_riga, _account, oggetto, corpo_html, corpo_testo = self._testi.resolve_and_render(
            codice_template=template, variabili=variabili,
        )
        return self._email_repo.bozza_da_documento(
            documento_generato_id=documento_id, ambito=AMBITO,
            oggetto=oggetto, corpo_html=corpo_html, corpo_testo=corpo_testo,
            email_template_id=template_riga["id"], contesto_json=variabili,
        )

    # Scopo: la bozza dell'avviso di una risposta al prezzo, o di un rifiuto.
    def _bozza_avviso(self, voce: dict[str, Any]) -> int:
        variabili = {
            # Una quantita' senza zeri inutili («3», «2,5»); un prezzo con
            # almeno due decimali. `format_misura` rende sempre la virgola.
            "quantita": format_misura(voce["quantita"], campo="quantita").rstrip("0").rstrip(","),
            "unita": voce["uom_codice"],
            "articolo_codice": voce["articolo_codice"],
            "articolo_descrizione": voce["articolo_descrizione"],
            "azienda": nome_azienda_nelle_email(self._emittente_sr_id),
        }
        if voce["esito"] == "RISPOSTA":
            variabili["prezzo"] = f"{format_misura(voce['prezzo'], campo='prezzo')} {CURRENCY_SYMBOL}"
            variabili["valido_fino"] = format_date(voce["valido_fino"])
        else:
            variabili["motivo"] = voce["motivo"]
        return int(self._bozze.prepare_draft(
            codice_template=TEMPLATE_AVVISO[voce["esito"]],
            destinatario=voce["destinatario"],
            variabili=variabili,
            ambito=AMBITO,
            emittente_fiscale_id=voce["emittente_fiscale_id"],
            soggetto_ruolo_id=voce["soggetto_ruolo_id"],
        )["id"])

    # Scopo: scrive l'errore sulla riga e dice come e' finita. Se non si riesce
    #        nemmeno a scriverlo, la riga resta da fare: lo dice il log.
    def _registra_errore(self, voce: dict[str, Any], exc: Exception) -> tuple[str, str | None]:
        if _codice(exc) in _CODICI_SUPERATA:
            return SUPERATA, None
        errore = _frase(exc)
        logger.warning(
            "negozio_invio.mail_non_partita tipo=%s id=%s errore=%s",
            voce["tipo"], voce["id"], errore,
            exc_info=not isinstance(exc, (_MailNonPreparabile, ServiceError)),
        )
        try:
            with transaction.atomic():
                stato = self._repo.segna_fallito(voce["tipo"], voce["id"], errore)
        except Exception as exc_registro:  # il giro prosegue con le altre mail
            if _codice(exc_registro) in _CODICI_SUPERATA:
                return SUPERATA, None
            logger.exception(
                "negozio_invio.errore_non_registrato tipo=%s id=%s", voce["tipo"], voce["id"],
            )
            return RIPROVA, errore
        return (FALLITA if stato == "FALLITA" else RIPROVA), errore


def _codice(exc: Exception) -> str | None:
    return exc.code if isinstance(exc, ServiceError) else db_error_code(exc)


# Scopo: l'errore come lo legge l'operatore: la frase, col codice se c'e'.
def _frase(exc: Exception) -> str:
    if isinstance(exc, _MailNonPreparabile):
        return str(exc)
    if isinstance(exc, ServiceError):
        return f"{exc.message} ({exc.code})"
    codice = db_error_code(exc)
    if codice is not None:
        return f"{diagnostica_db(exc).messaggio} ({codice})"
    return messaggio_eccezione(exc)


# Scopo: il giro su tutte le aziende, ognuna col suo utente tecnico. Rende il
#        riepilogo della corsa (`meta`).
def invia_conferme_per_roster(
    *,
    limite: int = LIMITE_PER_AZIENDA,
    on_mail: Callable[[dict[str, Any], str, str | None], None] | None = None,
    processi_repo: ProcessiRepository | None = None,
) -> dict[str, Any]:
    def _azienda(badge: Mapping[str, Any]) -> dict[str, int]:
        utente = utente_per_id(badge["auth_user_id"])
        if utente is None:
            raise RuntimeError(f"L'utente tecnico {badge['username']} non esiste.")
        return NegozioInvioService(
            utente_tecnico=utente,
            emittente_soggetto_ruolo_id=badge["emittente_soggetto_ruolo_id"],
        ).lavora(limite=limite, on_mail=on_mail)

    giro = giro_per_azienda(
        PROCESSO_INVIA_CONFERME_NEGOZIO, _azienda,
        evento="negozio_invio", processi_repo=processi_repo,
    )
    return {
        **giro.totali(CHIAVI_ESITO),
        "aziende_servite": len(giro.serviti),
        "aziende_fallite": giro.falliti,
        "aziende_non_servite": giro.non_serviti,
        "per_azienda": [
            {"emittente_codice": badge["emittente_codice"], **conto} for badge, conto in giro.serviti
        ],
    }
