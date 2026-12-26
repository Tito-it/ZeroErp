# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: I canali di incasso — da dove i soldi arrivano.
# Note: 🔴 Non e' un pannello di configurazione qualunque. Il **conto** che un
#       canale porta e' il punto da cui il database ricava DI CHI SONO i soldi
#       arrivati prima della fattura: con due partite IVA attive, un canale
#       agganciato al conto sbagliato non da' errore — sposta il denaro nel
#       perimetro di un altro emittente, e non se ne accorge nessuno.
#
#       ⭐ Per questo l'elenco dei conti da scegliere e' FILTRATO (BE-8): solo
#       quelli con `uso = 'INCASSO'` del soggetto. Il database rifiuta gli altri
#       con un errore parlante, ma un elenco che li propone fa sbagliare — e chi
#       sbaglia se ne accorge dopo aver compilato tutto il resto.
#
#       ⭐ 2026-12-16 — le scritture dal VERBO (R-G5-2 di
#       brief-db-revisione-pagamenti): `pagamenti.fn_crea_ente_incasso` e
#       `fn_modifica_ente_incasso`. Le chiavi AMMESSE le dice il DB
#       (`fn_enti_incasso_colonne_ammesse`), qui resta il TRASPORTO (tipo e
#       obbligo di ogni chiave). Le regole sono del DB e non si riscrivono:
#       l'azienda viene dal conto, la filiale e' quella del conto, il centro
#       non e' mai interno, conto/centro/tipo/prestatore sono fermi dalla prima
#       distinta, un canale usato non si spegne ma si RITIRA (`obsoleto_dal`;
#       `null` lo rimette in uso).
# ------------------------------------------------------------

from typing import Any

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.services.error_manager import ErrorManager
from apps.core.services.list_helpers import validate_order_params, pagina_con_totale, collezione_completa
from apps.core.services.payload_helpers import (
    Lettura,
    PayloadValidator,
    chiavi_lettura,
    make_db_errors_translator,
)
from apps.pagamenti.db.pagamenti_repository import (
    ENTI_INCASSO_SORT_COLUMNS,
    PagamentiRepository,
)
from apps.pagamenti.services._helpers import E_VALIDAZIONE

_FN = "pagamenti.enti_incasso_service"

# ✅ Il codice di dominio del 404 dei canali, a catalogo dal 2026-08-27 (lotto 9,
# classe `NON_TROVATO`). Fino ad allora qui c'era il codice di validazione come
# **ripiego dichiarato**: la classe era `DATO_ERRATO` (400) dove il vero e'
# `NON_TROVATO` (404), quindi lo stato HTTP era meno preciso del vero.
# ⚠️ Non si e' inventato un codice: uno non registrato non fallisce — `resolve()`
# lo manda su `E_GENERICO` e un 404 sarebbe diventato un **500**. E un
# NON_TROVATO generico nel progetto non esiste: ogni dominio ha il suo.
E_ENTE_NON_TROVATO = "E_ENTE_INCASSO_NON_TROVATO"

_PAYLOAD = PayloadValidator(validation_code=E_VALIDAZIONE, function_name=_FN)

_db_errors = make_db_errors_translator(
    fn_prefix=_FN,
    fallback_code=E_VALIDAZIONE,
    fallback_message="Violazione di vincolo su un canale di incasso.",
    unique_constraints={
        "uq_enti_incasso_emittente_codice": (
            E_VALIDAZIONE, "Codice canale gia' usato in questa azienda.", "codice",
        ),
    },
)

# ⭐ I quattro tipi di canale, a vocabolario chiuso (`CHECK` a database).
TIPI: tuple[str, ...] = ("BANCA", "POSTE", "PSP", "ALTRO")


# ══════════════════════════════════════════════════════════════════
#  Lettura
# ══════════════════════════════════════════════════════════════════

