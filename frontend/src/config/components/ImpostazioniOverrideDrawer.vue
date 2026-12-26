<script setup>
// Scopo: Drawer per creare/modificare un override su un parametro.
// Mostra la catena di fallback (default -> emittente -> gruppo -> utente)
// e consente all'operatore di impostare il valore. L'utente admin puo' scegliere
// se applicare l'override a livello personale o a livello emittente (default per
// tutti gli utenti dell'azienda).
// Un parametro che vale per tutti (`ammette_override` false), e una soglia di
// autorizzazione per chi non amministra, si aprono in sola consultazione: il DB
// rifiuterebbe l'override, qui non lo si offre.
// ⭐ Chi amministra puo' indicare l'UTENTE a cui vale l'override personale
// (D-VS-8), o la categoria cliente: il drawer allora mostra la catena e il
// valore di quel destinatario, che rilegge dal backend (la lista porta solo i
// propri).
// ⭐ Sopra il form, chi ha gia' un valore suo (`PersonalizzazioniParametro`,
// Tid, 2026-12-26): il clic lo apre nel form, il cestino glielo toglie. Dopo un
// salvataggio per un utente o una categoria il drawer resta aperto, e l'elenco
// si aggiorna.
import { ref, watch, computed, nextTick } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { PARAMETER_SCOPE } from '../../core/composables/useParameterSettings'
import { useImpostazioniStore } from '../stores/impostazioni'
import { useAuthStore } from '../../stores/auth'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { fetchParameterPersonalizzazioni, fetchParameterSettings } from '../../core/apiCore'
import { DRAWER_WIDTH } from '../../core/constants'
import { ammettePersonalizzazione, puoPersonalizzare } from '../../core/utils/parameterLevel'
import ParameterFallback from '../../core/components/ParameterFallback.vue'
import AppDrawer from '../../core/components/AppDrawer.vue'
import LookupSelect from '../../core/components/LookupSelect.vue'
import OperatoreLookup from '../../core/components/OperatoreLookup.vue'
import PersonalizzazioniParametro from './PersonalizzazioniParametro.vue'
import InputText from 'primevue/inputtext'
import Select from 'primevue/select'

const { t } = useI18n()
const store = useImpostazioniStore()
const auth = useAuthStore()
// `campiErrati`: il valore fuori forma lo rifiuta il DB sul campo `value`
// (E_PARAMETER_VALORE_NON_CONFORME, guard a07 del 2026-10-31): la forma la
// giudica il DB, qui si evidenzia solo il campo.
const { execute, loading, campiErrati } = useApiHandler()
const { execute: leggi } = useApiHandler()
const { execute: leggiElenco } = useApiHandler()
const { confirmAction } = useConfirmAction()
const isReadonly = useInjectReadonly()

const props = defineProps({
  visible: Boolean,
  parameter: { type: Object, default: null }
})
const emit = defineEmits(['update:visible', 'saved', 'cancelled'])

const overrideValue = ref('')
// Scope override corrente. Default: admin → emittente, altrimenti → user.
const scope = ref(PARAMETER_SCOPE.USER)
// Id categoria cliente selezionata quando scope=CATEGORIA_CLIENTE (Phase B
// 2026-05-19). Resettato ad ogni cambio scope. Obbligatorio lato BE.
const categoriaClienteId = ref(null)
// L'utente a cui vale l'override personale (riga di `OperatoreLookup`); null =
// chi guarda.
const utente = ref(null)
// La riga del parametro per chi guarda: quella della lista, riletta dopo un
// salvataggio. `parametroDestinatario`: quella letta per l'utente o la
// categoria scelti, null finche' non e' arrivata.
const parametroProprio = ref(null)
const parametroDestinatario = ref(null)
const personalizzazioni = ref({ utenti: [], categorie_cliente: [] })
// Un nome scritto e non scelto: senza fermare il Salva, il valore andrebbe
// all'utente di prima, o a chi guarda.
const utenteInSospeso = ref(false)
const versioneRiga = useFetchVersion()
const versioneElenco = useFetchVersion()

// Modifiche non salvate: il form e' spezzato su tre ref, si raccoglie cio'
// che il Salva manda.
const formDaSalvare = computed(() => ({
  scope: scope.value,
  categoria_cliente_id: categoriaClienteId.value,
  utente_id: utente.value?.auth_user_id ?? null,
  valore: overrideValue.value,
}))
const { fissa, modificato, chiudiConConferma } =
  useDrawerFormPreserve(formDaSalvare, { visibile: () => props.visible })

