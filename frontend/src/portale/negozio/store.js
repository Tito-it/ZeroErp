// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: lo stato del negozio per chi e' entrato: le forniture fra cui
//        scegliere, quella scelta, il suo carrello
//        (brief-fe-negozio-interfaccia §2.2).
// Note: ⭐ Il carrello e' quello che rende il backend: ogni scrittura lo
//       restituisce riletto, e qui non si aggiorna niente a mano.
//       ⚠️ Le scritture vanno IN FILA. Due tocchi veloci sul «+» sono due PUT
//       con la quantita' finale: in parallelo la prima risposta arrivata per
//       ultima riporterebbe a video il carrello di prima.
//       ⛔ Una risposta di una fornitura che non e' piu' quella scelta si butta.
// ------------------------------------------------------------
import { computed, ref } from 'vue'
import { defineStore } from 'pinia'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { session, STORAGE_KEYS } from '../../core/storage'
import { extractApiErrorCode } from '../../core/utils/apiError'
import {
  chiediPrezzo as apiChiediPrezzo,
  confermaCarrello,
  getCarrello,
  listClientiNegozio,
  mettiNelCarrello,
  scegliConsegna as apiScegliConsegna,
} from './api'
import { quantitaPulita } from './formato'

// I rifiuti della conferma che dicono «cio' che vedevi non vale piu'».
const CODICI_DA_RILEGGERE = new Set(['E_SHOP_CARRELLO_CAMBIATO', 'E_SHOP_TOTALE_CAMBIATO'])

