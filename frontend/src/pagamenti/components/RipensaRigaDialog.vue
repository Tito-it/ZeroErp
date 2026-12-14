<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: IL RIPENSAMENTO DI UNA RIGA REGISTRATA (giro 2b della revisione
//        pagamenti, R-G2b-4): sotto una distinta registrata una riga non si
//        modifica, si RIPENSA — si dice dove va davvero il suo denaro.
//
// ⭐ Il verbo (`pagamenti.fn_ripensa_righe`) apre una distinta NUOVA, gia'
//    chiusa: lo storno del movimento della riga e una riga per ogni
//    destinazione. Qui si raccolgono solo le destinazioni, il motivo e
//    (facoltativa) la data contabile; storni, movimenti e chiusura sono una
//    transazione del database.
//
// ⭐ PIU' DESTINAZIONI PER UNA RIGA (Q25 (a)): una parte alla fattura, una da
//    attribuire, una non nostra. Il RESIDUO a video e' un aiuto alla
//    compilazione, non la regola: ⛔ che la somma torni con l'importo della
//    riga lo giudica il database (`E_RIGA_CONTABILE_RIPENSAMENTO_NON_QUADRA`),
//    e il pulsante non si spegne su un conto fatto qui.
//
// 🔴 IL DOPPIO TEMPO DELLA CAPIENZA, come nell'abbinamento: il primo
//    tentativo parte SENZA forzatura. Se una rata non ha spazio il database
//    rifiuta con i numeri; solo allora si chiede il motivo e si ripete con
//    `forzata` sulle destinazioni FATTURA (`useForzaturaConfermata`).
//
// ⭐ La key del GESTO (`useChiaveGesto`): il ripensamento scrive movimenti, e
//    un reinvio dopo un timeout deve ricevere l'esito del primo.
import { computed, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import DatePicker from 'primevue/datepicker'
import InputNumber from 'primevue/inputnumber'
import Message from 'primevue/message'
import Select from 'primevue/select'
import Tag from 'primevue/tag'
import Textarea from 'primevue/textarea'

import AppDialog from '../../core/components/AppDialog.vue'
import FatturaLookup from '../../vendite/components/FatturaLookup.vue'
import { useChiaveGesto } from '../../core/composables/useChiaveGesto'
import { useFotografiaDialog } from '../../core/composables/useFotografiaDialog'
import { useForzaturaConfermata } from '../../core/composables/useForzaturaConfermata'
import { useNotify } from '../../core/composables/useNotify'
import { DATE_FORMAT, MANAGE_ICONS } from '../../core/constants'
import { displayDate, toDateStringOrNull } from '../../core/utils/date'
import { formatCurrency } from '../../core/utils/format'
import { forzaturaConMotivo, ripensaRighe } from '../api/pagamenti'
import { DESTINAZIONE_RIPENSAMENTO, TIPI_DESTINAZIONE_RIPENSAMENTO } from '../vocabolari'
import RataSelect from './RataSelect.vue'

const props = defineProps({
  visible: { type: Boolean, default: false },
  riga: { type: [Object, null], default: null },
  // La distinta REGISTRATA di partenza: il verbo vuole lei, non la riga.
  contabileId: { type: [Number, null], default: null },
})
const emit = defineEmits(['update:visible', 'ripensata'])

const { t } = useI18n()
const notify = useNotify()
const { esegui, conferma, annulla, richiestaConferma, loading, campiErrati } = useForzaturaConfermata()
const gesto = useChiaveGesto()

const motivo = ref('')
const dataContabile = ref(null)
const motivoForzatura = ref('')
const destinazioni = ref([])
// Un contatore per le chiavi del `v-for`: l'indice non basta, togliere una
// destinazione in mezzo sposterebbe lo stato delle `RataSelect` sulla vicina.
let prossimaChiave = 0

// Scopo: una destinazione vuota del tipo dato, con l'importo proposto.
function nuovaDestinazione(tipo, importo = null) {
  prossimaChiave += 1
  return { chiave: prossimaChiave, tipo, importo, fattura: null, scadenzaId: null, motivo: '' }
}

const opzioniTipo = computed(() => TIPI_DESTINAZIONE_RIPENSAMENTO.map((tipo) => ({
  value: tipo,
  label: t(`pagamenti.ripensa.tipo.${tipo}`),
})))

const importoRiga = computed(() => Number(props.riga?.importo ?? 0))
// ⚠️ Il residuo in centesimi interi: una somma di float a due decimali non
//    torna mai esattamente a zero.
const residuo = computed(() => {
  const centesimi = destinazioni.value.reduce(
    (somma, d) => somma + Math.round(Number(d.importo ?? 0) * 100), 0,
  )
  return (Math.round(importoRiga.value * 100) - centesimi) / 100
})

// La FORMA minima perche' il payload abbia senso: motivo, almeno una
// destinazione, ogni importo scritto, ogni FATTURA col suo documento. Il
// resto (segni, somma, perimetro) lo giudica il database.
const canSave = computed(() => motivo.value.trim() !== ''
  && destinazioni.value.length > 0
  && destinazioni.value.every((d) => d.importo != null
    && (d.tipo !== DESTINAZIONE_RIPENSAMENTO.FATTURA || d.fattura?.id != null)))

function aggiungi() {
  destinazioni.value.push(
    nuovaDestinazione(DESTINAZIONE_RIPENSAMENTO.FATTURA, residuo.value !== 0 ? residuo.value : null),
  )
}
function togli(chiave) {
  destinazioni.value = destinazioni.value.filter((d) => d.chiave !== chiave)
}

// Scopo: all'apertura si riparte: una destinazione FATTURA con l'importo
//        intero della riga — il caso piu' comune, «era di un'altra fattura».
function reset() {
  motivo.value = ''
  dataContabile.value = null
  motivoForzatura.value = ''
  destinazioni.value = [nuovaDestinazione(DESTINAZIONE_RIPENSAMENTO.FATTURA, importoRiga.value)]
  annulla()
  gesto.azzera()
}
watch(() => props.visible, (v) => { if (v) reset() })

// Scopo: una destinazione nella forma del verbo, con le sole chiavi del tipo.
// ⚠️ `extra` (la forzatura del secondo tempo) va SOLO sulle FATTURA: le altre
//    destinazioni non la conoscono e il backend la rifiuterebbe come chiave.
function destinazionePerIlVerbo(d, extra) {
  const base = { tipo: d.tipo, importo: d.importo }
  if (d.tipo === DESTINAZIONE_RIPENSAMENTO.FATTURA) {
    return {
      ...base,
      fattura_id: d.fattura.id,
      ...(d.scadenzaId != null ? { scadenza_id: d.scadenzaId } : {}),
      ...extra,
    }
  }
  if (d.tipo === DESTINAZIONE_RIPENSAMENTO.DA_ATTRIBUIRE) {
    return { ...base, ...(d.motivo.trim() ? { motivo: d.motivo.trim() } : {}) }
  }
  return base
}

async function onRipensa() {
  const chiamata = (extra) => {
    const payload = {
      ripensamenti: [{
        contabile_riga_id: props.riga.id,
        destinazioni: destinazioni.value.map((d) => destinazionePerIlVerbo(d, extra)),
      }],
      motivo: motivo.value.trim(),
      ...(dataContabile.value ? { data_contabile: toDateStringOrNull(dataContabile.value) } : {}),
    }
    return gesto.invia(
      { contabileId: props.contabileId, ...payload },
      (config) => ripensaRighe(props.contabileId, payload, config),
    )
  }
  chiudiConEsito(await esegui(chiamata))
}

// Scopo: secondo tempo — con la forzatura e il suo motivo.
async function onConferma() {
  chiudiConEsito(await conferma(forzaturaConMotivo(motivoForzatura.value.trim() || null)))
}

// ⭐ Il toast NOMINA la distinta nuova: e' li' che il ripensamento e' scritto,
//    e senza il codice nessuno la ritrova.
function chiudiConEsito(risposta) {
  if (risposta === null || risposta === undefined) return
  notify.success(t('pagamenti.ripensa.fatto', {
    codice: risposta.esito?.distinta_codice ?? risposta.distinta?.codice ?? '',
  }))
  emit('ripensata', risposta)
  emit('update:visible', false)
}

// D-14: motivo, data e destinazioni sono lavoro dell'operatore.
const fotografia = useFotografiaDialog(() => ({
  motivo: motivo.value,
  data: dataContabile.value,
  destinazioni: destinazioni.value.map((d) => [d.tipo, d.importo, d.fattura?.id ?? null, d.scadenzaId, d.motivo]),
}), { visibile: () => props.visible })
</script>

<template>
  <AppDialog
    :conferma-uscita="fotografia.chiudiConConferma"
    :visible="visible"
    :header="t('pagamenti.ripensa.titolo')"
    width="lg"
    :loading="loading"
    :save-disabled="!canSave || richiestaConferma !== null"
    :save-label="t('pagamenti.ripensa.conferma')"
    save-severity="danger"
    @update:visible="(v) => emit('update:visible', v)"
    @save="onRipensa"
    @cancel="emit('update:visible', false)"
  >
    <div class="form-grid">
      <!-- ⛔ Si dice PRIMA che cosa succede: nasce una distinta nuova, gia'
           registrata, e non si torna indietro (si ripensa di nuovo). -->
      <Message severity="warn" :closable="false">
        {{ t('pagamenti.ripensa.spiegazione') }}
      </Message>

      <!-- Che cosa si sta ripensando: senza, si decide al buio. -->
      <Message v-if="riga" severity="secondary" :closable="false" size="small">
        {{ t('pagamenti.abbina.contesto', {
          importo: formatCurrency(riga.importo),
          data: displayDate(riga.data_pagamento),
        }) }}
        <template v-if="riga.riferimento_ente"> · {{ riga.riferimento_ente }}</template>
        · {{ riga.stato_descrizione || riga.stato_codice }}
      </Message>

      <!-- ══ Le destinazioni ══ -->
      <div class="app-drawer-section">
        <h4>{{ t('pagamenti.ripensa.destinazioni') }}</h4>
      </div>
      <div
        v-for="d in destinazioni"
        :key="d.chiave"
        class="form-grid"
      >
        <div class="form-grid-2col">
          <div class="form-field">
            <label>{{ t('pagamenti.ripensa.campo_tipo') }}</label>
            <Select
              v-model="d.tipo"
              :options="opzioniTipo"
              option-label="label"
              option-value="value"
            />
          </div>
          <div class="form-field">
            <label>{{ t('pagamenti.ripensa.campo_importo') }}</label>
            <InputNumber
              v-model="d.importo"
              mode="currency"
              currency="EUR"
              locale="it-IT"
              :invalid="campiErrati.includes('importo')"
            />
          </div>
        </div>
        <template v-if="d.tipo === DESTINAZIONE_RIPENSAMENTO.FATTURA">
          <div class="form-field">
            <label>{{ t('pagamenti.abbina.campo_fattura') }}</label>
            <FatturaLookup v-model="d.fattura" />
          </div>
          <RataSelect v-model="d.scadenzaId" :fattura-id="d.fattura?.id ?? null" />
        </template>
        <div v-else-if="d.tipo === DESTINAZIONE_RIPENSAMENTO.DA_ATTRIBUIRE" class="form-field">
          <label>{{ t('pagamenti.ripensa.campo_motivo_da_attribuire') }}</label>
          <Textarea v-model="d.motivo" rows="1" auto-resize />
        </div>
        <div v-if="destinazioni.length > 1">
          <Button
            text
            size="small"
            severity="danger"
            :label="t('pagamenti.ripensa.togli')"
            :icon="MANAGE_ICONS.DELETE"
            @click="togli(d.chiave)"
          />
        </div>
      </div>
      <div>
        <Button
          text
          size="small"
          :label="t('pagamenti.ripensa.aggiungi')"
          :icon="MANAGE_ICONS.ADD"
          @click="aggiungi"
        />
      </div>

      <!-- Il residuo: un aiuto, non la regola (la somma la giudica il DB). -->
      <Message v-if="residuo !== 0" severity="warn" :closable="false" size="small">
        {{ t('pagamenti.ripensa.residuo', { importo: formatCurrency(residuo) }) }}
      </Message>

      <!-- ══ Il gesto ══ -->
      <div class="form-grid-2col">
        <div class="form-field">
          <label>{{ t('pagamenti.ripensa.campo_motivo') }} *</label>
          <Textarea
            v-model="motivo"
            rows="2"
            auto-resize
            :invalid="campiErrati.includes('motivo')"
          />
        </div>
        <div class="form-field">
          <label>{{ t('pagamenti.ripensa.campo_data_contabile') }}</label>
          <DatePicker
            v-model="dataContabile"
            :date-format="DATE_FORMAT"
            show-icon
            show-button-bar
            :invalid="campiErrati.includes('data_contabile')"
          />
          <small class="app-text-muted">{{ t('pagamenti.ripensa.data_aiuto') }}</small>
        </div>
      </div>

      <!-- ══ Il secondo tempo: la capienza non basta ══ — il messaggio arriva
           dal DATABASE coi suoi numeri. -->
      <template v-if="richiestaConferma">
        <Message severity="warn" :closable="false">
          {{ richiestaConferma.messaggio }}
        </Message>
        <div class="form-field">
          <label>{{ t('pagamenti.abbina.campo_motivo') }}</label>
          <Textarea v-model="motivoForzatura" rows="2" auto-resize />
          <small class="app-text-muted">{{ t('pagamenti.abbina.motivo_aiuto') }}</small>
        </div>
      </template>
    </div>

    <template v-if="richiestaConferma" #footer>
      <div class="app-form-footer">
        <Tag severity="warn" :value="t('pagamenti.abbina.forzatura_resta_scritta')" />
        <Button
          text
          size="small"
          :label="t('common.cancel')"
          :icon="MANAGE_ICONS.BACK"
          @click="annulla"
        />
        <Button
          size="small"
          severity="warn"
          :label="t('pagamenti.abbina.forza')"
          :icon="MANAGE_ICONS.CONFIRM"
          :loading="loading"
          @click="onConferma"
        />
      </div>
    </template>
  </AppDialog>
</template>

