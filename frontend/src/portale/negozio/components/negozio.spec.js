// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: i pezzi del negozio in cui il componente SCEGLIE: quale prezzo, quale
//        gesto per ogni stato di riga, quale quantita'.
//
// Indice test:
//   1) il prezzo: senza IVA all'azienda, con l'IVA al privato, «Omaggio», il motivo
//   2) la riga del carrello, stato per stato: avviso, quantita' ferma o libera,
//      richiesta del prezzo
//   3) il selettore della quantita': passo, minimo, numero scritto a mano
//   3-bis) la riga del carrello accetta meno di uno
//   4) la conferma e' accesa solo se lo dice il backend
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'
import { monta } from '../../../../test/montaggio'
import { useNegozioStore } from '../store'
import CarrelloContenuto from './CarrelloContenuto.vue'
import CarrelloRiga from './CarrelloRiga.vue'
import PrezzoVoce from './PrezzoVoce.vue'
import SelettoreQuantita from './SelettoreQuantita.vue'

// Lo store qui nasce dal test, fuori da un componente: i toast non ci sono.
vi.mock('../../../core/composables/useNotify', () => ({ useNotify: () => ({}) }))

const voce = (extra = {}) => ({
  uom_codice: 'pz', imponibile: '8.90', prezzo_con_iva: '10.858', ordinabile: true, omaggio: false, richiedibile: false, motivo_key: null, ...extra,
})
const riga = (stato, extra = {}) => ({
  ...voce(), riga_id: 1, articolo_id: 'a', codice: 'VLV', descrizione: 'Valvola', quantita: 2, uom_id: 10,
  stato, importo: 17.8, modificabile: true, ...extra,
})

function negozio({ privato = false, carrello = null } = {}) {
  const store = useNegozioStore()
  store.clienti = [{ cliente_id: 7, prezzi_iva_inclusa: privato }]
  store.clienteId = 7
  store.carrello = carrello
  return store
}

