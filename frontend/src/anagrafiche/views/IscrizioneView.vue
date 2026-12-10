<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: La pagina ANONIMA dell'iscrizione da se' del cliente (`/iscrizione`,
// brief-db-accessi-area-clienti §5.15.16 A, manuale `api_iscrizione`). Legge
// il modulo della porta da cui e' aperta, fornisce ai form la fonte pubblica
// delle letture (BB `fonteLetture`) e monta il form della domanda. Dopo
// l'invio, la frase di sempre: «ti abbiamo scritto».
// ⭐ L'azienda la dice la porta (host e percorso della pagina): nessun campo.
//    Da un indirizzo che non e' una porta il modulo risponde
//    `E_PORTA_NON_TROVATA`, e la pagina lo dice.
// ⛔ La fonte si fornisce QUI, nel setup: `provide` vale solo nel setup, e i
//    form la chiedono nel loro. Il modulo arriva dopo: la fonte lo legge da un
//    getter, e il form si monta a modulo arrivato.
import { ref, computed, onMounted } from 'vue'
import { useI18n } from 'vue-i18n'
import { extractApiError } from '../../core/utils/apiError'
import LinkInformazioni from '../../core/components/LinkInformazioni.vue'
import { fornisciFonteLetture } from '../composables/fonteLetture'
import { fonteIscrizione } from '../composables/fonteIscrizione'
import { getModuloIscrizione } from '../api/iscrizione'
import IscrizioneDomandaForm from '../components/IscrizioneDomandaForm.vue'

const { t } = useI18n()

const modulo = ref(null)
const errore = ref('')
const inviata = ref('')
fornisciFonteLetture(fonteIscrizione(() => modulo.value))

// L'iscrizione è chiusa se l'azienda non tiene aperta nessuna utility (il DB
// direbbe `E_ISCRIZIONE_CHIUSA` alla domanda), oppure se il ruolo cliente oggi
// non ammette nessuna natura (il DB direbbe `E_RUOLO_NATURA_NON_AMMESSA` a ogni
// scelta: decisione di Tid, 2026-12-09). Qui lo si dice prima di far scrivere.
const chiusa = computed(() => modulo.value
  && (!(modulo.value.utilities || []).length || !(modulo.value.nature || []).length))

onMounted(async () => {
  try {
    const res = await getModuloIscrizione()
    modulo.value = res.data.data
  } catch (err) {
    errore.value = extractApiError(err, t('common.error'))
  }
})
</script>

<template>
  <div class="login-page login-page--scorre">
    <img src="@/assets/images/zeroerp-doodle.jpeg" alt="" class="login-bg" />
    <div class="login-card login-card--pagina login-card--modulo">
      <h2>{{ t('iscrizione.titolo') }}</h2>

      <div v-if="errore" class="login-error" role="alert">{{ errore }}</div>
      <p v-else-if="!modulo">{{ t('common.loading') }}</p>
      <div v-else-if="chiusa" class="login-error" role="alert">{{ t('iscrizione.chiusa') }}</div>
      <div v-else-if="inviata" class="login-success">{{ inviata }}</div>
      <IscrizioneDomandaForm v-else :modulo="modulo" @inviata="(messaggio) => (inviata = messaggio)" />

      <router-link to="/login" class="back-link">{{ t('auth.back_to_login') }}</router-link>
    </div>
    <LinkInformazioni />
  </div>
</template>

<!-- CSS in assets/auth-pages.css (condiviso tra tutte le view auth) -->
