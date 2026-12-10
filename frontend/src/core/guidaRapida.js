// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ LA GUIDA RAPIDA DELL'INTERFACCIA (Tid, 2026-11-29): quali tasti
//        si possono premere e che cosa vogliono dire le icone di uso comune,
//        detto all'operatore con parole semplici.
//        Una fonte, due letture:
//          · il pannello «Guida rapida» dentro l'app (`GuidaRapidaDialog`,
//            tasto «?» e voce del menu utente);
//          · le tabelle della pagina «Usare ZeroErp - UI» della
//            documentazione (`docs/it/uso/interfaccia.md`), generate da
//            `frontend/scripts/gen-doc-interfaccia.mjs`.
//        Le frasi stanno nei locales, in `common.guida_rapida.*`:
//          · `gruppi.<gruppo>`          il titolo di un gruppo
//          · `scorciatoie.<id>`         che cosa fa un tasto
//          · `icone.<id>`               che cosa vuol dire un disegno
//
// ⛔ QUI NON SI SCRIVE NESSUN TASTO E NESSUNA ICONA. Un tasto è una voce di
//    `SHORTCUTS` (globali), una chiave di `SCORCIATOIE` (le azioni a video) o
//    un `TASTO` (Esc); un'icona è una costante dei cataloghi. La guida li
//    NOMINA: se un tasto cambia, la guida cambia con lui.
// ⛔ LE ICONE SONO SOLO QUELLE DI USO COMUNE: pulsanti, liste, barra in alto,
//    stati. Le icone di un'area (documenti, magazzino, pratiche) le spiega la
//    schermata che le usa, con la sua etichetta.
// ⭐ UN DISEGNO, UNA RIGA. Alcune costanti portano lo stesso disegno di
//    proposito (l'occhio di `SOLA_LETTURA` e di `INSPECT`, il vassoio delle
//    code e dello stato vuoto): all'operatore il disegno è uno, e la riga
//    spiega i due posti in cui lo incontra. Lo pretende `guidaRapida.spec.js`.
// ⚠️ Chi aggiunge una scorciatoia globale o un'azione con tasto la aggiunge
//    anche qui: lo spec fallisce finché non c'è.
// ------------------------------------------------------------
import { MANAGE_ICONS, SHORTCUTS, STATUS_ICONS } from './constants'
import { NAV_ICONS } from './navigation'
import { TASTO } from './utils/scorciatoie'
import { SCORCIATOIE } from './composables/useScorciatoie'

// Le scorciatoie, a gruppi. `tasto` è una voce di `SHORTCUTS` oppure un
// codice di `TASTO`: `nomeTasto` sa dire tutti e due.
export const GUIDA_SCORCIATOIE = Object.freeze([
  {
    gruppo: 'ovunque',
    voci: [
      { id: 'guida_rapida', tasto: SHORTCUTS.GUIDA_RAPIDA },
      { id: 'ricerca', tasto: SHORTCUTS.SEARCH },
      { id: 'home', tasto: SHORTCUTS.GO_HOME },
      { id: 'menu', tasto: SHORTCUTS.TOGGLE_SIDEBAR },
      { id: 'assistente', tasto: SHORTCUTS.AI_ASSISTANT },
    ],
  },
  {
    gruppo: 'schede',
    voci: [
      { id: 'scheda_successiva', tasto: SHORTCUTS.NEXT_TAB },
      { id: 'scheda_precedente', tasto: SHORTCUTS.PREV_TAB },
      { id: 'chiudi_scheda', tasto: SHORTCUTS.CLOSE_TAB },
      { id: 'scambia_affiancate', tasto: SHORTCUTS.SPLIT_SWAP },
      { id: 'chiudi_affiancata', tasto: SHORTCUTS.SPLIT_CLOSE },
      { id: 'scheda_nuova', tasto: TASTO.CTRL_CLIC },
      { id: 'scheda_nuova_centrale', tasto: TASTO.CLIC_CENTRALE },
    ],
  },
  {
    gruppo: 'sezioni',
    voci: [
      { id: 'sezione_successiva', tasto: SHORTCUTS.NEXT_SECTION },
      { id: 'sezione_precedente', tasto: SHORTCUTS.PREV_SECTION },
    ],
  },
  {
    gruppo: 'liste',
    voci: [
      { id: 'pulisci_filtri', tasto: SCORCIATOIE['pulisci-filtri'] },
      { id: 'scarica_lista', tasto: SCORCIATOIE.export },
      { id: 'ricarica', tasto: SCORCIATOIE.reload },
      { id: 'nuovo', tasto: SCORCIATOIE.new },
      { id: 'espandi_tutte', tasto: SCORCIATOIE['espandi-tutte'] },
      { id: 'personalizza_colonne', tasto: SCORCIATOIE['personalizza-colonne'] },
    ],
  },
  {
    gruppo: 'pannelli',
    voci: [
      { id: 'salva', tasto: SCORCIATOIE.salva },
      { id: 'chiudi', tasto: TASTO.ESC },
    ],
  },
])

