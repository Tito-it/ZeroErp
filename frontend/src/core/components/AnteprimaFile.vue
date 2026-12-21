<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: MOSTRA un file che si ha gia' in mano (`blob`): PDF in un riquadro,
//        immagine, testo. La sede unica: la usano `AnteprimaFileDialog` e il
//        dialog di emissione. Che cosa si mostra lo decide `anteprimaFile.js`.
// ⚠️ Il PDF lo disegna il browser: dove non sa farlo (i telefoni Android,
//    `pdfViewerEnabled` falso) lo si dice, invece di un riquadro vuoto.
// ⭐ Un testo lungo si mostra fino a `MAX_TESTO`, e lo si dice.
import { computed, onBeforeUnmount, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import { ANTEPRIMA, perAnteprima, tipoAnteprima } from '../utils/anteprimaFile'

const props = defineProps({
  blob: { type: Object, default: null },
  nome: { type: String, default: '' },
  // Altezza del riquadro (CSS).
  altezza: { type: String, default: '65vh' },
})

const { t } = useI18n()

const MAX_TESTO = 200 * 1024

const url = ref(null)
const testo = ref('')
const tipo = computed(() => (props.blob ? tipoAnteprima(props.nome, props.blob.type) : null))
const pdfNonDisegnabile = computed(
  () => tipo.value === ANTEPRIMA.PDF && navigator.pdfViewerEnabled === false,
)
const troncato = computed(() => tipo.value === ANTEPRIMA.TESTO && props.blob.size > MAX_TESTO)

function rilascia() {
  if (url.value) URL.revokeObjectURL(url.value)
  url.value = null
  testo.value = ''
}

watch(
  () => [props.blob, props.nome],
  async ([blob]) => {
    rilascia()
    if (!tipo.value) return
    if (tipo.value === ANTEPRIMA.TESTO) {
      const letto = await blob.slice(0, MAX_TESTO).text()
      // Nel frattempo il file puo' essere cambiato.
      if (blob === props.blob) testo.value = letto
      return
    }
    url.value = URL.createObjectURL(perAnteprima(blob, props.nome))
  },
  { immediate: true },
)
onBeforeUnmount(rilascia)
</script>

<template>
  <Message v-if="blob && !tipo" severity="info" :closable="false">
    {{ t('core.anteprima_file.non_visibile') }}
  </Message>
  <Message v-else-if="pdfNonDisegnabile" severity="info" :closable="false">
    {{ t('core.anteprima_file.pdf_non_disegnabile') }}
  </Message>
  <iframe
    v-else-if="tipo === ANTEPRIMA.PDF && url"
    :src="url"
    :title="nome"
    class="anteprima-file__pdf"
    :style="{ height: altezza }"
  />
  <div
    v-else-if="tipo === ANTEPRIMA.IMMAGINE && url"
    class="anteprima-file__immagine"
    :style="{ maxHeight: altezza }"
  >
    <img :src="url" :alt="nome" />
  </div>
  <template v-else-if="tipo === ANTEPRIMA.TESTO">
    <pre class="app-preview-box anteprima-file__testo" :style="{ maxHeight: altezza }">{{ testo }}</pre>
    <small v-if="troncato" class="app-text-muted">{{ t('core.anteprima_file.troncato') }}</small>
  </template>
</template>

<style scoped>
.anteprima-file__pdf {
  display: block;
  width: 100%;
  border: 1px solid var(--app-card-border);
  border-radius: var(--app-border-radius);
}
.anteprima-file__immagine {
  overflow: auto;
  text-align: center;
}
.anteprima-file__immagine img {
  max-width: 100%;
}
.anteprima-file__testo {
  margin: 0;
  overflow: auto;
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}
</style>
