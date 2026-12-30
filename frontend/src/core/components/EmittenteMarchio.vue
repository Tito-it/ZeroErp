<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
  Scopo: Il marchio di un'azienda emittente: il logo e, accanto, il nome
         piccolo su due righe al massimo (D-IS-5). `compatto` (il telefono) da'
         il solo logo, o il nome troncato se il logo non c'e' (D-IS-6).
  Note: ⭐ Una resa per la barra in alto (anche dell'area clienti, con `fonte`), la combo dell'emittente e le sue voci.
        Senza `id` e' «Tutti gli emittenti»: icona del palazzo e testo, anche
        da compatto.
        Il nome si legge sempre: a video, o come testo dell'immagine quando c'e'
        il solo logo.
-->
<script setup>
import { computed } from 'vue'
import { useImmagineSoggetto } from '../composables/useImmagineSoggetto'
import { FONTE_IMMAGINE } from '../api/immagini'
import { MANAGE_ICONS } from '../constants'

const props = defineProps({
  nome: { type: String, default: '' },
  // `emittente_fiscale_id`; null = «Tutti gli emittenti».
  id: { type: Number, default: null },
  impronta: { type: String, default: null },
  // Da quale porta si legge il logo; con quella dell'area clienti `id` non serve.
  fonte: { type: String, default: FONTE_IMMAGINE.AZIENDA },
  compatto: { type: Boolean, default: false },
})

const { url, inAttesa, scarta } = useImmagineSoggetto(() => ({
  fonte: props.fonte, id: props.id, impronta: props.impronta,
}))
const soloLogo = computed(() => props.compatto && !!url.value)
const tutti = computed(() => props.fonte === FONTE_IMMAGINE.AZIENDA && props.id === null)
// L'icona tiene il posto del logo che non c'e'. Da compatto lo spazio serve al
// nome, e mentre il logo arriva non lampeggia.
const conIcona = computed(() =>
  !url.value && !inAttesa.value && (!props.compatto || tutti.value))
</script>

<template>
  <span class="marchio">
    <span v-if="url" class="marchio-logo">
      <img :src="url" :alt="soloLogo ? nome : ''" @error="scarta" />
    </span>
    <i v-else-if="conIcona" :class="MANAGE_ICONS.BUILDING" class="marchio-icona" aria-hidden="true" />
    <span
      v-if="!soloLogo"
      class="marchio-nome"
      :class="{ 'marchio-nome--riga': compatto }"
      :title="nome"
    >{{ nome }}</span>
  </span>
</template>

<style scoped>
.marchio {
  display: inline-flex;
  align-items: center;
  gap: 0.5rem;
  min-width: 0;
  max-width: 100%;
}

/* Fondo bianco sempre: un logo nero su trasparente, sulla barra scura, non si
   vedrebbe. Alto 32 px coi bordi, largo quanto serve fino a un massimo. */
.marchio-logo {
  flex: none;
  display: inline-flex;
  padding: 2px 4px;
  background: var(--app-marchio-bg);
  border-radius: var(--app-border-radius);
}

.marchio-logo img {
  display: block;
  width: auto;
  height: 28px;
  max-width: 8rem;
  object-fit: contain;
}

.marchio-icona {
  flex: none;
  font-size: 0.9rem;
  color: var(--app-icon-color);
}

.marchio-nome {
  display: -webkit-box;
  -webkit-box-orient: vertical;
  -webkit-line-clamp: 2;
  line-clamp: 2;
  min-width: 0;
  max-width: 14rem;
  overflow: hidden;
  font-size: 0.75rem;
  line-height: 1.2;
  text-align: left;
  white-space: normal;
  overflow-wrap: break-word;
}

.marchio-nome--riga {
  display: block;
  max-width: 6rem;
  white-space: nowrap;
  text-overflow: ellipsis;
}

/* Sotto il desktop la barra e' piena: un logo molto orizzontale si
   rimpicciolisce, non finisce sotto le iniziali o contro il titolo. */
@media (max-width: 1023.98px) {
  .marchio-logo img {
    max-width: 4rem;
  }
}
</style>
