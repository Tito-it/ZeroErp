# ------------------------------------------------------------
# SPDX-License-Identifier: AGPL-3.0-or-later
# Copyright (C) 2026 Tid (Michele Carlo Titini)
# Doc: Python
# Scopo: TypedDict delle righe DB del dominio `magazzino` — il documento
#        interno (inventario / rettifica / trasferimento) e le sue righe, il piano di un
#        inventario, la ricevuta del posting, la disponibilita' e il registro
#        dei movimenti.
# Note: I nomi delle chiavi seguono le colonne del database (e i
#       `campo_sorgente` delle liste a catalogo), non il gergo del frontend.
#       ⚠️ Le due famiglie condividono la forma della testata: `descrizione`
#       e' `None` sulla rettifica, che la colonna non ce l'ha; sulla riga il
#       nome della quantita' e' FISICO (`qta_contata` / `qta_delta`) perche' e'
#       cio' che la lista a catalogo chiede alla riga — due chiavi, non una
#       `qta` che nasconderebbe quale delle due famiglie si sta leggendo.
#       ⭐ Il trasferimento (2026-12-12) ha DUE magazzini e DUE scaffali, coi
#       nomi dei suoi lati (`famiglie.Lato`): `magazzino_id_from` /
#       `magazzino_from_codice`…, `ubicazione_id_da` / `ubicazione_da_codice`…
#       I campi di un lato ci sono solo sulla famiglia che lo ha: per questo
#       testata e riga sono `total=False`.
# ------------------------------------------------------------

from datetime import date, datetime
from decimal import Decimal
from typing import Any, TypedDict


# ══════════════════════════════════════════════════════════════════
#  Il documento interno (testata)
# ══════════════════════════════════════════════════════════════════

class DocumentoInternoRow(TypedDict, total=False):
    id: int
    uid: str
    data: date
    # Lo stato GREZZO (`DRAFT` | `CONFIRM` | `POSTED` | `CANCEL`): l'etichetta
    # e' una chiave i18n del frontend (`magazzino.documenti_interni.stato.*`),
    # la severity una mappa in `core/utils/severity.js`. Nessuna tabella di
    # stato a DB (D-L2-h), quindi niente `stato_descrizione`.
    stato: str
    magazzino_id: int
    magazzino_codice: str
    magazzino_descrizione: str
    # Decide se la riga vuole l'ubicazione (D-L2-m): il form la mostra SOLO
    # se vero, e la primitiva la pretende/vieta di conseguenza.
    magazzino_usa_ubicazioni: bool
    # Solo trasferimento: i due lati, partenza e arrivo.
    magazzino_id_from: int
    magazzino_from_codice: str
    magazzino_from_descrizione: str
    magazzino_from_usa_ubicazioni: bool
    magazzino_id_to: int
    magazzino_to_codice: str
    magazzino_to_descrizione: str
    magazzino_to_usa_ubicazioni: bool
    descrizione: str | None
    righe_count: int
    # ⭐ La provenienza nella grammatica del modello (giro M.2 di
    #    brief-db-sorgente-documento-e-riga, 2026-11-08): il TIPO del documento
    #    d'origine, la sua CHIAVE in `sorgente_id` (o `sorgente_uid`, mai tutte
    #    e due: CHECK `…_sorgente_forma`), e `sorgente_riga` = la riga di quel
    #    documento (NULL = il documento intero). ⛔ `sorgente_riga` non e' una
    #    chiave: senza tipo e documento non individua niente. Le quattro
    #    colonne le scrive (e le controlla) il DB; il BE le legge soltanto.
    sorgente_tipo_id: int | None
    sorgente_id: int | None
    sorgente_riga: int | None
    sorgente_uid: str | None
    meta: dict[str, Any]
    data_insert: datetime
    user_insert: str
    data_update: datetime
    user_update: str | None


# Il riepilogo del piano (solo inventario), `count(*) FILTER` sugli esiti di
# `fn_inventario_piano`: cio' che il pulsante «Piano» mostra come badge e la
# conferma di «Registra» cita («N righe con differenza, M non contate»).
class PianoRiepilogo(TypedDict):
    n_righe: int
    n_con_delta: int
    n_invariate: int
    n_non_contate: int
    n_non_postabili: int


