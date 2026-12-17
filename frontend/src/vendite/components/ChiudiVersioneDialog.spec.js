// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: LA FINE DI UNA VERSIONE DI LISTINO, «Chiudi» e «Prolunga» (D-2 di
//        brief-db-listino-versione-chiusa-dalle-date): su una versione finita
//        nessuna data proposta e un avviso; senza data non si conferma, ma la
//        si puo' riaprire senza fine.
// Note: si monta il dialog VERO; si fingono le API e la cornice `AppDialog`
//       (che rende anche lo slot `footer`).
//
// Indice test:
//  1) in vigore: la data proposta dal backend, «Chiudi», nessun avviso di riapertura
//  2) finita: nessuna data, «Prolunga» spento, l'avviso con la fine di prima
//  3) finita coi default che non arrivano: nessuna data neanche nel ripiego
//  4) finita: «Riapri senza fine» manda null
//  5) finita: il campo non dice «Chiudi al», e la data scelta si manda
//  6) P-3: i contratti che restano senza prezzi, richiesti a ogni data; una
//     risposta vecchia non copre la nuova, e intanto non si conferma
//  7) P-3: nessun contratto, o un'anteprima rifiutata: nessun avviso, si conferma
//  8) P-3: anteprima caduta (rete, 5xx): «conteggio non disponibile», si conferma;
//     una data nuova che risponde lo toglie
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { flushPromises } from '@vue/test-utils'

vi.mock('vue-router', () => ({ useRoute: () => ({ query: {} }) }))
vi.mock('../api/listini', () => ({
  programmaChiusuraVersione: vi.fn(), anteprimaChiusuraVersione: vi.fn(),
}))
vi.mock('../api/formDefaults', () => ({ getVersioneCloseDefaults: vi.fn() }))

const { anteprimaChiusuraVersione, programmaChiusuraVersione } = await import('../api/listini')
const { getVersioneCloseDefaults } = await import('../api/formDefaults')
const { monta } = await import('../../../test/montaggio')
const { default: ChiudiVersioneDialog } = await import('./ChiudiVersioneDialog.vue')

const CorniceFinta = defineComponent({
  name: 'AppDialog',
  props: { header: { type: String, default: '' } },
  template: '<div><h1>{{ header }}</h1><slot /><slot name="footer" :chiudi="() => {}" /></div>',
})
const PiedeFinto = defineComponent({
  name: 'FormFooter',
  props: { saveLabel: { type: String, default: '' }, disabled: { type: Boolean, default: false } },
  template: '<div />',
})
const IN_VIGORE = { id: 101, stato: 'ATTIVA', stato_visibile: 'IN_VIGORE', valido_al: null }
const FINITA = { id: 101, stato: 'ATTIVA', stato_visibile: 'FINITA', valido_al: '2026-03-31' }

