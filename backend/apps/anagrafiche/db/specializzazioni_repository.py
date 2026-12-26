# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: Repository delle SPECIALIZZAZIONI DI RUOLO (fornitore, vettore, PSP,
#        reseller): la nascita dalla madre del DB, e per le specializzazioni
#        «semplici» (codice, descrizione, attivo) la lista e il dettaglio sulla
#        vista di dettaglio e la PATCH di `descrizione` e `attivo`, piu'
#        `obsoleto_dal` per quelle che si ritirano (il reseller).
# Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): il gemello lato
#       applicativo di `anagrafiche.fn_crea_specializzazione_ruolo` (D-T13-5).
#       Una configurazione per specializzazione (`SorgenteSpecializzazione`),
#       nessun repository per tabella. Il fornitore passa di qui per la sola
#       nascita: lista, dettaglio e PATCH restano in `fornitori_repository`,
#       perche' portano stato, pagamento e regime.
# ------------------------------------------------------------

from __future__ import annotations

import json
from dataclasses import dataclass
from typing import Any

from django.db import connection

from apps.core.api.constants import DEFAULT_LIMIT
from apps.core.db._helpers import (
    RicercaFull,
    add_ricerca_full_condition,
    fetch_paged_with_total,
    row_to_dict,
    sql_order_clause,
)
from apps.core.db.sql_write_helpers import execute_dynamic_update


# Le colonne di OGNI specializzazione semplice che si scrivono dopo la nascita.
# ⚠️ Base della whitelist RIGIDA del BB `execute_dynamic_update` e del
#    contratto PATCH che il service valida (400): quella di una sorgente e'
#    `SorgenteSpecializzazione.colonne_scrivibili()`, che aggiunge
#    `obsoleto_dal` a chi si ritira. Il codice, il ruolo e l'azienda non ci
#    sono: li blocca il DB (`E_CODICE_NON_MODIFICABILE`,
#    `E_SPECIALIZZAZIONE_SOGGETTO_IMMUTABILE`, `E_COLONNA_NON_MODIFICABILE`).
SPECIALIZZAZIONE_UPDATE_ALLOWED: frozenset[str] = frozenset({"descrizione", "attivo"})

# La data del ritiro, per le sorgenti `con_ritiro` (il reseller, D-R-3 di
# brief-db-reseller): si scrive, si ordina (il vuoto in fondo lo dichiara il
# catalogo, BB `applica_vuoti_come_massimo` della base view) e si proietta col
# suo giudizio alla data operativa, che e' del DB (`script.fn_e_obsoleto`).
_COLONNA_RITIRO = "obsoleto_dal"

# Le colonne che la vista di dettaglio di una specializzazione semplice
# proietta tutte (`vw_vettori_dettaglio`, `vw_psp_dettaglio`,
# `vw_resellers_dettaglio`): le extra di
# ciascuna le dichiara la sua sorgente.
_COLONNE_VISTA: tuple[str, ...] = (
    "id", "uid", "codice", "descrizione", "attivo", "soggetto_ruolo_id",
    "soggetto_id", "ragione_sociale_completa", "codice_fiscale", "partita_iva",
    "id_fiscale_univoco_cf_piva", "data_insert", "data_update",
)

# Chiave = `campo_sorgente` del catalogo, valore = colonna della vista (alias
# `v`). Le colonne ordinabili delle liste 114, 115 e 128 (presidio
# `test_liste_configurabili_seed`).
_ORDINE_BASE: dict[str, str] = {
    "codice": "v.codice",
    "ragione_sociale_completa": "v.ragione_sociale_completa",
    "id_fiscale_univoco_cf_piva": "v.id_fiscale_univoco_cf_piva",
    "descrizione": "v.descrizione",
    "attivo": "v.attivo",
    "data_insert": "v.data_insert",
    "data_update": "v.data_update",
}

# Cosa si PUO' cercare; cosa si cerca lo dice il catalogo.
_RICERCA_BASE: tuple[str, ...] = (
    "codice", "ragione_sociale_completa", "id_fiscale_univoco_cf_piva", "descrizione",
)


