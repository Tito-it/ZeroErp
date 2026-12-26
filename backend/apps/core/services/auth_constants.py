# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Costanti del sistema multi-face auth (ruolo applicativo, tipo profilo
#        accesso). Fonte unica per Python. Gli equivalenti DB sono ENUM
#        `config.ruolo_applicativo` e `config.tipo_profilo_accesso`.
# ------------------------------------------------------------

from __future__ import annotations


# ── Ruolo applicativo (categoria di utente) ────────────────

# Scopo: Ogni auth_user e' un'identita in un contesto specifico.
# OPERATORE = dipendente interno (unico caso pre-multi-face).
# CLIENTE = il cliente, per AZIENDA: la veste porta l'azienda
#   (`identita_digitali.emittente_soggetto_ruolo_id`) e vede i conti del suo
#   cliente con quell'azienda, da qualunque canale (D-VA-1, D-VC-1 di
#   brief-db-accessi-area-clienti, 2026-12-03).
# FORNITORE_PORTALE = fornitore che accede al portale (senza azienda, D-VC-2).
# API_CLIENT = chiamate programmatiche da sistema terzo.
# ⛔ Tipi RITIRATI, che restano nell'enum come voci STORICHE
#    (`storico.identita_digitali`) e che la tabella viva rifiuta con
#    `E_RUOLO_APPLICATIVO_RITIRATO`: DISABILITATO (2026-10-02, R-DB-1: una
#    veste spenta e' `attivo = false` col suo tipo), CLIENTE_PORTALE e
#    SHOP_CUSTOMER (2026-12-03, confluiti in CLIENTE). Qui non hanno una
#    costante: nessuno li deve scrivere.

RUOLO_APPLICATIVO_OPERATORE = "OPERATORE"
RUOLO_APPLICATIVO_CLIENTE = "CLIENTE"
RUOLO_APPLICATIVO_FORNITORE_PORTALE = "FORNITORE_PORTALE"
RUOLO_APPLICATIVO_API_CLIENT = "API_CLIENT"

RUOLO_APPLICATIVO: tuple[str, ...] = (
    RUOLO_APPLICATIVO_OPERATORE,
    RUOLO_APPLICATIVO_CLIENTE,
    RUOLO_APPLICATIVO_FORNITORE_PORTALE,
    RUOLO_APPLICATIVO_API_CLIENT,
)

# ── Categoria di una credenziale (il tab dell'area «Accessi») ──

# Scopo: Il vocabolario di `script.fn_categoria_accesso(auth_user_id)`, la
# classificazione che rende i tre tab una PARTIZIONE (brief-db-be-fe-area-accessi,
# R-DB-A1): ogni credenziale ne ha una sola. La regola sta nel DB; qui ci sono
# solo i tre valori che il backend confronta.
# OPERATORE = almeno una veste OPERATORE di una persona (anche spenta).
# SISTEMA = almeno una veste di una macchina (`tecnica` o API_CLIENT).
# ALTRO = tutte le altre persone, comprese le credenziali senza alcuna veste.
CATEGORIA_ACCESSO_OPERATORE = "OPERATORE"
CATEGORIA_ACCESSO_SISTEMA = "SISTEMA"
CATEGORIA_ACCESSO_ALTRO = "ALTRO"

CATEGORIA_ACCESSO: tuple[str, ...] = (
    CATEGORIA_ACCESSO_OPERATORE,
    CATEGORIA_ACCESSO_SISTEMA,
    CATEGORIA_ACCESSO_ALTRO,
)

# ⛔ I TRE ATTORI D'AUDIT DEL CANALE DI SISTEMA SONO STATI RITIRATI (2026-09-05,
# R-2): `AUDIT_ACTOR_BATCH_FATTURAZIONE`, `AUDIT_ACTOR_WORKER_STAMPA`,
# `AUDIT_ACTOR_WORKER_CODA_LAVORI`. Erano nomi generici scritti in
# `app.jwt_user` dal gateway `BYPASSRLS` per rendere riconoscibili nel giornale
# le righe di un processo che non aveva un'identita' propria.
# ⭐ Adesso ce l'ha: i processi scrivono con l'USERNAME del proprio utente
# tecnico (`run_fatturazione_batch@ACME`), che dice anche PER QUALE AZIENDA —
# cosa che un attore unico non poteva dire. Tenerli sarebbe stato lasciare in
# giro tre costanti che nessuno chiama e che al primo processo nuovo sembrano
# la strada da seguire.

