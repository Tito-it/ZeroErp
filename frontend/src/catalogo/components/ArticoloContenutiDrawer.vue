<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: Sub-drawer delle immagini e dei testi di un articolo, cio' che il
//        negozio dell'area clienti mostra nella scheda (brief-negozio-area-
//        clienti §13.4 richiesta 6). Si apre dalla lista e dalla scheda.
// ⭐ Le immagini si salvano da sole, un gesto alla volta; un testo ha il suo
//    form. Ogni risposta e' l'elenco riletto: l'ordine e la principale li
//    decide il DB, e qui non si ricostruiscono.
import { computed, nextTick, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import Tag from 'primevue/tag'
import Textarea from 'primevue/textarea'
import ToggleSwitch from 'primevue/toggleswitch'
import AppDrawer from '../../core/components/AppDrawer.vue'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useDrawerFormPreserve } from '../../core/composables/useDrawerFormPreserve'
import { useInjectReadonly } from '../../core/composables/useReadonlyMode'
import { DRAWER_WIDTH, FORMATI_FILE_IMMAGINE, MANAGE_ICONS } from '../../core/constants'
import {
  caricaArticoloImmagine,
  createArticoloTesto,
  deleteArticoloTesto,
  listArticoloImmagini,
  listArticoloTesti,
  ordinaArticoloImmagini,
  togliArticoloImmagine,
  updateArticoloTesto,
} from '../api/catalogo'
import ArticoloImmagineMiniatura from './ArticoloImmagineMiniatura.vue'

// La misura della colonna: il backend la ripete e rifiuta.
const TESTO_MAX = 2000

const props = defineProps({
  visible: { type: Boolean, default: false },
  articoloId: { type: [String, null], default: null },
})
const emit = defineEmits(['update:visible', 'saved'])

const { t } = useI18n()
const isReadonly = useInjectReadonly()
const { execute, loading, campiErrati } = useApiHandler()
const { confirmAction } = useConfirmAction()

const immagini = ref([])
const testi = ref([])
// Quali elenchi sono arrivati: di uno non letto non si dice «nessuno».
const letti = ref({ immagini: false, testi: false })
const elenchi = { immagini, testi }
const fileInput = ref(null)
const formRef = ref(null)
// Il testo aperto: `{ id, descrizione, attivo }`, `id` null se nuovo.
const form = ref(null)
const { fissa, reset, modificato, chiudiConConferma } = useDrawerFormPreserve(
  form, { visibile: () => props.visible },
)
const testoVuoto = computed(() => !form.value?.descrizione?.trim())

// Il padre di adesso: null a drawer chiuso.
const padre = computed(() => (props.visible ? props.articoloId : null))

function chiudiForm() {
  form.value = null
  reset()
}

watch(padre, async (id) => {
  immagini.value = []
  testi.value = []
  letti.value = { immagini: false, testi: false }
  chiudiForm()
  if (!id) return
  await Promise.all([
    chiama(() => listArticoloImmagini(id), 'immagini'),
    chiama(() => listArticoloTesti(id), 'testi'),
  ])
}, { immediate: true })

// Scopo: una chiamata che rende un elenco (`immagini` o `testi`). Rende true se e'
//        andata. ⚠️ Una risposta arrivata dopo un cambio d'articolo si butta.
async function chiama(chiamata, elenco, successMessage) {
  const id = padre.value
  const esito = await execute(chiamata, { successMessage })
  if (esito === null || padre.value !== id) return false
  elenchi[elenco].value = esito.results
  letti.value[elenco] = true
  return true
}

async function scrivi(chiamata, elenco, successMessage) {
  const fatto = await chiama(chiamata, elenco, successMessage)
  if (fatto) emit('saved')
  return fatto
}

// ─── Immagini ───────────────────────────────────────────────────────────────

function onFileScelto(event) {
  const file = event.target.files?.[0]
  // Svuotato subito: lo stesso file si deve poter scegliere due volte.
  event.target.value = ''
  if (!file) return
  scrivi(() => caricaArticoloImmagine(padre.value, file), 'immagini', t('catalogo.contenuti.caricata'))
}

function ordina(ids, principaleId) {
  scrivi(
    () => ordinaArticoloImmagini(padre.value, { immagine_ids: ids, principale_id: principaleId }),
    'immagini', t('catalogo.contenuti.ordine_salvato'),
  )
}

const idImmagini = () => immagini.value.map((i) => i.id)
const idPrincipale = () => immagini.value.find((i) => i.principale)?.id ?? null

// La principale resta quella: spostare e scegliere sono due gesti.
function sposta(indice, passo) {
  const ids = idImmagini()
  const [id] = ids.splice(indice, 1)
  ids.splice(indice + passo, 0, id)
  ordina(ids, idPrincipale())
}

