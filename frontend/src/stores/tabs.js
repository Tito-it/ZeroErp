// Scopo: gestione content tabs tipo browser — apertura, chiusura, stato dirty, persistenza, split view
//
// ⭐ LA SCHEDA SI RICONOSCE DAL SUO `id`, il percorso e' un suo attributo
//    (brief-fe-content-tab-piu-schede-stessa-pagina, giro 1, 2026-12-07).
//    Fino a quel giorno l'identita' era il percorso: modifiche non salvate,
//    etichetta, persistenza e chiave della cache delle viste. Due schede della
//    stessa pagina avrebbero condiviso il pallino, la conferma di chiusura e
//    la vista. Ora tutto cio' che e' DELLA SCHEDA si lega all'id; il percorso
//    serve solo a trovare la scheda di una navigazione (`openTab`).
import { defineStore } from 'pinia'
import { ref, computed, toRaw, watch } from 'vue'
import { TABS } from '../core/constants'
import { session, STORAGE_KEYS } from '../core/storage'
import { DOMAIN_MENUS, flattenMenu, resolveTabIcon } from '../core/navigation'
import { creaSegnale } from '../core/segnale'

let idCounter = 0

function generateId() {
  return `tab-${Date.now()}-${++idCounter}`
}

// Scopo: questa rotta apre una scheda? La regola e' una sola: la applica il
//        guard del router (che apre le schede) e la legge `AppLayout` (che
//        cerca la scheda della rotta a video). Home e pagine d'errore no, e
//        nemmeno l'area clienti: il suo layout le schede non le ha
//        (`meta.senzaSchede`, sulla rotta madre).
export function rottaApreScheda(rotta) {
  const domain = rotta?.meta?.domain
  return Boolean(domain) && domain !== 'home' && !rotta.meta.senzaSchede
    && rotta.name !== 'forbidden' && rotta.name !== 'not-found'
}

// ⭐ IL CAMBIO DI SCHEDA, come segnale. Fra due schede della STESSA pagina il
//    percorso non cambia e il router non vede niente. Il segnale si alza a ogni cambio
//    della scheda attiva, comunque avvenga (clic, tasti, chiusura, guard), con
//    `(nuovoId, vecchioId)`. Lo ascolta `router/navigazioneDrawer.js`: dal
//    giro 4 (D4) chiude solo i drawer fuori da ogni scheda, quelli delle
//    schede si nascondono da se' (`AppDrawer`).
export const cambioScheda = creaSegnale('cambio scheda')

// ⭐ L'INTENZIONE DI CHI NAVIGA (giro 3 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, 2026-12-07, §5.2). Per il guard un clic dal menu, un
//    Ctrl+clic e un link sono lo stesso `router.push`, mentre D3 e D6 li
//    trattano in tre modi: chi clicca il menu DICHIARA l'intenzione prima di
//    navigare, il guard la legge (e resta l'unico che apre le schede).
//    Senza intenzione vale il link: con la query una scheda nuova (D6, D13),
//    senza la scheda gia' aperta della pagina.
export const INTENZIONE = Object.freeze({
  // Dal menu: se la pagina e' gia' aperta, la dialog di scelta (D3).
  MENU: 'menu',
  // Ctrl+clic o clic centrale: una scheda nuova, senza dialog (D3).
  NUOVA: 'nuova',
})

