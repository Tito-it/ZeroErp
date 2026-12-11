// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I badge di indirizzi, contatti e conti (`SoggettoPreviewBadges`) coi
//        permessi sui figli: un figlio BLOCCATO non si chiede e il suo badge e'
//        spento senza numero; un figlio che fallisce non azzera gli altri.
//
// Indice test:
//  1. ruolo: ogni numero somma il ruolo e l'ereditato
//  2. contatti BLOCCATI: niente richiesta, badge spento, gli altri contati
//  3. un figlio che fallisce: zero il suo, gli altri restano
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'
import Button from 'primevue/button'

const api = vi.hoisted(() => ({
  listRuoloContatti: vi.fn(), listRuoloIndirizzi: vi.fn(), listRuoloContiBancari: vi.fn(),
  listSoggettoContatti: vi.fn(), listSoggettoIndirizzi: vi.fn(), listSoggettoContiBancari: vi.fn(),
}))
vi.mock('../api/anagrafiche', () => api)
vi.mock('./ContattiSoggettoDrawer.vue', () => ({ default: { render: () => null } }))
vi.mock('./IndirizziSoggettoDrawer.vue', () => ({ default: { render: () => null } }))
vi.mock('./ContiBancariDrawer.vue', () => ({ default: { render: () => null } }))

const { monta } = await import('../../../test/montaggio')
const { utenteConPermessi } = await import('../../../test/permessi')
const { default: SoggettoPreviewBadges } = await import('./SoggettoPreviewBadges.vue')

const risposta = (data) => ({ data: { data } })

async function badge() {
  const w = monta(SoggettoPreviewBadges, { soggettoRuoloId: 7 }, {
    global: { stubs: { PuntoEstensione: defineComponent({ render: () => null }) } },
  })
  await flushPromises()
  return w.findAllComponents(Button).map(b => [b.props('label'), b.element.disabled])
}

describe('SoggettoPreviewBadges', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' } })
    Object.values(api).forEach(f => f.mockReset())
    api.listRuoloContatti.mockResolvedValue(risposta({ contatti_ruolo: [1], contatti_soggetto: [2, 3] }))
    api.listRuoloIndirizzi.mockResolvedValue(risposta({ indirizzi_ruolo: [1], indirizzi_soggetto: [2] }))
    api.listRuoloContiBancari.mockResolvedValue(risposta({ conti_ruolo: [], conti_ereditati: [1] }))
  })

  it('ogni numero somma il ruolo e l\'ereditato', async () => {
    expect(await badge()).toEqual([
      ['2 anagrafiche.clienti.gestisci_indirizzi', false],
      ['1 anagrafiche.clienti.gestisci_conti', false],
      ['3 anagrafiche.clienti.gestisci_contatti', false],
    ])
  })

  it('contatti BLOCCATI: nessuna richiesta, badge spento senza numero, gli altri contati', async () => {
    utenteConPermessi({ aree: { anagrafiche: 'TUTTO' }, oggetti: { 'anagrafiche.contatto': 'BLOCCATO' } })
    expect(await badge()).toEqual([
      ['2 anagrafiche.clienti.gestisci_indirizzi', false],
      ['1 anagrafiche.clienti.gestisci_conti', false],
      ['anagrafiche.clienti.gestisci_contatti', true],
    ])
    expect(api.listRuoloContatti).not.toHaveBeenCalled()
  })

  it('un figlio che fallisce non azzera gli altri', async () => {
    api.listRuoloContiBancari.mockRejectedValue(new Error('rete'))
    expect((await badge()).map(([l]) => l.split(' ')[0])).toEqual(['2', '0', '3'])
  })
})
