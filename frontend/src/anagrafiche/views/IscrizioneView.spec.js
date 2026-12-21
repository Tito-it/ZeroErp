// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la pagina anonima dell'iscrizione da se' (`/iscrizione`,
//        brief-db-accessi-area-clienti §5.15.16 A): quando dice «iscrizione
//        chiusa» invece di montare il form. Chiusa se l'azienda non tiene
//        aperta nessuna utility, oppure se il ruolo cliente oggi non ammette
//        nessuna natura (le nature del modulo vengono dal BB del DB
//        `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, R-A-2;
//        decisione di Tid, 2026-12-09): un form senza nature da scegliere farebbe scrivere una
//        domanda che il DB rifiuta comunque.
// Note: il form e' finto (stub): qui si prova solo la scelta della pagina.
//
// Indice test:
//  1. utility e nature: il form si monta
//  2. nessuna utility aperta: chiusa, niente form
//  3. nessuna natura ammessa: chiusa, niente form
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

vi.mock('../api/iscrizione', async (originale) => ({
  // La regola vera di `iscrizioneAperta`: e' quella che la pagina deve usare.
  iscrizioneAperta: (await originale()).iscrizioneAperta,
  getModuloIscrizione: vi.fn(),
  cercaComuniIscrizione: vi.fn(),
  codiciPostaliIscrizione: vi.fn(),
  stradarioIscrizione: vi.fn(),
  stradarioGeneraleIscrizione: vi.fn(),
}))

const { monta } = await import('../../../test/montaggio')
const { default: IscrizioneView } = await import('./IscrizioneView.vue')
const iscrizione = await import('../api/iscrizione')

const MESSAGGI = { iscrizione: { titolo: 'Iscriviti', chiusa: 'Iscrizioni chiuse' } }

const NATURA = { id: 1, codice_interno: 'PR', natura_soggetto: 'PF' }
const UTILITY = { id: 7, descrizione: 'Acqua' }

async function apri(modulo) {
  iscrizione.getModuloIscrizione.mockResolvedValue({ data: { data: modulo } })
  const wrapper = monta(IscrizioneView, {}, {
    messages: MESSAGGI,
    global: { stubs: { IscrizioneDomandaForm: true, RouterLink: true, LinkInformazioni: true } },
  })
  await flushPromises()
  return wrapper
}

describe('IscrizioneView — iscrizione chiusa', () => {
  it('1. utility e nature: il form si monta', async () => {
    const wrapper = await apri({ utilities: [UTILITY], nature: [NATURA] })
    expect(wrapper.findComponent({ name: 'IscrizioneDomandaForm' }).exists()).toBe(true)
    expect(wrapper.text()).not.toContain('Iscrizioni chiuse')
  })

  it('2. nessuna utility aperta: chiusa, niente form', async () => {
    const wrapper = await apri({ utilities: [], nature: [NATURA] })
    expect(wrapper.text()).toContain('Iscrizioni chiuse')
    expect(wrapper.findComponent({ name: 'IscrizioneDomandaForm' }).exists()).toBe(false)
  })

  it('3. nessuna natura ammessa: chiusa, niente form', async () => {
    const wrapper = await apri({ utilities: [UTILITY], nature: [] })
    expect(wrapper.text()).toContain('Iscrizioni chiuse')
    expect(wrapper.findComponent({ name: 'IscrizioneDomandaForm' }).exists()).toBe(false)
  })
})
