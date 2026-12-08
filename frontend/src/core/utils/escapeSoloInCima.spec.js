// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: La RETE sotto «ESC chiude solo l'overlay in cima» (2026-09-18). Fissa
//        le tre decisioni della regola pura: ingoia SOLO Escape, SOLO se c'e'
//        un dialog aperto, e lo fa con `stopImmediatePropagation` — che e'
//        l'unica primitiva che ferma anche i listener gia' registrati su
//        `document` (quelli di Drawer e Dialog di PrimeVue).
//        Fissa anche l'ESC da una tendina CHIUSA (2026-09-26): il Select di
//        PrimeVue lo fermerebbe sempre, e il drawer non si chiudeva.
// Note: `event` e `doc` sono oggetti finti con la sola superficie che la regola
//        tocca; i veli di dialog e drawer (2026-12-08) in un documento jsdom.
// ------------------------------------------------------------

import { describe, it, expect, vi } from 'vitest'

import { dialogDavanti, dialogInCima, escapeDaTendinaChiusa, escapeSoloInCima, installaEscapeSoloInCima } from './escapeSoloInCima'

const evento = (code) => ({ code, stopImmediatePropagation: vi.fn() })
const docCon = (conDialog) => ({ querySelectorAll: (sel) => (conDialog && sel === '.p-dialog-mask' ? [{ style: {} }] : []) })

// Un documento vero con i veli di dialog e drawer, nell'ordine dato. `z` lo
// z-index che PrimeVue scrive sul velo; `nascosto` = velo di una tab non attiva.
function docConVeli(...veli) {
  const doc = document.implementation.createHTMLDocument('')
  for (const { tipo, z = '', nascosto = false } of veli) {
    const v = doc.createElement('div')
    v.className = tipo === 'dialog' ? 'p-dialog-mask' : 'p-drawer-mask'
    v.style.zIndex = String(z)
    if (nascosto) v.style.display = 'none'
    doc.body.appendChild(v)
  }
  return doc
}

describe('escapeSoloInCima — la regola', () => {
  it('⭐ con un dialog aperto ESC viene ingoiato (i listener di PrimeVue non lo vedono)', () => {
    const e = evento('Escape')
    expect(escapeSoloInCima(e, docCon(true))).toBe(true)
    expect(e.stopImmediatePropagation).toHaveBeenCalledTimes(1)
  })

  it('senza dialog aperti non si tocca niente: il Drawer si chiude con ESC come sempre', () => {
    const e = evento('Escape')
    expect(escapeSoloInCima(e, docCon(false))).toBe(false)
    expect(e.stopImmediatePropagation).not.toHaveBeenCalled()
  })

  it('un tasto che non e\' Escape passa sempre, dialog o no', () => {
    const e = evento('Enter')
    expect(escapeSoloInCima(e, docCon(true))).toBe(false)
    expect(e.stopImmediatePropagation).not.toHaveBeenCalled()
  })
})

// ⭐ 2026-12-08 (collaudo del giro 4, Tid): dalla dialog dei passaggi di un
// ordine si apre l'offerta. La dialog resta aperta SOTTO il drawer, e non deve
// contare: tasti delle schede spenti ed ESC ingoiato, l'offerta non si chiudeva.
describe('dialogInCima / dialogDavanti — solo il dialog davanti a ogni drawer', () => {
  it('un dialog aperto da un drawer e\' davanti', () => {
    const doc = docConVeli({ tipo: 'drawer', z: 1101 }, { tipo: 'dialog', z: 1102 })
    expect(dialogInCima(doc)).toBe(doc.querySelector('.p-dialog-mask'))
    expect(dialogDavanti(doc)).toBe(true)
  })

  it('⭐ un dialog con un drawer aperto sopra non conta, ed ESC passa', () => {
    const doc = docConVeli({ tipo: 'drawer', z: 1101 }, { tipo: 'dialog', z: 1102 }, { tipo: 'drawer', z: 1103 })
    expect(dialogInCima(doc)).toBe(null)
    expect(dialogDavanti(doc)).toBe(false)
    expect(escapeSoloInCima(evento('Escape'), doc)).toBe(false)
  })

  it('conta lo z-index, non l\'ordine nel documento', () => {
    const doc = docConVeli({ tipo: 'dialog', z: 1104 }, { tipo: 'drawer', z: 1103 })
    expect(dialogDavanti(doc)).toBe(true)
  })

  it('a parita\' di z-index vince l\'ultimo nel documento', () => {
    expect(dialogDavanti(docConVeli({ tipo: 'drawer' }, { tipo: 'dialog' }))).toBe(true)
    expect(dialogDavanti(docConVeli({ tipo: 'dialog' }, { tipo: 'drawer' }))).toBe(false)
  })

  it('i veli nascosti (tab non attiva) non contano', () => {
    expect(dialogDavanti(docConVeli({ tipo: 'dialog', z: 1102, nascosto: true }))).toBe(false)
    const doc = docConVeli({ tipo: 'dialog', z: 1102 }, { tipo: 'drawer', z: 1103, nascosto: true })
    expect(dialogDavanti(doc)).toBe(true)
  })
})

