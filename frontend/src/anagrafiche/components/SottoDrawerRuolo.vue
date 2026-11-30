<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: i quattro SOTTO-DRAWER DI UN RUOLO aperti dal kebab di una lista di
//        specializzazioni (fornitori, vettori, PSP): il soggetto, i contatti,
//        gli indirizzi e i conti bancari del ruolo. Il padre chiama
//        `apri(tipo, riga)` (ref sul componente) con `tipo` fra `soggetto`,
//        `contatti`, `indirizzi`, `conti-bancari` (gli eventi del kebab) e la
//        riga della lista (`soggetto_id`, `soggetto_ruolo_id`,
//        `ragione_sociale_completa`, e `istanza_utility_id` quando la riga e'
//        un'istanza di servizio: i clienti — assente, `null`, il ruolo).
// Note: ⭐ Regola del 2 (D-BE-T13-1 (a), ok Tid 2026-11-30): estratto da
//       `FornitoriView`, montato anche dalla pagina delle specializzazioni e
//       da `ClientiView` (la sua copia, con l'istanza, ritirata alla verifica
//       del 2026-11-30).
import { ref } from 'vue'
import SoggettoDrawer from './SoggettoDrawer.vue'
import ContattiSoggettoDrawer from './ContattiSoggettoDrawer.vue'
import IndirizziSoggettoDrawer from './IndirizziSoggettoDrawer.vue'
import ContiBancariDrawer from './ContiBancariDrawer.vue'

const soggettoDrawer = ref({ visible: false, soggettoId: null })
const contattiDrawer = ref({ visible: false, ruoloId: null, istanzaUtilityId: null })
const indirizziDrawer = ref({ visible: false, ruoloId: null, istanzaUtilityId: null })
const contiBancariDrawer = ref({ visible: false, ruoloId: null, ownerName: '', istanzaUtilityId: null })

// Scopo: apre il sotto-drawer `tipo` sulla riga data.
function apri(tipo, riga) {
  const istanzaUtilityId = riga.istanza_utility_id ?? null
  if (tipo === 'soggetto') {
    soggettoDrawer.value = { visible: true, soggettoId: riga.soggetto_id }
  } else if (tipo === 'contatti') {
    contattiDrawer.value = { visible: true, ruoloId: riga.soggetto_ruolo_id, istanzaUtilityId }
  } else if (tipo === 'indirizzi') {
    indirizziDrawer.value = { visible: true, ruoloId: riga.soggetto_ruolo_id, istanzaUtilityId }
  } else if (tipo === 'conti-bancari') {
    contiBancariDrawer.value = {
      visible: true,
      ruoloId: riga.soggetto_ruolo_id,
      ownerName: riga.ragione_sociale_completa || '',
      istanzaUtilityId,
    }
  } else {
    throw new Error(`SottoDrawerRuolo: tipo sconosciuto «${tipo}»`)
  }
}

defineExpose({ apri })
</script>

<template>
  <SoggettoDrawer
    :visible="soggettoDrawer.visible"
    @update:visible="v => soggettoDrawer.visible = v"
    mode="edit"
    :item-id="soggettoDrawer.soggettoId"
  />

  <ContattiSoggettoDrawer
    :visible="contattiDrawer.visible"
    @update:visible="v => contattiDrawer.visible = v"
    :soggetto-id="contattiDrawer.ruoloId"
    :istanza-utility-id="contattiDrawer.istanzaUtilityId"
    context="ruolo"
  />

  <IndirizziSoggettoDrawer
    :visible="indirizziDrawer.visible"
    @update:visible="v => indirizziDrawer.visible = v"
    :soggetto-id="indirizziDrawer.ruoloId"
    :istanza-utility-id="indirizziDrawer.istanzaUtilityId"
    context="ruolo"
  />

  <ContiBancariDrawer
    :visible="contiBancariDrawer.visible"
    @update:visible="v => contiBancariDrawer.visible = v"
    :owner-id="contiBancariDrawer.ruoloId"
    :owner-name="contiBancariDrawer.ownerName"
    :istanza-utility-id="contiBancariDrawer.istanzaUtilityId"
    context="ruolo"
  />
</template>
