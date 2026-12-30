<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il riquadro dell'immagine di un articolo. ⏸️ Oggi e' sempre il segno
//        di ripiego: il file dell'immagine il cliente non lo puo' ancora
//        leggere (R-3 di brief-negozio-area-clienti §9). Quando la rotta c'e',
//        cambia questo componente e nessuna pagina.
import { MANAGE_ICONS } from '../../../core/constants'
</script>

<template>
  <span class="immagine-articolo" aria-hidden="true"><i :class="MANAGE_ICONS.ANTEPRIMA" /></span>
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
</style>
