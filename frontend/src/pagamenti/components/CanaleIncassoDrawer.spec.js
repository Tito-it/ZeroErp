// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il drawer del canale d'incasso dopo il giro 5 (R-G5-3 di
//        brief-db-revisione-pagamenti): la filiale non si compila, il centro e'
//        obbligatorio, l'identita' e' ferma dopo la prima distinta, il canale
//        usato si ritira, e il PATCH porta solo cio' che cambia.
// Note: si monta il drawer vero; sono finti le API, l'emittente della sessione,
//       il guscio, le tendine e il calendario.
//
// Indice test:
//  1. modifica: il PATCH porta il solo campo cambiato
//  2. modifica senza cambiamenti: nessun PATCH
//  3. ritiro: il PATCH porta la sola data; cancellata, `null`
//  4. con delle distinte: tipo, conto, centro e PSP spenti, col motivo
//  5. senza distinte: i campi si cambiano
//  6. il motivo per cui oggi non si ritira si vede, e non su un ritirato
//  7. creazione: senza centro non si salva; nel payload niente filiale,
//     `attivo` o `obsoleto_dal`
//  8. da PSP a banca: il PSP esce col tipo
//  9. alla seconda apertura i conti si rileggono (il drawer e' un'istanza sola)
// 10. canale di un'azienda diversa da quella di sessione, col conto non piu'
//     agganciabile: il conto resta, e lo si dice
// 11. la risposta di un canale aperto prima non sovrascrive quello aperto dopo
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'
import InputText from 'primevue/inputtext'

const risposta = (data) => ({ data: { data } })
const getEnteIncasso = vi.fn()
const aggiornaEnteIncasso = vi.fn()
const creaEnteIncasso = vi.fn()
const listContiIncasso = vi.fn()
vi.mock('../api/pagamenti', () => ({
  getEnteIncasso: (...a) => getEnteIncasso(...a),
  aggiornaEnteIncasso: (...a) => aggiornaEnteIncasso(...a),
  creaEnteIncasso: (...a) => creaEnteIncasso(...a),
  listContiIncasso: (...a) => listContiIncasso(...a),
}))
vi.mock('../../core/composables/useEmittenteFiscaleField', () => ({
  useEmittenteFiscaleField: () => ({
    isAdminMode: ref(false), currentEmittente: ref({ soggettoRuoloId: 7, ragioneSociale: 'Azienda' }),
    opzioneSessione: ref(null), emittentiOptions: ref([]), emittentiError: ref(false), loadOptions: vi.fn(),
  }),
  formatEmittenteOptionLabel: (e) => e.codice,
}))

const { monta } = await import('../../../test/montaggio')
const { default: CanaleIncassoDrawer } = await import('./CanaleIncassoDrawer.vue')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: ['saveDisabled'],
  emits: ['save'],
  setup: (_, { slots }) => () => h('div', [slots.default?.()]),
})
const campoFinto = (name) => defineComponent({
  name,
  props: { modelValue: { type: null, default: null }, disabled: Boolean },
  emits: ['update:modelValue'],
  render: () => null,
})
const SelectFinto = campoFinto('SelectFinto')
const CentroFinto = campoFinto('CentroFinto')
const PspFinto = campoFinto('PspFinto')
const DatePickerFinto = campoFinto('DatePickerFinto')

const CANALE = {
  id: 4, codice: 'BNL', descrizione: 'Banca', tipo: 'BANCA', attivo: true, obsoleto_dal: null, ritirato: false,
  emittente_soggetto_ruolo_id: 7, centro_riscossione_id: 2, centro_descrizione: 'Banca',
  soggetto_ruolo_conto_bancario_id: 31, soggetto_ruolo_id: null, formato_flusso: null,
  bank_branch_id: 9, bank_branch_nome: 'Filiale 1', identita_ferma: false, can_ritira: true,
}

