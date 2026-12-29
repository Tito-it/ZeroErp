// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Store dell'agenda dell'operatore: le voci, i conteggi, la settimana a
//        video, e dove e come si mostra il pannello. Lo leggono il pannello
//        laterale (`AgendaLaterale`) e il pulsante della topbar.
// ------------------------------------------------------------
//
// ⭐ TRE LETTURE. L'elenco: senza una fascia scelta, la prima pagina della vista,
//    dove il database mette in testa risposte e scadute. La settimana: il lavoro
//    che scade nei sette giorni a video. Gli eventi degli stessi giorni, che non
//    scadono e non entrano nei numeri. I numeri vengono dai conteggi, che sono
//    di tutto l'insieme, e non dalle righe lette.
// ⭐ `giornoScelto` e `lunediScelto` vuoti vogliono dire «oggi» e «questa
//    settimana»: il pannello resta aperto per giorni, e a mezzanotte deve
//    seguire la data dell'azienda (`oggi`, riletto a ogni lettura).
// ⚠️ Una lettura fallita non svuota niente: «non lo so» non e' «niente da fare».
//    Si torna alle scelte dell'ultima lettura riuscita, e il pannello lo dice.

import { defineStore } from 'pinia'
import { computed, ref } from 'vue'
import { getAgenda, getEventiAgenda } from '../api/agenda'
import { useFetchVersion } from '../composables/useFetchVersion'
import { BREAKPOINTS, MODO_CALENDARIO, VISTA_AGENDA } from '../constants'
import { local, STORAGE_KEYS, userScopedKey } from '../storage'
import { giorniDa, lunediDi, oggiAziendaleString, piuGiorni } from '../utils/date'
import { useTabsStore } from '../../stores/tabs'
import { useUiStore } from '../../stores/ui'

// Quante voci si leggono; «Mostra altre» ne chiede una pagina in piu', fino al
// tetto del backend.
export const PASSO_AGENDA = 25
export const TETTO_AGENDA = 200

// Ogni quanto pannello e calendario si rileggono da soli.
export const INTERVALLO_AGENDA_MS = 300_000

// In home il pannello nasce aperto, nelle altre pagine chiuso (Tid, 2026-12-28).
// Accanto al calendario ha un ricordo suo: li' ripeterebbe le stesse cose.
const APERTURA_DI_PARTENZA = Object.freeze({ home: true, altrove: false, calendario: false })
const CALENDARIO_DI_PARTENZA = Object.freeze({ modo: MODO_CALENDARIO.SETTIMANA, giorno: null })

