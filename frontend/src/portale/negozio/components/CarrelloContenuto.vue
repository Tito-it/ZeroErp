<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le righe, la consegna, il riepilogo e la conferma. ⭐ Se il carrello si
//        puo' confermare, e perche' no, lo dice il backend (`confermabile`,
//        `motivi`): gli stessi motivi con cui la conferma si fermerebbe.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { NAV_ICONS } from '../../../core/navigation'
import { STATUS_ICONS } from '../../../core/constants'
import { formatCurrency } from '../../../core/utils/format'
import { useNegozioStore } from '../store'
import AvvisoNegozio from './AvvisoNegozio.vue'
import BarraAzione from './BarraAzione.vue'
import CarrelloRiga from './CarrelloRiga.vue'
import RiepilogoTotali from './RiepilogoTotali.vue'
import SceltaConsegna from './SceltaConsegna.vue'
import StatoVuoto from './StatoVuoto.vue'
import TornaIndietro from './TornaIndietro.vue'

const emit = defineEmits(['confermato'])
const { t } = useI18n()
const negozio = useNegozioStore()

const motivi = computed(() => negozio.carrello?.motivi ?? [])
const parziale = computed(() => negozio.righe.some((r) => !['PRONTA', 'RISPOSTA'].includes(r.stato)))

async function conferma() {
  const ordine = await negozio.conferma()
  if (ordine) emit('confermato', ordine)
  else globalThis.scrollTo?.({ top: 0 })
}
</script>

<template>
  <div v-if="!negozio.carrello && negozio.inLettura" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
  <StatoVuoto v-else-if="!negozio.carrello" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.errore_titolo')">
    <button type="button" class="negozio-btn" @click="negozio.caricaCarrello()">{{ t('portale.negozio.riprova') }}</button>
  </StatoVuoto>
  <StatoVuoto
    v-else-if="!negozio.righe.length"
    :icona="NAV_ICONS.NEGOZIO_CARRELLO"
    :titolo="t('portale.negozio.carrello.vuoto_titolo')"
    :testo="t('portale.negozio.carrello.vuoto_testo')"
  >
    <RouterLink :to="{ name: 'portale-home' }" class="negozio-btn negozio-btn--pieno">
      {{ t('portale.negozio.carrello.vai_al_catalogo') }}
    </RouterLink>
  </StatoVuoto>
  <section v-else class="negozio-pagina negozio-pagina--stretta">
    <TornaIndietro />
    <header class="negozio-testata">
      <h1>{{ t('nav_menu.portale.carrello') }}</h1>
      <p>{{ t('portale.negozio.carrello.articoli', { n: negozio.righe.length }, negozio.righe.length) }}</p>
    </header>

    <AvvisoNegozio v-if="negozio.rifiuto" tono="warn" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.carrello.non_partito')">
      {{ negozio.rifiuto.messaggio || t('portale.negozio.errore_titolo') }}
      {{ negozio.rifiuto.soluzione }}
    </AvvisoNegozio>
    <AvvisoNegozio v-if="motivi.length" tono="warn" :icona="STATUS_ICONS.INFO" :titolo="t('portale.negozio.carrello.non_confermabile')">
      <ul class="carrello-motivi">
        <li v-for="m in motivi" :key="m.codice">{{ t(`portale.negozio.motivo.${m.motivo_key}`, { n: m.righe }, m.righe) }}</li>
      </ul>
    </AvvisoNegozio>

    <div class="negozio-card">
      <ul class="negozio-elenco">
        <CarrelloRiga v-for="r in negozio.righe" :key="r.riga_id" :riga="r" />
      </ul>
      <RouterLink :to="{ name: 'portale-home' }" class="carrello-altri">{{ t('portale.negozio.carrello.altri_articoli') }}</RouterLink>
    </div>

    <!-- Il carrello nasce con la consegna abituale gia' scelta: qui si legge,
         e si cambia per questo ordine. -->
    <SceltaConsegna
      class="negozio-card"
      :cliente-id="negozio.clienteId"
      :consegna="negozio.carrello.consegna"
      :titolo="t('portale.negozio.consegna.titolo')"
      :scegli="negozio.scegliConsegna"
      :occupato="negozio.inScrittura"
    />
    <RiepilogoTotali
      :documento="negozio.carrello"
      :iva-inclusa="negozio.ivaInclusa"
      :nota="parziale ? t('portale.negozio.totali.solo_con_prezzo') : ''"
    />
    <p class="negozio-nota">{{ t('portale.negozio.carrello.nota_conferma') }}</p>

    <BarraAzione :etichetta="t('portale.negozio.totali.totale_con_iva')" :valore="formatCurrency(negozio.carrello.totale_con_iva)">
      <button
        type="button"
        class="negozio-btn negozio-btn--pieno negozio-btn--grande"
        :disabled="!negozio.carrello.confermabile || negozio.inScrittura || negozio.inConferma"
        @click="conferma"
      >
        <i v-if="negozio.inConferma" :class="STATUS_ICONS.CARICAMENTO" aria-hidden="true" />
        {{ t('portale.negozio.carrello.conferma') }}
      </button>
    </BarraAzione>
  </section>
</template>

<style scoped>
.carrello-motivi {
  margin: 0.25rem 0 0;
  padding-left: 1rem;
}

.carrello-altri {
  min-height: var(--app-clienti-tocco);
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 0.875rem;
  font-weight: 600;
  color: var(--app-clienti-accent);
  border-top: 1px solid var(--app-clienti-border);
}
</style>
