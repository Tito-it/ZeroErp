# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: BB unico della revoca dei refresh token JWT di un utente: scorre gli
#        `OutstandingToken` e li mette in blacklist, tutti o solo quelli delle
#        sessioni scelte (per `sid`) o di una veste (per `identita_id`). Lo
#        usano le view di revoca sessioni, il cambio password, il blocco della
#        credenziale, il refresh di una veste spenta e lo spegnimento di una
#        veste (operatore, portale, shop). Accanto, `sessione_aperta`: la
#        stessa lettura dei token, per sapere se una sessione e' ancora viva;
#        `lucchetto_sessioni`, che mette in fila rinnovi e revoche;
#        `refresh_riusato`, il refresh gia' ruotato che torna indietro;
#        `credenziale_bloccata`, il blocco dell'amministratore riletto da chi
#        apre o rinnova una sessione;
#        e `chiudi_sessione`: la revoca di UNA sessione con la sua riga LOGOUT.
#
# ⭐ Portato qui da `core/api/sessioni_view.py` il 2026-09-26: il giro esisteva
#    in QUATTRO copie — le due view di revoca (gia' unificate il 2026-09-04),
#    `auth_helpers.apply_new_password` e `amm_software._blacklist_user_tokens`.
#    La copia della disattivazione operatore ingoiava QUALUNQUE errore
#    (`except Exception: pass`): se la scrittura falliva, l'operatore risultava
#    disattivato e le sue sessioni restavano vive, senza una riga di log. E'
#    lo stesso difetto che l'estrazione del 04-09 aveva gia' tolto dalla
#    revoca singola — rimasto vivo nella copia che nessuno guardava.
# ------------------------------------------------------------

from __future__ import annotations

from collections.abc import Callable, Iterator
from contextlib import contextmanager
from datetime import datetime, timedelta
from typing import Any

import jwt
from django.contrib.auth.models import User
from django.db import transaction
from django.utils import timezone
from rest_framework_simplejwt.token_blacklist.models import (
    BlacklistedToken,
    OutstandingToken,
)

from apps.core.db.auth_repository import AuthRepository
from apps.core.services import session_audit_service
from apps.core.services.auth_constants import JWT_CLAIM_IDENTITA_ID, JWT_CLAIM_SID
from apps.core.services.request_context import richiesta_django
from apps.core.services.service_errors import ServiceError


# Un refresh gia' ruotato, ripresentato entro questi secondi, non e' un riuso:
# sono due schede che rinnovano insieme (D-VS-2, Tid, 2026-12-25).
TOLLERANZA_RIUSO_REFRESH = timedelta(seconds=10)


# Scopo: ⭐ Il lucchetto delle sessioni di una credenziale: una transazione che
#        tiene la sua riga `auth_user`. Chi RINNOVA e chi REVOCA passano di qui,
#        e si mettono in fila (2026-12-25, S-3 di
#        brief-be-fe-db-verifica-sicurezza-2026-12): fino a quel giorno un
#        rinnovo nell'istante di una revoca emetteva un successore che la
#        revoca non aveva letto, e la sessione restava viva.
# ⚠️ La riga dell'utente e non i suoi token: il successore di una rotazione e'
#    una riga NUOVA, e un lucchetto sulle righe lette non la vede nascere.
# ⚠️ `no_key`: un INSERT che riferisce l'utente (audit, eventi) non deve
#    aspettare un rinnovo.
# ⛔ Lo stato si legge DOPO il lucchetto, dentro il blocco.
@contextmanager
def lucchetto_sessioni(user_id: int) -> Iterator[None]:
    with transaction.atomic():
        list(User.objects.select_for_update(no_key=True).filter(pk=user_id).values_list("pk"))
        yield


# Scopo: Un amministratore ha bloccato la credenziale? La chiede chi apre o
#        rinnova una sessione (B-29 di brief-be-fe-db-verifica-sicurezza-2026-12).
#        Il blocco scrive e poi chiude le sessioni sotto lo stesso lucchetto: chi
#        apre o viene prima, e il blocco trova il suo token, o viene dopo, e
#        questa lettura vede il blocco.
# ⛔ Va chiamata dentro `lucchetto_sessioni`: letta prima, puo' dire «no» un
#    istante prima che il blocco sia confermato.
def credenziale_bloccata(user_id: int) -> bool:
    return AuthRepository().credenziale_bloccata(user_id)


