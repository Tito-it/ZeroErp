// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript (Node, standalone — nessuna dipendenza oltre a quelle dell'app)
// Scopo: Genera le tabelle dei TASTI e delle ICONE della pagina «Usare
//        ZeroErp - UI» (`docs/it/uso/interfaccia.md`) dalla guida rapida
//        dell'app (`src/core/guidaRapida.js`), la stessa che legge il
//        pannello «Guida rapida». Le frasi vengono da `src/locales/it.json`,
//        i disegni delle icone dagli SVG di PrimeIcons installati: la pagina
//        mostra lo stesso disegno che l'operatore vede a video, e segue il
//        tema chiaro o scuro della documentazione (`fill="currentColor"`).
//        Riscrive solo il testo fra i marcatori
//          <!-- INIZIO GENERATO: <nome> --> … <!-- FINE GENERATO: <nome> -->
//        il resto della pagina si scrive a mano.
//   Uso (da qualunque cartella):
//     node frontend/scripts/gen-doc-interfaccia.mjs           # rigenera
//     node frontend/scripts/gen-doc-interfaccia.mjs --check   # verifica, senza scrivere
//   Exit code 1 con --check se la pagina non è allineata: un tasto cambiato
//   nel codice e non nella pagina è una pagina che mente. Gira nel pre-commit
//   (`check-doc-interfaccia`) e in `npm run guards`.
// ⚠️ I moduli dell'app si importano senza estensione (risoluzione di Vite):
//    un hook di risoluzione aggiunge `.js` agli import relativi che ne sono
//    privi, così il generatore legge gli STESSI moduli dell'app.
// ------------------------------------------------------------
import { readFileSync, writeFileSync, existsSync } from 'node:fs'
import { fileURLToPath, pathToFileURL } from 'node:url'
import { dirname, resolve } from 'node:path'
import { registerHooks } from 'node:module'

const QUI = dirname(fileURLToPath(import.meta.url))
const FRONTEND = resolve(QUI, '..')
const PAGINA = resolve(FRONTEND, '..', 'docs', 'it', 'uso', 'interfaccia.md')
const SVG = resolve(FRONTEND, 'node_modules', 'primeicons', 'raw-svg')
const CHECK = process.argv.includes('--check')

registerHooks({
  resolve(specifier, context, nextResolve) {
    const relativo = specifier.startsWith('./') || specifier.startsWith('../')
    if (relativo && !/\.[a-z]+$/i.test(specifier)) {
      try {
        return nextResolve(`${specifier}.js`, context)
      } catch {
        // non è un file .js: si lascia decidere alla risoluzione normale
      }
    }
    return nextResolve(specifier, context)
  },
})

const importa = (percorso) => import(pathToFileURL(resolve(FRONTEND, percorso)).href)
const { GUIDA_SCORCIATOIE, GUIDA_ICONE, chiaveGruppo, chiaveScorciatoia, chiaveIcona } =
  await importa('src/core/guidaRapida.js')
const { nomeTasto } = await importa('src/core/utils/scorciatoie.js')

const it = JSON.parse(readFileSync(resolve(FRONTEND, 'src', 'locales', 'it.json'), 'utf8'))
const cerca = (chiave) => chiave.split('.').reduce((o, pezzo) => o?.[pezzo], it)
const te = (chiave) => typeof cerca(chiave) === 'string'
function t(chiave) {
  const valore = cerca(chiave)
  if (typeof valore !== 'string') throw new Error(`chiave assente in it.json: ${chiave}`)
  return valore
}

// Una cella di tabella markdown non tollera la barra verticale.
const cella = (testo) => testo.replaceAll('|', '\\|')

