<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le note di UNA riga di un documento, a video, sopra o sotto la riga
//        (§7 riga 3 di brief-db-righe-documento-posizione-descrizione-note).
//        Le monta chi rende le righe negli slot `riga-prima` / `riga-dopo` di
//        `ListaConfigurabile`, con gli elenchi `note_prima` / `note_dopo` che
//        la pagina delle righe porta su ogni riga (BB BE
//        `NoteDiRigaPaginaMixin`).
//
// ⭐ A video la nota si vede SEMPRE (D-RD-5, D-RD-21): quella che non si stampa
//    porta l'icona `STATUS_ICONS.NON_SI_STAMPA`, col motivo nel tooltip.
// ⭐ Il testo e' quello scritto (`testo_md`, o `testo`), a capo dove l'operatore
//    e' andato a capo: com'e' anche nella lista delle note.
// ⚠️ Senza note non rende NIENTE (nemmeno l'involucro): la riga accessoria
//    vuota la nasconde `ListaConfigurabile` (`td:empty`).
// ⚠️ L'involucro non allarga la tabella, che e' `max-content`
//    (`width: 0; min-width: 100%`, come il dettaglio inline della lista).
import { useI18n } from 'vue-i18n'
import { STATUS_ICONS } from '../constants'

const { t } = useI18n()

defineProps({
  // [{ id, testo, testo_md, in_stampa, stile_codice_interno, ... }]
  note: { type: Array, default: () => [] },
})
</script>

<template>
  <div v-if="note && note.length" class="app-note-di-riga">
    <div v-for="n in note" :key="n.id" class="app-note-di-riga__nota">
      <i
        v-if="n.in_stampa === false"
        v-tooltip.top="t('note.non_si_stampa')"
        :class="STATUS_ICONS.NON_SI_STAMPA"
        class="app-note-di-riga__icona"
        :aria-label="t('note.non_si_stampa')"
      />
      <span class="app-note-di-riga__testo">{{ n.testo_md || n.testo }}</span>
    </div>
  </div>
</template>

<style scoped>
.app-note-di-riga {
  width: 0;
  min-width: 100%;
  display: flex;
  flex-direction: column;
  gap: 0.15rem;
}

.app-note-di-riga__nota {
  display: flex;
  align-items: baseline;
  gap: 0.4rem;
  color: var(--app-text-muted);
  font-style: italic;
}

.app-note-di-riga__icona {
  font-size: 0.85em;
  flex: none;
}

.app-note-di-riga__testo {
  white-space: pre-wrap;
  overflow-wrap: anywhere;
}
</style>
