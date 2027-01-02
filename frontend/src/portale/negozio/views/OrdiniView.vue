<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «I miei ordini»: di tutte le forniture, dal piu' recente, anche quelli
//        scritti da un operatore e quelli di una fornitura finita (D-S2, Q-2).
//        Non chiede il negozio aperto, quindi sta fuori dalla sua cornice.
// ⭐ Si restringono a un periodo, sulla data dell'ordine: gli stessi filtri
//    dell'operatore (`FiltriLista`, `FiltroPeriodo`), in riga su schermo largo
//    e dietro l'icona sotto i 1024 px. Il periodo lo applica il backend, che
//    pagina e conta: qui non si filtra niente.
// ⭐ L'ordine scritto dall'azienda porta il segno «Inserito da»; quello
//    confermato nel negozio e' la norma e non porta niente (R-15).
import { onMounted, reactive, toRef } from 'vue'
import { useI18n } from 'vue-i18n'
import FiltriLista from '../../../core/components/FiltriLista.vue'
import FiltroPeriodo from '../../../core/components/FiltroPeriodo.vue'
import { useContrattoFiltriLocali } from '../../../core/composables/useContrattoFiltriLocali'
import { useStoreFilterBindings } from '../../../core/composables/useStoreFilterBindings'
import { NAV_ICONS } from '../../../core/navigation'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { displayGiornoEsteso } from '../../../core/utils/date'
import { formatCurrency } from '../../../core/utils/format'
import { listOrdini } from '../api'
import { nomeFornitura } from '../formato'
import { useMostraAltre } from '../../useMostraAltre'
import OrdineInseritoDa from '../components/OrdineInseritoDa.vue'
import StatoVuoto from '../components/StatoVuoto.vue'
import TornaIndietro from '../components/TornaIndietro.vue'

const ORDINI_PER_VOLTA = 10

const { t, locale } = useI18n()

// Il periodo, nella forma che il backend legge (`YYYY-MM-DD`).
const filtri = reactive({ data_da: null, data_a: null })
const { segno, azzeraFiltri } = useContrattoFiltriLocali({
  data_da: { rif: toRef(filtri, 'data_da'), default: null },
  data_a: { rif: toRef(filtri, 'data_a'), default: null },
})

// L'elenco a finestre: «Mostra altri» accoda, e al ritorno dal dettaglio si
// ritrovano periodo, righe e altezza (`useMostraAltre`).
const { righe: ordini, totale, loading, carica, ricarica, avvia } = useMostraAltre({
  chiave: 'ordini',
  perVolta: ORDINI_PER_VOLTA,
  leggi: (params) => listOrdini(params),
  filtri: () => ({ ...filtri }),
  riprendi: (ricordati) => Object.assign(filtri, ricordati),
})

const giorno = (d) => displayGiornoEsteso(d, intlLocale(locale.value), { day: 'numeric', month: 'long', year: 'numeric' })

const { bindPeriodo } = useStoreFilterBindings({ filters: filtri }, ricarica)
const periodo = bindPeriodo()

function pulisci() {
  azzeraFiltri()
  ricarica()
}

onMounted(avvia)
</script>

<template>
  <section class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ t('portale.negozio.ordini.titolo') }}</h1>
      <p>{{ t('portale.negozio.ordini.testo') }}</p>
    </header>
    <FiltriLista :segno="segno" :titolo="t('portale.negozio.ordini.periodo')" @pulisci="pulisci">
      <FiltroPeriodo :periodo="periodo" />
    </FiltriLista>
    <div v-if="loading && totale === null" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
    <StatoVuoto v-else-if="totale === null" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.errore_titolo')">
      <button type="button" class="negozio-btn" @click="ricarica">{{ t('portale.negozio.riprova') }}</button>
    </StatoVuoto>
    <StatoVuoto
      v-else-if="!ordini.length && segno.conteggio"
      :icona="NAV_ICONS.NEGOZIO_ORDINI"
      :titolo="t('portale.negozio.ordini.vuoto_periodo_titolo')"
      :testo="t('portale.negozio.ordini.vuoto_periodo_testo')"
    />
    <StatoVuoto
      v-else-if="!ordini.length"
      :icona="NAV_ICONS.NEGOZIO_ORDINI"
      :titolo="t('portale.negozio.ordini.vuoto_titolo')"
      :testo="t('portale.negozio.ordini.vuoto_testo')"
    />
    <template v-else>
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
            <OrdineInseritoDa :canale="o.canale_origine" />
          </RouterLink>
        </li>
      </ul>
      <button v-if="ordini.length < totale" type="button" class="negozio-btn" :disabled="loading" @click="carica()">
        {{ t('portale.negozio.ordini.mostra_altri', { n: ordini.length, totale }) }}
      </button>
    </template>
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