const personalizzabile = computed(() => puoPersonalizzare(props.parameter, auth.isSuperAdmin))
const utenteId = computed(() => utente.value?.auth_user_id ?? null)
const isEmittenteScope = computed(() => scope.value === PARAMETER_SCOPE.EMITTENTE)
const isCategoriaScope = computed(() => scope.value === PARAMETER_SCOPE.CATEGORIA_CLIENTE)
const isUtenteScope = computed(() => scope.value === PARAMETER_SCOPE.USER)
// Per chi si legge la riga, coi nomi della richiesta: un utente, una categoria,
// o null = chi guarda.
const destinatario = computed(() => {
  if (isUtenteScope.value && utenteId.value != null) return { django_user_id: utenteId.value }
  if (isCategoriaScope.value && categoriaClienteId.value != null) {
    return { categoria_cliente_id: categoriaClienteId.value }
  }
  return null
})
// La riga su cui il drawer lavora. ⛔ Mentre quella del destinatario non c'e'
// non si ripiega sulla propria: si leggerebbe il proprio valore sotto il nome
// di un altro.
const parametro = computed(() =>
  (destinatario.value ? parametroDestinatario.value : parametroProprio.value))

// L'elenco dell'ambito scelto, nella forma di `PersonalizzazioniParametro`.
const elenco = computed(() => (isCategoriaScope.value
  ? personalizzazioni.value.categorie_cliente.map((r) => ({
      ...r, chiave: r.categoria_cliente_id, nome: r.descrizione, dettaglio: r.codice,
    }))
  : personalizzazioni.value.utenti.map((r) => ({
      ...r,
      chiave: r.auth_user_id,
      nome: r.denominazione || r.username,
      dettaglio: r.denominazione ? r.username : null,
    }))))
const mostraElenco = computed(() => auth.isSuperAdmin && !isEmittenteScope.value)

// Solo l'admin puo' scegliere lo scope; gli utenti normali restano fissi su USER.
// Cascata visualizzata BE: user > categoria_cliente > group > emittente > default.
const scopeOptions = computed(() => [
  { value: PARAMETER_SCOPE.EMITTENTE, label: t('config.impostazioni.scope_emittente') },
  { value: PARAMETER_SCOPE.CATEGORIA_CLIENTE, label: t('config.impostazioni.scope_categoria_cliente') },
  { value: PARAMETER_SCOPE.USER, label: t('config.impostazioni.scope_utente') }
])

// Edit attivo se per lo scope corrente esiste già un valore configurato.
// Per categoria controlliamo l'override_id specifico al BE (potrebbe esserci
// `categoria_cliente_value` di una categoria DIVERSA da quella selezionata
// nel drawer — l'override_id stesso e' specifico della tupla `(param, cat_id)`).
const isEdit = computed(() => {
  const p = parametro.value
  if (!p) return false
  if (isEmittenteScope.value) return p.emittente_value != null
  if (isCategoriaScope.value) return p.categoria_cliente_override_id != null
  return p.user_override_id != null
})

// Restituisce il valore preimpostato per il campo in base allo scope corrente:
// valore già configurato per quello scope, altrimenti il valore risolto come suggerimento.
function valueForCurrentScope() {
  const p = parametro.value
  if (!p) return ''
  let existing
  if (isEmittenteScope.value) existing = p.emittente_value
  else if (isCategoriaScope.value) existing = p.categoria_cliente_value
  else existing = p.user_value
  return existing ?? p.resolved_value ?? ''
}

watch(() => props.visible, async (v) => {
  versioneRiga.invalidate()
  versioneElenco.invalidate()
  if (!v || !props.parameter) return
  utente.value = null
  utenteInSospeso.value = false
  parametroProprio.value = props.parameter
  parametroDestinatario.value = null
  personalizzazioni.value = { utenti: [], categorie_cliente: [] }
  scope.value = auth.isSuperAdmin ? PARAMETER_SCOPE.EMITTENTE : PARAMETER_SCOPE.USER
  categoriaClienteId.value = null
  overrideValue.value = valueForCurrentScope()
  if (auth.isSuperAdmin && personalizzabile.value) caricaElenco()
  // Fotografia DOPO il watch su `scope`, che riscrive `overrideValue`.
  await nextTick()
  fissa()
})

async function caricaElenco() {
  const tag = versioneElenco.tag()
  const esito = await leggiElenco(() => fetchParameterPersonalizzazioni(props.parameter.code))
  if (esito && versioneElenco.isCurrent(tag)) personalizzazioni.value = esito
}

