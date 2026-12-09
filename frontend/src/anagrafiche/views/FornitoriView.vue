<script setup>
// Scopo: Vista principale Gestione Fornitori.
// SearchTable + Drawer creazione/modifica + sotto-drawer del ruolo dalla lista
// (BB `SottoDrawerRuolo`, comune alle specializzazioni, 2026-11-30).
import { ref } from 'vue'
import { useDrawerState } from '../../core/composables/useDrawerState'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import { useDrawerSavedListRefresh } from '../../core/composables/useDrawerSavedListRefresh'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useFornitoriStore } from '../stores/fornitori'
import { READONLY_DOMAINS, READONLY_MODELS } from '../../core/constants'
import FornitoriSearchTable from '../components/FornitoriSearchTable.vue'
import FornitoreDrawer from '../components/FornitoreDrawer.vue'
import SottoDrawerRuolo from '../components/SottoDrawerRuolo.vue'

const drawer = useDrawerState()
const store = useFornitoriStore({ diCasa: true })
const { onDrawerSaved } = useDrawerSavedListRefresh(store, drawer)
useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.FORNITORE)

// La scheda del fornitore (`fornitore_id`) dal deep-link.
// ⭐ Deep-link `?open=<id>` (D-BE-T13-3, 2026-11-30): la ricerca universale e
//    il salto da una veste arrivano qui con la scheda da aprire
//    (`ingressoListaTipoRuolo`). Fino a quel giorno la si leggeva dal contesto
//    con un watcher su `route.fullPath`: restando sulla lista non si apriva.
useIngressoDaQuery({
  nomeRotta: 'anagrafiche-fornitori',
  gestori: {
    open: (grezzo) => {
      const id = idNellaForma(grezzo, FORME_ID.INTERO)
      if (id !== null) drawer.editRow({ id }, 'id')
    },
  },
})

// Sotto-drawer del ruolo dalla lista (soggetto, contatti, indirizzi, conti).
const sottoDrawer = ref(null)
</script>

<template>
  <div class="app-page">
    <FornitoriSearchTable
      @new="drawer.openCreate"
      @row-click="(data) => drawer.editRow(data, 'id')"
      @soggetto="(data) => sottoDrawer.apri('soggetto', data)"
      @contatti="(data) => sottoDrawer.apri('contatti', data)"
      @indirizzi="(data) => sottoDrawer.apri('indirizzi', data)"
      @conti-bancari="(data) => sottoDrawer.apri('conti-bancari', data)"
    />

    <FornitoreDrawer
      :visible="drawer.state.visible"
      @update:visible="v => drawer.state.visible = v"
      :mode="drawer.state.mode"
      :fornitore-id="drawer.state.itemId"
      @saved="onDrawerSaved"
      @cancelled="drawer.close"
    />

    <SottoDrawerRuolo ref="sottoDrawer" />
  </div>
</template>
