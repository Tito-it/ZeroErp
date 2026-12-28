<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: l'AZIENDA di una specializzazione di ruolo che e' una riga per
//        soggetto e azienda (fornitore, reseller), sempre in sola lettura: in
//        modifica la ragione sociale del dettaglio, in creazione l'azienda di
//        lavoro (BB `EmittenteFiscaleField`, che senza un'azienda dice perche'
//        non si crea).
// Note: ⭐ Regola del 2 (ok Tid 2026-12-27, brief-db-fornitore-per-azienda):
//       estratto da `SpecializzazioneDrawer` alla seconda occorrenza
//       (`FornitoreDrawer`). Lo stato e' di `useNascitaRuolo` (prop
//       `nascita`, opzione `perAzienda`): chi monta spegne il «Salva» della
//       creazione con `nascita.senzaAzienda`.
//       Chi non nasce per azienda (vettore, PSP) non mostra niente: il suo
//       dettaglio non porta `emittente_ragione_sociale`.
import InputText from 'primevue/inputtext'
import EmittenteFiscaleField from '../../core/components/EmittenteFiscaleField.vue'

const props = defineProps({
  // Lo stato della nascita (`useNascitaRuolo`).
  nascita: { type: Object, required: true },
  // In modifica il dettaglio della specializzazione; `null` in creazione.
  dettaglio: { type: Object, default: null },
  etichetta: { type: String, required: true },
})
</script>

<template>
  <div v-if="props.dettaglio?.emittente_ragione_sociale !== undefined" class="form-field">
    <label>{{ props.etichetta }}</label>
    <InputText :model-value="props.dettaglio.emittente_ragione_sociale" disabled />
  </div>
  <div v-else-if="!props.dettaglio && props.nascita.perAzienda" class="form-field">
    <label>{{ props.etichetta }}</label>
    <EmittenteFiscaleField :model-value="props.nascita.azienda.value" />
  </div>
</template>
