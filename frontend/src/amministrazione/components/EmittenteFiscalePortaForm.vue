<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: il form di UNA porta (apre / corregge l'indirizzo), montato da
//        `EmittenteFiscalePorteDrawer` nello slot `#form` di
//        `ListaConFormInline` (brief-db-accessi-area-clienti §5.14.6 punto 2,
//        2026-12-04: prima il form stava nel corpo del drawer).
// Note: ⭐ Si scrive l'indirizzo PUBBLICO della porta (`url`), quello che va
//       nei link ai clienti: con «https://» o «http://» (senza, vale
//       «https://»), con «www.» se il sito lo usa, con la porta di rete se non
//       e' quella solita. La chiave del confronto ne deriva nel DB, e qui non
//       si normalizza niente: il rifiuto (non valido, occupato) arriva dal DB
//       sul campo `indirizzo`.
//       ⭐ Espone la sua fotografia (`modificato`, `chiudiConConferma`): il BB
//       la registra (D-13) e chiede prima di cambiare porta o chiudere.
import { computed, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import InputText from 'primevue/inputtext'
import FormFooter from '../../core/components/FormFooter.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { FIELD_LENGTH } from '../../core/constants'
import { createEmittentePorta, updateEmittentePorta } from '../api/emittentiFiscali'

const PREFISSO = 'amministrazione.emittenti_fiscali.porte'

const props = defineProps({
  // La porta in modifica; `null` in creazione.
  riga: { type: Object, default: null },
  // La PK dell'emittente: l'endpoint risolve da se' il soggetto-ruolo.
  emittenteId: { type: Number, required: true },
})
const emit = defineEmits(['saved', 'cancel'])

const { t } = useI18n()
const { execute, loading, campiErrati } = useApiHandler()

const inModifica = computed(() => props.riga != null)

const form = ref({ url: props.riga?.url ?? '' })
// Il form vive solo aperto: la fotografia si fissa alla nascita.
const { fissa, modificato, chiudiConConferma } = useDrawerFormPreserve(form, { visibile: () => true })
onMounted(fissa)

const salvabile = computed(() => form.value.url.trim() !== '')

// Scopo: apre la porta o ne corregge l'indirizzo pubblico.
async function salva() {
  if (!salvabile.value) return
  const payload = { indirizzo: form.value.url.trim() }
  const esito = await execute(
    () => (inModifica.value
      ? updateEmittentePorta(props.emittenteId, props.riga.id, payload)
      : createEmittentePorta(props.emittenteId, payload)),
    { successMessage: t(inModifica.value ? `${PREFISSO}.esito_modifica` : `${PREFISSO}.esito_crea`) },
  )
  if (esito === null) return
  fissa()
  emit('saved', esito)
}

// Annulla: con modifiche chiede conferma.
const annulla = () => chiudiConConferma(() => emit('cancel'))

defineExpose({ modificato, chiudiConConferma })
</script>

<template>
  <div class="form-grid">
    <div class="form-field">
      <label for="porta-indirizzo">{{ t(`${PREFISSO}.campo_indirizzo`) }}</label>
      <InputText
        id="porta-indirizzo"
        v-model="form.url"
        :maxlength="FIELD_LENGTH.PORTA_URL_MAX"
        :invalid="campiErrati.includes('indirizzo')"
        :placeholder="t(`${PREFISSO}.campo_indirizzo_placeholder`)"
        fluid
        @keyup.enter="salva"
      />
      <small class="app-text-muted">{{ t(`${PREFISSO}.campo_indirizzo_hint`) }}</small>
    </div>
    <FormFooter
      :loading="loading"
      :disabled="!salvabile"
      @save="salva"
      @cancel="annulla"
    />
  </div>
</template>