export const useNegozioStore = defineStore('negozio', () => {
  const lettura = useApiHandler()
  const scrittura = useApiHandler()
  const invio = useApiHandler()

  // null = non ancora lette.
  const clienti = ref(null)
  const clienteId = ref(null)
  const carrello = ref(null)
  // Il rifiuto dell'ultima conferma: { messaggio, soluzione }.
  const rifiuto = ref(null)
  // riga_id → il prezzo di prima, per le righe il cui prezzo e' cambiato.
  const prezziDiPrima = ref({})
  // Quante barre d'azione sono a video (`BarraAzione`): prendono il posto
  // della navigazione in basso.
  const barreAzione = ref(0)
  const scritture = ref(0)

  const cliente = computed(() => clienti.value?.find((c) => c.cliente_id === clienteId.value) ?? null)
  const ivaInclusa = computed(() => cliente.value?.prezzi_iva_inclusa === true)
  const righe = computed(() => carrello.value?.righe ?? [])
  // Prima di leggere il carrello, il numero lo dice l'elenco delle forniture.
  const numeroRighe = computed(() =>
    carrello.value ? righe.value.length : (cliente.value?.righe_carrello ?? 0)
  )
  const inScrittura = computed(() => scritture.value > 0)

  let coda = Promise.resolve()

  function rigaDi(articoloId) {
    return righe.value.find((r) => r.articolo_id === articoloId) ?? null
  }

  // Scopo: legge le forniture col negozio. Con una sola non c'e' da scegliere;
  //        con piu' d'una vale quella della scheda del browser, se c'e' ancora.
  async function caricaClienti() {
    const dati = await lettura.execute(() => listClientiNegozio())
    if (dati === null) return false
    clienti.value = dati.results
    if (cliente.value) return true
    const salvato = Number(session.get(STORAGE_KEYS.NEGOZIO_FORNITURA))
    const scelta = dati.results.length === 1
      ? dati.results[0]
      : dati.results.find((c) => c.cliente_id === salvato)
    if (scelta) scegliCliente(scelta.cliente_id)
    else clienteId.value = null
    return true
  }

  function scegliCliente(id) {
    if (id !== clienteId.value) {
      carrello.value = null
      dimenticaRifiuto()
    }
    clienteId.value = id
    session.set(STORAGE_KEYS.NEGOZIO_FORNITURA, id)
  }

  function dimenticaRifiuto() {
    rifiuto.value = null
    prezziDiPrima.value = {}
  }

  // Scopo: mette a video un carrello, se e' ancora quello della fornitura scelta.
  function adotta(dati, id) {
    if (dati === null || id !== clienteId.value) return false
    carrello.value = dati
    return true
  }

  // ⚠️ In fila con le scritture: letto in mezzo, tornerebbe a video il carrello
  //    di prima dell'ultima.
  function caricaCarrello() {
    const id = clienteId.value
    const esito = coda.then(async () => adotta(await lettura.execute(() => getCarrello(id)), id))
    coda = esito.catch(() => {})
    return esito
  }

  // Scopo: finisce quando sono finite le letture e le scritture gia' chieste.
  const attendiCarrello = () => coda

  // Scopo: una scrittura del carrello, dopo quelle gia' chieste. `fai` riceve
  //        la fornitura e parte quando tocca a lei: legge il carrello di allora.
  // ⛔ Senza un carrello letto non si scrive: la quantita' che parte e' quella
  //    FINALE, e «uno in piu'» su una riga che non si vede la porterebbe a uno.
  function scrivi(fai) {
    const id = clienteId.value
    scritture.value++
    const esito = coda.then(async () => {
      try {
        if (id !== clienteId.value) return false
        if (!carrello.value && !adotta(await lettura.execute(() => getCarrello(id)), id)) return false
        const fatto = adotta(await scrittura.execute(() => fai(id)), id)
        if (fatto) dimenticaRifiuto()
        return fatto
      } finally {
        scritture.value--
      }
    })
    coda = esito.catch(() => {})
    return esito
  }

  // Scopo: porta un articolo a quella quantita' (zero lo toglie).
  function metti(articoloId, quantita, uomId) {
    return scrivi((id) => mettiNelCarrello(id, articoloId, { quantita, uom_id: uomId }))
  }

  // Scopo: un passo in piu' dal catalogo: il passo dell'unita', o uno.
  //        ⚠️ Se l'articolo e' gia' nel carrello resta nella SUA unita', col suo
  //        passo: con quella del catalogo due scatole diventerebbero tre pezzi.
  function aggiungiUno(articolo) {
    return scrivi((id) => {
      const riga = rigaDi(articolo.articolo_id)
      return mettiNelCarrello(id, articolo.articolo_id, riga
        ? { quantita: quantitaPulita(Number(riga.quantita) + (Number(riga.passo) || 1)), uom_id: riga.uom_id }
        : { quantita: Number(articolo.passo) || 1, uom_id: articolo.uom_id })
    })
  }

  function scegliConsegna(indirizzo) {
    return scrivi((id) => apiScegliConsegna(id, {
      origine: indirizzo.origine, indirizzo_id: indirizzo.indirizzo_id,
    }))
  }

  function chiediPrezzo(rigaId) {
    return scrivi((id) => apiChiediPrezzo(id, rigaId))
  }

  // Scopo: conferma cio' che e' a video e rende l'ordine nato, o null. Se nel
  //        frattempo qualcosa e' cambiato il carrello si rilegge, e la scelta
  //        torna al cliente: ⛔ non si riprova da soli coi valori nuovi.
  async function conferma() {
    await coda
    const id = clienteId.value
    const visto = carrello.value
    if (!visto?.carrello_id) return null
    dimenticaRifiuto()
    let codice = null
    const ordine = await invio.execute(
      () => confermaCarrello(id, {
        carrello_id: visto.carrello_id,
        versione: visto.versione,
        totale_visto: visto.totale_con_iva,
      }).catch((err) => {
        codice = extractApiErrorCode(err)
        throw err
      }),
      { silent: true },
    )
    if (ordine !== null) {
      carrello.value = null
      await caricaCarrello()
      return ordine
    }
    const esito = {
      codice, messaggio: invio.messaggioErrore.value, soluzione: invio.soluzione.value,
    }
    if (CODICI_DA_RILEGGERE.has(codice)) {
      await caricaCarrello()
      prezziDiPrima.value = prezziCambiati(visto.righe, righe.value)
    }
    rifiuto.value = esito
    return null
  }

  function clearUserState() {
    session.remove(STORAGE_KEYS.NEGOZIO_FORNITURA)
    clienti.value = null
    clienteId.value = null
    carrello.value = null
    dimenticaRifiuto()
  }

  return {
    clienti, clienteId, cliente, carrello, righe, numeroRighe, ivaInclusa, rifiuto,
    prezziDiPrima, barreAzione, inScrittura,
    inLettura: lettura.loading, inConferma: invio.loading,
    rigaDi, caricaClienti, scegliCliente, caricaCarrello, attendiCarrello, metti, aggiungiUno,
    scegliConsegna, chiediPrezzo, conferma, clearUserState,
  }
}, { userScoped: true })

// Scopo: le righe, uguali per articolo, unita' e quantita', il cui prezzo non e'
//        piu' quello di prima. Solo un confronto: nessun prezzo si calcola.
export function prezziCambiati(prima, adesso) {
  const cambiati = {}
  for (const riga of adesso) {
    const vecchia = prima.find((r) => r.riga_id === riga.riga_id)
    if (!vecchia || vecchia.uom_id !== riga.uom_id || vecchia.imponibile == null) continue
    if (vecchia.imponibile !== riga.imponibile || vecchia.prezzo_con_iva !== riga.prezzo_con_iva) {
      cambiati[riga.riga_id] = {
        imponibile: vecchia.imponibile, prezzo_con_iva: vecchia.prezzo_con_iva,
      }
    }
  }
  return cambiati
}
