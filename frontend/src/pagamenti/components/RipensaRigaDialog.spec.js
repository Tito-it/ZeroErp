// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del DOPPIO TEMPO del ripensamento (R-V-2): la forzatura
//        resta scritta come dichiarazione dell'operatore, e deve andare sulla
//        SOLA destinazione che il database ha nominato senza spazio.
// Note: `useForzaturaConfermata` e `useApiHandler` sono quelli veri: si prova
//       la giuntura fra il 409, la lettura e il secondo invio.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) sul 409 chiede quali destinazioni, e forza solo quella nominata
2) elenco vuoto: ripete una volta senza forzare
3) elenco vuoto e ancora 409: si ferma col messaggio, senza forzare
4) elenco non letto: non offre di forzare
5) toccare le destinazioni fa decadere la domanda
6) un 409 nuovo alla conferma rilegge l'elenco, senza forzature
7) chiuso mentre legge: non ripete il verbo
8) destinazione aggiunta mentre il verbo e' in volo: non legge, non forza, e il rifiuto si vede
9) elenco vuoto e la ripetizione fallisce per un'altra ragione: si puo' riprovare
10) destinazione cambiata e rimessa mentre legge: la domanda decaduta non torna
11) la voce nomina il documento come il campo sopra, e il residuo segue la natura
12) il verso del residuo lo dice l'importo della rata; senza, la natura
*/

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, nextTick } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

const notifiche = { success: vi.fn(), error: vi.fn(), systemError: vi.fn(), errorConAzioni: vi.fn() }
const ripensaRighe = vi.fn()
const listRipensamentoFuoriCapienza = vi.fn()
// I parametri con cui si compone ogni voce «senza spazio».
const parametriVoce = []

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({
    t: (k, p) => { if (k === 'pagamenti.ripensa.senza_spazio_voce') parametriVoce.push(p); return k },
    te: () => true,
  }),
}))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({ isSuperAdmin: false }) }))
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => notifiche }))
vi.mock('../../core/bersagli', () => ({ estraiBersagli: () => [] }))
vi.mock('../../core/bersaglioGesto', () => ({ azioniDaBersagli: () => [] }))
vi.mock('../../core/composables/useFotografiaDialog', () => ({
  useFotografiaDialog: () => ({ chiudiConConferma: (chiudi) => chiudi() }),
}))
vi.mock('../api/pagamenti', () => ({
  forzaturaConMotivo: (motivo) => ({ forzata: true, motivo_forzatura: motivo }),
  ripensaRighe: (...a) => ripensaRighe(...a),
  listRipensamentoFuoriCapienza: (...a) => listRipensamentoFuoriCapienza(...a),
}))

function stub(nome, props = [], emits = []) {
  return defineComponent({
    name: nome,
    props,
    emits: ['update:modelValue', 'click', 'save', 'cancel', 'update:visible', ...emits],
    setup: (_p, { slots }) => () => h('div', [slots.default?.(), slots.footer?.()]),
  })
}
const STUBS = {
  AppDialog: stub('AppDialog', ['visible', 'saveDisabled', 'loading']),
  Button: stub('Button', ['label']),
  DatePicker: stub('DatePicker', ['modelValue']),
  InputNumber: stub('InputNumber', ['modelValue']),
  Message: stub('Message'),
  Select: stub('Select', ['modelValue']),
  Tag: stub('Tag'),
  Textarea: stub('Textarea', ['modelValue']),
  FatturaLookup: stub('FatturaLookup', ['modelValue']),
  RataSelect: stub('RataSelect', ['modelValue', 'fatturaId', 'naturaDocCodice']),
}

const { default: Dialogo } = await import('./RipensaRigaDialog.vue')

const ok = (data) => ({ data: { data } })
const rifiuto = (message) => Object.assign(new Error('409'), {
  response: { status: 409, data: { error: { code: 'E_PROVA', message, ui_action: 'confirm_and_retry' } } },
})
const senzaSpazio = (...posizioni) => ok({
  count: posizioni.length,
  results: posizioni.map((posizione) => ({
    contabile_riga_id: 7, posizione, fattura_id: 100 + posizione, scadenza_id: 1,
    numero_rata: 1, data_scadenza: '2026-12-31', residuo: 0, importo: 40,
  })),
})
const FATTA = ok({ esito: { distinta_codice: 'CNT-1' }, distinta: {} })

let w
const pulsante = (label) => w.findAllComponents(STUBS.Button).find((b) => b.props('label') === label)
const clicca = async (label) => { pulsante(label).vm.$emit('click'); await flushPromises() }
const destinazioniInviate = (n) => ripensaRighe.mock.calls[n][1].ripensamenti[0].destinazioni

