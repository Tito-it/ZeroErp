<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: mettere un articolo in vendita nel negozio, o cambiarne la riga: in
//        vendita si' o no, omaggio, categorie. Senza `riga` nasce una riga
//        nuova, per l'azienda su cui si sta lavorando; un amministratore puo'
//        farla nascere comune a tutte le aziende.
// ⛔ Articolo e azienda di una riga che c'e' gia' non si cambiano: sono la sua
//    chiave. Le regole (solo merce, omaggio solo sull'azienda, categorie della
//    stessa azienda o comuni) le applica il DB, e il rifiuto porta il campo.
// ⭐ Gli articoli fra cui scegliere li giudica il DB, con la stessa regola del
//    salvataggio (documento `ARTICOLO_VENDIBILE`, senza una testata: R-16 del
//    brief del negozio). Cio' che non si puo' mettere in vendita resta in
//    elenco, spento e col motivo.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import MultiSelect from 'primevue/multiselect'
import ToggleSwitch from 'primevue/toggleswitch'
import ArticoloLookup from '../../catalogo/components/ArticoloLookup.vue'
import AppDrawer from '../../core/components/AppDrawer.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerClose } from '../../core/composables/useDrawerClose'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { DRAWER_WIDTH } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { useAuthStore } from '../../stores/auth'
import { listCategorieSceglibili, scriviVendibile } from '../api'

const props = defineProps({
  visible: Boolean,
  // La riga della lista; `null` = una riga nuova.
  riga: { type: Object, default: null },
  // Perche' chi guarda non puo' scrivere questa riga (o null): lo dice la lista.
  motivoFermo: { type: String, default: null },
})
const emit = defineEmits(['update:visible', 'saved'])

const { t } = useI18n()
const auth = useAuthStore()
const { execute, loading, campiErrati } = useApiHandler()
const { execute: leggi } = useApiHandler()
const sola = useInjectReadonly()
const close = useDrawerClose(emit)
const versione = useFetchVersion()

const isEdit = computed(() => props.riga != null)
const fermo = computed(() => sola.value || props.motivoFermo !== null)

const formVuoto = () => ({ articolo_obj: null, generale: false, vendibile: true, omaggio: false, categoria_ids: [] })
const form = ref(formVuoto())
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(form, { visibile: () => props.visible })

// Le categorie fra cui scegliere: dipendono dall'azienda della riga.
const categorie = ref([])
// ⛔ Finche' l'elenco non e' letto le categorie della riga non si toccano e non
//    si mandano: una lettura fallita le toglierebbe tutte al salvataggio.
const categorieLette = ref(false)
// ⛔ Le categorie della riga che l'elenco non propone, perche' spente: chi
//    guarda non le puo' scegliere ne' togliere, e il salvataggio le rimanda.
//    Spegnere una categoria si puo' disfare: riaccesa, ritrova i suoi articoli.
const categorieSpente = ref([])

// Scopo: legge le categorie per l'azienda della riga. ⚠️ Una risposta partita
//        per l'azienda di prima (si e' toccato «comune») si butta.
async function caricaCategorie() {
  const giro = versione.tag()
  const params = form.value.generale
    ? { generale: true }
    : (isEdit.value ? { emittente_soggetto_ruolo_id: props.riga.emittente_soggetto_ruolo_id } : {})
  categorieLette.value = false
  const dati = await leggi(() => listCategorieSceglibili(params))
  if (!versione.isCurrent(giro)) return
  if (dati === null) return
  categorie.value = dati.results
  categorieLette.value = true
  const ammesse = new Set(categorie.value.map((c) => c.categoria_id))
  // L'azienda di una riga che c'e' gia' non cambia: cio' che l'elenco non
  // propone e' spento, e resta sulla riga.
  categorieSpente.value = isEdit.value ? (props.riga.categoria_ids ?? []).filter((id) => !ammesse.has(id)) : []
  // Una riga comune prende le sole categorie comuni: le altre escono dalla scelta.
  form.value.categoria_ids = form.value.categoria_ids.filter((id) => ammesse.has(id))
}

