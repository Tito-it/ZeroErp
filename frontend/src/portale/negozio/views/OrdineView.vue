<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un ordine del cliente, in sola lettura.
import { onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRoute } from 'vue-router'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { displayGiornoEsteso } from '../../../core/utils/date'
import { formatCurrency, formatQuantita } from '../../../core/utils/format'
import { getOrdine } from '../api'
import { formatPrezzo, nomeFornitura } from '../formato'
import RiepilogoTotali from '../components/RiepilogoTotali.vue'
import StatoVuoto from '../components/StatoVuoto.vue'
import TornaIndietro from '../components/TornaIndietro.vue'

const { t, locale } = useI18n()
const route = useRoute()
const { execute, loading, messaggioErrore } = useApiHandler()
const ordine = ref(null)

onMounted(async () => {
  ordine.value = await execute(() => getOrdine(route.params.ordineId), { silent: true })
})
</script>

<template>
  <div v-if="loading" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
  <StatoVuoto
    v-else-if="!ordine"
    :icona="STATUS_ICONS.NON_TROVATO"
    :titolo="messaggioErrore || t('portale.negozio.errore_titolo')"
  >
    <RouterLink :to="{ name: 'portale-ordini' }" class="negozio-btn">{{ t('portale.negozio.ordini.titolo') }}</RouterLink>
  </StatoVuoto>
  <section v-else class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ ordine.numero }}</h1>
      <p>
        <span class="negozio-stato">{{ ordine.stato_descrizione }}</span>
        {{ displayGiornoEsteso(ordine.data, intlLocale(locale), { day: 'numeric', month: 'long', year: 'numeric' }) }}
      </p>
    </header>
    <div class="negozio-card">
      <dl class="negozio-voci">
        <div><dt>{{ t('portale.negozio.ordini.fornitura') }}</dt><dd>{{ nomeFornitura(ordine) }}</dd></div>
        <div v-if="ordine.consegna"><dt>{{ t('portale.negozio.consegna.titolo') }}</dt><dd>{{ ordine.consegna }}</dd></div>
        <div><dt>{{ t('portale.negozio.ordini.documento') }}</dt><dd>{{ t(`portale.negozio.documento.${ordine.documento}`) }}</dd></div>
      </dl>
    </div>
    <div class="negozio-card">
      <ul class="negozio-elenco">
        <li v-for="r in ordine.righe" :key="r.riga_nr" class="ordine-riga">
          <span class="ordine-riga__testa">
            <strong>{{ r.descrizione }}</strong>
            <strong>{{ r.omaggio ? t('portale.negozio.prezzo.omaggio') : formatCurrency(r.importo) }}</strong>
          </span>
          <span class="negozio-nota">
            {{ r.codice }} · {{ formatQuantita(r.quantita) }} {{ r.uom_codice }}<template v-if="!r.omaggio"> × {{ formatPrezzo(r.prezzo_unitario) }}</template>
          </span>
          <span v-for="c in r.componenti" :key="c.codice" class="negozio-nota ordine-riga__componente">
            {{ formatQuantita(c.quantita) }} {{ c.uom_codice }} {{ c.descrizione }}
          </span>
        </li>
      </ul>
      <p class="negozio-nota">{{ t('portale.negozio.ordini.righe_senza_iva') }}</p>
    </div>
    <RiepilogoTotali :documento="ordine" />
    <div v-if="ordine.note.length" class="negozio-card">
      <h2 class="negozio-nota">{{ t('portale.negozio.ordini.note') }}</h2>
      <p v-for="(nota, i) in ordine.note" :key="i" class="ordine-nota">{{ nota }}</p>
    </div>
  </section>
</template>

<style scoped>
.ordine-riga {
  padding: 0.75rem 0;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  border-bottom: 1px solid var(--app-clienti-border);
}

.ordine-riga__testa {
  display: flex;
  justify-content: space-between;
  gap: 0.5rem;
}

.ordine-riga__componente {
  padding-left: 0.75rem;
}

.ordine-riga + p,
.negozio-elenco + .negozio-nota {
  padding-top: 0.625rem;
}

.ordine-nota {
  margin: 0.375rem 0 0;
  white-space: pre-line;
}
</style>