@dataclass(frozen=True)
class SorgenteSpecializzazione:
    """Dove sta una specializzazione nel DB.

    - `tabella`: la tabella della specializzazione (`anagrafiche.vettori`);
    - `madre`: la funzione di nascita (`anagrafiche.fn_crea_vettore`), firma
      `(p_soggetto_id, p_campi, p_contatto, p_indirizzi)`;
    - `colonna_id`: la colonna dell'id che la madre ritorna (`vettore_id`);
    - `vista`, `lista_codice`: la vista di dettaglio e la sua lista a catalogo
      (`None` per chi non passa di qui per la lista, il fornitore);
    - `colonne_extra`: le colonne che la vista aggiunge alle comuni, proiettate
      e ordinabili (`canali_attivi` del PSP, l'azienda della riga del
      reseller `emittente_ragione_sociale`);
    - `con_ritiro`: la specializzazione si ritira con una data (il reseller):
      `obsoleto_dal` proiettata, ordinabile e scrivibile, e `ritirato` (il
      giudizio del DB alla data operativa) proiettato.
    """

    tabella: str
    madre: str
    colonna_id: str
    vista: str | None = None
    lista_codice: str | None = None
    colonne_extra: tuple[str, ...] = ()
    con_ritiro: bool = False

    # Scopo: le colonne della vista che si proiettano e si ordinano oltre alle
    #        comuni: le extra, e la data del ritiro per chi si ritira.
    def _colonne_aggiunte(self) -> tuple[str, ...]:
        return self.colonne_extra + ((_COLONNA_RITIRO,) if self.con_ritiro else ())

    # Scopo: le colonne proiettate dalla vista, comuni piu' aggiunte.
    def colonne_vista(self) -> tuple[str, ...]:
        return _COLONNE_VISTA + self._colonne_aggiunte()

    # Scopo: la proiezione SQL della riga (alias `v`): le colonne della vista
    #        e, per chi si ritira, il giudizio del DB alla data operativa.
    def proiezione(self, separatore: str = ", ") -> str:
        colonne = [f"v.{c}" for c in self.colonne_vista()]
        if self.con_ritiro:
            colonne.append(f"script.fn_e_obsoleto(v.{_COLONNA_RITIRO}) AS ritirato")
        return separatore.join(colonne)

    # Scopo: la whitelist di ordinamento della lista (`campo_sorgente` →
    #        colonna della vista).
    def colonne_ordine(self) -> dict[str, str]:
        return {**_ORDINE_BASE, **{c: f"v.{c}" for c in self._colonne_aggiunte()}}

    # Scopo: le colonne che la PATCH scrive (whitelist rigida del BB
    #        `execute_dynamic_update`, e contratto del service).
    def colonne_scrivibili(self) -> frozenset[str]:
        if self.con_ritiro:
            return SPECIALIZZAZIONE_UPDATE_ALLOWED | {_COLONNA_RITIRO}
        return SPECIALIZZAZIONE_UPDATE_ALLOWED

    # Scopo: la dichiarazione della ricerca libera della lista.
    def ricerca(self) -> RicercaFull:
        assert self.lista_codice is not None, f"{self.tabella}: nessuna lista"
        return RicercaFull(self.lista_codice, _RICERCA_BASE)


SORGENTE_FORNITORE = SorgenteSpecializzazione(
    tabella="anagrafiche.fornitori",
    madre="anagrafiche.fn_crea_fornitore",
    colonna_id="fornitore_id",
)
SORGENTE_VETTORE = SorgenteSpecializzazione(
    tabella="anagrafiche.vettori",
    madre="anagrafiche.fn_crea_vettore",
    colonna_id="vettore_id",
    vista="anagrafiche.vw_vettori_dettaglio",
    lista_codice="anagrafiche.vettori",
)
SORGENTE_PSP = SorgenteSpecializzazione(
    tabella="anagrafiche.psp",
    madre="anagrafiche.fn_crea_psp",
    colonna_id="psp_id",
    vista="anagrafiche.vw_psp_dettaglio",
    lista_codice="pagamenti.psp",
    colonne_extra=("canali_attivi",),
)
# Il reseller (punto 4 di brief-db-reseller §6.5): una riga per soggetto e
# azienda (D-R-25), che si ritira con una data (D-R-3).
SORGENTE_RESELLER = SorgenteSpecializzazione(
    tabella="anagrafiche.resellers",
    madre="anagrafiche.fn_crea_reseller",
    colonna_id="reseller_id",
    vista="anagrafiche.vw_resellers_dettaglio",
    lista_codice="anagrafiche.resellers",
    colonne_extra=("emittente_ragione_sociale",),
    con_ritiro=True,
)


