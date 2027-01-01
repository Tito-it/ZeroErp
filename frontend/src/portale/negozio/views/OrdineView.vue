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
import { useFileDownload } from '../../../core/composables/useFileDownload'
import { MANAGE_ICONS, STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { displayGiornoEsteso } from '../../../core/utils/date'
import { formatCurrency, formatQuantita } from '../../../core/utils/format'
import { labelOrCode } from '../../../core/utils/i18nLabel'
import { getOrdine, scaricaOrdinePdf } from '../api'
import { formatPrezzo, nomeFornitura } from '../formato'
import OrdineInseritoDa from '../components/OrdineInseritoDa.vue'
import RiepilogoTotali from '../components/RiepilogoTotali.vue'
import StatoVuoto from '../components/StatoVuoto.vue'
import TornaIndietro from '../components/TornaIndietro.vue'

const { t, te, locale } = useI18n()
const route = useRoute()
const { execute, loading, messaggioErrore } = useApiHandler()
const ordine = ref(null)
const { download, loading: inScarico } = useFileDownload()

// Scopo: scarica il PDF dell'ordine. ⛔ Se c'e' lo dice il dettaglio
//        (`pdf_disponibile`, col suo motivo): la rotta non lo produce.
// Il nome lo da' il backend; questo vale solo se non arriva.
const scaricaPdf = () => download(
  () => scaricaOrdinePdf(ordine.value.ordine_id), { fallbackFilename: [ordine.value.numero, 'pdf'].join('.') },
)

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
      <OrdineInseritoDa :canale="ordine.canale_origine" />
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
    <div class="ordine-pdf">
      <button
        type="button" class="negozio-btn" :disabled="!ordine.pdf_disponibile || inScarico" @click="scaricaPdf"
      >
        <i :class="MANAGE_ICONS.DOWNLOAD" aria-hidden="true" />
        {{ t('portale.negozio.ordini.scarica_pdf') }}
      </button>
      <span v-if="!ordine.pdf_disponibile && ordine.pdf_motivo_key" class="negozio-nota">
        {{ labelOrCode(t, te, ordine.pdf_motivo_key, ordine.pdf_motivo_key) }}
      </span>
    </div>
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

/* Il nome va a capo anche senza spazi; l'importo resta intero. */
.ordine-riga__testa > :first-child {
  min-width: 0;
  overflow-wrap: anywhere;
}

.ordine-riga__testa > :last-child {
  flex: none;
}

.ordine-riga__componente {
  padding-left: 0.75rem;
}

.ordine-riga + p,
.negozio-elenco + .negozio-nota {
  padding-top: 0.625rem;
}

.ordine-pdf {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.75rem;
}

.ordine-nota {
  margin: 0.375rem 0 0;
  white-space: pre-line;
}
</style>
