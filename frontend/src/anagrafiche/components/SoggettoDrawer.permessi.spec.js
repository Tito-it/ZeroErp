// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La scheda del soggetto (`SoggettoDrawer`) coi permessi sui suoi figli
//        (D-SO-4 e D-SO-12, brief-db-be-fe-permessi-sotto-oggetti).
// Note: si monta il drawer vero; finti le API, lo store e i form figli.
//
// Indice test:
//  1. creazione senza la scrittura sui recapiti: il motivo a video e il Salva
//     spento; col permesso nessun motivo
//  2. modifica: un figlio BLOCCATO spegne il suo «Gestisci» e dice perche', e non
//     «nessun contatto»; il Salva resta acceso
//  3. modifica, la natura nuova chiede indirizzi che non si possono scrivere:
//     il Salva si spegne; col permesso resta acceso
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import Button from 'primevue/button'

const fetchDetail = vi.hoisted(() => vi.fn())
vi.mock('../stores/soggetti', () => ({ useSoggettiStore: () => ({ fetchDetail }) }))
// Ogni lettura di catalogo: vuota.
const vuota = vi.hoisted(() => async () => ({ data: { data: { results: [] } } }))
const getMotivi = vi.hoisted(() => vi.fn())
vi.mock('../../core/api', () => ({ default: { get: vi.fn(vuota), post: vi.fn(vuota) } }))
vi.mock('../api/anagrafiche', async (originale) => ({
  ...(await originale()),
  getMotiviCambioNatura: getMotivi,
}))
vi.mock('vue-router', () => ({ useRoute: () => ({ query: {}, fullPath: '/' }), useRouter: () => ({}) }))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { default: SoggettoDrawer } = await import('./SoggettoDrawer.vue')

const Guscio = defineComponent({
  name: 'AppDrawer', props: ['saveDisabled'], setup: (_, { slots }) => () => h('div', slots.default?.()),
})
const Form = defineComponent({ name: 'SoggettoForm', props: ['form'], render: () => null })
const Vuoto = defineComponent({ render: () => null })
const STUB = Object.fromEntries([
  'ContattoForm', 'IndirizzoSoggettoForm', 'DatiSocietariForm', 'IndirizziSoggettoDrawer', 'IndirizziMancantiForm',
  'ContattiSoggettoDrawer', 'ContiBancariDrawer', 'TitoliIvaSoggettoDrawer',
].map(n => [n, Vuoto]))

const MOTIVO = 'anagrafiche.permessi_figli.scrittura_mancante'
const DETTAGLIO = { id: 'u-1', tipo_soggetto_dettaglio_id: 1, ragione_sociale: 'Rossi', contatti: [], indirizzi: [] }

async function apri(oggetti, props) {
  utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti })
  const w = monta(SoggettoDrawer, { visible: false, ...props }, {
    global: { stubs: { ...STUB, AppDrawer: Guscio, SoggettoForm: Form } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
const salvaSpento = (w) => w.findComponent(Guscio).props('saveDisabled')
const gestisci = (w, chiave) => w.findAllComponents(Button).find(b => b.props('label') === chiave)

describe('SoggettoDrawer: i permessi sui figli', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    fetchDetail.mockReset().mockResolvedValue({ ...DETTAGLIO })
    getMotivi.mockReset().mockResolvedValue({ data: { data: {
      motivi: [], indirizzi_mancanti: [{ soggetto_ruolo_id: null, tipo_indirizzo_codice_interno: 'RES' }],
    } } })
  })

  it('creazione: senza la scrittura sui recapiti il motivo e il Salva spento', async () => {
    const senza = await apri({ 'anagrafiche.contatto': 'LETTURA' }, { mode: 'create' })
    expect(senza.text()).toContain(MOTIVO)
    expect(salvaSpento(senza)).toBe(true)
    expect((await apri({}, { mode: 'create' })).text()).not.toContain(MOTIVO)
  })

  it('modifica: il figlio BLOCCATO dice perche\', e il suo «Gestisci» e\' spento', async () => {
    const w = await apri({ 'anagrafiche.contatto': 'BLOCCATO' }, { mode: 'edit', itemId: 'u-1' })
    expect(gestisci(w, 'anagrafiche.contatto.gestisci_contatti').element.disabled).toBe(true)
    expect(gestisci(w, 'anagrafiche.indirizzo_soggetto.gestisci_indirizzi').element.disabled).toBe(false)
    expect(w.text()).toContain('anagrafiche.permessi_figli.bloccato')
    expect(w.text()).not.toContain('anagrafiche.contatto.nessun_contatto')
    expect(w.text()).toContain('anagrafiche.indirizzo_soggetto.nessun_indirizzo')
    expect(salvaSpento(w)).toBe(false)
  })

  it.each([['LETTURA', true], ['TUTTO', false]])(
    'modifica: la natura nuova chiede indirizzi, con l\'indirizzo in %s', async (livello, spento) => {
      const w = await apri({ 'anagrafiche.indirizzo': livello }, { mode: 'edit', itemId: 'u-1' })
      expect(salvaSpento(w)).toBe(false)
      w.findComponent(Form).props('form').tipo_soggetto_dettaglio_id = 2
      await vi.waitFor(() => expect(getMotivi).toHaveBeenCalled())
      await flushPromises()
      expect(salvaSpento(w)).toBe(spento)
      expect(w.text().includes(MOTIVO)).toBe(spento)
    })
})