function chiediTogli(immagine) {
  confirmAction({
    header: t('catalogo.contenuti.togli'),
    message: t('catalogo.contenuti.togli_conferma', { nome: immagine.file_name }),
    acceptLabel: t('catalogo.contenuti.togli'),
    danger: true,
    onAccept: () => scrivi(
      () => togliArticoloImmagine(padre.value, immagine.id), 'immagini', t('catalogo.contenuti.tolta'),
    ),
  })
}

// ─── Testi ──────────────────────────────────────────────────────────────────

function apriTesto(testo = null) {
  chiudiConConferma(() => {
    form.value = {
      id: testo?.id ?? null,
      descrizione: testo?.descrizione ?? '',
      attivo: testo?.attivo ?? true,
    }
    fissa()
    // Il form sta sotto l'elenco: si porta a video, col fuoco sul testo.
    nextTick(() => {
      formRef.value?.scrollIntoView?.({ block: 'nearest' })
      formRef.value?.querySelector('textarea')?.focus({ preventScroll: true })
    })
  })
}

async function salvaTesto() {
  const { id, descrizione, attivo } = form.value
  const corpo = { descrizione, attivo }
  const fatto = await scrivi(
    () => (id === null
      ? createArticoloTesto(padre.value, corpo)
      : updateArticoloTesto(padre.value, id, corpo)),
    'testi', t('catalogo.contenuti.testo_salvato'),
  )
  if (fatto) chiudiForm()
}

function chiediElimina(testo) {
  confirmAction({
    header: t('catalogo.contenuti.elimina_testo'),
    message: t('catalogo.contenuti.elimina_testo_conferma'),
    acceptLabel: t('common.delete'),
    danger: true,
    onAccept: async () => {
      const fatto = await scrivi(
        () => deleteArticoloTesto(padre.value, testo.id), 'testi', t('catalogo.contenuti.testo_eliminato'),
      )
      if (fatto && form.value?.id === testo.id) chiudiForm()
    },
  })
}
</script>

