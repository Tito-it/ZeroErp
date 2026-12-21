<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: VEDERE un file senza scaricarlo. Il chiamante dice che file e' e come
//        si legge; il dialog lo legge, lo mostra (`AnteprimaFile`) e offre
//        «Scarica» sul file gia' letto, senza una seconda chiamata.
//
// Uso:
//   const fileDaVedere = ref(null)
//   <VediFileButton :nome="f.nome" :mime="f.mime"
//     @click="fileDaVedere = { nome: f.nome, carica: async () => blob }" />
//   <AnteprimaFileDialog v-model:file="fileDaVedere" />
//
// ⭐ `carica` torna il Blob, o `{ blob, fileName }` come gli store dei documenti:
//    il nome che arriva dal backend vince su quello chiesto.
// ⚠️ L'errore si dice DENTRO il dialog, e il corpo di un errore su una rotta di
//    download e' a sua volta un blob (`messaggioErroreDownload`).
import { ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Message from 'primevue/message'
import AppDialog from './AppDialog.vue'
import AnteprimaFile from './AnteprimaFile.vue'
import FormFooter from './FormFooter.vue'
import { messaggioErroreDownload } from '../composables/useFileDownload'
import { downloadBlob } from '../utils/download'
import { MANAGE_ICONS, STATUS_ICONS } from '../constants'

const props = defineProps({
  // `{ nome, carica }`, o `null` a dialog chiuso.
  file: { type: Object, default: null },
})
const emit = defineEmits(['update:file'])

const { t } = useI18n()

const nome = ref('')
const blob = ref(null)
const errore = ref(null)
const caricamento = ref(false)
// Il numero dell'ultima lettura: quella di un file chiuso o cambiato si scarta.
let lettura = 0

watch(
  () => props.file,
  async (file) => {
    const mia = ++lettura
    blob.value = null
    errore.value = null
    caricamento.value = false
    if (!file) return
    nome.value = file.nome || ''
    caricamento.value = true
    try {
      const esito = await file.carica()
      if (mia !== lettura) return
      blob.value = esito?.blob ?? esito
      if (esito?.fileName) nome.value = esito.fileName
    } catch (err) {
      const messaggio = await messaggioErroreDownload(err)
      if (mia === lettura) errore.value = messaggio || t('core.anteprima_file.errore')
    } finally {
      if (mia === lettura) caricamento.value = false
    }
  },
  { immediate: true },
)
</script>

<template>
  <AppDialog
    :visible="file !== null"
    :header="nome || t('core.anteprima_file.titolo')"
    width="xl"
    @update:visible="emit('update:file', null)"
  >
    <div v-if="caricamento" class="app-loading">
      <i class="app-spinner-in-corso" :class="STATUS_ICONS.CARICAMENTO" />
    </div>
    <Message v-else-if="errore" severity="warn" :closable="false">{{ errore }}</Message>
    <AnteprimaFile v-else :blob="blob" :nome="nome" />

    <template #footer="{ chiudi }">
      <div class="app-drawer-footer-azioni">
        <Button
          :icon="MANAGE_ICONS.DOWNLOAD"
          :label="t('core.anteprima_file.scarica')"
          severity="secondary"
          outlined
          :disabled="!blob"
          @click="downloadBlob(blob, nome)"
        />
        <FormFooter close-only @cancel="chiudi" />
      </div>
    </template>
  </AppDialog>
</template>
