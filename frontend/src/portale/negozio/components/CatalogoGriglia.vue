<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: ricerca, categorie e articoli di una fornitura.
// Note: ⭐ Ricerca e categoria stanno nell'indirizzo (`?q=&categoria=`): dalla
//       scheda di un articolo si torna dov'era. Gli articoli si aggiungono in
//       fondo («Mostra altri»), a pagine: il prezzo si calcola sulle sole righe
//       chieste, e per prezzo non si ordina.
import { computed, onMounted, ref, watch } from 'vue'
import { useI18n } from 'vue-i18n'
import { useRoute, useRouter } from 'vue-router'
import { useApiHandler } from '../../../core/composables/useApiHandler'
import { useDebouncedAction } from '../../../core/composables/useDebouncedAction'
import { useFetchVersion } from '../../../core/composables/useFetchVersion'
import { MANAGE_ICONS, STATUS_ICONS } from '../../../core/constants'
import { listArticoli, listCategorie } from '../api'
import { useNegozioStore } from '../store'
import ArticoloCard from './ArticoloCard.vue'
import StatoVuoto from './StatoVuoto.vue'

const ARTICOLI_PER_VOLTA = 24

const { t } = useI18n()
const route = useRoute()
const router = useRouter()
const negozio = useNegozioStore()
const elenco = useApiHandler()
const perCategorie = useApiHandler()
const versione = useFetchVersion()

const articoli = ref([])
const totale = ref(null)
const fallito = ref(false)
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

async function carica({ daCapo }) {
  const tag = versione.tag()
  fallito.value = false
  const dati = await elenco.execute(() => listArticoli(negozio.clienteId, {
    search: ricerca.value || undefined,
    categoria_id: categoriaId.value ?? undefined,
    limit: ARTICOLI_PER_VOLTA,
    offset: daCapo ? 0 : articoli.value.length,
  }))
  if (!versione.isCurrent(tag)) return
  if (dati === null) {
    fallito.value = true
    // Gli articoli del filtro di prima sembrerebbero la risposta a quello nuovo.
    if (daCapo) articoli.value = []
    return
  }
  articoli.value = daCapo ? dati.results : [...articoli.value, ...dati.results]
  totale.value = dati.count
}

onMounted(async () => {
  categorie.value = (await perCategorie.execute(() => listCategorie(negozio.clienteId)))?.results ?? []
})
watch([ricerca, categoriaId], () => {
  if (ricerca.value !== digitato.value.trim()) digitato.value = ricerca.value
  carica({ daCapo: true })
}, { immediate: true })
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
      <nav v-if="categorie.length" class="catalogo-categorie" :aria-label="t('portale.negozio.catalogo.categorie')">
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
          <button type="button" class="negozio-btn" @click="carica({ daCapo: true })">{{ t('portale.negozio.riprova') }}</button>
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
          <ul class="negozio-elenco catalogo-griglia" :aria-busy="elenco.loading.value">
            <ArticoloCard v-for="a in articoli" :key="a.articolo_id" :articolo="a" />
          </ul>
          <button
            v-if="articoli.length < totale"
            type="button"
            class="negozio-btn catalogo-altri"
            :disabled="elenco.loading.value"
            @click="carica({ daCapo: false })"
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

.catalogo-categorie {
  display: flex;
  gap: 0.5rem;
  overflow-x: auto;
  scrollbar-width: none;
}

.catalogo-categorie button {
  flex: none;
  height: var(--app-clienti-tocco);
  padding: 0 1rem;
  font: inherit;
  font-size: 0.875rem;
  color: var(--app-clienti-text);
  background: var(--app-clienti-surface);
  border: 1px solid var(--app-clienti-border);
  border-radius: calc(var(--app-clienti-tocco) / 2);
  cursor: pointer;
}

.catalogo-categorie button[aria-pressed='true'] {
  font-weight: 600;
  color: var(--app-clienti-ink-contrast);
  background: var(--app-clienti-ink);
  border-color: var(--app-clienti-ink);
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