# Scopo: Il rifiuto di chi APRE una sessione su una credenziale bloccata: lo
#        stesso codice che il login da' prima della password. Stessa regola:
#        dentro `lucchetto_sessioni`.
def richiedi_credenziale_non_bloccata(user_id: int) -> None:
    if credenziale_bloccata(user_id):
        raise ServiceError(
            code="E_CREDENZIALE_BLOCCATA",
            message="Accesso bloccato dall'amministratore.",
            detail="blocco arrivato mentre la sessione si apriva",
        )


# Scopo: blocca i token JWT delle sessioni scelte da `vale_sid` (con `None`:
#        TUTTI i token dell'utente), e ritorna quanti token le APPARTENGONO —
#        non quanti ne ha scritti adesso.
#
# ⛔ La differenza fra i due conteggi e' l'IDEMPOTENZA, e la prima stesura di
#    questo helper l'aveva persa: contando le sole scritture, revocare una
#    sessione i cui token erano gia' tutti bloccati tornava zero, e il
#    chiamante rispondeva «sessione non trovata» a un gesto che aveva gia'
#    funzionato (un doppio click bastava). Chi chiede «questa sessione
#    esiste?» non sta chiedendo «ho scritto qualcosa?».
#
# ⛔ Il `try` copre SOLO la decodifica. Un errore di scrittura PROPAGA: una
#    revoca fallita e' un guasto, non un «best-effort». Le copie che
#    avvolgevano anche la scrittura trasformavano il guasto in un 404 (revoca
#    singola) o in niente del tutto (disattivazione operatore).
#
# ⚠️ Una query per i token gia' bloccati e una `bulk_create`, non una
#    `get_or_create` per token: sul database di sviluppo l'utente ha ~1400
#    token storici, e la forma per-token erano ~1400 SELECT per revocarne uno.
#
# ⚠️ Con `vale_sid=None` non si decodifica niente: si blocca anche il token
#    scaduto o illeggibile. E' innocuo (non era piu' usabile) e toglie il
#    caso in cui una revoca «di tutto» lasci fuori qualcosa per un errore di
#    lettura. Le copie precedenti saltavano i token scaduti con
#    `RefreshToken(...)` che li rifiutava: una riga in meno, nessun effetto.
#
# ⚠️ `vale_sid` riceve sempre una stringa (mai `None`): il claim assente arriva
#    qui come `""` e i chiamanti non devono ripetere il controllo.
#
# ⭐ `identita_id` (D-5, 2026-10-02): le sessioni di UNA veste, cioe' i token
#    il cui claim `identita_id` e' quello dato. Spegnere una veste chiude le
#    sue sessioni e non quelle delle altre vesti della stessa credenziale:
#    fino a quel giorno «Disabilita» su un operatore chiudeva anche la sessione
#    shop della stessa persona, che restava accesa. Si combina con `vale_sid`
#    (devono valere tutti e due). Un token senza il claim non appartiene a
#    nessuna veste, e resta fuori.
def blocca_token_sessioni(
    user_id: int,
    vale_sid: Callable[[str], bool] | None = None,
    *,
    identita_id: int | None = None,
) -> int:
    with lucchetto_sessioni(user_id):
        return _blocca_token(user_id, vale_sid, identita_id)


# Scopo: Il corpo di `blocca_token_sessioni`, sotto il lucchetto.
def _blocca_token(
    user_id: int,
    vale_sid: Callable[[str], bool] | None,
    identita_id: int | None,
) -> int:
    gia_bloccati = set(
        BlacklistedToken.objects.filter(token__user_id=user_id).values_list(
            "token_id", flat=True
        )
    )
    da_bloccare: list[BlacklistedToken] = []
    corrispondenti = 0
    for ot in OutstandingToken.objects.filter(user_id=user_id):
        if vale_sid is not None or identita_id is not None:
            try:
                payload = jwt.decode(
                    ot.token, options={"verify_exp": False, "verify_signature": False}
                )
            except jwt.PyJWTError:
                # Token illeggibile: non appartiene a nessuna sessione riconoscibile.
                continue
            if vale_sid is not None and not vale_sid(str(payload.get(JWT_CLAIM_SID, "") or "")):
                continue
            if identita_id is not None and str(payload.get(JWT_CLAIM_IDENTITA_ID)) != str(identita_id):
                continue
        corrispondenti += 1
        # Gia' bloccato: conta come «esiste», non come «da scrivere».
        if ot.id not in gia_bloccati:
            da_bloccare.append(BlacklistedToken(token=ot))

    if da_bloccare:
        BlacklistedToken.objects.bulk_create(da_bloccare, ignore_conflicts=True)
    return corrispondenti