export const useAgendaStore = defineStore('core-agenda', () => {
  const versione = useFetchVersion()

  const agenda = ref(null)
  const settimana = ref({ count: 0, results: [] })
  const eventi = ref([])
  const erroreLettura = ref(false)
  const loading = ref(false)

  const oggi = ref(oggiAziendaleString())
  const vista = ref(VISTA_AGENDA.PERSONALE)
  const fascia = ref(null)
  const limite = ref(PASSO_AGENDA)
  const giornoScelto = ref(null)
  const lunediScelto = ref(null)

  const giorno = computed(() => giornoScelto.value ?? oggi.value)
  const lunedi = computed(() => lunediScelto.value ?? lunediDi(oggi.value))
  const giorni = computed(() => giorniDa(lunedi.value, 7))

  // Le scelte dell'ultima lettura riuscita: ci si torna se la prossima fallisce.
  const SCELTE = { vista, fascia, limite, giornoScelto, lunediScelto }
  const fotografa = () => Object.fromEntries(Object.entries(SCELTE).map(([k, r]) => [k, r.value]))
  let lette = fotografa()

  async function carica() {
    const mia = versione.tag()
    oggi.value = oggiAziendaleString()
    // La data va avanti col pannello aperto. La settimana scelta che diventa la
    // corrente torna a seguirla; un giorno rimasto fuori da quella a video non
    // si guarda piu': le sue voci non si leggono, e sembrerebbe vuoto.
    if (lunediScelto.value === lunediDi(oggi.value)) lunediScelto.value = null
    if (!giorni.value.includes(giorno.value)) giornoScelto.value = null
    loading.value = true
    try {
      const [elenco, giorniLetti, eventiLetti] = await Promise.all([
        getAgenda({
          vista: vista.value,
          ...(fascia.value ? { fascia: fascia.value } : {}),
          limit: limite.value,
          offset: 0,
        }),
        getAgenda({
          vista: vista.value, dal: giorni.value[0], al: giorni.value[6], limit: TETTO_AGENDA, offset: 0,
        }),
        getEventiAgenda({ vista: vista.value, dal: giorni.value[0], al: giorni.value[6] }),
      ])
      if (!versione.isCurrent(mia)) return
      agenda.value = elenco.data.data
      settimana.value = giorniLetti.data.data
      eventi.value = eventiLetti.data.data.results
      // Le scelte di adesso, non quelle della partenza: un giorno si sceglie
      // anche mentre si legge (`scegliGiorno`), senza una lettura sua.
      lette = fotografa()
      erroreLettura.value = false
    } catch {
      if (!versione.isCurrent(mia)) return
      erroreLettura.value = true
      for (const [k, r] of Object.entries(SCELTE)) r.value = lette[k]
    } finally {
      if (versione.isCurrent(mia)) loading.value = false
    }
  }

  function cambiaVista(nuova) {
    vista.value = nuova
    limite.value = PASSO_AGENDA
    return carica()
  }

  function mostraAltre() {
    limite.value = Math.min(limite.value + PASSO_AGENDA, TETTO_AGENDA)
    return carica()
  }

  // Scopo: l'elenco di una sola fascia; la stessa fascia due volte torna al giorno.
  function scegliFascia(nuova) {
    fascia.value = fascia.value === nuova ? null : nuova
    limite.value = PASSO_AGENDA
    return carica()
  }

  // Scopo: un giorno della settimana a video. La settimana e' gia' letta: si
  //        rilegge solo se si lascia l'elenco di una fascia.
  function scegliGiorno(iso) {
    giornoScelto.value = iso === oggi.value ? null : iso
    if (fascia.value) return scegliFascia(null)
    // Una scelta senza lettura vale subito come «letta»: un aggiornamento di
    // sfondo che fallisce non deve riportare al giorno di prima. Non se la
    // settimana a video e' ancora da leggere: fallita, si torna a tutte e due.
    if (lette.lunediScelto === lunediScelto.value) lette = { ...lette, giornoScelto: giornoScelto.value }
  }

  // Scopo: la settimana prima (-1) o dopo (+1), sul suo lunedi'; 0 = oggi.
  function spostaSettimana(verso) {
    const nuovo = verso ? piuGiorni(lunedi.value, 7 * verso) : lunediDi(oggi.value)
    const corrente = nuovo === lunediDi(oggi.value)
    lunediScelto.value = corrente ? null : nuovo
    giornoScelto.value = corrente ? null : nuovo
    fascia.value = null
    limite.value = PASSO_AGENDA
    return carica()
  }

  // ── Il calendario (`AgendaView`) ──────────────────────────────────────────
  // Che cosa guarda. Sta qui perche' lo sceglie anche il pannello, aprendolo sul
  // suo giorno. `giorno` vuoto = oggi, come sopra.
  const calendario = ref({ ...CALENDARIO_DI_PARTENZA })
  function vaiNelCalendario(scelta) {
    calendario.value = { ...calendario.value, ...scelta }
  }

  // ── Dove e come si mostra ─────────────────────────────────────────────────
  // ⭐ Accanto alla pagina solo se c'e' posto: sotto la soglia della vista
  //    divisa, o con due schede affiancate, il pannello e' un drawer che si apre
  //    dalla topbar.
  const affiancata = computed(() =>
    useUiStore().windowWidth >= BREAKPOINTS.DESKTOP_SPLIT && !useTabsStore().isSplit)
  const drawerVisibile = ref(false)

  // Un ricordo per luogo (home, altre pagine, calendario): cambiando pagina il
  // pannello segue il ricordo della pagina d'arrivo.
  const apertura = ref({ ...APERTURA_DI_PARTENZA })
  const chiaveApertura = () => userScopedKey(STORAGE_KEYS.AGENDA_APERTA, useUiStore().currentUserId)

  function leggiApertura() {
    let salvata = null
    try {
      salvata = JSON.parse(local.get(chiaveApertura()) ?? 'null')
    } catch {
      // Un valore illeggibile vale come nessuna scelta.
    }
    apertura.value = { ...APERTURA_DI_PARTENZA, ...salvata }
  }

  function apri(dove, aperta) {
    apertura.value = { ...apertura.value, [dove]: aperta }
    local.set(chiaveApertura(), JSON.stringify(apertura.value))
  }

  // Scopo: quante voci ha una fascia, dai conteggi.
  function numeroDi(quale) {
    return agenda.value?.conteggi.find(c => c.fascia === quale)?.numero ?? 0
  }

  function clearUserState() {
    versione.invalidate()
    agenda.value = null
    settimana.value = { count: 0, results: [] }
    eventi.value = []
    erroreLettura.value = false
    loading.value = false
    vista.value = VISTA_AGENDA.PERSONALE
    fascia.value = null
    limite.value = PASSO_AGENDA
    giornoScelto.value = null
    lunediScelto.value = null
    lette = fotografa()
    calendario.value = { ...CALENDARIO_DI_PARTENZA }
    drawerVisibile.value = false
    apertura.value = { ...APERTURA_DI_PARTENZA }
  }

  return {
    agenda, settimana, eventi, erroreLettura, loading,
    oggi, vista, fascia, limite, giorno, giorni,
    carica, cambiaVista, mostraAltre, scegliFascia, scegliGiorno, spostaSettimana, numeroDi,
    calendario, vaiNelCalendario,
    affiancata, drawerVisibile, apertura, leggiApertura, apri,
    clearUserState,
  }
}, { userScoped: true })
