<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il layout dell'area clienti (`/portale`), per il cliente e per il
//        fornitore (brief-fe-negozio-interfaccia §2.2, D-FE-2): la barra in
//        alto con l'azienda da cui si entra, il soggetto per cui si e' entrati e la scheda dell'utente, la
//        navigazione, il contenuto. Niente sidebar, schede ne' briciole: sono
//        dell'operatore (`AppLayout`).
// Note: ⭐ Disegnato dal telefono: sotto `BREAKPOINTS.TABLET` la navigazione sta
//       in basso, da li' in su nella barra in alto. Una sola delle due esiste.
//       ⭐ A scorrere e' la PAGINA, non un riquadro: le due barre galleggiano
//       sopra (il vetro ha bisogno di qualcosa che gli passi sotto), e i
//       browser dei telefoni ritirano la loro barra.
//       ⭐ Il soggetto si cambia dalla scheda dell'utente («Entra per»), la sede
//       che c'e' gia': qui il nome diventa un pulsante solo se c'e' da
//       scegliere. In alto c'e' il solo benvenuto (Tid, 2026-12-30); chi ha piu'
//       forniture ci legge anche quella scelta, perche' prezzi e carrello sono
//       i suoi, e da li' la cambia. Il soggetto allora si cambia dalle iniziali.
//       ⭐ Sul telefono l'azienda da cui si entra sta in una riga sua, sopra la
//       barra (Tid, 2026-12-31): dentro la barra il suo logo finiva accanto al
//       benvenuto, e sembrava il logo di chi e' entrato. La riga scorre via
//       con la pagina; la barra resta.
//       ⭐ «Torna su» (`TornaSu`, Tid 2027-01-02) sta qui, una volta per tutte
//       le pagine: gli elenchi si allungano («Mostra altre») e filtri e totali
//       restano in cima.
import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import ImmagineSoggetto from '../../core/components/ImmagineSoggetto.vue'
import SchedaUtentePopover from '../../core/components/SchedaUtentePopover.vue'
import InformazioniDialog from '../../core/components/InformazioniDialog.vue'
import AreaClientiAzienda from './AreaClientiAzienda.vue'
import AreaClientiNav from './AreaClientiNav.vue'
import TornaSu from './TornaSu.vue'
import { useAuthStore } from '../../stores/auth'
import { useUiStore } from '../../stores/ui'
import { useVociUtente } from '../../core/composables/useVociUtente'
import { FONTE_IMMAGINE } from '../../core/api/immagini'
import { MANAGE_ICONS } from '../../core/constants'
import { getAziendaDellArea } from '../api/area'
import { fornisciAziendaDellArea } from '../aziendaDellArea'
import { vociDellArea } from '../navigazione'
import { useNegozioStore } from '../negozio/store'
import { nomeFornitura } from '../negozio/formato'
import '../negozio/negozio.css'

const { t } = useI18n()
const router = useRouter()
const negozio = useNegozioStore()
const auth = useAuthStore()
const ui = useUiStore()

const voci = computed(() => vociDellArea(router, auth.ruoloApplicativo))
// Il marchio in alto porta al catalogo, per chi ce l'ha (il fornitore no).
const conCatalogo = computed(() => voci.value.some((v) => v.rotta === 'portale-home'))
// Con una voce sola non c'e' niente fra cui navigare: niente barra in basso, e
// nemmeno lo spazio che le si lascia sotto il contenuto.
// Dove una pagina ha la sua barra d'azione (`BarraAzione`), quella prende il
// posto della navigazione: si torna indietro dalla pagina (`TornaIndietro`).
const conBarraAzione = computed(() => negozio.barreAzione > 0)
const navInBasso = computed(() => !ui.isDesktop && voci.value.length > 1 && !conBarraAzione.value)
const numeri = computed(() => ({ carrello: negozio.numeroRighe }))

// Dentro l'area i token comuni prendono i suoi valori (theme.css). La classe
// sta su <html>: menu e dialog di PrimeVue vivono fuori da questo elemento.
const CLASSE_AREA = 'app-area-clienti'
onMounted(() => {
  document.documentElement.classList.add(CLASSE_AREA)
  // Se il soggetto si puo' cambiare lo si dice prima che la scheda si apra.
  scheda.value?.leggiVesti()
  leggiAzienda()
})
onBeforeUnmount(() => document.documentElement.classList.remove(CLASSE_AREA))

