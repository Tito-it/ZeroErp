<script setup>
// Scopo: layout principale dell'applicazione — sidebar morfica, topbar, content tabs, breadcrumb, split view.
// Gestisce il layout responsive (desktop/tablet inline, mobile overlay drawer).
//
// ⭐ Il menu coi NOMI sul touch e' sempre il drawer (Tid, 2026-09-21). Il
//    pattern «solo icone + tooltip» si regge sull'hover, che sul touch non
//    esiste: fino a quel giorno il drawer mobile era compresso a sole icone
//    (senza guadagnare spazio: e' un layer sopra il contenuto) e su tablet il
//    rail era compresso a forza con un pulsante «espandi» che non faceva
//    nulla. Ora: mobile → l'hamburger apre il drawer ESPANSO; tablet → il rail
//    inline resta la scorciatoia e il suo pulsante «espandi» apre lo stesso
//    drawer; desktop → nessun drawer, la sidebar si espande inline.
import { ref, computed, onMounted, onUnmounted, watch } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import Drawer from 'primevue/drawer'
import AppSidebar from './AppSidebar.vue'
import AppTopbar from './AppTopbar.vue'
import EmittenteAttivoDialog from './EmittenteAttivoDialog.vue'
import ContentTabs from './ContentTabs.vue'
import AppBreadcrumb from './AppBreadcrumb.vue'
import AgendaLaterale from './AgendaLaterale.vue'
import SplitReadonlyPanel from './SplitReadonlyPanel.vue'
import GuidaRapidaDialog from './GuidaRapidaDialog.vue'
import { useAuthStore } from '../../stores/auth'
import { useUiStore } from '../../stores/ui'
import { rottaApreScheda, useTabsStore } from '../../stores/tabs'
import { useKeyboardShortcuts } from '../composables/useKeyboardShortcuts'
import { useConfirmCloseTab } from '../composables/useConfirmCloseTab'
import { contenitoreScheda, dimenticaContenitori, nomeContenitore, NOME_SENZA_SCHEDA } from '../scheda'
import { SHORTCUTS, BREAKPOINTS } from '../constants'
import { cambiaSezione, livelloInPrimoPiano } from '../utils/sezioniInterne'
import { registraConfermaUscita } from '../confermaUscita'

const auth = useAuthStore()
const ui = useUiStore()
const tabs = useTabsStore()
const router = useRouter()
const route = useRoute()
const { closeTab, chiediUscita } = useConfirmCloseTab()
// Prima di lasciare una scheda con modifiche non salvate il guard chiede: la
// conferma la mostra il layout, il guard non ha un componente
// (`core/confermaUscita.js`).
onUnmounted(registraConfermaUscita(chiediUscita))

// Drawer di navigazione espanso (mobile + tablet, vedi intestazione).
const menuDrawerOpen = ref(false)

// ⭐ LA VISTA A VIDEO E' DELLA SUA SCHEDA, non del percorso (giro 1 di
//    brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-07). La chiave
//    del KeepAlive e il contenitore sono quelli della scheda della rotta
//    (`schedaDellaRotta`: l'attiva se e' su questo percorso — fra due schede
//    della stessa pagina il percorso non cambia, cambia l'attiva — altrimenti
//    quella del percorso).
//    ⚠️ Non «la scheda attiva» e basta: il guard attiva la scheda d'arrivo
//    PRIMA che la rotta cambi, e per un istante la vista vecchia finirebbe
//    nel contenitore della nuova.
//    ⚠️ E nemmeno «la prima del percorso» in quell'istante: lasciando la
//    seconda di due schede della stessa pagina si attiverebbe la prima, coi
//    suoi `onActivated`. Resta la scheda gia' a video (`precedente`).
//    ⚠️ Una rotta che apre schede ma non ne ha (la sua scheda e' appena stata
//    chiusa, la navigazione verso la prossima e' in corso) non rende niente:
//    rendere la vista fuori dalla sua scheda ne monterebbe una copia nuova.
//    ⚠️ Le pagine senza scheda (home, pagine d'errore) hanno la chiave del
//    NOME della rotta, non del percorso: `not-found` risponde a qualunque
//    percorso, e una chiave per percorso farebbe crescere la cache a ogni
//    indirizzo sbagliato. Le viste leggono la rotta, una istanza basta.
const vistaCorrente = computed((precedente) => {
  const scheda = tabs.schedaDellaRotta(route.path, precedente?.chiave)
  if (scheda) return { contenitore: contenitoreScheda(scheda.id), chiave: scheda.id }
  if (rottaApreScheda(route)) return null
  return { contenitore: contenitoreScheda(null), chiave: `pagina:${String(route.name ?? route.path)}` }
})

