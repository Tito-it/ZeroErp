<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: una fattura del cliente, in sola lettura: che cosa resta, le rate, i
//        pagamenti ricevuti, gli importi, il PDF e la mail su richiesta
//        (brief-area-clienti-fatture-e-saldi §8). Non si paga da qui, e non
//        c'e' il riquadro «Come pagare» (D-F1).
// ⛔ Rate, residui, scaduto e stato li da' il backend: qui non si somma.
// ⭐ «Pagamenti ricevuti» e' il denaro arrivato; cio' che ha chiuso un importo
//    in altro modo (un fondo, una compensazione) sta in un elenco suo, cosi'
//    il cliente non legge «pagamento» dove non ha pagato.
// ⭐ Una fattura di un altro, una non ancora inviata e una che non esiste
//    rispondono uguale: non trovata.
import { onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRoute } from 'vue-router'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { labelOrCode } from '../../../core/utils/i18nLabel'
import StatoVuoto from '../../negozio/components/StatoVuoto.vue'
import TornaIndietro from '../../negozio/components/TornaIndietro.vue'
import { nomeFornitura } from '../../negozio/formato'
import { getFattura } from '../api'
import FatturaAzioni from '../components/FatturaAzioni.vue'
import { credito, daPagare, giorno, importo, STATO_PAGAMENTO } from '../formato'

const { t, te, locale } = useI18n()
const route = useRoute()
const { execute, loading, messaggioErrore } = useApiHandler()
const fattura = ref(null)

const giornoDi = (d) => giorno(d, intlLocale(locale.value))
const soldi = (valore) => importo(valore, fattura.value)
const stato = (codice) => t(`portale.fatture.stato_pagamento.${codice}`)
// Il tipo di un regolamento senza denaro: un tipo nuovo del backend si legge
// col suo codice.
const regolamento = (tipo) => labelOrCode(t, te, `portale.fatture.regolamento.${tipo}`, tipo)
// «Rata 2», quando il movimento ne indica una.
const rataDi = (voce) => (voce.numero_rata ? t('portale.fatture.rata_n', { n: voce.numero_rata }) : '')
// Quanto di una rata e' gia' regolato: si dice solo se c'e' e la rata e' aperta.
const conAcconto = (rata) => daPagare(rata.stato) && Number(rata.pagato) > 0

onMounted(async () => {
  fattura.value = await execute(() => getFattura(route.params.fatturaId), { silent: true })
})
</script>

