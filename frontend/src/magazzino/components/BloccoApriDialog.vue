<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la finestra con cui si APRE un blocco manuale su una coppia
//        (articolo, magazzino) della disponibilita' (Lotto 3 R-5, D-L3-j;
//        piano-be-fe-magazzino-lotto-3 C1): quanti pezzi, per chi (un
//        soggetto) o perche' (una nota).
//
// ⭐ Un blocco e' una PROMESSA: riserva pezzi a qualcuno e ferma gli scarichi
//    degli altri finche' non lo si libera con un atto, o finche' l'uscita verso
//    il suo soggetto non lo consuma (2026-12-10).
// ⭐ Per chi o perche': lo pretende il DB (CHECK `per_chi`), e il rifiuto arriva
//    col campo `nota` acceso. Qui lo si DICE prima (l'aiuto sotto i campi), non
//    lo si ricopia come regola sul pulsante.
// ⛔ Niente lotto, seriale o scaffale (2026-12-10): il controllo di uscita conta
//    i blocchi per articolo e magazzino, e il verbo li rifiuta
//    (`E_MAG_BLOCCO_SOLO_ARTICOLO`). Chi vuole ricordarli li scrive nella nota.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import InputNumber from 'primevue/inputnumber'
import InputText from 'primevue/inputtext'

import AppDialog from '../../core/components/AppDialog.vue'
import SoggettoRuoloLookup from '../../core/components/SoggettoRuoloLookup.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { QTA_MAX_DECIMALI } from '../../core/utils/format'
import { apriBlocco } from '../api/magazzino'

const props = defineProps({
  visible: { type: Boolean, default: false },
  // La riga della disponibilita': articolo_id/_codice, magazzino_id/_codice.
  riga: { type: Object, default: null },
})
const emit = defineEmits(['update:visible', 'aperto'])
const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()

function defaultForm() {
  return { qta: null, soggetto_obj: null, nota: '' }
}
const form = ref(defaultForm())

// Scopo: riazzera il form a ogni apertura.
watch(() => props.visible, (aperto) => {
  if (!aperto || !props.riga) return
  form.value = defaultForm()
})

const canSave = computed(() => Number(form.value.qta) > 0)

async function onSave() {
  const payload = {
    magazzino_id: props.riga.magazzino_id,
    articolo_id: props.riga.articolo_id,
    qta: form.value.qta,
    soggetto_ruolo_id: form.value.soggetto_obj?.soggetto_ruolo_id ?? null,
    nota: form.value.nota?.trim() || null,
  }
  const esito = await execute(() => apriBlocco(payload), { successMessage: t('magazzino.blocchi.aperto') })
  if (esito === null) return
  emit('aperto', esito.blocco_id ?? null)
  emit('update:visible', false)
}

function onCancel() { emit('update:visible', false) }

const fotografia = useFotografiaDialog(() => ({ ...form.value }), { visibile: () => props.visible })
</script>

<template>
  <AppDialog
    :conferma-uscita="fotografia.chiudiConConferma"
    :visible="visible"
    :header="t('magazzino.blocchi.titolo_apri')"
    width="md"
    :loading="loading"
    :save-disabled="!canSave"
    :save-label="t('magazzino.blocchi.apri_conferma')"
    @update:visible="(v) => emit('update:visible', v)"
    @save="onSave"
    @cancel="onCancel"
  >
    <div class="form-grid">
      <p v-if="riga" class="app-text-muted" style="margin: 0;">
        {{ riga.articolo_codice }} · {{ riga.magazzino_codice }}
      </p>
      <div class="form-field">
        <label>{{ t('magazzino.blocchi.campo_qta') }} *</label>
        <InputNumber v-model="form.qta" :min="0" :max-fraction-digits="QTA_MAX_DECIMALI"
                     :invalid="campiErrati.includes('qta')" />
      </div>
      <div class="form-field">
        <label>{{ t('magazzino.blocchi.campo_soggetto') }}</label>
        <SoggettoRuoloLookup solo-con-ruolo v-model="form.soggetto_obj"
                             :invalid="campiErrati.includes('soggetto_ruolo_id')"
                             :placeholder="t('magazzino.blocchi.campo_soggetto')" />
      </div>
      <div class="form-field">
        <label>{{ t('magazzino.blocchi.campo_nota') }}</label>
        <InputText v-model="form.nota" maxlength="500" :invalid="campiErrati.includes('nota')" />
        <small class="app-text-muted">{{ t('magazzino.blocchi.per_chi_aiuto') }}</small>
      </div>
    </div>
  </AppDialog>
</template>
