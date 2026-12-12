# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Le note da stampare di un documento di vendita, nella forma che i
#        modelli standard leggono (lotto D di
#        brief-db-righe-documento-posizione-descrizione-note, §7 riga 6 e
#        §13.3). Una sede per i sei context builder: preventivo, contratto,
#        offerta, ordine, DDT, fattura.
#
#        La forma:
#         - `note_documento` = `{intestazione, sezione, piede}`, ognuno un
#           elenco (anche vuoto) di note, dalle note di testata in `HEADER`,
#           `SEZIONE`, `FOOTER`;
#         - su ogni riga `note_prima` e `note_dopo` (`BEFORE`, `AFTER`),
#           stessa forma; sulla testa di un kit in fattura, che non e' una
#           riga in tabella, le note del kit (ancora `KIT`, §15 del brief);
#         - una nota e' `{testo, html, stile}`: `html` c'e' solo per una nota
#           in Markdown (gia' trasformato e ripulito, e `testo` resta vuoto),
#           altrimenti e' `None` e `testo` passa con l'escape del render.
#           `stile` e' il `codice_interno` di `config.note_stili`.
#
#        Confini:
#         - QUALI note si stampano e in che ordine dentro una posizione lo
#           decide il DB (`vendite.fn_note_da_stampare`): qui non si filtra e
#           non si riordina;
#         - DOVE va ogni gruppo lo decide il modello: le righe arrivano dal
#           builder nell'ordine del documento, e le note si agganciano alla
#           riga per `id` e alla testa del kit per `kit_key`, non si mettono
#           in fila.
# ------------------------------------------------------------

from __future__ import annotations

import logging
from collections.abc import Iterable, Mapping
from dataclasses import dataclass, field
from typing import Any

from markupsafe import Markup

from apps.core.services.error_manager import ErrorManager
from apps.core.services.html_sanitizer_service import markdown_in_html_sicuro
from apps.vendite.db._note_di_riga_pagina import CHIAVI_RIGA
from apps.vendite.db.vendite_repository import VenditeRepository

logger = logging.getLogger(__name__)

E_RENDER = "E_DOCUMENTI_RENDER_FAILED"

# La posizione di una nota di testata e la chiave di `note_documento`. Il
# vocabolario e' il CHECK di `vendite.note.posizione` (COMMENT di 20261208-57).
CHIAVI_TESTATA: Mapping[str, str] = {
    "HEADER": "intestazione",
    "SEZIONE": "sezione",
    "FOOTER": "piede",
}
# La posizione di una nota di riga e la chiave sulla riga: lo stesso
# vocabolario della videata (`righe/lista/`), una sede sola.
# (`CHIAVI_RIGA`, importato da `apps.vendite.db._note_di_riga_pagina`.)

ANCORA_DOCUMENTO = "DOCUMENTO"
ANCORA_RIGA = "RIGA"
# La testa di un kit in fattura: la chiave e' `target_kit_key`, non una riga.
ANCORA_KIT = "KIT"


# Scopo: Una nota nella forma del modello. Il Markdown diventa HTML qui, una
#        volta sola per tutti i documenti, e si marca `Markup`: e' gia' HTML
#        ripulito, e l'escape del render (`autoescape=True`) non lo deve
#        toccare. Il testo semplice resta testo, e l'escape lo protegge.
def _nota_per_la_stampa(n: Mapping[str, Any]) -> dict[str, Any]:
    if n["in_markdown"]:
        return {
            "testo": "",
            "html": Markup(markdown_in_html_sicuro(n["testo"])),  # noqa: S704 — ripulito da bleach a lista chiusa
            "stile": n["stile"],
        }
    return {"testo": n["testo"], "html": None, "stile": n["stile"]}


# Scopo: Rifiuta una posizione o un'ancora che la forma non conosce. Il CHECK
#        di `vendite.note` le chiude oggi; se il modello ne aggiunge una, la
#        stampa si ferma e lo dice, invece di lasciare fuori dalla carta una
#        nota che l'operatore ha chiesto di stampare.
def _posizione_sconosciuta(n: Mapping[str, Any], *, target_tipo: str, documento_id: int) -> None:
    ErrorManager.raise_error(
        code=E_RENDER,
        message="Una nota da stampare ha una posizione che la stampa non conosce.",
        detail=(
            f"{target_tipo} {documento_id}: anchor_tipo={n['anchor_tipo']!r}, "
            f"posizione={n['posizione']!r}"
        ),
        function_name="note_di_stampa",
    )


