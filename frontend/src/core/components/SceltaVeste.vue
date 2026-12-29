<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Per chi vuoi entrare?» — il passo della scelta del login, quando
//        sulla porta la persona ha piu' vesti (B5 di brief-db-accessi-area-
//        clienti §5.5.8). Una voce per soggetto, col tipo sotto.
// Note: ha l'aspetto dell'area clienti e non quello del cerchio di accesso: ci
//       si arriva solo da una porta, e l'elenco puo' essere piu' lungo del
//       cerchio. ⚠️ `app-clienti-chiara`: la sessione non c'e' ancora, quindi
//       nemmeno il tema dell'utente, e l'area parte chiara (D-FE-3).
//       Presentazione sola: la sfida e gli errori restano a `LoginView`.
import { useI18n } from 'vue-i18n'
import LogoBrand from './LogoBrand.vue'
import LinkInformazioni from './LinkInformazioni.vue'
import { MANAGE_ICONS } from '../constants'
import { etichettaRuoloApplicativo, nomeDellaVeste } from '../utils/i18nLabel'

defineProps({
  // `[{ identita_id, ruolo_applicativo, denominazione }]`
  vesti: { type: Array, required: true },
  errore: { type: String, default: '' },
  disabled: { type: Boolean, default: false },
})
const emit = defineEmits(['scegli', 'annulla'])

const { t, te } = useI18n()
</script>

<template>
  <div class="scelta-veste app-clienti-chiara">
    <main class="scelta-veste__colonna">
      <LogoBrand :show-text="false" size="large" />
      <h1 class="scelta-veste__titolo">{{ t('auth.scelta_veste.chiedi') }}</h1>
      <div v-if="errore" class="login-error" role="alert">{{ errore }}</div>
      <ul class="scelta-veste__elenco">
        <li v-for="veste in vesti" :key="veste.identita_id">
          <button
            type="button"
            class="scelta-veste__voce"
            :disabled="disabled"
            @click="emit('scegli', veste)"
          >
            <span class="scelta-veste__testo">
              <span class="scelta-veste__nome">{{ nomeDellaVeste(t, veste) }}</span>
              <span class="scelta-veste__tipo">
                {{ etichettaRuoloApplicativo(t, te, veste.ruolo_applicativo) }}
              </span>
            </span>
            <i :class="MANAGE_ICONS.SUCCESSIVO" aria-hidden="true" />
          </button>
        </li>
      </ul>
      <button type="button" class="scelta-veste__annulla" :disabled="disabled" @click="emit('annulla')">
        {{ t('auth.back_to_login') }}
      </button>
    </main>
    <LinkInformazioni />
  </div>
</template>

<style scoped>
.scelta-veste {
  position: relative;
  min-height: 100dvh;
  box-sizing: border-box;
  padding: 3rem 1rem;
  display: flex;
  justify-content: center;
  background: var(--app-clienti-bg);
  color: var(--app-clienti-text);
}

.scelta-veste__colonna {
  width: 100%;
  max-width: 26rem;
  margin: auto 0;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.scelta-veste__titolo {
  margin: 0;
  font-size: 1.625rem;
  line-height: 1.15;
  letter-spacing: -0.02em;
}

.scelta-veste__elenco {
  list-style: none;
  margin: 0;
  padding: 0;
  display: flex;
  flex-direction: column;
  gap: 0.625rem;
}

.scelta-veste__voce {
  width: 100%;
  min-height: 4rem;
  padding: 0.75rem 1rem;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
  text-align: left;
  font: inherit;
  color: inherit;
  background: var(--app-clienti-surface);
  border: 1px solid var(--app-clienti-border);
  border-radius: var(--app-clienti-radius);
  cursor: pointer;
}

.scelta-veste__voce:hover:not(:disabled) {
  border-color: var(--app-clienti-accent);
}

.scelta-veste__voce:disabled {
  color: var(--app-clienti-text-muted);
  cursor: default;
}

.scelta-veste__testo {
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 0.125rem;
}

.scelta-veste__nome {
  font-weight: 600;
  overflow-wrap: anywhere;
}

.scelta-veste__tipo {
  font-size: var(--app-font-size-sm);
  color: var(--app-clienti-text-muted);
}

.scelta-veste__annulla {
  align-self: center;
  min-height: var(--app-clienti-tocco);
  padding: 0 1rem;
  font: inherit;
  font-weight: 600;
  color: var(--app-clienti-accent);
  background: none;
  border: 0;
  cursor: pointer;
}

.scelta-veste__annulla:disabled {
  color: var(--app-clienti-text-muted);
  cursor: default;
}

/* Il link nasce bianco con l'ombra, per lo sfondo nero delle pagine di accesso. */
.scelta-veste :deep(.login-informazioni),
.scelta-veste :deep(.login-informazioni:hover) {
  color: var(--app-clienti-text-muted);
  text-shadow: none;
}
</style>
