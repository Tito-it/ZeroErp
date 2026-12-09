// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il contenitore della scheda (giro 1 di
//        brief-fe-content-tab-piu-schede-stessa-pagina, 2026-12-07): la vista
//        sa di quale scheda e', due schede della stessa pagina sono due
//        istanze, e una scheda chiusa esce dalla cache (la potatura).
//        L'ospite riproduce il KeepAlive di `AppLayout`: chiave e `include`
//        per scheda.
import { beforeEach, describe, expect, it } from 'vitest'
import { defineComponent, h, KeepAlive, nextTick, ref, Teleport } from 'vue'
import { mount } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import { createMemoryHistory, createRouter } from 'vue-router'
import { useTabsStore } from '../stores/tabs'
import {
  contenitoreScheda, nomeContenitore, NOME_SENZA_SCHEDA, useRottaDellaScheda, useSchedaId,
} from './scheda'

// Una vista che dice chi e' e lascia traccia di montaggio e smontaggio. Ha
// un figlio teleportato sul body, come un drawer.
function vistaRegistrata(registro) {
  const Drawer = defineComponent({
    setup() {
      registro.drawer.push(useSchedaId())
      return () => null
    },
  })
  return defineComponent({
    setup() {
      const id = useSchedaId()
      registro.montate.push(id)
      return () => h('div', [id, h(Teleport, { to: 'body' }, [h(Drawer)])])
    },
    unmounted() {
      registro.smontate.push(true)
    },
  })
}

function ospite(registro) {
  const aperte = ref(['a', 'b'])
  const attiva = ref('a')
  const Vista = vistaRegistrata(registro)
  const Ospite = defineComponent({
    setup() {
      return () => h(KeepAlive,
        { include: [NOME_SENZA_SCHEDA, ...aperte.value.map(nomeContenitore)] },
        [attiva.value
          ? h(contenitoreScheda(attiva.value), { key: attiva.value, vista: Vista })
          : null])
    },
  })
  return { wrapper: mount(Ospite, { attachTo: document.body }), aperte, attiva }
}

describe('contenitore della scheda', () => {
  it('la vista e il drawer teleportato ricevono l\'id della loro scheda', () => {
    const registro = { montate: [], smontate: [], drawer: [] }
    const { wrapper } = ospite(registro)
    expect(registro.montate).toEqual(['a'])
    expect(registro.drawer).toEqual(['a'])
    wrapper.unmount()
  })

  it('due schede della stessa pagina sono due istanze, e restano in cache', async () => {
    const registro = { montate: [], smontate: [], drawer: [] }
    const { wrapper, attiva } = ospite(registro)
    attiva.value = 'b'
    await nextTick()
    attiva.value = 'a'
    await nextTick()
    attiva.value = 'b'
    await nextTick()
    expect(registro.montate).toEqual(['a', 'b'])
    expect(registro.smontate).toHaveLength(0)
    wrapper.unmount()
  })

  it('chiusa una scheda, la sua istanza e\' smontata', async () => {
    const registro = { montate: [], smontate: [], drawer: [] }
    const { wrapper, aperte, attiva } = ospite(registro)
    attiva.value = 'b'
    await nextTick()
    aperte.value = ['b']
    await nextTick()
    expect(registro.smontate).toHaveLength(1)
    // Riaperta con un id nuovo, e' una vista nuova: niente stato riusato.
    aperte.value = ['b', 'c']
    attiva.value = 'c'
    await nextTick()
    expect(registro.montate).toEqual(['a', 'b', 'c'])
    wrapper.unmount()
  })

  it('lo stesso id da\' lo stesso contenitore; senza id quello senza scheda', () => {
    expect(contenitoreScheda('x')).toBe(contenitoreScheda('x'))
    expect(contenitoreScheda(null).name).toBe(NOME_SENZA_SCHEDA)
    expect(contenitoreScheda('x').name).toBe(nomeContenitore('x'))
  })
})

// La rotta della scheda (D17, giro 5): la vista legge la pagina della SUA
// scheda, non quella a video — il caso dello split e della scheda non davanti.
describe('useRottaDellaScheda', () => {
  const Vuota = { render: () => null }
  let router
  let pinia

  beforeEach(async () => {
    pinia = createPinia()
    setActivePinia(pinia)
    router = createRouter({
      history: createMemoryHistory(),
      routes: [
        { path: '/', component: Vuota },
        { path: '/coda/sospese', name: 'sospese', component: Vuota, meta: { coda: 'SOSPESE' } },
        { path: '/coda/da-abbinare', name: 'da-abbinare', component: Vuota, meta: { coda: 'DA_ABBINARE' } },
      ],
    })
    await router.push('/coda/da-abbinare')
    useTabsStore().tabs = [{ id: 'a', path: '/coda/sospese', rotta: 'sospese' }]
  })

  // Si legge DENTRO il setup: smontata l'app, la rotta reattiva del router
  // si spegne.
  function leggi(schedaId) {
    let letta = null
    const Vista = defineComponent({
      setup() {
        const rotta = useRottaDellaScheda()
        letta = { name: rotta.name, meta: { ...rotta.meta } }
        return () => null
      },
    })
    const radice = schedaId === undefined
      ? Vista
      : defineComponent({ setup: () => () => h(contenitoreScheda(schedaId), { vista: Vista }) })
    mount(radice, { global: { plugins: [pinia, router] } }).unmount()
    return letta
  }

  it('dentro una scheda: la rotta della scheda, non quella a video', () => {
    const rotta = leggi('a')
    expect(rotta.name).toBe('sospese')
    expect(rotta.meta.coda).toBe('SOSPESE')
  })

  it('fuori da una scheda: la rotta a video', () => {
    expect(leggi(undefined).name).toBe('da-abbinare')
  })

  it('la scheda non c\'e\' piu\': la rotta a video', () => {
    expect(leggi('chiusa').name).toBe('da-abbinare')
  })
})
