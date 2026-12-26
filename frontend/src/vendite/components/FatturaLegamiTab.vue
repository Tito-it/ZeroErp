<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: I LEGAMI DI UNA FATTURA, per l'assistenza (brief-db-fattura-numerata-
//        non-inviata §7, K-3): che cosa le sta attaccato, chi lo disfa e come,
//        e se ferma la pulizia (i verbi d'uscita dal lotto) o il recupero del
//        numero. Sola lettura, nella scheda «Legami» del `FatturaDrawer`.
//
// ⛔ NESSUNA REGOLA QUI, e nessun elenco di tipi: «ferma» sono le due risposte
//    del DB (`ferma_pulizia`, `ferma_recupero`), frase e rimedio arrivano dal
//    vocabolario `vendite.tipi_legami_fattura`. Un tipo nuovo si mostra da se'.
// ⛔ Non e' «Collegamenti» (da quale documento nasce) ne' «Storia» (cosa e'
//    successo).
// ⭐ Si RAGGRUPPA per tipo e per risposta: una fattura puo' avere centinaia di
//    righe, e all'assistenza serve «300 righe, vanno via con la fattura», non
//    300 voci. Due legami dello stesso tipo con risposte diverse (la nota di
//    credito fuori dal gruppo e un'altra no) restano due voci.
// ⚠️ Il componente si monta quando si entra nella scheda (`v-if` del drawer):
//    la lettura parte allora, e si rifa' a ogni rilettura del drawer ospite
//    (`versione`, BB `useLetturaDocumento`).
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import Tag from 'primevue/tag'
import { STATUS_ICONS } from '../../core/constants'
import { useLetturaDocumento } from '../../core/composables/useLetturaDocumento'
import { getFatturaLegami } from '../api/fatture'

const props = defineProps({
  fatturaId: { type: [Number, null], default: null },
  // Il dettaglio letto dal drawer ospite: ogni sua rilettura rilegge i legami.
  // `null` finche' non e' arrivato e' ammesso (niente `type`).
  versione: { required: true },
})

// Quanti id si scrivono per voce prima di «e altri n».
const MAX_ID = 10

const { t } = useI18n()
const { dati, caricati, loading } = useLetturaDocumento(getFatturaLegami, {
  docId: () => props.fatturaId,
  versione: () => props.versione,
})

const voci = computed(() => {
  const gruppi = new Map()
  for (const r of dati.value?.righe ?? []) {
    const chiave = `${r.tipo}|${r.ferma_pulizia}|${r.ferma_recupero}`
    let voce = gruppi.get(chiave)
    if (!voce) {
      voce = {
        chiave,
        descrizione: r.descrizione,
        tabella: r.tabella,
        comeSiDisfa: r.come_si_disfa,
        fermaPulizia: r.ferma_pulizia,
        fermaRecupero: r.ferma_recupero,
        ids: [],
        stati: new Set(),
        controparti: new Map(),
      }
      gruppi.set(chiave, voce)
    }
    voce.ids.push(r.record_id)
    if (r.stato) voce.stati.add(r.stato)
    if (r.controparte_fattura_id != null) voce.controparti.set(r.controparte_fattura_id, r)
  }
  return [...gruppi.values()]
})

// Prima cio' che ferma: e' la domanda di chi apre la scheda.
const sezioni = computed(() => [
  {
    chiave: 'ferma',
    titolo: t('vendite.fatture.legami.sez_ferma'),
    voci: voci.value.filter((v) => v.fermaPulizia || v.fermaRecupero),
  },
  {
    chiave: 'libero',
    titolo: t('vendite.fatture.legami.sez_libero'),
    voci: voci.value.filter((v) => !v.fermaPulizia && !v.fermaRecupero),
  },
].filter((s) => s.voci.length))

function dove(voce) {
  const primi = voce.ids.slice(0, MAX_ID).join(', ')
  const altri = voce.ids.length - MAX_ID
  return altri > 0
    ? t('vendite.fatture.legami.dove_altri', { tabella: voce.tabella, ids: primi, n: altri })
    : t('vendite.fatture.legami.dove', { tabella: voce.tabella, ids: primi })
}

// Il numero della fattura dall'altra parte; senza (bozza, o fuori dal
// perimetro di chi guarda) il suo id. Lo stato, se c'e', gli sta accanto.
function contropartePerNome(r) {
  const nome = r.controparte_numero_documento
    || t('vendite.fatture.legami.controparte_id', { id: r.controparte_fattura_id })
  return r.controparte_stato ? `${nome} · ${r.controparte_stato}` : nome
}
</script>

<template>
  <div v-if="loading && !caricati" class="app-loading">
    <i :class="STATUS_ICONS.CARICAMENTO" />
  </div>
  <!-- ⛔ «Non l'ho letto» non e' «non c'e' niente». -->
  <Message v-else-if="!caricati" severity="warn" :closable="false">
    {{ t('vendite.fatture.legami.non_caricati') }}
  </Message>
  <p v-else-if="!voci.length" class="app-text-muted">
    {{ t('vendite.fatture.legami.nessuno') }}
  </p>
  <template v-else>
    <div v-for="s in sezioni" :key="s.chiave" class="app-drawer-section" :data-sezione="s.chiave">
      <h4>{{ s.titolo }}</h4>
      <ul class="app-elenco-voci">
        <li v-for="v in s.voci" :key="v.chiave" class="app-elenco-voce fattura-legami__voce">
          <div class="fattura-legami__testa">
            <strong>{{ v.descrizione }}</strong>
            <Tag :value="String(v.ids.length)" severity="secondary" />
            <Tag v-if="v.fermaPulizia" :value="t('vendite.fatture.legami.ferma_pulizia')" severity="warn" />
            <Tag v-if="v.fermaRecupero" :value="t('vendite.fatture.legami.ferma_recupero')" severity="danger" />
            <Tag v-for="stato in v.stati" :key="stato" :value="stato" severity="info" />
            <Tag
              v-for="[id, r] in v.controparti"
              :key="id"
              :value="contropartePerNome(r)"
              severity="secondary"
            />
          </div>
          <span>{{ v.comeSiDisfa }}</span>
          <small class="app-text-muted">{{ dove(v) }}</small>
        </li>
      </ul>
    </div>
  </template>
</template>

<style scoped>
/* La voce ha tre righe (che cosa, come si disfa, dove sta): in colonna. */
.fattura-legami__voce {
  flex-direction: column;
  align-items: flex-start;
}
.fattura-legami__testa {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.4rem;
}
</style>
