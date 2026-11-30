// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il BB `SottoDrawerRuolo`: `apri(tipo, riga)` apre il sotto-drawer
//        giusto sul ruolo della riga, e sull'istanza di servizio quando la riga
//        la porta (i clienti); senza, l'istanza e' `null` (fornitori, vettori, PSP).
//
// Indice test:
//  1. contatti, indirizzi e conti: il ruolo e l'istanza della riga
//  2. riga senza istanza: `null`, il ruolo
//  3. soggetto: il soggetto della riga
//  4. tipo sconosciuto: solleva
// ------------------------------------------------------------
// ⚠️ I quattro drawer sono FINTI (solo le prop): si prova a chi il BB passa
//    che cosa, non i drawer.
import { describe, it, expect, vi } from 'vitest'
import { shallowMount } from '@vue/test-utils'

vi.mock('./SoggettoDrawer.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ name: 'SoggettoDrawer', props: ['visible', 'mode', 'itemId'], render: () => null }) }
})
vi.mock('./ContattiSoggettoDrawer.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ name: 'ContattiSoggettoDrawer', props: ['visible', 'soggettoId', 'istanzaUtilityId', 'context'], render: () => null }) }
})
vi.mock('./IndirizziSoggettoDrawer.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ name: 'IndirizziSoggettoDrawer', props: ['visible', 'soggettoId', 'istanzaUtilityId', 'context'], render: () => null }) }
})
vi.mock('./ContiBancariDrawer.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ name: 'ContiBancariDrawer', props: ['visible', 'ownerId', 'ownerName', 'istanzaUtilityId', 'context'], render: () => null }) }
})

const { default: SottoDrawerRuolo } = await import('./SottoDrawerRuolo.vue')

const RIGA = { soggetto_id: 'u', soggetto_ruolo_id: 7, ragione_sociale_completa: 'ACME' }

function monta() {
  return shallowMount(SottoDrawerRuolo, { global: { renderStubDefaultSlot: true, stubs: { SoggettoDrawer: false, ContattiSoggettoDrawer: false, IndirizziSoggettoDrawer: false, ContiBancariDrawer: false } } })
}

describe('SottoDrawerRuolo', () => {
  it('contatti, indirizzi e conti: il ruolo e l\'istanza della riga', async () => {
    const w = monta()
    for (const [tipo, nome] of [
      ['contatti', 'ContattiSoggettoDrawer'],
      ['indirizzi', 'IndirizziSoggettoDrawer'],
    ]) {
      w.vm.apri(tipo, { ...RIGA, istanza_utility_id: 11 })
      await w.vm.$nextTick()
      const d = w.findComponent({ name: nome })
      expect(d.props('visible')).toBe(true)
      expect(d.props('soggettoId')).toBe(7)
      expect(d.props('istanzaUtilityId')).toBe(11)
    }
    w.vm.apri('conti-bancari', { ...RIGA, istanza_utility_id: 11 })
    await w.vm.$nextTick()
    const conti = w.findComponent({ name: 'ContiBancariDrawer' })
    expect(conti.props('ownerId')).toBe(7)
    expect(conti.props('ownerName')).toBe('ACME')
    expect(conti.props('istanzaUtilityId')).toBe(11)
  })

  it('riga senza istanza: null, il ruolo', async () => {
    const w = monta()
    w.vm.apri('indirizzi', RIGA)
    await w.vm.$nextTick()
    expect(w.findComponent({ name: 'IndirizziSoggettoDrawer' }).props('istanzaUtilityId')).toBeNull()
  })

  it('soggetto: il soggetto della riga', async () => {
    const w = monta()
    w.vm.apri('soggetto', RIGA)
    await w.vm.$nextTick()
    const d = w.findComponent({ name: 'SoggettoDrawer' })
    expect(d.props('visible')).toBe(true)
    expect(d.props('itemId')).toBe('u')
  })

  it('tipo sconosciuto: solleva', () => {
    expect(() => monta().vm.apri('altro', RIGA)).toThrow(/tipo sconosciuto/)
  })
})
