<script setup>
// Scopo: vista principale Gestione Clienti.
// SearchTable + Drawer creazione/visualizzazione.
// Sotto-drawer indirizzi e conti bancari dalla lista (come SoggettiView).
import { ref } from 'vue'
import { useDrawerState } from '../../core/composables/useDrawerState'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import { useDrawerSavedListRefresh } from '../../core/composables/useDrawerSavedListRefresh'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useClientiStore } from '../stores/clienti'
import ClientiSearchTable from '../components/ClientiSearchTable.vue'
import ClienteDrawer from '../components/ClienteDrawer.vue'
import SottoDrawerRuolo from '../components/SottoDrawerRuolo.vue'
import { READONLY_DOMAINS, READONLY_MODELS } from '../../core/constants'

const drawer = useDrawerState()
const store = useClientiStore({ diCasa: true })
const { onDrawerSaved } = useDrawerSavedListRefresh(store, drawer)
useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.CLIENTE)

// La scheda del cliente (`cliente_id`) dal deep-link; il filtro della lista lo
// applica `useSearchTable` (`?search=`).
// ⭐ Deep-link `?open=<id>` (D-BE-T13-3, 2026-11-30): la ricerca universale e
//    il salto da una veste arrivano qui con la scheda da aprire
//    (`ingressoListaTipoRuolo`). Fino a quel giorno la si leggeva dal contesto
//    con un watcher su `route.fullPath`: restando sulla lista non si apriva.
useIngressoDaQuery({
  nomeRotta: 'anagrafiche-clienti',
  gestori: {
    open: (grezzo) => {
      const id = idNellaForma(grezzo, FORME_ID.INTERO)
      if (id !== null) drawer.editRow({ id }, 'id')
    },
  },
})

// Sotto-drawer del ruolo dalla lista (soggetto, contatti, indirizzi, conti),
// sull'istanza di servizio della riga (BB `SottoDrawerRuolo`, 2026-11-30).
const sottoDrawer = ref(null)
</script>

<template>
  <div class="app-page">
    <ClientiSearchTable
      @new="drawer.openCreate"
      @row-click="(data) => drawer.editRow(data, 'id')"
      @soggetto="(data) => sottoDrawer.apri('soggetto', data)"
      @contatti="(data) => sottoDrawer.apri('contatti', data)"
      @indirizzi="(data) => sottoDrawer.apri('indirizzi', data)"
      @conti-bancari="(data) => sottoDrawer.apri('conti-bancari', data)"
    />

    <ClienteDrawer
      :visible="drawer.state.visible"
      @update:visible="v => drawer.state.visible = v"
      :mode="drawer.state.mode"
      :cliente-id="drawer.state.itemId"
      @saved="onDrawerSaved"
      @cancelled="drawer.close"
    />

    <SottoDrawerRuolo ref="sottoDrawer" />
  </div>
</template>