// La potatura: in cache restano solo le schede aperte (e le pagine senza
// scheda). Chiusa una scheda, il suo nome esce da qui e KeepAlive ne smonta
// l'istanza (vedi `core/scheda.js`).
// ⛔ Niente `max` sul KeepAlive: la cache e' gia' limitata dalle schede
//    aperte (al piu' `TABS.MAX_OPEN`, le pota `include`) piu' le poche pagine
//    senza scheda. Con `max = MAX_OPEN` (o il 10 di prima), dieci schede e
//    la home facevano scartare la scheda usata meno di recente: la sua vista
//    smontata, e con lei un drawer con modifiche non salvate, senza conferma.
const viveInCache = computed(() => [NOME_SENZA_SCHEDA, ...tabs.tabs.map(t => nomeContenitore(t.id))])
watch(() => tabs.tabs.map(t => t.id), dimenticaContenitori)

// Naviga alla tab attiva dopo un cambio (usato dai shortcut)
function navigateToActiveTab() {
  const active = tabs.activeTab
  if (active) router.push(active.path)
}

// Alt+Maiusc+PagGiu'/PagSu: la sezione successiva/precedente di cio' che sta
// davanti — dialog, drawer o la pagina del pannello in cui si lavora (con lo
// split, quello di sinistra).
const pannelloPrincipale = ref(null)
function sezione(verso) {
  const { contenitore } = livelloInPrimoPiano(document, { pagina: () => pannelloPrincipale.value })
  cambiaSezione(contenitore, verso)
}

// ⭐ DOVE COMINCIA IL VELO DEI DRAWER (D16 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, Tid 2026-12-07): sotto topbar e barra delle schede, che
//    restano cliccabili col drawer aperto. L'altezza di quelle due barre non
//    e' fissa (la barra delle schede non c'e' senza schede, su mobile e' una
//    tendina, la topbar va a capo): si misura dove comincia il contenuto.
//    `main` riempie l'ultima riga di una colonna alta quanto la finestra: ogni
//    cambio d'altezza di cio' che gli sta sopra gli cambia l'altezza, e
//    l'osservatore se ne accorge. Fuori dal layout la variabile non c'e', e il
//    velo copre tutto (`AppDrawer`).
const contenuto = ref(null)
const INIZIO_DRAWER = '--app-drawer-inizio'
let osservatore = null
function misuraInizioDrawer() {
  const top = contenuto.value?.getBoundingClientRect().top ?? 0
  document.documentElement.style.setProperty(INIZIO_DRAWER, `${Math.max(0, Math.round(top))}px`)
}
onMounted(() => {
  misuraInizioDrawer()
  if (typeof ResizeObserver === 'undefined' || !contenuto.value) return
  osservatore = new ResizeObserver(misuraInizioDrawer)
  osservatore.observe(contenuto.value)
})
onUnmounted(() => {
  osservatore?.disconnect()
  document.documentElement.style.removeProperty(INIZIO_DRAWER)
})

// Chiude lo split automaticamente se la finestra scende sotto la soglia desktop
watch(() => ui.windowWidth, (w) => {
  if (w < BREAKPOINTS.DESKTOP_SPLIT && tabs.isSplit) tabs.closeSplit()
})

// Il drawer esiste solo sotto il desktop: se la finestra si allarga con il
// drawer aperto lo stato non deve restare «aperto» in attesa del prossimo
// restringimento.
watch(() => ui.isDesktop, (desktop) => {
  if (desktop) menuDrawerOpen.value = false
})

// Scorciatoie da tastiera globali
useKeyboardShortcuts([
  {
    ...SHORTCUTS.SEARCH,
    // Solo per l'operatore: lo decide `ui.ricercaDisponibile`.
    action: () => ui.openSearchDrawer()
  },
  {
    ...SHORTCUTS.NEXT_TAB,
    action: () => { tabs.activateNextTab(); navigateToActiveTab() }
  },
  {
    ...SHORTCUTS.PREV_TAB,
    action: () => { tabs.activatePrevTab(); navigateToActiveTab() }
  },
  {
    ...SHORTCUTS.NEXT_SECTION,
    action: () => sezione(1)
  },
  {
    ...SHORTCUTS.PREV_SECTION,
    action: () => sezione(-1)
  },
  {
    ...SHORTCUTS.CLOSE_TAB,
    action: () => closeTab(tabs.activeTab)
  },
  {
    ...SHORTCUTS.TOGGLE_SIDEBAR,
    // Sotto il desktop il gesto «apri/chiudi menu» e' il drawer: la
    // preferenza inline su tablet e' ignorata dallo store e sarebbe un no-op.
    action: () => {
      if (ui.isDesktop) ui.toggleSidebar()
      else menuDrawerOpen.value = !menuDrawerOpen.value
    }
  },
  {
    ...SHORTCUTS.GO_HOME,
    action: () => router.push('/')
  },
  {
    ...SHORTCUTS.SPLIT_SWAP,
    action: () => {
      if (!tabs.isSplit) return
      tabs.swapPanels()
      navigateToActiveTab()
    }
  },
  {
    ...SHORTCUTS.SPLIT_CLOSE,
    action: () => tabs.closeSplit()
  },
  {
    ...SHORTCUTS.AI_ASSISTANT,
    action: () => { if (ui.aiAvailable) ui.toggleAiDrawer() }
  },
  {
    ...SHORTCUTS.GUIDA_RAPIDA,
    action: () => ui.toggleGuidaRapida()
  }
])

