<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: creare una categoria del negozio, o cambiarne codice, nome, ordine e
//        acceso/spento. Nasce per l'azienda su cui si sta lavorando; un
//        amministratore puo' farla nascere comune a tutte le aziende.
// ⛔ L'azienda di una categoria non si cambia. Una categoria non si cancella:
//    si spegne, e spenta non compare piu' nel negozio.
// ⭐ Il gesto scrive tutti e quattro i campi: il verbo del DB li vuole insieme.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import InputNumber from 'primevue/inputnumber'
import InputText from 'primevue/inputtext'
import ToggleSwitch from 'primevue/toggleswitch'
import AppDrawer from '../../core/components/AppDrawer.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerClose } from '../../core/composables/useDrawerClose'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { DRAWER_WIDTH } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { useAuthStore } from '../../stores/auth'
import { creaCategoria, modificaCategoria } from '../api'

// Le misure delle colonne (`shop.categorie.codice`, `.descrizione`).
const CODICE_MAX = 30
const DESCRIZIONE_MAX = 120

const props = defineProps({
  visible: Boolean,
  // La riga della lista; `null` = una categoria nuova.
  categoria: { type: Object, default: null },
  // Perche' chi guarda non puo' scrivere questa categoria (o null).
  motivoFermo: { type: String, default: null },
})
const emit = defineEmits(['update:visible', 'saved'])

const { t } = useI18n()
const auth = useAuthStore()
const { execute, loading, campiErrati } = useApiHandler()
const sola = useInjectReadonly()
const close = useDrawerClose(emit)

const isEdit = computed(() => props.categoria != null)
const fermo = computed(() => sola.value || props.motivoFermo !== null)

const formVuoto = () => ({ generale: false, codice: '', descrizione: '', ordine: 0, attivo: true })
const form = ref(formVuoto())
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(form, { visibile: () => props.visible })

watch(() => props.visible, (visibile) => {
  if (!visibile) return
  campiErrati.value = []
  const c = props.categoria
  form.value = c
    ? { generale: c.generale, codice: c.codice, descrizione: c.descrizione, ordine: c.ordine, attivo: c.attivo }
    : formVuoto()
  fissa()
})

const canSave = computed(() => !fermo.value && Boolean(form.value.codice.trim() && form.value.descrizione.trim()))

async function handleSave() {
  const f = form.value
  const campi = {
    codice: f.codice.trim(), descrizione: f.descrizione.trim(), ordine: f.ordine ?? 0, attivo: f.attivo,
  }
  const fatto = await execute(
    () => (isEdit.value
      ? modificaCategoria(props.categoria.categoria_id, campi)
      : creaCategoria({ ...campi, generale: f.generale })),
    { successMessage: t(isEdit.value ? 'shop.categorie.salvata' : 'shop.categorie.creata') },
  )
  if (fatto !== null) {
    emit('saved', fatto)
    close()
  }
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    :title="t('shop.categorie.titolo_singolare')"
    :icon="NAV_ICONS.CATEGORIE_NEGOZIO"
    :action="isEdit ? t(fermo ? 'common.view' : 'common.edit') : t('common.new')"
    :width="DRAWER_WIDTH.SIMPLE"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    :loading="loading"
    :save-disabled="!canSave"
    @update:visible="(v) => emit('update:visible', v)"
    @save="handleSave"
  >
    <div class="form-grid">
      <p v-if="motivoFermo" class="app-text-warn">{{ motivoFermo }}</p>

      <div class="form-field">
        <label>{{ t('shop.categorie.col_emittente_fiscale') }}</label>
        <strong v-if="isEdit">{{ categoria.generale ? t('shop.vetrina.tutte_le_aziende') : categoria.emittente_ragione_sociale }}</strong>
        <template v-else-if="auth.isSuperAdmin">
          <ToggleSwitch v-model="form.generale" />
          <small class="app-text-muted">{{ t('shop.categorie.hint_generale') }}</small>
        </template>
        <small v-else class="app-text-muted">{{ t('shop.categorie.hint_azienda') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('shop.categorie.col_codice') }} *</label>
        <InputText
          v-model="form.codice" :maxlength="CODICE_MAX" class="app-codice-input"
          :disabled="fermo" :invalid="campiErrati.includes('codice')"
        />
      </div>

      <div class="form-field">
        <label>{{ t('shop.categorie.field_nome') }} *</label>
        <InputText
          v-model="form.descrizione" :maxlength="DESCRIZIONE_MAX"
          :disabled="fermo" :invalid="campiErrati.includes('descrizione')"
        />
        <small class="app-text-muted">{{ t('shop.categorie.hint_nome') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('shop.categorie.col_ordine') }}</label>
        <InputNumber
          v-model="form.ordine" :min="0" :use-grouping="false"
          :disabled="fermo" :invalid="campiErrati.includes('ordine')"
        />
        <small class="app-text-muted">{{ t('shop.categorie.hint_ordine') }}</small>
      </div>

      <div v-if="isEdit" class="form-field">
        <label>{{ t('shop.categorie.col_attivo') }}</label>
        <ToggleSwitch v-model="form.attivo" :disabled="fermo" :invalid="campiErrati.includes('attivo')" />
        <small class="app-text-muted">{{ t('shop.categorie.hint_attivo') }}</small>
      </div>
    </div>
  </AppDrawer>
</template>
