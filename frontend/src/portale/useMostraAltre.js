// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: building block «Mostra altre»: l'elenco dell'area clienti che si
//        allunga in fondo, a finestre (`limit`/`offset`), e che al ritorno
//        riprende da dov'era. Estratto il 2027-01-02 alla terza copia (regola
//        del 2, ok Tid): catalogo, ordini, fatture.
//
// Che cosa fa:
//   - legge la finestra dopo le righe a video e le accoda; `ricarica()` riparte
//     dalla prima (cambio di filtro);
//   - butta la risposta partita coi filtri di prima (`useFetchVersion`);
//   - ⭐ RICORDA LA POSIZIONE: quante righe erano a video, con quali filtri e
//     a che altezza era la pagina. `avvia()`, la prima lettura, le rimette.
//
// Dove sta il ricordo: nella VOCE DI CRONOLOGIA del browser (`history.state`,
// sotto `mostraAltre.<chiave>`), non in memoria ne' in uno store.
//   - Chi torna con «indietro» (il tasto del browser, il gesto del telefono,
//     `TornaIndietro`) rientra nella stessa voce e ritrova l'elenco com'era.
//   - Chi entra dal menu apre una voce nuova e parte dall'inizio.
//   - ⛔ Chi RICARICA la pagina parte dall'inizio (Tid, 2027-01-02): la voce di
//     cronologia sopravvive alla ricarica, e con tutte le righe gia' a video
//     «Mostra altre» non c'e' piu' e l'elenco non sembra a pagine.
//   - Non ricorda RIGHE, solo quante erano: al ritorno si rileggono, e un
//     pagamento arrivato nel frattempo si vede. Niente dati del cliente
//     restano in giro al logout.
//
// ⚠️ I filtri del ricordo valgono solo se sono quelli con cui si rilegge: chi
//    li tiene nell'indirizzo (catalogo) li ha gia'; chi li tiene nel
//    componente (ordini, fatture) li rimette con `riprendi`. Filtri diversi =
//    il numero di righe non dice piu' niente, e si parte dall'inizio.
// ⚠️ L'altezza si scrive uscendo dalla pagina verso una pagina nuova. Uscendo
//    con «indietro»/«avanti» il browser ha gia' cambiato voce quando il
//    componente lo viene a sapere: li' non si scrive (finirebbe nella voce
//    sbagliata), e al rientro tornano le righe ma non l'altezza.
//
// Uso:
//   const elenco = useMostraAltre({
//     chiave: 'fatture',
//     perVolta: 20,
//     leggi: (params) => listFatture(params),      // {...filtri, limit, offset}
//     filtri: () => ({ ...filtri }),               // oggetto piano
//     riprendi: (ricordati) => Object.assign(filtri, ricordati),   // facoltativo
//   })
//   onMounted(elenco.avvia)
//   // elenco.righe, elenco.totale (null = non letto o lettura fallita),
//   // elenco.fallito, elenco.loading, elenco.carica(), elenco.ricarica()
//
// Spec: `useMostraAltre.spec.js`.
// ------------------------------------------------------------
import { nextTick, ref } from 'vue'
import { onBeforeRouteLeave } from 'vue-router'
import { useApiHandler } from '../core/composables/useApiHandler'
import { useFetchVersion } from '../core/composables/useFetchVersion'

// Il tetto di righe per pagina del backend (`MAX_LIMIT` in
// `backend/apps/core/api/constants.py`): oltre risponde 400. Un ricordo piu'
// lungo si rilegge a finestre.
export const FINESTRA_MASSIMA = 200

const CASA = 'mostraAltre'

const uguali = (a, b) => JSON.stringify(a ?? {}) === JSON.stringify(b ?? {})