# Scopo: Ruoli che accedono ai namespace portale (`/api/portale/*`).
RUOLI_PORTALE: frozenset[str] = frozenset({
    RUOLO_APPLICATIVO_CLIENTE,
    RUOLO_APPLICATIVO_FORNITORE_PORTALE,
})

# Scopo: Ruoli che accedono al namespace shop (`/api/shop/*`) da autenticati.
# ⏸️ Vuoto dal 2026-12-04: la veste SHOP_CUSTOMER e' ritirata (confluita in
#    CLIENTE) e che cosa diventa la porta del negozio (`/shop/token/`,
#    `ShopAPIView`) e' una decisione aperta di Tid (D2 del ritorno BE di
#    brief-db-accessi-area-clienti §5.10.5). Fino ad allora il negozio
#    autenticato non apre a nessuna veste; l'anonimo resta com'e'.
RUOLI_SHOP: frozenset[str] = frozenset()

# Scopo: I tipi di veste che ogni PORTA DI LOGIN fa entrare (il segmento del
#        path: `/api/v1/<porta>/token/…`), in un posto solo. Dicono DA QUALE
#        porta entra un tipo (il refresh, il cambio di veste in sessione:
#        `porta_di_login`) e, per l'admin, quali vesti elenca il login.
#        ⚠️ Per il portale NON dicono quali vesti si offrono: quelle le decide
#        il DB dall'indirizzo della richiesta (`script.fn_vesti_della_porta`:
#        le vesti CLIENTE dell'azienda della porta, e il fornitore), via
#        `AuthRepository.list_vesti_della_porta`. Il backend non le filtra da
#        se' (punto 4 del §5.10.5 di brief-db-accessi-area-clienti).
#        ⏸️ La porta shop non fa entrare nessuno (vedi `RUOLI_SHOP`, D2).
#        L'ordine e' quello delle tuple scritte qui; non decide niente.
PORTA_LOGIN_ADMIN = "admin"
PORTA_LOGIN_PORTALE = "portale"
PORTA_LOGIN_SHOP = "shop"

RUOLI_DELLA_PORTA: dict[str, tuple[str, ...]] = {
    PORTA_LOGIN_ADMIN: (RUOLO_APPLICATIVO_OPERATORE,),
    PORTA_LOGIN_PORTALE: (RUOLO_APPLICATIVO_CLIENTE, RUOLO_APPLICATIVO_FORNITORE_PORTALE),
    PORTA_LOGIN_SHOP: (),
}


# Scopo: Le vesti di una porta. Una porta che non e' nella mappa e' un errore
#        di cablaggio (una view senza `porta`, o con un nome sbagliato), non
#        una porta senza vesti: si ferma subito.
def ruoli_della_porta(porta: str) -> tuple[str, ...]:
    try:
        return RUOLI_DELLA_PORTA[porta]
    except KeyError:
        raise RuntimeError(f"Porta di login sconosciuta: {porta!r}") from None


# Scopo: La porta di login da cui entra una veste (il contrario della mappa
#        sopra), None per un tipo che non entra da nessuna porta (oggi
#        `API_CLIENT`). Serve a chi lavora DENTRO una sessione e deve sapere
#        su quale porta sta: il cambio di veste resta sulla porta della
#        sessione.
def porta_di_login(ruolo_applicativo: str | None) -> str | None:
    for porta, ruoli in RUOLI_DELLA_PORTA.items():
        if ruolo_applicativo in ruoli:
            return porta
    return None


# ── Tipo profilo accesso (classificazione profilo) ─────────

