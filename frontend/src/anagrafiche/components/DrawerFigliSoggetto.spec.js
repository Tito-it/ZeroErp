// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I drawer di contatti e conti bancari col livello del LORO oggetto
//        (`useReadonlyMode` con scope proprio): BLOCCATO non chiede la lista e
//        mostra il pannello, anche se la scheda che li apre non e' bloccata.
// Note: si montano i drawer veri; finti l'API, il guscio e i form.
//       ⚠️ Fino al 2026-12-11 il conto leggeva il blocco con `useInjectBlocked`,
//       cioe' quello del PADRE: il pannello non compariva mai.
//
// Indice test (per contatti e conti):
//  1. BLOCCATO: nessuna richiesta, il pannello
//  2. LETTURA: la lista si legge, niente «Aggiungi»
//  3. TUTTO: «Aggiungi»
//  4. TUTTO sull'oggetto ma scheda in sola lettura: niente «Aggiungi»
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const lista = vi.hoisted(() => ({ contatto: vi.fn(), conto_bancario: vi.fn() }))
vi.mock('../api/anagrafiche', async (originale) => ({
  ...(await originale()),
  listSoggettoContatti: lista.contatto,
  listSoggettoContiBancari: lista.conto_bancario,
}))
// I form leggono i loro cataloghi appena creati: qui non servono.
vi.mock('../composables/useContattoForm', () => ({
  useContattoForm: () => ({ form: {}, tipiContatto: {}, unitaOrganizzative: {}, reset: vi.fn() }),
}))
vi.mock('vue-router', () => ({ useRoute: () => ({ query: {}, fullPath: '/' }), useRouter: () => ({}) }))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { READONLY_KEY } = await import('../../core/composables/useReadonlyMode')
const { default: AccessoBloccatoPanel } = await import('../../core/components/AccessoBloccatoPanel.vue')
const { default: ContattiSoggettoDrawer } = await import('./ContattiSoggettoDrawer.vue')
const { default: ContiBancariDrawer } = await import('./ContiBancariDrawer.vue')

const Guscio = defineComponent({ name: 'AppDrawer', setup: (_, { slots }) => () => h('div', slots.default?.()) })
const Vuoto = defineComponent({ render: () => null })

const CASI = [
  ['contatto', ContattiSoggettoDrawer, 'soggettoId', (w) => w.html().includes('anagrafiche.contatto.aggiungi_contatto')],
  ['conto_bancario', ContiBancariDrawer, 'ownerId', (w) => w.find('.app-page-toolbar').exists()],
]

describe.each(CASI)('%s: il drawer segue il suo oggetto', (oggetto, componente, idProp, haAggiungi) => {
  async function apri(livello, provide = {}) {
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti: { [`anagrafiche.${oggetto}`]: livello } })
    const w = monta(componente, { visible: false, [idProp]: 'uuid-1' }, {
      provide,
      global: { stubs: { AppDrawer: Guscio, ContattoForm: Vuoto, ContoBancarioForm: Vuoto, RitiroContoBancarioDialog: Vuoto } },
    })
    await w.setProps({ visible: true })
    await flushPromises()
    return w
  }
  beforeEach(() => {
    setActivePinia(createPinia())
    lista[oggetto].mockReset().mockResolvedValue({ data: { data: { results: [] } } })
  })

  it('BLOCCATO: nessuna richiesta, il pannello', async () => {
    const w = await apri('BLOCCATO')
    expect(lista[oggetto]).not.toHaveBeenCalled()
    expect(w.findComponent(AccessoBloccatoPanel).exists()).toBe(true)
    expect(haAggiungi(w)).toBe(false)
  })

  it('LETTURA: la lista si legge, niente «Aggiungi»', async () => {
    const w = await apri('LETTURA')
    expect(lista[oggetto]).toHaveBeenCalledTimes(1)
    expect(w.findComponent(AccessoBloccatoPanel).exists()).toBe(false)
    expect(haAggiungi(w)).toBe(false)
  })

  it('TUTTO: «Aggiungi»; con la scheda in sola lettura no', async () => {
    expect(haAggiungi(await apri('TUTTO'))).toBe(true)
    expect(haAggiungi(await apri('TUTTO', { [READONLY_KEY]: ref(true) }))).toBe(false)
  })
})
