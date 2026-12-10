// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La POSIZIONE di una nota e la nota nata su una riga (§7 riga 3 di
//        brief-db-righe-documento-posizione-descrizione-note, 2026-12-09):
//        con `scegliePosizione` il form offre le posizioni dell'aggancio
//        (di riga: sotto, sopra; di testata: intestazione, sezione, piede) e
//        le manda; con `rigaIniziale` la nota nuova nasce su quella riga,
//        sotto, e il select della riga non c'e'. Senza `scegliePosizione` la
//        posizione non si manda: la decide il BE, com'era.
// Note: ⚠️ Si monta il form VERO; si fingono le API dei parametri e il lookup
//       (`LookupSelect`), che hanno i loro spec.
//
// Indice test:
//  1) da «Note della riga»: niente select della riga; payload con la riga e AFTER
//  2) le posizioni seguono l'aggancio: di testata tre, di riga due; si manda la scelta
//  3) in modifica: la posizione della nota, e la riga non si manda
//  4) senza `scegliePosizione` niente select e niente posizione nel payload
// ------------------------------------------------------------
import { describe, it, expect, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import Select from 'primevue/select'
import FormFooter from './FormFooter.vue'

import NotaForm from './NotaForm.vue'
import { monta } from '../../../test/montaggio'

vi.mock('../apiCore', () => ({
  fetchParameterDefaults: vi.fn(async () => ({ data: { data: {} } })),
  lookupCodici: vi.fn(async () => ({ data: { data: { results: [] } } })),
}))

const LookupSelectFinto = { name: 'LookupSelect', props: ['modelValue'], emits: ['update:modelValue'], template: '<div />' }

function apiClientFinto() {
  return {
    createNota: vi.fn(async () => ({ data: { data: { id: 1 } } })),
    updateNota: vi.fn(async () => ({ data: { data: { id: 1 } } })),
  }
}

async function montaForm(props) {
  const apiClient = apiClientFinto()
  const wrapper = monta(NotaForm, { apiClient, ...props }, {
    global: { stubs: { LookupSelect: LookupSelectFinto } },
  })
  await flushPromises()
  return { wrapper, apiClient }
}

// Il select della posizione e' l'unico `Select` del form quando la riga non si
// sceglie; altrimenti il secondo.
const selectPosizione = (w) => w.findAllComponents(Select).at(-1)
const valoriPosizione = (w) => selectPosizione(w).props('options').map((o) => o.value)

// Testo e stile, i due obbligatori, poi «Salva».
async function compilaESalva(wrapper) {
  await wrapper.find('textarea').setValue('una nota')
  wrapper.findComponent({ name: 'LookupSelect' }).vm.$emit('update:modelValue', 4)
  await flushPromises()
  wrapper.findComponent(FormFooter).vm.$emit('save')
  await flushPromises()
}

describe('NotaForm — posizione e riga', () => {
  it('1) da «Note della riga»: niente select della riga; payload con la riga e AFTER', async () => {
    const { wrapper, apiClient } = await montaForm({
      supportsRiga: true, righeOptions: [{ value: 21, label: 'A — riga' }],
      scegliePosizione: true, rigaIniziale: 21,
    })
    expect(wrapper.findAllComponents(Select)).toHaveLength(1)
    expect(valoriPosizione(wrapper)).toEqual(['AFTER', 'BEFORE'])
    await compilaESalva(wrapper)
    expect(apiClient.createNota).toHaveBeenCalledTimes(1)
    expect(apiClient.createNota.mock.calls[0][0]).toMatchObject({ target_riga_id: 21, posizione: 'AFTER' })
  })

  it('2) le posizioni seguono l\'aggancio; si manda la scelta', async () => {
    const { wrapper, apiClient } = await montaForm({
      supportsRiga: true, righeOptions: [{ value: 21, label: 'A — riga' }], scegliePosizione: true,
    })
    expect(valoriPosizione(wrapper)).toEqual(['HEADER', 'SEZIONE', 'FOOTER'])
    // Scelta la riga, le posizioni diventano quelle di riga e la scelta torna al default.
    selectPosizione(wrapper).vm.$emit('update:modelValue', 'FOOTER')
    wrapper.findAllComponents(Select).at(0).vm.$emit('update:modelValue', 21)
    await flushPromises()
    expect(valoriPosizione(wrapper)).toEqual(['AFTER', 'BEFORE'])
    selectPosizione(wrapper).vm.$emit('update:modelValue', 'BEFORE')
    await compilaESalva(wrapper)
    expect(apiClient.createNota.mock.calls[0][0]).toMatchObject({ target_riga_id: 21, posizione: 'BEFORE' })
  })

  it('3) in modifica: la posizione della nota, e la riga non si manda', async () => {
    const nota = {
      id: 9, testo_md: 'gia\' scritta', id_stile: 4, id_lingua: null,
      target_riga_id: 21, posizione: 'BEFORE', in_stampa: false,
    }
    const { wrapper, apiClient } = await montaForm({ riga: nota, supportsRiga: true, scegliePosizione: true })
    expect(selectPosizione(wrapper).props('modelValue')).toBe('BEFORE')
    wrapper.findComponent(FormFooter).vm.$emit('save')
    await flushPromises()
    const [id, payload] = apiClient.updateNota.mock.calls[0]
    expect(id).toBe(9)
    expect(payload).toMatchObject({ posizione: 'BEFORE', in_stampa: false })
    expect(payload).not.toHaveProperty('target_riga_id')
  })

  it('4) senza `scegliePosizione` niente select e niente posizione nel payload', async () => {
    const { wrapper, apiClient } = await montaForm({})
    expect(wrapper.findAllComponents(Select)).toHaveLength(0)
    await compilaESalva(wrapper)
    expect(apiClient.createNota.mock.calls[0][0]).not.toHaveProperty('posizione')
  })
})