class SpecializzazioniRepository:
    """Accesso DB di una specializzazione di ruolo, data la sua sorgente."""

    def __init__(self, sorgente: SorgenteSpecializzazione) -> None:
        self.sorgente = sorgente

    # Scopo: la nascita dalla madre del DB: il ruolo (get_or_create), la riga
    #        accesa coi `campi` (assenti e null al DEFAULT: il codice lo genera
    #        il DB), il contatto del ruolo se c'e' e gli indirizzi del ruolo.
    #        Una chiave estranea, la natura non ammessa, il doppione li rifiuta
    #        il DB. Ritorna `(id della specializzazione, soggetto_ruolo_id)`.
    def crea(
        self,
        soggetto_id: str,
        campi: dict[str, Any],
        contatto: dict[str, Any] | None,
        indirizzi: list[dict[str, Any]],
    ) -> tuple[int, int]:
        s = self.sorgente
        with connection.cursor() as cursor:
            cursor.execute(
                f"""
                SELECT {s.colonna_id}, soggetto_ruolo_id
                  FROM {s.madre}(%s::uuid, %s::jsonb, %s::jsonb, %s::jsonb)
                """,  # noqa: S608 — nomi dalla sorgente dichiarata nel codice, mai dalla richiesta
                [
                    soggetto_id,
                    json.dumps(campi, default=str),
                    json.dumps(contatto) if contatto is not None else None,
                    json.dumps(indirizzi, default=str),
                ],
            )
            row = cursor.fetchone()
        assert row is not None
        return int(row[0]), int(row[1])

    # Scopo: la pagina della lista configurabile sulla vista di dettaglio, con
    #        la ricerca del catalogo e il filtro facoltativo su `attivo`.
    def lista(
        self, *, search: str | None = None,
        attivo: bool | None = None,
        limit: int = DEFAULT_LIMIT, offset: int = 0,
        order_by: str | None = None, order_dir: str | None = None,
    ) -> tuple[list[dict[str, Any]], int]:
        s = self.sorgente
        assert s.vista is not None, f"{s.tabella}: nessuna vista di lista"
        colonne = s.colonne_ordine()
        ordinamento = sql_order_clause(
            order_by, order_dir,
            colonne=colonne,
            default=colonne["ragione_sociale_completa"],
            tiebreak="v.id",
        )
        conditions: list[str] = ["(%s::boolean IS NULL OR v.attivo = %s)"]
        params: list[Any] = [attivo, attivo]
        add_ricerca_full_condition(conditions, params, search, s.ricerca(), alias="v")
        proiezione = s.proiezione(",\n                   ")
        sql = f"""
            SELECT {proiezione},
                   COUNT(*) OVER () AS total_count
              FROM {s.vista} v
             WHERE {" AND ".join(conditions)}
             ORDER BY {ordinamento}
             LIMIT %s OFFSET %s
        """  # noqa: S608
        params.extend([limit, offset])
        return fetch_paged_with_total(sql, params, offset=offset)

    # Scopo: il dettaglio dalla stessa vista della lista: il drawer legge la
    #        riga da cui si apre.
    def dettaglio(self, specializzazione_id: int) -> dict[str, Any] | None:
        s = self.sorgente
        assert s.vista is not None, f"{s.tabella}: nessuna vista di dettaglio"
        proiezione = s.proiezione()
        with connection.cursor() as cursor:
            cursor.execute(
                f"SELECT {proiezione} FROM {s.vista} v WHERE v.id = %s",  # noqa: S608
                [specializzazione_id],
            )
            return row_to_dict(cursor)

    # Scopo: la PATCH di `descrizione`, `attivo` e, per chi si ritira,
    #        `obsoleto_dal` (BB `execute_dynamic_update`, whitelist rigida della
    #        sorgente). I rifiuti sono del DB: il PSP con canali accesi e il
    #        reseller nominato non si spengono, la descrizione vuota cade sul
    #        NOT NULL.
    def aggiorna(self, specializzazione_id: int, valori: dict[str, Any]) -> bool:
        return execute_dynamic_update(
            self.sorgente.tabella, specializzazione_id, valori,
            allowed=self.sorgente.colonne_scrivibili(),
        )
