<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la matrice utility / tipi di listino (config.listini_tipologie_utilities),
//        scheda di «Matrici»: a sinistra le utility, a destra tutti i tipi di
//        listino con un interruttore. Acceso = l'utility ammette listini di
//        quel tipo.
// ⭐ Matrice limitata dal catalogo (`ElencoDettaglio` + `MatriceCatalogo`), non
//    una lista: le utility e i tipi li decidono i loro cataloghi, e il verbo del
//    DB crea la coppia o la accende e la spegne. Niente «nuova riga».
// ⭐ Ogni interruttore salva da solo. ⚠️ Mostra lo stato del SERVER
//    (`:model-value`, non `v-model`): se il salvataggio e' rifiutato, o la
//    conferma annullata, torna dov'era.
// ⭐ Spegnere chiede sempre conferma e dice che cosa succede (Q-3 di
//    brief-db-be-fe-tipi-di-listino-per-utility): i listini che ci sono restano,
//    di nuovi non ne nascono, e gli articoli di quel tipo non entrano piu' in
//    offerte e contratti nuovi. Prima si rilegge: il numero dei listini puo'
//    essere cambiato da quando la pagina e' aperta.
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import Badge from 'primevue/badge'
import Column from 'primevue/column'
import Message from 'primevue/message'
import Tag from 'primevue/tag'
import ToggleSwitch from 'primevue/toggleswitch'
import ElencoDettaglio from '../../core/components/ElencoDettaglio.vue'
import MatriceCatalogo from '../../core/components/MatriceCatalogo.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useLazyTabLoad } from '../../core/composables/useLazyTabLoad'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useTabEvents } from '../../core/composables/useTabEvents'
import { READONLY_DOMAINS, TAB_ENTITIES } from '../../core/constants'
import { impostaUtilityTipoListino, listUtilitiesTipiListino } from '../api/utilitiesTipiListino'

const { t } = useI18n()
const { execute, loading } = useApiHandler()
const { confirmAction } = useConfirmAction()
const { emitDataChanged } = useTabEvents()
const { isReadonly } = useReadonlyMode(READONLY_DOMAINS.AMM_SOFTWARE)

const coppie = ref([])
const utilityScelta = ref(null)
// La pagina ha letto almeno una volta: prima, un elenco vuoto non vuol dire niente.
const letta = ref(false)
// Cambia quando un interruttore va rimesso allo stato del server.
const giro = ref(0)

const stessa = (a, b) => a.utility_id === b.utility_id && a.tipologia_id === b.tipologia_id

const utilities = computed(() => {
  const perId = new Map()
  for (const c of coppie.value) {
    if (!perId.has(c.utility_id)) {
      perId.set(c.utility_id, {
        id: c.utility_id, codice: c.utility_codice, descrizione: c.utility_descrizione, tipi: [],
      })
    }
    perId.get(c.utility_id).tipi.push(c)
  }
  return [...perId.values()]
})
const ammessi = (utility) => utility.tipi.filter((c) => c.attivo).length

// Scopo: (ri)legge la matrice; `false` se la lettura non riesce (l'errore lo
//        mostra `execute`, e a video resta cio' che c'era).
async function carica() {
  const dati = await execute(() => listUtilitiesTipiListino())
  if (dati === null) return false
  coppie.value = dati.results
  letta.value = true
  return true
}
useLazyTabLoad(carica)

async function salva(coppia, attivo) {
  const esito = await execute(
    () => impostaUtilityTipoListino(coppia.utility_id, coppia.tipologia_id, attivo),
    { successMessage: t(`amministrazione.matrice_utilities_listini.${attivo ? 'ammesso' : 'spento'}`) },
  )
  giro.value += 1
  if (esito === null) return
  coppie.value = coppie.value.map((c) => (stessa(c, esito) ? esito : c))
  emitDataChanged(TAB_ENTITIES.UTILITIES_TIPI_LISTINO, esito.id)
}

