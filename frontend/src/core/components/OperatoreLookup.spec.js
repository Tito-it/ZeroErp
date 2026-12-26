// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa che `OperatoreLookup` dice quando la scelta e' IN SOSPESO: un
//        testo scritto nel campo non e' un utente, e chi salva per l'utente
//        scelto deve saperlo (soglie personali, D-VS-8).
// Note: L'AutoComplete e' quello vero: e' lui che emette il testo mentre si
//       scrive e la riga quando si sceglie.
// Indice test:
//   1) si scrive: in sospeso, e il valore non cambia
//   2) si sceglie: la riga intera, e non piu' in sospeso
//   3) si svuota: valore nullo, e non piu' in sospeso
//   4) `con-risorsa-umana`: chi non ha una risorsa umana non si propone
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'

vi.mock('../apiCore', () => ({
  listOperatori: vi.fn(() => Promise.resolve({ data: { data: { results: [], count: 0 } } })),
}))

import { listOperatori } from '../apiCore'
import OperatoreLookup from './OperatoreLookup.vue'
import { monta } from '../../../test/montaggio'

const ROSSI = { auth_user_id: 8, username: 'rossi', _display: 'Rossi Mario · rossi' }

async function scritto() {
  const w = monta(OperatoreLookup, { modelValue: null })
  await w.find('input').setValue('bian')
  return w
}

describe('OperatoreLookup — la scelta in sospeso', () => {
  it('si scrive: in sospeso, e il valore non cambia', async () => {
    const w = await scritto()
    expect(w.emitted('update:inSospeso').at(-1)).toEqual([true])
    expect(w.emitted('update:modelValue')).toBeUndefined()
  })

  it("si sceglie: la riga intera, e non piu' in sospeso", async () => {
    const w = await scritto()
    const campo = w.findComponent({ name: 'AutoComplete' })
    campo.vm.onOptionSelect(new Event('click'), ROSSI)
    expect(w.emitted('update:modelValue').at(-1)).toEqual([ROSSI])
    expect(w.emitted('update:inSospeso').at(-1)).toEqual([false])
  })

  it("si svuota: valore nullo, e non piu' in sospeso", async () => {
    const w = await scritto()
    await w.find('input').setValue('')
    expect(w.emitted('update:modelValue').at(-1)).toEqual([null])
    expect(w.emitted('update:inSospeso').at(-1)).toEqual([false])
  })
})

describe('OperatoreLookup — chi si propone', () => {
  it.each([[false, ['rossi', 'servizio']], [true, ['rossi']]])('con-risorsa-umana=%s', async (conRisorsaUmana, attesi) => {
    listOperatori.mockResolvedValue({ data: { data: { count: 2, results: [
      { auth_user_id: 8, username: 'rossi', risorsa_umana_id: 80 },
      { auth_user_id: 9, username: 'servizio', risorsa_umana_id: null },
    ] } } })
    const w = monta(OperatoreLookup, { conRisorsaUmana })
    const campo = w.findComponent({ name: 'AutoComplete' })
    campo.vm.$emit('complete', { query: 'ros' })
    await vi.waitFor(() => expect(campo.props('suggestions').map((o) => o.username)).toEqual(attesi))
  })
})