// Le icone di uso comune, a gruppi.
export const GUIDA_ICONE = Object.freeze([
  {
    gruppo: 'azioni',
    voci: [
      { id: 'aggiungi', icona: MANAGE_ICONS.ADD },
      { id: 'modifica', icona: MANAGE_ICONS.EDIT },
      { id: 'elimina', icona: MANAGE_ICONS.DELETE },
      { id: 'duplica', icona: MANAGE_ICONS.CLONE },
      { id: 'conferma', icona: MANAGE_ICONS.CONFIRM },
      { id: 'indietro', icona: MANAGE_ICONS.BACK },
      { id: 'chiudi', icona: MANAGE_ICONS.CANCEL },
      { id: 'altre_azioni', icona: MANAGE_ICONS.KEBAB },
      { id: 'guarda', icona: MANAGE_ICONS.INSPECT },
      { id: 'vai_a', icona: MANAGE_ICONS.VAI_A },
      { id: 'note', icona: MANAGE_ICONS.NOTE },
      { id: 'allegati', icona: MANAGE_ICONS.ALLEGATI },
      { id: 'stampa', icona: MANAGE_ICONS.STAMPA },
      { id: 'pdf', icona: MANAGE_ICONS.PDF },
      { id: 'annulla_atto', icona: MANAGE_ICONS.ANNULLA },
      { id: 'storna', icona: MANAGE_ICONS.UNDO },
      { id: 'disattiva', icona: MANAGE_ICONS.DISATTIVA },
      { id: 'riattiva', icona: MANAGE_ICONS.RIATTIVA },
    ],
  },
  {
    gruppo: 'liste',
    voci: [
      { id: 'cerca', icona: MANAGE_ICONS.RICERCA },
      { id: 'filtri', icona: MANAGE_ICONS.FILTRI },
      { id: 'pulisci_filtri', icona: MANAGE_ICONS.FILTRI_PULISCI },
      { id: 'ricarica', icona: MANAGE_ICONS.RELOAD },
      { id: 'dettaglio_riga', icona: MANAGE_ICONS.ROW_EXPAND },
      { id: 'personalizza', icona: MANAGE_ICONS.PERSONALIZZA },
      { id: 'scarica', icona: MANAGE_ICONS.DOWNLOAD },
      { id: 'formato_excel', icona: MANAGE_ICONS.FORMATO_XLSX },
      { id: 'formato_csv', icona: MANAGE_ICONS.FORMATO_CSV },
      { id: 'sposta_su', icona: MANAGE_ICONS.SPOSTA_SU },
      { id: 'sposta_giu', icona: MANAGE_ICONS.SPOSTA_GIU },
      { id: 'ripristina_standard', icona: MANAGE_ICONS.RIPRISTINA_DEFAULT },
      { id: 'predefinito', icona: MANAGE_ICONS.PREDEFINITO },
    ],
  },
  {
    gruppo: 'navigazione',
    voci: [
      { id: 'menu', icona: MANAGE_ICONS.MENU },
      { id: 'home', icona: NAV_ICONS.HOME },
      { id: 'comprimi_menu', icona: MANAGE_ICONS.SIDEBAR_COMPRIMI },
      { id: 'espandi_menu', icona: MANAGE_ICONS.SIDEBAR_ESPANDI },
      { id: 'preferito', icona: MANAGE_ICONS.PREFERITI },
      { id: 'preferito_attivo', icona: MANAGE_ICONS.PREFERITO_ATTIVO },
      { id: 'trascina', icona: MANAGE_ICONS.TRASCINA },
      { id: 'affianca', icona: MANAGE_ICONS.AFFIANCA },
      { id: 'scambia', icona: MANAGE_ICONS.SCAMBIA },
      { id: 'scheda_fissata', icona: MANAGE_ICONS.TAB_FISSATA },
      { id: 'code', icona: NAV_ICONS.CODE_LAVORO },
      { id: 'presidi', icona: NAV_ICONS.PROCESSI_AUTOMATICI },
      { id: 'assistente', icona: NAV_ICONS.ASSISTENTE_AI },
      { id: 'lingua', icona: MANAGE_ICONS.LINGUA },
      { id: 'tema_scuro', icona: MANAGE_ICONS.TEMA_SCURO },
      { id: 'tema_chiaro', icona: MANAGE_ICONS.TEMA_CHIARO },
      { id: 'guida_rapida', icona: MANAGE_ICONS.GUIDA_RAPIDA },
      { id: 'super_admin', icona: MANAGE_ICONS.SUPER_ADMIN },
      { id: 'esci', icona: MANAGE_ICONS.LOGOUT },
    ],
  },
  {
    gruppo: 'stati',
    voci: [
      { id: 'informazione', icona: STATUS_ICONS.INFO },
      { id: 'errore', icona: STATUS_ICONS.ERRORE },
      { id: 'in_attesa', icona: STATUS_ICONS.ATTESA },
      { id: 'in_ritardo', icona: STATUS_ICONS.IN_RITARDO },
      { id: 'tutto_ok', icona: STATUS_ICONS.TUTTO_OK },
      { id: 'si', icona: STATUS_ICONS.SI },
      { id: 'no', icona: STATUS_ICONS.NO },
      { id: 'non_applicabile', icona: STATUS_ICONS.NON_APPLICABILE },
      { id: 'caricamento', icona: STATUS_ICONS.CARICAMENTO },
      { id: 'bloccato', icona: STATUS_ICONS.BLOCCATO },
      { id: 'escluso', icona: STATUS_ICONS.ESCLUSO },
      { id: 'superato', icona: STATUS_ICONS.SUPERATO },
      { id: 'piu_di_uno', icona: STATUS_ICONS.MULTIPLI },
      { id: 'non_si_stampa', icona: STATUS_ICONS.NON_SI_STAMPA },
    ],
  },
])

// Scopo: le chiavi dei testi di una voce e di un gruppo, in un punto solo
//        (pannello, generatore della doc e spec le leggono da qui).
export const chiaveGruppo = (gruppo) => `common.guida_rapida.gruppi.${gruppo}`
export const chiaveScorciatoia = (id) => `common.guida_rapida.scorciatoie.${id}`
export const chiaveIcona = (id) => `common.guida_rapida.icone.${id}`
