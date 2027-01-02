<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il segno «Inserito da» su un ordine che il cliente non ha confermato
//        nel negozio: l'ha scritto l'azienda (R-15 del brief del negozio,
//        Tid 2026-12-31). L'ordine nato dal negozio e' la norma e non porta
//        niente.
// Note: ⛔ Il canale e' quello che dice il backend (`canale_origine`, l'ENUM
//       `config.canale_origine`): non si deduce dal numero ne' dallo stato. Un
//       ordine senza canale non porta il segno.
//       Il nome e' quello dell'azienda da cui si entra: gli ordini che il
//       cliente legge sono della stessa azienda della sua veste.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useAziendaDellArea } from '../../aziendaDellArea'

// Il canale dell'ordine confermato dal cliente nel negozio.
const CANALE_NEGOZIO = 'SHOP'

const props = defineProps({
  canale: { type: String, default: null },
})

const { t } = useI18n()
const azienda = useAziendaDellArea()

const visibile = computed(() => !!props.canale && props.canale !== CANALE_NEGOZIO)
const testo = computed(() => azienda.value?.nome
  ? t('portale.negozio.ordini.inserito_da', { nome: azienda.value.nome })
  : t('portale.negozio.ordini.inserito_dall_azienda'))
</script>

<template>
  <span v-if="visibile" class="negozio-nota ordine-inserito-da">{{ testo }}</span>
</template>

<style scoped>
/* In testa al dettaglio sta sotto la data; nella card e' una riga sua. */
.ordine-inserito-da {
  display: block;
}

.negozio-testata > .ordine-inserito-da {
  margin-top: 0.25rem;
}
</style>
