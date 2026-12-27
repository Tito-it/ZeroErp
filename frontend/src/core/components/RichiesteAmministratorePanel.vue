<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le richieste all'amministratore, in home. Chi ha chiesto segue le sue:
//        le ritira, legge la risposta. Il `SUPER_ADMIN` vede quelle di ogni
//        azienda e risponde.
// Note: ⚠️ Per lavorare una richiesta il SUPER_ADMIN deve stare nella sua azienda
//       (lo pretende il database). Se ne ha aperta un'altra, l'unico gesto e'
//       passarci: la pagina riparte dalla home, e la richiesta e' qui.
//       Quali azioni sono possibili lo dicono i campi della riga (`aperta`,
//       `ritirabile`, `risposta_da_leggere`), calcolati dal database.
import { computed, onActivated, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Badge from 'primevue/badge'
import Button from 'primevue/button'
import Message from 'primevue/message'
import Tag from 'primevue/tag'
import RispostaAmministratoreDialog from './RispostaAmministratoreDialog.vue'
import RowActionsMenu from './RowActionsMenu.vue'
import { prendiInCaricoFlusso } from '../api/flussi'
import {
  listMieRichieste, listRichiesteTutteLeAziende, ritiraRichiesta, segnaRispostaLetta,
} from '../api/richiesteAmministratore'
import { azioniDaBersagli } from '../bersaglioGesto'
import { useApiHandler } from '../composables/useApiHandler'
import { useCambioEmittente } from '../composables/useCambioEmittente'
import { useConfirmAction } from '../composables/useConfirmAction'
import { useFetchVersion } from '../composables/useFetchVersion'
import { MANAGE_ICONS, STATO_FLUSSO, STATO_PRATICA } from '../constants'
import { labelOrCode } from '../utils/i18nLabel'
import { displayDate, oggiAziendaleString } from '../utils/date'
import { useAuthStore } from '../../stores/auth'

const { t, te } = useI18n()
const auth = useAuthStore()
const { confirmAction } = useConfirmAction()
const { chiediCambio, inCorso: cambioInCorso } = useCambioEmittente()
const lettura = useApiHandler()
const azione = useApiHandler()
const versione = useFetchVersion()

// Quante righe si leggono; «Mostra altre» ne chiede una pagina in piu', fino
// al tetto del backend.
const PASSO = 25
const TETTO = 200

const righe = ref([])
const totale = ref(0)
const limite = ref(PASSO)
const erroreLettura = ref(false)
const espanso = ref(true)
const rispostaVisibile = ref(false)
const inRisposta = ref(null)

const occupato = computed(() => azione.loading.value || cambioInCorso.value)

// ⚠️ Una lettura fallita non svuota l'elenco: «non lo so» non e' «nessuna
//    richiesta». Il pannello resta, e lo dice.
async function carica() {
  const mia = versione.tag()
  const leggi = auth.isSuperAdmin ? listRichiesteTutteLeAziende : listMieRichieste
  const esito = await lettura.execute(() => leggi({ limit: limite.value, offset: 0 }), { silent: true })
  if (!versione.isCurrent(mia)) return
  erroreLettura.value = esito === null
  if (esito === null) return
  righe.value = esito.results
  totale.value = esito.count
}

function mostraAltre() {
  limite.value = Math.min(limite.value + PASSO, TETTO)
  carica()
}

// Scopo: un gesto sulla richiesta, poi l'elenco riletto. Anche su un rifiuto:
//        di solito vuol dire che qualcun altro l'ha gia' lavorata.
async function esegui(chiamata, successMessage) {
  await azione.execute(chiamata, { successMessage })
  await carica()
}

function nellaMiaAzienda(riga) {
  const scelta = auth.emittenteAttivo?.emittente_fiscale_id ?? null
  return scelta === null || scelta === riga.emittente_fiscale_id
}

function rispondi(riga) {
  inRisposta.value = riga
  rispostaVisibile.value = true
}

// Chiuso il dialog si rilegge, qualunque sia l'esito: dopo un rifiuto («non e'
// piu' aperta») la riga a video e' vecchia, e il messaggio dice di ricaricare.
watch(rispostaVisibile, (aperto) => { if (!aperto) carica() })

function azioniRiga(riga) {
  if (auth.isSuperAdmin && !nellaMiaAzienda(riga)) {
    return [{
      key: 'passa',
      label: t('core.richiesta_amministratore.passa_azienda', { nome: riga.emittente_ragione_sociale }),
      icon: MANAGE_ICONS.VAI_A,
      disabled: occupato.value,
      command: () => chiediCambio(riga.emittente_fiscale_id, riga.emittente_ragione_sociale),
    }]
  }
  const voci = azioniDaBersagli([{ tipo: riga.target_tipo, id: riga.target_chiave }], auth)
    .map(a => ({ key: 'apri', label: a.label, icon: a.icon, command: a.esegui }))
  if (auth.isSuperAdmin) {
    if (riga.aperta && !riga.in_carico_risorsa_umana_id && riga.stato_flusso === STATO_FLUSSO.DA_ESEGUIRE) {
      voci.push({
        key: 'prendi',
        label: t('core.richiesta_amministratore.prendi'),
        icon: MANAGE_ICONS.CONFIRM,
        disabled: occupato.value,
        command: () => esegui(
          () => prendiInCaricoFlusso(riga.flusso_id), t('core.richiesta_amministratore.presa')),
      })
    }
    if (riga.aperta) {
      voci.push({
        key: 'rispondi',
        label: t('core.richiesta_amministratore.rispondi'),
        icon: MANAGE_ICONS.SEND,
        disabled: occupato.value,
        command: () => rispondi(riga),
      })
    }
    return voci
  }
  if (riga.risposta_da_leggere) {
    voci.push({
      key: 'letta',
      label: t('core.richiesta_amministratore.segna_letta'),
      icon: MANAGE_ICONS.CONFIRM,
      disabled: occupato.value,
      command: () => esegui(() => segnaRispostaLetta(riga.pratica_id)),
    })
  }
  if (riga.ritirabile) {
    voci.push({
      key: 'ritira',
      label: t('core.richiesta_amministratore.ritira'),
      icon: MANAGE_ICONS.ANNULLA,
      severity: 'danger',
      disabled: occupato.value,
      command: () => confirmAction({
        header: t('core.richiesta_amministratore.ritira'),
        message: t('core.richiesta_amministratore.ritira_conferma'),
        acceptLabel: t('core.richiesta_amministratore.ritira'),
        danger: true,
        onAccept: () => esegui(
          () => ritiraRichiesta(riga.pratica_id), t('core.richiesta_amministratore.ritirata')),
      }),
    })
  }
  return voci
}

// Scopo: lo stato della richiesta in un tag, dal punto di vista di chi legge.
function stato(riga) {
  if (riga.risposta_da_leggere) {
    return { label: t(`core.richiesta_amministratore.esiti.${riga.esito}`), severity: 'info' }
  }
  if (riga.stato_pratica === STATO_PRATICA.SOSPESA) {
    return { label: t('core.richiesta_amministratore.sospesa'), severity: 'secondary' }
  }
  if (riga.in_carico_risorsa_umana_id) {
    return { label: t('core.richiesta_amministratore.in_carico'), severity: 'info' }
  }
  return { label: t('core.richiesta_amministratore.in_attesa'), severity: 'warn' }
}

function scaduta(riga) {
  return riga.aperta && !!riga.data_scadenza && riga.data_scadenza < oggiAziendaleString()
}

// La home vive sotto KeepAlive: si rilegge a ogni rientro (scatta anche al
// primo montaggio).
onActivated(carica)
</script>

<template>
  <section v-if="totale > 0 || erroreLettura" class="richieste-panel">
    <div class="richieste-header">
      <h3 class="richieste-title">
        <i :class="MANAGE_ICONS.SEND" aria-hidden="true"></i>
        <span>{{ auth.isSuperAdmin
          ? t('core.richiesta_amministratore.titolo_da_chiudere')
          : t('core.richiesta_amministratore.titolo_mie') }}</span>
        <Badge :value="totale" severity="warn" />
      </h3>
      <Button
        :icon="espanso ? MANAGE_ICONS.COLLAPSE : MANAGE_ICONS.EXPAND"
        text
        rounded
        size="small"
        :aria-label="espanso ? t('sessions.hide_list') : t('sessions.show_list')"
        v-tooltip.left="espanso ? t('sessions.hide_list') : t('sessions.show_list')"
        @click="espanso = !espanso"
      />
    </div>
    <template v-if="espanso">
      <Message v-if="erroreLettura" severity="warn" :closable="false" size="small">
        {{ t('core.richiesta_amministratore.errore_lettura') }}
      </Message>
      <div v-for="riga in righe" :key="riga.pratica_id" class="app-voce-registro richiesta">
        <div class="richiesta-testo">
          <div class="richiesta-riga">
            <strong>{{ labelOrCode(t, te, riga.target_etichetta_key, riga.target_tipo) }}</strong>
            <Tag :value="stato(riga).label" :severity="stato(riga).severity" />
            <Tag v-if="scaduta(riga)" :value="t('core.richiesta_amministratore.scaduta')" severity="danger" />
            <small class="app-text-muted">{{ riga.pratica_codice }}</small>
          </div>
          <small v-if="auth.isSuperAdmin" class="app-text-muted">
            {{ t('core.richiesta_amministratore.da_chi', {
              chi: riga.richiedente || '—', azienda: riga.emittente_ragione_sociale }) }}
          </small>
          <small v-if="riga.aperta && riga.data_scadenza" class="app-text-muted">
            {{ t('core.richiesta_amministratore.entro', { data: displayDate(riga.data_scadenza) }) }}
          </small>
          <span v-if="riga.nota" class="richiesta-libero">{{ riga.nota }}</span>
          <span v-if="riga.risposta" class="richiesta-libero">
            <strong>{{ t('core.richiesta_amministratore.risposta') }}:</strong> {{ riga.risposta }}
          </span>
        </div>
        <RowActionsMenu
          :row="riga"
          :actions="azioniRiga(riga)"
          :disable-when-inactive="false"
          force-compact
        />
      </div>
      <Button
        v-if="righe.length < totale && limite < TETTO"
        :label="t('core.richiesta_amministratore.mostra_altre')"
        text
        size="small"
        :loading="lettura.loading.value"
        @click="mostraAltre"
      />
    </template>
    <RispostaAmministratoreDialog
      v-model:visible="rispostaVisibile"
      :richiesta="inRisposta"
    />
  </section>
</template>

<style scoped>
.richieste-panel {
  width: 100%;
  margin-bottom: 1.5rem;
  display: flex;
  flex-direction: column;
  gap: 0.5rem;
}

.richieste-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 0.75rem;
}

.richieste-title {
  display: flex;
  align-items: center;
  gap: 0.5rem;
  margin: 0;
  font-size: var(--app-font-size-base);
  font-weight: 600;
  color: var(--app-text-color);
}

.richiesta {
  display: flex;
  align-items: flex-start;
  justify-content: space-between;
  gap: 0.75rem;
}

.richiesta-testo {
  display: flex;
  flex-direction: column;
  gap: 0.25rem;
  min-width: 0;
}

.richiesta-riga {
  display: flex;
  align-items: center;
  flex-wrap: wrap;
  gap: 0.5rem;
}

.richiesta-libero {
  white-space: pre-line;
  overflow-wrap: anywhere;
}
</style>
