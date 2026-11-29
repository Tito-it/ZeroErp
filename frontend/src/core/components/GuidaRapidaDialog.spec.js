// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il pannello «Guida rapida» (Tid, 2026-11-29): mostra TUTTE le voci di
//        `guidaRapida.js`, tasti e icone, e si riapre sempre sui tasti.
// Note: ⚠️ Si monta il pannello VERO con lo store VERO; si finge solo la
//       cornice `AppDialog` (si prova il contenuto, non il chrome).
//
// Indice test:
//  1) si apre dallo store, sui tasti: un tasto per ogni voce, con la sua frase
//  2) la scheda «Icone» mostra un'icona per ogni voce
//  3) riaperto, torna sui tasti
// ------------------------------------------------------------
import { describe, it, expect, beforeEach } from 'vitest'
import { defineComponent, nextTick } from 'vue'
import { createPinia, setActivePinia } from 'pinia'

import GuidaRapidaDialog from './GuidaRapidaDialog.vue'
import { useUiStore } from '../../stores/ui'
import { GUIDA_ICONE, GUIDA_SCORCIATOIE, chiaveScorciatoia } from '../guidaRapida'
import { monta } from '../../../test/montaggio'

const CorniceFinta = defineComponent({
  name: 'AppDialog',
  props: { visible: { type: Boolean, default: false } },
  emits: ['update:visible'],
  template: '<div v-if="visible"><slot /></div>',
})

const quanteScorciatoie = GUIDA_SCORCIATOIE.flatMap(g => g.voci).length
const quanteIcone = GUIDA_ICONE.flatMap(g => g.voci).length

let ui

async function apri() {
  const wrapper = monta(GuidaRapidaDialog, {}, { global: { stubs: { AppDialog: CorniceFinta } } })
  ui.guidaRapidaVisible = true
  await nextTick()
  return wrapper
}

// La scheda selezionata: i due pannelli sono resi entrambi (uno nascosto), e
// contare i tasti non direbbe quale si vede.
function selezionata(wrapper) {
  return wrapper.find('[role="tab"][aria-selected="true"]').text()
}

async function vaiSulleIcone(wrapper) {
  const schede = wrapper.findAll('[role="tab"]')
  await schede[1].trigger('click')
  await nextTick()
}

describe('GuidaRapidaDialog', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    ui = useUiStore()
  })

  it('1) si apre dallo store, sui tasti: un tasto per ogni voce, con la sua frase', async () => {
    const wrapper = await apri()
    expect(selezionata(wrapper)).toBe('common.guida_rapida.tab_scorciatoie')
    expect(wrapper.findAll('kbd')).toHaveLength(quanteScorciatoie)
    expect(wrapper.text()).toContain(chiaveScorciatoia('guida_rapida'))
  })

  it('2) la scheda «Icone» mostra un\'icona per ogni voce', async () => {
    const wrapper = await apri()
    await vaiSulleIcone(wrapper)
    expect(selezionata(wrapper)).toBe('common.guida_rapida.tab_icone')
    expect(wrapper.findAll('dt i')).toHaveLength(quanteIcone)
  })

  it('3) riaperto, torna sui tasti', async () => {
    const wrapper = await apri()
    await vaiSulleIcone(wrapper)
    ui.guidaRapidaVisible = false
    await nextTick()
    ui.guidaRapidaVisible = true
    await nextTick()
    await nextTick()
    expect(selezionata(wrapper)).toBe('common.guida_rapida.tab_scorciatoie')
  })
})