// La pagina e' stata ricaricata su QUESTO indirizzo, e questa e' la prima
// lettura da allora. Vale una volta: dopo, un ritorno dal dettaglio e' un
// ritorno. Ricaricando il dettaglio e tornando all'elenco l'indirizzo non e'
// quello della ricarica, e il ricordo vale.
let primaLettura = true
function paginaRicaricata() {
  if (!primaLettura) return false
  primaLettura = false
  const arrivo = globalThis.performance?.getEntriesByType?.('navigation')?.[0]
  return arrivo?.type === 'reload' && arrivo.name === globalThis.location?.href
}

function leggiRicordo(chiave) {
  return globalThis.history?.state?.[CASA]?.[chiave] ?? null
}

// ⛔ Si aggiunge allo stato che c'e': li' vue-router tiene i suoi dati.
function scriviRicordo(chiave, ricordo) {
  const storia = globalThis.history
  if (!storia?.replaceState) return
  const stato = storia.state ?? {}
  storia.replaceState({ ...stato, [CASA]: { ...stato[CASA], [chiave]: ricordo } }, '')
}

export function useMostraAltre({ chiave, perVolta, leggi, filtri = () => ({}), riprendi = null }) {
  const { execute, loading } = useApiHandler()
  const versione = useFetchVersion()
  const righe = ref([])
  // null = non ancora lette, o lettura non riuscita.
  const totale = ref(null)
  // L'ultima lettura non e' riuscita (anche un «Mostra altre»: le righe restano).
  const fallito = ref(false)

  // Scopo: legge dopo le righe a video; `daCapo` riparte dalla prima.
  //        `quante` e' quante righe servono (al ritorno, quelle di prima).
  async function carica({ daCapo = false, quante = perVolta } = {}) {
    const giro = versione.tag()
    const conFiltri = { ...filtri() }
    const prima = daCapo ? [] : righe.value
    fallito.value = false
    let lette = []
    let conta = null
    while (lette.length < quante) {
      const finestra = {
        limit: Math.min(quante - lette.length, FINESTRA_MASSIMA),
        offset: prima.length + lette.length,
      }
      const dati = await execute(() => leggi({ ...conFiltri, ...finestra }))
      // ⚠️ Una risposta partita coi filtri di prima si butta.
      if (!versione.isCurrent(giro)) return false
      if (dati === null) {
        fallito.value = true
        // Le righe del filtro di prima sembrerebbero la risposta a quello nuovo.
        if (daCapo) { righe.value = []; totale.value = null }
        return false
      }
      lette = [...lette, ...dati.results]
      conta = dati.count
      // Una finestra tornata corta e' la fine dell'elenco, qualunque cosa dica
      // il conto: non si richiede ancora.
      if (dati.results.length < finestra.limit || prima.length + lette.length >= conta) break
    }
    righe.value = [...prima, ...lette]
    totale.value = conta
    scriviRicordo(chiave, { righe: righe.value.length, filtri: conFiltri })
    return true
  }

  const ricarica = () => carica({ daCapo: true })

  // Scopo: la prima lettura. Con un ricordo in questa voce di cronologia
  //        rimette filtri, righe e altezza; senza, o dopo una ricarica della
  //        pagina, parte dall'inizio.
  async function avvia() {
    const ricordo = paginaRicaricata() ? null : leggiRicordo(chiave)
    if (ricordo?.filtri) riprendi?.(ricordo.filtri)
    const stessi = ricordo !== null && uguali(ricordo.filtri, filtri())
    const quante = stessi ? Math.max(Number(ricordo.righe) || 0, perVolta) : perVolta
    const letto = await carica({ daCapo: true, quante })
    if (!letto || !stessi || ricordo.altezza == null) return
    await nextTick()
    globalThis.scrollTo?.({ top: ricordo.altezza })
  }

  onBeforeRouteLeave((_verso, da) => {
    const ricordo = leggiRicordo(chiave)
    // Solo se la voce di cronologia e' ancora quella di questa pagina.
    if (ricordo === null || globalThis.history.state?.current !== da.fullPath) return
    scriviRicordo(chiave, { ...ricordo, altezza: globalThis.scrollY ?? 0 })
  })

  return { righe, totale, fallito, loading, carica, ricarica, avvia }
}