// Scopo: la riga del parametro per un destinatario (null = chi guarda). Null
//        se la lettura e' fallita.
async function leggiRiga(per) {
  const pagina = await leggi(
    () => fetchParameterSettings({ code: props.parameter.code, ...per }),
  )
  return pagina?.results?.[0] ?? null
}

watch(scope, () => {
  if (!props.visible) return
  // Reset categoria all'uscita dallo scope: evita di mandare al BE un id
  // che riferisce un altro scope ("orfano").
  if (!isCategoriaScope.value) categoriaClienteId.value = null
  if (scope.value !== PARAMETER_SCOPE.USER) {
    utente.value = null
    utenteInSospeso.value = false
  }
  overrideValue.value = valueForCurrentScope()
})

// Scopo: cambia il destinatario → la riga del parametro si rilegge per lui. Una
// risposta superata da un'altra scelta si scarta; una lettura fallita toglie
// la scelta, e il drawer torna su chi guarda.
watch(() => JSON.stringify(destinatario.value), async () => {
  versioneRiga.invalidate()
  parametroDestinatario.value = null
  overrideValue.value = valueForCurrentScope()
  if (!destinatario.value) return
  const tag = versioneRiga.tag()
  const riga = await leggiRiga(destinatario.value)
  if (!versioneRiga.isCurrent(tag)) return
  if (!riga) {
    togliDestinatario()
    return
  }
  parametroDestinatario.value = riga
  overrideValue.value = valueForCurrentScope()
  // Guardare un altro destinatario non e' una modifica da salvare.
  fissa()
})

function togliDestinatario() {
  utente.value = null
  utenteInSospeso.value = false
  categoriaClienteId.value = null
}

const canSave = computed(() => {
  // La riga dell'utente scelto non e' ancora arrivata.
  if (!parametro.value || utenteInSospeso.value) return false
  if (overrideValue.value === '') return false
  // Scope categoria richiede id selezionato (BE rifiuta 400 se manca).
  if (isCategoriaScope.value && categoriaClienteId.value == null) return false
  return true
})

// Label dinamica del campo valore in base allo scope.
const overrideLabel = computed(() => {
  if (isEmittenteScope.value) return t('config.impostazioni.emittente_override')
  if (isCategoriaScope.value) return t('config.impostazioni.categoria_cliente_override')
  if (utenteId.value != null) return t('config.impostazioni.utente_override')
  return t('config.impostazioni.your_override')
})

const opzioni = computed(() => ({
  ...(isCategoriaScope.value ? { categoriaClienteId: categoriaClienteId.value } : {}),
  ...(utenteId.value != null ? { djangoUserId: utenteId.value } : {}),
}))

async function handleSave() {
  if (!props.parameter) return
  const result = await execute(
    () => store.saveOverride(
      props.parameter.code, overrideValue.value, scope.value, opzioni.value,
    ),
    { successMessage: t('config.impostazioni.override_saved') }
  )
  if (result === null) return
  emit('saved', result)
  if (mostraElenco.value) await ricomincia()
  else close()
}

// Scopo: dopo una scrittura che lascia aperto il drawer: elenco e riga propria
//        riletti (la scrittura puo' essere stata sul proprio valore), form
//        pronto per un altro.
// ⚠️ Se nel frattempo il drawer mostra un altro parametro la risposta si scarta:
//    il valore del primo finirebbe nel form del secondo, pronto da salvare.
async function ricomincia() {
  const codice = props.parameter.code
  togliDestinatario()
  versioneElenco.invalidate()
  const [riga] = await Promise.all([leggiRiga(null), caricaElenco()])
  if (!props.visible || props.parameter?.code !== codice) return
  if (riga) parametroProprio.value = riga
  if (!destinatario.value) {
    overrideValue.value = valueForCurrentScope()
    fissa()
  }
}

function scegli(voce) {
  if (isCategoriaScope.value) {
    categoriaClienteId.value = voce.chiave
    return
  }
  utenteInSospeso.value = false
  utente.value = {
    auth_user_id: voce.auth_user_id, username: voce.username, denominazione: voce.denominazione,
  }
}

// Scopo: toglie il valore di una voce dell'elenco. Il proprio si toglie anche
//        dal menu della riga nella lista.
function rimuovi(voce) {
  const ambito = scope.value
  const di = ambito === PARAMETER_SCOPE.USER
    ? { djangoUserId: voce.chiave }
    : { categoriaClienteId: voce.chiave }
  confirmAction({
    header: t('config.impostazioni.personalizzazioni_rimuovi'),
    message: t('config.impostazioni.personalizzazioni_conferma', { nome: voce.nome, valore: voce.value }),
    danger: true,
    onAccept: async () => {
      const result = await execute(
        () => store.removeOverride(voce.override_id, props.parameter.code, ambito, di),
        { successMessage: t('config.impostazioni.override_removed') },
      )
      if (result === null) return
      emit('saved', result)
      await ricomincia()
    },
  })
}

