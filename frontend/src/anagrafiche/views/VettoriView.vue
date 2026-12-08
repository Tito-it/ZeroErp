<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la gestione dei VETTORI (T13, D-T13-2: in Anagrafiche, accanto ai
//        fornitori). La pagina e' del BB delle specializzazioni; qui l'area,
//        il modello dei permessi (`anagrafiche/vettore`) e la configurazione.
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS, READONLY_MODELS, TAB_ENTITIES, TIPO_RUOLO } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { exportVettori } from '../api/anagrafiche'
import { useVettoriStore } from '../stores/vettori'
import SpecializzazionePagina from '../components/SpecializzazionePagina.vue'

useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.VETTORE)
const store = useVettoriStore({ diCasa: true })
</script>

<template>
  <SpecializzazionePagina
    :store="store"
    rotta="anagrafiche-vettori"
    codice="anagrafiche.vettori"
    :export-fn="exportVettori"
    :tab-entity="TAB_ENTITIES.VETTORE"
    prefisso="anagrafiche.vettori"
    :tipo-ruolo="TIPO_RUOLO.VETTORE"
    tabella-codice="vettori"
    :icona="NAV_ICONS.VETTORI"
  />
</template>