# Scopo: La sessione `sid` di `user_id` e' ancora APERTA: almeno un suo refresh
#        non e' scaduto e non e' in blacklist. E' la domanda di chi, da DENTRO
#        una sessione, ne apre un'altra al suo posto (il cambio di veste, B5 di
#        brief-db-accessi-area-clienti §5.5.8): l'access di una sessione chiusa
#        (logout, cambio di veste gia' fatto) vale fino alla sua scadenza, e
#        senza questa domanda potrebbe aprire una sessione nuova, cioe' un
#        refresh lungo da un access breve.
#        Risponde con la FINE della sessione (la scadenza dei suoi refresh, che
#        la rotazione non sposta: `RefreshDiSessione`), o None se e' chiusa.
# ⛔ Va chiamata dentro `lucchetto_sessioni`, nella transazione che poi chiude
#    la sessione: due richieste concorrenti sulla stessa sessione si mettono in
#    fila, e la seconda la trova gia' chiusa.
def sessione_aperta(user_id: int, sid: str) -> datetime | None:
    if not sid:
        return None
    vivi = list(
        OutstandingToken.objects
        .filter(user_id=user_id, expires_at__gt=timezone.now())
        .values_list("id", "token", "expires_at")
    )
    if not vivi:
        return None
    bloccati = set(
        BlacklistedToken.objects.filter(token_id__in=[i for i, _, _ in vivi]).values_list(
            "token_id", flat=True
        )
    )
    for token_id, token, fine in vivi:
        if token_id in bloccati:
            continue
        try:
            payload = jwt.decode(token, options={"verify_exp": False, "verify_signature": False})
        except jwt.PyJWTError:
            continue
        if str(payload.get(JWT_CLAIM_SID, "") or "") == sid:
            return fine
    return None


# Scopo: Il refresh `jti` e' gia' stato ruotato, e la sua sessione e' ancora
#        aperta? Allora lo stesso refresh e' in due mani, e una delle due non e'
#        il titolare: chi chiama chiude la sessione (D-VS-2, Tid, 2026-12-25).
# ⚠️ Entro `TOLLERANZA_RIUSO_REFRESH` dalla rotazione la risposta e' no: il
#    refresh viene comunque rifiutato (e' in blacklist), la sessione resta.
# ⚠️ Un refresh in blacklist perche' la sessione e' stata CHIUSA (logout,
#    revoca) non e' un riuso: la sessione non e' aperta.
# ⛔ Va chiamata dentro `lucchetto_sessioni`.
def refresh_riusato(user_id: int, sid: str, jti: str) -> bool:
    ruotato_at = (
        BlacklistedToken.objects.filter(token__jti=jti, token__user_id=user_id)
        .values_list("blacklisted_at", flat=True)
        .first()
    )
    if ruotato_at is None or timezone.now() - ruotato_at <= TOLLERANZA_RIUSO_REFRESH:
        return False
    return sessione_aperta(user_id, sid) is not None


# Scopo: Chiude UNA sessione dell'utente: i refresh del `sid` in blacklist
#        (`blocca_token_sessioni`) e la riga LOGOUT col `sid` e il `dettaglio`
#        (il motivo, quando non e' il logout). `request` e' quella della view,
#        DRF o Django: la riga di audit ne prende provenienza e user agent.
#        ⭐ Regola del 2 (ok Tid, 2026-11-28): era scritta uguale in tre punti,
#        il logout, il freno della password in sessione e il cambio di veste.
#        ⚠️ Un `sid` vuoto non e' una sessione: niente revoca e niente riga.
#        Il filtro `s == ""` chiuderebbe invece ogni token senza `sid`.
#        ⛔ Non e' la revoca dal pannello delle sessioni: quella scrive REVOCA,
#        e chiede quanti token aveva la sessione per rispondere 404.
def chiudi_sessione(
    user_id: int,
    sid: str,
    *,
    request: Any,
    dettaglio: dict[str, Any] | None = None,
) -> None:
    if not sid:
        return
    blocca_token_sessioni(user_id, lambda s: s == sid)
    session_audit_service.record_logout(
        user_id=user_id,
        request=richiesta_django(request),
        jti=sid,
        dettaglio=dettaglio,
    )
