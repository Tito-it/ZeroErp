<script setup>
// Scopo: vista principale Gestione Soggetti.
// Il deep-link `?open=<uuid>` (ricerca universale, veste) apre il drawer del
// soggetto in edit mode (`useIngressoDaQuery`).
// Supporta apertura diretta drawer contatti/indirizzi dalla lista.
import { ref } from 'vue'
import { useDrawerState } from '../../core/composables/useDrawerState'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS, READONLY_MODELS } from '../../core/constants'
import { useSoggettiStore } from '../stores/soggetti'
import SoggettiSearchTable from '../components/SoggettiSearchTable.vue'
import SoggettoDrawer from '../components/SoggettoDrawer.vue'
import ContattiSoggettoDrawer from '../components/ContattiSoggettoDrawer.vue'
import IndirizziSoggettoDrawer from '../components/IndirizziSoggettoDrawer.vue'
import ContiBancariDrawer from '../components/ContiBancariDrawer.vue'

const drawer = useDrawerState()

// Lo store di casa della scheda (`storeDellaScheda`, D8): lo dichiara la
// vista, prima dei figli. `SoggettiSearchTable` e `SoggettoDrawer` lo chiamano
// senza opzioni e ricevono lo stesso.
useSoggettiStore({ diCasa: true })
useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.SOGGETTO)

// Drawer contatti/indirizzi/conti bancari dalla lista
const contattiDrawer = ref({ visible: false, soggettoId: null })
const indirizziDrawer = ref({ visible: false, soggettoId: null })
const contiBancariDrawer = ref({ visible: false, soggettoId: null, ownerName: '' })

function onContatti(data) {
  contattiDrawer.value = { visible: true, soggettoId: data.id }
}

function onIndirizzi(data) {
  indirizziDrawer.value = { visible: true, soggettoId: data.id }
}

function onContiBancari(data) {
  contiBancariDrawer.value = {
    visible: true,
    soggettoId: data.id,
    ownerName: data.ragione_sociale_completa || '',
  }
}

// La scheda del soggetto (uuid) dal deep-link: i tipi ruolo senza una lista
// propria arrivano qui.
// ⭐ Deep-link `?open=<id>` (D-BE-T13-3, 2026-11-30): la ricerca universale e
//    il salto da una veste arrivano qui con la scheda da aprire
//    (`ingressoListaTipoRuolo`). Fino a quel giorno la si leggeva dal contesto
//    con un watcher su `route.fullPath`: restando sulla lista non si apriva.
useIngressoDaQuery({
  nomeRotta: 'anagrafiche-soggetti',
  gestori: {
    open: (grezzo) => {
      const id = idNellaForma(grezzo, FORME_ID.UUID)
      if (id !== null) drawer.editRow({ id }, 'id')
    },
  },
})
</script>

<template>
  <div class="app-page">
    <SoggettiSearchTable
      @new="drawer.openCreate"
      @row-click="(data) => drawer.editRow(data, 'id')"
      @contatti="onContatti"
      @indirizzi="onIndirizzi"
      @conti-bancari="onContiBancari"
    />

    <SoggettoDrawer
      :visible="drawer.state.visible"
      @update:visible="v => drawer.state.visible = v"
      :mode="drawer.state.mode"
      :item-id="drawer.state.itemId"
    />

    <ContattiSoggettoDrawer
      :visible="contattiDrawer.visible"
      @update:visible="v => contattiDrawer.visible = v"
      :soggetto-id="contattiDrawer.soggettoId"
    />

    <IndirizziSoggettoDrawer
      :visible="indirizziDrawer.visible"
      @update:visible="v => indirizziDrawer.visible = v"
      :soggetto-id="indirizziDrawer.soggettoId"
    />

    <ContiBancariDrawer
      :visible="contiBancariDrawer.visible"
      @update:visible="v => contiBancariDrawer.visible = v"
      :owner-id="contiBancariDrawer.soggettoId"
      :owner-name="contiBancariDrawer.ownerName"
    />
  </div>
</template>