describe('negozio: i componenti', () => {
  beforeEach(() => setActivePinia(createPinia()))

  it('1) il prezzo', () => {
    negozio()
    expect(monta(PrezzoVoce, { voce: voce() }).text()).toMatch(/^8,90\s€ \/ pz$/)
    expect(monta(PrezzoVoce, { voce: voce({ omaggio: true, imponibile: 0 }) }).text()).toBe('portale.negozio.prezzo.omaggio')
    expect(monta(PrezzoVoce, { voce: voce({ ordinabile: false, motivo_key: 'senza_prezzo' }) }).text())
      .toBe('portale.negozio.prezzo.senza_prezzo')
    negozio({ privato: true })
    expect(monta(PrezzoVoce, { voce: voce() }).text()).toMatch(/^10,858\s€/)
  })

  it.each([
    ['PRONTA', { modificabile: true }, { avviso: false, libera: true, chiedi: false }],
    ['RISPOSTA', { modificabile: false }, { avviso: true, libera: false, chiedi: false }],
    ['SENZA_PREZZO', { richiedibile: true }, { avviso: true, libera: true, chiedi: true }],
    // Un kit: senza prezzo, ma il prezzo non si puo' chiedere.
    ['SENZA_PREZZO', { richiedibile: false }, { avviso: true, libera: true, chiedi: false }],
    ['IN_ATTESA', { modificabile: false }, { avviso: true, libera: false, chiedi: false }],
    ['SCADUTA', { modificabile: false }, { avviso: true, libera: false, chiedi: true }],
    ['RIFIUTATA', { modificabile: false, rifiuto_motivo: 'Fuori catalogo' }, { avviso: true, libera: false, chiedi: false }],
    ['NON_VENDIBILE', { modificabile: false }, { avviso: true, libera: false, chiedi: false }],
    ['NON_ORDINABILE', {}, { avviso: true, libera: true, chiedi: false }],
  ])('2) riga %s %o', (stato, extra, atteso) => {
    negozio()
    const w = monta(CarrelloRiga, { riga: riga(stato, extra) })
    expect(w.find('.avviso-negozio').exists()).toBe(atteso.avviso)
    expect(w.findComponent(SelettoreQuantita).exists()).toBe(atteso.libera)
    expect(w.find('.negozio-btn').exists()).toBe(atteso.chiedi)
    if (extra.rifiuto_motivo) expect(w.text()).toContain('Fuori catalogo')
    // Si toglie sempre.
    expect(w.find('.carrello-riga__rimuovi').exists()).toBe(true)
  })

  it('3) la quantita\'', async () => {
    const w = monta(SelettoreQuantita, { modelValue: 0.2, passo: 0.1, minimo: 0.1, nome: 'x' })
    const [meno, piu] = w.findAll('button')
    await piu.trigger('click')
    expect(w.emitted('update:modelValue').at(-1)).toEqual([0.3])
    await w.setProps({ modelValue: 0.1 })
    expect(meno.attributes('disabled')).toBeDefined()

    const campo = w.find('input')
    for (const [scritto, atteso] of [
      ['2,5', 2.5], ['1.250,5', 1250.5], ['3', 3], ['1.5', 1.5], ['0.125', 0.125],
      // Il punto delle migliaia, come lo scrive l'app: non millecinquecento millesimi.
      ['1.500', 1500], ['12.000', 12000],
      // Sotto il minimo del «meno» si scrive: lo giudica il backend.
      ['0,05', 0.05],
    ]) {
      await campo.setValue(scritto)
      expect(w.emitted('update:modelValue').at(-1)).toEqual([atteso])
    }
    const quante = w.emitted('update:modelValue').length
    await campo.setValue('tanti')
    await campo.setValue('0')
    await campo.setValue('-2')
    expect(w.emitted('update:modelValue')).toHaveLength(quante)
    expect(campo.element.value).toBe('0,1')
  })

  it('2-bis) l\'importo della riga: con l\'IVA al privato; il passo va al selettore', () => {
    const dati = riga('PRONTA', { importo_con_iva: 21.72, passo: '0.5' })
    negozio()
    const azienda = monta(CarrelloRiga, { riga: dati })
    expect(azienda.find('.carrello-riga__testa').text()).toMatch(/17,80\s€$/)
    expect(azienda.findComponent(SelettoreQuantita).props()).toMatchObject({ passo: '0.5', minimo: 0.5 })
    negozio({ privato: true })
    expect(monta(CarrelloRiga, { riga: dati }).find('.carrello-riga__testa').text()).toMatch(/21,72\s€$/)
  })

  it('3-bis) la riga del carrello accetta meno di uno', async () => {
    const store = negozio()
    store.metti = vi.fn()
    const w = monta(CarrelloRiga, { riga: riga('PRONTA', { quantita: 2 }) })
    await w.find('input').setValue('0,5')
    expect(store.metti).toHaveBeenCalledWith('a', 0.5, 10)
  })

  it.each([[true, false], [false, true]])('4) confermabile %s → pulsante spento %s', async (confermabile, spento) => {
    const store = negozio({ carrello: {
      carrello_id: 5, versione: 1, righe: [riga('PRONTA')], consegna: { origine: 'RUOLO', indirizzo_id: 1, indirizzo: 'Via Roma 1' },
      riepilogo_iva: [{ aliquota: 22, imponibile: 17.8, imposta: 3.92 }], imponibile_tot: 17.8, totale_con_iva: 21.72,
      confermabile, motivi: confermabile ? [] : [{ codice: 'E', motivo_key: 'riga_in_attesa', righe: 1 }],
    } })
    store.conferma = vi.fn().mockResolvedValue({ ordine_id: 1 })
    const w = monta(CarrelloContenuto, {}, { global: { stubs: { RouterLink: true, TornaIndietro: true, SceltaConsegna: true } } })
    const bottone = w.find('.negozio-btn--grande')
    expect(bottone.attributes('disabled') !== undefined).toBe(spento)
    expect(store.barreAzione).toBe(1)
    await bottone.trigger('click')
    expect(store.conferma).toHaveBeenCalledTimes(spento ? 0 : 1)
    w.unmount()
    expect(store.barreAzione).toBe(0)
  })
})