// Due destinazioni FATTURA, 60 e 40, e il motivo del ripensamento.
async function apriEInvia(fatture = [{ id: 101 }, { id: 102 }]) {
  w = mount(Dialogo, {
    props: { visible: false, riga: { id: 7, importo: 100 }, contabileId: 3 },
    global: { stubs: STUBS },
  })
  await w.setProps({ visible: true })
  w.findComponent(STUBS.InputNumber).vm.$emit('update:modelValue', 60)
  await nextTick()
  await clicca('pagamenti.ripensa.aggiungi')
  w.findAllComponents(STUBS.FatturaLookup).forEach((f, i) => f.vm.$emit('update:modelValue', fatture[i]))
  w.findComponent(STUBS.Textarea).vm.$emit('update:modelValue', 'sbagliata')
  await nextTick()
  w.findComponent(STUBS.AppDialog).vm.$emit('save')
  await flushPromises()
}

describe('RipensaRigaDialog — si forza la sola destinazione senza spazio', () => {
  beforeEach(() => {
    ripensaRighe.mockReset()
    listRipensamentoFuoriCapienza.mockReset()
    parametriVoce.length = 0
    Object.values(notifiche).forEach((f) => f.mockClear())
  })
  afterEach(() => w.unmount())

  it('1) sul 409 chiede quali destinazioni, e forza solo quella nominata', async () => {
    ripensaRighe.mockRejectedValueOnce(rifiuto('non ci sta')).mockResolvedValueOnce(FATTA)
    listRipensamentoFuoriCapienza.mockResolvedValueOnce(senzaSpazio(2))
    await apriEInvia()
    expect(destinazioniInviate(0).some((d) => 'forzata' in d)).toBe(false)
    expect(listRipensamentoFuoriCapienza).toHaveBeenCalledWith(3, ripensaRighe.mock.calls[0][1].ripensamenti)

    await clicca('pagamenti.abbina.forza')
    const [prima, seconda] = destinazioniInviate(1)
    expect(prima).toEqual({ tipo: 'FATTURA', importo: 60, fattura_id: 101 })
    expect(seconda).toEqual({
      tipo: 'FATTURA', importo: 40, fattura_id: 102, forzata: true, motivo_forzatura: null,
    })
    expect(w.emitted('ripensata')).toHaveLength(1)
  })

  it('1-bis) la destinazione senza rata e\' nominata sul documento', async () => {
    ripensaRighe.mockRejectedValueOnce(rifiuto('non ci sta'))
    const risposta = senzaSpazio(2)
    Object.assign(risposta.data.data.results[0], { scadenza_id: null, numero_rata: null, data_scadenza: null })
    listRipensamentoFuoriCapienza.mockResolvedValueOnce(risposta)
    await apriEInvia()
    expect(parametriVoce.at(-1).rata).toContain('pagamenti.rata.sul_documento')
    expect(pulsante('pagamenti.abbina.forza')).toBeDefined()
  })

  it('2) elenco vuoto: ripete una volta senza forzare', async () => {
    ripensaRighe.mockRejectedValueOnce(rifiuto('non ci sta')).mockResolvedValueOnce(FATTA)
    listRipensamentoFuoriCapienza.mockResolvedValueOnce(senzaSpazio())
    await apriEInvia()
    expect(ripensaRighe).toHaveBeenCalledTimes(2)
    expect(destinazioniInviate(1)).toEqual(destinazioniInviate(0))
    expect(w.emitted('ripensata')).toHaveLength(1)
  })

  it('3) elenco vuoto e ancora 409: si ferma col messaggio, senza forzare', async () => {
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    listRipensamentoFuoriCapienza.mockResolvedValue(senzaSpazio())
    await apriEInvia()
    expect(ripensaRighe).toHaveBeenCalledTimes(2)
    expect(notifiche.error).toHaveBeenCalledWith('non ci sta')
    expect(pulsante('pagamenti.abbina.forza')).toBeUndefined()
    expect(w.findComponent(STUBS.AppDialog).props('saveDisabled')).toBe(false)
  })

  it('4) elenco non letto: non offre di forzare', async () => {
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    listRipensamentoFuoriCapienza.mockRejectedValue(new Error('rete'))
    await apriEInvia()
    expect(ripensaRighe).toHaveBeenCalledTimes(1)
    expect(notifiche.systemError).toHaveBeenCalledTimes(1)
    expect(pulsante('pagamenti.abbina.forza')).toBeUndefined()
    expect(w.findComponent(STUBS.AppDialog).props('saveDisabled')).toBe(false)
  })

  it('5) toccare le destinazioni fa decadere la domanda', async () => {
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    listRipensamentoFuoriCapienza.mockResolvedValue(senzaSpazio(2))
    await apriEInvia()
    expect(pulsante('pagamenti.abbina.forza')).toBeDefined()
    await clicca('pagamenti.ripensa.togli')
    expect(pulsante('pagamenti.abbina.forza')).toBeUndefined()
    expect(w.findComponent(STUBS.AppDialog).props('saveDisabled')).toBe(false)
  })

  it('6) un 409 nuovo alla conferma rilegge l\'elenco, senza forzature', async () => {
    ripensaRighe
      .mockRejectedValueOnce(rifiuto('la seconda'))
      .mockRejectedValueOnce(rifiuto('la prima'))
      .mockResolvedValueOnce(FATTA)
    listRipensamentoFuoriCapienza
      .mockResolvedValueOnce(senzaSpazio(2))
      .mockResolvedValueOnce(senzaSpazio(1))
    await apriEInvia()
    await clicca('pagamenti.abbina.forza')
    expect(listRipensamentoFuoriCapienza.mock.calls[1]).toEqual(listRipensamentoFuoriCapienza.mock.calls[0])
    await clicca('pagamenti.abbina.forza')
    expect(destinazioniInviate(2).map((d) => d.forzata === true)).toEqual([true, false])
  })

  it('7) chiuso mentre legge: non ripete il verbo', async () => {
    let rispondi
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    listRipensamentoFuoriCapienza.mockReturnValue(new Promise((r) => { rispondi = r }))
    await apriEInvia()
    await w.setProps({ visible: false })
    rispondi(senzaSpazio())
    await flushPromises()
    expect(ripensaRighe).toHaveBeenCalledTimes(1)
  })

  it('8) destinazione aggiunta mentre il verbo e\' in volo: non legge, non forza, e il rifiuto si vede', async () => {
    let rifiuta
    ripensaRighe.mockReturnValue(new Promise((_r, no) => { rifiuta = no }))
    await apriEInvia()
    await clicca('pagamenti.ripensa.aggiungi')
    rifiuta(rifiuto('non ci sta'))
    await flushPromises()
    expect(listRipensamentoFuoriCapienza).not.toHaveBeenCalled()
    expect(pulsante('pagamenti.abbina.forza')).toBeUndefined()
    expect(notifiche.error).toHaveBeenCalledWith('non ci sta')
  })

  it('9) elenco vuoto e la ripetizione fallisce per un\'altra ragione: si puo\' riprovare', async () => {
    ripensaRighe.mockRejectedValueOnce(rifiuto('non ci sta')).mockRejectedValueOnce(new Error('rete'))
    listRipensamentoFuoriCapienza.mockResolvedValueOnce(senzaSpazio())
    await apriEInvia()
    expect(ripensaRighe).toHaveBeenCalledTimes(2)
    expect(notifiche.systemError).toHaveBeenCalledTimes(1)
    expect(w.findComponent(STUBS.AppDialog).props('saveDisabled')).toBe(false)
  })

  it('10) destinazione cambiata e rimessa mentre legge: la domanda decaduta non torna', async () => {
    let rispondi
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    listRipensamentoFuoriCapienza.mockReturnValue(new Promise((r) => { rispondi = r }))
    await apriEInvia()
    const importo = w.findComponent(STUBS.InputNumber)
    importo.vm.$emit('update:modelValue', 50)
    await nextTick()
    importo.vm.$emit('update:modelValue', 60)
    await nextTick()
    rispondi(senzaSpazio(2))
    await flushPromises()
    expect(pulsante('pagamenti.abbina.forza')).toBeUndefined()
    expect(notifiche.error).toHaveBeenCalledWith('non ci sta')
  })

  it('11) la voce nomina il documento come il campo sopra, e il residuo segue la natura', async () => {
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    listRipensamentoFuoriCapienza.mockResolvedValue(senzaSpazio(1, 2))
    await apriEInvia([
      { id: 101, numero: 1234, numero_documento: '1234 - R1', natura_doc_codice_interno: 'NOTA_CREDITO' },
      { id: 102, numero: null, numero_documento: null },
    ])
    expect(parametriVoce.map((p) => p.fattura)).toEqual(['1234 - R1', 'fattura_lookup.senza_numero'])
    expect(w.findAllComponents(STUBS.RataSelect).map((r) => r.props('naturaDocCodice')))
      .toEqual(['NOTA_CREDITO', null])
  })

  it('12) il verso del residuo lo dice l\'importo della rata; senza, la natura', async () => {
    const voce = (posizione, resto) => ({
      contabile_riga_id: 7, posizione, fattura_id: 100 + posizione, importo: 40, residuo: -20, ...resto,
    })
    ripensaRighe.mockRejectedValue(rifiuto('non ci sta'))
    // Una FATTURA con la rata negativa (il riporto di un credito piu' grande), e
    // una nota di credito imputata sul documento intero: nessuna rata.
    listRipensamentoFuoriCapienza.mockResolvedValue(ok({
      count: 2,
      results: [
        voce(1, { scadenza_id: 1, numero_rata: 1, data_scadenza: '2026-12-31', importo_rata: -50 }),
        voce(2, { scadenza_id: null, numero_rata: null, data_scadenza: null, importo_rata: null }),
      ],
    }))
    await apriEInvia([
      { id: 101, natura_doc_codice_interno: 'FATTURA' },
      { id: 102, natura_doc_codice_interno: 'NOTA_CREDITO' },
    ])
    expect(parametriVoce).toHaveLength(2)
    for (const { rata } of parametriVoce) expect(rata).toContain('pagamenti.rata.da_rimborsare')
  })
})