# ══════════════════════════════════════════════════════════════════
#  La riga
# ══════════════════════════════════════════════════════════════════

class RigaDocumentoInternoRow(TypedDict, total=False):
    id: int
    # ⚠️ La FK verso la testata ha il nome FISICO della famiglia
    # (`inventario_id` / `rettifica_id` / `trasferimento_id`): arriva con quel nome.
    articolo_id: str
    articolo_codice: str
    articolo_descrizione: str
    articolo_requires_lotto: bool
    articolo_requires_serial: bool
    # Una delle tre, per famiglia.
    qta_contata: Decimal
    qta_delta: Decimal
    qta: Decimal
    # Solo inventario: la scrive il posting (`fn_posta_inventario`).
    qta_sistema: Decimal | None
    # Solo rettifica.
    motivo: str | None
    costo_unitario: Decimal | None
    ubicazione_id: int | None
    ubicazione_codice: str | None
    # Solo trasferimento: lo scaffale di partenza e quello di arrivo.
    ubicazione_id_da: int | None
    ubicazione_da_codice: str | None
    ubicazione_id_a: int | None
    ubicazione_a_codice: str | None
    lotto_id: int | None
    lotto_codice: str | None
    asset_id: int | None
    asset_seriale: str | None
    meta: dict[str, Any]
    data_insert: datetime
    user_insert: str
    data_update: datetime


# ══════════════════════════════════════════════════════════════════
#  Il piano di un inventario (`fn_inventario_piano`, decodificato)
# ══════════════════════════════════════════════════════════════════

class PianoRigaRow(TypedDict):
    # La chiave STABILE della riga per la lista (`dataKey` di
    # `<ListaConfigurabile>`): `articolo|ubicazione|lotto|asset`, perche'
    # `riga_id` e' NULL sulle NON_CONTATA e un `id` qui non esiste.
    chiave_riga: str
    # NULL sulle posizioni `NON_CONTATA`: a registro c'e' merce che il
    # conteggio non ha nominato — non e' una riga del documento.
    riga_id: int | None
    articolo_id: str
    articolo_codice: str
    articolo_descrizione: str
    ubicazione_id: int | None
    ubicazione_codice: str | None
    lotto_id: int | None
    lotto_codice: str | None
    asset_id: int | None
    asset_seriale: str | None
    qta_contata: Decimal | None
    qta_sistema: Decimal
    delta: Decimal | None
    causale_codice_interno: str | None
    # INV_INIZIALE | RETT_POS | RETT_NEG | INVARIATA | NON_CONTATA | NON_POSTABILE
    esito: str
    # La coppia della famiglia «riga» (api.md §Capability di riga): il primo
    # motivo di `fn_check_riga_magazzino`, cosi' com'e', su `NON_POSTABILE`.
    posting_blocco_reason: str | None
    posting_blocco_reason_key: str | None


# La ricevuta del posting: un movimento per riga postabile con delta <> 0
# (inventario) o per riga (rettifica). ⚠️ `qta` e' FIRMATA (il verso della
# causale): e' cio' che il registro ha scritto, non la quantita' contata.
class MovimentoPostato(TypedDict):
    movimento_id: int
    riga_id: int
    qta: Decimal


# ══════════════════════════════════════════════════════════════════
#  Consultazione
# ══════════════════════════════════════════════════════════════════

class DisponibilitaRow(TypedDict):
    # `articolo|magazzino`: la chiave di riga per la lista (la vista non ha un id).
    chiave_riga: str
    articolo_id: str
    articolo_codice: str
    articolo_descrizione: str
    articolo_requires_lotto: bool
    articolo_requires_serial: bool
    magazzino_id: int
    magazzino_codice: str
    magazzino_descrizione: str
    giacenza: Decimal
    # NEGATIVA (somma firmata degli attesi APERTA in uscita): la vista la porta
    # in colonna, e `disponibile = giacenza + bloccata` — la somma, mai «meno».
    bloccata: Decimal
    disponibile: Decimal
    n_blocchi: int


class DisponibilitaArticoloRow(TypedDict):
    chiave_riga: str
    articolo_id: str
    articolo_codice: str
    articolo_descrizione: str
    giacenza: Decimal
    bloccata: Decimal
    disponibile: Decimal
    n_magazzini: int


