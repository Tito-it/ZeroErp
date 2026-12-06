<script setup>
// Scopo: Profilo portale (§8.6.1). Visualizza i dati base dell'utente
// portale corrente e lo stato del suo accesso al portale (sempre ATTIVO:
// l'utente e' atterrato qui dopo il login del portale).
// ⏸️ Dal 2026-12-04 niente riga «Shop» ne' pulsante «Attiva accesso shop»: la
//    veste SHOP_CUSTOMER e' ritirata, il gesto risponde «registrazione chiusa»
//    (brief-db-accessi-area-clienti §5.10.5 punto 7), e che cosa diventa lo
//    shop e' la decisione D2 di Tid.
//
// Nota: il namespace guard del router garantisce che solo vesti
// CLIENTE/FORNITORE_PORTALE raggiungano questa rotta.
//
// Building block riusati:
//   - useAuthStore: `displayName`, `ruoloApplicativo`, `user`
//   - AttivoTag per badge stato

import { computed } from 'vue'
import { useI18n } from 'vue-i18n'
import Card from 'primevue/card'
import AttivoTag from '../../core/components/AttivoTag.vue'
import { useAuthStore } from '../../stores/auth'
import { etichettaRuoloApplicativo } from '../../core/utils/i18nLabel'

const { t, te } = useI18n()
const auth = useAuthStore()

const emailAccount = computed(() => auth.user?.utente?.email || '')
const username = computed(() => auth.user?.utente?.username || '')
const ruoloLabel = computed(() => etichettaRuoloApplicativo(t, te, auth.ruoloApplicativo))

// Le righe "stato accessi" della card Accessi: il portale, ATTIVO per
// costruzione (siamo loggati come portale user).
const accessi = [
  {
    key: 'portale',
    labelKey: 'portale.profile.accesso_portale',
    attivo: true
  }
]
</script>

<template>
  <div class="portale-profile">
    <h1 class="portale-profile__title">{{ t('portale.profile.title') }}</h1>

    <Card class="portale-profile__card">
      <template #title>{{ t('portale.profile.anagrafica_title') }}</template>
      <template #content>
        <dl class="portale-profile__dl">
          <dt>{{ t('portale.profile.nome') }}</dt>
          <dd>{{ auth.displayName || '—' }}</dd>

          <dt>{{ t('portale.profile.username') }}</dt>
          <dd>{{ username || '—' }}</dd>

          <dt>{{ t('portale.profile.email') }}</dt>
          <dd>{{ emailAccount || '—' }}</dd>

          <dt>{{ t('portale.profile.ruolo') }}</dt>
          <dd>{{ ruoloLabel }}</dd>
        </dl>
      </template>
    </Card>

    <Card class="portale-profile__card">
      <template #title>{{ t('portale.profile.accessi_title') }}</template>
      <template #content>
        <div
          v-for="row in accessi"
          :key="row.key"
          class="portale-profile__accesso"
        >
          <span class="portale-profile__accesso-label">
            {{ t(row.labelKey) }}
          </span>
          <AttivoTag
            :active="row.attivo"
            :active-label="t('portale.profile.stato_attivo')"
            :inactive-label="t('portale.profile.stato_non_attivo')"
            inactive-severity="secondary"
          />
        </div>
      </template>
    </Card>
  </div>
</template>

<style scoped>
.portale-profile {
  display: flex;
  flex-direction: column;
  gap: 1rem;
  max-width: 680px;
  margin: 0 auto;
  padding: 1rem;
}

.portale-profile__title {
  font-size: 1.3rem;
  font-weight: 600;
  margin: 0 0 0.25rem;
}

.portale-profile__card {
  width: 100%;
}

.portale-profile__dl {
  display: grid;
  grid-template-columns: max-content 1fr;
  gap: 0.35rem 1rem;
  margin: 0;
}

.portale-profile__dl dt {
  font-weight: 600;
  color: var(--app-text-muted, inherit);
}

.portale-profile__dl dd {
  margin: 0;
}

.portale-profile__accesso {
  display: flex;
  align-items: center;
  gap: 0.75rem;
  padding: 0.25rem 0;
}

.portale-profile__accesso-label {
  min-width: 150px;
  font-weight: 500;
}
</style>
