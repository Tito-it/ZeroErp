<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: un articolo nella griglia del catalogo, col prezzo del cliente e il
//        «+». Senza prezzo si va alla scheda: il prezzo si chiede per una
//        quantita', che dalla richiesta in poi non si cambia piu' (D-S1), e la
//        quantita' si sceglie li'.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS } from '../../../core/constants'
import { formatQuantita } from '../../../core/utils/format'
import { useNegozioStore } from '../store'
import ImmagineArticolo from './ImmagineArticolo.vue'
import PrezzoVoce from './PrezzoVoce.vue'

const props = defineProps({
  articolo: { type: Object, required: true },
})
const { t } = useI18n()
const negozio = useNegozioStore()

const riga = computed(() => negozio.rigaDi(props.articolo.articolo_id))
const scheda = computed(() => ({ name: 'portale-articolo', params: { articoloId: props.articolo.articolo_id } }))
</script>

<template>
  <li class="articolo-card">
    <RouterLink :to="scheda" class="articolo-card__link">
      <ImmagineArticolo class="articolo-card__immagine" :immagine-id="articolo.immagine_id" />
      <span class="negozio-nota">{{ articolo.codice }}</span>
      <span class="articolo-card__nome">{{ articolo.descrizione }}</span>
    </RouterLink>
    <span v-if="riga" class="articolo-card__nel-carrello">
      {{ t('portale.negozio.catalogo.nel_carrello', { quantita: `${formatQuantita(riga.quantita)} ${riga.uom_codice}` }) }}
    </span>
    <div class="articolo-card__piede">
      <PrezzoVoce :voce="articolo" />
      <button
        v-if="articolo.ordinabile"
        type="button"
        class="articolo-card__piu"
        :aria-label="t('portale.negozio.catalogo.aggiungi', { nome: articolo.descrizione })"
        :disabled="riga?.modificabile === false"
        @click="negozio.aggiungiUno(articolo)"
      >
        <i :class="MANAGE_ICONS.ADD" aria-hidden="true" />
      </button>
    </div>
    <RouterLink v-if="articolo.richiedibile" :to="scheda" class="negozio-btn">
      {{ t('portale.negozio.prezzo.chiedi') }}
    </RouterLink>
  </li>
</template>

<style scoped>
.articolo-card {
  padding: 0.625rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
  background: var(--app-clienti-surface);
  border-radius: var(--app-clienti-radius);
}

.articolo-card__link {
  flex: 1;
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
  color: inherit;
  text-decoration: none;
}

.articolo-card__immagine {
  aspect-ratio: 4 / 3;
}

.articolo-card__nome {
  font-size: 0.875rem;
  font-weight: 600;
  line-height: 1.3;
  overflow-wrap: anywhere;
}

.articolo-card__nel-carrello {
  font-size: 0.75rem;
  font-weight: 600;
  color: var(--app-clienti-accent);
}

.articolo-card__piede {
  min-height: var(--app-clienti-tocco);
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.375rem;
}

.articolo-card__piu {
  flex: none;
  width: var(--app-clienti-tocco);
  height: var(--app-clienti-tocco);
  padding: 0;
  color: var(--app-clienti-accent-contrast);
  background: var(--app-clienti-accent);
  border: 0;
  border-radius: 50%;
  cursor: pointer;
}

.articolo-card__piu:hover {
  background: var(--app-clienti-accent-hover);
}

.articolo-card__piu:disabled {
  color: var(--app-clienti-text-muted);
  background: var(--app-clienti-border);
  cursor: default;
}
</style>