// Il dialog legge i default quando si APRE: si monta chiuso e poi si apre.
async function apri(versione) {
  const w = monta(ChiudiVersioneDialog, { visible: false, listinoId: 10, versione }, {
    messages: { vendite: { listini: { prolunga_versione_warning: 'finita il {data}', contratti_senza_prezzi: 'uno dal {dal} | {n} dal {dal}', contratti_senza_prezzi_non_disponibile: 'conteggio assente' } } },
    global: { stubs: { AppDialog: CorniceFinta, FormFooter: PiedeFinto, DatePicker: true } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
const conto = (contratti, dal) => ({ data: { data: { contratti_senza_prezzi: { contratti, dal } } } })
const errore = (status) => Object.assign(new Error('risposta'), { response: { status } })
const piede = (w) => w.findComponent(PiedeFinto)
const data = (w) => w.findComponent({ name: 'DatePicker' }).props('modelValue')

describe('ChiudiVersioneDialog', () => {
  beforeEach(() => {
    programmaChiusuraVersione.mockReset().mockResolvedValue({ data: { data: {} } })
    anteprimaChiusuraVersione.mockReset().mockResolvedValue(conto(0, null))
    getVersioneCloseDefaults.mockReset().mockResolvedValue({ data: { data: { default_valido_al: null } } })
  })

  it('1) in vigore: la data proposta dal backend, «Chiudi»', async () => {
    getVersioneCloseDefaults.mockResolvedValue({ data: { data: { default_valido_al: '2026-12-20' } } })
    const w = await apri(IN_VIGORE)
    expect(w.find('h1').text()).toBe('vendite.listini.chiudi_versione_titolo')
    expect(data(w)).toEqual(new Date(2026, 11, 20))
    expect(piede(w).props()).toMatchObject({ saveLabel: 'vendite.listini.chiudi_versione_conferma', disabled: false })
    expect(w.text()).not.toContain('finita il')
  })

  it('2) finita: nessuna data, «Prolunga» spento, l\'avviso', async () => {
    const w = await apri(FINITA)
    expect(w.find('h1').text()).toBe('vendite.listini.prolunga_versione_titolo')
    expect(w.text()).toContain('finita il 31/03/2026')
    expect(data(w)).toBe(null)
    expect(piede(w).props()).toMatchObject({ saveLabel: 'vendite.listini.prolunga', disabled: true })
  })

  it('3) finita coi default che non arrivano: nessuna data neanche nel ripiego', async () => {
    getVersioneCloseDefaults.mockRejectedValue(new Error('rete'))
    const w = await apri(FINITA)
    expect(data(w)).toBe(null)
  })

  it('4) finita: «Riapri senza fine» manda null', async () => {
    const w = await apri(FINITA)
    const pulsante = w.findAll('button').find((b) => b.text() === 'vendite.listini.prolunga_versione_senza_fine')
    await pulsante.trigger('click')
    await flushPromises()
    expect(programmaChiusuraVersione).toHaveBeenCalledWith(10, 101, null)
    expect(w.emitted('saved')).toEqual([[{ listinoId: 10 }]])
  })

  it('5) finita: il campo non dice «Chiudi al», e la data scelta si manda', async () => {
    const w = await apri(FINITA)
    expect(w.find('label').text()).toBe('vendite.listini.field_valido_al')
    w.findComponent({ name: 'DatePicker' }).vm.$emit('update:modelValue', new Date(2027, 0, 31))
    await flushPromises()
    piede(w).vm.$emit('save')
    await flushPromises()
    expect(programmaChiusuraVersione).toHaveBeenCalledWith(10, 101, '2027-01-31')
  })

  it('6) quanti contratti restano senza prezzi, per la data a video', async () => {
    getVersioneCloseDefaults.mockResolvedValue({ data: { data: { default_valido_al: '2026-12-20' } } })
    anteprimaChiusuraVersione.mockResolvedValue(conto(2, '2026-12-21'))
    const w = await apri(IN_VIGORE)
    expect(anteprimaChiusuraVersione).toHaveBeenCalledWith(10, 101, '2026-12-20')
    expect(w.text()).toContain('2 dal 21/12/2026')

    let arriva
    anteprimaChiusuraVersione.mockReturnValueOnce(new Promise((r) => { arriva = r }))
    const scegli = async (d) => {
      w.findComponent({ name: 'DatePicker' }).vm.$emit('update:modelValue', d)
      await flushPromises()
    }
    await scegli(new Date(2027, 0, 31))
    expect(w.text()).not.toContain('21/12/2026')
    expect(piede(w).props('disabled')).toBe(true)
    anteprimaChiusuraVersione.mockResolvedValue(conto(1, '2027-03-01'))
    await scegli(new Date(2027, 1, 28))
    arriva(conto(9, '2027-02-01'))
    await flushPromises()
    expect(w.text()).toContain('uno dal 01/03/2027')
    expect(piede(w).props('disabled')).toBe(false)
  })

  it('7) nessuno, o anteprima rifiutata: nessun avviso e si conferma', async () => {
    getVersioneCloseDefaults.mockResolvedValue({ data: { data: { default_valido_al: '2026-12-20' } } })
    for (const risposta of [async () => conto(0, null), async () => { throw errore(409) }]) {
      anteprimaChiusuraVersione.mockImplementation(risposta)
      const w = await apri(IN_VIGORE)
      expect(w.text()).not.toMatch(/ dal \d/)
      expect(w.text()).not.toContain('conteggio assente')
      expect(piede(w).props('disabled')).toBe(false)
    }
  })

  it('8) anteprima caduta: il conteggio manca, lo dice e si conferma', async () => {
    getVersioneCloseDefaults.mockResolvedValue({ data: { data: { default_valido_al: '2026-12-20' } } })
    for (const caduta of [new Error('rete'), errore(500)]) {
      anteprimaChiusuraVersione.mockReset().mockRejectedValueOnce(caduta).mockResolvedValue(conto(0, null))
      const w = await apri(IN_VIGORE)
      expect(w.text()).toContain('conteggio assente')
      expect(piede(w).props('disabled')).toBe(false)
      w.findComponent({ name: 'DatePicker' }).vm.$emit('update:modelValue', new Date(2027, 0, 31))
      await flushPromises()
      expect(w.text()).not.toContain('conteggio assente')
    }
  })
})