// L'azienda da cui si entra: undefined finche' non si sa, null se non si legge
// (allora c'e' il marchio del programma).
const azienda = ref(undefined)
// La leggono anche le pagine della cornice (il segno «Inserito da» sugli ordini).
fornisciAziendaDellArea(azienda)
function leggiAzienda() {
  getAziendaDellArea()
    .then((dati) => { azienda.value = dati })
    .catch(() => { azienda.value = null })
}

const scheda = ref(null)
// Un logo si vede tutto, una foto riempie il cerchio.
const conLogo = computed(() => !!auth.user?.soggetto?.ragione_sociale)
const soggettoCambiabile = computed(() => (scheda.value?.altreVesti?.length ?? 0) > 0)
const fornitura = computed(() => nomeFornitura(negozio.cliente))
const fornituraCambiabile = computed(() => !!fornitura.value && negozio.clienti.length > 1)
const didascalia = computed(() => {
  if (fornituraCambiabile.value) return t('portale.area.benvenuto_nome', { nome: auth.displayName })
  return t('portale.area.benvenuto')
})
const nome = computed(() => fornituraCambiabile.value ? fornitura.value : auth.displayName)
const cambiabile = computed(() => fornituraCambiabile.value || soggettoCambiabile.value)
const etichettaCambio = computed(() => fornituraCambiabile.value
  ? t('portale.area.cambia_fornitura', { nome: fornitura.value })
  : t('portale.area.cambia_soggetto', { nome: auth.displayName })
)

function cambia(evento) {
  if (fornituraCambiabile.value) router.push({ name: 'portale-fornitura' })
  else scheda.value?.toggle(evento)
}

// Le preferenze e l'uscita, in coda alla scheda dell'utente: quest'area non ha
// un kebab suo.
const { lingua, tema, informazioni, uscita, informazioniVisibile } = useVociUtente()
const vociUtente = computed(() => [tema.value, lingua.value, informazioni.value, uscita.value])
</script>

<template>
  <div class="area-clienti" :class="{ 'area-clienti--nav-basso': navInBasso || conBarraAzione }">
    <div v-if="!ui.isDesktop && azienda !== undefined" class="area-testata">
      <AreaClientiAzienda :azienda="azienda" :con-catalogo="conCatalogo" />
    </div>
    <header class="area-barra app-clienti-vetro">
      <AreaClientiAzienda
        v-if="ui.isDesktop && azienda !== undefined" :azienda="azienda" :con-catalogo="conCatalogo"
      />
      <AreaClientiNav v-if="ui.isDesktop" :voci="voci" :numeri="numeri" forma="alto" />

      <component
        :is="cambiabile ? 'button' : 'div'"
        class="area-soggetto"
        :type="cambiabile ? 'button' : undefined"
        :aria-label="cambiabile ? etichettaCambio : undefined"
        :aria-haspopup="cambiabile && !fornituraCambiabile ? 'true' : undefined"
        @click="cambiabile && cambia($event)"
      >
        <span class="area-soggetto__didascalia">{{ didascalia }}</span>
        <span class="area-soggetto__riga">
          <span class="area-soggetto__nome">{{ nome }}</span>
          <i v-if="cambiabile" :class="MANAGE_ICONS.EXPAND" class="area-soggetto__freccia" aria-hidden="true" />
        </span>
      </component>

      <button
        type="button"
        class="area-utente"
        :aria-label="t('auth.account.apri_scheda')"
        aria-haspopup="true"
        @click="scheda?.toggle($event)"
      >
        <!-- L'immagine del soggetto, se c'e', sta al posto delle iniziali. -->
        <ImmagineSoggetto
          :fonte="FONTE_IMMAGINE.PROPRIA"
          :impronta="auth.immaginePropria"
          :intera="conLogo"
        >
          {{ auth.iniziali }}
        </ImmagineSoggetto>
      </button>
      <SchedaUtentePopover ref="scheda" :altre-voci="vociUtente" />
    </header>

    <main class="area-contenuto">
      <router-view />
    </main>

    <AreaClientiNav
      v-if="navInBasso"
      class="area-nav-fissa"
      :voci="voci"
      :numeri="numeri"
      forma="basso"
    />
    <TornaSu :sopra-barra="navInBasso || conBarraAzione" />
    <InformazioniDialog v-model:visible="informazioniVisibile" />
  </div>