# Un blocco: un atteso `APERTA` in USCITA (`qta < 0`) su (articolo, magazzino)
# — il drill-down di `n_blocchi` (D-L2-j, «gratis»).
class BloccoRow(TypedDict):
    id: int
    qta: Decimal
    data_prevista: datetime | None
    causale_codice: str | None
    causale_descrizione: str | None
    sorgente_codice_interno: str | None
    # La provenienza del modello (giro M.1 di brief-db-sorgente-documento-e-
    # riga): la chiave del documento, la riga, il dettaglio (prelievo, rientro).
    sorgente_id: int | None
    sorgente_riga: int | None
    sorgente_dettaglio: int | None
    sorgente_uid: str | None
    soggetto_ruolo_id: int | None
    soggetto_ragione_sociale: str | None
    nota: str | None
    data_insert: datetime


class MovimentoRow(TypedDict):
    id: int
    data_mov: datetime
    articolo_id: str
    articolo_codice: str
    articolo_descrizione: str
    magazzino_id: int
    magazzino_codice: str
    magazzino_descrizione: str
    qta: Decimal
    costo_unitario: Decimal | None
    causale_id: int
    causale_codice: str
    causale_descrizione: str
    causale_segno: int
    ubicazione_id: int | None
    ubicazione_codice: str | None
    lotto_id: int | None
    lotto_codice: str | None
    asset_id: int | None
    asset_seriale: str | None
    sorgente_tipo_id: int
    sorgente_codice_interno: str | None
    # Il tipo e' il DOCUMENTO (`INVENTARIO`, `DDT_VENDITA`, …): la sua chiave in
    # `sorgente_id`, la riga in `sorgente_riga`, il dettaglio in
    # `sorgente_dettaglio` (giro M.1 di brief-db-sorgente-documento-e-riga).
    sorgente_id: int | None
    sorgente_riga: int | None
    sorgente_dettaglio: int | None
    sorgente_uid: str | None
    transfer_uid: str | None
    storno_di_movimento_id: int | None
    data_insert: datetime
    user_insert: str


# ══════════════════════════════════════════════════════════════════
#  Le anagrafiche (piano-be-fe-magazzino-anagrafiche-fuori-dal-pannello-config)
# ══════════════════════════════════════════════════════════════════

class MagazzinoRow(TypedDict):
    id: int
    uid: str
    codice: str
    descrizione: str
    emittente_fiscale_id: int
    # Display field via LEFT JOIN: `None` se la RLS non lascia leggere la
    # decodifica — la riga resta, la colonna e' vuota.
    emittente_codice: str | None
    emittente_ragione_sociale: str | None
    emittente_soggetto_id: str | None
    indirizzo_dettaglio_id: int
    indirizzo_normalizzato: str | None
    usa_ubicazioni: bool
    predefinito: bool
    attivo: bool
    # Il ritiro: `ritirato` lo calcola il DB (`script.fn_e_obsoleto`), il FE
    # non confronta date.
    obsoleto_dal: date | None
    ritirato: bool
    # Le ubicazioni IN USO (attive e non ritirate): il badge «Ubicazioni (N)».
    ubicazioni_count: int
    meta: dict[str, Any]
    data_insert: datetime
    user_insert: str
    data_update: datetime
    user_update: str | None


class UbicazioneRow(TypedDict):
    id: int
    magazzino_id: int
    codice: str
    descrizione: str | None
    tipo_id: int
    tipo_codice: str | None
    tipo_descrizione: str | None
    parent_id: int | None
    parent_codice: str | None
    area: str | None
    corsia: str | None
    scaffale: str | None
    piano: str | None
    posizione: str | None
    attivo: bool
    # Il ritiro, come per il magazzino.
    obsoleto_dal: date | None
    ritirato: bool
    meta: dict[str, Any]
    data_insert: datetime
    user_insert: str
    data_update: datetime
    user_update: str | None


class LottoRow(TypedDict):
    id: int
    articolo_id: str
    # L'azienda del lotto (dal 2026-11-22): la mette il DB dalla sessione.
    emittente_fiscale_id: int
    codice: str
    data_arrivo: date
    data_scadenza: date | None
    attivo: bool
    meta: dict[str, Any]
    data_insert: datetime
    user_insert: str
    data_update: datetime
    user_update: str | None
