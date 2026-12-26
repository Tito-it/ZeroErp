# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le SFIDE del login a piu' passi: firmate e brevi, al posto del JWT,
#        quando la password non basta ad aprire la sessione. Due specie:
#          - CODICE (brief sicurezza §3.4-bis, T-2): dopo la password giusta,
#            a chi ha il secondo fattore attivo. Il passo dopo la presenta
#            col codice;
#          - SCELTA (B5 di brief-db-accessi-area-clienti §5.5.8, D-BE4-1):
#            ad autenticazione finita, a chi ha piu' vesti utilizzabili sulla
#            stessa porta. Il passo dopo la presenta con la veste scelta.
#        Portano la credenziale, la porta e la provenienza: una sfida portata
#        altrove non vale, e nemmeno una sfida emessa per una password che nel
#        frattempo e' cambiata (`credenziale_della_sfida`). La specie sta nel SALE: una sfida del codice non
#        apre la scelta, e una della scelta non vale come codice.
# Note: ⚠️ La sfida del codice non e' monouso da sola: la rende tale
#       l'anti-replay sul passo del codice (`fn_totp_registra_uso`) e il
#       consumo del codice di recupero. Una sfida ripresentata con un codice
#       sbagliato conta come tentativo fallito della credenziale (D-T2).
#       ⚠️ La sfida della scelta NON e' monouso, per decisione (D-B5-1, Tid
#       2026-11-28): la riceve solo chi ha finito l'autenticazione, e' legata
#       a porta e provenienza e dura 5 minuti, quindi vale quanto l'access che
#       sta per ricevere. Ripresentata apre un'altra sessione.
#       Firmate con la SECRET_KEY (`django.core.signing`) e un sale per specie:
#       ruotare la SECRET_KEY invalida solo le sfide aperte, cioe' cinque
#       minuti di login a meta'.
# ------------------------------------------------------------

from __future__ import annotations

from dataclasses import dataclass

from django.contrib.auth.models import User
from django.core import signing
from django.utils.crypto import constant_time_compare

from apps.core.services.service_errors import ServiceError

# Quanto vale una sfida: il tempo di aprire l'app e copiare un codice, o di
# scegliere per chi entrare.
DURATA_SFIDA_SECONDI = 300

# Le due specie. Il sale del CODICE e' quello di sempre: cambiarlo avrebbe
# invalidato le sfide aperte al rilascio, senza guadagnare niente.
SPECIE_CODICE = "codice"
SPECIE_SCELTA = "scelta"
_SALE_PER_SPECIE: dict[str, str] = {
    SPECIE_CODICE: "zeroerp.login.sfida-secondo-fattore",
    SPECIE_SCELTA: "zeroerp.login.sfida-scelta-veste",
}

E_TOTP_SFIDA_NON_VALIDA = "E_TOTP_SFIDA_NON_VALIDA"


# Scopo: Cio' che un passo ha gia' stabilito e il passo dopo eredita.
#        `identita_id`: la veste gia' risolta. Nella sfida del codice e'
#        assente (None) quando la persona ha piu' vesti sulla porta: la
#        sceglie DOPO il codice, perche' l'elenco dei soggetti non si mostra a
#        chi ha solo la password (D-BE4-1). Nella sfida della scelta e' sempre
#        None: e' la scelta.
#        `impronta`: la password con cui la sfida e' nata (`impronta_password`).
#        `secondo_fattore`: con quale prova si e' chiuso il codice (`TOTP`,
#        `CODICE_RECUPERO`), nella sfida della scelta; finisce nella riga
#        LOGIN della sessione che la scelta apre.
@dataclass(frozen=True)
class Sfida:
    auth_user_id: int
    identita_id: int | None
    porta: str
    provenienza: str
    impronta: str
    secondo_fattore: str | None = None


# Scopo: L'impronta della password della credenziale, da mettere nella sfida:
#        l'HMAC che Django usa per le sue sessioni, mai l'hash della password.
# ⚠️ La password si rilegge: `authenticate` puo' averne appena riscritto l'hash
#    (algoritmo aggiornato), e l'oggetto letto prima del login ha quello di prima.
def impronta_password(user: User) -> str:
    user.refresh_from_db(fields=["password"])
    return user.get_session_auth_hash()


# Scopo: La password della credenziale e' ancora quella di `impronta`? La
#        chiedono i passi del login e il cambio password, che verificano la
#        password in un momento e agiscono in un altro (B-3, B-29).
def password_invariata(user: User, impronta: str) -> bool:
    return constant_time_compare(impronta_password(user), impronta)


