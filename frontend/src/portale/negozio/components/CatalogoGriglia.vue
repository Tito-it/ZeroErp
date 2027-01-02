<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: ricerca, categorie e articoli di una fornitura.
// Note: ⭐ Ricerca e categoria stanno nell'indirizzo (`?q=&categoria=`): dalla
//       scheda di un articolo si torna dov'era. Gli articoli si aggiungono in
//       fondo («Mostra altri»), a pagine: il prezzo si calcola sulle sole righe
//       chieste, e per prezzo non si ordina. Al ritorno dalla scheda si
//       ritrovano anche le righe e l'altezza (`useMostraAltre`).
import { computed, onMounted, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRoute, useRouter } from 'vue-router'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { useDebouncedAction } from '../../../core/composables/useDebouncedAction'
import { MANAGE_ICONS, STATUS_ICONS } from '../../../core/constants'
import { listArticoli, listCategorie } from '../api'
import { useNegozioStore } from '../store'
import { useMostraAltre } from '../../useMostraAltre'
import ArticoloCard from './ArticoloCard.vue'
import StatoVuoto from './StatoVuoto.vue'

const ARTICOLI_PER_VOLTA = 12

const { t } = useI18n()
const route = useRoute()
const router = useRouter()
const negozio = useNegozioStore()
const perCategorie = useApiHandler()

const categorie = ref([])

const ricerca = computed(() => String(route.query.q ?? ''))
const categoriaId = computed(() => Number(route.query.categoria) || null)
const categoria = computed(() => categorie.value.find((c) => c.categoria_id === categoriaId.value) ?? null)
const digitato = ref(ricerca.value)

function filtra(cambio) {
  const query = { q: ricerca.value, categoria: categoriaId.value, ...cambio }
  router.replace({ query: Object.fromEntries(Object.entries(query).filter(([, v]) => v)) })
}
const cerca = useDebouncedAction(() => filtra({ q: digitato.value.trim() }), { detailed: true })

function azzera() {
  cerca.cancel()
  digitato.value = ''
  filtra({ q: '', categoria: null })
}

// ⭐ I filtri sono quelli dell'indirizzo: al ritorno li ha gia' rimessi il router.
const { righe: articoli, totale, fallito, loading, carica, ricarica, avvia } = useMostraAltre({
  chiave: 'catalogo',
  perVolta: ARTICOLI_PER_VOLTA,
  leggi: (params) => listArticoli(negozio.clienteId, params),
  filtri: () => ({ search: ricerca.value || undefined, categoria_id: categoriaId.value ?? undefined }),
})

onMounted(async () => {
  categorie.value = (await perCategorie.execute(() => listCategorie(negozio.clienteId)))?.results ?? []
})
watch([ricerca, categoriaId], () => {
  if (ricerca.value !== digitato.value.trim()) digitato.value = ricerca.value
  ricarica()
})
avvia()
</script>

