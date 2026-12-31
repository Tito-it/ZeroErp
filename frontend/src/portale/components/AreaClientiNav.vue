<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: le voci dell'area clienti, nelle due forme della stessa barra
//        (brief-fe-negozio-interfaccia §2.2): `basso` = la barra che galleggia
//        in fondo allo schermo, icona sopra e nome sotto; `alto` = le voci in
//        riga dentro la barra in alto, da `BREAKPOINTS.TABLET` in su.
import { useI18n } from 'vue-i18n'
import { useRoute } from 'vue-router'

defineProps({
  // Da `vociDellArea`: `[{ key, icon, rotta }]`.
  voci: { type: Array, required: true },
  // key della voce → il numero da mostrarle accanto (le righe del carrello).
  numeri: { type: Object, default: () => ({}) },
  forma: { type: String, required: true, validator: (v) => ['alto', 'basso'].includes(v) },
})

const { t } = useI18n()
const route = useRoute()

// ⭐ Attiva per `menuKey`, non per indirizzo: una pagina interna (la scheda di un
//    articolo) tiene accesa la voce da cui si arriva.
const attiva = (voce) => voce.key === route.meta.menuKey
</script>

<template>
  <nav
    class="area-nav"
    :class="[`area-nav--${forma}`, { 'app-clienti-vetro': forma === 'basso' }]"
    :aria-label="t('portale.area.navigazione')"
  >
    <RouterLink
      v-for="voce in voci"
      :key="voce.key"
      :to="{ name: voce.rotta }"
      class="area-nav__voce"
      :class="{ 'area-nav__voce--attiva': attiva(voce) }"
      :aria-current="attiva(voce) ? 'page' : undefined"
    >
      <i v-if="forma === 'basso'" :class="voce.icon" class="area-nav__icona" aria-hidden="true" />
      <span>{{ t(`nav_menu.portale.${voce.key}`) }}</span>
      <span v-if="numeri[voce.key]" class="area-nav__numero">{{ numeri[voce.key] }}</span>
    </RouterLink>
  </nav>
</template>

<style scoped>
.area-nav {
  display: flex;
}

.area-nav__voce {
  position: relative;
  display: flex;
  align-items: center;
  justify-content: center;
  min-width: 0;
  color: var(--app-clienti-text);
}

.area-nav__voce:focus-visible {
  outline: 2px solid var(--app-clienti-accent);
  outline-offset: 2px;
}

.area-nav--basso {
  height: 68px;
  padding: 0 0.5rem;
  align-items: center;
  border-radius: var(--app-clienti-radius-cromatura);
}

.area-nav--basso .area-nav__voce {
  flex: 1 1 0;
  height: 52px;
  flex-direction: column;
  gap: 0.25rem;
  border-radius: 26px;
  font-size: 0.7rem;
  font-weight: 500;
}

.area-nav--basso .area-nav__voce--attiva {
  font-weight: 700;
}

/* La voce attiva e' una lente dentro la barra, nelle due forme. */
.area-nav .area-nav__voce--attiva,
.area-nav .area-nav__voce--attiva:hover {
  color: var(--app-clienti-lente-text);
  background: var(--app-clienti-lente-bg);
  box-shadow: var(--app-clienti-lente-ombra);
}

.area-nav__numero {
  min-width: 18px;
  height: 18px;
  padding: 0 5px;
  box-sizing: border-box;
  font-size: 0.7rem;
  font-weight: 700;
  line-height: 18px;
  text-align: center;
  color: var(--app-clienti-accent-contrast);
  background: var(--app-clienti-accent);
  border-radius: 9px;
}

.area-nav--basso .area-nav__numero {
  position: absolute;
  top: 2px;
  left: calc(50% + 6px);
}

.area-nav--alto .area-nav__numero {
  margin-left: 0.375rem;
}

.area-nav__icona {
  font-size: 1.25rem;
}

.area-nav--alto {
  gap: 0.25rem;
}

.area-nav--alto .area-nav__voce {
  height: var(--app-clienti-tocco);
  padding: 0 1rem;
  border-radius: calc(var(--app-clienti-tocco) / 2);
  font-weight: 500;
}

.area-nav--alto .area-nav__voce:hover {
  background: var(--app-clienti-voce-attiva-bg);
}

.area-nav--alto .area-nav__voce--attiva {
  font-weight: 600;
}
</style>
