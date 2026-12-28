<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le sezioni «Contatto» e «Indirizzo» della NASCITA di una
//        specializzazione di ruolo: il contatto e gli indirizzi del ruolo
//        inline, che la madre del DB scrive insieme alla specializzazione.
//        Il picker degli indirizzi segue il requisito del ruolo sulla natura
//        del soggetto scelto (`useNascitaRuolo`).
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): estratta da
//       `FornitoreDrawer`, montata anche da `SpecializzazioneDrawer`. Solo in
//       creazione: dopo, contatti e indirizzi si gestiscono dai loro drawer.
//       ⛔ Se il ruolo c'e' gia' (fornitore o reseller di un'altra azienda,
//       `nascita.ruoloGiaPresente`) gli indirizzi non si chiedono: sono comuni,
//       e il DB scarterebbe in silenzio quelli che il ruolo ha gia'.
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import ContattoForm from './ContattoForm.vue'
import IndirizzoSoggettoForm from './IndirizzoSoggettoForm.vue'

const props = defineProps({
  // Lo stato della nascita (`useNascitaRuolo`).
  nascita: { type: Object, required: true },
  campiErrati: { type: Array, default: () => [] },
})

const { t } = useI18n()
</script>

<template>
  <div class="app-drawer-section">
    <h4>{{ t('anagrafiche.soggetti.section_contatto') }}</h4>
  </div>
  <ContattoForm
    :campi-errati="props.campiErrati"
    :form="props.nascita.contatto.form"
    :tipi-contatto="props.nascita.contatto.tipiContatto"
    :unita-organizzative="props.nascita.contatto.unitaOrganizzative"
    :errors="props.nascita.contattoErrors.value"
    :show-u-o="false"
    :disabled="false"
  />
  <div class="app-drawer-section">
    <h4>{{ t('anagrafiche.soggetti.section_indirizzo') }}</h4>
  </div>
  <Message v-if="props.nascita.ruoloGiaPresente.value" severity="info" :closable="false">
    {{ t('anagrafiche.nascita.recapiti_comuni') }}
  </Message>
  <!-- Quello che chi monta chiede sull'indirizzo prima di scriverlo (il
       cliente: se vale anche per le altre forniture). -->
  <slot name="prima-indirizzo" />
  <!-- ⚠️ `.value`: `legameIndirizzo` e' un `computed` DENTRO la prop
       `nascita`, e il template non spacchetta i ref annidati. Senza, il form
       riceveva le chiavi del ref e la sezione indirizzi spariva (fino al
       2026-12-01; spec di questo componente). -->
  <IndirizzoSoggettoForm
    v-if="!props.nascita.ruoloGiaPresente.value"
    v-bind="props.nascita.legameIndirizzo.value"
    :campi-errati="props.campiErrati"
  />
</template>
