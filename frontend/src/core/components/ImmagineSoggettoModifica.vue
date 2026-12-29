<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
  Scopo: L'immagine di un soggetto coi gesti per caricarla, cambiarla e
         toglierla. Si salva subito, da sola: non passa dal «Salva» di un form.
  Note: ⭐ Una sede per la scheda dell'utente (la propria foto) e quella del
        soggetto. Dopo un cambio rilegge il profilo e avvisa le schede: la
        barra in alto si aggiorna senza ricaricare la pagina. Lo fa da se', e
        non solo con l'evento, perche' la scheda dell'utente puo' essersi
        chiusa mentre si confermava.
        ⛔ Chi puo' lo decide il DB: `disabled` col `motivo` viene dalla check
        (`can_modifica_immagine`), e un rifiuto arriva comunque al salvataggio.
-->
<script setup>
import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import Button from 'primevue/button'
import ImmagineSoggetto from './ImmagineSoggetto.vue'
import { caricaImmagine, togliImmagine } from '../api/immagini'
import { useApiHandler } from '../composables/useApiHandler'
import { useConfirmAction } from '../composables/useConfirmAction'
import { useTabEvents } from '../composables/useTabEvents'
import { useAuthStore } from '../../stores/auth'
import { MANAGE_ICONS, TAB_ENTITIES } from '../constants'

// I formati di `config.soggetti_immagini_formati`, solo per il selettore di
// file: aiutano a scegliere (e un iPhone converte da se' le sue foto HEIC). Chi
// accetta o rifiuta e' il backend, dai byte.
const FORMATI = 'image/png,image/jpeg,image/webp'

const props = defineProps({
  fonte: { type: String, required: true },
  id: { type: [String, Number], default: null },
  impronta: { type: String, default: null },
  // Il soggetto, per avvisare le altre schede (con `fonte` PROPRIA non e' `id`).
  soggettoId: { type: String, default: null },
  intera: { type: Boolean, default: false },
  disabled: { type: Boolean, default: false },
  motivo: { type: String, default: '' },
})
// `cambiata` → l'impronta nuova, null se tolta.
const emit = defineEmits(['cambiata'])

const { t } = useI18n()
const auth = useAuthStore()
const { execute, loading } = useApiHandler()
const { confirmAction } = useConfirmAction()
const { emitDataChanged } = useTabEvents()
const fileInput = ref(null)

const etichettaCarica = computed(() =>
  props.impronta ? t('core.immagine.cambia') : t('core.immagine.carica'))

async function applica(chiamata, successMessage) {
  const esito = await execute(chiamata, { successMessage })
  if (esito === null) return
  emit('cambiata', esito.immagine_sha256 ?? null)
  emitDataChanged(TAB_ENTITIES.SOGGETTO, props.soggettoId ?? undefined)
  await auth.rileggiProfilo()
}

function onFileScelto(event) {
  const file = event.target.files?.[0]
  // Svuotato subito: lo stesso file si deve poter scegliere due volte.
  event.target.value = ''
  if (!file) return
  applica(() => caricaImmagine(props.fonte, props.id, file), t('core.immagine.salvata'))
}

function chiediTogli() {
  confirmAction({
    header: t('core.immagine.togli'),
    message: t('core.immagine.togli_conferma'),
    acceptLabel: t('core.immagine.togli'),
    danger: true,
    onAccept: () => applica(() => togliImmagine(props.fonte, props.id), t('core.immagine.tolta')),
  })
}
</script>

<template>
  <div class="immagine-modifica">
    <div class="immagine-modifica-riquadro" :class="{ 'immagine-modifica-riquadro--logo': intera }">
      <ImmagineSoggetto :fonte="fonte" :id="id" :impronta="impronta" :intera="intera">
        <slot />
      </ImmagineSoggetto>
    </div>
    <div>
      <div class="immagine-modifica-gesti">
        <Button
          :label="etichettaCarica"
          :icon="MANAGE_ICONS.CARICA_FILE"
          text
          size="small"
          :disabled="disabled"
          :loading="loading"
          @click="fileInput?.click()"
        />
        <Button
          v-if="impronta"
          :label="t('core.immagine.togli')"
          :icon="MANAGE_ICONS.TOGLI"
          text
          size="small"
          severity="danger"
          :disabled="disabled || loading"
          @click="chiediTogli"
        />
      </div>
      <small v-if="disabled && motivo" class="app-field-hint">{{ motivo }}</small>
    </div>
    <input
      ref="fileInput"
      type="file"
      :accept="FORMATI"
      :aria-label="etichettaCarica"
      style="display: none"
      @change="onFileScelto"
    />
  </div>
</template>

<style scoped>
.immagine-modifica {
  display: flex;
  align-items: center;
  gap: 0.75rem;
}

.immagine-modifica-riquadro {
  flex: none;
  display: flex;
  align-items: center;
  justify-content: center;
  width: 3.5rem;
  height: 3.5rem;
  overflow: hidden;
  color: var(--app-text-muted);
  border: 1px solid var(--app-border-color);
  border-radius: 50%;
}

/* Un logo e' spesso orizzontale, e spesso nero su trasparente: riquadro largo
   e fondo bianco, come nella barra in alto. */
.immagine-modifica-riquadro--logo {
  width: 7rem;
  padding: 0.25rem;
  background: var(--app-marchio-bg);
  border-radius: var(--app-border-radius);
}

.immagine-modifica-gesti {
  display: flex;
  flex-wrap: wrap;
}
</style>