// Il contenuto di un glifo PrimeIcons (`trash`), senza il tag <svg> esterno e
// senza gli `id` (lo stesso glifo può comparire due volte nella pagina).
// ⚠️ Su una riga sola: una parte dei file ha il prologo XML e va a capo, e un
//    a capo dentro una cella spezza la tabella markdown (la riga resta vuota).
function glifo(nome) {
  const file = resolve(SVG, `${nome}.svg`)
  if (!existsSync(file)) throw new Error(`SVG assente per pi-${nome}: ${file}`)
  return readFileSync(file, 'utf8')
    .replace(/<\?xml[^>]*\?>/, '')
    .replace(/\s*\n\s*/g, ' ')
    .trim()
    .replace(/^<svg[^>]*>/, '')
    .replace(/<\/svg>$/, '')
    .replace(/\s+id="[^"]*"/g, '')
}

// Lato in pixel di 1rem nella pagina: un'icona semplice è un quadrato di 1rem.
const LATO = 22

// Le icone COMPOSTE (`app-nav-icon app-nav-icon-<nome>`, frontend-standards
// §«Iconografia di dominio») sono due glifi del font sovrapposti da main.css:
// `::before` è la base, `::after` il segno piccolo, con `top`/`left`/
// `font-size` in rem e, a volte, un `clip-path` che ritaglia la base. Si
// leggono da main.css le stesse regole e si ricompone lo stesso disegno in SVG.
const MAIN_CSS = readFileSync(resolve(FRONTEND, 'src', 'assets', 'main.css'), 'utf8')
  .replace(/\/\*[\s\S]*?\*\//g, '')
const NOME_DEL_CODEPOINT = Object.fromEntries(
  [...readFileSync(resolve(FRONTEND, 'node_modules', 'primeicons', 'primeicons.css'), 'utf8')
    .matchAll(/\.pi-([a-z0-9-]+):before\s*\{\s*content:\s*"\\([0-9a-f]+)"/g)]
    .map(([, nome, codice]) => [codice, nome]),
)

function regoleDi(pseudo) {
  const dichiarazioni = {}
  for (const [, selettori, corpo] of MAIN_CSS.matchAll(/([^{}]+)\{([^{}]*)\}/g)) {
    if (!selettori.split(',').some(s => s.trim() === pseudo)) continue
    for (const riga of corpo.split(';')) {
      const i = riga.indexOf(':')
      if (i > 0) dichiarazioni[riga.slice(0, i).trim()] = riga.slice(i + 1).trim()
    }
  }
  return dichiarazioni
}

const rem = (valore, nome) => {
  if (valore === undefined) return 0
  const m = /^(-?[0-9.]+)rem$/.exec(valore)
  if (!m) throw new Error(`${nome}: valore non in rem «${valore}»`)
  return Number(m[1])
}

function svgComposta(classe) {
  const pezzi = ['::before', '::after'].map((pseudo) => {
    const r = regoleDi(`.${classe}${pseudo}`)
    const codice = /"\\([0-9a-f]+)"/.exec(r.content ?? '')?.[1]
    const nome = NOME_DEL_CODEPOINT[codice]
    if (!nome) throw new Error(`.${classe}${pseudo}: glifo non trovato in primeicons.css`)
    const lato = (r['font-size'] ? rem(r['font-size'], classe) : 1) * LATO
    let corpo = glifo(nome)
    const poligono = /^polygon\((.*)\)$/.exec(r['clip-path'] ?? '')?.[1]
    let difesa = ''
    if (poligono) {
      const id = `ritaglio-${classe}`
      const punti = poligono.split(',').map(p => p.trim().split(/\s+/)
        .map(v => (v.endsWith('%') ? (Number(v.slice(0, -1)) * 24) / 100 : Number(v))).join(','))
      difesa = `<defs><clipPath id="${id}"><polygon points="${punti.join(' ')}"/></clipPath></defs>`
      corpo = `<g clip-path="url(#${id})">${corpo}</g>`
    }
    const x = rem(r.left, classe) * LATO
    const y = rem(r.top, classe) * LATO
    return `<svg x="${x.toFixed(2)}" y="${y.toFixed(2)}" width="${lato.toFixed(2)}" height="${lato.toFixed(2)}" viewBox="0 0 24 24">${difesa}${corpo}</svg>`
  })
  const larghezza = 1.25 * LATO
  return `<svg width="${larghezza}" height="${LATO}" viewBox="0 0 ${larghezza} ${LATO}" fill="currentColor" aria-hidden="true" xmlns="http://www.w3.org/2000/svg">${pezzi.join('')}</svg>`
}

// Il disegno di un'icona, inline: `pi pi-spin pi-spinner` → spinner.svg,
// `app-nav-icon app-nav-icon-processi` → i due glifi composti.
function svgIcona(icona) {
  const classi = icona.split(/\s+/)
  const composta = classi.find(c => c.startsWith('app-nav-icon-'))
  if (composta) return svgComposta(composta)
  const nomi = classi.filter(c => c.startsWith('pi-') && c !== 'pi-spin')
  if (nomi.length !== 1) throw new Error(`icona non riconosciuta nella guida: ${icona}`)
  return `<svg width="${LATO}" height="${LATO}" viewBox="0 0 24 24" fill="currentColor" aria-hidden="true" xmlns="http://www.w3.org/2000/svg">${glifo(nomi[0].slice(3))}</svg>`
}

function tabellaTasti() {
  const righe = []
  for (const g of GUIDA_SCORCIATOIE) {
    righe.push(`### ${t(chiaveGruppo(g.gruppo))}`, '')
    righe.push('| Windows e Linux | Mac | Che cosa fa |', '| --- | --- | --- |')
    for (const v of g.voci) {
      const pc = nomeTasto(t, te, v.tasto, false)
      const mac = nomeTasto(t, te, v.tasto, true)
      righe.push(`| <kbd>${cella(pc)}</kbd> | <kbd>${cella(mac)}</kbd> | ${cella(t(chiaveScorciatoia(v.id)))} |`)
    }
    righe.push('')
  }
  return righe.join('\n')
}

function tabellaIcone() {
  const righe = []
  for (const g of GUIDA_ICONE) {
    righe.push(`### ${t(chiaveGruppo(g.gruppo))}`, '')
    righe.push('| Icona | Che cosa vuol dire |', '| :---: | --- |')
    for (const v of g.voci) {
      righe.push(`| ${svgIcona(v.icona)} | ${cella(t(chiaveIcona(v.id)))} |`)
    }
    righe.push('')
  }
  return righe.join('\n')
}

function sostituisci(testo, nome, contenuto) {
  const inizio = `<!-- INIZIO GENERATO: ${nome} -->`
  const fine = `<!-- FINE GENERATO: ${nome} -->`
  const a = testo.indexOf(inizio)
  const b = testo.indexOf(fine)
  if (a < 0 || b < a) throw new Error(`marcatori «${nome}» assenti o in disordine in ${PAGINA}`)
  const avviso = '<!-- Generato da frontend/scripts/gen-doc-interfaccia.mjs: non si modifica a mano. -->'
  return `${testo.slice(0, a + inizio.length)}\n${avviso}\n\n${contenuto}\n${testo.slice(b)}`
}

const attuale = readFileSync(PAGINA, 'utf8')
let atteso = sostituisci(attuale, 'tasti', tabellaTasti())
atteso = sostituisci(atteso, 'icone', tabellaIcone())

if (CHECK) {
  if (atteso !== attuale) {
    console.error('✗ docs/it/uso/interfaccia.md non è allineata alla guida rapida dell\'app.')
    console.error('  Rigenerare con: node frontend/scripts/gen-doc-interfaccia.mjs')
    process.exit(1)
  }
  console.log('✓ docs/it/uso/interfaccia.md allineata alla guida rapida')
} else if (atteso !== attuale) {
  writeFileSync(PAGINA, atteso)
  console.log('✓ docs/it/uso/interfaccia.md rigenerata')
} else {
  console.log('✓ docs/it/uso/interfaccia.md già allineata')
}
