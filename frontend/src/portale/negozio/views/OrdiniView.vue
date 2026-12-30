<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «I miei ordini»: di tutte le forniture, dal piu' recente, anche quelli
//        scritti da un operatore e quelli di una fornitura finita (D-S2, Q-2).
//        Non chiede il negozio aperto, quindi sta fuori dalla sua cornice.
import { onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { NAV_ICONS } from '../../../core/navigation'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { displayGiornoEsteso } from '../../../core/utils/date'
import { formatCurrency } from '../../../core/utils/format'
import { listOrdini } from '../api'
import { nomeFornitura } from '../formato'
import StatoVuoto from '../components/StatoVuoto.vue'
import TornaIndietro from '../components/TornaIndietro.vue'

const ORDINI_PER_VOLTA = 20

const { t, locale } = useI18n()
const { execute, loading } = useApiHandler()
const ordini = ref([])
const totale = ref(null)

const giorno = (d) => displayGiornoEsteso(d, intlLocale(locale.value), { day: 'numeric', month: 'long', year: 'numeric' })

async function carica() {
  const dati = await execute(() => listOrdini({ limit: ORDINI_PER_VOLTA, offset: ordini.value.length }))
  if (dati === null) return
  ordini.value = [...ordini.value, ...dati.results]
  totale.value = dati.count
}

onMounted(carica)
</script>

<template>
  <div v-if="loading && totale === null" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
  <StatoVuoto v-else-if="totale === null" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.errore_titolo')">
    <button type="button" class="negozio-btn" @click="carica">{{ t('portale.negozio.riprova') }}</button>
  </StatoVuoto>
  <StatoVuoto
    v-else-if="!ordini.length"
    :icona="NAV_ICONS.NEGOZIO_ORDINI"
    :titolo="t('portale.negozio.ordini.vuoto_titolo')"
    :testo="t('portale.negozio.ordini.vuoto_testo')"
  />
  <section v-else class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ t('portale.negozio.ordini.titolo') }}</h1>
      <p>{{ t('portale.negozio.ordini.testo') }}</p>
    </header>
    <ul class="negozio-elenco negozio-pagina">
      <li v-for="o in ordini" :key="o.ordine_id">
        <RouterLink :to="{ name: 'portale-ordine', params: { ordineId: o.ordine_id } }" class="negozio-card ordine-voce">
          <span class="ordine-voce__riga">
            <strong>{{ o.numero }}</strong>
            <span class="negozio-stato">{{ o.stato_descrizione }}</span>
          </span>
          <span class="ordine-voce__riga">
            <span class="negozio-nota">{{ giorno(o.data) }}<br>{{ nomeFornitura(o) }}</span>
            <strong>{{ formatCurrency(o.totale_con_iva) }}</strong>
          </span>
        </RouterLink>
      </li>
    </ul>
    <button v-if="ordini.length < totale" type="button" class="negozio-btn" :disabled="loading" @click="carica">
      {{ t('portale.negozio.ordini.mostra_altri', { n: ordini.length, totale }) }}
    </button>
  </section>
</template>

<style scoped>
.ordine-voce {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  color: inherit;
  text-decoration: none;
}

.ordine-voce__riga {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 0.75rem;
}
</style>
