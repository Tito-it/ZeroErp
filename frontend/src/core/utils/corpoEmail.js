// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il corpo di una mail fra le sue due forme, HTML e testo semplice
//        (scelta di Tid del 2026-12-20, brief-db-email-documenti-stampati
//        §7-bis): l'operatore modifica un TESTO, ricavato dall'HTML del
//        template, e dal testo si riscrive l'HTML che parte. Funzioni pure.
// Note: ⭐ La forma che conta e' quella che l'operatore legge e scrive:
//       paragrafi separati da una riga vuota, a capo dentro il paragrafo. Il
//       resto della formattazione dell'HTML (grassetti, link) non sopravvive
//       al giro, ed e' la scelta: niente editor ricco.
//       ⛔ `htmlDaTesto` fa l'escape di tutto: il testo e' dell'operatore, e un
//       `<` scritto da lui e' un carattere, non un tag che parte nella mail.
// ------------------------------------------------------------

const CODICE_UNICODE_MAX = 0x10ffff

const ENTITA = { amp: '&', lt: '<', gt: '>', quot: '"', apos: "'", nbsp: ' ' }

// Scopo: le entita' HTML di un testo tornate caratteri (nominate comuni e
//        numeriche); una entita' sconosciuta resta com'e'.
function decodificaEntita(testo) {
  return testo.replace(/&(#x[0-9a-f]+|#\d+|[a-z]+);/gi, (intera, nome) => {
    if (nome[0] === '#') {
      const codice = nome[1] === 'x' || nome[1] === 'X'
        ? parseInt(nome.slice(2), 16)
        : parseInt(nome.slice(1), 10)
      // ⛔ Fuori dall'intervallo Unicode `fromCodePoint` SOLLEVA: l'HTML viene
      //    da un template che un amministratore scrive, e un `&#99999999;`
      //    non deve far cadere il drawer. Resta com'e', come un nome ignoto.
      return codice >= 0 && codice <= CODICE_UNICODE_MAX ? String.fromCodePoint(codice) : intera
    }
    return ENTITA[nome.toLowerCase()] ?? intera
  })
}

// Scopo: il testo che l'operatore modifica, dall'HTML della bozza. Un
//        paragrafo (`<p>`, `<div>`) diventa un blocco separato da una riga
//        vuota, `<br>` un a capo; gli altri tag cadono, le entita' tornano
//        caratteri; `<style>`, `<script>`, `<head>`, `<title>` e i commenti
//        cadono col loro contenuto. Vuoto o null → ''.
export function testoDaHtml(html) {
  if (!html) return ''
  const conAcapo = String(html)
    .replace(/\r\n?/g, '\n')
    // Gli a capo del sorgente HTML non sono a capo del testo.
    .replace(/\n/g, ' ')
    // Cio' che non e' testo della mail cade col suo contenuto: uno `<style>`
    // lasciato al solo taglio dei tag metterebbe le sue regole CSS nel testo
    // che l'operatore modifica, e da li' nella mail che parte.
    .replace(/<(style|script|head|title)\b[^>]*>[\s\S]*?<\/\1\s*>/gi, '')
    .replace(/<!--[\s\S]*?-->/g, '')
    .replace(/<br\s*\/?>/gi, '\n')
    .replace(/<\/(p|div|h[1-6]|li)\s*>/gi, '\n\n')
    .replace(/<[^>]*>/g, '')
  return decodificaEntita(conAcapo)
    .split('\n')
    .map((riga) => riga.replace(/[ \t]+/g, ' ').trim())
    .join('\n')
    .replace(/\n{3,}/g, '\n\n')
    .trim()
}

function escapeHtml(testo) {
  return testo
    .replace(/&/g, '&amp;')
    .replace(/</g, '&lt;')
    .replace(/>/g, '&gt;')
    .replace(/"/g, '&quot;')
}

// Scopo: l'HTML che parte, dal testo dell'operatore: un `<p>` per paragrafo
//        (blocchi separati da righe vuote), `<br/>` per l'a capo. Vuoto → ''.
export function htmlDaTesto(testo) {
  const pulito = String(testo ?? '').replace(/\r\n?/g, '\n').trim()
  if (!pulito) return ''
  return pulito
    .split(/\n\s*\n/)
    .map((paragrafo) => paragrafo.trim())
    .filter(Boolean)
    .map((paragrafo) => `<p>${paragrafo.split('\n').map((r) => escapeHtml(r.trim())).join('<br/>')}</p>`)
    .join('')
}