# Scopo: L'elenco dei canali di incasso.
def list_enti_incasso(
    *,
    tipo: str | None = None,
    centro_riscossione_id: int | None = None,
    attivo: bool | None = None,
    ritirato: bool | None = None,
    order_by: str | None = None,
    order_dir: str | None = None,
    limit: int = DEFAULT_LIMIT,
    offset: int = 0,
) -> dict[str, Any]:
    _valida_tipo(tipo, obbligatorio=False)
    order_by, order_dir = validate_order_params(
        order_by or "codice",
        order_dir or "asc",
        allowed_columns=frozenset(ENTI_INCASSO_SORT_COLUMNS),
        error_code=E_VALIDAZIONE,
        function_name=f"{_FN}.list_enti_incasso",
    )

    repository = PagamentiRepository()
    results, total = repository.list_enti_incasso(
        tipo=tipo,
        centro_riscossione_id=centro_riscossione_id,
        attivo=attivo,
        ritirato=ritirato,
        order_by=order_by,
        order_dir=order_dir,
        limit=limit,
        offset=offset,
    )
    return pagina_con_totale(results, total)


# Scopo: Legge il canale o solleva il 404 di dominio.
def _ente_o_404(repository: PagamentiRepository, ente_id: int) -> dict[str, Any]:
    ente = repository.get_ente_incasso(ente_id)
    ErrorManager.require(
        ente is not None,
        code=E_ENTE_NON_TROVATO,
        message="Canale di incasso non trovato.",
        detail=f"ente_incasso_id={ente_id}",
        function_name=_FN,
    )
    assert ente is not None
    return ente


# Scopo: Il dettaglio di un canale: la riga, piu' `identita_ferma` (conto,
#        centro, tipo e prestatore non si cambiano piu') e `can_ritira` col suo
#        motivo, alla data operativa.
def get_ente_incasso(ente_id: int) -> dict[str, Any]:
    repository = PagamentiRepository()
    return {"ente_incasso": _ente_o_404(repository, ente_id)}


# Scopo: I conti che si possono agganciare a un canale di quel soggetto.
# 🔴 **Filtrato su `uso = 'INCASSO'`** (BE-8), e non e' comodita': l'unicita'
#    «un conto INCASSO -> un solo soggetto» vive SOLO sulle righe con
#    quell'uso. Un canale appeso al conto dei pagamenti starebbe fuori da quella
#    garanzia, e «un conto -> un solo emittente» tornerebbe a essere
#    un'assunzione senza che nessun errore lo dica.
# ⚠️ Se l'elenco torna vuoto NON e' un errore: significa che quel soggetto non
#    ha ancora un conto di incasso censito **a livello di ruolo**. E' la
#    condizione voluta da D5 — si fallisce alla configurazione — e la schermata
#    deve dirlo, perche' un menu vuoto senza spiegazione sembra un guasto.
def list_conti_incasso(soggetto_ruolo_id: int) -> dict[str, Any]:
    repository = PagamentiRepository()
    # 🔴 Il PERIMETRO lo tiene il repository, accanto all'SQL (E-4, 28/08):
    #    la row security di `soggetti_ruoli_conti_bancari` (accesa dal
    #    2026-12-26) segue il solo ruolo CLIENTE, e i conti delle nostre aziende
    #    si vedono da tutte — e un controllo scritto qui lo salterebbe il
    #    secondo chiamante. ⛔ Non si duplica.
    conti = repository.list_conti_incasso(soggetto_ruolo_id)
    return {
        **collezione_completa(conti),
        # ⭐ Il motivo del vuoto viaggia con la risposta: senza, la schermata
        #    dovrebbe indovinarlo — e indovinerebbe «nessun conto», che e' vero
        #    ma non dice che cosa fare.
        "nessun_conto_di_incasso": not conti,
    }


# ══════════════════════════════════════════════════════════════════
#  Scrittura
# ══════════════════════════════════════════════════════════════════

# Scopo: Valida il tipo contro il vocabolario chiuso.
def _valida_tipo(tipo: str | None, *, obbligatorio: bool) -> str | None:
    if tipo is None:
        ErrorManager.require(
            not obbligatorio,
            code=E_VALIDAZIONE,
            message="Il tipo di canale e' obbligatorio.",
            context={"field": "tipo"},
            function_name=_FN,
        )
        return None
    valore = tipo.upper()
    ErrorManager.require(
        valore in TIPI,
        code=E_VALIDAZIONE,
        message="Tipo di canale non riconosciuto.",
        detail=f"Ammessi: {', '.join(TIPI)}.",
        context={"field": "tipo", "tipo": valore},
        function_name=_FN,
    )
    return valore