function onDrawerNavigate() {
  menuDrawerOpen.value = false
}
</script>

<template>
  <div class="app-layout">
    <!-- Desktop/Tablet: sidebar inline -->
    <aside
      v-if="ui.sidebarInline"
      class="app-sidebar"
      :class="{ collapsed: ui.effectiveSidebarCollapsed }"
    >
      <AppSidebar @expand="menuDrawerOpen = true" />
    </aside>

    <!-- Mobile + tablet: il menu ESPANSO (icone + etichette) come drawer
         overlay. Su mobile e' l'unica sidebar, su tablet affianca il rail
         inline e si apre dal suo pulsante «espandi». Chiude su scelta di una
         voce o tap sulla maschera. -->
    <Drawer
      v-if="!ui.isDesktop"
      v-model:visible="menuDrawerOpen"
      position="left"
      :showCloseIcon="false"
      :pt="{
        root: { style: 'width: var(--app-sidebar-mobile-width)' },
        header: { style: 'display: none' },
        content: { style: 'padding: 0' }
      }"
    >
      <AppSidebar drawer @navigate="onDrawerNavigate" />
    </Drawer>

    <div class="app-main">
      <AppTopbar
        :show-hamburger="ui.isMobile"
        @toggle-menu="menuDrawerOpen = !menuDrawerOpen"
      />
      <!-- Prima scelta dell'emittente di lavoro: bloccante, e solo per chi
           non ha mai scelto (impersonazione di scope). Vive nel layout perche'
           deve comparire su qualunque rotta l'utente atterri dopo il login. -->
      <EmittenteAttivoDialog />
      <!-- La guida rapida (tasti e icone): una sola, la aprono il tasto «?»
           qui sopra e la voce del menu utente in topbar. -->
      <GuidaRapidaDialog />
      <ContentTabs />
      <div class="app-corpo">
        <main ref="contenuto" class="app-content" :class="{ 'split-active': tabs.isSplit }">
          <!-- Pannello primario (sempre presente) -->
          <div ref="pannelloPrincipale" class="app-content-panel primary">
            <AppBreadcrumb />
            <router-view v-slot="{ Component }">
              <KeepAlive :include="viveInCache">
                <component
                  v-if="Component && vistaCorrente"
                  :is="vistaCorrente.contenitore"
                  :key="vistaCorrente.chiave"
                  :vista="Component"
                />
              </KeepAlive>
            </router-view>
          </div>

          <!-- Pannello secondario read-only (solo se split attivo) -->
          <SplitReadonlyPanel v-if="tabs.isSplit" />
        </main>

        <!-- L'agenda, a destra in ogni pagina: e' dell'operatore. -->
        <AgendaLaterale v-if="auth.isOperatoreInterno" />
      </div>
    </div>
  </div>
</template>

<style scoped>
.app-layout {
  display: flex;
  flex-direction: row;
  flex-wrap: nowrap;
  height: 100vh;
  min-height: 600px;
  overflow: hidden;
}

.app-sidebar {
  flex: 0 0 var(--app-sidebar-width);
  width: var(--app-sidebar-width);
  max-width: var(--app-sidebar-width);
  height: 100%;
  min-height: 0;
  background: var(--app-sidebar-bg);
  border-right: 1px solid var(--app-sidebar-border);
  overflow: hidden;
  transition: flex-basis var(--app-transition-normal), width var(--app-transition-normal), max-width var(--app-transition-normal);
}

.app-sidebar.collapsed {
  flex: 0 0 var(--app-sidebar-width-collapsed);
  width: var(--app-sidebar-width-collapsed);
  max-width: var(--app-sidebar-width-collapsed);
}

.app-main {
  flex: 1;
  display: flex;
  flex-direction: column;
  min-width: 0;
}

.app-corpo {
  flex: 1;
  display: flex;
  min-height: 0;
}

.app-content {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  overflow-y: auto;
  min-height: 0;
}

/* Senza split: il pannello primario si comporta come prima */
.app-content:not(.split-active) .app-content-panel.primary {
  flex: 1;
  display: flex;
  flex-direction: column;
  padding: var(--app-content-padding);
  min-height: 0;
}

/* Split attivo: grid 50/50 */
.app-content.split-active {
  flex-direction: row;
  overflow: hidden;
}

.app-content.split-active .app-content-panel.primary {
  flex: 1;
  display: flex;
  flex-direction: column;
  overflow-y: auto;
  padding: var(--app-content-padding);
  min-width: 0;
}

@media (max-width: 767.98px) {
  .app-layout {
    min-height: 0;
  }

  .app-content:not(.split-active) .app-content-panel.primary {
    padding: 0.75rem;
  }
}
</style>