<template>
  <AppDrawer
    :visible="visible"
    :proteggi-corpo="false"
    :title="t('catalogo.contenuti.titolo')"
    :icon="MANAGE_ICONS.IMMAGINI_E_TESTI"
    :action="t('common.edit')"
    :width="DRAWER_WIDTH.COMPLEX"
    :modificato="modificato"
    :conferma-uscita="chiudiConConferma"
    footer="chiudi"
    @update:visible="(v) => emit('update:visible', v)"
  >
    <p class="app-field-hint">{{ t('catalogo.contenuti.spiegazione') }}</p>

    <div class="app-drawer-section"><h4>{{ t('catalogo.contenuti.immagini') }}</h4></div>
    <p v-if="letti.immagini && !immagini.length" class="app-riepilogo-empty">
      {{ t('catalogo.contenuti.nessuna_immagine') }}
    </p>
    <ul v-if="immagini.length" class="contenuti-immagini">
      <li v-for="(immagine, i) in immagini" :key="immagine.id" class="contenuti-immagine">
        <div class="contenuti-immagine-riquadro">
          <ArticoloImmagineMiniatura
            :articolo-id="articoloId"
            :immagine-id="immagine.id"
            :impronta="immagine.sha256"
            :alt="t('catalogo.contenuti.alt', { n: i + 1 })"
          />
        </div>
        <div class="contenuti-immagine-riga">
          <Tag v-if="immagine.principale" :value="t('catalogo.contenuti.principale')" severity="info" />
          <span class="contenuti-immagine-nome" :title="immagine.file_name">{{ immagine.file_name }}</span>
        </div>
        <div class="contenuti-gesti">
          <template v-if="!isReadonly">
            <Button
              v-if="!immagine.principale"
              v-tooltip.top="t('catalogo.contenuti.rendi_principale')"
              :aria-label="t('catalogo.contenuti.rendi_principale')"
              :icon="MANAGE_ICONS.PREDEFINITO" text size="small" :disabled="loading"
              @click="ordina(idImmagini(), immagine.id)"
            />
            <Button
              v-tooltip.top="t('catalogo.contenuti.sposta_prima')"
              :aria-label="t('catalogo.contenuti.sposta_prima')"
              :icon="MANAGE_ICONS.SPOSTA_SU" text size="small" :disabled="loading || i === 0"
              @click="sposta(i, -1)"
            />
            <Button
              v-tooltip.top="t('catalogo.contenuti.sposta_dopo')"
              :aria-label="t('catalogo.contenuti.sposta_dopo')"
              :icon="MANAGE_ICONS.SPOSTA_GIU" text size="small"
              :disabled="loading || i === immagini.length - 1"
              @click="sposta(i, 1)"
            />
            <Button
              v-tooltip.top="t('catalogo.contenuti.togli')"
              :aria-label="t('catalogo.contenuti.togli')"
              :icon="MANAGE_ICONS.TOGLI" text size="small" severity="danger" :disabled="loading"
              @click="chiediTogli(immagine)"
            />
          </template>
        </div>
      </li>
    </ul>
    <div v-if="!isReadonly">
      <Button
        :label="t('catalogo.contenuti.carica')" :icon="MANAGE_ICONS.CARICA_FILE"
        text size="small" class="app-action-btn" :loading="loading"
        @click="fileInput?.click()"
      />
      <input
        ref="fileInput"
        type="file"
        :accept="FORMATI_FILE_IMMAGINE"
        :aria-label="t('catalogo.contenuti.carica')"
        style="display: none"
        @change="onFileScelto"
      />
    </div>

    <div class="app-drawer-section"><h4>{{ t('catalogo.contenuti.testi') }}</h4></div>
    <p v-if="letti.testi && !testi.length && !form" class="app-riepilogo-empty">
      {{ t('catalogo.contenuti.nessun_testo') }}
    </p>
    <ul v-if="testi.length" class="contenuti-testi">
      <li v-for="testo in testi" :key="testo.id" class="contenuti-testo">
        <p class="contenuti-testo-corpo">{{ testo.descrizione }}</p>
        <div class="contenuti-gesti">
          <Tag v-if="!testo.attivo" :value="t('catalogo.contenuti.non_visibile')" severity="secondary" />
          <template v-if="!isReadonly">
            <Button
              v-tooltip.top="t('common.edit')" :aria-label="t('common.edit')"
              :icon="MANAGE_ICONS.EDIT" text size="small" :disabled="loading"
              @click="apriTesto(testo)"
            />
            <Button
              v-tooltip.top="t('catalogo.contenuti.elimina_testo')"
              :aria-label="t('catalogo.contenuti.elimina_testo')"
              :icon="MANAGE_ICONS.DELETE" text size="small" severity="danger" :disabled="loading"
              @click="chiediElimina(testo)"
            />
          </template>
        </div>
      </li>
    </ul>
    <template v-if="!isReadonly">
      <form v-if="form" ref="formRef" class="contenuti-form" @submit.prevent="salvaTesto">
        <label for="contenuti-testo">{{ t('catalogo.contenuti.testo') }}</label>
        <Textarea
          id="contenuti-testo" v-model="form.descrizione" rows="5" auto-resize fluid
          :maxlength="TESTO_MAX" :invalid="campiErrati.includes('descrizione')"
        />
        <div class="contenuti-gesti">
          <ToggleSwitch v-model="form.attivo" input-id="contenuti-attivo" />
          <label for="contenuti-attivo">{{ t('catalogo.contenuti.visibile') }}</label>
        </div>
        <div class="contenuti-gesti">
          <Button
            type="submit" size="small" :label="t('common.save')" :icon="MANAGE_ICONS.CONFIRM"
            :loading="loading" :disabled="testoVuoto"
          />
          <Button
            size="small" text :label="t('common.cancel')" :icon="MANAGE_ICONS.CANCEL"
            :disabled="loading" @click="chiudiConConferma(chiudiForm)"
          />
        </div>
      </form>
      <div v-else>
        <Button
          :label="t('catalogo.contenuti.aggiungi_testo')" :icon="MANAGE_ICONS.ADD"
          text size="small" class="app-action-btn" @click="apriTesto()"
        />
      </div>
    </template>
  </AppDrawer>
</template>

<style scoped>
.contenuti-immagini,
.contenuti-testi {
  display: grid;
  gap: 0.75rem;
  padding: 0;
  margin: 0 0 0.5rem;
  list-style: none;
}

.contenuti-immagini {
  grid-template-columns: repeat(auto-fill, minmax(11rem, 1fr));
}

.contenuti-immagine,
.contenuti-testo {
  min-width: 0;
  padding: 0.5rem;
  border: 1px solid var(--app-border-color);
  border-radius: var(--app-border-radius);
}

.contenuti-immagine-riquadro {
  display: grid;
  /* Riga e colonna non crescono col contenuto: un'immagine grande si riduce. */
  grid-template: minmax(0, 1fr) / minmax(0, 1fr);
  place-items: center;
  height: 9rem;
  color: var(--app-text-muted);
}

.contenuti-immagine-riga {
  display: flex;
  gap: 0.5rem;
  align-items: center;
  min-height: 2rem;
}

.contenuti-immagine-nome {
  overflow: hidden;
  font-size: 0.8rem;
  color: var(--app-text-muted);
  text-overflow: ellipsis;
  white-space: nowrap;
}

.contenuti-gesti {
  display: flex;
  flex-wrap: wrap;
  gap: 0.25rem;
  align-items: center;
}

.contenuti-testo-corpo {
  margin: 0;
  overflow-wrap: anywhere;
  white-space: pre-line;
}

.contenuti-form {
  display: grid;
  gap: 0.5rem;
}
</style>