@dataclass(frozen=True)
class NoteDiStampa:
    """Le note da stampare di un documento, raggruppate per dove vanno."""

    target_tipo: str
    documento_id: int
    documento: dict[str, list[dict[str, Any]]]
    per_riga: dict[int, dict[str, list[dict[str, Any]]]] = field(default_factory=dict)
    per_kit: dict[str, dict[str, list[dict[str, Any]]]] = field(default_factory=dict)

    # Scopo: Le note di UNA riga, o della testa di UN kit (`kit_key`, quando la
    #        riga non ha un id): sempre le due chiavi, con elenchi nuovi a ogni
    #        chiamata (due righe del contesto non condividono un elenco). Una
    #        riga senza note ha due elenchi vuoti.
    def della_riga(
        self, riga_id: int | None, *, kit_key: str | None = None,
    ) -> dict[str, list[dict[str, Any]]]:
        gruppi = None
        if riga_id is not None:
            gruppi = self.per_riga.get(riga_id)
        elif kit_key is not None:
            gruppi = self.per_kit.get(kit_key)
        return {
            chiave: list((gruppi or {}).get(chiave, ()))
            for chiave in CHIAVI_RIGA.values()
        }

    # Scopo: Aggiunge `note_prima` e `note_dopo` a ogni riga, leggendo l'id
    #        della riga dalla chiave che il builder dichiara (`id`;
    #        `fatture_righe_id` sulla fattura; `override_riga_id` sulle righe di
    #        anteprima del contratto). Restituisce righe nuove: quelle in
    #        ingresso non si toccano.
    # ⭐ `chiave_kit` la dichiara chi ha le teste dei kit fra le righe (la
    #    fattura): le note del kit vanno sulla riga senza id con quella chiave.
    #    La testa si puo' ripetere (due periodi, due aliquote) con la stessa
    #    chiave, e le note vanno su ognuna. Si legge STRETTA (`r[...]`): una
    #    colonna sparita dalla vista ferma la stampa, non perde le note.
    # ⚠️ Una nota agganciata a una riga che il contesto non porta non va sulla
    #    carta: lo si scrive nel log col documento e la riga, perche' e' una
    #    nota che l'operatore ha chiesto di stampare. `avvisa_orfane=False` per
    #    un elenco che per costruzione porta solo una parte delle righe (le
    #    righe di anteprima del contratto): l'avviso lo da' l'elenco completo.
    def sulle_righe(
        self,
        righe: Iterable[Mapping[str, Any]],
        *,
        chiave: str = "id",
        chiave_kit: str | None = None,
        avvisa_orfane: bool = True,
    ) -> list[dict[str, Any]]:
        risultato: list[dict[str, Any]] = []
        agganciate: set[int] = set()
        kit_agganciati: set[str] = set()
        for r in righe:
            riga_id = r.get(chiave)
            kit_key = r[chiave_kit] if chiave_kit is not None else None
            if riga_id is not None:
                agganciate.add(riga_id)
            elif kit_key is not None:
                kit_agganciati.add(kit_key)
            risultato.append({**r, **self.della_riga(riga_id, kit_key=kit_key)})
        orfane = sorted(set(self.per_riga) - agganciate)
        kit_orfani = sorted(set(self.per_kit) - kit_agganciati)
        if (orfane or kit_orfani) and avvisa_orfane:
            logger.warning(
                "Note da stampare su righe fuori dal contesto: %s %s, righe %s, kit %s",
                self.target_tipo, self.documento_id, orfane, kit_orfani,
            )
        return risultato


# Scopo: Legge le note da stampare del documento e le raggruppa nella forma
#        del modello. Si chiama DOPO il cancello della testata: la funzione e'
#        INVOKER, e legge con la policy di chi stampa.
def leggi_note_di_stampa(
    target_tipo: str,
    documento_id: int,
    *,
    repo: VenditeRepository | None = None,
) -> NoteDiStampa:
    righe_db = (repo or VenditeRepository()).list_note_da_stampare(target_tipo, documento_id)
    documento: dict[str, list[dict[str, Any]]] = {k: [] for k in CHIAVI_TESTATA.values()}
    per_riga: dict[int, dict[str, list[dict[str, Any]]]] = {}
    per_kit: dict[str, dict[str, list[dict[str, Any]]]] = {}
    for n in righe_db:
        if n["anchor_tipo"] == ANCORA_DOCUMENTO and n["posizione"] in CHIAVI_TESTATA:
            documento[CHIAVI_TESTATA[n["posizione"]]].append(_nota_per_la_stampa(n))
        elif (
            n["anchor_tipo"] == ANCORA_RIGA
            and n["posizione"] in CHIAVI_RIGA
            and n["target_riga_id"] is not None
        ):
            gruppi = per_riga.setdefault(n["target_riga_id"], {})
            gruppi.setdefault(CHIAVI_RIGA[n["posizione"]], []).append(_nota_per_la_stampa(n))
        elif (
            n["anchor_tipo"] == ANCORA_KIT
            and n["posizione"] in CHIAVI_RIGA
            and n["target_kit_key"] is not None
        ):
            gruppi = per_kit.setdefault(n["target_kit_key"], {})
            gruppi.setdefault(CHIAVI_RIGA[n["posizione"]], []).append(_nota_per_la_stampa(n))
        else:
            _posizione_sconosciuta(n, target_tipo=target_tipo, documento_id=documento_id)
    return NoteDiStampa(
        target_tipo=target_tipo,
        documento_id=documento_id,
        documento=documento,
        per_riga=per_riga,
        per_kit=per_kit,
    )
