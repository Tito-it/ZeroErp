// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Fissa `BloccoApriDialog` (Lotto 3 R-5, piano-be-fe-magazzino-lotto-3
//        C1): il blocco porta articolo e magazzino della riga, il soggetto
//        scelto come id e la nota ripulita, e nessuna posizione: il verbo
//        rifiuta lotto, seriale e ubicazione (`E_MAG_BLOCCO_SOLO_ARTICOLO`).
// Indice test:
//   1) il form chiede quantita', per chi e nota, e nessuna posizione
//   2) «Blocca» manda riga, quantita', soggetto (id) e nota ripulita
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const chiamate = { apri: [] }
vi.mock('../api/magazzino', () => ({
  apriBlocco: (p) => { chiamate.apri.push(p); return Promise.resolve({ data: { data: { blocco_id: 7 } } }) },
}))

import BloccoApriDialog from './BloccoApriDialog.vue'
import { monta } from '../../../test/montaggio'

const RIGA = { articolo_id: 'a-1', articolo_codice: 'ART', magazzino_id: 5, magazzino_codice: 'MAG' }

async function apri(props = {}) {
  const w = monta(BloccoApriDialog, { visible: false, riga: RIGA, ...props })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

describe('BloccoApriDialog', () => {
  beforeEach(() => {
    chiamate.apri.length = 0
  })

  it('il form chiede quantita\', per chi e nota, e nessuna posizione', async () => {
    const w = await apri()
    expect(Object.keys(w.vm.$.setupState.form)).toEqual(['qta', 'soggetto_obj', 'nota'])
    expect(document.body.querySelectorAll('.form-field')).toHaveLength(3)
  })

  it('«Blocca» manda riga, quantita\', soggetto (id) e nota ripulita', async () => {
    const w = await apri()
    w.vm.$.setupState.form.qta = 2
    w.vm.$.setupState.form.soggetto_obj = { soggetto_ruolo_id: 44 }
    w.vm.$.setupState.form.nota = '  fiera  '
    await w.vm.$.setupState.onSave()
    await flushPromises()
    expect(chiamate.apri).toEqual([{
      magazzino_id: 5, articolo_id: 'a-1', qta: 2, soggetto_ruolo_id: 44, nota: 'fiera',
    }])
    expect(w.emitted('aperto')).toEqual([[7]])
  })
})
