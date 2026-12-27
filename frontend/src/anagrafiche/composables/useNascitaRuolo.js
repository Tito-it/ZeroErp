// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: COME NASCE UNA SPECIALIZZAZIONE DI RUOLO, lato drawer: il soggetto
//        esistente scelto col resolver, il contatto e l'indirizzo del ruolo
//        inline (il picker degli indirizzi si rilegge alla scelta del soggetto,
//        perche' la sua natura decide ammessi e obbligatori), la validazione
//        del contatto (EMPTY / PARTIAL / VALID) e il pezzo di payload della
//        nascita. Lo montano `FornitoreDrawer`, `SpecializzazioneDrawer` e
//        `ClienteDrawer`, con le due sezioni `NascitaSoggettoSezione` e `NascitaRecapitiSezione`
//        e la ricerca `SceltaSoggettoResolver` (la scelta del soggetto e'
//        `useSceltaSoggetto`).
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): il gemello del BB
//       BE `nasci_specializzazione` e della madre DB
//       `anagrafiche.fn_crea_specializzazione_ruolo`. Nessuna regola del
//       dominio qui: natura ammessa, indirizzi obbligatori, doppione li decide
//       il DB; il resolver propone i soggetti che il tipo di ruolo ammette.
// ------------------------------------------------------------

import { computed, ref } from 'vue'
import { useEmittenteFiscaleField } from '../../core/composables/useEmittenteFiscaleField'
import { useContattoForm } from './useContattoForm'
import { useIndirizzoSoggettoForm } from './useIndirizzoSoggettoForm'
import { collegaIndirizzoSoggettoForm } from './collegaIndirizzoSoggettoForm'
import { raccogliFormInline } from './raccogliFormInline'
import { useSceltaSoggetto } from './useSceltaSoggetto'
import { useFigliSoggetto } from './useFigliSoggetto'

// Scopo: lo stato e i gesti della nascita di un ruolo di tipo `tipoRuolo`
//        (`TIPO_RUOLO.*`). Ritorna i form inline e, dalla scelta del soggetto
//        (`useSceltaSoggetto`): il soggetto scelto, `resolverVisible`,
//        `inAttesa`, `avvia()` (in creazione: tutto vuoto e la ricerca aperta,
//        col drawer chiuso finche' manca il soggetto), `seleziona(soggetto)` /
//        `cambia()`, `mostraResolver(visibile)`; poi `reset()`,
//        `contattoValido()` (valida e scrive `contattoErrors`), `payload()`
//        (soggetto, contatto se compilato, indirizzi se compilati) e
//        `fotografia()` (le chiavi della nascita per `useDrawerFormPreserve`).
//        `motivoPermesso`: la frase se chi e' collegato non scrive contatti o
//        indirizzi — la nascita li scrive, e il backend la rifiuta sempre
//        (D-SO-4): la mostra `NascitaSoggettoSezione`, e chi lo monta spegne il Salva.
//        `onAbbandono`: chi lo monta chiude il suo drawer quando la ricerca
//        aperta da `avvia()` si chiude senza un soggetto.
//        `perAzienda`: la specializzazione e' una riga per soggetto e azienda
//        (fornitore, reseller) e nasce per l'azienda di lavoro. Ritorna
//        `perAzienda`, `azienda` (l'azienda di lavoro) e `senzaAzienda`: in
//        creazione chi monta spegne il Salva (il DB rifiuterebbe con
//        `E_EMITTENTE_NON_RISOLTO`), e `NascitaAziendaCampo` la mostra.
//        `ruoloGiaPresente`: chi nasce per azienda trova il ruolo gia' fatto
//        se il soggetto lo e' per un'altra. Gli indirizzi sono del RUOLO,
//        comuni: il DB salta in silenzio i tipi che il ruolo ha gia', quindi
//        qui non si chiedono e non si mandano (`NascitaRecapitiSezione` dice
//        perche'). L'obbligo degli indirizzi scatta alla nascita del ruolo:
//        su un ruolo che c'e' la nascita senza indirizzi passa.
// ⭐ D-BE-T13-5 (a), Tid 2026-11-30: in creazione il drawer mostrava il solo
//    pulsante «Cerca soggetto» e serviva un clic per aprire il resolver; poi,
//    aperto insieme alla ricerca, si vedeva per un attimo. Ora si vede la sola
//    ricerca e il drawer si apre dopo la scelta. Il meccanismo sta in
//    `useSceltaSoggetto`, condiviso con emittente fiscale e operatore.
export function useNascitaRuolo(tipoRuolo, { onAbbandono = null, perAzienda = false } = {}) {
  const contatto = useContattoForm()
  const contattoErrors = ref([])
  const indirizzo = useIndirizzoSoggettoForm()
  const legameIndirizzo = collegaIndirizzoSoggettoForm(indirizzo)
  // ⚠️ Prima di `seguiSoggettoDelRuolo`: il `watch` valuta il getter subito (TDZ).
  const scelta = useSceltaSoggetto(tipoRuolo, { onAbbandono })
  const soggetto = scelta.soggetto
  const { motivoNascita, aggiornaPermessi } = useFigliSoggetto()
  indirizzo.seguiSoggettoDelRuolo(tipoRuolo, () => soggetto.value?.id)
  const { defaultEmittenteId: azienda } = useEmittenteFiscaleField()
  const senzaAzienda = computed(() => perAzienda && azienda.value == null)
  const ruoloGiaPresente = computed(
    () => perAzienda && !!soggetto.value && indirizzo.ruoloGiaPresente.value,
  )

  // Scopo: l'apertura del drawer in creazione: form vuoti e la ricerca aperta.
  //        I permessi si rileggono subito: mentre l'operatore cerca il
  //        soggetto, `motivoPermesso` si allinea al livello di adesso (D-SO-17).
  function avvia() {
    aggiornaPermessi()
    reset()
    scelta.avvia()
  }

  function reset() {
    scelta.reset()
    contatto.reset()
    contattoErrors.value = []
    indirizzo.reset()
  }

  // Scopo: il contatto e' assente o completo? PARTIAL blocca col messaggio.
  function contattoValido() {
    contattoErrors.value = contatto.isFilled() ? contatto.validate() : []
    return contattoErrors.value.length === 0
  }

  // Scopo: il pezzo di payload della nascita, comune a ogni specializzazione.
  function payload() {
    const p = { soggetto_id: soggetto.value?.id ?? null }
    if (contatto.isFilled()) p.contatto = { ...contatto.form }
    if (!ruoloGiaPresente.value && indirizzo.hasIndirizzi.value) p.indirizzi = indirizzo.toPayloadArray()
    return p
  }

  // Scopo: le chiavi della nascita nella fotografia «modifiche non salvate».
  function fotografia() {
    return {
      soggetto_id: soggetto.value?.id ?? null,
      ...raccogliFormInline({ contatto, indirizzo }),
    }
  }

  return {
    tipoRuolo,
    contatto,
    contattoErrors,
    indirizzo,
    legameIndirizzo,
    resolverVisible: scelta.resolverVisible,
    inAttesa: scelta.inAttesa,
    soggetto,
    avvia,
    seleziona: scelta.seleziona,
    cambia: scelta.cambia,
    mostraResolver: scelta.mostraResolver,
    reset,
    contattoValido,
    motivoPermesso: motivoNascita,
    perAzienda,
    azienda,
    senzaAzienda,
    ruoloGiaPresente,
    payload,
    fotografia,
  }
}
