// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Entra per un altro soggetto» nella scheda dell'utente (B5 di
//        brief-db-accessi-area-clienti §5.5.8): le altre vesti della porta si
//        leggono all'apertura e diventano voci; la voce cambia veste. Per
//        l'operatore (uno per credenziale) la lettura non si fa.
// Note: `Popover` e `Menu` di PrimeVue sono finti (il primo teletrasporta il
//       contenuto, il secondo rende le voci a modo suo): qui conta che cosa
//       la scheda mette nel menu, non come PrimeVue lo disegna.
//
// Indice test:
//   1) un referente con un'altra veste → la voce «Entra per», che cambia veste
//   2) l'operatore → nessuna lettura, solo le azioni sull'accesso
//   3) una lettura fallita → nessuna voce, le azioni sull'accesso restano
//   4) un soggetto senza denominazione → «senza nome», non un nome vuoto
//   5) le voci del chiamante (`altreVoci`) → in coda, e il clic le esegue
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const listVestiDiSessione = vi.fn()
vi.mock('../api/veste', () => ({
  listVestiDiSessione: (...a) => listVestiDiSessione(...a),
}))
vi.mock('vue-router', () => ({ useRouter: () => ({ push: vi.fn() }) }))

const { monta } = await import('../../../test/montaggio')
const { useAuthStore } = await import('../../stores/auth')
const { default: SchedaUtentePopover } = await import('./SchedaUtentePopover.vue')

const PopoverFinto = defineComponent({
  setup(_, { slots, expose }) {
    expose({ toggle: () => {}, hide: () => {} })
    return () => h('div', slots.default?.())
  },
})
const MenuFinto = defineComponent({
  props: { model: { type: Array, default: () => [] } },
  setup(props) {
    return () => h('div', props.model.map((v) => h('button', { class: 'voce', onClick: v.command }, v.label)))
  },
})

const montaScheda = (messages = {}, props = {}) =>
  monta(SchedaUtentePopover, props, { messages, global: { stubs: { Popover: PopoverFinto, Menu: MenuFinto } } })

const voci = (w) => w.findAll('button.voce').map((b) => b.text())

describe('scheda utente: entra per un altro soggetto (B5)', () => {
  let auth
  beforeEach(() => {
    setActivePinia(createPinia())
    listVestiDiSessione.mockReset()
    auth = useAuthStore()
    auth.cambiaVeste = vi.fn().mockResolvedValue(undefined)
  })

  it("1) un referente con un'altra veste → la voce «Entra per», che cambia veste", async () => {
    auth.user = { ruolo_applicativo: 'CLIENTE', identita: { ruolo_applicativo: 'CLIENTE' } }
    listVestiDiSessione.mockResolvedValue([
      { identita_id: 8, ruolo_applicativo: 'CLIENTE', denominazione: 'Beta Spa' },
    ])
    const w = montaScheda()
    w.vm.toggle(new Event('click'))
    await flushPromises()
    expect(listVestiDiSessione).toHaveBeenCalledTimes(1)
    expect(voci(w)[0]).toBe('auth.account.entra_per')
    await w.findAll('button.voce')[0].trigger('click')
    await flushPromises()
    expect(auth.cambiaVeste).toHaveBeenCalledWith(8)
  })

  it("2) l'operatore → nessuna lettura, solo le azioni sull'accesso", async () => {
    auth.user = { ruolo_applicativo: 'OPERATORE', identita: { ruolo_applicativo: 'OPERATORE' } }
    const w = montaScheda()
    w.vm.toggle(new Event('click'))
    await flushPromises()
    expect(auth.isOperatoreInterno).toBe(true)
    expect(listVestiDiSessione).not.toHaveBeenCalled()
    expect(voci(w)).toEqual(['auth.change_password', 'auth.secondo_fattore.titolo'])
  })

  it("3) una lettura fallita → nessuna voce, le azioni sull'accesso restano", async () => {
    auth.user = { ruolo_applicativo: 'CLIENTE', identita: { ruolo_applicativo: 'CLIENTE' } }
    listVestiDiSessione.mockRejectedValue(new Error('rete'))
    const w = montaScheda()
    w.vm.toggle(new Event('click'))
    await flushPromises()
    expect(voci(w)).toEqual(['auth.change_password', 'auth.secondo_fattore.titolo'])
  })

  it('4) un soggetto senza denominazione → «senza nome», non un nome vuoto', async () => {
    auth.user = { ruolo_applicativo: 'CLIENTE', identita: { ruolo_applicativo: 'CLIENTE' } }
    listVestiDiSessione.mockResolvedValue([
      { identita_id: 8, ruolo_applicativo: 'CLIENTE', denominazione: '' },
    ])
    const w = montaScheda({
      auth: {
        account: { entra_per: 'Entra per {nome}' },
        scelta_veste: { senza_nome: 'Soggetto senza nome' },
      },
    })
    w.vm.toggle(new Event('click'))
    await flushPromises()
    expect(voci(w)[0]).toBe('Entra per Soggetto senza nome')
  })

  it('5) le voci del chiamante → in coda, e il clic le esegue', async () => {
    auth.user = { ruolo_applicativo: 'CLIENTE', identita: { ruolo_applicativo: 'CLIENTE' } }
    const command = vi.fn()
    const w = montaScheda({}, { altreVoci: [{ label: 'Esci', icon: 'x', command }] })
    expect(voci(w)).toEqual(['auth.change_password', 'auth.secondo_fattore.titolo', 'Esci'])
    await w.findAll('button.voce')[2].trigger('click')
    expect(command).toHaveBeenCalledTimes(1)
  })
})
