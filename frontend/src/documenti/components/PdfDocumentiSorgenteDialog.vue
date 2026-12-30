<script setup>
// Scopo: Wrapper Dialog riusabile attorno a `DocumentiGeneratiSorgenteList`.
//        Mostra in popup la lista dei PDF generati per una sorgente +
//        sorgenteId, con azione di download per riga (la action e'
//        gia' interna alla lista). Usato dalla lista preventivi
//        (azione di riga "PDF") e da chi serva un picker rapido senza
//        aprire il drawer del preventivo.
//
//        Il building block sottostante e' `DocumentiGeneratiSorgenteList`
//        (lista configurabile `documenti.documenti_sorgente`), che legge al
//        cambio sorgente.
//        Qui passa `defaultExpanded=true`: in modalita' dialog dedicato
//        ha senso mostrare subito principale + allegati senza dover
//        espandere riga per riga (UX picker).
//
// ⭐ LE MAIL DEL DOCUMENTO (2026-12-20, brief-db-email-documenti-stampati giro
//    FE): seconda scheda «Email», lo storico del registro filtrato sulle
//    stampe di questo documento (`EmailStoricoLista`). Sta qui e non in ogni
//    drawer di documento: e' il punto da cui OGNI documento arriva alle sue
//    stampe (il pulsante PDF dei drawer, la voce PDF delle liste), una sede
//    per tutti. In modo SCELTA (il picker della mail) la scheda non c'e'.
import { ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Tabs from 'primevue/tabs'
import TabList from 'primevue/tablist'
import Tab from 'primevue/tab'
import TabPanels from 'primevue/tabpanels'
import TabPanel from 'primevue/tabpanel'
import AppDialog from '../../core/components/AppDialog.vue'
import EmailStoricoLista from '../../core/components/EmailStoricoLista.vue'
import { useEmailStoricoDocumentoStore } from '../../core/stores/emailStorico'
import DocumentiGeneratiSorgenteList from './DocumentiGeneratiSorgenteList.vue'

const { t } = useI18n()

const props = defineProps({
  visible: { type: Boolean, default: false },
  sorgenteCode: { type: String, required: true },
  sorgenteId: { type: [Number, null], required: true },
  // L'emittente del documento sorgente (PK `emittenti_fiscali`): la lista lo
  // gira al cancello di perimetro, perche' il super admin su «Tutti» non debba
  // scegliere l'emittente di un documento che glielo sta gia' dicendo. Il
  // chiamante lo prende dalla riga o dal dettaglio (`emittente_fiscale_id`).
  emittenteFiscaleId: { type: [Number, null], default: null },
  // Titolo personalizzabile dal caller (default: "Documenti generati").
  // Tipico uso: "Preventivo P-0001 — Documenti".
  title: { type: String, default: '' },
  // Abilita l'azione di riga "Aggiungi allegati" sui documenti generati
  // (es. offerta in EMESSA). Default off: la lista resta sola lettura.
  allowAllegati: { type: Boolean, default: false },
  // «Genera il PDF» a elenco vuoto (`DocumentiGeneratiSorgenteList`).
  generaSeVuota: { type: Boolean, default: false },
  // Modo SCELTA (2026-12-20): niente azioni di riga, e ogni file della stampa
  // ha «Allega», che esce come `scegli-file` col file. Lo usa il picker della
  // mail di un documento (`EmailDocumentoDrawer`).
  scelta: { type: Boolean, default: false },
})
const emit = defineEmits(['update:visible', 'scegli-file'])

const SCHEDE = { STAMPE: 'stampe', EMAIL: 'email' }
const scheda = ref(SCHEDE.STAMPE)
// A ogni riapertura si riparte dalle stampe (Tab dentro un contenitore che si
// riapre: frontend-standards §Tab-View).
watch(() => props.visible, (aperto) => { if (aperto) scheda.value = SCHEDE.STAMPE })

const storeEmail = useEmailStoricoDocumentoStore()
// Il padre si spegne a dialog chiuso: la lista non legge e si azzera.
const padreEmail = {
  sorgenteCodice: () => (props.visible ? props.sorgenteCode : null),
  sorgenteId: () => (props.visible ? props.sorgenteId : null),
}
</script>

<template>
  <AppDialog
    :visible="visible"
    @update:visible="v => emit('update:visible', v)"
    :header="title || t('documenti.lista.title')"
    width="xl"
    close-only
  >
    <template v-if="visible && sorgenteId != null">
      <DocumentiGeneratiSorgenteList
        v-if="scelta"
        :sorgente-code="sorgenteCode"
        :sorgente-id="sorgenteId"
        :emittente-fiscale-id="emittenteFiscaleId"
        scelta
        default-expanded
        @scegli-file="(f) => emit('scegli-file', f)"
      />
      <Tabs v-else v-model:value="scheda" lazy>
        <TabList>
          <Tab :value="SCHEDE.STAMPE">{{ t('documenti.lista.tab_stampe') }}</Tab>
          <Tab :value="SCHEDE.EMAIL">{{ t('documenti.lista.tab_email') }}</Tab>
        </TabList>
        <TabPanels>
          <TabPanel :value="SCHEDE.STAMPE">
            <DocumentiGeneratiSorgenteList
              :sorgente-code="sorgenteCode"
              :sorgente-id="sorgenteId"
              :emittente-fiscale-id="emittenteFiscaleId"
              :allow-allegati="allowAllegati"
              :genera-se-vuota="generaSeVuota"
              default-expanded
            />
          </TabPanel>
          <TabPanel :value="SCHEDE.EMAIL">
            <EmailStoricoLista :store="storeEmail" :padre="padreEmail" />
          </TabPanel>
        </TabPanels>
      </Tabs>
    </template>
  </AppDialog>
</template>
