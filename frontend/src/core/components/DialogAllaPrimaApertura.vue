<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un dialog il cui file si scarica alla PRIMA APERTURA e poi resta
//        montato (2026-12-30, regola del 2, ok Tid). Per i dialog che stanno in
//        un punto sempre montato (`App.vue`, il layout): importati in modo
//        statico finiscono nel bundle d'avvio, coi componenti PrimeVue che
//        usano, anche per chi non li apre mai.
//
// Uso (il loader si dichiara nello script, non nel template):
//   const caricaDialog = () => import('./EventoAgendaDialog.vue')
//   <DialogAllaPrimaApertura v-model:visible="visibile" :carica="caricaDialog" />
//   Ogni altro attributo passa al dialog.
//
// ⚠️ Il dialog si monta CHIUSO e si apre al tick dopo, come in
//    `DocumentoDrawerHost`: chi si prepara sul passaggio di `visible` a true lo
//    vede anche la prima volta.
// ⚠️ Un file che non arriva (deploy nuovo con la scheda vecchia, rete caduta) va
//    DETTO, e lo stato del chiamante torna chiuso: rimasto true, il clic dopo
//    non farebbe niente.
import { nextTick, ref, shallowRef, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useNotify } from '../composables/useNotify'

defineOptions({ inheritAttrs: false })

const props = defineProps({
  visible: { type: Boolean, required: true },
  // () => import('./IlDialog.vue')
  carica: { type: Function, required: true },
})
const emit = defineEmits(['update:visible'])

const { t } = useI18n()
const notify = useNotify()

const dialog = shallowRef(null)
const pronto = ref(false)
let inCorso = false

watch(() => props.visible, async (aperto) => {
  if (!aperto || dialog.value || inCorso) return
  inCorso = true
  try {
    dialog.value = (await props.carica()).default
  } catch (err) {
    console.error('Dialog non caricato', err)
    // Richiuso nell'attesa: nessuno aspetta piu' niente.
    if (!props.visible) return
    notify.error(t('core.dialog_alla_prima_apertura.caricamento_fallito'))
    emit('update:visible', false)
    return
  } finally {
    inCorso = false
  }
  await nextTick()
  pronto.value = true
}, { immediate: true })
</script>

<template>
  <component
    :is="dialog"
    v-if="dialog"
    v-bind="$attrs"
    :visible="pronto && visible"
    @update:visible="v => emit('update:visible', v)"
  />
</template>
