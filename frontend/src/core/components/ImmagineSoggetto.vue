<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
  Scopo: L'immagine di un soggetto (la foto di una persona, il logo di
         un'azienda), o il suo ripiego: lo slot di default, cioe' le iniziali,
         un'icona o niente, deciso da chi la monta.
  Note: riempie il contenitore, che ne da' misura e forma. `intera` la mostra
        tutta (un logo); senza, riempie e taglia i bordi (una foto).
-->
<script setup>
import { useImmagineSoggetto } from '../composables/useImmagineSoggetto'

const props = defineProps({
  // `FONTE_IMMAGINE` (core/api/immagini) e l'id che quella fonte vuole.
  fonte: { type: String, required: true },
  id: { type: [String, Number], default: null },
  // L'impronta dal profilo o dal dettaglio; null = nessuna immagine.
  impronta: { type: String, default: null },
  // Vuoto quando il nome e' gia' scritto accanto.
  alt: { type: String, default: '' },
  intera: { type: Boolean, default: false },
})

const { url, scarta } = useImmagineSoggetto(() => props)
</script>

<template>
  <img
    v-if="url"
    :src="url"
    :alt="alt"
    class="immagine-soggetto"
    :class="{ 'immagine-soggetto--intera': intera }"
    @error="scarta"
  />
  <slot v-else />
</template>

<style scoped>
.immagine-soggetto {
  display: block;
  width: 100%;
  height: 100%;
  object-fit: cover;
  border-radius: inherit;
}

.immagine-soggetto--intera {
  object-fit: contain;
}
</style>
