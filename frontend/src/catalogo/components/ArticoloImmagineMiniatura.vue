<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la miniatura di un'immagine di un articolo, per l'operatore. Riempie
//        il contenitore. Se il file non si legge, l'icona e la scritta: qui
//        l'immagine e' il dato, e un riquadro vuoto sembrerebbe caricamento.
import { useI18n } from 'vue-i18n'
import { useImmagineProtetta } from '../../core/composables/useImmagineProtetta'
import { MANAGE_ICONS } from '../../core/constants'
import { leggiArticoloImmagine } from '../api/catalogo'

const props = defineProps({
  articoloId: { type: String, required: true },
  immagineId: { type: Number, required: true },
  impronta: { type: String, required: true },
  alt: { type: String, default: '' },
})

const { t } = useI18n()
const { url, inAttesa, scarta } = useImmagineProtetta(() => ({
  chiave: `articolo|${props.articoloId}|${props.immagineId}|${props.impronta}`,
  carica: () => leggiArticoloImmagine(props.articoloId, props.immagineId),
}))
</script>

<template>
  <img v-if="url" :src="url" :alt="alt" class="articolo-miniatura" @error="scarta" />
  <i v-else-if="inAttesa" :class="MANAGE_ICONS.CARICAMENTO" aria-hidden="true" />
  <span v-else class="articolo-miniatura-assente">
    <i :class="MANAGE_ICONS.IMMAGINI_E_TESTI" aria-hidden="true" />
    {{ t('catalogo.contenuti.non_leggibile') }}
  </span>
</template>

<style scoped>
.articolo-miniatura {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: contain;
}

.articolo-miniatura-assente {
  display: grid;
  gap: 0.25rem;
  justify-items: center;
  padding: 0.5rem;
  font-size: 0.8rem;
  text-align: center;
}
</style>
