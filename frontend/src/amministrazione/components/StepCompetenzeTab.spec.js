// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa quale id salva il tab delle competenze di uno step: la risorsa
//        umana dell'operatore scelto, non il suo utente.
// Indice test:
//   1) nuova: si sceglie un operatore, si salva la sua risorsa umana
//   2) modifica: il nome della riga si vede, e senza toccarlo si risalva uguale
//   3) un nome scritto e non scelto ferma il Salva
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { nextTick, ref } from 'vue'

const h = vi.hoisted(() => ({ coll: null }))
vi.mock('../composables/useStepFigliCollection', () => ({ useStepFigliCollection: () => h.coll }))
vi.mock('../stores/definizioneListeFiglie', () => ({ useStepCompetenzeListaStore: () => ({}) }))
vi.mock('./CollectionEditorPanel.vue', () => ({
  default: { name: 'CollectionEditorPanel', props: ['canSave'], emits: ['save'], template: '<div><slot name="form" /></div>' },
}))
vi.mock('../../core/components/LookupSelect.vue', () => ({
  default: { name: 'LookupSelect', props: ['modelValue'], emits: ['update:modelValue'], template: '<i />' },
}))
vi.mock('../../core/components/OperatoreLookup.vue', () => ({
  default: { name: 'OperatoreLookup', props: { modelValue: Object, conRisorsaUmana: Boolean }, emits: ['update:modelValue', 'update:inSospeso'], template: '<i />' },
}))

import StepCompetenzeTab from './StepCompetenzeTab.vue'
import { monta } from '../../../test/montaggio'

async function apri(modo, riga = null) {
  const w = monta(StepCompetenzeTab, { definizioneId: 1, stepId: 2 })
  h.coll.rigaInModifica.value = riga
  h.coll.formMode.value = modo
  await nextTick()
  return {
    pannello: w.findComponent({ name: 'CollectionEditorPanel' }),
    unita: w.findComponent({ name: 'LookupSelect' }),
    operatore: w.findComponent({ name: 'OperatoreLookup' }),
  }
}

describe('StepCompetenzeTab', () => {
  beforeEach(() => {
    h.coll = { campiErrati: ref([]), formMode: ref(null), rigaInModifica: ref(null), save: vi.fn(), toggleAttivo: vi.fn() }
  })

  it("nuova: si salva la risorsa umana dell'operatore scelto", async () => {
    const { pannello, unita, operatore } = await apri('create')
    expect(operatore.props('conRisorsaUmana')).toBe(true)
    unita.vm.$emit('update:modelValue', 5)
    await nextTick()
    expect(pannello.props('canSave')).toBe(false)
    operatore.vm.$emit('update:modelValue', { auth_user_id: 8, username: 'rossi', risorsa_umana_id: 80 })
    await nextTick()
    expect(pannello.props('canSave')).toBe(true)
    pannello.vm.$emit('save')
    expect(h.coll.save).toHaveBeenCalledWith({ unita_organizzativa_id: 5, risorsa_umana_id: 80, attivo: true })
  })

  it('modifica: il nome della riga, e senza toccarlo la stessa risorsa', async () => {
    const { pannello, operatore } = await apri('edit', {
      id: 1, unita_organizzativa_id: 5, risorsa_umana_id: 80, risorsa_umana_display: 'Rossi Mario', attivo: false,
    })
    expect(operatore.props('modelValue').denominazione).toBe('Rossi Mario')
    pannello.vm.$emit('save')
    expect(h.coll.save).toHaveBeenCalledWith({ unita_organizzativa_id: 5, risorsa_umana_id: 80, attivo: false })
  })

  it('un nome scritto e non scelto ferma il Salva', async () => {
    const { pannello, operatore } = await apri('edit', {
      id: 1, unita_organizzativa_id: 5, risorsa_umana_id: 80, risorsa_umana_display: 'Rossi Mario', attivo: true,
    })
    operatore.vm.$emit('update:inSospeso', true)
    await nextTick()
    expect(pannello.props('canSave')).toBe(false)
  })
})
