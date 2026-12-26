<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Le mail mandate a una CONTROPARTE (il suo soggetto-ruolo), in un
//        drawer di sola consultazione: lo storico del registro filtrato sulla
//        controparte (brief-db-email-documenti-stampati, giro FE). Lo apre la
//        lista dei clienti dal kebab di riga.
// ⭐ Il padre si spegne a drawer chiuso (`null`): la lista non legge e lo
//    store si azzera, cosi' la controparte di prima non lampeggia sotto la
//    prossima (stessa forma di `TitoliIvaSoggettoDrawer`).
import { useI18n } from 'vue-i18n'
import AppDrawer from './AppDrawer.vue'
import EmailStoricoLista from './EmailStoricoLista.vue'
import { useEmailStoricoControparteStore } from '../stores/emailStorico'
import { DRAWER_WIDTH } from '../constants'
import { NAV_ICONS } from '../navigation'

const props = defineProps({
  visible: { type: Boolean, required: true },
  soggettoRuoloId: { type: [Number, null], default: null },
  // Il nome della controparte, per la testata.
  controparte: { type: String, default: '' },
})
const emit = defineEmits(['update:visible'])

const { t } = useI18n()
const store = useEmailStoricoControparteStore()

const padre = {
  soggettoRuoloId: () => (props.visible ? props.soggettoRuoloId : null),
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    @update:visible="(v) => emit('update:visible', v)"
    :title="controparte
      ? t('core.email_storico.titolo_di', { nome: controparte })
      : t('core.email_storico.titolo')"
    :icon="NAV_ICONS.EMAIL"
    :width="DRAWER_WIDTH.WIDE"
    footer="chiudi"
    :proteggi-corpo="false"
  >
    <EmailStoricoLista :store="store" :padre="padre" />
  </AppDrawer>
</template>
