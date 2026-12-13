# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: LE TRE FAMIGLIE DEL DOCUMENTO INTERNO di magazzino — inventario,
#        rettifica e trasferimento — come UNA configurazione letta da
#        repository, service e view. Q-1 del piano (decisa da Tid il
#        2026-09-18): una implementazione parametrica, non tre copie.
# Note: ⭐ Il database le ha gia' fatte una famiglia: un guard di transizione
#       parametrico per la strada (`trgfn_documento_interno_guard_stato_strada`)
#       e uno per la matrice (`trgfn_documento_interno_guard_transizione`), TG_ARGV, un
#       guard di righe parametrico, due `fn_posta_*` con la stessa forma, la
#       stessa matrice `DRAFT → CONFIRM | CANCEL`, `CONFIRM → POSTED | DRAFT`
#       (si annulla solo una bozza dal 2026-12-12, Q27 di
#       brief-db-revisione-magazzino; la matrice la tiene il DB in
#       `magazzino.fn_documento_interno_transizioni`). Le differenze sono
#       TRE, tutte di dato: la riga porta `qta_contata >= 0` (inventario) o
#       `qta_delta <> 0` + `motivo` (rettifica); l'inventario ha il PIANO; la
#       sorgente si chiama `INVENTARIO` / `RETTIFICA`. Sono i campi di
#       questo dataclass, e null'altro.
#
#       ⛔ Vive in `db/` e non in `services/`: i nomi di tabella e di colonna
#       sono un fatto di ACCESSO AI DATI (stampo `vendite.db.note_repositories`),
#       e un service non puo' importare da `api/` ne' un repository da
#       `services/` senza invertire gli anelli.
#
#       ⭐ 2026-11-23 (R-2 di brief-db-magazzino-tutte-le-scritture-dal-verbo):
#       le SCRITTURE passano dai verbi del DB, che leggono tabelle e colonne
#       dal registro `magazzino.fn_documento_interno_famiglia`. Qui resta cio'
#       che il DB non sa (segmento di URL, chiavi dei messaggi, codici di
#       lista), cio' che serve alle LETTURE (tabelle e colonne delle SELECT),
#       e il ponte verso il DB: `famiglia_db` e i due verbi di nascita, che
#       sono per famiglia (D-M10). ⛔ Le liste delle colonne scrivibili non
#       stanno qui: le dice `fn_documento_interno_colonne_ammesse`.
#
#       ⭐ 2026-12-12 (giro 5 di brief-db-revisione-magazzino, §16.6): il
#       trasferimento ha DUE magazzini in testata (partenza e arrivo) e DUE
#       scaffali per riga. Non e' un `if`: e' la forma dichiarata qui, coi
#       LATI (`magazzini`, `ubicazioni`). Il primo lato e' quello della
#       partenza ed e' il PERIMETRO (lo scope sull'emittente, la tendina dei
#       lotti); l'i-esimo scaffale e' del magazzino dell'i-esimo lato, come
#       lo controlla `trgfn_documento_interno_righe_guard_ubicazione`. Il
#       `prefisso` e' il nome dei campi che la proiezione espone, lo stesso
#       che il seed delle liste usa (`magazzino_from_codice`,
#       `ubicazione_da_codice`).
#
#       ⚠️ Gli identificatori finiscono INTERPOLATI nell'SQL del repository:
#       passano tutti dalla regex di `__post_init__` (stampo
#       `PartitionedNoteRepository`), cosi' un refuso da refactor si ferma
#       all'import e non a runtime, in una query.
# ------------------------------------------------------------

from __future__ import annotations

import re
from dataclasses import dataclass

from apps.config.sorgenti import SORGENTE_INVENTARIO, SORGENTE_RETTIFICA, SORGENTE_TRASFERIMENTO

_IDENT = re.compile(r"^[a-z_][a-z0-9_]*(\.[a-z_][a-z0-9_]*)?$")
# Il codice della famiglia nel registro del DB: viaggia come VALORE (non e'
# interpolato), ma un refuso darebbe `E_PERMESSO_NEGATO` a ogni scrittura —
# il registro e' fail-closed — e si ferma qui, all'import.
_FAMIGLIA_DB = re.compile(r"^[A-Z][A-Z_]*$")