<template>
  <section class="negozio-pagina">
    <header class="negozio-testata">
      <h1>{{ t('nav_menu.portale.catalogo') }}</h1>
      <p>{{ t(negozio.ivaInclusa ? 'portale.negozio.catalogo.prezzi_con_iva' : 'portale.negozio.catalogo.prezzi_senza_iva') }}</p>
    </header>

    <label class="catalogo-ricerca">
      <i :class="MANAGE_ICONS.RICERCA" aria-hidden="true" />
      <input
        v-model="digitato"
        type="search"
        :aria-label="t('portale.negozio.catalogo.cerca')"
        :placeholder="t('portale.negozio.catalogo.cerca_segnaposto')"
        @input="cerca.run()"
        @keyup.enter="cerca.flush()"
      >
    </label>

    <div class="catalogo-corpo">
      <nav v-if="categorie.length" class="catalogo-categorie negozio-scelte" :aria-label="t('portale.negozio.catalogo.categorie')">
        <button type="button" :aria-pressed="!categoriaId" @click="filtra({ categoria: null })">
          {{ t('portale.negozio.catalogo.tutti') }}
        </button>
        <button
          v-for="c in categorie"
          :key="c.categoria_id"
          type="button"
          :aria-pressed="c.categoria_id === categoriaId"
          @click="filtra({ categoria: c.categoria_id })"
        >
          {{ c.descrizione }}
        </button>
      </nav>

      <div class="catalogo-articoli">
        <StatoVuoto v-if="fallito && !articoli.length" :icona="STATUS_ICONS.ERRORE" :titolo="t('portale.negozio.errore_titolo')">
          <button type="button" class="negozio-btn" @click="ricarica">{{ t('portale.negozio.riprova') }}</button>
        </StatoVuoto>
        <div v-else-if="totale === null" class="app-loading"><i :class="STATUS_ICONS.CARICAMENTO" /></div>
        <StatoVuoto
          v-else-if="!articoli.length"
          :icona="MANAGE_ICONS.RICERCA"
          :titolo="t('portale.negozio.catalogo.nessuno')"
          :testo="ricerca
            ? t(categoria ? 'portale.negozio.catalogo.nessuno_in_categoria' : 'portale.negozio.catalogo.nessuno_per', { ricerca, categoria: categoria?.descrizione })
            : t('portale.negozio.catalogo.vuoto')"
        >
          <button v-if="ricerca && categoriaId" type="button" class="negozio-btn" @click="filtra({ categoria: null })">
            {{ t('portale.negozio.catalogo.tutte_le_categorie') }}
          </button>
          <button v-if="ricerca || categoriaId" type="button" class="negozio-btn" @click="azzera">
            {{ t('portale.negozio.catalogo.azzera') }}
          </button>
        </StatoVuoto>
        <template v-else>
          <ul class="negozio-elenco catalogo-griglia" :aria-busy="loading">
            <ArticoloCard v-for="a in articoli" :key="a.articolo_id" :articolo="a" />
          </ul>
          <button
            v-if="articoli.length < totale"
            type="button"
            class="negozio-btn catalogo-altri"
            :disabled="loading"
            @click="carica()"
          >
            {{ t('portale.negozio.catalogo.mostra_altri', { n: articoli.length, totale }) }}
          </button>
        </template>
      </div>
    </div>
  </section>
</template>

<style scoped>
.catalogo-ricerca {
  height: 48px;
  padding: 0 0.875rem;
  display: flex;
  align-items: center;
  gap: 0.625rem;
  color: var(--app-clienti-text-muted);
  background: var(--app-clienti-surface);
  border: 1px solid var(--app-clienti-border);
  border-radius: 14px;
}

.catalogo-ricerca:focus-within {
  border-color: var(--app-clienti-accent);
}

.catalogo-ricerca input {
  flex: 1;
  min-width: 0;
  height: 100%;
  font: inherit;
  color: var(--app-clienti-text);
  background: none;
  border: 0;
  outline: 0;
}

.catalogo-corpo {
  display: flex;
  flex-direction: column;
  gap: 0.875rem;
}

.catalogo-articoli {
  flex: 1;
  min-width: 0;
  display: flex;
  flex-direction: column;
  gap: 1rem;
}

.catalogo-griglia {
  display: grid;
  grid-template-columns: repeat(auto-fill, minmax(min(10rem, 100%), 1fr));
  gap: 0.75rem;
}

.catalogo-altri {
  align-self: center;
}

@media (min-width: 1024px) {
  .catalogo-corpo {
    flex-direction: row;
    align-items: flex-start;
    gap: 1.25rem;
  }

  .catalogo-categorie {
    flex: 0 0 14rem;
    flex-direction: column;
  }

  .catalogo-categorie button {
    text-align: left;
  }

  .catalogo-griglia {
    grid-template-columns: repeat(auto-fill, minmax(13rem, 1fr));
    gap: 1rem;
  }
}
</style>