def _sale(specie: str) -> str:
    try:
        return _SALE_PER_SPECIE[specie]
    except KeyError:
        raise RuntimeError(f"Specie di sfida sconosciuta: {specie!r}") from None


# Scopo: La sfida firmata da consegnare al client al posto del JWT.
#        `specie` e' obbligatoria: chi emette dice quale porta apre.
def emetti_sfida(sfida: Sfida, *, specie: str) -> str:
    return signing.dumps(
        {
            "u": sfida.auth_user_id,
            "i": sfida.identita_id,
            "p": sfida.porta,
            "o": sfida.provenienza,
            "h": sfida.impronta,
            "s": sfida.secondo_fattore,
        },
        salt=_sale(specie),
        compress=True,
    )


def _intero_o_none(valore: object) -> int | None:
    if valore is None:
        return None
    if isinstance(valore, bool) or not isinstance(valore, (int, str)):
        raise TypeError("non un intero")
    return int(valore)


# Scopo: Il rifiuto di una sfida: 401 E_TOTP_SFIDA_NON_VALIDA, con una frase
#        sola, qualunque sia il motivo (resta nel `detail`). Vale per la sfida
#        illeggibile (`leggi_sfida`) e per quella superata da uno stato cambiato
#        fra due passi (credenziale disattivata, veste spenta o fuori date,
#        device disabilitato, veste scelta non fra quelle della porta): il
#        rimedio e' lo stesso, ripartire dalla password, dove il login decide di
#        nuovo.
#        ⭐ Regola del 2 (ok Tid, 2026-11-28): era scritta uguale tre volte,
#        in `leggi_sfida`, nel secondo passo e nel passo della scelta.
def sfida_superata(motivo: str) -> ServiceError:
    return ServiceError(
        code=E_TOTP_SFIDA_NON_VALIDA,
        message="La verifica e' scaduta: accedere di nuovo con la password.",
        detail=motivo,
    )


# Scopo: Legge una sfida presentata al passo dopo e la rifiuta se e'
#        scaduta, manomessa, di un'altra specie, di un'altra porta o di
#        un'altra provenienza.
#        ⛔ Una sola risposta per tutti i casi, 401 E_TOTP_SFIDA_NON_VALIDA:
#        a chi prova non si dice quale controllo e' fallito. Il motivo resta
#        nel `detail` del log, non nella frase. Una sfida dell'altra specie ha
#        la firma che non torna (il sale e' diverso): e' «firma non valida».
def leggi_sfida(token: object, *, porta: str, provenienza: str, specie: str) -> Sfida:
    sale = _sale(specie)
    if not isinstance(token, str) or not token:
        raise sfida_superata("sfida assente")
    try:
        dati = signing.loads(token, salt=sale, max_age=DURATA_SFIDA_SECONDI)
    except signing.SignatureExpired:
        raise sfida_superata("sfida scaduta") from None
    except signing.BadSignature:
        raise sfida_superata("sfida con firma non valida") from None
    try:
        sfida = Sfida(
            auth_user_id=int(dati["u"]),
            identita_id=_intero_o_none(dati.get("i")),
            porta=str(dati["p"]),
            provenienza=str(dati["o"]),
            impronta=str(dati["h"]),
            secondo_fattore=None if dati.get("s") is None else str(dati["s"]),
        )
    except (KeyError, TypeError, ValueError):
        raise sfida_superata("sfida di forma non valida") from None
    if sfida.porta != porta:
        raise sfida_superata("sfida di un'altra porta")
    if sfida.provenienza != provenienza:
        raise sfida_superata("sfida di un'altra provenienza")
    return sfida


# Scopo: La credenziale di una sfida, al passo dopo: attiva, e con la password
#        con cui la sfida e' nata. Una password cambiata fra i due passi
#        (reset, blocco dopo un furto) chiude anche i login a meta': chi aveva
#        quella vecchia non finisce di entrare (B-3 di
#        brief-be-fe-db-verifica-sicurezza-2026-12).
def credenziale_della_sfida(sfida: Sfida) -> User:
    user = User.objects.filter(id=sfida.auth_user_id, is_active=True).first()
    if user is None:
        raise sfida_superata("credenziale assente o disattivata")
    if not password_invariata(user, sfida.impronta):
        raise sfida_superata("password cambiata dopo la sfida")
    return user
