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

from collections.abc import Callable
from typing import Any

import jwt
from django.utils import timezone
from rest_framework_simplejwt.token_blacklist.models import (
    BlacklistedToken,
    OutstandingToken,
)

from apps.core.services import session_audit_service
from apps.core.services.auth_constants import JWT_CLAIM_IDENTITA_ID, JWT_CLAIM_SID
from apps.core.services.request_context import richiesta_django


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
# ⛔ Va chiamata DENTRO la transazione che poi chiude la sessione: i refresh
#    dell'utente si leggono `FOR UPDATE`, cosi' due richieste concorrenti sulla
#    stessa sessione si mettono in fila e la seconda la trova gia' chiusa. Per
#    questo i bloccati si leggono DOPO il lock, in una query loro: una
#    sottoquery nella stessa SELECT guarderebbe la fotografia di prima
#    dell'attesa.
def sessione_aperta(user_id: int, sid: str) -> bool:
    if not sid:
        return False
    vivi = list(
        OutstandingToken.objects.select_for_update()
        .filter(user_id=user_id, expires_at__gt=timezone.now())
        .values_list("id", "token")
    )
    if not vivi:
        return False
    bloccati = set(
        BlacklistedToken.objects.filter(token_id__in=[i for i, _ in vivi]).values_list(
            "token_id", flat=True
        )
    )
    for token_id, token in vivi:
        if token_id in bloccati:
            continue
        try:
            payload = jwt.decode(token, options={"verify_exp": False, "verify_signature": False})
        except jwt.PyJWTError:
            continue
        if str(payload.get(JWT_CLAIM_SID, "") or "") == sid:
            return True
    return False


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
