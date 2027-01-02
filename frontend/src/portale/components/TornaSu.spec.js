// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Torna su» dell'area clienti.
//
// Indice test:
//   1) non c'e' finche' la cima e' a meno di una schermata; poi compare, e
//      tornando su sparisce
//   2) il clic riporta la pagina in cima, senza scorrimento per chi ha chiesto
//      meno movimento
//   3) con una barra in basso sta sopra di lei
//   4) smontato, non ascolta piu' la pagina
// ------------------------------------------------------------
import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { nextTick } from 'vue'
import { monta } from '../../../test/montaggio'
import TornaSu from './TornaSu.vue'

async function scorriA(altezza) {
  Object.defineProperty(window, 'scrollY', { value: altezza, configurable: true })
  window.dispatchEvent(new Event('scroll'))
  await nextTick()
}

describe('TornaSu', () => {
  beforeEach(() => {
    Object.defineProperty(window, 'innerHeight', { value: 800, configurable: true })
    Object.defineProperty(window, 'scrollY', { value: 0, configurable: true })
    window.scrollTo = vi.fn()
  })
  afterEach(() => vi.restoreAllMocks())

  it('1) compare oltre una schermata, e tornando su sparisce', async () => {
    const w = monta(TornaSu)
    expect(w.find('button').exists()).toBe(false)
    await scorriA(800)
    expect(w.find('button').exists()).toBe(false)
    await scorriA(801)
    expect(w.find('button').attributes('aria-label')).toBe('portale.area.torna_su')
    await scorriA(0)
    expect(w.find('button').exists()).toBe(false)
  })

  it('2) il clic riporta in cima', async () => {
    const w = monta(TornaSu)
    await scorriA(2000)
    await w.find('button').trigger('click')
    expect(window.scrollTo).toHaveBeenLastCalledWith({ top: 0, behavior: 'smooth' })
    vi.spyOn(window, 'matchMedia').mockReturnValue({ matches: true })
    await w.find('button').trigger('click')
    expect(window.scrollTo).toHaveBeenLastCalledWith({ top: 0, behavior: 'auto' })
  })

  it('3) con una barra in basso sta sopra di lei', async () => {
    const w = monta(TornaSu, { sopraBarra: true })
    await scorriA(2000)
    expect(w.find('button').classes()).toContain('torna-su--sopra-barra')
    const senza = monta(TornaSu)
    await scorriA(2000)
    expect(senza.find('button').classes()).not.toContain('torna-su--sopra-barra')
  })

  it('4) smontato, non ascolta piu\' la pagina', async () => {
    const toglie = vi.spyOn(window, 'removeEventListener')
    monta(TornaSu).unmount()
    expect(toglie).toHaveBeenCalledWith('scroll', expect.any(Function))
  })
})
