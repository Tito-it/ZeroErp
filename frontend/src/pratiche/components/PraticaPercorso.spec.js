// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio dell'assegnazione detta sul passo «Adesso» del percorso.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) operatore e reparto del passo; senza operatore «Non assegnata», col reparto se c'e'
2) un passo non ancora creato non dice niente dell'assegnazione
*/

import { describe, it, expect, vi } from 'vitest'
import { mount } from '@vue/test-utils'

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../core/composables/useTechnicalMode', () => ({ useInjectTechnicalMode: () => false }))
vi.mock('../uiActivityRegistry', () => ({ getUiActivity: () => null }))

const { default: PraticaPercorso } = await import('./PraticaPercorso.vue')

const NON_ASSEGNATA = 'core.agenda.non_assegnata'

function testo(passo) {
  return mount(PraticaPercorso, {
    props: {
      praticaId: 1,
      percorso: [{
        template_flusso_id: 1, template_flusso_descrizione: 'Richiesta', ramo: 'PERCORRIBILE',
        flusso_id: 30, stato_codice_interno: 'DA_ESEGUIRE', ...passo,
      }],
    },
    global: { stubs: { Button: true, Tag: true } },
  }).text()
}

describe('PraticaPercorso — chi ha in carico il passo', () => {
  it('1) operatore e reparto, oppure «Non assegnata»', () => {
    expect(testo({ risorsa_umana_display: 'Rossi', unita_organizzativa_descrizione: 'Vendite' }))
      .toContain('Rossi · Vendite')
    expect(testo({ unita_organizzativa_descrizione: 'Vendite' })).toContain(`${NON_ASSEGNATA} · Vendite`)
    expect(testo({})).toContain(NON_ASSEGNATA)
  })

  it('2) un passo non ancora creato non parla di assegnazione', () => {
    expect(testo({ flusso_id: null, stato_codice_interno: null })).not.toContain(NON_ASSEGNATA)
  })
})