export const useTabsStore = defineStore('tabs', () => {
  const tabs = ref([])
  const activeTabId = ref(null)

  // ⭐ OLTRE IL LIMITE L'OPERATORE SCEGLIE COSA CHIUDERE (Tid, 2026-11-29):
  //    la dialog elenca le schede aperte con le spunte, e propone la PIU'
  //    VECCHIA, cioe' la prima in fila (le schede non si riordinano). Se ne
  //    spunta piu' d'una, si libera piu' posto; «Annulla» non chiude niente e
  //    lo lascia dov'era.
  //    Fino a quel giorno si sostituiva l'ultima in fila, con un si'/no
  //    (2026-09-30): l'operatore che voleva chiuderne un'altra doveva
  //    annullare, chiuderla a mano e ripetere il clic. Ancora prima,
  //    l'undicesima era bloccata con un toast.
  //    La domanda la pone il guard del router (l'unico che apre le schede);
  //    la dialog la mostra ContentTabs, perche' il guard non ha un
  //    componente in cui aprirla: qui sta solo la richiesta in attesa,
  //    `{ proposta, rispondi }`.
  const richiestaChiusura = ref(null)

  // ⭐ LA SCELTA FRA LE SCHEDE DI UNA PAGINA (§5.2): dal menu, con la pagina
  //    gia' aperta, l'operatore sceglie una scheda o «Apri nuova scheda». Come
  //    `richiestaChiusura`: la chiede il guard, la mostra `SceltaSchedaDialog`
  //    (montata da ContentTabs). `{ pagina, rispondi }`.
  const richiestaScelta = ref(null)

  // L'intenzione dichiarata da chi naviga (`INTENZIONE`), per un percorso:
  // la legge, una volta, il guard della navigazione verso quel percorso.
  let intenzione = null

  // Chi ha modifiche non salvate, per tab: id → insieme delle sorgenti
  // (drawer) sporche. Una tab e' sporca finche' ALMENO UNA sua sorgente lo e':
  // con un flag solo, il primo drawer che salva lo abbasserebbe anche per
  // l'altro ancora aperto con le sue modifiche.
  const sorgentiSporche = new Map()

  // --- Split view state ---
  const pinnedTabId = ref(null)

  // Tab attiva corrente
  const activeTab = computed(() =>
    tabs.value.find(t => t.id === activeTabId.value) || null
  )

  // Il segnale del cambio di scheda (vedi `cambioScheda`). `sync`: chi
  // ascolta lo riceve nel momento del cambio, prima che la vista nuova si
  // renda — un drawer della scheda lasciata non deve comparire sopra l'altra.
  watch(activeTabId, (nuovo, vecchio) => cambioScheda.emetti(nuovo, vecchio), { flush: 'sync' })

  // Tab pinnata nel pannello secondario (split view)
  const pinnedTab = computed(() =>
    tabs.value.find(t => t.id === pinnedTabId.value) || null
  )

  // Split attivo (derivato: pinnedTabId presente e tab ancora esistente)
  const isSplit = computed(() => pinnedTab.value !== null)

  // Tab disponibili per il popover "Affianca" (tutte tranne l'attiva)
  const splittableTabs = computed(() =>
    tabs.value.filter(t => t.id !== activeTabId.value)
  )

  function inferMenuKey(domain, path) {
    if (!domain || !DOMAIN_MENUS[domain]) return null
    return flattenMenu(DOMAIN_MENUS[domain])
      .find(item => item.to === path)?.key || null
  }

  function resolveCurrentIcon(domain, menuKey, path, fallback = null) {
    const resolvedMenuKey = menuKey || inferMenuKey(domain, path)
    return resolveTabIcon({ domain, menuKey: resolvedMenuKey }) || fallback || null
  }

  // Scopo: le schede aperte su un percorso, nell'ordine della fila.
  function schedeDelPercorso(path) {
    return tabs.value.filter(t => t.path === path)
  }

  // Scopo: LA scheda di un percorso: l'attiva se e' gia' su quel percorso
  //        (chi ha attivato una scheda e poi naviga verso il suo percorso, o
  //        una pagina che ripulisce la propria query), altrimenti la prima in
  //        fila. Con piu' schede della stessa pagina la scelta fra le altre la
  //        fa chi naviga, attivando prima la scheda (ContentTabs, le
  //        scorciatoie). La leggono il guard (`openTab`), `AppLayout` (quale
  //        vista rendere) e i drawer nati fuori da una scheda.
  // ⭐ `preferitaId`: la scheda da tenere se l'attiva non e' su quel percorso
  //    e lei si'. E' la vista gia' a video di `AppLayout`: fra il clic su
  //    un'altra scheda (l'attiva cambia subito) e l'arrivo della rotta, la
  //    vista resta quella di prima. Senza, lasciando la SECONDA di due schede
  //    della stessa pagina, per un istante si attiverebbe la prima.
  function schedaDellaRotta(path, preferitaId = null) {
    if (activeTab.value?.path === path) return activeTab.value
    if (preferitaId) {
      const preferita = tabs.value.find(t => t.id === preferitaId && t.path === path)
      if (preferita) return preferita
    }
    return tabs.value.find(t => t.path === path) || null
  }

  // Apre una tab (o attiva quella esistente per la stessa route)
  // ⭐ `rotta` e' il NOME della rotta: dice di quale pagina e' la scheda
  //    (due rotte che condividono una vista sono due pagine). Lo legge
  //    `storeDellaScheda` per gli ultimi filtri della pagina (D8 del brief
  //    brief-fe-content-tab-piu-schede-stessa-pagina, giro 2, 2026-12-07).
  // ⭐ `nuova`: una scheda in piu' della pagina anche se e' gia' aperta (solo
  //    il guard la chiede, per le pagine col flag `meta.piuSchede`).
  function openTab({ path, rotta, label, domain, menuKey, icon, nuova = false }) {
    const existing = nuova ? null : schedaDellaRotta(path)
    if (existing) {
      let changed = false
      if (!existing.rotta && rotta) {
        existing.rotta = rotta
        changed = true
      }
      existing.domain = existing.domain || domain || null
      existing.menuKey = existing.menuKey || menuKey || inferMenuKey(existing.domain, path)
      const currentIcon = icon || resolveCurrentIcon(existing.domain, existing.menuKey, path, existing.icon)
      if (currentIcon && existing.icon !== currentIcon) {
        existing.icon = currentIcon
        changed = true
      }
      // Se la tab esistente e' quella pinnata nello split, chiudi lo split prima di attivarla
      if (isSplit.value && existing.id === pinnedTabId.value) {
        pinnedTabId.value = null
        changed = true
      }
      if (activeTabId.value !== existing.id) {
        activeTabId.value = existing.id
        changed = true
      }
      if (changed) persistTabs()
      return existing
    }
    // ⛔ Oltre il limite non si apre: chi arriva qui senza essere passato da
    //    `serveFarePosto` + `chiediSchedeDaChiudere` ha saltato la scelta.
    if (tabs.value.length >= TABS.MAX_OPEN) return null
    const tab = {
      id: generateId(),
      path,
      rotta: rotta || null,
      numero: numeroLibero(path),
      label: label || path.split('/').pop() || 'Pagina',
      domain: domain || null,
      menuKey: menuKey || inferMenuKey(domain, path),
      icon: icon || resolveCurrentIcon(domain, menuKey, path),
      dirty: false,
      contextAware: false,
      customLabel: false
    }
    tabs.value.push(tab)
    activeTabId.value = tab.id
    persistTabs()
    return tab
  }

  // ⭐ IL NUMERO DELLA SCHEDA NELLA SUA PAGINA (D5): «Preventivi (2)». Il
  //    piu' piccolo libero fra le schede aperte dello stesso percorso, e si
  //    tiene: chiusa la prima, la seconda resta «(2)». La prima e' 1 e a video
  //    non ha numero (`resolveTabDisplayLabel`).
  function numeroLibero(path) {
    const usati = new Set(schedeDelPercorso(path).map(t => t.numero ?? 1))
    let n = 1
    while (usati.has(n)) n += 1
    return n
  }

  // Scopo: aprire `path` chiede di far posto? No se la scheda c'e' gia' (si
  //        riattiva) o se c'e' ancora posto. Con `nuova` la scheda si apre
  //        comunque, quindi conta solo il posto.
  function serveFarePosto(path, { nuova = false } = {}) {
    if (!nuova && tabs.value.some(t => t.path === path)) return false
    return tabs.value.length >= TABS.MAX_OPEN
  }

  // Scopo: chi naviga dichiara la sua intenzione (`INTENZIONE`) per `path`,
  //        subito prima del `router.push`.
  function dichiaraIntenzione(path, tipo) {
    intenzione = { path, tipo }
  }

  // Scopo: il guard legge l'intenzione della navigazione verso `path`, e la
  //        consuma comunque: un'intenzione rimasta appesa (navigazione
  //        rifiutata prima di arrivare qui) non deve valere per la prossima.
  function prendiIntenzione(path) {
    const letta = intenzione
    intenzione = null
    return letta?.path === path ? letta.tipo : null
  }

  // Scopo: chiede a chi mostra la dialog (SceltaSchedaDialog) dove andare
  //        fra le schede di `pagina` (un percorso). Risponde `{ vai: id }`
  //        (una scheda ancora aperta), `{ nuova: true }` o `null` (Annulla).
  //        Una richiesta ancora aperta quando ne arriva un'altra risponde null.
  function chiediSceltaScheda(pagina) {
    richiestaScelta.value?.rispondi(null)
    return new Promise((resolve) => {
      const richiesta = {
        pagina,
        rispondi: (risposta) => {
          if (toRaw(richiestaScelta.value) === richiesta) richiestaScelta.value = null
          if (risposta?.nuova === true) return resolve({ nuova: true })
          const vai = risposta?.vai
          resolve(vai && tabs.value.some(t => t.id === vai) ? { vai } : null)
        },
      }
      richiestaScelta.value = richiesta
    })
  }

  // Scopo: chiede a chi mostra la dialog (ContentTabs) quali schede chiudere,
  //        proponendo la piu' vecchia, e risponde con i loro id — `null` se
  //        l'operatore rinuncia. Si risponde solo con id di schede APERTE: un
  //        id che non c'e' piu' non libera posto. Una richiesta ancora aperta
  //        quando ne arriva un'altra e' una navigazione abbandonata: risponde
  //        null, o la sua promessa resterebbe appesa per sempre.
  // ⭐ `pagina` (un percorso, D10): chi apre una pagina che e' gia' aperta.
  //    La dialog mostra le sue schede col riassunto dei filtri e l'azione «vai
  //    a questa scheda», che risponde `{ vai: id }` invece degli id da chiudere.
  function chiediSchedeDaChiudere({ pagina = null } = {}) {
    richiestaChiusura.value?.rispondi(null)
    return new Promise((resolve) => {
      const richiesta = {
        proposta: tabs.value[0]?.id ?? null,
        pagina,
        rispondi: (ids) => {
          // ⚠️ `toRaw`: il ref custodisce un PROXY reattivo, e `===` con
          //    l'oggetto originale e' sempre falso — la richiesta non si
          //    svuoterebbe mai.
          if (toRaw(richiestaChiusura.value) === richiesta) richiestaChiusura.value = null
          const vai = ids?.vai
          if (vai) return resolve(tabs.value.some(t => t.id === vai) ? { vai } : null)
          const aperte = Array.isArray(ids)
            ? ids.filter(id => tabs.value.some(t => t.id === id))
            : []
          resolve(aperte.length > 0 ? aperte : null)
        },
      }
      richiestaChiusura.value = richiesta
    })
  }

  // Rimuove una tab per id (senza conferma dirty — la conferma la gestisce il componente)
  function removeTab(tabId) {
    const idx = tabs.value.findIndex(t => t.id === tabId)
    if (idx === -1) return
    // Se la tab rimossa e' quella pinnata nello split, chiudi lo split (senza doppio persist)
    if (pinnedTabId.value === tabId) {
      pinnedTabId.value = null
    }
    sorgentiSporche.delete(tabId)
    tabs.value.splice(idx, 1)
    // Se era la tab attiva, attiva la piu' vicina
    if (activeTabId.value === tabId) {
      const next = tabs.value[Math.min(idx, tabs.value.length - 1)]
      activeTabId.value = next ? next.id : null
    }
    persistTabs()
  }

  // Attiva una tab specifica
  // ⚠️ Si salva anche l'attivazione: fino al 2026-12-07 si salvava solo
  //    quando cambiava altro, e dopo un ricaricamento la scheda attiva era
  //    quella dell'ultimo salvataggio, non quella a video.
  function activateTab(tabId) {
    const tab = tabs.value.find(t => t.id === tabId)
    if (!tab || activeTabId.value === tabId) return
    activeTabId.value = tabId
    persistTabs()
  }

  // Attiva la tab successiva (ciclica)
  function activateNextTab() {
    if (tabs.value.length <= 1) return
    const idx = tabs.value.findIndex(t => t.id === activeTabId.value)
    activateTab(tabs.value[(idx + 1) % tabs.value.length].id)
  }

  // Attiva la tab precedente (ciclica)
  function activatePrevTab() {
    if (tabs.value.length <= 1) return
    const idx = tabs.value.findIndex(t => t.id === activeTabId.value)
    activateTab(tabs.value[(idx - 1 + tabs.value.length) % tabs.value.length].id)
  }

  // Scopo: una sorgente (un drawer, via `useDrawerFormPreserve`) dice se ha
  //        modifiche non salvate; il flag `dirty` della tab ne e' la somma.
  //        Lo leggono il pallino di ContentTabs, la conferma di chiusura
  //        (`useConfirmCloseTab`) e l'avviso del cambio emittente.
  //        La scheda e' quella del drawer (`useSchedaId`), non il percorso:
  //        con due schede della stessa pagina il pallino finirebbe su tutte e
  //        due.
  function segnalaModifiche(tabId, sorgente, sporca) {
    const insieme = sorgentiSporche.get(tabId) ?? new Set()
    if (sporca) insieme.add(sorgente)
    else insieme.delete(sorgente)
    if (insieme.size) sorgentiSporche.set(tabId, insieme)
    else sorgentiSporche.delete(tabId)
    const tab = tabs.value.find(t => t.id === tabId)
    if (tab) tab.dirty = insieme.size > 0
  }

  // Aggiorna la label di una tab
  function updateLabel(tabId, newLabel) {
    const tab = tabs.value.find(t => t.id === tabId)
    if (tab) {
      tab.label = newLabel
      tab.customLabel = true
      persistTabs()
    }
  }

  // Segna una tab come context-aware
  function setContextAware(tabId, isAware) {
    const tab = tabs.value.find(t => t.id === tabId)
    if (tab) tab.contextAware = isAware
  }

  // Controlla se ci sono tab dirty
  function hasDirtyTabs() {
    return tabs.value.some(t => t.dirty)
  }

  // --- Split view methods ---

  // Pinna una tab nel pannello secondario read-only
  function pinTab(tabId) {
    const tab = tabs.value.find(t => t.id === tabId)
    if (!tab) return
    // Servono almeno 2 tab per lo split (una nel primario, una nel secondario)
    if (tabs.value.length < 2) return
    // Se si pinna la tab attiva, sposta il primario sulla prima tab disponibile
    if (tabId === activeTabId.value) {
      const other = tabs.value.find(t => t.id !== tabId)
      if (!other) return
      activeTabId.value = other.id
    }
    pinnedTabId.value = tabId
    persistTabs()
  }

  // Chiude lo split view
  function closeSplit() {
    pinnedTabId.value = null
    persistTabs()
  }

  // Scambia pannello primario e secondario
  function swapPanels() {
    if (!isSplit.value) return
    const prevActive = activeTabId.value
    activeTabId.value = pinnedTabId.value
    pinnedTabId.value = prevActive
    persistTabs()
  }

  // Persistenza in sessionStorage
  // ⭐ Scheda attiva e pinnata si salvano per POSIZIONE in fila, non per
  //    percorso (due schede possono averne uno solo) ne' per id (gli id si
  //    rigenerano a ogni ripristino).
  function persistTabs() {
    try {
      const data = tabs.value.map(t => ({
        path: t.path,
        rotta: t.rotta,
        numero: t.numero,
        label: t.label,
        domain: t.domain,
        menuKey: t.menuKey,
        icon: t.icon,
        customLabel: t.customLabel === true
      }))
      const posizione = (id) => tabs.value.findIndex(t => t.id === id)
      const payload = {
        tabs: data,
        activeIndex: activeTab.value ? posizione(activeTab.value.id) : null
      }
      // Salva stato split solo se attivo
      if (isSplit.value && pinnedTab.value) {
        payload.pinnedIndex = posizione(pinnedTab.value.id)
      }
      session.set(STORAGE_KEYS.OPEN_TABS, JSON.stringify(payload))
    } catch { /* sessionStorage pieno o non disponibile */ }
  }

  // Scopo: una scheda nuova da una voce salvata.
  function schedaDaSalvata(t) {
    const domain = t.domain || null
    const menuKey = t.menuKey || inferMenuKey(domain, t.path)
    return {
      id: generateId(),
      path: t.path,
      rotta: t.rotta || null,
      numero: Number.isInteger(t.numero) ? t.numero : 1,
      label: t.label || t.path.split('/').pop() || 'Pagina',
      domain,
      menuKey,
      icon: resolveCurrentIcon(domain, menuKey, t.path, t.icon),
      dirty: false,
      contextAware: false,
      customLabel: t.customLabel === true
    }
  }

  // Ripristina tab da sessionStorage (senza scrivere persistTabs ad ogni openTab)
  // ⭐ Si ripristina la FILA salvata, doppioni compresi e nello stesso ordine,
  //    con l'attiva e la pinnata per posizione.
  // ⭐ Lo chiama lo store alla sua nascita, PRIMA del guard del router (giro 1
  //    di brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-07). Il guard
  //    poi apre la scheda della rotta a video, e la trova fra le ripristinate
  //    (`schedaDellaRotta`: la salvata attiva, se e' sua).
  //    ⚠️ Fino a quel giorno lo chiamava `AppLayout` al montaggio, cioe' DOPO
  //    la prima navigazione: l'`openTab` del guard aveva gia' salvato una fila
  //    con la sola scheda a video, e dopo un ricaricamento le altre schede
  //    erano perse.
  function restoreTabs() {
    try {
      const raw = session.get(STORAGE_KEYS.OPEN_TABS)
      if (!raw) return
      const data = JSON.parse(raw)
      if (!Array.isArray(data.tabs)) return
      tabs.value = data.tabs
        .filter(t => t && typeof t.path === 'string')
        .slice(0, TABS.MAX_OPEN)
        .map(schedaDaSalvata)
      const inPosizione = (indice) => (Number.isInteger(indice) ? tabs.value[indice] ?? null : null)
      activeTabId.value = inPosizione(data.activeIndex)?.id ?? tabs.value[0]?.id ?? null
      const pinnata = inPosizione(data.pinnedIndex)
      if (pinnata && pinnata.id !== activeTabId.value) pinnedTabId.value = pinnata.id
    } catch { /* JSON corrotto, ignoriamo */ }
  }

  // Chiudi tutte le tab (usato per logout)
  function closeAll() {
    // Le domande in attesa rispondono «annulla»: la navigazione che le aveva
    // poste non resta appesa.
    richiestaChiusura.value?.rispondi(null)
    richiestaScelta.value?.rispondi(null)
    intenzione = null
    sorgentiSporche.clear()
    tabs.value = []
    activeTabId.value = null
    pinnedTabId.value = null
    session.remove(STORAGE_KEYS.OPEN_TABS)
  }

  restoreTabs()

  return {
    tabs,
    activeTabId,
    activeTab,
    // Chiusura a scelta oltre il limite
    richiestaChiusura,
    serveFarePosto,
    chiediSchedeDaChiudere,
    // Piu' schede della stessa pagina
    richiestaScelta,
    chiediSceltaScheda,
    dichiaraIntenzione,
    prendiIntenzione,
    // Split view
    pinnedTab,
    isSplit,
    splittableTabs,
    pinTab,
    closeSplit,
    swapPanels,
    // Tab operations
    openTab,
    removeTab,
    activateTab,
    activateNextTab,
    activatePrevTab,
    segnalaModifiche,
    updateLabel,
    setContextAware,
    schedeDelPercorso,
    schedaDellaRotta,
    hasDirtyTabs,
    closeAll,
    // Reset user-scoped: alias di closeAll, invocato dal plugin autoReset al logout.
    // Esposto come action separata per rispettare il contratto del plugin
    // (`resetAllUserScopedStores` cerca `clearUserState` prima di $resetToInitial).
    clearUserState: closeAll
  }
}, {
  userScoped: true
})
