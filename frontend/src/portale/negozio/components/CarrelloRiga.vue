<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: una riga del carrello nei suoi otto stati
//        (brief-negozio-area-clienti §4.5). ⭐ Lo stato lo calcola il backend, e
//        dice anche se quantita' e unita' si possono cambiare (`modificabile`):
//        qui si sceglie solo che frase dire e quali gesti offrire.
import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import { STATUS_ICONS } from '../../../core/constants'
import { intlLocale } from '../../../core/i18n'
import { displayGiornoEsteso, giornoAziendale } from '../../../core/utils/date'
import { formatCurrency, formatQuantita } from '../../../core/utils/format'
import { formatPrezzo, prezzoDellaVoce } from '../formato'
import { useNegozioStore } from '../store'
import AvvisoNegozio from './AvvisoNegozio.vue'
import ImmagineArticolo from './ImmagineArticolo.vue'
import SelettoreQuantita from './SelettoreQuantita.vue'

const props = defineProps({
  riga: { type: Object, required: true },
})
const { t, locale } = useI18n()
const negozio = useNegozioStore()

// Come si presenta ogni stato. `PRONTA` non dice niente.
const AVVISI = {
  RISPOSTA: { tono: 'success', icona: STATUS_ICONS.OK },
  SENZA_PREZZO: { tono: 'secondary', icona: STATUS_ICONS.INFO },
  IN_ATTESA: { tono: 'warn', icona: STATUS_ICONS.ATTESA },
  SCADUTA: { tono: 'warn', icona: STATUS_ICONS.IN_RITARDO },
  RIFIUTATA: { tono: 'danger', icona: STATUS_ICONS.ESCLUSO },
  NON_VENDIBILE: { tono: 'danger', icona: STATUS_ICONS.ESCLUSO },
  NON_ORDINABILE: { tono: 'danger', icona: STATUS_ICONS.BLOCCATO },
}

const giorno = (d) => displayGiornoEsteso(d, intlLocale(locale.value), { day: 'numeric', month: 'long', year: 'numeric' })
const avviso = computed(() => AVVISI[props.riga.stato] ?? null)
const fraseAvviso = computed(() => t(`portale.negozio.stato_riga.${props.riga.stato}`, {
  chiesto: giorno(giornoAziendale(props.riga.prezzo_chiesto_at)),
  scadenza: giorno(props.riga.risposta_valida_fino),
}))
const conPrezzo = computed(() => ['PRONTA', 'RISPOSTA'].includes(props.riga.stato))
const omaggio = computed(() => conPrezzo.value && props.riga.omaggio)
const prezzo = computed(() => formatPrezzo(prezzoDellaVoce(props.riga, negozio.ivaInclusa)))
const prima = computed(() => {
  const vecchio = negozio.prezziDiPrima[props.riga.riga_id]
  return vecchio ? formatPrezzo(prezzoDellaVoce(vecchio, negozio.ivaInclusa)) : null
})
const quantita = computed(() => `${formatQuantita(props.riga.quantita)} ${props.riga.uom_codice}`)

// Il meno che si puo' chiedere dell'unita' della riga: il suo passo, o uno.
const minimo = computed(() => Number(props.riga.passo) || 1)

const porta = (q) => negozio.metti(props.riga.articolo_id, q, props.riga.uom_id)
</script>

<template>
  <li class="carrello-riga">
    <ImmagineArticolo class="carrello-riga__immagine" :immagine-id="riga.immagine_id" />
    <div class="carrello-riga__corpo">
      <div class="carrello-riga__testa">
        <span class="carrello-riga__nome">{{ riga.descrizione }}</span>
        <!-- L'importo della riga col suo prezzo: con l'IVA al privato, senza
             all'azienda. ⚠️ La somma delle righe con l'IVA puo' scostarsi di
             qualche centesimo dal totale, che resta quello del riepilogo. -->
        <strong v-if="omaggio">{{ t('portale.negozio.prezzo.omaggio') }}</strong>
        <strong v-else-if="conPrezzo">{{ formatCurrency(negozio.ivaInclusa ? riga.importo_con_iva : riga.importo) }}</strong>
      </div>
      <span class="negozio-nota">
        {{ riga.codice }}<template v-if="conPrezzo && !omaggio"> · {{ prezzo }} / {{ riga.uom_codice }}</template>
      </span>
      <AvvisoNegozio v-if="prima" tono="warn" :icona="STATUS_ICONS.INFO">
        {{ t('portale.negozio.prezzo.prima_era', { prezzo: prima, um: riga.uom_codice }) }}
      </AvvisoNegozio>
      <AvvisoNegozio v-if="avviso" :tono="avviso.tono" :icona="avviso.icona">
        {{ fraseAvviso }}
        <q v-if="riga.stato === 'RIFIUTATA' && riga.rifiuto_motivo">{{ riga.rifiuto_motivo }}</q>
      </AvvisoNegozio>
      <button
        v-if="(riga.stato === 'SENZA_PREZZO' && riga.richiedibile) || riga.stato === 'SCADUTA'"
        type="button"
        class="negozio-btn"
        :disabled="negozio.inScrittura"
        @click="negozio.chiediPrezzo(riga.riga_id)"
      >
        {{ t(riga.stato === 'SCADUTA' ? 'portale.negozio.prezzo.chiedi_di_nuovo' : 'portale.negozio.prezzo.chiedi') }}
      </button>
      <div class="carrello-riga__gesti">
        <SelettoreQuantita
          v-if="riga.modificabile"
          :model-value="riga.quantita"
          :passo="riga.passo"
          :minimo="minimo"
          :nome="riga.descrizione"
          :disabled="negozio.inScrittura"
          @update:model-value="porta"
        />
        <strong v-else>{{ quantita }}</strong>
        <button type="button" class="carrello-riga__rimuovi" :disabled="negozio.inScrittura" @click="porta(0)">
          {{ t('portale.negozio.carrello.rimuovi') }}
        </button>
      </div>
    </div>
  </li>
</template>

<style scoped>
.carrello-riga {
  display: flex;
  gap: 0.75rem;
  padding: 0.75rem 0;
}

.carrello-riga + .carrello-riga {
  border-top: 1px solid var(--app-clienti-border);
}

.carrello-riga__immagine {
  flex: none;
  width: 64px;
  height: 64px;
}

.carrello-riga__corpo {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 0.375rem;
}

.carrello-riga__testa,
.carrello-riga__gesti {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.5rem;
}

.carrello-riga__nome {
  font-weight: 600;
  overflow-wrap: anywhere;
}

.carrello-riga__rimuovi {
  height: var(--app-clienti-tocco);
  padding: 0 0.5rem;
  font: inherit;
  font-size: 0.8125rem;
  font-weight: 600;
  color: var(--app-severity-danger);
  background: none;
  border: 0;
  cursor: pointer;
}
</style>
