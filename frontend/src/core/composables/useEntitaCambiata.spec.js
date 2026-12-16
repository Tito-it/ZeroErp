// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di `useEntitaCambiata`: quali eventi fanno rileggere chi
//        mostra un record, e fino a quando.
// Note: il bus degli eventi e' quello vero.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) evento sul proprio record, o senza id: chiama
2) evento su un altro record o su un'altra entita': non chiama
3) il record mostrato cambia: vale quello di adesso, non quello del setup
4) smontato, smette di ascoltare
*/

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { mount } from '@vue/test-utils'
import { useEntitaCambiata } from './useEntitaCambiata'
import { useTabEvents } from './useTabEvents'

const { emitDataChanged } = useTabEvents()
const fn = vi.fn()
const Scheda = defineComponent({
  props: { id: { type: Number, default: null } },
  setup(props) {
    useEntitaCambiata('fattura', () => props.id, fn)
    return () => null
  },
})

let w
describe('useEntitaCambiata', () => {
  beforeEach(() => {
    fn.mockClear()
    w = mount(Scheda, { props: { id: 77 } })
  })
  afterEach(() => w.unmount())

  it('1) sul proprio record, e su un evento senza id', () => {
    emitDataChanged('fattura', 77)
    emitDataChanged('fattura', null)
    emitDataChanged('fattura')
    expect(fn).toHaveBeenCalledTimes(3)
  })

  it("2) non su un altro record, ne' su un'altra entita'", () => {
    emitDataChanged('fattura', 78)
    emitDataChanged('ddt', 77)
    emitDataChanged('ddt')
    expect(fn).not.toHaveBeenCalled()
  })

  it('3) segue il record mostrato adesso', async () => {
    await w.setProps({ id: 78 })
    emitDataChanged('fattura', 77)
    expect(fn).not.toHaveBeenCalled()
    emitDataChanged('fattura', 78)
    expect(fn).toHaveBeenCalledTimes(1)
  })

  it("4) smontato non ascolta piu'", () => {
    w.unmount()
    emitDataChanged('fattura', 77)
    expect(fn).not.toHaveBeenCalled()
  })
})
