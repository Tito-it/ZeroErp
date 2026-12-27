// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'azienda di una specializzazione per azienda (`NascitaAziendaCampo`):
//        quella della riga in modifica, quella di lavoro in creazione.
//
// Indice test:
//  1. modifica: la ragione sociale del dettaglio, non l'azienda di lavoro
//  2. creazione per azienda: il campo dell'azienda di lavoro
//  3. chi non nasce per azienda: niente, ne' in creazione ne' in modifica
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'
import { ref } from 'vue'
import { mount } from '@vue/test-utils'

vi.mock('../../core/components/EmittenteFiscaleField.vue', async () => {
  const { defineComponent } = await import('vue')
  return {
    default: defineComponent({ name: 'EmittenteFiscaleField', props: ['modelValue'], render: () => null }),
  }
})

const { default: NascitaAziendaCampo } = await import('./NascitaAziendaCampo.vue')

function monta(perAzienda, dettaglio = null) {
  return mount(NascitaAziendaCampo, {
    props: { nascita: { perAzienda, azienda: ref(5) }, dettaglio, etichetta: 'Azienda' },
    global: { stubs: { InputText: { name: 'InputText', props: ['modelValue'], template: '<i />' } } },
  })
}

describe('NascitaAziendaCampo', () => {
  it('modifica: la ragione sociale del dettaglio', () => {
    const w = monta(true, { emittente_ragione_sociale: 'Azienda A' })
    expect(w.findComponent({ name: 'InputText' }).props('modelValue')).toBe('Azienda A')
    expect(w.findComponent({ name: 'EmittenteFiscaleField' }).exists()).toBe(false)
  })

  it('creazione per azienda: l\'azienda di lavoro', () => {
    const w = monta(true)
    expect(w.findComponent({ name: 'EmittenteFiscaleField' }).props('modelValue')).toBe(5)
  })

  it('chi non nasce per azienda: niente', () => {
    expect(monta(false).find('.form-field').exists()).toBe(false)
    expect(monta(false, { codice: 'V-1' }).find('.form-field').exists()).toBe(false)
  })
})