# Scopo: UN LATO del documento: la colonna fisica che lo porta e il prefisso
#        dei campi con cui la proiezione lo espone. In testata e' un
#        magazzino (`magazzino_id` → `magazzino_codice`, `magazzino_id_from`
#        → `magazzino_from_codice`), in riga uno scaffale (`ubicazione_id` →
#        `ubicazione_codice`, `ubicazione_id_da` → `ubicazione_da_codice`).
@dataclass(frozen=True)
class Lato:
    colonna: str
    prefisso: str

    def __post_init__(self) -> None:
        for nome in ("colonna", "prefisso"):
            if not _IDENT.match(getattr(self, nome)) or "." in getattr(self, nome):
                raise ValueError(f"Lato.{nome}: identificatore non valido {getattr(self, nome)!r}")


# I lati delle due famiglie con UN magazzino: i nomi di sempre.
_MAGAZZINO_UNICO = (Lato("magazzino_id", "magazzino"),)
_UBICAZIONE_UNICA = (Lato("ubicazione_id", "ubicazione"),)


# Scopo: la configurazione di UNA famiglia di documento interno.
@dataclass(frozen=True)
class FamigliaDocumentoInterno:
    codice: str                    # "inventari" | "rettifiche" | "trasferimenti" — il segmento di URL
    singolare: str                 # "inventario" | "rettifica" — per messaggi e chiavi
    tabella: str                   # "magazzino.inventari"
    tabella_righe: str             # "magazzino.inventari_righe"
    fk_riga: str                   # "inventario_id" — la colonna di riga verso la testata
    col_stato: str                 # "stato_mag_inventario"
    fn_posta: str                  # "magazzino.fn_posta_inventario"
    # Il nome della famiglia nel registro del DB (`INVENTARIO`): il primo
    # argomento dei verbi comuni e della lista delle colonne ammesse.
    famiglia_db: str
    fn_aggiungi: str               # "magazzino.fn_aggiungi_inventario" — la nascita della testata
    fn_aggiungi_riga: str          # "magazzino.fn_aggiungi_riga_inventario" — la nascita della riga
    # La capability del dettaglio (R-1 del brief 2-bis): l'INVOLUCRO della
    # famiglia, non il corpo parametrico — `script.fn_available_actions_
    # documento_interno(p_famiglia, id)` vuole il nome della famiglia come
    # valore, e un valore in piu' da passare e' un valore in piu' da
    # sbagliare. L'involucro lo sa gia' (doc: «i due involucri, che sono
    # cio' che il backend chiama»).
    fn_capability: str             # "script.fn_available_actions_inventario"
    # Il tipo del DOCUMENTO in `config.sorgenti` ("INVENTARIO"): e' il
    # `sorgente_tipo_id` dei movimenti che la famiglia registra, con la chiave
    # della testata in `sorgente_id` (giro M.1 di brief-db-sorgente-documento-
    # e-riga, 2026-11-08; fino ad allora il tipo della riga, `INVENTARIO_RIGA`).
    sorgente_codice_interno: str
    lista_codice: str              # "magazzino.inventari" — `ui.lista_definizione`
    lista_righe_codice: str        # "magazzino.inventario_righe"
    col_qta: str                   # "qta_contata" | "qta_delta"
    ha_piano: bool                 # solo l'inventario ha `fn_inventario_piano`
    ha_descrizione: bool           # solo `inventari` ha la colonna `descrizione`
    con_motivo: bool               # solo la riga di rettifica porta `motivo`
    guard_riga_uniq: str | None    # UNIQUE di posizione (R-2), solo inventari
    # I magazzini della testata: il primo e' la partenza e il perimetro. Sono
    # gli argomenti del verbo di nascita, nell'ordine.
    magazzini: tuple[Lato, ...] = _MAGAZZINO_UNICO
    # Gli scaffali della riga, uno per magazzino e nello stesso ordine.
    ubicazioni: tuple[Lato, ...] = _UBICAZIONE_UNICA
    # Il costo unitario della riga: non sul trasferimento, dove l'entrata va
    # al costo dell'uscita gemella (lo decide la registrazione).
    ha_costo: bool = True

    def __post_init__(self) -> None:
        for nome in (
            "tabella", "tabella_righe", "fk_riga", "col_stato", "fn_posta", "col_qta",
            "fn_capability", "fn_aggiungi", "fn_aggiungi_riga",
        ):
            valore = getattr(self, nome)
            if not _IDENT.match(valore):
                raise ValueError(f"FamigliaDocumentoInterno.{nome}: identificatore non valido {valore!r}")
        if not _FAMIGLIA_DB.match(self.famiglia_db):
            raise ValueError(f"FamigliaDocumentoInterno.famiglia_db: codice non valido {self.famiglia_db!r}")
        if not self.magazzini or len(self.magazzini) != len(self.ubicazioni):
            raise ValueError(
                f"FamigliaDocumentoInterno {self.codice!r}: un magazzino almeno, e uno scaffale per magazzino"
            )

    # Scopo: il lato della partenza, che e' anche il perimetro del documento.
    @property
    def partenza(self) -> Lato:
        return self.magazzini[0]


