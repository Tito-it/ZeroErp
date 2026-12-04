<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Le PORTE di un'azienda (brief-db-accessi-area-clienti §5.10.5
//        punto 3, §5.14.6 punto 2): gli indirizzi — host, o host piu'
//        percorso — da cui i suoi clienti entrano nel portale. La porta dice
//        all'accesso di QUALE azienda e' la veste CLIENTE che si sta usando, e
//        la PRINCIPALE e' quella da cui partono gli inviti. Il SUPER_ADMIN ne
//        apre una nuova, corregge l'indirizzo, la spegne o la riaccende, le da'
//        il titolo di principale.
//        Aperto dal kebab della lista emittenti, come i tre fratelli (billing
//        account, utilities, registri).
// Note: ⛔ Una porta NON si cancella: si spegne. Un indirizzo resta occupato
//       anche da una porta spenta (il DB rifiuta con
//       `E_PORTA_INDIRIZZO_OCCUPATO`), perche' le attivazioni gia' spedite
//       portano quell'indirizzo.
//       ⭐ Dal 2026-12-04 la lista e' a catalogo
//       (`anagrafiche.emittenti_fiscali_porte`, 116) sul BB
//       `ListaConFormInline` + `useDrawerListaConForm`, come `ArticoloUomDrawer`;
//       il form e' `EmittenteFiscalePortaForm`. ⛔ Fino a quel giorno una
//       `DataTable` grezza sulla collezione intera, col form scritto qui.
//       ⭐ La lista ha `perimetro_emittente = t`: l'azienda del drawer e' il
//       suo emittente esplicito (`con-emittente`), altrimenti il SUPER_ADMIN su
//       «tutti gli emittenti» la vedrebbe sbarrata.
//       ⭐ Spegnere la principale le toglie il titolo, e riaccenderla non
//       glielo rida' (regola del DB): «Rendi principale» si offre sulle porte
//       accese che non lo sono.
import { useI18n } from 'vue-i18n'
import Message from 'primevue/message'
import AppDrawer from '../../core/components/AppDrawer.vue'
import AttivoTag from '../../core/components/AttivoTag.vue'
import ListaConFormInline from '../../core/components/ListaConFormInline.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useAzioniAttivo } from '../../core/composables/useAzioniAttivo'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useDrawerListaConForm } from '../../core/composables/useDrawerListaConForm'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { DRAWER_WIDTH, MANAGE_ICONS } from '../../core/constants'
import { updateEmittentePorta } from '../api/emittentiFiscali'
import { useEmittentiFiscaliPorteStore } from '../stores/emittentiFiscaliPorte'
import EmittenteFiscalePortaForm from './EmittenteFiscalePortaForm.vue'

const PREFISSO = 'amministrazione.emittenti_fiscali.porte'

const { t } = useI18n()
const isReadonly = useInjectReadonly()
const { execute } = useApiHandler()
const { confirmAction } = useConfirmAction()
const store = useEmittentiFiscaliPorteStore()

const props = defineProps({
  visible: Boolean,
  // La PK dell'emittente: l'endpoint risolve da se' il soggetto-ruolo.
  emittenteId: { type: Number, default: null },
  emittenteRagioneSociale: { type: String, default: '' },
})

const emit = defineEmits(['update:visible', 'close'])

// La colla col BB: l'azienda e' il padre SOLO a drawer aperto; footer e
// uscita seguono il form della porta.
const {
  listaRef, formAperto, padre, modificato, chiudiConConferma, footer, onFormAperto,
} = useDrawerListaConForm({
  visible: () => props.visible,
  padre: () => props.emittenteId,
})

function titolo() {
  const base = t(`${PREFISSO}.drawer_title`)
  return props.emittenteRagioneSociale ? `${base} — ${props.emittenteRagioneSociale}` : base
}

function cambiata() {
  if (listaRef.value) listaRef.value.cambiata()
}

// Spegnere e riaccendere passano dal verbo di modifica, con la sola chiave
// `attivo`: l'indirizzo resta com'e'. ⚠️ Le conferme citano `codice`: qui e'
// l'indirizzo pubblico della porta.
const { azioniAttivo } = useAzioniAttivo(
  { update: (id, payload) => updateEmittentePorta(props.emittenteId, id, payload) },
  { prefisso: PREFISSO, onDone: cambiata },
)

// Scopo: da' alla porta il titolo di principale (lo perde quella che lo
//        aveva, nello stesso verbo del DB): da qui partono gli inviti.
function rendiPrincipale(riga) {
  confirmAction({
    header: t(`${PREFISSO}.conferma_principale_title`),
    message: t(`${PREFISSO}.conferma_principale`, { codice: riga.url }),
    onAccept: async () => {
      const esito = await execute(
        () => updateEmittentePorta(props.emittenteId, riga.id, { principale: true }),
        { successMessage: t(`${PREFISSO}.esito_principale`) },
      )
      if (esito !== null) cambiata()
    },
  })
}

function rowActions(riga) {
  return [
    {
      key: 'principale',
      label: t(`${PREFISSO}.action_principale`),
      icon: MANAGE_ICONS.PREDEFINITO,
      visible: !isReadonly.value && !formAperto.value && riga.attivo && !riga.principale,
      command: () => rendiPrincipale(riga),
    },
    ...azioniAttivo({ ...riga, codice: riga.url }).map(
      (a) => ({ ...a, visible: a.visible && !formAperto.value }),
    ),
  ]
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    :proteggi-corpo="false"
    :title="titolo()"
    :icon="MANAGE_ICONS.ACCESSI_WEB"
    :width="DRAWER_WIDTH.STANDARD"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    :footer="footer"
    @update:visible="(v) => emit('update:visible', v)"
    @cancel="emit('close')"
  >
    <div class="app-drawer-content">
      <Message severity="info" :closable="false">{{ t(`${PREFISSO}.help`) }}</Message>

      <ListaConFormInline
        ref="listaRef"
        codice="anagrafiche.emittenti_fiscali_porte"
        :store="store"
        :parent-id="padre"
        con-emittente
        :emittente-fiscale-id="padre"
        :is-modificabile="!isReadonly"
        :new-tooltip-key="`${PREFISSO}.new`"
        :new-label-key="`${PREFISSO}.form_title_create`"
        :edit-label-key="`${PREFISSO}.form_title_edit`"
        :row-actions="rowActions"
        @form-aperto="onFormAperto"
      >
        <template #cell-url="{ data }">
          <span class="app-mono">{{ data.url }}</span>
        </template>
        <template #cell-indirizzo="{ data }">
          <span class="app-mono">{{ data.indirizzo }}</span>
        </template>
        <template #cell-attivo="{ data }">
          <AttivoTag :active="data.attivo" />
        </template>

        <template #form="{ riga, onSaved, onCancel, registra }">
          <EmittenteFiscalePortaForm
            :ref="registra"
            :riga="riga"
            :emittente-id="emittenteId"
            @saved="onSaved"
            @cancel="onCancel"
          />
        </template>
      </ListaConFormInline>
    </div>
  </AppDrawer>
</template>
