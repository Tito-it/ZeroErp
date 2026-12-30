<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: i segni della vendita nella testata di un ordine o di una bolla:
//        l'ordine che non ha scritto un operatore (il negozio), il cliente sospeso con la vendita ancora da confermare, la vendita
//        confermata (chi e quando), e la conferma per mail di un ordine del
//        negozio. Niente da dire → niente a video.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Tag from 'primevue/tag'
import { displayTimestamp } from '../../core/utils/date'
import { labelOrCode } from '../../core/utils/i18nLabel'
import { statoInvioNegozioSeverity } from '../../core/utils/severity'
import { venditaDaConfermare } from '../composables/useVenditaAzioni'
import { CANALE_OPERATORE } from '../constants'

const props = defineProps({ documento: { type: Object, required: true } })
const { t, te } = useI18n()

// Il canale c'e' sul solo ordine. Quello dell'operatore e' la norma: non si dice.
const canale = computed(() => {
  const codice = props.documento.canale_origine
  return codice && codice !== CANALE_OPERATORE ? labelOrCode(t, te, `vendite.ordini.canale.${codice}`, codice) : null
})
const daConfermare = computed(() => venditaDaConfermare(props.documento))
const mail = computed(() => props.documento.conferma_mail_stato ?? null)
const mailLabel = computed(() => t('vendite.vendita.mail', {
  stato: labelOrCode(t, te, `shop.stato_invio.${mail.value}`, mail.value),
}))
</script>

<template>
  <Tag v-if="canale" v-tooltip.bottom="t('vendite.ordini.canale_spiegazione')" :value="canale" severity="info" />
  <Tag
    v-if="daConfermare" v-tooltip.bottom="t('vendite.vendita.sospeso_spiegazione')"
    :value="t('vendite.vendita.sospeso')" severity="warn"
  />
  <Tag
    v-else-if="documento.vendita_confermata_at"
    v-tooltip.bottom="t('vendite.vendita.confermata_da', {
      chi: documento.vendita_confermata_da || '—', quando: displayTimestamp(documento.vendita_confermata_at),
    })"
    :value="t('vendite.vendita.confermata')" severity="success"
  />
  <Tag
    v-if="mail" v-tooltip.bottom="documento.conferma_mail_ultimo_errore || undefined"
    :value="mailLabel" :severity="statoInvioNegozioSeverity(mail)"
  />
</template>
