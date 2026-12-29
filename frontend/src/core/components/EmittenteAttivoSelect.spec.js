// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'azienda nella barra in alto: a chi non sceglie il suo marchio, a chi
//        sceglie la combo; e `rileggiProfilo`, che non si accontenta di una
//        rilettura partita prima della scrittura.
//
// Indice test:
//   1) operatore, desktop → logo e nome della sua azienda, nessun elenco chiesto
//   2) operatore, telefono → un pulsante che dice il nome
//   3) operatore senza azienda → niente
//   4) super admin → la combo con l'azienda scelta, detta anche al lettore di schermo
//   5) super admin su «Tutti» → il testo di tutti
//   6) un soggetto cambiato → l'elenco si rilegge
//   7) rileggiProfilo con una rilettura gia' in corso → ne parte un'altra dopo
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const listEmittentiSelezionabili = vi.fn()
vi.mock('../api/emittenteAttivo', () => ({
  listEmittentiSelezionabili: (...a) => listEmittentiSelezionabili(...a),
  switchEmittenteAttivo: vi.fn(),
}))
vi.mock('../composables/useImmagineSoggetto', async () => {
  const { ref } = await import('vue')
  return { useImmagineSoggetto: (s) => ({ url: ref(s().impronta ? 'blob:1' : null), inAttesa: ref(false), scarta: () => {} }) }
})

const { monta } = await import('../../../test/montaggio')
const { default: api } = await import('../api')
const { useAuthStore } = await import('../../stores/auth')
const { useUiStore } = await import('../../stores/ui')
const { useTabEvents } = await import('../composables/useTabEvents')
const { default: EmittenteAttivoSelect } = await import('./EmittenteAttivoSelect.vue')

const operatore = {
  emittente: { emittente_fiscale_id: 7, ragione_sociale_completa: 'Rossi Srl', immagine_sha256: 'a' },
  emittente_attivo: { emittente_fiscale_id: 7, puo_scegliere: false },
}
const superAdmin = (attivo) => ({ emittente: null, emittente_attivo: { puo_scegliere: true, emittente_fiscale_id: null, ...attivo } })

let auth
beforeEach(() => {
  setActivePinia(createPinia())
  auth = useAuthStore()
  listEmittentiSelezionabili.mockReset().mockResolvedValue([
    { emittente_fiscale_id: 7, codice: 'R', ragione_sociale: 'Rossi Srl', immagine_sha256: 'a' },
  ])
})
async function apri(user, { telefono = false } = {}) {
  // Lo store dell'interfaccia legge la larghezza quando nasce.
  setActivePinia(createPinia())
  window.innerWidth = telefono ? 400 : 1400
  useUiStore()
  useAuthStore().user = user
  const w = monta(EmittenteAttivoSelect)
  await flushPromises()
  return w
}

describe("l'azienda nella barra in alto", () => {
  it('1) operatore, desktop → logo e nome, nessun elenco chiesto', async () => {
    const w = await apri(operatore)
    expect(w.find('img').exists()).toBe(true)
    expect(w.text()).toContain('Rossi Srl')
    expect(w.find('button').exists()).toBe(false)
    expect(listEmittentiSelezionabili).not.toHaveBeenCalled()
  })

  it('2) operatore, telefono → un pulsante che dice il nome', async () => {
    const w = await apri(operatore, { telefono: true })
    expect(w.find('button').attributes('aria-label')).toBe('Rossi Srl')
    expect(w.find('button img').attributes('alt')).toBe('Rossi Srl')
  })

  it('3) operatore senza azienda → niente', async () => {
    const w = await apri({ emittente: null, emittente_attivo: { emittente_fiscale_id: null, puo_scegliere: false } })
    expect(w.text()).toBe('')
  })

  it("4) super admin → la combo con l'azienda scelta", async () => {
    const w = await apri(superAdmin({ emittente_fiscale_id: 7, ragione_sociale: 'Rossi Srl', immagine_sha256: 'a' }))
    expect(w.find('[role=combobox]').attributes('aria-label')).toBe('core.emittente_attivo.aria: Rossi Srl')
    expect(w.find('img').exists()).toBe(true)
  })

  it('5) super admin su «Tutti» → il testo di tutti', async () => {
    expect((await apri(superAdmin())).text()).toContain('core.emittente_attivo.tutti')
    expect((await apri(superAdmin(), { telefono: true })).text()).toContain('core.emittente_attivo.tutti_breve')
  })

  it("6) un soggetto cambiato → l'elenco si rilegge", async () => {
    await apri(superAdmin())
    useTabEvents().emitDataChanged('soggetto', 'x')
    await flushPromises()
    expect(listEmittentiSelezionabili).toHaveBeenCalledTimes(2)
  })
})

describe('rileggiProfilo', () => {
  it("7) con una rilettura gia' in corso ne parte un'altra dopo", async () => {
    auth.user = operatore
    const risposte = []
    const get = vi.spyOn(api, 'get').mockImplementation(() => new Promise((r) => risposte.push(r)))
    auth.aggiornaPermessi()
    const fine = auth.rileggiProfilo()
    risposte[0]({ data: { data: { ...operatore, soggetto: { immagine_sha256: null } } } })
    await flushPromises()
    expect(get).toHaveBeenCalledTimes(2)
    risposte[1]({ data: { data: { ...operatore, soggetto: { immagine_sha256: 'nuova' } } } })
    await fine
    expect(auth.immaginePropria).toBe('nuova')
    get.mockRestore()
  })
})