<template>
  <div v-if="loading" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
  <StatoVuoto
    v-else-if="!fattura"
    :icona="STATUS_ICONS.NON_TROVATO"
    :titolo="messaggioErrore || t('portale.negozio.errore_titolo')"
  >
    <RouterLink :to="{ name: 'portale-fatture' }" class="negozio-btn">{{ t('portale.fatture.titolo') }}</RouterLink>
  </StatoVuoto>
  <section v-else class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ fattura.natura_descrizione }} {{ fattura.numero }}</h1>
      <p>
        <span class="negozio-stato">{{ stato(fattura.stato_pagamento) }}</span>
        {{ giornoDi(fattura.data) }}
      </p>
    </header>

    <div v-if="daPagare(fattura.stato_pagamento)" class="negozio-card fattura-resta">
      <span class="negozio-nota">{{ t('portale.fatture.totali.da_pagare') }}</span>
      <strong>{{ soldi(fattura.residuo) }}</strong>
      <span v-if="fattura.stato_pagamento === STATO_PAGAMENTO.SCADUTA" class="negozio-nota">
        {{ t('portale.fatture.di_cui_scaduti', { importo: soldi(fattura.scaduto) }) }}
      </span>
      <span v-else-if="fattura.scadenza" class="negozio-nota">
        {{ t('portale.fatture.scadenza', { data: giornoDi(fattura.scadenza) }) }}
      </span>
      <p class="negozio-nota">{{ t('portale.fatture.pagamenti_in_ritardo') }}</p>
    </div>
    <div v-else-if="fattura.stato_pagamento === STATO_PAGAMENTO.A_CREDITO" class="negozio-card fattura-resta">
      <span class="negozio-nota">{{ t('portale.fatture.a_credito') }}</span>
      <strong>{{ credito(fattura.residuo, fattura) }}</strong>
    </div>

    <div v-if="fattura.rate.length" class="negozio-card">
      <h2 class="negozio-nota">{{ t('portale.fatture.rate') }}</h2>
      <ul class="negozio-elenco">
        <li v-for="r in fattura.rate" :key="r.numero_rata" class="fattura-riga">
          <span class="fattura-riga__testa">
            <strong>{{ t('portale.fatture.rata_di', { n: r.numero_rata, totale: r.rate_totali }) }}</strong>
            <span class="negozio-stato">{{ stato(r.stato) }}</span>
          </span>
          <span class="fattura-riga__testa">
            <span class="negozio-nota">{{ t('portale.fatture.scadenza', { data: giornoDi(r.data_scadenza) }) }}</span>
            <strong>{{ soldi(r.importo) }}</strong>
          </span>
          <span v-if="conAcconto(r)" class="negozio-nota">
            {{ t('portale.fatture.gia_pagati', { importo: soldi(r.pagato) }) }}
          </span>
        </li>
      </ul>
    </div>

    <div v-if="fattura.pagamenti.length" class="negozio-card">
      <h2 class="negozio-nota">{{ t('portale.fatture.pagamenti') }}</h2>
      <ul class="negozio-elenco">
        <li v-for="(p, i) in fattura.pagamenti" :key="i" class="fattura-riga fattura-riga__testa">
          <span>{{ [giornoDi(p.data), rataDi(p)].filter(Boolean).join(', ') }}</span>
          <strong>{{ soldi(p.importo) }}</strong>
        </li>
      </ul>
    </div>

    <div v-if="fattura.altri_regolamenti.length" class="negozio-card">
      <h2 class="negozio-nota">{{ t('portale.fatture.altri_regolamenti') }}</h2>
      <ul class="negozio-elenco">
        <li v-for="(a, i) in fattura.altri_regolamenti" :key="i" class="fattura-riga fattura-riga__testa">
          <span>{{ [giornoDi(a.data), regolamento(a.tipo), rataDi(a)].filter(Boolean).join(', ') }}</span>
          <strong>{{ soldi(a.importo) }}</strong>
        </li>
      </ul>
    </div>

    <div class="negozio-card">
      <dl class="negozio-voci">
        <div v-if="nomeFornitura(fattura)"><dt>{{ t('portale.fatture.fornitura') }}</dt><dd>{{ nomeFornitura(fattura) }}</dd></div>
        <div v-if="fattura.modalita_pagamento">
          <dt>{{ t('portale.fatture.modalita_pagamento') }}</dt><dd>{{ fattura.modalita_pagamento }}</dd>
        </div>
        <div><dt>{{ t('portale.fatture.imponibile') }}</dt><dd>{{ soldi(fattura.imponibile) }}</dd></div>
        <div v-for="(iva, i) in fattura.riepilogo_iva" :key="i">
          <dt>{{ iva.natura ? t('portale.fatture.iva_natura', { natura: iva.natura }) : t('portale.fatture.iva_aliquota', { aliquota: Number(iva.aliquota) }) }}</dt>
          <dd>{{ soldi(iva.imposta) }}</dd>
        </div>
        <div><dt>{{ t('portale.fatture.totale_documento') }}</dt><dd>{{ soldi(fattura.totale_documento) }}</dd></div>
      </dl>
    </div>

    <FatturaAzioni :fattura="fattura" @aggiornata="Object.assign(fattura, $event)" />
  </section>
</template>

<style scoped>
.fattura-resta {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
}

.fattura-resta strong {
  font-size: 1.625rem;
  letter-spacing: -0.02em;
}

.fattura-resta p {
  padding-top: 0.375rem;
}

.fattura-riga {
  padding: 0.625rem 0;
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  font-size: 0.875rem;
  border-bottom: 1px solid var(--app-clienti-border);
}

.fattura-riga:last-child {
  border-bottom: 0;
}

.fattura-riga__testa {
  display: flex;
  flex-direction: row;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}
</style>
