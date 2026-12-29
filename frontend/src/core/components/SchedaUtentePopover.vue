<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
  Scopo: La scheda dell'utente collegato, aperta dal suo badge nella topbar:
         chi e' (nome, utente, ruolo) e le azioni sul PROPRIO accesso — il
         cambio password e «Sicurezza dell'accesso».
  Note: ⭐ Decisione di Tid, 2026-10-03. Fino a quel giorno «Sicurezza» stava
        nel kebab delle preferenze (preferiti, lingua, tema), che non parlano
        dell'accesso, e il cambio password non aveva nessuna voce: chi voleva
        cambiarla di sua iniziativa non trovava la pagina. Il badge sta nel
        blocco «CHI» della topbar, ed e' la sede naturale.
        Il chiamante apre la scheda con `toggle(event)` (esposto).
        ⭐ Dal 2026-11-28 (B5 di brief-db-accessi-area-clienti §5.5.8) anche
        «Entra per un altro soggetto»: chi ha piu' vesti sulla porta della
        sessione (un referente di piu' clienti) le trova qui, una voce per
        soggetto. Il cambio e' una sessione nuova: si riparte dal boot.
        ⭐ Dal 2026-12-29 la monta anche la barra dell'area clienti, che non ha
        un kebab delle preferenze: le sue voci (tema, lingua, uscita) entrano in
        coda con `altreVoci`. `leggiVesti()` e `altreVesti` sono esposti perche'
        la barra dica, prima dell'apertura, se il soggetto si puo' cambiare.
-->
<script setup>
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import Popover from 'primevue/popover'
import Menu from 'primevue/menu'
import { useAuthStore } from '../../stores/auth'
import { useTabsStore } from '../../stores/tabs'
import { useConfirmAction } from '../composables/useConfirmAction'
import { useApiHandler } from '../composables/useApiHandler'
import { MANAGE_ICONS } from '../constants'
import { menuItemClass } from '../utils/rowActions'
import { etichettaRuoloApplicativo, nomeDellaVeste } from '../utils/i18nLabel'
import { listVestiDiSessione } from '../api/veste'
import { FONTE_IMMAGINE } from '../api/immagini'
import ImmagineSoggettoModifica from './ImmagineSoggettoModifica.vue'

const props = defineProps({
  // Voci di menu del chiamante, in coda a quelle dell'accesso.
  altreVoci: { type: Array, default: () => [] },
})

const { t, te } = useI18n()
const router = useRouter()
const auth = useAuthStore()
const tabs = useTabsStore()
const { confirmAction } = useConfirmAction()
const { execute } = useApiHandler()
const popover = ref(null)
// Le altre vesti della porta della sessione, lette all'apertura della scheda.
const altreVesti = ref([])

// Stessa palette delle voci del kebab della topbar.
const VOCE = menuItemClass(undefined, 'app-menu-item-action')

const username = computed(() => auth.user?.utente?.username || '')
const ruolo = computed(() =>
  auth.ruoloApplicativo ? t(`auth.ruolo_applicativo.${auth.ruoloApplicativo}`) : ''
)

// Scopo: apre una pagina dell'accesso. Le due stanno FUORI da AppLayout
//        (famiglia login): entrarci smonta le schede, e le modifiche non
//        salvate andrebbero perse senza che nessuno lo dica. Con schede
//        modificate si chiede conferma, contandole (come il cambio emittente,
//        `EmittenteAttivoSelect`).
// ⭐ Una sede per le due pagine: fino al 2026-10-03 la conferma stava in
//    `AppTopbar` per la sola «Sicurezza».
function apriPaginaAccesso(nomeRotta, titolo) {
  confermaSeSchedeModificate(titolo, () => router.push({ name: nomeRotta }), (n) =>
    t('auth.account.uscita_conferma', { pagina: titolo, n })
  )
}

// Scopo: un gesto che lascia la pagina (o riparte dal boot): con schede
//        modificate chiede conferma, contandole; senza, va. ⭐ Una sede per
//        le pagine dell'accesso e il cambio di soggetto.
function confermaSeSchedeModificate(titolo, vai, messaggio) {
  popover.value?.hide()
  if (!tabs.hasDirtyTabs()) {
    vai()
    return
  }
  confirmAction({
    header: titolo,
    message: messaggio(tabs.tabs.filter((x) => x.dirty).length),
    onAccept: vai,
  })
}

// Scopo: entra per un altro soggetto: una sessione nuova nella sua veste. Il
//        boot che segue chiude tutte le schede, quindi le modifiche non
//        salvate si confermano come per le pagine dell'accesso.
function entraPer(veste) {
  const titolo = t('auth.account.entra_per_titolo')
  confermaSeSchedeModificate(
    titolo,
    () => execute(() => auth.cambiaVeste(veste.identita_id), {
      errorMessage: t('auth.account.entra_per_errore'),
    }),
    (n) => t('auth.account.entra_per_conferma', { nome: nomeDellaVeste(t, veste), n })
  )
}

const azioni = computed(() => [
  ...altreVesti.value.map((veste) => ({
    label: t('auth.account.entra_per', {
      nome: nomeDellaVeste(t, veste),
      tipo: etichettaRuoloApplicativo(t, te, veste.ruolo_applicativo),
    }),
    icon: MANAGE_ICONS.ENTRA_PER_ALTRO_SOGGETTO,
    class: VOCE,
    command: () => entraPer(veste),
  })),
  {
    label: t('auth.change_password'),
    icon: MANAGE_ICONS.CAMBIO_PASSWORD,
    class: VOCE,
    command: () => apriPaginaAccesso('change-password', t('auth.change_password')),
  },
  {
    label: t('auth.secondo_fattore.titolo'),
    icon: MANAGE_ICONS.SICUREZZA_ACCESSO,
    class: VOCE,
    command: () => apriPaginaAccesso('sicurezza', t('auth.secondo_fattore.titolo')),
  },
  ...props.altreVoci.map((voce) => ({
    ...voce,
    class: VOCE,
    command: () => { popover.value?.hide(); voce.command() },
  })),
])

// Scopo: rilegge le altre vesti della porta. L'operatore ne ha una sola per
//        credenziale (D-G4-1): per lui la lettura non si fa.
function leggiVesti() {
  if (auth.isOperatoreInterno) return
  listVestiDiSessione()
    .then((vesti) => { altreVesti.value = vesti })
    // Un guasto della lettura toglie le voci, non la scheda: le azioni
    // sul proprio accesso restano raggiungibili.
    .catch(() => { altreVesti.value = [] })
}

// Scopo: apre (o chiude) la scheda. All'apertura rilegge le altre vesti: il
//        dato cambia quando un amministratore accende o spegne un accesso, e
//        la scheda non resta aperta a lungo.
function toggle(event) {
  popover.value?.toggle(event)
  leggiVesti()
}

defineExpose({ toggle, leggiVesti, altreVesti })
</script>

<template>
  <Popover ref="popover">
    <div class="app-scheda-utente">
      <!-- La propria foto: la cambia da se' il solo operatore (D-IS-4). -->
      <ImmagineSoggettoModifica
        v-if="auth.isOperatoreInterno"
        class="app-scheda-utente-foto"
        :fonte="FONTE_IMMAGINE.PROPRIA"
        :impronta="auth.immaginePropria"
        :soggetto-id="auth.soggettoId"
      >
        {{ auth.iniziali }}
      </ImmagineSoggettoModifica>
      <div class="app-scheda-utente-nome">{{ auth.displayName }}</div>
      <div v-if="username" class="app-scheda-utente-riga">
        {{ t('auth.account.utente') }}: <span class="app-mono">{{ username }}</span>
      </div>
      <div v-if="ruolo" class="app-scheda-utente-riga">{{ ruolo }}</div>
      <div v-if="auth.isSuperAdmin" class="app-scheda-utente-riga">
        <i :class="MANAGE_ICONS.SUPER_ADMIN" aria-hidden="true" /> {{ t('auth.super_admin_badge') }}
      </div>
    </div>
    <Menu :model="azioni" class="app-scheda-utente-azioni" />
  </Popover>
</template>

<style scoped>
.app-scheda-utente {
  padding: 0.25rem 0.5rem 0.5rem;
  border-bottom: 1px solid var(--app-border-color);
  margin-bottom: 0.25rem;
  min-width: 14rem;
}

.app-scheda-utente-foto {
  margin-bottom: 0.5rem;
}

.app-scheda-utente-nome {
  font-weight: 600;
}

.app-scheda-utente-riga {
  font-size: var(--app-font-size-sm);
  color: var(--app-text-muted);
}

.app-scheda-utente-azioni {
  border: none;
  padding: 0;
}
</style>
