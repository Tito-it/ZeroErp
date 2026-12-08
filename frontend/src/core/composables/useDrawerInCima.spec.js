// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio della pila dei drawer di `useDrawerInCima`: esce solo il
//        drawer in cima, qualunque sia l'ordine di chiusura; uno smontato non
//        resta nella pila, uno sospeso (tab disattivata) non conta e ci
//        ritorna al suo posto.
// ------------------------------------------------------------
import { effectScope, nextTick, ref } from 'vue'
import { afterEach, describe, expect, it } from 'vitest'
import { drawerAperti, elementoDrawerInCima, useDrawerInCima } from './useDrawerInCima'

const scopi = []
function drawer(aperto = false, elemento = null) {
  const visibile = ref(aperto)
  const scope = effectScope()
  const api = scope.run(() => useDrawerInCima(() => visibile.value, elemento))
  scopi.push(scope)
  return { visibile, scope, ...api }
}

afterEach(() => {
  while (scopi.length) scopi.pop().stop()
})

describe('useDrawerInCima', () => {
  it('un drawer solo e\' in cima; chiuso, non e\' in pila', async () => {
    const a = drawer(true)
    expect(a.inCima.value).toBe(true)
    a.visibile.value = false
    await nextTick()
    expect(a.inCima.value).toBe(false)
    expect(drawerAperti()).toBe(0)
  })

  it('col figlio aperto il padre non e\' in cima; chiuso il figlio, torna', async () => {
    const padre = drawer(true)
    const figlio = drawer(false)
    figlio.visibile.value = true
    await nextTick()
    expect(figlio.inCima.value).toBe(true)
    expect(padre.inCima.value).toBe(false)
    figlio.visibile.value = false
    await nextTick()
    expect(padre.inCima.value).toBe(true)
  })

  it('durante l\'evento che chiude il figlio il padre resta sotto (pila aggiornata al ridisegno)', () => {
    const padre = drawer(true)
    const figlio = drawer(true)
    figlio.visibile.value = false
    // Nessun nextTick: e' l'istante dell'ESC, in cui il padre decide.
    expect(padre.inCima.value).toBe(false)
  })

  it('un drawer smontato aperto esce dalla pila', () => {
    const padre = drawer(true)
    const figlio = drawer(true)
    figlio.scope.stop()
    expect(padre.inCima.value).toBe(true)
    expect(drawerAperti()).toBe(1)
  })

  it('riaperto torna in cima senza duplicarsi', () => {
    const a = drawer(true)
    const b = drawer(true)
    a.esce()
    expect(b.inCima.value).toBe(true)
    a.entra()
    expect(a.inCima.value).toBe(true)
    a.entra()
    expect(drawerAperti()).toBe(2)
  })

  // ⭐ 2026-12-08 (collaudo del giro 4, Tid): la tab disattivata SOSPENDE i
  // suoi drawer, che restano in pila al loro posto.
  it('sospeso (tab disattivata) non conta; ripreso, torna dov\'era', () => {
    const a = drawer(true)
    const b = drawer(true)
    b.sospendi()
    expect(drawerAperti()).toBe(1)
    expect(a.inCima.value).toBe(true)
    b.riprendi()
    expect(b.inCima.value).toBe(true)
    expect(drawerAperti()).toBe(2)
  })

  it('⭐ una pila ripresa al contrario (Vue riattiva prima il figlio) resta nel suo ordine', () => {
    const ordine = drawer(true)
    const offerta = drawer(true)
    ordine.sospendi()
    offerta.sospendi()
    expect(drawerAperti()).toBe(0)
    offerta.riprendi()
    ordine.riprendi()
    expect(offerta.inCima.value).toBe(true)
    expect(ordine.inCima.value).toBe(false)
  })

  it('chiuso mentre e\' sospeso esce dalla pila, e riaperto e\' in cima', async () => {
    const a = drawer(true)
    const b = drawer(true)
    b.sospendi()
    b.visibile.value = false
    await nextTick()
    b.visibile.value = true
    await nextTick()
    expect(b.inCima.value).toBe(true)
    expect(a.inCima.value).toBe(false)
  })

  // ⭐ 2026-11-29: i tasti delle sezioni interne cercano il drawer davanti.
  it('l\'elemento e\' quello del drawer in cima; senza elemento, null', async () => {
    const elPadre = { nome: 'padre' }
    const padre = drawer(true, () => elPadre)
    expect(elementoDrawerInCima()).toBe(elPadre)
    const filtri = drawer(false)
    filtri.visibile.value = true
    await nextTick()
    expect(elementoDrawerInCima()).toBe(null)
    filtri.visibile.value = false
    await nextTick()
    expect(elementoDrawerInCima()).toBe(elPadre)
    padre.scope.stop()
    expect(elementoDrawerInCima()).toBe(null)
  })
})
