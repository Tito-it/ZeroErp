<script setup>
// Scopo: Drawer di un passo della pratica: la testata col contesto e il lavoro
//        del passo (`FlussoEsecuzione`), col Salva nel footer.
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { DRAWER_WIDTH } from '../../core/constants'
import { NAV_ICONS } from '../../core/navigation'
import { statoFlussoSeverity } from '../../core/utils/severity'
import { unisciFotografie } from '../../core/composables/useDrawerFormPreserve'
import AppDrawer from '../../core/components/AppDrawer.vue'
import PraticaContextHeader from './PraticaContextHeader.vue'
import FlussoEsecuzione from './FlussoEsecuzione.vue'
import Tag from 'primevue/tag'

const { t } = useI18n()

const props = defineProps({
  visible: { type: Boolean, default: false },
  flusso: { type: Object, default: null },
  praticaId: { type: Number, default: null },
  // Pratica in stato terminale (CHIUSA/ANNULLATA): sola lettura. Il flusso si
  // puo' consultare ma non avviare/completare e non si generano flussi a valle.
  readonly: { type: Boolean, default: false },
})

const emit = defineEmits(['update:visible', 'saved', 'open-attivita'])

// Il lavoro del passo: ha il suo form, le sue modifiche non salvate e il suo Salva.
const esecuzione = ref(null)
const uscita = unisciFotografie(() => esecuzione.value)

const stato = computed(() => props.flusso?.stato_codice_interno || '')
// La descrizione umana (display field BE); il codice serve alla severity.
const statoDescrizione = computed(() => props.flusso?.stato_descrizione || stato.value)

function onSaved() {
  emit('saved')
  emit('update:visible', false)
}
</script>

<template>
  <!-- Il chrome e' di AppDrawer dal 2026-10-03
       (work-done/analisi-fe-chrome-drawer.md). -->
  <!-- Il footer segue lo stato del flusso: l'esito da registrare, il
       completamento di dominio (etichetta sua), oppure il solo «Chiudi». -->
  <AppDrawer
    :visible="props.visible"
    :title="flusso?.template_flusso_descrizione || t('pratiche.flusso_generico')"
    :icon="NAV_ICONS.PRATICHE"
    :action="t('pratiche.flusso_esecuzione')"
    :width="DRAWER_WIDTH.STANDARD"
    :readonly="props.readonly"
    :modificato="uscita.modificato.value"
    :conferma-uscita="uscita.chiudiConConferma"
    :footer="esecuzione?.daRegistrare ? 'form' : 'chiudi'"
    :loading="Boolean(esecuzione?.loading)"
    :save-disabled="Boolean(esecuzione?.salvaSpento)"
    :save-label="esecuzione?.salvaEtichetta ?? null"
    @update:visible="(v) => emit('update:visible', v)"
    @save="esecuzione?.salva()"
  >
    <template v-if="flusso">
    <!-- Header standard contesto pratica (BB PraticaContextHeader):
         numero pratica + soggetto + data apertura + id fiscale, identico
         su ogni drawer di esecuzione flusso. "Completa con esito" resta
         inline come transizione con dati di processo (form esito
         obbligatorio). -->
    <PraticaContextHeader
      :codice="flusso.pratica_codice"
      :pratica-id="flusso.pratica_id"
      :soggetto="flusso.pratica_soggetto_display"
      :data-apertura="flusso.pratica_data_apertura"
      :id-fiscale="flusso.pratica_soggetto_id_fiscale"
    >
      <template #status>
        <Tag :value="statoDescrizione" :severity="statoFlussoSeverity(stato)" />
      </template>
    </PraticaContextHeader>

    <!-- Assegnazione corrente del flusso (reparto + operatore), display fields
         dal BE. Mostrata solo se almeno uno valorizzato. -->
    <div v-if="flusso.unita_organizzativa_descrizione || flusso.risorsa_umana_display"
         class="form-grid-2col">
      <div v-if="flusso.unita_organizzativa_descrizione" class="form-field">
        <label>{{ t('pratiche.flusso_reparto') }}</label>
        <span class="form-value">{{ flusso.unita_organizzativa_descrizione }}</span>
      </div>
      <div v-if="flusso.risorsa_umana_display" class="form-field">
        <label>{{ t('pratiche.flusso_assegnatario') }}</label>
        <span class="form-value">{{ flusso.risorsa_umana_display }}</span>
      </div>
    </div>

    <FlussoEsecuzione
      ref="esecuzione"
      :flusso="flusso"
      :pratica-id="praticaId"
      :readonly="props.readonly"
      @saved="onSaved"
      @open-attivita="(payload) => emit('open-attivita', payload)"
    />
    </template>
  </AppDrawer>
</template>

<style scoped>
.form-value {
  font-size: 0.9rem;
  color: var(--app-text-color);
}
</style>
