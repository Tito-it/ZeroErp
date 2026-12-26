// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la frase in testa alla scheda «identità» del drawer dei processi dice
//        il motivo VERO per cui un processo vuole, o non vuole, un utente
//        tecnico (brief-db-revisione-script §7, giro 1b).
// Note: ⛔ Dal 2026-12-21 anche un processo ritirato risponde
//       `vuole_identita = false`: con due sole frasi il drawer direbbe «lo
//       avvia una persona» di un lavoro che nessuno avvia più.
//       Si monta il drawer vero; sono finti l'API e il guscio `AppDrawer`.
//       L'i18n di prova rende la CHIAVE: si asserisce quella.
//
// Indice test:
//   1) le tre risposte: ne vuole, non ne vuole, ritirato
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'

const getProcesso = vi.fn()

vi.mock('../api/amministrazione', () => ({
  getProcesso: (...a) => getProcesso(...a),
  listProcessoRun: async () => ({ data: { data: { results: [] } } }),
  creaUtenteTecnico: vi.fn(),
  riattivaUtenteTecnico: vi.fn(),
  eseguiOraProcesso: vi.fn(),
  impostaAccensioneProcesso: vi.fn(),
}))

const { monta } = await import('../../../test/montaggio')
const { default: ProcessoDrawer } = await import('./ProcessoDrawer.vue')

const Guscio = defineComponent({
  name: 'GuscioFinto',
  setup(_, { slots }) {
    return () => h('div', slots.default?.())
  },
})

// Il watch del drawer parte all'APERTURA: si monta chiuso e si apre.
async function apri(dettaglio) {
  getProcesso.mockReset().mockResolvedValue({
    data: {
      data: {
        codice: 'P', descrizione: 'Processo', classe: 'DOMINIO', canale: 'COMMAND',
        attivo: true, obsoleto_dal: null, meta: {}, bersagli: [], identita: [],
        sveglie: [], emittenti_non_serviti: [], ...dettaglio,
      },
    },
  })
  const w = monta(ProcessoDrawer, { visible: false, codice: 'P' }, {
    global: {
      stubs: {
        AppDrawer: Guscio, Tabs: Guscio, TabList: Guscio, Tab: Guscio,
        TabPanels: Guscio, TabPanel: Guscio,
      },
    },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

describe('ProcessoDrawer — la frase della scheda «identità»', () => {
  it.each([
    ['ne vuole', { vivo: true, vuole_identita: true }, 'identita_help'],
    ['non ne vuole', { vivo: true, vuole_identita: false }, 'identita_non_serve'],
    ['ritirato', { vivo: false, vuole_identita: false, obsoleto_dal: '2026-01-01' }, 'identita_ritirato'],
  ])('%s', async (_nome, dettaglio, chiave) => {
    const testo = (await apri(dettaglio)).text()
    for (const k of ['identita_help', 'identita_non_serve', 'identita_ritirato']) {
      expect(testo.includes(`amministrazione.processi.${k}`), k).toBe(k === chiave)
    }
  })
})
