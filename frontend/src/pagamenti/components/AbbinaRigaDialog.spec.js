// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del VERSO DELLA RATA nell'abbinamento: un residuo negativo
//        e' «da rimborsare» su una rata negativa (nota di credito, o fattura
//        col riporto di un credito piu' grande di lei) e «di troppo» su una
//        rata da incassare.
// Note: `RataSelect` e le etichette sono quelli veri: si guarda la frase che
//       legge l'operatore, non la prop.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) riga gia' abbinata a una nota di credito: il residuo e' «da rimborsare»
2) cambiando documento la frase segue il segno della rata, non la natura
*/

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({ t: (k) => k, te: () => true }),
}))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({ isSuperAdmin: false }) }))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), systemError: vi.fn(), errorConAzioni: vi.fn() }),
}))
vi.mock('../../core/bersagli', () => ({ estraiBersagli: () => [] }))
vi.mock('../../core/bersaglioGesto', () => ({ azioniDaBersagli: () => [] }))
vi.mock('../../core/composables/useFotografiaDialog', () => ({
  useFotografiaDialog: () => ({ chiudiConConferma: (chiudi) => chiudi() }),
}))

// Il residuo e' negativo su tutte: a cambiare e' il segno della RATA. La 102 e'
// una fattura incassata due volte, le altre sono a credito del cliente.
const rata = (fatturaId) => ({
  scadenza_id: 5, numero_rata: 1, data_scadenza: '2026-12-31',
  importo: fatturaId === 102 ? 20 : -20, residuo: -20,
})
vi.mock('../api/pagamenti', () => ({
  abbinaRiga: vi.fn(),
  forzaturaConMotivo: vi.fn(),
  listRateFattura: vi.fn(async (id) => ({ data: { data: { count: 1, results: [rata(id)] } } })),
}))

function stub(nome, props = []) {
  return defineComponent({
    name: nome,
    props,
    emits: ['update:modelValue', 'click', 'save', 'cancel', 'update:visible'],
    setup: (_p, { slots }) => () => h('div', [slots.default?.(), slots.footer?.()]),
  })
}
const STUBS = {
  AppDialog: stub('AppDialog', ['visible', 'saveDisabled']),
  Button: stub('Button'),
  Message: stub('Message'),
  Select: stub('Select', ['modelValue', 'options', 'optionLabel']),
  Tag: stub('Tag'),
  Textarea: stub('Textarea', ['modelValue']),
  FatturaLookup: stub('FatturaLookup', ['modelValue']),
}

const { default: Dialogo } = await import('./AbbinaRigaDialog.vue')
const { abbinaRiga } = await import('../api/pagamenti')

let w
// L'etichetta con cui la tendina mostra la rata caricata.
const etichetta = () => {
  const tendina = w.findComponent(STUBS.Select)
  return tendina.props('optionLabel')(tendina.props('options')[0])
}

describe('AbbinaRigaDialog — il residuo segue il verso della rata', () => {
  beforeEach(async () => {
    w = mount(Dialogo, {
      props: {
        visible: false,
        riga: {
          id: 7, importo: -20, fattura_id: 101, scadenza_id: 5, natura_doc_codice_interno: 'NOTA_CREDITO',
        },
      },
      global: { stubs: STUBS },
    })
    await w.setProps({ visible: true })
    await flushPromises()
  })
  afterEach(() => w.unmount())

  it('1) riga gia\' abbinata a una nota di credito: il residuo e\' «da rimborsare»', () => {
    expect(etichetta()).toContain('pagamenti.rata.da_rimborsare')
  })

  it('2) cambiando documento la frase segue il segno della rata, non la natura', async () => {
    const scegli = async (fattura) => {
      w.findComponent(STUBS.FatturaLookup).vm.$emit('update:modelValue', fattura)
      await flushPromises()
    }
    await scegli({ id: 102, natura_doc_codice_interno: 'FATTURA' })
    expect(etichetta()).toContain('pagamenti.rata.di_troppo')
    await scegli({ id: 104, natura_doc_codice_interno: 'FATTURA' })
    expect(etichetta()).toContain('pagamenti.rata.da_rimborsare')
    await scegli({ id: 103, natura_doc_codice_interno: 'NOTA_CREDITO' })
    expect(etichetta()).toContain('pagamenti.rata.da_rimborsare')
  })

  // ⭐ Una sospesa conserva la fattura come proposta: abbinarla a quella e' il
  //    gesto, non una ripetizione. Solo la gia' ABBINATA e' «invariata».
  it('3) stessa fattura e stessa rata: spento sull\'abbinata, acceso sulla sospesa', async () => {
    const riga = w.props('riga')
    const spento = () => w.findComponent(STUBS.AppDialog).props('saveDisabled')
    await w.setProps({ riga: { ...riga, stato_codice: 'ABBINATA' } })
    expect(spento()).toBe(true)
    await w.setProps({ riga: { ...riga, stato_codice: 'SOSPESA' } })
    expect(spento()).toBe(false)
  })

  it('4) il cliente non viaggia: lo scrive il database dalla fattura', async () => {
    abbinaRiga.mockResolvedValue({ data: { data: {} } })
    w.findComponent(STUBS.FatturaLookup).vm.$emit('update:modelValue', { id: 102, billing_account_id: 9 })
    await flushPromises()
    w.findComponent(STUBS.AppDialog).vm.$emit('save')
    await flushPromises()
    expect(abbinaRiga).toHaveBeenCalledTimes(1)
    expect(abbinaRiga.mock.calls[0][1]).not.toHaveProperty('billing_account_id')
    expect(abbinaRiga.mock.calls[0][1].fattura_id).toBe(102)
  })
})
