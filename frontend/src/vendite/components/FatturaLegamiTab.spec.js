// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: i legami di una fattura (`FatturaLegamiTab`, K-3): cio' che ferma sta
//        a parte, secondo le risposte del DB; i legami uguali si contano.
// Note: finti il client API e le notifiche.
//
// Indice test:
//  1. «ferma» lo decidono le due risposte, non `chi_disfa`
//  2. i legami dello stesso tipo e risposta sono una voce sola, col conto
//  3. la controparte col numero, e senza numero col suo id
//  4. la lettura fallita non si legge come «nessun legame»
//  5. la fattura cambia mentre si legge: la risposta vecchia non si mostra
//  6. il drawer rilegge la fattura: i legami si rileggono
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const api = vi.hoisted(() => ({ getFatturaLegami: vi.fn() }))
vi.mock('../api/fatture', () => api)
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({
    success: vi.fn(), info: vi.fn(), warn: vi.fn(), error: vi.fn(),
    systemError: vi.fn(), errorConAzioni: vi.fn(),
  }),
}))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({}) }))

const { monta } = await import('../../../test/montaggio')
const { default: FatturaLegamiTab } = await import('./FatturaLegamiTab.vue')

const riga = (campi) => ({
  tipo: 'RIGA', descrizione: 'Riga', tabella: 'vendite.fatture_righe', record_id: 1,
  stato: null, controparte_fattura_id: null, controparte_numero_documento: null,
  controparte_stato: null, chi_disfa: 'FATTURA', come_si_disfa: 'Va via con la fattura',
  ferma_pulizia: false, ferma_recupero: false, ...campi,
})
// Il dettaglio del drawer ospite: conta che sia un altro oggetto, non che cosa porta.
const DETTAGLIO = {}
const risposta = (righe) => Promise.resolve({ data: { data: { righe } } })

async function apri(righe) {
  api.getFatturaLegami.mockImplementation(() => risposta(righe))
  const w = monta(FatturaLegamiTab, { fatturaId: 7, versione: DETTAGLIO })
  await flushPromises()
  return w
}

describe('FatturaLegamiTab — i legami di una fattura', () => {
  beforeEach(() => { api.getFatturaLegami.mockReset() })

  it('1. ferma cio\' che il DB dice che ferma', async () => {
    const w = await apri([
      riga({ tipo: 'A', descrizione: 'Dice ferma', ferma_pulizia: true }),
      riga({ tipo: 'B', descrizione: 'Dice libero', chi_disfa: 'NESSUNO' }),
    ])
    expect(w.find('[data-sezione="ferma"]').text()).toContain('Dice ferma')
    expect(w.find('[data-sezione="ferma"]').text()).not.toContain('Dice libero')
    expect(w.find('[data-sezione="libero"]').text()).toContain('Dice libero')
  })

  it('2. i legami uguali si contano', async () => {
    const w = await apri([1, 2, 3].map((record_id) => riga({ record_id })))
    expect(w.findAll('li')).toHaveLength(1)
    expect(w.find('li').text()).toContain('3')
  })

  it('3. la controparte per numero, o per id', async () => {
    const nota = { tipo: 'NC', ferma_pulizia: true }
    const w = await apri([
      riga({ ...nota, controparte_fattura_id: 50, controparte_numero_documento: '12 - R1' }),
      riga({ ...nota, controparte_fattura_id: 51 }),
    ])
    expect(w.text()).toContain('12 - R1')
    expect(w.text()).toContain('vendite.fatture.legami.controparte_id')
  })

  it('4. la lettura fallita si dice', async () => {
    api.getFatturaLegami.mockRejectedValue({ response: { status: 500, data: {} } })
    const w = monta(FatturaLegamiTab, { fatturaId: 7, versione: DETTAGLIO })
    await flushPromises()
    expect(w.text()).toContain('vendite.fatture.legami.non_caricati')
    expect(w.text()).not.toContain('vendite.fatture.legami.nessuno')
  })

  it('5. la risposta della fattura di prima non si mostra', async () => {
    let rispondi
    api.getFatturaLegami.mockImplementationOnce(() => new Promise((r) => { rispondi = r }))
    const w = monta(FatturaLegamiTab, { fatturaId: 7, versione: DETTAGLIO })
    api.getFatturaLegami.mockImplementation(() => risposta([riga({ descrizione: 'Della otto' })]))
    await w.setProps({ fatturaId: 8, versione: {} })
    await flushPromises()
    rispondi({ data: { data: { righe: [riga({ descrizione: 'Della sette' })] } } })
    await flushPromises()
    expect(w.text()).toContain('Della otto')
    expect(w.text()).not.toContain('Della sette')
  })

  it('6. si rilegge col dettaglio del drawer ospite', async () => {
    const w = await apri([riga({ descrizione: 'Prima' })])
    api.getFatturaLegami.mockImplementation(() => risposta([riga({ descrizione: 'Dopo' })]))
    await w.setProps({ versione: {} })
    await flushPromises()
    expect(w.text()).toContain('Dopo')
    expect(w.text()).not.toContain('Prima')
  })
})
