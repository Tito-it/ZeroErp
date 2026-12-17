<script setup>
// Scopo: Dialog della fine della validita' di una versione attivata
//        (`valido_al`: oggi, una data futura, o nessuna). Mostra che cosa
//        succede ai prezzi dopo quella data.
//        ⭐ Su una versione FINITA e' «Prolunga» (D-2 di brief-db-listino-
//        versione-chiusa-dalle-date): la si riapre, con una fine nuova o
//        senza. Nessuna data proposta, perche' fino a quando lo decide
//        l'operatore, e un avviso: la versione e' un periodo solo, quindi i
//        suoi prezzi tornano in uso anche per i giorni rimasti scoperti.
//        ⭐ Per la data a video il backend dice quanti contratti resteranno senza
//        prezzi (P-3 dello stesso brief): un avviso, che non vieta. Si richiede a
//        ogni cambio di data.
// Note: ⭐ Il verbo «Chiudi» del DB (`fn_programma_chiusura_versione_listino`,
//        brief-modello-documento-vendita §16.16, FE-C1): la fine nel passato la
//        rifiuta il DB sul campo `valido_al`. ⛔ Ritirato il `:min-date` del
//        DatePicker: era la sola sede della regola, ora copia di quella del DB.
import { ref, computed, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { anteprimaChiusuraVersione, programmaChiusuraVersione } from '../api/listini'
import { getVersioneCloseDefaults } from '../api/formDefaults'
import { displayDate, toDateString, giornoDi, parseIsoDate, oggiAziendale } from '../../core/utils/date'
import AppDialog from '../../core/components/AppDialog.vue'
import DatePicker from 'primevue/datepicker'
import Button from 'primevue/button'
import FormFooter from '../../core/components/FormFooter.vue'
import Message from 'primevue/message'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { useFetchVersion } from '../../core/composables/useFetchVersion'
import { DATE_FORMAT } from '../../core/constants'
import { STATO_VISIBILE_VERSIONE_LISTINO } from '../constants'

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()

const props = defineProps({
  visible: Boolean,
  listinoId: { type: [Number, null], required: true },
  versione: { type: Object, default: null }
})
const emit = defineEmits(['update:visible', 'saved'])

const dataChiusura = ref(null)

const haGiaChiusura = computed(() => props.versione?.valido_al != null)

const finita = computed(() => props.versione?.stato_visibile === STATO_VISIBILE_VERSIONE_LISTINO.FINITA)

const dataDopoLabel = computed(() => {
  if (!dataChiusura.value) return '?'
  const d = giornoDi(dataChiusura.value)
  if (!d) return '?'
  d.setDate(d.getDate() + 1)
  return displayDate(d)
})

// Defaults BE (Fase 2.B5c): default_valido_al risolto dal service (la fine
// programmata, altrimenti oggi+lead_gg; null su una versione finita). Single
// source of truth: niente piu' lettura parameter cablata nel componente.
async function loadDefaults() {
  if (!props.listinoId || !props.versione?.id) return
  const res = await execute(
    () => getVersioneCloseDefaults(props.listinoId, props.versione.id),
    { silent: true },
  )
  if (res === null) {
    // Fallback resiliente: se il BE fallisce, la stessa regola del service.
    dataChiusura.value = finita.value
      ? null
      : parseIsoDate(props.versione?.valido_al) ?? oggiAziendale()
    return
  }
  dataChiusura.value = parseIsoDate(res.default_valido_al)
}

watch(() => props.visible, async (v) => {
  if (!v || !props.versione) return
  await loadDefaults()
  fotografia.fissa()
})

// Quanti contratti restano senza prezzi con la fine a video, {contratti, dal}.
// Finche' non si sa, «Conferma» aspetta: l'avviso arriverebbe dopo il gesto. Un
// rifiuto (4xx, la fine nel passato) qui tace: lo dice il salvataggio, sul campo.
// ⚠️ Ogni altro errore (rete, 5xx) il salvataggio potrebbe non ripeterlo: si dice
// che il conteggio manca, senza vietare la conferma.
const senzaPrezzi = ref(null)
const conteggioMancante = ref(false)
const contando = ref(false)
const conteggio = useFetchVersion()
watch(() => (props.visible ? toDateString(dataChiusura.value) : null), async (fine) => {
  const tag = conteggio.tag()
  senzaPrezzi.value = null
  conteggioMancante.value = false
  contando.value = fine != null
  if (fine == null) return
  let esito
  let mancante = false
  try {
    const res = await anteprimaChiusuraVersione(props.listinoId, props.versione.id, fine)
    esito = res?.data?.data?.contratti_senza_prezzi ?? null
  } catch (err) {
    esito = null
    const status = err?.response?.status
    mancante = !(status >= 400 && status < 500)
  }
  if (!conteggio.isCurrent(tag)) return
  senzaPrezzi.value = esito
  conteggioMancante.value = mancante
  contando.value = false
})

function onHide() {
  emit('update:visible', false)
}

async function conferma() {
  // Senza data il pulsante e' spento: togliere la fine e' il suo pulsante, mai
  // una conferma col campo vuoto.
  if (loading.value || !dataChiusura.value) return
  const data = displayDate(dataChiusura.value)
  const res = await execute(
    () => programmaChiusuraVersione(props.listinoId, props.versione.id, toDateString(dataChiusura.value)),
    { successMessage: finita.value
        ? t('vendite.listini.prolunga_versione_successo', { data })
        : t('vendite.listini.chiudi_versione_successo', { data })
    }
  )
  // Memoria feedback_drawer_result_check: useApiHandler.execute ritorna
  // null SOLO su errore. Risultato falsy legit (es. {} vuoto) deve passare.
  if (res !== null) {
    emit('saved', { listinoId: props.listinoId })
    onHide()
  }
}

async function rimuoviChiusura() {
  if (loading.value) return
  const res = await execute(
    () => programmaChiusuraVersione(props.listinoId, props.versione.id, null),
    { successMessage: t('vendite.listini.chiudi_versione_rimossa') }
  )
  if (res !== null) {
    emit('saved', { listinoId: props.listinoId })
    onHide()
  }
}

// D-14: uscire con dati inseriti chiede (AppDialog `conferma-uscita`).
const fotografia = useFotografiaDialog(() => ({ dataChiusura: dataChiusura.value }), { visibile: () => props.visible, fissaAllApertura: false })
</script>

<template>
  <AppDialog
    :visible="visible"
    :conferma-uscita="fotografia.chiudiConConferma"
    @update:visible="onHide"
    :header="finita ? t('vendite.listini.prolunga_versione_titolo') : t('vendite.listini.chiudi_versione_titolo')" width="sm">

    <Message v-if="finita" severity="warn" :closable="false">
      {{ t('vendite.listini.prolunga_versione_warning', { data: displayDate(versione?.valido_al) }) }}
    </Message>

    <Message v-if="dataChiusura" severity="warn" :closable="false">
      {{ t('vendite.listini.chiudi_versione_warning', { data_dopo: dataDopoLabel }) }}
    </Message>

    <Message v-if="senzaPrezzi?.contratti" severity="warn" :closable="false">
      {{ t('vendite.listini.contratti_senza_prezzi', { n: senzaPrezzi.contratti, dal: displayDate(senzaPrezzi.dal) }, senzaPrezzi.contratti) }}
    </Message>
    <Message v-if="conteggioMancante" severity="warn" :closable="false">
      {{ t('vendite.listini.contratti_senza_prezzi_non_disponibile') }}
    </Message>

    <div class="form-grid">
      <div class="form-field">
        <label>{{ finita ? t('vendite.listini.field_valido_al') : t('vendite.listini.chiudi_versione_data') }}</label>
        <DatePicker v-model="dataChiusura" :date-format="DATE_FORMAT"
          show-icon show-button-bar
          :invalid="campiErrati.includes('valido_al')" />
      </div>
    </div>

    <!-- Footer custom: oltre ad Annulla/Conferma standard c'e' il bottone che
         toglie la fine (terzo pulsante extra-pattern). Su una versione finita
         la riapre senza scadenza, e non e' un'azione distruttiva. -->
    <template #footer="{ chiudi }">
      <Button
        v-if="haGiaChiusura"
        :label="finita ? t('vendite.listini.prolunga_versione_senza_fine') : t('vendite.listini.chiudi_versione_togli_fine')"
        text
        :severity="finita ? 'warn' : 'danger'"
        :loading="loading"
        @click="rimuoviChiusura"
      />
      <FormFooter
        :save-label="finita ? t('vendite.listini.prolunga') : t('vendite.listini.chiudi_versione_conferma')"
        save-severity="warn"
        :loading="loading"
        :disabled="!dataChiusura || contando"
        @cancel="chiudi"
        @save="conferma"
      />
    </template>
  </AppDialog>
</template>
