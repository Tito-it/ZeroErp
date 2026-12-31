<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'azienda da cui si entra nell'area clienti: il suo marchio (logo e
//        nome), o quello del programma se non si legge. Porta al catalogo, per
//        chi ce l'ha.
// Note: lo monta `AreaClientiLayout`, in due posti secondo lo schermo: dentro
//       la barra sullo schermo largo, in una riga sua sopra la barra sul
//       telefono.
import { useI18n } from 'vue-i18n'
import { RouterLink } from 'vue-router'
import EmittenteMarchio from '../../core/components/EmittenteMarchio.vue'
import LogoBrand from '../../core/components/LogoBrand.vue'
import { FONTE_IMMAGINE } from '../../core/api/immagini'

defineProps({
  // `{ nome, immagine_sha256 }`; null = non si e' letta.
  azienda: { type: Object, default: null },
  conCatalogo: { type: Boolean, default: false },
})

const { t } = useI18n()
</script>

<template>
  <component
    :is="conCatalogo ? RouterLink : 'div'"
    class="area-azienda"
    :to="conCatalogo ? { name: 'portale-home' } : undefined"
    :title="conCatalogo ? t('portale.area.torna_a', { pagina: t('nav_menu.portale.catalogo') }) : undefined"
  >
    <EmittenteMarchio
      v-if="azienda"
      :fonte="FONTE_IMMAGINE.AZIENDA_DELL_AREA"
      :nome="azienda.nome"
      :impronta="azienda.immagine_sha256"
    />
    <LogoBrand v-else :show-text="false" />
  </component>
</template>

<style scoped>
.area-azienda {
  flex: none;
  min-width: 0;
  min-height: var(--app-clienti-tocco);
  display: flex;
  align-items: center;
  color: inherit;
  text-decoration: none;
  border-radius: var(--app-clienti-radius-sm);
}

.area-azienda:focus-visible {
  outline: 2px solid var(--app-clienti-accent);
  outline-offset: 2px;
}
</style>
