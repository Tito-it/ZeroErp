<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: dare il prezzo che un cliente ha chiesto dal carrello del negozio: il
//        prezzo per unita', senza IVA, e fino a quando vale. ⭐ Il prezzo vale
//        per la quantita' e l'unita' della riga, che dalla richiesta in poi sono
//        ferme (D-S1): il dialog le mostra, e non si cambiano.
//        La chiamata e la chiusura sono della pagina: un rifiuto del backend
//        lascia il dialog aperto coi campi segnati.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import DatePicker from 'primevue/datepicker'
import InputNumber from 'primevue/inputnumber'
import AppDialog from '../../core/components/AppDialog.vue'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { DATE_FORMAT } from '../../core/constants'
import { oggiAziendale, toDateStringOrNull } from '../../core/utils/date'
import { formatQuantita } from '../../core/utils/format'

const props = defineProps({
  visible: { type: Boolean, required: true },
  // La riga della lista; null a dialog chiuso.
  richiesta: { type: Object, default: null },
  loading: { type: Boolean, default: false },
  campiErrati: { type: Array, default: () => [] },
})
const emit = defineEmits(['update:visible', 'conferma'])
const { t } = useI18n()

const prezzo = ref(null)
const validoFino = ref(null)
watch(() => props.visible, (aperto) => {
  if (!aperto) return
  prezzo.value = null
  validoFino.value = null
}, { immediate: true })

const completo = computed(() => prezzo.value > 0 && !!toDateStringOrNull(validoFino.value))
const fotografia = useFotografiaDialog(
  () => ({ prezzo: prezzo.value, validoFino: validoFino.value }),
  { visibile: () => props.visible },
)

function conferma() {
  emit('conferma', { prezzo: prezzo.value, valido_fino: toDateStringOrNull(validoFino.value) })
}
</script>

<template>
  <AppDialog
    :visible="visible"
    width="sm"
    :header="t('shop.richieste_prezzo.rispondi')"
    :loading="loading"
    :save-label="t('shop.richieste_prezzo.rispondi')"
    :save-disabled="!completo"
    :conferma-uscita="fotografia.chiudiConConferma"
    @update:visible="(v) => emit('update:visible', v)"
    @save="conferma"
  >
    <p v-if="richiesta">
      {{ t('shop.richieste_prezzo.rispondi_spiegazione', {
        cliente: richiesta.cliente_ragione_sociale,
        quantita: `${formatQuantita(richiesta.quantita)} ${richiesta.uom_codice}`,
        articolo: `${richiesta.articolo_codice} - ${richiesta.articolo_descrizione}`,
      }) }}
    </p>
    <div class="form-grid">
      <div class="form-field">
        <label for="richiesta-prezzo">{{ t('shop.richieste_prezzo.campo_prezzo', { um: richiesta?.uom_codice ?? '' }) }} *</label>
        <InputNumber
          v-model="prezzo"
          input-id="richiesta-prezzo"
          mode="currency"
          currency="EUR"
          locale="it-IT"
          :min="0"
          :min-fraction-digits="2"
          :max-fraction-digits="6"
          :invalid="campiErrati.includes('prezzo')"
          fluid
        />
      </div>
      <div class="form-field">
        <label for="richiesta-valido-fino">{{ t('shop.richieste_prezzo.col_risposta_valida_fino') }} *</label>
        <DatePicker
          v-model="validoFino"
          input-id="richiesta-valido-fino"
          :date-format="DATE_FORMAT"
          :min-date="oggiAziendale()"
          show-icon
          :invalid="campiErrati.includes('valido_fino')"
          fluid
        />
        <small class="app-text-muted">{{ t('shop.richieste_prezzo.valido_fino_aiuto') }}</small>
      </div>
    </div>
  </AppDialog>
</template>
