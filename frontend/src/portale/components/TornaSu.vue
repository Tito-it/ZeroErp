<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: «Torna su»: il pulsante che riporta in cima alla pagina, dove stanno
//        filtri e totali, dopo che un elenco si e' allungato («Mostra altre»).
//        Sta nel layout dell'area clienti, una volta per tutte le pagine (Tid,
//        2027-01-02): non e' un «Mostra meno», le righe restano dove sono.
// Note: ⭐ Compare quando la cima e' uscita dallo schermo di oltre una
//       schermata: prima si torna su con un gesto, e il pulsante coprirebbe
//       il contenuto per niente.
//       ⭐ A scorrere e' la pagina (`AreaClientiLayout`), quindi si ascolta e
//       si muove la finestra.
//       ⚠️ `sopraBarra`: con una barra in basso (la navigazione del telefono, la
//       barra d'azione di una pagina) sta sopra di lei.
import { onBeforeUnmount, onMounted, ref } from 'vue'
import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS } from '../../core/constants'

defineProps({ sopraBarra: { type: Boolean, default: false } })

const { t } = useI18n()
const visibile = ref(false)

function aggiorna() {
  visibile.value = globalThis.scrollY > globalThis.innerHeight
}

// Chi ha chiesto meno movimento al sistema arriva in cima senza scorrimento.
function tornaSu() {
  const fermo = globalThis.matchMedia?.('(prefers-reduced-motion: reduce)').matches
  globalThis.scrollTo?.({ top: 0, behavior: fermo ? 'auto' : 'smooth' })
}

onMounted(() => {
  globalThis.addEventListener('scroll', aggiorna, { passive: true })
  aggiorna()
})
onBeforeUnmount(() => globalThis.removeEventListener('scroll', aggiorna))
</script>

<template>
  <button
    v-if="visibile"
    type="button"
    class="torna-su app-clienti-vetro"
    :class="{ 'torna-su--sopra-barra': sopraBarra }"
    :aria-label="t('portale.area.torna_su')"
    @click="tornaSu"
  >
    <i :class="MANAGE_ICONS.TORNA_SU" aria-hidden="true" />
  </button>
</template>

<style scoped>
.torna-su {
  position: fixed;
  z-index: 10;
  right: 14px;
  bottom: 14px;
  width: var(--app-clienti-tocco);
  height: var(--app-clienti-tocco);
  padding: 0;
  display: flex;
  align-items: center;
  justify-content: center;
  color: var(--app-clienti-text);
  border-radius: 50%;
  cursor: pointer;
}

.torna-su:focus-visible {
  outline: 2px solid var(--app-clienti-accent);
  outline-offset: 2px;
}

@media (min-width: 1024px) {
  .torna-su {
    right: 20px;
    bottom: 20px;
  }
}

/* Sopra la barra in basso, a ogni larghezza: 14px di distacco, i suoi 72px al
   piu', e un respiro. Dopo la regola dello schermo largo, che non la copre. */
.torna-su.torna-su--sopra-barra {
  bottom: 96px;
}
</style>