INVENTARI = FamigliaDocumentoInterno(
    codice="inventari",
    singolare="inventario",
    tabella="magazzino.inventari",
    tabella_righe="magazzino.inventari_righe",
    fk_riga="inventario_id",
    col_stato="stato_mag_inventario",
    fn_posta="magazzino.fn_posta_inventario",
    famiglia_db="INVENTARIO",
    fn_aggiungi="magazzino.fn_aggiungi_inventario",
    fn_aggiungi_riga="magazzino.fn_aggiungi_riga_inventario",
    fn_capability="script.fn_available_actions_inventario",
    sorgente_codice_interno=SORGENTE_INVENTARIO,
    lista_codice="magazzino.inventari",
    lista_righe_codice="magazzino.inventario_righe",
    col_qta="qta_contata",
    ha_piano=True,
    ha_descrizione=True,
    con_motivo=False,
    guard_riga_uniq="uq_mag_inventari_righe_posizione",
)

RETTIFICHE = FamigliaDocumentoInterno(
    codice="rettifiche",
    singolare="rettifica",
    tabella="magazzino.rettifiche",
    tabella_righe="magazzino.rettifiche_righe",
    fk_riga="rettifica_id",
    col_stato="stato_mag_rettifiche",
    fn_posta="magazzino.fn_posta_rettifica",
    famiglia_db="RETTIFICA",
    fn_aggiungi="magazzino.fn_aggiungi_rettifica",
    fn_aggiungi_riga="magazzino.fn_aggiungi_riga_rettifica",
    fn_capability="script.fn_available_actions_rettifica",
    sorgente_codice_interno=SORGENTE_RETTIFICA,
    lista_codice="magazzino.rettifiche",
    lista_righe_codice="magazzino.rettifica_righe",
    col_qta="qta_delta",
    ha_piano=False,
    ha_descrizione=False,
    con_motivo=True,
    # C14: due delta dati NON sono due letture — nessun UNIQUE di posizione.
    guard_riga_uniq=None,
)

TRASFERIMENTI = FamigliaDocumentoInterno(
    codice="trasferimenti",
    singolare="trasferimento",
    tabella="magazzino.trasferimenti",
    tabella_righe="magazzino.trasferimenti_righe",
    fk_riga="trasferimento_id",
    col_stato="stato_trasferimento",
    fn_posta="magazzino.fn_posta_trasferimento",
    famiglia_db="TRASFERIMENTO",
    fn_aggiungi="magazzino.fn_aggiungi_trasferimento",
    fn_aggiungi_riga="magazzino.fn_aggiungi_riga_trasferimento",
    fn_capability="script.fn_available_actions_trasferimento",
    sorgente_codice_interno=SORGENTE_TRASFERIMENTO,
    lista_codice="magazzino.trasferimenti",
    lista_righe_codice="magazzino.trasferimento_righe",
    # La quantita' spostata, sempre positiva (`chk_mag_trasferimenti_qta_pos`):
    # il verso lo dicono partenza e arrivo.
    col_qta="qta",
    ha_piano=False,
    ha_descrizione=False,
    con_motivo=False,
    guard_riga_uniq=None,
    magazzini=(Lato("magazzino_id_from", "magazzino_from"), Lato("magazzino_id_to", "magazzino_to")),
    ubicazioni=(Lato("ubicazione_id_da", "ubicazione_da"), Lato("ubicazione_id_a", "ubicazione_a")),
    ha_costo=False,
)

# Le famiglie, per codice di URL. ⛔ Chiuso: una famiglia e' una riga qui e la
# sua config, non un `if` altrove.
FAMIGLIE: dict[str, FamigliaDocumentoInterno] = {
    INVENTARI.codice: INVENTARI,
    RETTIFICHE.codice: RETTIFICHE,
    TRASFERIMENTI.codice: TRASFERIMENTI,
}
