<script setup>
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// ------------------------------------------------------------
// Scopo: Chi ha un valore suo per un parametro: gli utenti, o le categorie
//        cliente. Il clic porta la voce nel form del drawer, il cestino toglie
//        il valore (la conferma e' del chiamante).
// Le righe: `{ override_id, chiave, nome, dettaglio, is_active, value,
//        user_update, data_update }`; `chiave` e' l'id dell'utente o della
//        categoria.
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import { MANAGE_ICONS } from '../../core/constants'
import { displayTimestamp } from '../../core/utils/date'

const { t } = useI18n()
defineProps({
  righe: { type: Array, required: true },
  intestazione: { type: String, required: true },
  vuoto: { type: String, required: true },
  // La `chiave` della voce aperta nel form.
  scelta: { type: Number, default: null },
  disabled: { type: Boolean, default: false },
  readonly: { type: Boolean, default: false },
})
const emit = defineEmits(['scegli', 'rimuovi'])
</script>

<template>
  <div v-if="righe.length === 0" class="app-field-hint">{{ vuoto }}</div>
  <div v-else class="personalizzazioni">
    <table class="app-mini-table">
      <thead>
        <tr>
          <th>{{ intestazione }}</th>
          <th>{{ t('config.impostazioni.personalizzazioni_valore') }}</th>
          <th>{{ t('config.impostazioni.personalizzazioni_modifica') }}</th>
          <th v-if="!readonly" />
        </tr>
      </thead>
      <tbody>
        <tr
          v-for="r in righe"
          :key="r.override_id"
          class="personalizzazioni__riga"
          :class="{ 'app-mini-table--scelta': r.chiave === scelta }"
          @click="!disabled && emit('scegli', r)"
        >
          <td>
            <!-- Il clic sale alla riga: il pulsante la rende raggiungibile da tastiera. -->
            <button type="button" class="personalizzazioni__nome" :disabled="disabled">{{ r.nome }}</button>
            <div v-if="r.dettaglio" class="personalizzazioni__sotto">{{ r.dettaglio }}</div>
            <Tag v-if="!r.is_active" severity="secondary"
              :value="t('config.impostazioni.personalizzazioni_non_attivo')" />
          </td>
          <td class="app-mono">{{ r.value }}</td>
          <td>
            {{ r.user_update }}
            <div class="personalizzazioni__sotto">{{ displayTimestamp(r.data_update) }}</div>
          </td>
          <td v-if="!readonly">
            <Button
              :icon="MANAGE_ICONS.DELETE"
              severity="danger"
              text
              size="small"
              :disabled="disabled"
              :aria-label="t('config.impostazioni.personalizzazioni_rimuovi')"
              v-tooltip.left="t('config.impostazioni.personalizzazioni_rimuovi')"
              @click.stop="emit('rimuovi', r)"
            />
          </td>
        </tr>
      </tbody>
    </table>
  </div>
</template>

<style scoped>
/* Con molte voci scorre l'elenco, non il form sotto. */
.personalizzazioni {
  max-height: 18rem;
  overflow-y: auto;
}
.personalizzazioni__riga {
  cursor: pointer;
}
.personalizzazioni__sotto {
  color: var(--app-text-muted);
}
.personalizzazioni__nome {
  padding: 0;
  border: 0;
  background: none;
  font: inherit;
  color: var(--app-link-color);
  text-align: left;
  cursor: inherit;
}
</style>