watch(() => props.visible, async (visibile) => {
  if (!visibile) return
  campiErrati.value = []
  categorieSpente.value = []
  form.value = isEdit.value
    ? {
        articolo_obj: null, generale: props.riga.generale, vendibile: props.riga.vendibile,
        omaggio: props.riga.omaggio, categoria_ids: [...(props.riga.categoria_ids ?? [])],
      }
    : formVuoto()
  fissa()
  await caricaCategorie()
  // Le categorie spente sono uscite dalla scelta (non dalla riga): non e' una
  // modifica di chi guarda.
  fissa()
})

// La riga comune non ha un omaggio, e ha le sue categorie.
function cambiaGenerale() {
  if (form.value.generale) form.value.omaggio = false
  caricaCategorie()
}

const canSave = computed(() => !fermo.value && (isEdit.value || form.value.articolo_obj != null))

async function handleSave() {
  const f = form.value
  const payload = {
    articolo_id: isEdit.value ? props.riga.articolo_id : f.articolo_obj.id,
    generale: f.generale,
    vendibile: f.vendibile,
    omaggio: f.omaggio,
  }
  // Senza la chiave il backend lascia le categorie come sono.
  if (categorieLette.value) payload.categoria_ids = [...f.categoria_ids, ...categorieSpente.value]
  // Una riga che c'e' gia' resta della sua azienda, anche se in alto ne e'
  // scelta un'altra.
  if (isEdit.value && !f.generale) payload.emittente_soggetto_ruolo_id = props.riga.emittente_soggetto_ruolo_id
  const fatto = await execute(() => scriviVendibile(payload), { successMessage: t('shop.vetrina.salvato') })
  if (fatto !== null) {
    emit('saved', fatto)
    close()
  }
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    :title="t('shop.vetrina.titolo_singolare')"
    :icon="NAV_ICONS.VETRINA"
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
        <label>{{ t('shop.vetrina.field_articolo') }}<template v-if="!isEdit"> *</template></label>
        <strong v-if="isEdit">{{ riga.articolo_codice }} · {{ riga.articolo_descrizione }}</strong>
        <ArticoloLookup
          v-else v-model="form.articolo_obj" :class="{ 'p-invalid': campiErrati.includes('articolo_id') }"
          documento="ARTICOLO_VENDIBILE"
          :placeholder="t('shop.vetrina.field_articolo_placeholder')"
        />
        <small v-if="!isEdit" class="app-text-muted">{{ t('shop.vetrina.hint_articolo') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('shop.vetrina.field_azienda') }}</label>
        <strong v-if="isEdit">{{ riga.generale ? t('shop.vetrina.tutte_le_aziende') : riga.emittente_ragione_sociale }}</strong>
        <template v-else-if="auth.isSuperAdmin">
          <ToggleSwitch v-model="form.generale" @change="cambiaGenerale" />
          <small class="app-text-muted">{{ t('shop.vetrina.hint_generale') }}</small>
        </template>
        <small v-else class="app-text-muted">{{ t('shop.vetrina.hint_azienda') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('shop.articoli_vendibili.col_vendibile') }}</label>
        <ToggleSwitch v-model="form.vendibile" :disabled="fermo" :invalid="campiErrati.includes('vendibile')" />
        <small class="app-text-muted">{{ t('shop.vetrina.hint_vendibile') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('shop.articoli_vendibili.col_omaggio') }}</label>
        <ToggleSwitch v-model="form.omaggio" :disabled="fermo || form.generale" :invalid="campiErrati.includes('omaggio')" />
        <small class="app-text-muted">{{ t(form.generale ? 'shop.vetrina.hint_omaggio_comune' : 'shop.vetrina.hint_omaggio') }}</small>
      </div>

      <div class="form-field">
        <label>{{ t('shop.articoli_vendibili.col_categorie') }}</label>
        <MultiSelect
          v-model="form.categoria_ids"
          :options="categorie"
          option-label="descrizione"
          option-value="categoria_id"
          display="chip"
          filter
          :disabled="fermo || !categorieLette"
          :invalid="campiErrati.includes('categoria_ids')"
          :placeholder="t('shop.vetrina.field_categorie_placeholder')"
          :empty-message="t('shop.vetrina.nessuna_categoria')"
        />
        <small class="app-text-muted">{{ t('shop.vetrina.hint_categorie') }}</small>
        <small v-if="categorieSpente.length" class="app-text-muted">
          {{ t('shop.vetrina.hint_categorie_spente', categorieSpente.length) }}
        </small>
      </div>
    </div>
  </AppDrawer>
</template>
