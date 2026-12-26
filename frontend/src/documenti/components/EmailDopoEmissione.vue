<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Vuoi inviarlo per email?», la domanda DOPO un'emissione riuscita
//        (D-41 di brief-db-email-documenti-stampati). Il si' apre
//        `EmailDocumentoDrawer` sulla stampa appena nata.
//
// Uso, nel drawer del documento:
//   <EmailDopoEmissione ref="emailDopoEmissione" :sorgente-code :sorgente-id
//     :emittente-fiscale-id />
//   await emailDopoEmissione.value?.proponi(result.documento)
//   emit('saved', result)
//
// ⭐ DOPO e non dentro il dialog di emissione: la stampa da allegare nasce con
//    l'emissione, e una mail non partita non la deve toccare.
// ⛔ `proponi` si ASPETTA, prima di `emit('saved')`: `saved` chiude il drawer
//    del documento, e con lui la mail in composizione. La promessa si risolve
//    al «Non ora» o alla chiusura della mail (inviata o annullata).
// ⛔ Non si fa una domanda la cui risposta e' gia' un rifiuto: niente per chi
//    non ha `invia_email`, ne' per il super admin senza un'azienda scelta (la
//    posta si scrive dentro un'azienda, D-15). Resta «Invia per email» sulla
//    stampa, che dice il motivo.
import { defineAsyncComponent, onBeforeUnmount, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useActionPermission } from '../../core/composables/useActionPermission'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { usePostaSenzaAzienda } from '../../core/composables/usePostaSenzaAzienda'
import { MANAGE_ICONS } from '../../core/constants'
import { AZIONE_INVIA_EMAIL } from '../constants'

const EmailDocumentoDrawer = defineAsyncComponent(() => import('./EmailDocumentoDrawer.vue'))

defineProps({
  sorgenteCode: { type: String, required: true },
  sorgenteId: { type: [Number, null], default: null },
  emittenteFiscaleId: { type: [Number, null], default: null },
})

const { t } = useI18n()
const { confirmAction } = useConfirmAction()
const { isAllowed: puoInviare } = useActionPermission(AZIONE_INVIA_EMAIL)
const senzaAzienda = usePostaSenzaAzienda()

const documentoId = ref(null)
const visibile = ref(false)
let risolvi = null

function finito() {
  risolvi?.()
  risolvi = null
}

// Scopo: fa la domanda sulla stampa appena nata (`documento` della risposta di
//        `emetti/`) e torna quando l'operatore ha finito.
function proponi(documento) {
  if (documento?.id == null || !puoInviare.value || senzaAzienda.value) {
    return Promise.resolve()
  }
  return new Promise((resolve) => {
    risolvi = resolve
    confirmAction({
      header: t('documenti.email.azione'),
      message: t('documenti.email.dopo_emissione'),
      acceptLabel: t('documenti.email.dopo_emissione_si'),
      acceptIcon: MANAGE_ICONS.SEND,
      // «Annulla», subito dopo un'emissione, si legge «annulla il documento».
      rejectLabel: t('documenti.email.dopo_emissione_no'),
      onAccept: () => {
        documentoId.value = documento.id
        visibile.value = true
      },
      onReject: finito,
    })
  })
}

watch(visibile, (aperto) => { if (!aperto) finito() })
onBeforeUnmount(finito)

defineExpose({ proponi })
</script>

<template>
  <EmailDocumentoDrawer
    v-if="documentoId != null"
    v-model:visible="visibile"
    :documento-generato-id="documentoId"
    :sorgente-code="sorgenteCode"
    :sorgente-id="sorgenteId"
    :emittente-fiscale-id="emittenteFiscaleId"
  />
</template>
