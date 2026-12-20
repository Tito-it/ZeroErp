<script setup>
// Scopo: stato HOME della sidebar morfica — lista domini con icone.
// Click su un dominio imposta il dominio attivo e naviga alla pagina default.
//
// Preferiti: la lista preferiti NON sta più nella sidebar HOME. È accessibile
// dal kebab "preferenze utente" nella topbar (subito prima del logout, vedi
// AppTopbar.vue) e dal pannello tile in HomeView.
import { useI18n } from 'vue-i18n'
import { useRouter } from 'vue-router'
import { useAuthStore } from '../../stores/auth'
import { useNavigationStore } from '../../stores/navigation'
import { HOME_ITEM } from '../navigation'
import SidebarItem from './SidebarItem.vue'

const { t } = useI18n()
const router = useRouter()
const auth = useAuthStore()
const nav = useNavigationStore()

const emit = defineEmits(['navigate'])

// ⭐ Scegliere un'AREA non chiude il menu a comparsa (rilievo di Tid,
//    2026-12-18): il menu passa alle voci dell'area, e l'operatore sceglie la
//    pagina che cercava. Dietro si apre gia' la pagina predefinita dell'area,
//    come sul desktop. Chiude solo la scelta di una pagina: la Home, qui
//    sotto, o una voce dell'area (`SidebarDomain`).
function handleDomainClick(domain) {
  if (nav.currentDomain === domain.key) return
  nav.setDomain(domain.key)
  const defaultRoute = nav.getDefaultRoute(domain.key)
  if (defaultRoute) {
    router.push(defaultRoute)
  }
  // Se il dominio non ha voci menu, non navigare — la sidebar mostrera' il dominio vuoto
}

function handleHomeClick() {
  nav.clearDomain()
  router.push(HOME_ITEM.to)
  emit('navigate')
}
</script>

<template>
  <div class="sidebar-home">
    <!-- Link diretto alla Home -->
    <SidebarItem
      :icon="HOME_ITEM.icon"
      :label="t('nav.home')"
      class="sidebar-item-testa"
      @click="handleHomeClick"
    />

    <div class="sidebar-divider"></div>

    <!-- Lista domini -->
    <SidebarItem
      v-for="domain in auth.visibleDomains"
      :key="domain.key"
      :icon="domain.icon"
      :label="t(`nav.${domain.key}`)"
      :active="nav.currentDomain === domain.key"
      @click="handleDomainClick(domain)"
    />
  </div>
</template>

<style scoped>
.sidebar-home {
  display: flex;
  flex-direction: column;
  gap: var(--app-sidebar-item-gap);
}
</style>
