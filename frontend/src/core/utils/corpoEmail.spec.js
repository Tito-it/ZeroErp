// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di `core/utils/corpoEmail.js`: il corpo della mail fra HTML
//        e testo semplice, col testo del template INVIO_DOCUMENTO com'e' nel
//        seed, l'escape di cio' che scrive l'operatore e il giro completo.
// ------------------------------------------------------------
import { describe, expect, it } from 'vitest'
import { htmlDaTesto, testoDaHtml } from './corpoEmail'

const TEMPLATE = '<p>Buongiorno,</p><p>in allegato Preventivo n. P-1 del {{documento_data}}, '
  + 'intestato a Rossi &amp; Figli.</p><p>Per qualsiasi chiarimento può rispondere a questa email.</p>'
  + '<p>Cordiali saluti,<br/>Mario Bianchi<br/>Acme S.r.l.</p>'

describe('testoDaHtml', () => {
  it('paragrafi a righe vuote, br ad a capo, entita\' decodificate', () => {
    expect(testoDaHtml(TEMPLATE)).toBe(
      'Buongiorno,\n\n'
      + 'in allegato Preventivo n. P-1 del {{documento_data}}, intestato a Rossi & Figli.\n\n'
      + 'Per qualsiasi chiarimento può rispondere a questa email.\n\n'
      + 'Cordiali saluti,\nMario Bianchi\nAcme S.r.l.',
    )
  })

  it('vuoto o null danno la stringa vuota; gli a capo del sorgente non contano', () => {
    expect(testoDaHtml(null)).toBe('')
    expect(testoDaHtml('')).toBe('')
    expect(testoDaHtml('<p>uno\n   due</p>')).toBe('uno due')
    expect(testoDaHtml('a &#39;b&#39; &#x41;')).toBe("a 'b' A")
  })

  // Il template lo scrive un amministratore: cio' che non e' testo non deve
  // arrivare nella textarea, e un'entita' impossibile non deve far cadere.
  it('style, script, head e commenti cadono col loro contenuto', () => {
    const html = '<head><title>Mail</title><style>p { color: red }</style></head>'
      + '<!-- nota --><p>Buongiorno</p><script>alert(1)</script>'
    expect(testoDaHtml(html)).toBe('Buongiorno')
  })

  it('un\'entita\' numerica fuori da Unicode resta com\'e\', senza sollevare', () => {
    expect(testoDaHtml('<p>a &#99999999999; b &#x110000; c &#65;</p>'))
      .toBe('a &#99999999999; b &#x110000; c A')
  })
})

describe('htmlDaTesto', () => {
  it('un <p> per paragrafo, <br/> per l\'a capo', () => {
    expect(htmlDaTesto('Ciao,\n\nriga uno\nriga due')).toBe('<p>Ciao,</p><p>riga uno<br/>riga due</p>')
  })

  it('quello che scrive l\'operatore e\' testo, non HTML', () => {
    expect(htmlDaTesto('a < b & "c" <script>')).toBe('<p>a &lt; b &amp; &quot;c&quot; &lt;script&gt;</p>')
  })

  it('vuoto e spazi danno la stringa vuota', () => {
    expect(htmlDaTesto('')).toBe('')
    expect(htmlDaTesto('  \n\n ')).toBe('')
    expect(htmlDaTesto(null)).toBe('')
  })

  it('il giro completo sul template restituisce lo stesso testo', () => {
    const testo = testoDaHtml(TEMPLATE)
    expect(testoDaHtml(htmlDaTesto(testo))).toBe(testo)
  })
})
