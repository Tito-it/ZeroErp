<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il pulsante a icona «Vedi» accanto a un file di un elenco. Si mostra
//        solo se il file si sa mostrare (`tipoAnteprima`): Word, Excel e i tipi
//        sconosciuti si scaricano soltanto.
//
// Uso:
//   <VediFileButton :nome="f.nome" :mime="f.mime" @click="fileDaVedere = …" />
//   <AnteprimaFileDialog v-model:file="fileDaVedere" />
//
// ⭐ Il pulsante non legge il file: cosa aprire lo decide il chiamante, che
//    conosce la rotta (`{ nome, carica }` di `AnteprimaFileDialog`).
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import { tipoAnteprima } from '../utils/anteprimaFile'
import { MANAGE_ICONS } from '../constants'

const props = defineProps({
  nome: { type: String, default: '' },
  // Il tipo dichiarato; assente o `application/octet-stream`, decide l'estensione.
  mime: { type: String, default: '' },
})
const emit = defineEmits(['click'])

const { t } = useI18n()
const visibile = computed(() => tipoAnteprima(props.nome, props.mime) !== null)
</script>

<template>
  <Button
    v-if="visibile"
    :icon="MANAGE_ICONS.INSPECT"
    text
    rounded
    size="small"
    v-tooltip.top="t('core.anteprima_file.vedi')"
    :aria-label="t('core.anteprima_file.vedi')"
    @click="emit('click')"
  />
</template>
