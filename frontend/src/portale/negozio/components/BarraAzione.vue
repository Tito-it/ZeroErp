<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la barra che galleggia in fondo a una pagina del negozio con la sua
//        cifra e il suo gesto (metti nel carrello, conferma l'ordine). Finche'
//        c'e', sul telefono prende il posto della navigazione in basso: il
//        layout la conta (`negozio.barreAzione`).
import { onBeforeUnmount, onMounted } from 'vue'
import { useNegozioStore } from '../store'

defineProps({
  etichetta: { type: String, default: '' },
  valore: { type: String, default: '' },
})

const negozio = useNegozioStore()
onMounted(() => { negozio.barreAzione++ })
onBeforeUnmount(() => { negozio.barreAzione-- })
</script>

<template>
  <div class="barra-azione app-clienti-vetro">
    <span class="barra-azione__cifra">
      <span v-if="etichetta" class="barra-azione__etichetta">{{ etichetta }}</span>
      <strong v-if="valore">{{ valore }}</strong>
    </span>
    <slot />
  </div>
</template>

<style scoped>
.barra-azione {
  position: fixed;
  z-index: 10;
  left: 14px;
  right: 14px;
  bottom: 14px;
  max-width: 40rem;
  min-height: 72px;
  margin: 0 auto;
  padding: 0.5rem 0.5rem 0.5rem 1.375rem;
  box-sizing: border-box;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
  border-radius: 36px;
}

.barra-azione__cifra {
  min-width: 0;
  display: flex;
  flex-direction: column;
  font-size: 1.125rem;
}

.barra-azione__etichetta {
  font-size: 0.75rem;
}
</style>
