<script setup>
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: Vue
// Scopo: Il dialog del consenso al riuso della credenziale: la domanda del DB
//        (la sua frase, che nomina gia' email e username, multilingua), lo
//        username e le vesti della credenziale che si sta per collegare.
//        Conferma = si ripete il gesto dichiarando l'id letto; Annulla = la
//        domanda si chiude. La macchina e' `useRiusoCredenziale`.
// Note: ⭐ ESTRATTO IL 2026-12-07 (regola del 2, ok Tid, Q-FE-C11-1) da
//       `OperatoreDrawer`; il secondo consumatore e' `PortaleAccessoPanel`.
//       La frase che spiega che cosa succede confermando e' del dominio del
//       gesto (`spiegazione`): «l'operatore userà questo accesso» non vale
//       per il referente di un cliente.
//       ⚠️ Le vesti sono quelle che chi chiede puo' vedere (row level
//       security del DB, Q-FE-C11-2): il dialog le mostra come arrivano.
// ------------------------------------------------------------

import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import AppDialog from './AppDialog.vue'
import { etichettaRuoloApplicativo } from '../utils/i18nLabel'

const { t, te } = useI18n()

const props = defineProps({
  // Il ritorno di `useRiusoCredenziale`.
  riuso: { type: Object, required: true },
  // Che cosa succede confermando, nella lingua del dominio del gesto.
  spiegazione: { type: String, required: true },
})

// I ref del composable: l'oggetto non cambia, i ref si leggono da qui (in un
// oggetto passato come prop il template non li scarta da se').
const { dialogVisibile, credenziale, richiestaConferma, loading } = props.riuso
</script>

<template>
  <AppDialog
    :visible="dialogVisibile"
    :header="t('common.riuso_credenziale.titolo')"
    width="md"
    :loading="loading"
    :save-label="t('common.riuso_credenziale.conferma')"
    @save="riuso.conferma()"
    @cancel="riuso.annulla()"
  >
    <template v-if="credenziale">
      <Message severity="warn" :closable="false">{{ richiestaConferma?.messaggio }}</Message>
      <div class="form-field mt-1">
        <label>{{ t('common.riuso_credenziale.username') }}</label>
        <strong>{{ credenziale.username }}</strong>
      </div>
      <div class="form-field">
        <label>{{ t('common.riuso_credenziale.vesti') }}</label>
        <ul v-if="credenziale.vesti.length" class="riuso-vesti">
          <li v-for="(veste, i) in credenziale.vesti" :key="i">
            {{ etichettaRuoloApplicativo(t, te, veste.ruolo_applicativo) }}<template v-if="veste.soggetto"> — {{ veste.soggetto }}</template>
            <span class="app-text-muted">
              ({{ veste.attivo ? t('common.riuso_credenziale.veste_attiva') : t('common.riuso_credenziale.veste_spenta') }})
            </span>
          </li>
        </ul>
        <span v-else class="app-text-muted">{{ t('common.riuso_credenziale.nessuna_veste') }}</span>
      </div>
      <small class="app-field-hint">{{ spiegazione }}</small>
    </template>
  </AppDialog>
</template>

<style scoped>
.riuso-vesti {
  margin: 0;
  padding-left: 1.2rem;
}
</style>
