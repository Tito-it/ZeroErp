<script setup>
// Scopo: Combo dell'EMITTENTE ATTIVO in topbar — «dentro quale emittente sto
//        lavorando» (impersonazione di scope). Visibile solo a chi puo'
//        scegliere: l'operatore ha il suo emittente per permesso e vede il
//        logo e il nome (`EmittenteMarchio`). Sul telefono resta il solo logo:
//        a chi sceglie apre l'elenco, a chi non sceglie mostra il nome intero.
//
//        Cambiare emittente cambia cio' che si vede in TUTTA l'applicazione,
//        quindi il componente:
//          1. chiede conferma (`useCambioEmittente`), dichiarando che le schede aperte si chiudono —
//             e se ce ne sono di modificate lo dice con il loro numero, perche'
//             «perderai le modifiche» senza sapere quante non aiuta a decidere;
//          2. delega allo store, che sostituisce i token e riparte dal boot.
//
//        La voce «Tutti gli emittenti» e' la modalita' di sola lettura: si
//        vede tutto e non si crea nulla (il DB non saprebbe quale emittente
//        scrivere sui documenti). Va detto nella conferma, non scoperto dopo.

import { computed, onBeforeUnmount, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import Popover from 'primevue/popover'
import Select from 'primevue/select'
import EmittenteMarchio from './EmittenteMarchio.vue'
import { useAuthStore } from '../../stores/auth'
import { useUiStore } from '../../stores/ui'
import { useApiHandler } from '../composables/useApiHandler'
import { useTabEvents } from '../composables/useTabEvents'
import { useCambioEmittente } from '../composables/useCambioEmittente'
import { listEmittentiSelezionabili } from '../api/emittenteAttivo'
import { TAB_ENTITIES } from '../constants'

const { t } = useI18n()
const auth = useAuthStore()
const ui = useUiStore()
const { onDataChanged } = useTabEvents()
const nomeIntero = ref(null)
const { execute } = useApiHandler()

const opzioni = ref([])
const { inCorso, chiediCambio } = useCambioEmittente()

// Valore sentinella della voce «Tutti gli emittenti». Non e' un id: il BE
// riceve `null` e rimuove il claim. Un id finto (0, -1) sarebbe finito prima o
// poi in una query.
const TUTTI = '__TUTTI__'

const valoreCorrente = computed(
  () => auth.emittenteAttivo?.emittente_fiscale_id ?? TUTTI
)

// Opzioni della combo + la voce globale in testa. `disabled` durante il cambio
// evita il doppio switch mentre la pagina si sta gia' ricaricando.
const voci = computed(() => [
  { value: TUTTI, label: t('core.emittente_attivo.tutti'), id: null, impronta: null },
  ...opzioni.value.map(o => ({
    value: o.emittente_fiscale_id,
    label: o.ragione_sociale || o.codice,
    id: o.emittente_fiscale_id,
    impronta: o.immagine_sha256 ?? null
  }))
])

// Cio' che la combo mostra scelto: dal profilo e non dalle opzioni, che arrivano
// dopo (e senza le quali l'azienda si vede lo stesso).
const scelto = computed(() => auth.marchioAzienda
  ?? { id: null, nome: ui.isMobile ? t('core.emittente_attivo.tutti_breve') : t('core.emittente_attivo.tutti'), impronta: null })

async function carica() {
  if (!auth.puoScegliereEmittente) return
  const esito = await execute(() => listEmittentiSelezionabili())
  if (esito !== null) opzioni.value = esito
}
onMounted(carica)
// Un soggetto cambiato puo' essere un'azienda: nome e logo si rileggono.
const smettiDiAscoltare = onDataChanged((evento) => {
  if (evento.entityType === TAB_ENTITIES.SOGGETTO) carica()
})
onBeforeUnmount(smettiDiAscoltare)

function onCambio(nuovoValore) {
  if (nuovoValore === valoreCorrente.value) return
  if (nuovoValore === TUTTI) chiediCambio(null)
  else chiediCambio(nuovoValore, voci.value.find(v => v.value === nuovoValore)?.label ?? '')
}
</script>

<template>
  <!-- Chi non sceglie: la sua azienda. -->
  <template v-if="!auth.puoScegliereEmittente">
    <template v-if="auth.marchioAzienda">
      <button
        v-if="ui.isMobile"
        type="button"
        class="topbar-azienda-btn"
        :aria-label="auth.marchioAzienda.nome"
        @click="nomeIntero?.toggle($event)"
      >
        <EmittenteMarchio v-bind="auth.marchioAzienda" compatto />
      </button>
      <EmittenteMarchio v-else v-bind="auth.marchioAzienda" />
      <Popover ref="nomeIntero">{{ auth.marchioAzienda.nome }}</Popover>
    </template>
  </template>

  <Select
    v-else
    :model-value="valoreCorrente"
    :options="voci"
    option-label="label"
    option-value="value"
    :disabled="inCorso"
    class="topbar-emittente-select"
    :pt="{ label: { class: 'topbar-emittente-valore' }, dropdown: { class: 'topbar-emittente-freccia' } }"
    :aria-label="`${t('core.emittente_attivo.aria')}: ${scelto.nome}`"
    @update:model-value="onCambio"
  >
    <template #value>
      <EmittenteMarchio v-bind="scelto" :compatto="ui.isMobile" />
    </template>
    <template #option="{ option }">
      <EmittenteMarchio :nome="option.label" :id="option.id" :impronta="option.impronta" />
    </template>
  </Select>
</template>

<style scoped>
/* Combo in topbar: deve leggersi come un'etichetta, non come un campo di
   form — il bordo pieno di un Select su fondo scuro pesa troppo per un
   elemento sempre presente. */
.topbar-emittente-select {
  max-width: 24rem;
  height: 2.5rem;
  align-items: center;
  background: transparent;
  border-color: var(--app-topbar-border, transparent);
  font-weight: 600;
}

/* Il marchio ha gia' le sue misure: il padding del campo non ci sta in 48 px. */
.topbar-emittente-select :deep(.topbar-emittente-valore) {
  display: flex;
  align-items: center;
  padding: 0 0 0 0.5rem;
}

/* Sotto il desktop ogni punto conta: la freccia tiene il solo suo spazio. */
@media (max-width: 1023.98px) {
  .topbar-emittente-select :deep(.topbar-emittente-freccia) {
    width: 1.5rem;
  }
}

.topbar-azienda-btn {
  display: flex;
  min-width: 0;
  padding: 0;
  font: inherit;
  color: inherit;
  background: none;
  border: none;
  border-radius: var(--app-border-radius);
  cursor: pointer;
}

.topbar-azienda-btn:focus-visible {
  outline: 2px solid var(--app-focus-ring);
  outline-offset: 2px;
}
</style>
