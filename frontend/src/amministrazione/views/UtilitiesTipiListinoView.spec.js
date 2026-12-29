// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la scheda «Utility/Tipi di listino» delle Matrici: si monta la vista
//        vera coi suoi building block; sono finti il client HTTP e la conferma.
// Indice test:
//   1) mostra le utility, e per la prima tutti i tipi coi loro interruttori
//   2) accendere salva subito, senza conferma, e lo dice alle altre schede
//   3) spegnere rilegge, chiede conferma col numero FRESCO, e salva solo al si'
//   4) conferma annullata: nessuna scrittura, l'interruttore torna acceso
//   5) salvataggio rifiutato: l'interruttore torna dov'era
//   6) sola lettura: interruttori spenti
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

vi.mock('vue-router', () => ({
  useRoute: () => ({ query: {} }),
  useRouter: () => ({ push: vi.fn(), replace: vi.fn() }),
}))
vi.mock('../api/utilitiesTipiListino', () => ({
  listUtilitiesTipiListino: vi.fn(),
  impostaUtilityTipoListino: vi.fn(),
}))
const confirmAction = vi.fn()
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction }),
}))

const api = await import('../api/utilitiesTipiListino')
const { monta } = await import('../../../test/montaggio')
const { useTabEvents } = await import('../../core/composables/useTabEvents')
const { READONLY_KEY } = await import('../../core/composables/useReadonlyMode')
const { default: Vista } = await import('./UtilitiesTipiListinoView.vue')

const coppia = (over) => ({
  utility_id: 5, utility_codice: 'BASE', utility_descrizione: 'Base',
  tipologia_id: 5, tipologia_codice: 'PRODOTTI', tipologia_descrizione: 'Prodotti',
  id: 40, attivo: true, nata_dal_seed: true, listini_count: 0, ...over,
})
const PRODOTTI = coppia()
const SERVIZI = coppia({ tipologia_id: 6, tipologia_descrizione: 'Servizi', id: null, attivo: false, nata_dal_seed: false })
const GAS = coppia({ utility_id: 9, utility_codice: 'GAS', utility_descrizione: 'Gas', id: null, attivo: false })

const risposta = (data) => ({ data: { data } })
const elenco = (...righe) => risposta({ count: righe.length, results: righe })
const MESSAGGI = { amministrazione: { matrice_utilities_listini: { spegni_listini: 'listini {n}' } } }

async function apri(provide = {}) {
  const w = monta(Vista, {}, { provide, messages: MESSAGGI })
  await flushPromises()
  return w
}
const interruttori = (w) => w.findAllComponents({ name: 'ToggleSwitch' })
const stati = (w) => interruttori(w).map((i) => i.props('modelValue'))
async function cambia(w, n, valore) {
  interruttori(w)[n].vm.$emit('update:modelValue', valore)
  await flushPromises()
}

describe('UtilitiesTipiListinoView', () => {
  beforeEach(() => {
    vi.clearAllMocks()
    api.listUtilitiesTipiListino.mockResolvedValue(elenco(PRODOTTI, SERVIZI, GAS))
  })

  it('mostra le utility e i tipi della prima', async () => {
    const w = await apri()
    expect(w.findAll('.app-elenco-dettaglio-voce').map((v) => v.text())).toEqual(['Base1', 'Gas0'])
    expect(stati(w)).toEqual([true, false])
    await w.findAll('.app-elenco-dettaglio-voce')[1].trigger('click')
    expect(w.text()).toContain('amministrazione.matrice_utilities_listini.nessun_tipo')
  })

  it('accendere salva subito e avvisa le altre schede', async () => {
    api.impostaUtilityTipoListino.mockResolvedValue(risposta({ ...SERVIZI, id: 41, attivo: true }))
    const sentiti = []
    const smetti = useTabEvents().onDataChanged((e) => sentiti.push(e.entityType))
    const w = await apri()
    await cambia(w, 1, true)
    smetti()
    expect(confirmAction).not.toHaveBeenCalled()
    expect(api.impostaUtilityTipoListino).toHaveBeenCalledWith(5, 6, true)
    expect(stati(w)).toEqual([true, true])
    expect(sentiti).toEqual(['utilities_tipi_listino'])
  })

  it('spegnere rilegge, chiede conferma col numero fresco e salva al si\'', async () => {
    const w = await apri()
    api.listUtilitiesTipiListino.mockResolvedValue(elenco({ ...PRODOTTI, listini_count: 3 }, SERVIZI))
    api.impostaUtilityTipoListino.mockResolvedValue(risposta({ ...PRODOTTI, attivo: false }))
    await cambia(w, 0, false)
    expect(api.impostaUtilityTipoListino).not.toHaveBeenCalled()
    const { message, onAccept } = confirmAction.mock.calls[0][0]
    expect(message).toContain('listini 3')
    expect(message).toContain('spegni_articoli')
    await onAccept()
    await flushPromises()
    expect(api.impostaUtilityTipoListino).toHaveBeenCalledWith(5, 5, false)
    expect(stati(w)).toEqual([false, false])
  })

  it('conferma annullata: niente scrittura, interruttore di nuovo acceso', async () => {
    const w = await apri()
    const prima = interruttori(w)[0].element
    await cambia(w, 0, false)
    confirmAction.mock.calls[0][0].onReject()
    await flushPromises()
    expect(api.impostaUtilityTipoListino).not.toHaveBeenCalled()
    expect(stati(w)[0]).toBe(true)
    // Rimontato: lo stato interno di PrimeVue riparte da quello del server.
    expect(interruttori(w)[0].element).not.toBe(prima)
  })

  it('salvataggio rifiutato: l\'interruttore torna dov\'era', async () => {
    api.impostaUtilityTipoListino.mockRejectedValue(new Error('no'))
    const w = await apri()
    const prima = interruttori(w)[1].element
    await cambia(w, 1, true)
    expect(stati(w)).toEqual([true, false])
    expect(interruttori(w)[1].element).not.toBe(prima)
  })

  it('in sola lettura gli interruttori sono spenti', async () => {
    const w = await apri({ [READONLY_KEY]: ref(true) })
    expect(interruttori(w).every((i) => i.props('disabled'))).toBe(true)
  })
})
