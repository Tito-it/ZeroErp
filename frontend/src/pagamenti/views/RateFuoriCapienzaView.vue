<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: pagina delle RATE FUORI CAPIENZA — l'elenco che rende onesta la
//        forzatura.
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS } from '../../core/constants'
import RateFuoriCapienzaSearchTable from '../components/RateFuoriCapienzaSearchTable.vue'
import { useRateFuoriCapienzaStore } from '../stores/rateFuoriCapienza'

useReadonlyMode(READONLY_DOMAINS.PAGAMENTI)

// Lo store di casa lo dichiara la VISTA, prima del figlio che lo usa
// (`storeDellaScheda`, D8: riprende gli ultimi filtri della pagina solo se la
// prima chiamata e' `{ diCasa: true }`).
useRateFuoriCapienzaStore({ diCasa: true })
</script>

<template>
  <div class="app-page">
    <RateFuoriCapienzaSearchTable />
  </div>
</template>
