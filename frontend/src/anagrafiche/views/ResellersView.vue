<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la gestione dei RESELLER (brief-db-reseller §6.5 punto 4: in
//        Anagrafiche, accanto ai vettori). La pagina e' del BB delle
//        specializzazioni; qui l'area, il modello dei permessi
//        (`anagrafiche/reseller`) e la configurazione. Il ritiro con la data e
//        l'azienda della riga li mostra il drawer dal dettaglio.
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS, READONLY_MODELS, TAB_ENTITIES, TIPO_RUOLO } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { exportResellers } from '../api/anagrafiche'
import { useResellersStore } from '../stores/resellers'
import SpecializzazionePagina from '../components/SpecializzazionePagina.vue'

useReadonlyMode(READONLY_DOMAINS.ANAGRAFICHE, READONLY_MODELS.RESELLER)
const store = useResellersStore({ diCasa: true })
</script>

<template>
  <SpecializzazionePagina
    :store="store"
    rotta="anagrafiche-resellers"
    codice="anagrafiche.resellers"
    :export-fn="exportResellers"
    :tab-entity="TAB_ENTITIES.RESELLER"
    prefisso="anagrafiche.resellers"
    :tipo-ruolo="TIPO_RUOLO.RESELLER"
    tabella-codice="resellers"
    :icona="NAV_ICONS.RESELLER"
    per-azienda
  />
</template>
