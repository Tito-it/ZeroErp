<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Il reseller di un cliente (brief-db-reseller §6.5, punti 2 e 3): la
//        scelta fra i reseller che la sua azienda ha in uso, o il ritiro di
//        quello che ha. Un gesto, una chiamata (`POST /clienti/<id>/reseller/`).
// Note: ⭐ Si apre solo da un cliente che esiste (D-R-29, Tid 2026-12-19): il
//        picker vuole il suo billing account. Il form di creazione non lo chiede.
//        ⭐ Nessuna regola qui: quali reseller si possono dare lo dice il DB
//        (`fn_resellers_proponibili`: la sua azienda, accesi, non ritirati), e i
//        rifiuti (documenti, famiglia, altra azienda) sono dei suoi guard. Il
//        dialog sceglie e manda.
//        ⚠️ Il reseller che il cliente ha, se ritirato, non torna fra i proposti:
//        il dialog parte vuoto, e «Togli il reseller» resta il gesto per lui.

import { ref, computed, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { lookupResellersCliente, assegnaResellerCliente } from '../api/anagrafiche'
import AppDialog from '../../core/components/AppDialog.vue'
import FormFooter from '../../core/components/FormFooter.vue'
import Select from 'primevue/select'
import Button from 'primevue/button'
import Message from 'primevue/message'

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()
// Un'istanza sua per la lettura dei proposti: il suo `loading` non spegne i
// pulsanti, e un suo errore non accende il campo.
const { execute: executeLettura, loading: caricamento } = useApiHandler()

// `resellerAttualeId`: il reseller che il cliente ha (`ba_reseller_id` del
// dettaglio), `null` se nessuno.
const props = defineProps({
  visible: { type: Boolean, default: false },
  clienteId: { type: Number, default: null },
  resellerAttualeId: { type: Number, default: null },
})
const emit = defineEmits(['update:visible', 'saved'])

const proposti = ref([])
// I proposti sono stati LETTI: una lettura fallita (o in corso) non dice che
// l'azienda non ha reseller, e l'avviso non deve dirlo.
const letti = ref(false)
const scelta = ref(null)

const opzioni = computed(() => proposti.value.map((r) => ({
  id: r.id,
  etichetta: `${r.codice} — ${r.descrizione}`,
})))
const nessunoProponibile = computed(() => letti.value && proposti.value.length === 0)
const cambiata = computed(() => scelta.value != null && scelta.value !== props.resellerAttualeId)

// D-14: uscire con una scelta fatta chiede (AppDialog `conferma-uscita`).
const fotografia = useFotografiaDialog(
  () => ({ scelta: scelta.value }),
  { visibile: () => props.visible, fissaAllApertura: false },
)

// All'apertura: i proposti di adesso, e il reseller attuale se e' fra loro.
watch(() => props.visible, async (v) => {
  if (!v || !props.clienteId) return
  proposti.value = []
  letti.value = false
  scelta.value = null
  fotografia.fissa()
  const res = await executeLettura(() => lookupResellersCliente(props.clienteId))
  if (!props.visible) return
  // useApiHandler.execute ritorna null SOLO su errore (il toast l'ha gia' detto).
  if (res === null) return
  proposti.value = res?.results ?? []
  letti.value = true
  if (proposti.value.some((r) => r.id === props.resellerAttualeId)) {
    scelta.value = props.resellerAttualeId
  }
  fotografia.fissa()
})

function chiudi() {
  emit('update:visible', false)
}

// Scopo: manda la scelta (`null` toglie il reseller) e, se riesce, avvisa il
//        drawer, che rilegge il dettaglio.
async function scrivi(resellerId, successMessage) {
  if (loading.value || !props.clienteId) return
  const res = await execute(
    () => assegnaResellerCliente(props.clienteId, resellerId),
    { successMessage },
  )
  // useApiHandler.execute ritorna null SOLO su errore.
  if (res !== null) {
    emit('saved', res)
    chiudi()
  }
}

function conferma() {
  if (!cambiata.value) return
  scrivi(scelta.value, t('anagrafiche.clienti.reseller_assegnato'))
}

function togli() {
  scrivi(null, t('anagrafiche.clienti.reseller_tolto'))
}
</script>

<template>
  <AppDialog
    :visible="visible"
    :conferma-uscita="fotografia.chiudiConConferma"
    :header="t('anagrafiche.clienti.reseller_dialog_titolo')"
    width="sm"
    :loading="loading"
    @update:visible="chiudi"
  >
    <p class="app-dialog-intro app-text-muted">{{ t('anagrafiche.clienti.reseller_hint') }}</p>

    <Message v-if="nessunoProponibile" severity="info" :closable="false">
      {{ t('anagrafiche.clienti.reseller_nessuno_proponibile') }}
    </Message>
    <div v-else class="form-grid mt-05">
      <div class="form-field">
        <label for="reseller-cliente-scelta">{{ t('anagrafiche.clienti.field_reseller') }}</label>
        <Select v-model="scelta" input-id="reseller-cliente-scelta"
          :options="opzioni" option-label="etichetta" option-value="id"
          :loading="caricamento" filter
          :placeholder="t('anagrafiche.clienti.reseller_select')"
          :invalid="campiErrati.includes('reseller_id')" />
      </div>
    </div>

    <!-- Oltre ad Annulla/Assegna, «Togli il reseller» quando il cliente ne ha
         uno: e' lo stesso gesto, col reseller tolto. -->
    <template #footer="{ chiudi: annulla }">
      <Button
        v-if="resellerAttualeId != null"
        :label="t('anagrafiche.clienti.reseller_togli')"
        text
        severity="warn"
        :loading="loading"
        @click="togli"
      />
      <FormFooter
        :save-label="t('anagrafiche.clienti.reseller_assegna')"
        :loading="loading"
        :disabled="!cambiata"
        @cancel="annulla"
        @save="conferma"
      />
    </template>
  </AppDialog>
</template>
