<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la scheda di un articolo: il tuo prezzo per l'unita' scelta, la
//        quantita', i testi, il gesto. Se l'articolo e' gia' nel carrello la
//        scheda parte dalla sua riga, e il gesto la aggiorna.
import { computed, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { useNotify } from '../../../core/composables/useNotify'
import { STATUS_ICONS } from '../../../core/constants'
import { formatQuantita } from '../../../core/utils/format'
import { getArticolo } from '../api'
import { useNegozioStore } from '../store'
import AvvisoNegozio from './AvvisoNegozio.vue'
import BarraAzione from './BarraAzione.vue'
import ImmagineArticolo from './ImmagineArticolo.vue'
import PrezzoVoce from './PrezzoVoce.vue'
import SelettoreQuantita from './SelettoreQuantita.vue'
import StatoVuoto from './StatoVuoto.vue'
import TornaIndietro from './TornaIndietro.vue'

const props = defineProps({
  articoloId: { type: String, required: true },
})
const { t } = useI18n()
const router = useRouter()
const notify = useNotify()
const negozio = useNegozioStore()
const { execute, loading, messaggioErrore } = useApiHandler()

const articolo = ref(null)
// L'immagine a video: parte dalla principale, e si cambia toccando le altre.
const immagineId = ref(null)
const uomId = ref(null)
const quantita = ref(1)

const riga = computed(() => negozio.rigaDi(props.articoloId))
const ferma = computed(() => riga.value?.modificabile === false)
const unita = computed(() => articolo.value?.unita.find((u) => u.uom_id === uomId.value) ?? null)
const base = computed(() => articolo.value?.unita.find((u) => u.predefinita) ?? null)
const nomeUnita = (u) => (u.predefinita || !base.value
  ? u.uom_codice
  : t('portale.negozio.scheda.unita_con_fattore', {
      unita: u.uom_codice, fattore: formatQuantita(u.fattore), base: base.value.uom_codice,
    }))

// Il meno che si puo' chiedere di un'unita': il suo passo, o uno.
const minimo = computed(() => Number(unita.value?.passo) || 1)
function scegliUnita(id) {
  uomId.value = id
  quantita.value = riga.value?.uom_id === id ? Number(riga.value.quantita) : minimo.value
}

// ⚠️ Si aspetta anche il carrello: a pagina ricaricata arriva dopo l'articolo, e
//    la scheda partirebbe da uno su una riga che ne ha cinque.
async function carica() {
  const dati = await execute(async () => {
    const [risposta] = await Promise.all([
      getArticolo(negozio.clienteId, props.articoloId), negozio.attendiCarrello(),
    ])
    return risposta
  }, { silent: true })
  if (dati === null) return
  articolo.value = dati
  immagineId.value = (dati.immagini.find((i) => i.principale) ?? dati.immagini[0])?.immagine_id ?? null
  const nellaRiga = dati.unita.find((u) => u.uom_id === riga.value?.uom_id)
  scegliUnita((nellaRiga ?? base.value ?? dati.unita[0])?.uom_id ?? null)
}

const metti = () => negozio.metti(props.articoloId, quantita.value, uomId.value)

async function aggiungi() {
  if (await metti()) notify.success(t('portale.negozio.scheda.messo'))
}

// Scopo: il prezzo si chiede su una riga del carrello: prima si mette, poi si
//        chiede. Da qui in poi la quantita' e' ferma, e la riga sta la'.
async function chiedi() {
  if (!await metti()) return
  if (riga.value && await negozio.chiediPrezzo(riga.value.riga_id)) router.push({ name: 'portale-carrello' })
}

onMounted(carica)
</script>

<template>
  <div v-if="loading && !articolo" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
  <StatoVuoto
    v-else-if="!articolo"
    :icona="STATUS_ICONS.NON_TROVATO"
    :titolo="messaggioErrore || t('portale.negozio.errore_titolo')"
  >
    <RouterLink :to="{ name: 'portale-home' }" class="negozio-btn">{{ t('portale.negozio.torna_al_catalogo') }}</RouterLink>
  </StatoVuoto>
  <article v-else class="negozio-pagina scheda-articolo">
    <TornaIndietro class="scheda-articolo__indietro" />
    <div class="scheda-articolo__figure">
      <ImmagineArticolo
        class="scheda-articolo__immagine" :immagine-id="immagineId" intera :alt="articolo.descrizione"
      />
      <ul v-if="articolo.immagini.length > 1" class="scheda-articolo__miniature">
        <li v-for="(i, n) in articolo.immagini" :key="i.immagine_id">
          <button
            type="button"
            :aria-pressed="i.immagine_id === immagineId"
            :aria-label="t('portale.negozio.scheda.immagine_n', { n: n + 1, totale: articolo.immagini.length })"
            @click="immagineId = i.immagine_id"
          >
            <ImmagineArticolo :immagine-id="i.immagine_id" />
          </button>
        </li>
      </ul>
    </div>
    <div class="negozio-pagina">
      <header class="negozio-testata">
        <span class="negozio-nota">
          {{ [articolo.codice, ...articolo.categorie.map((c) => c.descrizione)].join(' · ') }}
        </span>
        <h1>{{ articolo.descrizione }}</h1>
      </header>

      <div class="negozio-card scheda-articolo__prezzo">
        <div>
          <span class="negozio-nota">{{ t('portale.negozio.scheda.il_tuo_prezzo') }}</span>
          <PrezzoVoce v-if="unita" :voce="unita" class="scheda-articolo__cifra" />
          <span v-if="unita?.ordinabile && !unita.omaggio" class="negozio-nota">
            {{ t(negozio.ivaInclusa ? 'portale.negozio.prezzo.con_iva' : 'portale.negozio.prezzo.senza_iva') }}
          </span>
        </div>
        <SelettoreQuantita
          v-if="unita && (unita.ordinabile || unita.richiedibile)"
          v-model="quantita"
          :passo="unita.passo"
          :minimo="minimo"
          :nome="articolo.descrizione"
          :disabled="ferma"
        />
      </div>

      <fieldset v-if="articolo.unita.length > 1" class="scheda-articolo__unita" :disabled="ferma">
        <legend class="negozio-nota">{{ t('portale.negozio.scheda.unita') }}</legend>
        <button
          v-for="u in articolo.unita"
          :key="u.uom_id"
          type="button"
          class="negozio-btn"
          :class="{ 'negozio-btn--pieno': u.uom_id === uomId }"
          :aria-pressed="u.uom_id === uomId"
          @click="scegliUnita(u.uom_id)"
        >
          {{ nomeUnita(u) }}
        </button>
      </fieldset>

      <AvvisoNegozio v-if="ferma" :icona="STATUS_ICONS.INFO" :titolo="t('portale.negozio.scheda.ferma_titolo')">
        {{ t('portale.negozio.scheda.ferma') }}
      </AvvisoNegozio>

      <section v-if="articolo.testi.length">
        <h2 class="scheda-articolo__titolo">{{ t('portale.negozio.scheda.descrizione') }}</h2>
        <p v-for="(testo, i) in articolo.testi" :key="i" class="scheda-articolo__testo">{{ testo }}</p>
      </section>

      <section v-if="articolo.e_kit && articolo.componenti.length" class="negozio-card">
        <h2 class="scheda-articolo__titolo">{{ t('portale.negozio.scheda.componenti') }}</h2>
        <dl class="negozio-voci">
          <div v-for="c in articolo.componenti" :key="c.codice">
            <dt>{{ c.descrizione }}</dt>
            <dd>{{ formatQuantita(c.quantita) }} {{ c.uom_codice }}</dd>
          </div>
        </dl>
      </section>
    </div>

    <BarraAzione
      v-if="ferma || unita?.ordinabile || unita?.richiedibile"
      :etichetta="t('portale.negozio.quantita.campo')"
      :valore="`${formatQuantita(ferma ? riga.quantita : quantita)} ${ferma ? riga.uom_codice : unita.uom_codice}`"
    >
      <RouterLink v-if="ferma" :to="{ name: 'portale-carrello' }" class="negozio-btn negozio-btn--grande">
        {{ t('portale.negozio.scheda.vai_al_carrello') }}
      </RouterLink>
      <button
        v-else
        type="button"
        class="negozio-btn negozio-btn--pieno negozio-btn--grande"
        :disabled="negozio.inScrittura"
        @click="unita.ordinabile ? aggiungi() : chiedi()"
      >
        {{ t(!unita.ordinabile ? 'portale.negozio.prezzo.chiedi' : riga ? 'portale.negozio.scheda.aggiorna' : 'portale.negozio.scheda.aggiungi') }}
      </button>
    </BarraAzione>
  </article>
</template>

<style scoped>
.scheda-articolo__figure {
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.scheda-articolo__immagine {
  aspect-ratio: 4 / 3;
  font-size: 3rem;
}

.scheda-articolo__miniature {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.scheda-articolo__miniature button {
  width: var(--app-clienti-tocco);
  height: var(--app-clienti-tocco);
  padding: 0;
  display: grid;
  background: none;
  border: 2px solid transparent;
  border-radius: var(--app-clienti-radius-sm);
  cursor: pointer;
}

.scheda-articolo__miniature button[aria-pressed='true'] {
  border-color: var(--app-clienti-accent);
}

.scheda-articolo__miniature .immagine-articolo {
  width: 100%;
  height: 100%;
}

.scheda-articolo__prezzo {
  display: flex;
  flex-wrap: wrap;
  align-items: flex-end;
  justify-content: space-between;
  gap: 0.75rem;
}

.scheda-articolo__prezzo > div:first-child {
  display: flex;
  flex-direction: column;
}

.scheda-articolo__cifra :deep(strong) {
  font-size: 1.75rem;
}

.scheda-articolo__unita {
  margin: 0;
  padding: 0;
  display: flex;
  flex-wrap: wrap;
  gap: 0.5rem;
  border: 0;
}

.scheda-articolo__unita legend {
  margin-bottom: 0.375rem;
}

.scheda-articolo__titolo {
  margin: 0 0 0.5rem;
  font-size: 1rem;
}

.scheda-articolo__testo {
  margin: 0 0 0.5rem;
  line-height: 1.5;
  white-space: pre-line;
}

@media (min-width: 1024px) {
  .scheda-articolo {
    display: grid;
    grid-template-columns: 1fr 1fr;
    align-items: start;
    gap: 1.5rem;
  }

  .scheda-articolo__indietro {
    grid-column: 1 / -1;
    margin-bottom: -0.75rem;
  }
}
</style>
