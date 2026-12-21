<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: LA spia «questa voce ha allegati»: la graffetta
//        `MANAGE_ICONS.ALLEGATI` col numero, e il numero detto per esteso a chi
//        non vede («2 allegati»). A zero, e sul null, non rende niente: la spia
//        si legge solo dove c'e' qualcosa.
//
// Nata il 2026-12-21 (regola del 2, ok Tid) per la colonna «Allegati» della
// lista delle mail (`config.email_log`), che la montano lo storico di un
// documento o di una controparte (`EmailStoricoLista`) e i log
// (`EmailLogLista`).
//
// ⭐ In una `<ListaConfigurabile>` e' la resa di `formato = allegati` in
//    `CellaConfigurabile`: la colonna e' una riga di `ui.lista_colonna` su un
//    conteggio, non uno slot della view. L'export scrive il numero.
// ⛔ La graffetta non dice altro: e' anche il pulsante «Allega» e l'icona di un
//    file allegato, sempre nel senso di «allegato».
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS } from '../constants'

const props = defineProps({
  // Il numero gia' letto dal caller. ⚠️ `type: null`, come `PredefinitoSegno`:
  //    un valore assente resta assente.
  numero: { type: null, default: null },
})

const { t } = useI18n()
const n = computed(() => Number(props.numero) || 0)
const nome = computed(() => t('core.allegati_spia', { n: n.value }, n.value))
</script>

<template>
  <span v-if="n > 0"
    class="allegati-spia" role="img" :aria-label="nome"
    v-tooltip.top="nome">
    <i :class="MANAGE_ICONS.ALLEGATI" aria-hidden="true" />
    <span aria-hidden="true">{{ n }}</span>
  </span>
</template>

<style scoped>
.allegati-spia {
  display: inline-flex;
  align-items: center;
  gap: 0.25rem;
  color: var(--app-text-muted);
}
</style>
