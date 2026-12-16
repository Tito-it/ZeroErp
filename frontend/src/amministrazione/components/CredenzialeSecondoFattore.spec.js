// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il secondo fattore di una credenziale nel drawer dell'amministratore
//        (`CredenzialeSecondoFattore`). ⭐ Nasce dal difetto del 2026-10-02: il
//        componente leggeva `res.data.data` da `execute`, che restituisce GIA'
//        il contenuto dell'envelope, e la sezione non compariva mai — senza
//        un errore. Qui si monta con la risposta vera del backend.
// Note: le API sono finte e rispondono come axios (`{ data: { data } }`):
//       l'unwrap lo fa `useApiHandler` vero.
//
// Indice test:
//   1) device ATTIVO di un altro: stato, interruttore e «Disattiva» compaiono
//   2) il proprio operatore: niente «Disattiva» (decisione 7: solo da Sicurezza)
//   3) in sola lettura: niente «Disattiva»
//   4) la disattivazione aggiorna lo stato con la risposta
//   5) l'obbligo che l'interruttore non spegne dice il perche': profilo, soggetto
//   6) ogni motivo dell'obbligo ha la sua frase nella pagina «Sicurezza», it ed en
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'

const getSecondoFattoreCredenziale = vi.fn()
const disattivaSecondoFattoreCredenziale = vi.fn()

vi.mock('../api/amministrazione', () => ({
  getSecondoFattoreCredenziale: (...a) => getSecondoFattoreCredenziale(...a),
  impostaObbligoSecondoFattore: vi.fn(),
  disattivaSecondoFattoreCredenziale: (...a) => disattivaSecondoFattoreCredenziale(...a),
}))

const { monta } = await import('../../../test/montaggio')
const { default: CredenzialeSecondoFattore } = await import('./CredenzialeSecondoFattore.vue')
const { useAuthStore } = await import('../../stores/auth')
const { MOTIVO_OBBLIGO_SECONDO_FATTORE } = await import('../../core/constants')
const { default: it_ } = await import('../../locales/it.json')
const { default: en } = await import('../../locales/en.json')

const IO = 1
const POCHI = 6

function stato(statoDevice, motivo = 'PROFILO') {
  return {
    stato: statoDevice, obbligatorio: true, motivo,
    codici_recupero_rimasti: 10, obbligo_sulla_credenziale: false,
  }
}

// Le API rispondono come axios: l'envelope sta in `data`.
const comeAxios = (data) => ({ data: { data } })

async function apri(authUserId, { readonly = false } = {}) {
  const wrapper = monta(CredenzialeSecondoFattore, { authUserId, readonly })
  useAuthStore().user = { utente: { auth_user_id: IO }, is_super_admin: true }
  await flushPromises()
  return wrapper
}

const pulsanteDisattiva = (w) =>
  w.findAll('button').find(b => b.text().includes('amministrazione.secondo_fattore.disattiva'))

describe('CredenzialeSecondoFattore', () => {
  beforeEach(() => {
    getSecondoFattoreCredenziale.mockReset().mockResolvedValue(comeAxios(stato('ATTIVO')))
    disattivaSecondoFattoreCredenziale.mockReset()
  })

  it('device ATTIVO di un altro: la sezione e «Disattiva» compaiono', async () => {
    const w = await apri(POCHI)
    expect(w.text()).toContain('amministrazione.secondo_fattore.stato.ATTIVO')
    expect(pulsanteDisattiva(w)).toBeTruthy()
  })

  it('il proprio operatore: niente «Disattiva»', async () => {
    const w = await apri(IO)
    expect(w.text()).toContain('amministrazione.secondo_fattore.stato.ATTIVO')
    expect(pulsanteDisattiva(w)).toBeFalsy()
  })

  it('in sola lettura: niente «Disattiva»', async () => {
    const w = await apri(POCHI, { readonly: true })
    expect(pulsanteDisattiva(w)).toBeFalsy()
  })

  it('la disattivazione aggiorna lo stato con la risposta', async () => {
    disattivaSecondoFattoreCredenziale.mockResolvedValue(comeAxios(stato('ASSENTE')))
    const w = await apri(POCHI)
    await pulsanteDisattiva(w).trigger('click')
    // Il motivo arriva da `MotivoDialog` con `conferma`.
    await w.vm.confermaDisattiva('telefono perso')
    await flushPromises()
    expect(disattivaSecondoFattoreCredenziale).toHaveBeenCalledWith(POCHI, 'telefono perso')
    expect(w.text()).toContain('amministrazione.secondo_fattore.stato.ASSENTE')
  })

  it.each([
    ['PROFILO', 'obbligo_dal_profilo'],
    ['SOGGETTO', 'obbligo_dal_soggetto'],
    ['CREDENZIALE', null],
  ])('obbligo per %s: la spiegazione e\' %s', async (motivo, attesa) => {
    getSecondoFattoreCredenziale.mockResolvedValue(comeAxios(stato('ATTIVO', motivo)))
    const testo = (await apri(POCHI)).text()
    for (const chiave of ['obbligo_dal_profilo', 'obbligo_dal_soggetto']) {
      expect(testo.includes(`amministrazione.secondo_fattore.${chiave}`)).toBe(chiave === attesa)
    }
  })

  // La pagina «Sicurezza» compone la chiave dal motivo: senza la frase, a video
  // compare la chiave.
  it.each(Object.values(MOTIVO_OBBLIGO_SECONDO_FATTORE))('il motivo %s ha la frase in it e in en', (motivo) => {
    expect(it_.auth.secondo_fattore.motivo[motivo]).toBeTruthy()
    expect(en.auth.secondo_fattore.motivo[motivo]).toBeTruthy()
  })
})