function close() {
  emit('update:visible', false)
  emit('cancelled')
}

</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <AppDrawer
    :visible="visible"
    :title="t('config.impostazioni.override_title')"
    :action="personalizzabile ? (isEdit ? t('common.edit') : t('common.new')) : t('common.view')"
    :width="DRAWER_WIDTH.STANDARD"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    :loading="loading"
    :save-disabled="!canSave"
    :footer="personalizzabile ? 'form' : 'chiudi'"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('cancelled')"
    @save="handleSave"
  >
    <template v-if="parameter">
      <div class="form-grid">
        <div class="form-field">
          <label>{{ t('config.impostazioni.col_code') }}</label>
          <InputText :model-value="parameter.code" disabled />
        </div>

        <div class="form-field" v-if="parameter.description">
          <label>{{ t('config.impostazioni.col_description') }}</label>
          <div class="parameter-description">{{ parameter.description }}</div>
        </div>

        <div class="form-field">
          <label>{{ t('config.impostazioni.fallback_chain') }}</label>
          <ParameterFallback v-if="parametro" :parameter="parametro" />
        </div>

        <div v-if="!personalizzabile" class="form-field app-field-hint">
          {{ ammettePersonalizzazione(parameter)
            ? t('config.impostazioni.soglia_hint')
            : t('config.impostazioni.per_tutti_hint') }}
        </div>

        <template v-else>
        <div v-if="auth.isSuperAdmin" class="form-field">
          <label>{{ t('config.impostazioni.scope_label') }}</label>
          <Select v-model="scope" :options="scopeOptions"
            option-label="label" option-value="value"
            :disabled="isReadonly" />
        </div>

        <div v-if="mostraElenco" class="form-field">
          <label>{{ isCategoriaScope
            ? t('config.impostazioni.personalizzazioni_categorie')
            : t('config.impostazioni.personalizzazioni_utenti') }}</label>
          <PersonalizzazioniParametro
            :righe="elenco"
            :intestazione="isCategoriaScope
              ? t('config.impostazioni.field_categoria_cliente')
              : t('config.impostazioni.field_utente')"
            :vuoto="isCategoriaScope
              ? t('config.impostazioni.personalizzazioni_nessuna_categoria')
              : t('config.impostazioni.personalizzazioni_nessun_utente')"
            :scelta="isCategoriaScope ? categoriaClienteId : utenteId"
            :disabled="loading"
            :readonly="isReadonly"
            @scegli="scegli"
            @rimuovi="rimuovi"
          />
        </div>

        <!-- Scope USER da chi amministra: a quale utente (D-VS-8). Vuoto = lui. -->
        <div v-if="auth.isSuperAdmin && scope === PARAMETER_SCOPE.USER" class="form-field">
          <label>{{ t('config.impostazioni.field_utente') }}</label>
          <OperatoreLookup v-model="utente" v-model:in-sospeso="utenteInSospeso"
            :placeholder="t('config.impostazioni.utente_vuoto')"
            :disabled="isReadonly" />
        </div>

        <!-- Quando scope=CATEGORIA_CLIENTE: lookup categoria (admin-only,
             Phase B 2026-05-19). Il LookupSelect copre la tabella
             `anagrafiche.categorie_clienti` come whitelist core. Senza
             selezione, canSave=false. -->
        <div v-if="isCategoriaScope" class="form-field">
          <label>{{ t('config.impostazioni.field_categoria_cliente') }} *</label>
          <LookupSelect v-model="categoriaClienteId"
            rel="anagrafiche.categorie_clienti"
            :placeholder="t('config.impostazioni.select_categoria_cliente')"
            :disabled="isReadonly" show-code />
        </div>

        <div class="form-field">
          <label>{{ overrideLabel }}</label>
          <InputText v-model="overrideValue" :disabled="isReadonly"
            :invalid="campiErrati.includes('value')"
            :placeholder="t('config.impostazioni.override_placeholder')" />
        </div>
        </template>
      </div>
    </template>
  </AppDrawer>
</template>

<style scoped>
.parameter-description {
  color: var(--app-text-muted);
  font-size: 0.85rem;
  padding: 0.25rem 0;
}
</style>
