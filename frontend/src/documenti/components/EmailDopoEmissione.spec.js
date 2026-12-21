// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la domanda «vuoi inviarlo per email?» dopo un'emissione
//        (`EmailDopoEmissione`, D-41 di brief-db-email-documenti-stampati).
// Note: finti la conferma, lo store auth e il drawer della mail.
//
// Indice test:
//  1. il si' apre la mail sulla stampa appena nata; `proponi` finisce alla
//     chiusura della mail, non prima
//  2. il «Non ora» finisce subito, senza mail
//  3. niente domanda: senza permesso, senza azienda scelta, senza stampa
//  4. smontato a domanda aperta: chi aspetta non resta appeso
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { flushPromises } from '@vue/test-utils'

const conferma = vi.hoisted(() => ({ ultima: null }))
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction: (o) => { conferma.ultima = o } }),
}))
const auth = vi.hoisted(() => ({ permesso: true, isSuperAdmin: false, emittenteScritturaId: 1 }))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({
    isActionAllowed: (a) => a === 'invia_email' && auth.permesso,
    isSuperAdmin: auth.isSuperAdmin,
    emittenteScritturaId: auth.emittenteScritturaId,
  }),
}))
vi.mock('./EmailDocumentoDrawer.vue', () => ({
  __esModule: true,
  default: defineComponent({
    name: 'EmailFinta',
    props: ['visible', 'documentoGeneratoId', 'sorgenteCode', 'sorgenteId', 'emittenteFiscaleId'],
    emits: ['update:visible'],
    render: () => null,
  }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: EmailDopoEmissione } = await import('./EmailDopoEmissione.vue')

function apri() {
  return monta(EmailDopoEmissione, {
    sorgenteCode: 'PREVENTIVO', sorgenteId: 5, emittenteFiscaleId: 1,
  })
}
function proponi(w, documento = { id: 99 }) {
  const fine = vi.fn()
  w.vm.proponi(documento).then(fine)
  return fine
}
const mail = (w) => w.findComponent({ name: 'EmailFinta' })

describe('EmailDopoEmissione', () => {
  beforeEach(() => {
    conferma.ultima = null
    Object.assign(auth, { permesso: true, isSuperAdmin: false, emittenteScritturaId: 1 })
  })

  it('1. il si\' apre la mail della stampa, e si finisce quando si chiude', async () => {
    const w = apri()
    const fine = proponi(w)
    conferma.ultima.onAccept()
    await vi.waitFor(() => expect(mail(w).exists()).toBe(true))
    expect(mail(w).props()).toMatchObject({
      visible: true, documentoGeneratoId: 99, sorgenteCode: 'PREVENTIVO', sorgenteId: 5, emittenteFiscaleId: 1,
    })
    await flushPromises()
    expect(fine).not.toHaveBeenCalled()

    mail(w).vm.$emit('update:visible', false)
    await flushPromises()
    expect(fine).toHaveBeenCalledTimes(1)
  })

  it('2. «Non ora»: finito, nessuna mail', async () => {
    const w = apri()
    const fine = proponi(w)
    expect(conferma.ultima.rejectLabel).toBe('documenti.email.dopo_emissione_no')
    conferma.ultima.onReject()
    await flushPromises()
    expect(fine).toHaveBeenCalledTimes(1)
    expect(mail(w).exists()).toBe(false)
  })

  it.each([
    ['senza permesso', { permesso: false }, { id: 99 }],
    ['super admin senza azienda scelta', { isSuperAdmin: true, emittenteScritturaId: null }, { id: 99 }],
    ['senza stampa', {}, undefined],
  ])('3. niente domanda: %s', async (_caso, stato, documento) => {
    Object.assign(auth, stato)
    const w = apri()
    const fine = vi.fn()
    w.vm.proponi(documento).then(fine)
    await flushPromises()
    expect(conferma.ultima).toBe(null)
    expect(fine).toHaveBeenCalledTimes(1)
  })

  it('4. smontato a domanda aperta: chi aspetta non resta appeso', async () => {
    const w = apri()
    const fine = proponi(w)
    w.unmount()
    await flushPromises()
    expect(fine).toHaveBeenCalledTimes(1)
  })
})