describe('escapeDaTendinaChiusa — il Select che ferma ESC anche da chiuso', () => {
  // Il fuoco dentro una tendina: `aria-expanded` dice se e' aperta.
  function scenario({ aperta = false, dentroTendina = true } = {}) {
    const contenitore = { dispatchEvent: vi.fn() }
    const tendina = { parentElement: contenitore }
    const bersaglio = {
      closest: (sel) => (dentroTendina && sel === '.p-select' ? tendina : null),
      getAttribute: (a) => (a === 'aria-expanded' ? String(aperta) : null),
    }
    const e = { code: 'Escape', target: bersaglio, stopImmediatePropagation: vi.fn() }
    return { e, contenitore }
  }
  const crea = (init) => ({ copia: true, ...init })

  it('⭐ tendina chiusa: ESC si toglie al Select e riparte dal suo contenitore', () => {
    const { e, contenitore } = scenario()
    expect(escapeDaTendinaChiusa(e, crea)).toBe(true)
    expect(e.stopImmediatePropagation).toHaveBeenCalledTimes(1)
    expect(contenitore.dispatchEvent).toHaveBeenCalledWith(
      expect.objectContaining({ copia: true, code: 'Escape', bubbles: true }),
    )
  })

  it('tendina aperta: non si tocca, il primo ESC chiude la tendina', () => {
    const { e, contenitore } = scenario({ aperta: true })
    expect(escapeDaTendinaChiusa(e, crea)).toBe(false)
    expect(e.stopImmediatePropagation).not.toHaveBeenCalled()
    expect(contenitore.dispatchEvent).not.toHaveBeenCalled()
  })

  it('fuoco fuori da una tendina, o tasto diverso: non si tocca', () => {
    const fuori = scenario({ dentroTendina: false })
    expect(escapeDaTendinaChiusa(fuori.e, crea)).toBe(false)
    const invio = scenario()
    invio.e.code = 'Enter'
    expect(escapeDaTendinaChiusa(invio.e, crea)).toBe(false)
    expect(invio.contenitore.dispatchEvent).not.toHaveBeenCalled()
  })
})

describe('installaEscapeSoloInCima — l\'aggancio', () => {
  it('registra la regola in bubble e quella della tendina in capture, e le sgancia', () => {
    const add = vi.fn()
    const remove = vi.fn()
    const doc = { addEventListener: add, removeEventListener: remove, ...docCon(true) }
    const sgancia = installaEscapeSoloInCima(doc)
    expect(add).toHaveBeenCalledTimes(2)
    // ⚠️ Terzo argomento assente = bubble. In capture l'evento non arriverebbe
    //    al bersaglio, e un Select dentro il dialog non chiuderebbe la tendina.
    const [tipo, listener, opzioni] = add.mock.calls[0]
    expect(tipo).toBe('keydown')
    expect(opzioni).toBeUndefined()
    const e = evento('Escape')
    listener(e)
    expect(e.stopImmediatePropagation).toHaveBeenCalledTimes(1)
    // La tendina va in CAPTURE: deve arrivare prima del Select.
    const [, tendina, capture] = add.mock.calls[1]
    expect(capture).toBe(true)
    sgancia()
    expect(remove).toHaveBeenCalledWith('keydown', listener)
    expect(remove).toHaveBeenCalledWith('keydown', tendina, true)
  })
})
