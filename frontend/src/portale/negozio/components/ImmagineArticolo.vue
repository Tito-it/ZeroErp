<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il riquadro dell'immagine di un articolo: la miniatura, o (`intera`)
//        il file conservato. Senza immagine, mentre arriva e se non si legge
//        resta il segno di ripiego.
// ⭐ Il file sta dietro l'autenticazione, e il backend lo da' solo per un
//    articolo che il cliente vede (BB `useImmagineProtetta`). Una riga
//    d'immagine non cambia contenuto: la chiave della cache e' il suo id.
import { MANAGE_ICONS } from '../../../core/constants'
import { useImmagineProtetta } from '../../../core/composables/useImmagineProtetta'
import { leggiImmagineArticolo } from '../api'
import { useNegozioStore } from '../store'

const props = defineProps({
  immagineId: { type: Number, default: null },
  intera: { type: Boolean, default: false },
  // Il testo alternativo: vuoto quando accanto c'e' gia' il nome dell'articolo.
  alt: { type: String, default: '' },
})
const negozio = useNegozioStore()

const { url } = useImmagineProtetta(() => {
  const clienteId = negozio.clienteId
  const { immagineId, intera } = props
  return {
    chiave: clienteId && immagineId
      ? `articolo|${clienteId}|${immagineId}|${intera ? 'intera' : 'miniatura'}`
      : null,
    carica: () => leggiImmagineArticolo(clienteId, immagineId, { intera }),
  }
})
</script>

<template>
  <span class="immagine-articolo" :aria-hidden="alt ? undefined : 'true'">
    <img v-if="url" :src="url" :alt="alt">
    <i v-else :class="MANAGE_ICONS.ANTEPRIMA" />
  </span>
</template>

<style scoped>
.immagine-articolo {
  display: grid;
  place-items: center;
  overflow: hidden;
  font-size: 1.5rem;
  color: var(--app-clienti-accent);
  background: var(--app-clienti-accent-tenue);
  border-radius: var(--app-clienti-radius-sm);
}

.immagine-articolo img {
  width: 100%;
  height: 100%;
  object-fit: contain;
}
</style>