# Scopo: Il lettore di `tipo` nella forma di `campi_per_presenza`.
def _leggi_tipo(payload: dict[str, Any], chiave: str) -> str | None:
    return _valida_tipo(_PAYLOAD.require_string(payload, chiave), obbligatorio=True)


# Il trasporto delle chiavi, per gesto. I testi non hanno un tetto: le colonne
# sono `text`.
# ⛔ `codice_interno` non c'e': e' la chiave stabile con cui il resto del
#    sistema nomina il canale. ⛔ `attivo` e `obsoleto_dal` non si scelgono alla
#    nascita: un canale nasce in uso.
_NASCITA: Lettura = {
    "testi": {
        "codice": (False, None),
        "descrizione": (False, None),
        "formato_flusso": (True, None),
    },
    # ⭐ Il conto e il centro sono obbligatori su TUTTI i tipi: il conto dice di
    #    chi e' il denaro, il centro dove va a finire. Il prestatore c'e' solo
    #    su `PSP` (`E_ENTE_INCASSO_RUOLO_SOLO_PSP`, dal DB).
    "interi": {
        "soggetto_ruolo_conto_bancario_id": False,
        "centro_riscossione_id": False,
        "soggetto_ruolo_id": True,
    },
    "altri": {
        "tipo": _leggi_tipo,
        "regole_match": _PAYLOAD.optional_meta,
        "meta": _PAYLOAD.optional_meta,
    },
}
_MODIFICA: Lettura = {
    **_NASCITA,
    "flag": frozenset({"attivo"}),
    "altri": {**_NASCITA["altri"], "obsoleto_dal": _PAYLOAD.optional_date},
}
# I contratti di scrittura, con un nome: sono le chiavi che il backend sa
# LEGGERE; quelle AMMESSE le dice il DB, e un test sul DB vero le confronta.
CREATE_KEYS_ENTE_INCASSO: frozenset[str] = chiavi_lettura(_NASCITA)
UPDATE_KEYS_ENTE_INCASSO: frozenset[str] = chiavi_lettura(_MODIFICA)

_OBBLIGATORI = (
    "codice", "descrizione", "tipo",
    "soggetto_ruolo_conto_bancario_id", "centro_riscossione_id",
)


# Scopo: Crea un canale di incasso.
def crea_ente_incasso(payload: dict[str, Any]) -> dict[str, Any]:
    repository = PagamentiRepository()
    campi = _PAYLOAD.campi_del_gesto(
        payload,
        ammesse=repository.colonne_ammesse_ente_incasso("crea"),
        lettura=_NASCITA,
        obbligatori=_OBBLIGATORI,
        function_name=f"{_FN}.crea_ente_incasso",
    )
    with _db_errors("crea_ente_incasso"):
        ente_id = repository.create_ente_incasso(campi)
    return {"ente_incasso": _ente_o_404(repository, ente_id)}


# Scopo: Aggiorna un canale di incasso per delta: le chiavi presenti.
# ⛔ Un PATCH senza campi e' un 400, non un 200 che non scrive (Tid,
#    2026-10-20, brief-be-verifica-documentazione-api §A2): lo dice il BB.
def aggiorna_ente_incasso(ente_id: int, payload: dict[str, Any]) -> dict[str, Any]:
    repository = PagamentiRepository()
    _ente_o_404(repository, ente_id)
    campi = _PAYLOAD.campi_del_gesto(
        payload,
        ammesse=repository.colonne_ammesse_ente_incasso("modifica"),
        lettura=_MODIFICA,
        function_name=f"{_FN}.aggiorna_ente_incasso",
    )
    with _db_errors("aggiorna_ente_incasso"):
        repository.update_ente_incasso(ente_id, campi)
    return {"ente_incasso": _ente_o_404(repository, ente_id)}
