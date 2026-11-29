// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di `sezioniInterne.js`: Alt+PagGiù/PagSu cambiano sezione
//        nel livello davanti, e solo lì.
// Note: jsdom non calcola il layout: la visibilità si inietta.
//
// Indice test:
//  1) avanti e indietro, in giro (dopo l'ultima la prima)
//  2) le schede spente si saltano
//  3) con schede annidate vale l'elenco esterno; uno nascosto non conta
//  4) senza schede, o con una sola, non fa niente
//  5) il livello davanti: pagina, drawer in cima, drawer senza elemento, dialog
//  6) con le Tabs VERE di PrimeVue: il contratto ARIA e il clic reggono
// ------------------------------------------------------------
import { describe, it, expect, beforeEach } from 'vitest'
import { defineComponent, nextTick, ref } from 'vue'
import Tabs from 'primevue/tabs'
import TabList from 'primevue/tablist'
import Tab from 'primevue/tab'
import TabPanels from 'primevue/tabpanels'
import TabPanel from 'primevue/tabpanel'
import { monta } from '../../../test/montaggio'
import { cambiaSezione, livelloInPrimoPiano } from './sezioniInterne'

const tutti = () => true

// Un elenco di schede come lo rende PrimeVue `Tabs`.
function elenco(nomi, { attiva = 0, spente = [], classe = '' } = {}) {
  const schede = nomi.map((n, i) => `<button role="tab" data-nome="${n}" aria-selected="${i === attiva}"
    data-p-disabled="${spente.includes(n)}"></button>`).join('')
  return `<div role="tablist" class="${classe}">${schede}</div>`
}

function contenitore(html) {
  const el = document.createElement('div')
  el.innerHTML = html
  document.body.appendChild(el)
  // Il clic seleziona, come in PrimeVue.
  el.querySelectorAll('[role="tablist"]').forEach((lista) => {
    lista.querySelectorAll('[role="tab"]').forEach((s) => s.addEventListener('click', () => {
      lista.querySelectorAll('[role="tab"]').forEach((x) => x.setAttribute('aria-selected', String(x === s)))
    }))
  })
  return el
}

const attiva = (el, lista = '[role="tablist"]') =>
  el.querySelector(lista).querySelector('[aria-selected="true"]').dataset.nome

describe('cambiaSezione', () => {
  beforeEach(() => { document.body.innerHTML = '' })

  it('1) avanti e indietro, in giro', () => {
    const el = contenitore(elenco(['dati', 'indirizzi', 'note']))
    expect(cambiaSezione(el, 1, { visibile: tutti })).toBe(true)
    expect(attiva(el)).toBe('indirizzi')
    cambiaSezione(el, 1, { visibile: tutti })
    cambiaSezione(el, 1, { visibile: tutti })
    expect(attiva(el)).toBe('dati')
    cambiaSezione(el, -1, { visibile: tutti })
    expect(attiva(el)).toBe('note')
  })

  it('2) le schede spente si saltano', () => {
    const el = contenitore(elenco(['dati', 'permessi', 'note'], { spente: ['permessi'] }))
    cambiaSezione(el, 1, { visibile: tutti })
    expect(attiva(el)).toBe('note')
  })

  it('3) con schede annidate vale l\'elenco esterno; uno nascosto non conta', () => {
    const el = contenitore(
      elenco(['nascosta-a', 'nascosta-b'], { classe: 'nascosto' })
      + elenco(['esterna-a', 'esterna-b'], { classe: 'esterno' })
      + elenco(['interna-a', 'interna-b'], { classe: 'interno' }),
    )
    const visibile = (lista) => !lista.classList.contains('nascosto')
    cambiaSezione(el, 1, { visibile })
    expect(attiva(el, '.esterno')).toBe('esterna-b')
    expect(attiva(el, '.interno')).toBe('interna-a')
    expect(attiva(el, '.nascosto')).toBe('nascosta-a')
  })

  it('4) senza schede, o con una sola, non fa niente', () => {
    expect(cambiaSezione(null, 1, { visibile: tutti })).toBe(false)
    expect(cambiaSezione(contenitore('<input>'), 1, { visibile: tutti })).toBe(false)
    expect(cambiaSezione(contenitore(elenco(['sola'])), 1, { visibile: tutti })).toBe(false)
  })
})

describe('livelloInPrimoPiano', () => {
  beforeEach(() => { document.body.innerHTML = '' })

  it('5) pagina, drawer in cima, drawer senza elemento, dialog', () => {
    const drawer = document.createElement('div')
    const pagina = document.createElement('main')
    expect(livelloInPrimoPiano(document, { pagina: () => pagina, drawer: () => drawer, aperti: () => 0 }))
      .toEqual({ coperto: false, contenitore: pagina })
    expect(livelloInPrimoPiano(document, { pagina: () => pagina, drawer: () => drawer, aperti: () => 1 }))
      .toEqual({ coperto: true, contenitore: drawer })
    expect(livelloInPrimoPiano(document, { drawer: () => drawer, aperti: () => 1 }))
      .toEqual({ coperto: true, contenitore: drawer })
    expect(livelloInPrimoPiano(document, { drawer: () => null, aperti: () => 1 }))
      .toEqual({ coperto: true, contenitore: null })
    const maschera = document.createElement('div')
    maschera.className = 'p-dialog-mask'
    document.body.appendChild(maschera)
    expect(livelloInPrimoPiano(document, { drawer: () => drawer, aperti: () => 1 }))
      .toEqual({ coperto: true, contenitore: maschera })
  })
})

describe('con le Tabs di PrimeVue', () => {
  it('6) il contratto ARIA e il clic reggono', async () => {
    const scelta = ref('dati')
    const Sezioni = defineComponent({
      components: { Tabs, TabList, Tab, TabPanels, TabPanel },
      setup: () => ({ scelta }),
      template: `<Tabs v-model:value="scelta">
        <TabList><Tab value="dati">D</Tab><Tab value="note">N</Tab><Tab value="altro" disabled>A</Tab></TabList>
        <TabPanels><TabPanel value="dati">1</TabPanel><TabPanel value="note">2</TabPanel><TabPanel value="altro">3</TabPanel></TabPanels>
      </Tabs>`,
    })
    const wrapper = monta(Sezioni, {}, { attachTo: document.body })
    cambiaSezione(wrapper.element, 1, { visibile: tutti })
    await nextTick()
    expect(scelta.value).toBe('note')
    cambiaSezione(wrapper.element, 1, { visibile: tutti })
    await nextTick()
    expect(scelta.value).toBe('dati')
    wrapper.unmount()
  })
})
