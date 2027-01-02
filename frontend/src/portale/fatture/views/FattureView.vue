<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Fatture»: in testa quanto resta da pagare e quanto e' scaduto, sotto
//        un elenco solo delle fatture di tutte le forniture, dalla piu' recente
//        (brief-area-clienti-fatture-e-saldi, D-F2 … D-F4). Non si paga da qui.
//        E' dell'area clienti, non del negozio: sta fuori dalla sua cornice e
//        la vede anche chi il negozio non lo ha.
// ⛔ Filtri, conti, residui e stato del pagamento li fa il backend: qui non si
//    filtra e non si somma. Il cliente legge le sole fatture gia' inviate.
// ⭐ I filtri sono tre scelte (tutte, da pagare, scadute) e il periodo sulla
//    data della fattura, con gli stessi pezzi degli ordini (`FiltriLista`,
//    `FiltroPeriodo`). Le due cifre in testa scelgono il filtro.
import { onMounted, reactive, ref, toRef } from 'vue'
import { useI18n } from 'vue-i18n'
import FiltriLista from '../../../core/components/FiltriLista.vue'
import FiltroPeriodo from '../../../core/components/FiltroPeriodo.vue'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { useContrattoFiltriLocali } from '../../../core/composables/useContrattoFiltriLocali'
import { useStoreFilterBindings } from '../../../core/composables/useStoreFilterBindings'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { NAV_ICONS } from '../../../core/navigation'
import StatoVuoto from '../../negozio/components/StatoVuoto.vue'
import TornaIndietro from '../../negozio/components/TornaIndietro.vue'
import { nomeFornitura } from '../../negozio/formato'
import { useMostraAltre } from '../../useMostraAltre'
import { getFattureTotali, listFatture } from '../api'
import FatturaAzioni from '../components/FatturaAzioni.vue'
import FattureTotali from '../components/FattureTotali.vue'
import { daPagare, FILTRI, FILTRO, giorno, importo } from '../formato'

const FATTURE_PER_VOLTA = 10

const { t, locale } = useI18n()
const { execute: leggiTotali } = useApiHandler()
// null = non ancora letti, o lettura non riuscita: la testa non si mostra.
const totali = ref(null)

// I filtri, nella forma che il backend legge.
const filtri = reactive({ filtro: FILTRO.TUTTE, data_da: null, data_a: null })
const { segno, azzeraFiltri } = useContrattoFiltriLocali({
  filtro: { rif: toRef(filtri, 'filtro'), default: FILTRO.TUTTE },
  data_da: { rif: toRef(filtri, 'data_da'), default: null },
  data_a: { rif: toRef(filtri, 'data_a'), default: null },
})

// L'elenco a finestre: «Mostra altre» accoda, e al ritorno dal dettaglio si
// ritrovano filtri, righe e altezza (`useMostraAltre`).
const { righe: fatture, totale, loading, carica, ricarica, avvia } = useMostraAltre({
  chiave: 'fatture',
  perVolta: FATTURE_PER_VOLTA,
  leggi: (params) => listFatture(params),
  filtri: () => ({ ...filtri }),
  riprendi: (ricordati) => Object.assign(filtri, ricordati),
})

const giornoDi = (d, opzioni) => giorno(d, intlLocale(locale.value), opzioni)

const { bindPeriodo } = useStoreFilterBindings({ filters: filtri }, ricarica)
const periodo = bindPeriodo()

function scegli(filtro) {
  if (filtri.filtro === filtro) return
  filtri.filtro = filtro
  ricarica()
}

function pulisci() {
  azzeraFiltri()
  ricarica()
}

// Scopo: la riga dopo la richiesta della mail, con cio' che il verbo rende.
const aggiorna = (fattura, esito) => Object.assign(fattura, esito)

onMounted(async () => {
  avvia()
  totali.value = await leggiTotali(() => getFattureTotali(), { silent: true })
})
</script>

<template>
  <section class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ t('portale.fatture.titolo') }}</h1>
      <p>{{ t('portale.fatture.testo') }}</p>
    </header>
    <FattureTotali v-if="totali" :totali="totali" @filtra="scegli" />
    <nav class="negozio-scelte" :aria-label="t('portale.fatture.filtro.titolo')">
      <button v-for="f in FILTRI" :key="f" type="button" :aria-pressed="filtri.filtro === f" @click="scegli(f)">
        {{ t(`portale.fatture.filtro.${f}`) }}
      </button>
    </nav>
    <FiltriLista :segno="segno" :titolo="t('portale.fatture.periodo')" @pulisci="pulisci">
      <FiltroPeriodo :periodo="periodo" />
    </FiltriLista>
    <div v-if="loading && totale === null" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
    <StatoVuoto v-else-if="totale === null" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.errore_titolo')">
      <button type="button" class="negozio-btn" @click="ricarica">{{ t('portale.negozio.riprova') }}</button>
    </StatoVuoto>
    <StatoVuoto
      v-else-if="!fatture.length && segno.conteggio"
      :icona="NAV_ICONS.AREA_FATTURE"
      :titolo="t('portale.fatture.vuoto_filtri_titolo')"
      :testo="t('portale.fatture.vuoto_filtri_testo')"
    >
      <button type="button" class="negozio-btn" @click="pulisci">{{ t('portale.fatture.vedi_tutte') }}</button>
    </StatoVuoto>
    <StatoVuoto
      v-else-if="!fatture.length"
      :icona="NAV_ICONS.AREA_FATTURE"
      :titolo="t('portale.fatture.vuoto_titolo')"
      :testo="t('portale.fatture.vuoto_testo')"
    />
    <template v-else>
      <ul class="negozio-elenco negozio-pagina">
        <li v-for="f in fatture" :key="f.fattura_id" class="negozio-card fattura-voce">
          <RouterLink :to="{ name: 'portale-fattura', params: { fatturaId: f.fattura_id } }" class="fattura-voce__apri">
            <span class="fattura-voce__riga">
              <strong>{{ f.natura_descrizione }} {{ f.numero }}</strong>
              <span class="negozio-stato">{{ t(`portale.fatture.stato_pagamento.${f.stato_pagamento}`) }}</span>
            </span>
            <span class="fattura-voce__riga">
              <span class="negozio-nota">{{ giornoDi(f.data) }}<br>{{ nomeFornitura(f) }}</span>
              <strong>{{ importo(f.totale, f) }}</strong>
            </span>
            <!-- Che cosa resta e per quando: solo finche' c'e' da pagare. -->
            <span v-if="daPagare(f.stato_pagamento)" class="fattura-voce__riga negozio-nota">
              <span>{{ t('portale.fatture.restano', { importo: importo(f.residuo, f) }) }}</span>
              <span v-if="f.scadenza">{{ t('portale.fatture.scadenza', { data: giornoDi(f.scadenza, { breve: true }) }) }}</span>
            </span>
            <span v-if="f.modalita_pagamento" class="negozio-nota">{{ f.modalita_pagamento }}</span>
          </RouterLink>
          <FatturaAzioni :fattura="f" @aggiornata="aggiorna(f, $event)" />
        </li>
      </ul>
      <button v-if="fatture.length < totale" type="button" class="negozio-btn" :disabled="loading" @click="carica()">
        {{ t('portale.fatture.mostra_altre', { n: fatture.length, totale }) }}
      </button>
    </template>
  </section>
</template>

<style scoped>
.fattura-voce {
  display: flex;
  flex-direction: column;
  gap: 0.75rem;
}

.fattura-voce__apri {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  color: inherit;
  text-decoration: none;
}

.fattura-voce__riga {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 0.75rem;
}
</style>
