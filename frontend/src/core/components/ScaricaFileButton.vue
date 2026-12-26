<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il pulsante a icona «Scarica» accanto a un file di un elenco, gemello
//        di `VediFileButton`. C'e' sempre: ogni file si puo' scaricare.
//
// Uso:
//   <VediFileButton :nome="f.nome" :mime="f.mime" @click="vedi(f)" />
//   <ScaricaFileButton @click="scarica(f)" />
//
// ⭐ Il pulsante non scarica: la rotta e il nome li conosce il chiamante
//    (`downloadBlob`, `useFileDownload`). Il nome accessibile e' lo stesso del
//    tooltip, perche' il pulsante non ha testo.
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import { MANAGE_ICONS } from '../constants'

const emit = defineEmits(['click'])

const { t } = useI18n()
</script>

<template>
  <Button
    :icon="MANAGE_ICONS.DOWNLOAD"
    text
    rounded
    size="small"
    v-tooltip.top="t('core.anteprima_file.scarica')"
    :aria-label="t('core.anteprima_file.scarica')"
    @click="emit('click')"
  />
</template>
