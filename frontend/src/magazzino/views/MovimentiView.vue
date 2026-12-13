<!--
  SPDX-License-Identifier: AGPL-3.0-or-later
  Copyright (C) 2026 Tid (Michele Carlo Titini)
-->
<script setup>
// Scopo: pagina del REGISTRO dei movimenti di magazzino — host della lista
//        configurabile. Sola lettura: nessun drawer, nessun dialog.
//
// ⚠️ Il permesso e' di AREA (`magazzino`): il dominio non ha un livello
//    oggetto a catalogo, quindi non si dichiara un `modelName` che il backend
//    non presidia.
//
// --- Deep-link dal documento POSTED --------------------------------------
// `?inventario_id=…` (oppure `?rettifica_id=…`, `?trasferimento_id=…`: il
// `filtroMovimenti` di ogni famiglia): apre il registro GIA'
// filtrato sui movimenti nati dalle righe di quel documento.
//
// ⭐ `useIngressoDaQuery` (2026-12-08, D15 di brief-fe-content-tab-piu-schede-
//    stessa-pagina, giro 5 gruppo 2): guard sulla rotta, `watch` e
//    `onActivated`, una sola `replace` per i parametri, e il link lo
//    consuma solo la scheda attiva. Prima era una copia a mano col solo
//    `onActivated`: il link verso un registro gia' a video non arrivava.
// ⚠️ Azzera il floor `data_da`: un documento registrato tre mesi fa ha
//    movimenti piu' vecchi del floor, e col floor il deep-link mostrerebbe una
//    lista VUOTA per un documento che ha scritto — cioe' un'affermazione falsa.
import { useReadonlyMode } from '../../core/composables/useReadonlyMode'
import { useIngressoDaQuery } from '../../core/composables/useIngressoDaQuery'
import { READONLY_DOMAINS } from '../../core/constants'
import { FORME_ID, idNellaForma } from '../../core/utils/idNellaForma'
import MovimentiSearchTable from '../components/MovimentiSearchTable.vue'
import { useMovimentiStore } from '../stores/movimenti'
import { FAMIGLIE } from '../vocabolari'

useReadonlyMode(READONLY_DOMAINS.MAGAZZINO)

const store = useMovimentiStore({ diCasa: true })

// I parametri di deep-link (uno per famiglia), che sono anche i nomi dei filtri
// nello store. L'ordine e' quello di `FAMIGLIE`: decide chi vince se ne
// arrivano piu' d'uno.
const CHIAVI_DEEP_LINK = Object.values(FAMIGLIE).map((f) => f.filtroMovimenti)

// Scopo: il registro ristretto a UN documento.
// Note: I filtri sono ALTERNATIVI (un movimento nasce da una riga sola):
//       vince il primo valido, l'altro si azzera. Lo decide UNA funzione sugli
//       arrivati, cosi' ogni gestore applica la stessa scelta e il link si
//       applica una volta sola.
//       ⛔ Nessuna fetch qui: la decide la lista, che osserva i filtri di
//       documento e ricarica — se e' montata. Se non lo e' ancora, li trova
//       gia' impostati al proprio mount.
function filtraSuDocumento(chiave, arrivati) {
  const valori = Object.fromEntries(
    CHIAVI_DEEP_LINK.map((k) => [k, idNellaForma(arrivati[k], FORME_ID.INTERO)]),
  )
  const scelta = CHIAVI_DEEP_LINK.find((k) => valori[k] != null)
  if (scelta !== chiave) return
  for (const k of CHIAVI_DEEP_LINK) store.filters[k] = k === scelta ? valori[k] : null
  store.filters.data_da = null
  store.filters.offset = 0
}

useIngressoDaQuery({
  nomeRotta: 'magazzino-movimenti',
  gestori: Object.fromEntries(
    CHIAVI_DEEP_LINK.map((k) => [k, (_grezzo, arrivati) => filtraSuDocumento(k, arrivati)]),
  ),
})
</script>

<template>
  <div class="app-page">
    <MovimentiSearchTable />
  </div>
</template>