</template>

<style scoped>
.area-clienti {
  --area-margine: 10px;
  min-height: 100dvh;
  box-sizing: border-box;
  padding: var(--area-margine);
  background: var(--app-clienti-bg);
  color: var(--app-clienti-text);
  isolation: isolate;
}

/* Il colore che il vetro lascia passare. Fermo, mentre la pagina scorre: un
   elemento fisso, non `background-attachment`, che i telefoni ridisegnano a
   ogni passo dello scorrimento. */
.area-clienti::before {
  content: '';
  position: fixed;
  inset: 0;
  z-index: -1;
  background: var(--app-clienti-sfondo);
  pointer-events: none;
}

/* Lo spazio della barra in basso (la navigazione, o la barra d'azione di una
   pagina): l'ultima riga del contenuto si deve poter leggere sopra di lei. */
.area-clienti--nav-basso {
  padding-bottom: 110px;
}

.area-barra {
  position: sticky;
  top: var(--area-margine);
  z-index: 10;
  max-width: var(--app-clienti-larghezza);
  height: 56px;
  margin: 0 auto;
  padding: 0 0.375rem 0 0.75rem;
  box-sizing: border-box;
  display: flex;
  align-items: center;
  gap: 0.75rem;
  border-radius: 28px;
}

/* Il telefono: l'azienda da cui si entra, sopra la barra e allineata al suo
   contenuto. */
.area-testata {
  max-width: var(--app-clienti-larghezza);
  margin: 0 auto 0.375rem;
  padding: 0 0.75rem;
  box-sizing: border-box;
  display: flex;
}

.area-soggetto {
  flex: 1 1 0;
  min-width: 0;
  min-height: var(--app-clienti-tocco);
  padding: 0;
  display: flex;
  flex-direction: column;
  justify-content: center;
  text-align: left;
  font: inherit;
  color: inherit;
  background: none;
  border: 0;
}

button.area-soggetto {
  cursor: pointer;
}

.area-soggetto__didascalia {
  max-width: 100%;
  font-size: 0.7rem;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.area-soggetto__riga {
  display: flex;
  align-items: center;
  gap: 0.375rem;
  min-width: 0;
}

.area-soggetto__nome {
  min-width: 0;
  font-weight: 600;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.area-soggetto__freccia {
  font-size: 0.7rem;
}

.area-utente {
  flex: none;
  width: var(--app-clienti-tocco);
  height: var(--app-clienti-tocco);
  padding: 0;
  font: inherit;
  font-weight: 600;
  color: var(--app-clienti-ink-contrast);
  background: var(--app-clienti-ink);
  border: 0;
  border-radius: 50%;
  cursor: pointer;
}

/* Fondo bianco: un logo scuro su trasparente, sul cerchio scuro, non si vedrebbe. */
.area-utente :deep(.immagine-soggetto) {
  box-sizing: border-box;
  background: var(--app-marchio-bg);
  border: 1px solid var(--app-clienti-border);
}

.area-utente :deep(.immagine-soggetto--intera) {
  padding: 6px;
}

.area-soggetto:focus-visible,
.area-utente:focus-visible {
  outline: 2px solid var(--app-clienti-accent);
  outline-offset: 2px;
}

.area-contenuto {
  max-width: var(--app-clienti-larghezza);
  margin: 0 auto;
  padding: 1.25rem 0.375rem 0;
}

.area-nav-fissa {
  position: fixed;
  z-index: 10;
  left: 14px;
  right: 14px;
  bottom: 14px;
  max-width: 30rem;
  margin: 0 auto;
}

@media (min-width: 1024px) {
  .area-clienti {
    --area-margine: 14px;
    padding: var(--area-margine) 20px 40px;
  }

  .area-clienti--nav-basso {
    padding-bottom: 110px;
  }

  .area-barra {
    height: 60px;
    padding: 0 0.5rem 0 1rem;
    gap: 1.25rem;
    border-radius: 30px;
  }

  /* Sullo schermo largo il soggetto sta a destra, accanto all'utente. */
  .area-soggetto {
    flex: 0 1 auto;
    margin-left: auto;
  }
}
</style>
