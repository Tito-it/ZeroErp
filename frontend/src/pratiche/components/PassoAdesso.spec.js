// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio di un passo «da fare adesso», lavorato sul posto.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) dice chi se ne occupa; un passo non iniziato non lo dice
2) un passo non iniziato si inizia, o apre il suo documento; in sola lettura niente
3) il documento che vuole il cliente non si offre senza cliente
4) un passo iniziato si lavora sul posto, si salva da qui e avvisa quando cambia
5) riletto il percorso si rilegge il dettaglio
*/

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'
import { READONLY_KEY } from '../../core/composables/useReadonlyMode'

vi.mock('vue-i18n', async (vero) => ({
  ...(await vero()), useI18n: () => ({ t: (k, p) => (p ? `${k} ${Object.values(p)}` : k) }),
}))
vi.mock('../../core/composables/useApiHandler', () => ({ useApiHandler: () => ({ execute: (fn) => fn() }) }))
const getFlusso = vi.fn()
vi.mock('../api/pratiche-api', () => ({ getFlusso: (...a) => getFlusso(...a) }))
let attivita
vi.mock('../uiActivityRegistry', () => ({ getUiActivity: () => attivita }))
const salva = vi.fn()
vi.mock('./FlussoEsecuzione.vue', () => ({
  default: defineComponent({
    name: 'FlussoEsecuzione',
    props: ['flusso', 'praticaId'],
    emits: ['saved', 'open-attivita'],
    setup(_, { expose }) {
      expose({ salva, daRegistrare: ref(true), salvaSpento: ref(false), salvaEtichetta: ref(null) })
      return () => h('form')
    },
  }),
}))

const { default: PassoAdesso } = await import('./PassoAdesso.vue')

const NUOVO = { template_flusso_id: 3, template_flusso_descrizione: 'Passo', template_azione_ui_key: 'K' }
const INIZIATO = { ...NUOVO, flusso_id: 30, stato_codice_interno: 'IN_CORSO' }

async function monta(step, { pratica = {}, sola = false } = {}) {
  const w = mount(PassoAdesso, {
    props: { step, pratica: { id: 7, billing_account_id: 11, istanza_utility_id: 12, ...pratica } },
    global: {
      stubs: { Tag: true, Button: { props: ['label'], template: '<button>{{ label }}</button>' } },
      provide: { [READONLY_KEY]: ref(sola) },
    },
  })
  await flushPromises()
  return w
}

describe('PassoAdesso', () => {
  beforeEach(() => {
    attivita = null
    salva.mockReset()
    getFlusso.mockReset().mockResolvedValue({ id: 30 })
  })

  it('1) chi se ne occupa', async () => {
    const conReparto = { ...INIZIATO, risorsa_umana_display: 'Rossi', unita_organizzativa_descrizione: 'Vendite' }
    expect((await monta(conReparto)).text()).toContain('pratiche.passo_chi Rossi · Vendite')
    expect((await monta(INIZIATO)).text()).toContain('core.agenda.non_assegnata')
    expect((await monta(NUOVO)).text()).not.toContain('pratiche.passo_chi')
  })

  it('2) un passo non iniziato si inizia, o apre il suo documento', async () => {
    const w = await monta(NUOVO)
    expect(getFlusso).not.toHaveBeenCalled()
    await w.find('button').trigger('click')
    expect(w.emitted('create-flusso')).toEqual([[3]])
    attivita = { label: 'apri', icon: 'i' }
    const doc = await monta(NUOVO)
    await doc.find('button').trigger('click')
    expect(doc.emitted('open-attivita')).toEqual([[{
      key: 'K', praticaId: 7, billingAccountId: 11, istanzaUtilityId: 12, flussoId: null, templateFlussoId: 3,
    }]])
    expect((await monta(NUOVO, { sola: true })).find('button').exists()).toBe(false)
  })

  it('3) senza cliente non si offre un documento che lo vuole', async () => {
    attivita = { label: 'apri', icon: 'i', requiresActiveClient: true }
    const w = await monta(NUOVO, { pratica: { billing_account_id: null } })
    expect(w.find('button').text()).toBe('pratiche.percorso_crea')
  })

  it('4) un passo iniziato si lavora sul posto', async () => {
    const w = await monta(INIZIATO)
    const lavoro = w.findComponent({ name: 'FlussoEsecuzione' })
    expect(lavoro.props()).toEqual({ flusso: { id: 30 }, praticaId: 7 })
    expect(w.find('button').text()).toBe('pratiche.flusso_registra_esito')
    await w.find('button').trigger('click')
    expect(salva).toHaveBeenCalledTimes(1)
    lavoro.vm.$emit('saved')
    expect(w.emitted('cambiata')).toHaveLength(1)
  })

  it('5) riletto il percorso si rilegge il dettaglio', async () => {
    const w = await monta(INIZIATO)
    getFlusso.mockResolvedValue({ id: 30, stato_codice_interno: 'SOSPESO' })
    await w.setProps({ step: { ...INIZIATO } })
    await flushPromises()
    expect(getFlusso).toHaveBeenCalledTimes(2)
    expect(w.findComponent({ name: 'FlussoEsecuzione' }).props('flusso').stato_codice_interno).toBe('SOSPESO')
  })
})
