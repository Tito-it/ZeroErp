<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: i sette giorni in testa all'agenda. Ogni giorno dice quante cose ci
//        scadono; un punto dice che c'e' un evento. Il clic ne mostra l'elenco
//        sotto. Le frecce cambiano settimana.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import { FASCIA_AGENDA, MANAGE_ICONS } from '../constants'
import { useAgendaStore } from '../stores/agenda'
import { eventiDelGiorno } from '../utils/agenda'
import { displayGiornoEsteso, nomeGiornoSettimana, parseIsoDate } from '../utils/date'
import { intlLocale } from '../i18n'

const { t, locale } = useI18n()
const store = useAgendaStore()

const lingua = computed(() => intlLocale(locale.value))

const giorni = computed(() => store.giorni.map((iso, i) => {
  const voci = store.settimana.results.filter(v => v.data_scadenza === iso)
  const eventi = eventiDelGiorno(store.eventi, iso).length
  const nome = displayGiornoEsteso(iso, lingua.value)
  return {
    iso,
    sigla: nomeGiornoSettimana(i, lingua.value).slice(0, 3),
    numero: parseIsoDate(iso).getDate(),
    quante: voci.length,
    eventi,
    scadute: voci.some(v => v.fascia === FASCIA_AGENDA.SCADUTA),
    etichetta: `${nome}: ${[
      t('core.agenda.n_scadenze', { n: voci.length }, voci.length),
      ...(eventi ? [t('core.agenda.evento.n_eventi', { n: eventi }, eventi)] : []),
    ].join(', ')}`,
  }
}))

// Il mese a cavallo di due si legge sul giovedi', come la settimana ISO.
const mese = computed(() => displayGiornoEsteso(store.giorni[3], lingua.value, { month: 'long', year: 'numeric' }))
</script>

<template>
  <div>
    <div class="agenda-settimana-testata">
      <span>{{ mese }}</span>
      <Button
        :icon="MANAGE_ICONS.PRECEDENTE"
        text
        rounded
        size="small"
        :aria-label="t('core.agenda.settimana_precedente')"
        @click="store.spostaSettimana(-1)"
      />
      <Button :label="t('core.agenda.fasce.OGGI')" text size="small" @click="store.spostaSettimana(0)" />
      <Button
        :icon="MANAGE_ICONS.SUCCESSIVO"
        text
        rounded
        size="small"
        :aria-label="t('core.agenda.settimana_successiva')"
        @click="store.spostaSettimana(1)"
      />
    </div>
    <div class="agenda-settimana-giorni">
      <button
        v-for="g in giorni"
        :key="g.iso"
        type="button"
        class="agenda-settimana-giorno"
        :class="{ oggi: g.iso === store.oggi, scelto: !store.fascia && g.iso === store.giorno }"
        :aria-label="g.etichetta"
        :aria-pressed="!store.fascia && g.iso === store.giorno"
        @click="store.scegliGiorno(g.iso)"
      >
        <span>{{ g.sigla }}</span>
        <strong :class="{ 'con-evento': g.eventi > 0 }">{{ g.numero }}</strong>
        <small :class="{ scadute: g.scadute }">{{ g.quante || '' }}</small>
      </button>
    </div>
  </div>
</template>

<style scoped>
.agenda-settimana-testata {
  display: flex;
  align-items: center;
}

.agenda-settimana-testata span {
  margin-right: auto;
  font-size: var(--app-font-size-sm);
  font-weight: 600;
  color: var(--app-text-color);
}

.agenda-settimana-giorni {
  display: grid;
  grid-template-columns: repeat(7, minmax(0, 1fr));
  gap: 2px;
}

.agenda-settimana-giorno {
  display: flex;
  flex-direction: column;
  align-items: center;
  gap: 2px;
  padding: 0.25rem 0;
  border: 1px solid transparent;
  border-radius: var(--app-border-radius);
  background: transparent;
  color: var(--app-text-muted);
  font-family: inherit;
  font-size: var(--app-font-size-sm);
  cursor: pointer;
}

.agenda-settimana-giorno:hover {
  background: var(--app-card-hover-bg);
}

.agenda-settimana-giorno.scelto {
  border-color: var(--app-card-hover-border);
}

.agenda-settimana-giorno strong {
  display: grid;
  place-items: center;
  width: 1.75rem;
  height: 1.75rem;
  border-radius: 50%;
  color: var(--app-text-color);
}

/* Il punto non occupa spazio: con o senza eventi i giorni restano allineati.
   Sta fuori dal cerchio del giorno di oggi, staccato: per questo e' negativo. */
.agenda-settimana-giorno strong.con-evento {
  position: relative;
}

.agenda-settimana-giorno strong.con-evento::after {
  content: '';
  position: absolute;
  top: -0.2rem;
  right: -0.2rem;
  width: 0.4rem;
  height: 0.4rem;
  border-radius: 50%;
  background: var(--app-evento-color);
}

.agenda-settimana-giorno.oggi strong {
  background: var(--app-sidebar-item-active-bg);
  color: var(--app-sidebar-item-active-color);
}

/* Lo spazio del numero c'e' anche a zero: i giorni restano allineati. */
.agenda-settimana-giorno small {
  min-height: 1rem;
  line-height: 1rem;
  font-weight: 600;
  color: var(--app-severity-info);
}

.agenda-settimana-giorno small.scadute {
  color: var(--app-severity-danger);
}
</style>
