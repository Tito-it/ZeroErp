<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la sezione «Soggetto» della NASCITA di una specializzazione di ruolo:
//        in creazione il banner del soggetto scelto con «Cambia», o il
//        pulsante che riapre la ricerca; in modifica il solo banner del
//        soggetto del ruolo. La ricerca e' `SceltaSoggettoResolver`, montata accanto
//        all'`AppDrawer` (D-BE-T13-5).
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): estratta da
//       `FornitoreDrawer`, montata anche da `SpecializzazioneDrawer`. Lo stato
//       e' di `useNascitaRuolo` (prop `nascita`).
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Message from 'primevue/message'
import { MANAGE_ICONS } from '../../core/constants'
import SoggettoMessageBanner from '../../core/components/SoggettoMessageBanner.vue'

const props = defineProps({
  // Lo stato della nascita (`useNascitaRuolo`).
  nascita: { type: Object, required: true },
  // In modifica: il soggetto del ruolo, `{ ragione_sociale_completa,
  // codice_fiscale, partita_iva }`. `null` in creazione.
  soggettoDelRuolo: { type: Object, default: null },
  titolo: { type: String, required: true },
})

const { t } = useI18n()
</script>

<template>
  <h4>{{ props.titolo }}</h4>
  <template v-if="!props.soggettoDelRuolo">
    <!-- La nascita scrive anche contatti e indirizzi: senza il permesso su
         tutti e due il Salva e' spento, e qui c'e' il perche'. -->
    <Message v-if="props.nascita.motivoPermesso.value" severity="warn" :closable="false">
      {{ props.nascita.motivoPermesso.value }}
    </Message>
    <div v-if="props.nascita.soggetto.value">
      <SoggettoMessageBanner
        :ragione-sociale="props.nascita.soggetto.value.ragione_sociale"
        :id-fiscale="props.nascita.soggetto.value.cf || props.nascita.soggetto.value.piva"
      />
      <Button :label="t('resolver.change')" :icon="MANAGE_ICONS.EDIT"
        text size="small" class="mt-1" @click="props.nascita.cambia()" />
    </div>
    <div v-else>
      <Button :label="t('resolver.open')" :icon="MANAGE_ICONS.RICERCA"
        outlined @click="props.nascita.mostraResolver()" />
    </div>
  </template>
  <div v-else>
    <SoggettoMessageBanner
      :ragione-sociale="props.soggettoDelRuolo.ragione_sociale_completa"
      :id-fiscale="props.soggettoDelRuolo.codice_fiscale || props.soggettoDelRuolo.partita_iva"
    />
  </div>
</template>