# Scopo: `profili_accesso.tipo` discrimina come un profilo viene assegnato.
# REPARTO: ereditato da `unita_organizzativa` (operatori interni).
# PORTALE: set statico per un ruolo applicativo non-operatore.
# AD_HOC: assegnato direttamente a una singola identita (override fine).
# SUPER_ADMIN: TUTTO sulle aree accese e ogni azione non ritirata (lo risponde
#   il DB), bindato solo su identita.

TIPO_PROFILO_REPARTO = "REPARTO"
TIPO_PROFILO_PORTALE = "PORTALE"
TIPO_PROFILO_AD_HOC = "AD_HOC"
TIPO_PROFILO_SUPER_ADMIN = "SUPER_ADMIN"

TIPO_PROFILO_ACCESSO: tuple[str, ...] = (
    TIPO_PROFILO_REPARTO,
    TIPO_PROFILO_PORTALE,
    TIPO_PROFILO_AD_HOC,
    TIPO_PROFILO_SUPER_ADMIN,
)

# Scopo: Codice riservato del profilo di bypass totale (seed id 9100, §4.6.A.4).
SUPER_ADMIN_PROFILO_CODICE = "SUPER_ADMIN"


# ── Claim JWT custom (multi-face auth) ─────────────────────

# Scopo: Nomi dei claim custom che MultiVesteTokenSerializer (§8.3.2) inietta
# nel JWT dopo login. JwtAuditAuthentication (§8.3.4) li rilegge per popolare
# le GUC di sessione in un unico round-trip, senza risoluzione aggiuntiva.
# Centralizzare i nomi qui evita typo cross-file (producer/consumer).
JWT_CLAIM_IDENTITA_ID = "identita_id"
JWT_CLAIM_RUOLO_APPLICATIVO = "ruolo_applicativo"
# ⭐ `sid` — identificativo STABILE della sessione: sopravvive alla rotazione del
#    refresh (che cambia `jti` a ogni giro) ed e' quindi l'unica cosa con cui si
#    puo' dire «questa sessione» invece di «questo token». Lo mette
#    `SidTokenObtainPairSerializer` al login e SimpleJWT lo copia sull'access.
#    Con gli altri due e' un claim OBBLIGATORIO del JWT interno
#    (`api_multi_veste_token.md`): senza, la revoca delle altre sessioni non sa
#    quale risparmiare e il diario non sa a quale riga attribuire logout e
#    refresh — verificato in autenticazione, non nelle singole view.
JWT_CLAIM_SID = "sid"

# Scopo: Emittente fiscale ATTIVO della sessione (impersonazione di scope,
# brief-db-impersonazione-scope-emittente). Porta la PK reale
# `anagrafiche.emittenti_fiscali.id`; alimenta la GUC `app.current_emittente_id`
# da cui il DB restringe liste, RLS e write-guard.
#
# **Claim assente = modalità «Tutti gli emittenti»**, cioè il comportamento
# storico (nessuna restrizione). Non esiste un valore sentinella per «tutti»:
# l'assenza È la modalità globale, e questo tiene vero il contratto del §3 del
# brief — «GUC assente = comportamento identico a oggi» — senza casi speciali.
#
# Per l'OPERATORE il claim vale il suo emittente di whitelist: l'intersezione a
# DB dà lo stesso insieme di prima (misurato), ma rende vera per tutti la frase
# «si lavora sempre dentro un emittente». Per gli altri ruoli applicativi
# (portale, shop) il claim non viene emesso: non hanno emittente.
JWT_CLAIM_EMITTENTE_ATTIVO_ID = "emittente_attivo_id"


# ── Email di sistema delle credenziali ─────────────────────

# Scopo: Il nome del PRODOTTO, con cui firmano le email di sistema che non
# nascono da un'azienda (l'operatore, il fornitore del portale). ⛔ Non si passa
# a mano alla variabile `azienda` dei template: la sede e'
# `invito_veste.nome_azienda_nelle_email`, che mette il nome dell'azienda della
# porta quando c'e' (Q-A-EMAIL-1, Tid 2026-12-11) e ripiega qui.
NOME_SISTEMA_EMAIL = "ZeroErp"
