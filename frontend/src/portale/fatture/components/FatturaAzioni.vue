<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: i due gesti su una fattura, uguali nell'elenco e nel dettaglio:
//        scaricare il PDF e chiedere di riceverla per mail
//        (brief-area-clienti-fatture-e-saldi §8, punti 12 e 16).
// ⛔ Se un gesto si puo' fare lo dice la fattura (`pdf_disponibile`,
//    `mail_richiedibile`), col motivo quando e' spento: qui non si decide.
// ⭐ Dopo la richiesta la riga si aggiorna con cio' che il verbo rende
//    (`aggiornata`): non si rilegge l'elenco.
// ⛔ L'indirizzo a cui va la mail non si mostra (D-F12).
import { useI18n } from 'vue-i18n'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { useFileDownload } from '../../../core/composables/useFileDownload'
import { MANAGE_ICONS, RECAPITO_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { labelOrCode } from '../../../core/utils/i18nLabel'
import { chiediFatturaPerMail, scaricaFatturaPdf } from '../api'
import { giorno } from '../formato'

const props = defineProps({
  // Una riga dell'elenco o il dettaglio: `fattura_id`, `numero`, i campi
  // `pdf_*` e `mail_*`.
  fattura: { type: Object, required: true },
})
const emit = defineEmits(['aggiornata'])

const { t, te, locale } = useI18n()
const { download, loading: inScarico } = useFileDownload()
const { execute, loading: inRichiesta } = useApiHandler()

// Il nome lo da' il backend; questo vale solo se non arriva.
const scaricaPdf = () => download(
  () => scaricaFatturaPdf(props.fattura.fattura_id),
  { fallbackFilename: [props.fattura.numero, 'pdf'].join('.') },
)

async function chiediMail() {
  const esito = await execute(() => chiediFatturaPerMail(props.fattura.fattura_id))
  if (esito !== null) emit('aggiornata', esito)
}

const motivo = (chiave) => labelOrCode(t, te, chiave, chiave)

// `mail_stato` di una richiesta non ancora partita o senza esito.
const MAIL_IN_CORSO = 'IN_CORSO'
</script>

<template>
  <div class="fattura-azioni">
    <div class="fattura-azioni__gesto">
      <button type="button" class="negozio-btn" :disabled="!fattura.pdf_disponibile || inScarico" @click="scaricaPdf">
        <i :class="MANAGE_ICONS.DOWNLOAD" aria-hidden="true" />
        {{ t('portale.fatture.scarica_pdf') }}
      </button>
      <span v-if="!fattura.pdf_disponibile && fattura.pdf_motivo_key" class="negozio-nota">
        {{ motivo(fattura.pdf_motivo_key) }}
      </span>
    </div>
    <div class="fattura-azioni__gesto">
      <button type="button" class="negozio-btn" :disabled="!fattura.mail_richiedibile || inRichiesta" @click="chiediMail">
        <i :class="RECAPITO_ICONS.EMAIL" aria-hidden="true" />
        {{ t('portale.fatture.mail.chiedi') }}
      </button>
      <!-- Perche' non si puo' chiedere; e com'e' finita l'ultima richiesta. Quella
           in corso la dice gia' il motivo. -->
      <span v-if="!fattura.mail_richiedibile && fattura.mail_motivo_key" class="negozio-nota">
        {{ motivo(fattura.mail_motivo_key) }}
      </span>
      <span v-if="fattura.mail_data && fattura.mail_stato !== MAIL_IN_CORSO" class="negozio-nota">
        {{ t(`portale.fatture.mail_stato.${fattura.mail_stato}`, { data: giorno(fattura.mail_data, intlLocale(locale)) }) }}
      </span>
    </div>
  </div>
</template>

<style scoped>
.fattura-azioni {
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.fattura-azioni__gesto {
  display: flex;
  flex-wrap: wrap;
  align-items: center;
  gap: 0.5rem 0.75rem;
}
</style>
