<script setup>
// Scopo: Select tipologia listino filtrato per utility. Si aggiorna
// automaticamente al cambio della prop utilityId richiamando l'endpoint
// /vendite/listini/tipologie-per-utility/?utility_id=X. Se utilityId e'
// null o non positivo, il Select e' disabilitato e vuoto.
//
// Uso:
//   <TipologiaListinoSelect v-model="form.tipologia_id" :utility-id="form.utility_id" />
//
// Il componente e' autonomo: non conosce il form, emette solo update:modelValue
// e change. Il reset della selezione al cambio utility e' responsabilita' del
// parent (il componente NON azzera automaticamente il valore per evitare loop
// reattivi — il parent sa se sta pre-caricando uno stato esistente).
//
// ⭐ I tipi ammessi li sceglie il super admin dalle Matrici
//    (brief-db-be-fe-tipi-di-listino-per-utility), quindi:
//    - se l'utility non ne ammette nessuno, sotto il campo c'e' il perche' e
//      dove si configura. ⚠️ Solo a lettura RIUSCITA: un elenco vuoto per un
//      errore non dice niente sulla configurazione;
//    - il tipo che il listino ha gia' e che e' stato spento resta suo
//      (`voceCorrente`, come in `LookupSelect`): senza, il campo sarebbe vuoto
//      con un valore dentro;
//    - quando la matrice cambia in un'altra scheda, l'elenco si rilegge.
import { computed, onUnmounted, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { listTipologiePerUtility } from '../api/listini'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { useTabEvents } from '../../core/composables/useTabEvents'
import { TAB_ENTITIES } from '../../core/constants'
import Select from 'primevue/select'

const { t } = useI18n()

// Due radici (la tendina e la frase): gli attributi vanno alla tendina.
defineOptions({ inheritAttrs: false })

const props = defineProps({
  // modelValue: id tipologia selezionata. null quando non valorizzata.
  modelValue: { type: [Number, String], default: null },
  // utilityId: id utility che filtra la matrice. null/0 → Select disabilitato.
  utilityId: { type: [Number, String], default: null },
  placeholder: { type: String, default: '' },
  showClear: { type: Boolean, default: false },
  filter: { type: Boolean, default: false },
  disabled: { type: Boolean, default: false },
  labelField: { type: String, default: 'descrizione' },
  // La voce che il record ha gia' (BB `voceDalDettaglio`), o null.
  voceCorrente: { type: Object, default: null }
})

const emit = defineEmits(['update:modelValue', 'change'])

const items = ref([])
const loading = ref(false)
// Vero dopo una lettura riuscita per l'utility corrente.
const letta = ref(false)
const fv = useFetchVersion()

// Scopo: Carica le tipologie ammesse per la utility corrente.
// Se utilityId non e' valorizzato o non positivo, azzera la lista e skippa.
// La risposta di un'utility che non e' piu' quella scelta si scarta.
async function load() {
  const giro = fv.tag()
  letta.value = false
  const uid = Number(props.utilityId)
  if (!uid || uid <= 0) {
    items.value = []
    loading.value = false
    return
  }
  loading.value = true
  try {
    const res = await listTipologiePerUtility(uid)
    if (!fv.isCurrent(giro)) return
    items.value = res.data?.data?.results || []
    letta.value = true
  } catch {
    if (fv.isCurrent(giro)) items.value = []
  } finally {
    if (fv.isCurrent(giro)) loading.value = false
  }
}

// Watch su utilityId: la guardia interna di load() copre il caso utilityId
// iniziale null, quindi immediate e' sicuro.
watch(() => props.utilityId, load, { immediate: true })

const { onDataChanged } = useTabEvents()
onUnmounted(onDataChanged((e) => {
  if (e.entityType === TAB_ENTITIES.UTILITIES_TIPI_LISTINO) load()
}))

// Le tipologie ammesse, piu' quella del record se non lo e' piu'. ⚠️ «Non
// attiva» si dice solo a lettura riuscita, come in `LookupSelect`.
const opzioni = computed(() => {
  const v = props.voceCorrente
  if (!letta.value || v?.id == null || items.value.some((i) => i.id === v.id)) return items.value
  return [...items.value, {
    ...v, [props.labelField]: `${v[props.labelField] ?? v.id} — ${t('common.lookup_voce_non_attiva')}`,
  }]
})
const nessunaAmmessa = computed(() => letta.value && items.value.length === 0)

// Scopo: Emette solo 'change' (l'update:modelValue e' gia' propagato da v-model
// del Select tramite @update:modelValue nel template). Evita il doppio emit.
function onChange(event) {
  emit('change', event.value)
}

// Scopo: placeholder dinamico.
//   - senza utilityId: guida l'utente ("Seleziona prima l'utility"),
//     altrimenti il Select disabilitato sembra un campo protetto
//   - durante il fetch: "Caricamento..." per evitare flash di "vuoto" in edit
//   - altrimenti: placeholder custom o default
function resolvedPlaceholder() {
  const uid = Number(props.utilityId)
  if (!uid || uid <= 0) return t('vendite.listini.tipologia_utility_first')
  if (loading.value) return t('common.loading')
  return props.placeholder || t('vendite.listini.tipologia_placeholder')
}
</script>

<template>
  <Select
    :modelValue="modelValue"
    @update:modelValue="v => emit('update:modelValue', v)"
    v-bind="$attrs"
    :options="opzioni"
    :loading="loading"
    :optionLabel="labelField"
    optionValue="id"
    :placeholder="resolvedPlaceholder()"
    :showClear="showClear"
    :filter="filter"
    :disabled="disabled || !utilityId || loading"
    @change="onChange"
  />
  <small v-if="nessunaAmmessa" class="app-text-warn">{{ t('vendite.listini.tipologia_nessuna_ammessa') }}</small>
</template>
