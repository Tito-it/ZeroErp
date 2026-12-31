<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il ritorno alla pagina di sopra, col suo nome («← Ordini»). Sta sempre
//        nello stesso posto, prima del titolo, a ogni larghezza (Tid,
//        2026-12-30: prima era una freccia al posto del logo, e solo sul
//        telefono). Dove porta lo dice la rotta (`meta.indietro`); senza, o se
//        la veste non puo' aprire quella pagina (il fornitore non ha il
//        catalogo), non si vede.
// Note: ⭐ Se si arriva proprio da quella pagina si torna al suo indirizzo
//       com'era: il catalogo tiene ricerca e categoria.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRoute, useRouter } from 'vue-router'
import { MANAGE_ICONS } from '../../../core/constants'
import { useAuthStore } from '../../../stores/auth'
import { vestePuoAprire } from '../../navigazione'

const { t } = useI18n()
const route = useRoute()
const router = useRouter()
const auth = useAuthStore()

const meta = computed(() => {
  const nome = route.meta.indietro
  if (!nome) return null
  const sopra = router.resolve({ name: nome })
  if (!vestePuoAprire(sopra.meta, auth.ruoloApplicativo)) return null
  const daDove = globalThis.history?.state?.back
  const prima = daDove ? router.resolve(daDove) : null
  return {
    to: prima?.name === nome ? prima.fullPath : sopra.fullPath,
    etichetta: t(`nav_menu.portale.${sopra.meta.menuKey}`),
  }
})
</script>

<template>
  <RouterLink v-if="meta" :to="meta.to" class="torna-indietro" :aria-label="t('portale.area.torna_a', { pagina: meta.etichetta })">
    <i :class="MANAGE_ICONS.BACK" aria-hidden="true" />{{ meta.etichetta }}
  </RouterLink>
</template>

<style scoped>
.torna-indietro {
  align-self: flex-start;
  justify-self: start;
  width: fit-content;
  min-height: var(--app-clienti-tocco);
  display: flex;
  align-items: center;
  gap: 0.5rem;
  font-size: 0.875rem;
  font-weight: 600;
  text-decoration: none;
  color: var(--app-clienti-accent);
}

.torna-indietro:hover {
  color: var(--app-clienti-accent-hover);
}
</style>
