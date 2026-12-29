// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del dialog di assegnazione, comune allo step e alla pratica.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) parte dai valori correnti e, al salvataggio, passa tutte e due le chiavi a `assegna`
2) cambiando reparto l'operatore si azzera: si salva `null`, che de-assegna
3) una scrittura rifiutata lascia il dialog aperto, senza `saved`
*/

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: (fn) => fn(), loading: false }),
}))
vi.mock('../../core/composables/useFotografiaDialog', () => ({
  useFotografiaDialog: () => ({ chiudiConConferma: (chiudi) => chiudi() }),
}))
vi.mock('../api/pratiche-api', () => ({
  fetchOperatoriReparto: vi.fn(async () => ({ data: { data: { results: [] } } })),
}))
const finto = (name) => ({
  default: defineComponent({ name, setup: (_, { slots }) => () => h('div', slots.default?.()) }),
})
vi.mock('../../core/components/AppDialog.vue', () => finto('AppDialog'))
vi.mock('../../core/components/LookupSelect.vue', () => finto('LookupSelect'))

const { default: AssegnazioneDialog } = await import('./AssegnazioneDialog.vue')

const assegna = vi.fn()

async function apri() {
  const vista = mount(AssegnazioneDialog, {
    props: { visible: false, assegna, successMessage: 'fatto', currentRisorsaId: 10, currentUnitaId: 9 },
    global: { stubs: { Select: { template: '<i />' } } },
  })
  await vista.setProps({ visible: true })
  await flushPromises()
  return vista
}
async function salva(vista) {
  vista.findComponent({ name: 'AppDialog' }).vm.$emit('save')
  await flushPromises()
}

describe('AssegnazioneDialog', () => {
  beforeEach(() => { assegna.mockReset().mockResolvedValue({ status: 'ok' }) })

  it('1) salva reparto e operatore correnti con la funzione del chiamante', async () => {
    const vista = await apri()
    await salva(vista)
    expect(assegna).toHaveBeenCalledWith({ unita_organizzativa_id: 9, risorsa_umana_id: 10 })
    expect(vista.emitted('saved')).toHaveLength(1)
    expect(vista.emitted('update:visible')).toEqual([[false]])
  })

  it('2) cambiando reparto l\'operatore si azzera', async () => {
    const vista = await apri()
    vista.findComponent({ name: 'LookupSelect' }).vm.$emit('update:modelValue', 4)
    await flushPromises()
    await salva(vista)
    expect(assegna).toHaveBeenCalledWith({ unita_organizzativa_id: 4, risorsa_umana_id: null })
  })

  it('3) un rifiuto lascia il dialog aperto', async () => {
    assegna.mockResolvedValue(null)
    const vista = await apri()
    await salva(vista)
    expect(vista.emitted('saved')).toBeUndefined()
    expect(vista.emitted('update:visible')).toBeUndefined()
  })
})
