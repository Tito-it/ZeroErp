<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: pagina degli INCASSI DA RISOLVERE — cio' che resta da fare dopo la
//        registrazione: dare una fattura al denaro da attribuire, dire com'e'
//        finito quello non nostro.
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS } from '../../core/constants'
import IncassiDaRisolvereSearchTable from '../components/IncassiDaRisolvereSearchTable.vue'
import { useIncassiDaRisolvereStore } from '../stores/incassiDaRisolvere'

useReadonlyMode(READONLY_DOMAINS.PAGAMENTI)

// Lo store di casa lo dichiara la VISTA, prima del figlio che lo usa
// (`storeDellaScheda`, D8).
useIncassiDaRisolvereStore({ diCasa: true })
</script>

<template>
  <div class="app-page">
    <IncassiDaRisolvereSearchTable />
  </div>
</template>
