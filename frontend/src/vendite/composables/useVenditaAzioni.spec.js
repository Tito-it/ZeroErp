// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Conferma la vendita» e «fai ripartire la conferma per mail»: quando il
//        gesto si vede, quando e' spento, che cosa parte; e i segni in testata.
//
// Indice test:
//   1) conferma: solo col cliente sospeso e la vendita da confermare
//   2) conferma: senza l'azione, o in sola lettura, non c'e'
//   3) bolla nata da un ordine: spenta col motivo del DB; confermato l'ordine, sparisce
//   4) conferma: chiede, chiama il verbo, rilegge anche se rifiutata
//   5) la mail: solo se fallita; riparte e rilegge
//   6) i segni: sospeso, confermata, mail, canale del negozio, niente
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const confirmAction = vi.fn((o) => o.onAccept())
vi.mock('../../core/composables/useConfirmAction', () => ({ useConfirmAction: () => ({ confirmAction }) }))
vi.mock('../../core/apiCore', async (originale) => ({
  ...(await originale()),
  lookupAzioniRiga: vi.fn().mockResolvedValue({ data: { data: { results: [
    ['CONFERMA_VENDITA_ORDINE', 'vendita_conferma'], ['CONFERMA_VENDITA_DDT', 'vendita_conferma'],
    ['RIPARTI_CONFERMA_MAIL_ORDINE', 'riparti'],
  ].map(([codice_interno, c]) => ({
    codice_interno, colonna_motivo: `${c}_blocco_reason`, colonna_motivo_chiave: `${c}_blocco_reason_key`,
  })) } } }),
}))

const { monta } = await import('../../../test/montaggio')
const { useAuthStore } = await import('../../stores/auth')
const { AZIONE_RIGA_VENDITA } = await import('../constants')
const { useConfermaVendita, useRipartiConfermaMail } = await import('./useVenditaAzioni')
const { default: VenditaSegni } = await import('../components/VenditaSegni.vue')

const sospeso = { id: 7, cliente_sospeso: true, vendita_confermata_at: null }
const verbo = vi.fn()
const dopo = vi.fn()

async function usa(crea, { permesso = true } = {}) {
  vi.spyOn(useAuthStore(), 'isActionAllowed').mockImplementation((a) => permesso && a === 'emetti_ordine')
  let esito
  monta(defineComponent({ setup() { esito = crea(); return () => h('i') } }))
  await flushPromises()
  return esito.azione
}
const conferma = (opzioni = {}, { codice = AZIONE_RIGA_VENDITA.CONFERMA_ORDINE, readonly = false } = {}) =>
  usa(() => useConfermaVendita({
    codice, messaggioKey: 'm', conferma: verbo, dopo, readonly: () => readonly,
  }), opzioni)

beforeEach(() => {
  setActivePinia(createPinia())
  verbo.mockReset().mockResolvedValue({})
  dopo.mockReset()
  confirmAction.mockClear()
})

describe('le azioni della vendita', () => {
  it('1) si vede solo quando serve', async () => {
    const azione = await conferma()
    expect(azione(sospeso)).toMatchObject({ visible: true, disabled: false })
    expect(azione({ ...sospeso, cliente_sospeso: false }).visible).toBe(false)
    expect(azione({ ...sospeso, vendita_confermata_at: '2026-12-30T10:00:00Z' }).visible).toBe(false)
  })

  it("2) senza l'azione o in sola lettura non c'e'", async () => {
    expect((await conferma({ permesso: false }))(sospeso).visible).toBe(false)
    expect((await conferma({}, { readonly: true }))(sospeso).visible).toBe(false)
  })

  it('3) la bolla nata da un ordine', async () => {
    const azione = await conferma({}, { codice: AZIONE_RIGA_VENDITA.CONFERMA_DDT })
    const bolla = { ...sospeso, vendita_confermata: false, vendita_conferma_blocco_reason: 'SI_CONFERMA_SULL_ORDINE' }
    expect(azione(bolla)).toMatchObject({ visible: true, disabled: true, tooltip: 'SI_CONFERMA_SULL_ORDINE' })
    expect(azione({ ...bolla, vendita_confermata: true }).visible).toBe(false)
  })

  it('4) chiede, chiama, rilegge anche se rifiutata', async () => {
    const azione = await conferma()
    confirmAction.mockImplementationOnce(() => {})
    azione(sospeso).command()
    expect(verbo).not.toHaveBeenCalled()
    verbo.mockRejectedValueOnce(new Error('gia fatta'))
    azione(sospeso).command()
    await flushPromises()
    expect(verbo).toHaveBeenCalledWith(7)
    expect(dopo).toHaveBeenCalledTimes(1)
  })

  it('5) la mail', async () => {
    const auth = useAuthStore()
    auth.user = { permessi_area: { vendite: 'TUTTO', shop: 'TUTTO' } }
    const azione = await usa(() => useRipartiConfermaMail({ riparti: verbo, dopo }))
    for (const stato of [null, 'DA_FARE', 'IN_INVIO', 'SPEDITA']) {
      expect(azione({ id: 7, conferma_mail_stato: stato }).visible).toBe(false)
    }
    const fallita = azione({ id: 7, conferma_mail_stato: 'FALLITA' })
    expect(fallita).toMatchObject({ visible: true, disabled: false })
    await fallita.command()
    expect(verbo).toHaveBeenCalledWith(7)
    expect(dopo).toHaveBeenCalledTimes(1)
    // E' un gesto del negozio: chi scrive le vendite e legge soltanto il
    // negozio non lo vede; chi scrive il negozio si', anche leggendo le vendite.
    auth.user = { permessi_area: { vendite: 'TUTTO', shop: 'LETTURA' } }
    expect(azione({ id: 7, conferma_mail_stato: 'FALLITA' }).visible).toBe(false)
    auth.user = { permessi_area: { vendite: 'LETTURA', shop: 'TUTTO' } }
    expect(azione({ id: 7, conferma_mail_stato: 'FALLITA' }).visible).toBe(true)
  })

  it('6) i segni', () => {
    const testo = (documento) => monta(VenditaSegni, { documento }).text()
    expect(testo(sospeso)).toContain('vendite.vendita.sospeso')
    expect(testo({ ...sospeso, vendita_confermata_at: '2026-12-30T10:00:00Z' })).toBe('vendite.vendita.confermata')
    expect(testo({ id: 1, conferma_mail_stato: 'FALLITA' })).toBe('vendite.vendita.mail')
    expect(testo({ id: 1, cliente_sospeso: false, conferma_mail_stato: null })).toBe('')
    // Il canale si dice solo se l'ordine non viene da un operatore.
    expect(testo({ id: 1, canale_origine: 'SHOP' })).toBe('SHOP')
    expect(testo({ id: 1, canale_origine: 'ADMIN' })).toBe('')
  })
})