async function apri(dettaglio = {}, canaleId = 4) {
  getEnteIncasso.mockResolvedValue(risposta({ ente_incasso: { ...CANALE, ...dettaglio } }))
  const w = monta(CanaleIncassoDrawer, { visible: false, canaleId }, {
    global: {
      stubs: {
        AppDrawer: AppDrawerFinto, Select: SelectFinto, LookupSelect: CentroFinto,
        SoggettoRuoloLookup: PspFinto, DatePicker: DatePickerFinto,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
const salva = async (w) => { w.findComponent(AppDrawerFinto).vm.$emit('save'); await flushPromises() }
const metti = async (componente, valore) => { componente.vm.$emit('update:modelValue', valore); await flushPromises() }

describe('CanaleIncassoDrawer', () => {
  beforeEach(() => {
    for (const f of [getEnteIncasso, aggiornaEnteIncasso, creaEnteIncasso, listContiIncasso]) f.mockReset()
    listContiIncasso.mockResolvedValue(risposta({
      count: 1, results: [{ soggetto_ruolo_conto_bancario_id: 31, iban: 'IT1' }], nessun_conto_di_incasso: false,
    }))
    aggiornaEnteIncasso.mockResolvedValue(risposta({ ente_incasso: CANALE }))
    creaEnteIncasso.mockResolvedValue(risposta({ ente_incasso: CANALE }))
  })

  it('1. il PATCH porta il solo campo cambiato', async () => {
    const w = await apri()
    expect(w.text()).toContain('pagamenti.canali.filiale_del_conto')
    await w.findAllComponents(InputText)[1].setValue('Banca nuova')
    await salva(w)
    expect(aggiornaEnteIncasso).toHaveBeenCalledWith(4, { descrizione: 'Banca nuova' })
  })

  it('2. senza cambiamenti non parte niente', async () => {
    await salva(await apri())
    expect(aggiornaEnteIncasso).not.toHaveBeenCalled()
  })

  it.each([
    [null, new Date(2026, 11, 1), '2026-12-01'],
    ['2026-12-01', null, null],
  ])('3. ritiro da %s: il PATCH porta la sola data', async (prima, scelta, attesa) => {
    const w = await apri({ obsoleto_dal: prima, ritirato: prima != null })
    await metti(w.findComponent(DatePickerFinto), scelta)
    await salva(w)
    expect(aggiornaEnteIncasso).toHaveBeenCalledWith(4, { obsoleto_dal: attesa })
  })

  it.each([[true], [false]])('4-5. identita\' ferma = %s: tipo, conto, centro e PSP spenti', async (ferma) => {
    const w = await apri({ identita_ferma: ferma, tipo: 'PSP', soggetto_ruolo_id: 50 })
    const campi = [...w.findAllComponents(SelectFinto), w.findComponent(CentroFinto), w.findComponent(PspFinto)]
    expect(campi.map((c) => c.props('disabled'))).toEqual([ferma, ferma, ferma, ferma])
    expect(w.text().includes('pagamenti.canali.identita_ferma')).toBe(ferma)
  })

  it.each([[false, true], [true, false]])('6. ritirato = %s: il motivo si vede = %s', async (ritirato, siVede) => {
    const w = await apri({
      ritirato, can_ritira: false, can_ritira_reason: 'RITIRO_CON_DISTINTE_APERTE',
      can_ritira_reason_key: 'pagamenti.canali.ritiro.blocco.con_distinte_aperte', can_ritira_dettaglio: { distinte: 2 },
    })
    expect(w.text().includes('pagamenti.canali.ritiro.non_da_oggi')).toBe(siVede)
  })

  it('7. creazione: il centro e\' obbligatorio, e viaggia solo cio\' che la nascita ammette', async () => {
    const w = await apri({}, null)
    const [codice, descrizione] = w.findAllComponents(InputText)
    await codice.setValue('BNL')
    await descrizione.setValue('Banca')
    const [tipo, conto] = w.findAllComponents(SelectFinto)
    await metti(tipo, 'BANCA')
    await metti(conto, 31)
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
    await metti(w.findComponent(CentroFinto), 2)
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(false)
    await salva(w)
    expect(creaEnteIncasso).toHaveBeenCalledWith({
      codice: 'BNL', descrizione: 'Banca', tipo: 'BANCA', soggetto_ruolo_conto_bancario_id: 31,
      centro_riscossione_id: 2, soggetto_ruolo_id: null, formato_flusso: null,
    })
  })

  it('8. da PSP a banca: il PSP esce col tipo', async () => {
    const w = await apri({ tipo: 'PSP', soggetto_ruolo_id: 50 })
    await metti(w.findAllComponents(SelectFinto)[0], 'BANCA')
    await salva(w)
    expect(aggiornaEnteIncasso).toHaveBeenCalledWith(4, { tipo: 'BANCA', soggetto_ruolo_id: null })
  })

  it('9. alla seconda apertura i conti ci sono ancora', async () => {
    const w = await apri()
    await w.setProps({ visible: false })
    await w.setProps({ visible: true, canaleId: null })
    await flushPromises()
    expect(w.findAllComponents(SelectFinto)[1].props('disabled')).toBe(false)
  })

  it('10. il conto non piu\' agganciabile di un\'altra azienda resta, e lo si dice', async () => {
    const w = await apri({ emittente_soggetto_ruolo_id: 8, soggetto_ruolo_conto_bancario_id: 99 })
    expect(listContiIncasso).toHaveBeenLastCalledWith(8)
    expect(w.findAllComponents(SelectFinto)[1].props('modelValue')).toBe(99)
    expect(w.text()).toContain('pagamenti.canali.conto_fuori_elenco')
    await salva(w)
    expect(aggiornaEnteIncasso).not.toHaveBeenCalled()
  })

  it('11. vale la risposta dell\'ultimo canale aperto', async () => {
    const w = await apri()
    await w.setProps({ visible: false })
    let arriva
    getEnteIncasso.mockReturnValueOnce(new Promise((r) => { arriva = r }))
    await w.setProps({ visible: true, canaleId: 5 })
    await w.setProps({ visible: false })
    getEnteIncasso.mockResolvedValueOnce(risposta({ ente_incasso: { ...CANALE, id: 6, codice: 'SEI' } }))
    await w.setProps({ visible: true, canaleId: 6 })
    await flushPromises()
    arriva(risposta({ ente_incasso: { ...CANALE, id: 5, codice: 'CINQUE' } }))
    await flushPromises()
    expect(w.findAllComponents(InputText)[0].props('modelValue')).toBe('SEI')
  })
})