async function onCambia(coppia, attivo) {
  if (attivo) return salva(coppia, true)
  if (!(await carica())) {
    giro.value += 1
    return undefined
  }
  const fresca = coppie.value.find((c) => stessa(c, coppia))
  // Spenta o ritirata nel frattempo da qualcun altro: la rilettura lo mostra gia'.
  if (!fresca?.attivo) {
    giro.value += 1
    return undefined
  }
  const nomi = { utility: fresca.utility_descrizione, tipo: fresca.tipologia_descrizione }
  confirmAction({
    header: t('amministrazione.matrice_utilities_listini.spegni_titolo', nomi),
    message: [
      t('amministrazione.matrice_utilities_listini.spegni_listini', { ...nomi, n: fresca.listini_count }),
      t('amministrazione.matrice_utilities_listini.spegni_articoli', nomi),
    ].join(' '),
    acceptLabel: t('amministrazione.matrice_utilities_listini.spegni'),
    onAccept: () => salva(fresca, false),
    onReject: () => { giro.value += 1 },
  })
  return undefined
}
</script>

<template>
  <div class="app-page app-matrice-utilities-listini">
    <Message severity="info" :closable="false">
      {{ t('amministrazione.matrice_utilities_listini.aiuto') }}
    </Message>

    <ElencoDettaglio
      v-if="letta"
      v-model="utilityScelta"
      :voci="utilities"
      :chiave="(u) => u.id"
      :etichetta="(u) => u.descrizione"
    >
      <template #segni="{ voce: utility }">
        <Badge
          v-tooltip.top="t('amministrazione.matrice_utilities_listini.tipi_ammessi')"
          :value="ammessi(utility)"
          :severity="ammessi(utility) ? 'info' : 'warn'"
        />
      </template>

      <template #dettaglio="{ voce: utility }">
        <h4>{{ utility.codice }} — {{ utility.descrizione }}</h4>
        <Message v-if="!ammessi(utility)" severity="warn" :closable="false">
          {{ t('amministrazione.matrice_utilities_listini.nessun_tipo') }}
        </Message>
        <MatriceCatalogo
          :voci="utility.tipi"
          :chiave="(c) => c.tipologia_id"
          :label-voce="t('amministrazione.matrice_utilities_listini.col_tipo')"
        >
          <template #voce="{ voce }">{{ voce.tipologia_descrizione }}</template>
          <template #colonne>
            <Column :header="t('amministrazione.matrice_utilities_listini.col_ammesso')">
              <template #body="{ data }">
                <ToggleSwitch
                  :key="`${data.utility_id}-${data.tipologia_id}-${giro}`"
                  :model-value="data.attivo"
                  :disabled="isReadonly || loading"
                  :aria-label="data.tipologia_descrizione"
                  @update:model-value="(v) => onCambia(data, v)"
                />
              </template>
            </Column>
            <Column :header="t('amministrazione.matrice_utilities_listini.col_listini')">
              <template #body="{ data }">{{ data.listini_count }}</template>
            </Column>
            <Column :header="t('amministrazione.matrice_utilities_listini.col_origine')">
              <template #body="{ data }">
                <Tag
                  v-if="data.id != null"
                  :value="t(`amministrazione.matrice_utilities_listini.${data.nata_dal_seed ? 'dal_programma' : 'aggiunto_qui'}`)"
                  severity="secondary"
                />
              </template>
            </Column>
          </template>
        </MatriceCatalogo>
      </template>
    </ElencoDettaglio>
  </div>
</template>

<style scoped>
/* ⚠️ `.app-page` e la catena dei tab hanno `overflow: hidden`: di solito scorre
   la tabella della lista. Qui la tabella sta in una griglia e prende l'altezza
   delle sue righe: senza questo, i tipi e le utility oltre il bordo basso non
   si raggiungono. */
.app-matrice-utilities-listini {
  overflow-y: auto;
}
h4 {
  margin: 0 0 0.5rem;
}
</style>
