<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il prezzo di una voce (catalogo, scheda), o perche' non c'e'. Un
//        omaggio si chiama omaggio, non «€ 0,00» (Q-17-bis).
import { useI18n } from 'vue-i18n'
import { useNegozioStore } from '../store'
import { formatPrezzo, prezzoDellaVoce } from '../formato'

defineProps({
  // Una riga del catalogo o un'unita' della scheda, coi sette campi del prezzo.
  voce: { type: Object, required: true },
})
const { t } = useI18n()
const negozio = useNegozioStore()
</script>

<template>
  <span v-if="voce.omaggio && voce.ordinabile">
    <strong>{{ t('portale.negozio.prezzo.omaggio') }}</strong>
  </span>
  <span v-else-if="voce.ordinabile">
    <strong>{{ formatPrezzo(prezzoDellaVoce(voce, negozio.ivaInclusa)) }}</strong>
    <span class="negozio-nota"> / {{ voce.uom_codice }}</span>
  </span>
  <span v-else class="negozio-nota">{{ t(`portale.negozio.prezzo.${voce.motivo_key}`) }}</span>
</template>
