<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: La pagina del link dell'email dell'iscrizione da se'
// (`/iscrizione/:token`): il BB `AttivazioneVestePage` sulla porta
// dell'iscrizione. Verifica (serve la password?), conferma, e l'esito del BE:
// solo `CONFERMATA` porta al login.
import AttivazioneVestePage from '../../core/components/AttivazioneVestePage.vue'
import { PORTA_ISCRIZIONE } from '../api/iscrizione'
</script>

<template>
  <AttivazioneVestePage :porta="PORTA_ISCRIZIONE" />
</template>
