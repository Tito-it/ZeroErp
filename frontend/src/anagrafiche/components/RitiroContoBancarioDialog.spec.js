// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `RitiroContoBancarioDialog` — il ritiro del conto del registro
//        (brief-db-ritiro-conto-bancario, R-BE-1).
//
// ⚠️ Il `<Dialog>` di PrimeVue qui e' un FINTO che rende slot e footer: si
//    prova il componente, non PrimeVue. Il client API e' finto: si prova CHE
//    COSA il dialog manda, non il backend.
//
// Indice test:
//   1) su un conto senza ritiro: niente «Riporta in uso», e «Ritira» manda
//      la data di oggi al conto (`conto_bancario_id`), non al legame
//   2) su un conto con la data: «Riporta in uso» manda `obsoleto_dal: null`
//      ed emette `saved`
//   3) un rifiuto del backend non emette `saved` e non chiude
//   4) a salvataggio in volo `AppDialog` riceve `loading` (ESC spento: il
//      dialog non si chiude sotto la risposta)
// ------------------------------------------------------------

import { describe, it, expect, beforeEach, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { setActivePinia, createPinia } from 'pinia'

vi.mock('../api/anagrafiche', () => ({ updateContoBancario: vi.fn() }))

import { updateContoBancario } from '../api/anagrafiche'
import { oggiAziendale, toDateString } from '../../core/utils/date'
import RitiroContoBancarioDialog from './RitiroContoBancarioDialog.vue'
import AppDialog from '../../core/components/AppDialog.vue'
import { monta } from '../../../test/montaggio'

const DialogFinto = defineComponent({
  name: 'DialogFinto',
  props: ['visible', 'header', 'pt'],
  emits: ['update:visible'],
  setup(props, { slots }) {
    return () =>
      h('div', { class: 'dialog-finto' }, [
        h('main', slots.default?.()),
        h('footer', slots.footer?.()),
      ])
  },
})

const MESSAGGI = {
  anagrafiche: { conti_bancari: {
    ritiro_titolo: 'Ritiro del conto', ritirato_dal: 'Ritirato dal', ritira: 'Ritira',
    riporta_in_uso: 'Riporta in uso', ritiro_avviso: 'avviso', ritiro_hint: 'hint',
    ritiro_salvato: 'Ritirato dal {data}', ritiro_tolto: 'Di nuovo in uso',
  } },
}

const CONTO = { id: 5, conto_bancario_id: 10, iban: 'IT60X0542811101000000123456', conto_obsoleto_dal: null }

// Si monta chiuso e si apre: il dialog prepara la data all'apertura.
async function apri(conto) {
  const w = monta(
    RitiroContoBancarioDialog,
    { visible: false, conto },
    { messages: MESSAGGI, global: { stubs: { Dialog: DialogFinto } } },
  )
  await w.setProps({ visible: true })
  return w
}

const pulsante = (w, testo) => w.find('footer').findAll('button').find((b) => b.text() === testo)

describe('RitiroContoBancarioDialog', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    updateContoBancario.mockReset()
  })

  it('1) «Ritira» manda la data di oggi al conto del registro', async () => {
    updateContoBancario.mockResolvedValue({ data: { data: { id: 10, ritirato: true } } })
    const w = await apri(CONTO)
    expect(pulsante(w, 'Riporta in uso')).toBeUndefined()
    await pulsante(w, 'Ritira').trigger('click')
    await flushPromises()
    expect(updateContoBancario).toHaveBeenCalledWith(10, { obsoleto_dal: toDateString(oggiAziendale()) })
    expect(w.emitted('saved')).toHaveLength(1)
  })

  it('2) «Riporta in uso» toglie la data', async () => {
    updateContoBancario.mockResolvedValue({ data: { data: { id: 10, ritirato: false } } })
    const w = await apri({ ...CONTO, conto_obsoleto_dal: '2026-11-01' })
    await pulsante(w, 'Riporta in uso').trigger('click')
    await flushPromises()
    expect(updateContoBancario).toHaveBeenCalledWith(10, { obsoleto_dal: null })
    expect(w.emitted('saved')).toHaveLength(1)
  })

  it('3) un rifiuto non emette saved e non chiude', async () => {
    updateContoBancario.mockRejectedValue({
      response: { status: 400, data: { error: { code: 'E_ANAG_VALIDAZIONE', message: 'no' } } },
    })
    const w = await apri(CONTO)
    await pulsante(w, 'Ritira').trigger('click')
    await flushPromises()
    expect(w.emitted('saved')).toBeUndefined()
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('4) a salvataggio in volo AppDialog e\' in loading', async () => {
    let rispondi
    updateContoBancario.mockReturnValue(new Promise((r) => { rispondi = r }))
    const w = await apri(CONTO)
    expect(w.findComponent(AppDialog).props('loading')).toBe(false)
    await pulsante(w, 'Ritira').trigger('click')
    await flushPromises()
    expect(w.findComponent(AppDialog).props('loading')).toBe(true)
    rispondi({ data: { data: { id: 10, ritirato: true } } })
    await flushPromises()
  })
})
