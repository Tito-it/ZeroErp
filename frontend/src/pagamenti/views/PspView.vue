<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: la gestione dei PSP (T13, D-T13-2: in Pagamenti, accanto ai canali
//        d'incasso che li usano). La pagina e' del BB delle specializzazioni di
//        `anagrafiche`; qui l'area, il modello dei permessi (`pagamenti/psp`) e
//        la configurazione.
// Note: ⚠️ Il PSP con canali accesi non si spegne (lo rifiuta il DB): prima si
//       spengono i canali, poi il PSP.
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { READONLY_DOMAINS, READONLY_MODELS, TAB_ENTITIES, TIPO_RUOLO } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { exportPsp } from '../api/pagamenti'
import { usePspStore } from '../stores/psp'
import SpecializzazionePagina from '../../anagrafiche/components/SpecializzazionePagina.vue'

useReadonlyMode(READONLY_DOMAINS.PAGAMENTI, READONLY_MODELS.PSP)
const store = usePspStore({ diCasa: true })
</script>

<template>
  <SpecializzazionePagina
    :store="store"
    rotta="pagamenti-psp"
    codice="pagamenti.psp"
    :export-fn="exportPsp"
    :tab-entity="TAB_ENTITIES.PSP"
    prefisso="pagamenti.psp"
    :tipo-ruolo="TIPO_RUOLO.PSP"
    tabella-codice="psp"
    :icona="NAV_ICONS.PSP"
  />
</template>
