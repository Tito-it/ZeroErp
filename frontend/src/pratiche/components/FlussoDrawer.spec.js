// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio dell'esecuzione di un passo (`FlussoEsecuzione`) nel suo
//        drawer. Scritto PRIMA dell'estrazione (2026-12-30), per provare che
//        non cambia niente.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) DA_ESEGUIRE manuale: «Avvia» porta IN_CORSO, emette `saved` e chiude; il footer e' «Chiudi»
2) IN_CORSO: Salva spento senza esito, poi completa con esito e note
3) CONTESTUALE: esito predefinito preselezionato, senza risultare «modificato»
4) completamento di dominio: niente scelta dell'esito, si chiama la voce del registro
5) passo guidato dal documento: l'esito agisce sul documento, coi dati del dialog
6) sola lettura: nessun form, nessuna azione
7) «apri documento» porta il contesto del passo
8) un rifiuto lascia il drawer aperto
9) riaperto su un altro passo riparte pulito
10) l'assegnazione emette `saved` e chiude
*/

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (vero) => ({ ...(await vero()), useI18n: () => ({ t: (k) => k }) }))
vi.mock('vue-router', () => ({ useRoute: () => ({ path: '/' }) }))
vi.mock('../../stores/tabs', () => ({ useTabsStore: () => ({ schedaDellaRotta: () => null, segnalaModifiche: vi.fn() }) }))
vi.mock('../../core/scheda', () => ({ useSchedaId: () => null }))
vi.mock('../../core/composables/useConfirmAction', () => ({ useConfirmAction: () => ({ confirmAction: vi.fn() }) }))
vi.mock('../../core/composables/useApiHandler', async () => {
  const { ref } = await import('vue')
  return { useApiHandler: () => ({ execute: (fn) => fn(), loading: ref(false), campiErrati: ref([]) }) }
})
vi.mock('../../core/composables/useLookupCodici', async () => {
  const { ref } = await import('vue')
  return {
    useLookupCodici: () => ({
      load: vi.fn(async () => {}),
      loading: ref(false),
      items: ref([
        { codice_interno: 'POSITIVO', descrizione: 'Positivo', selezionabile_operatore: true },
        { codice_interno: 'NEGATIVO', descrizione: 'Negativo', selezionabile_operatore: true },
        { codice_interno: 'SOSPESO', descrizione: 'Altro', selezionabile_operatore: true },
        { codice_interno: 'MERCE_PRESENTE', descrizione: 'Merce', selezionabile_operatore: false },
      ]),
    }),
  }
})
const cambiaStatoFlusso = vi.fn()
const assegnaFlusso = vi.fn()
vi.mock('../api/pratiche-api', () => ({
  cambiaStatoFlusso: (...a) => cambiaStatoFlusso(...a),
  assegnaFlusso: (...a) => assegnaFlusso(...a),
}))
let attivita, dialogo, dominio
vi.mock('../uiActivityRegistry', () => ({ getUiActivity: () => attivita }))
vi.mock('../flussoCompletionRegistry', () => ({ getCompletionDialog: () => dialogo }))
vi.mock('../flussoDomainCompletionRegistry', () => ({ getDomainCompletion: () => dominio }))

const finto = (name) => ({
  default: defineComponent({ name, inheritAttrs: false, setup: (_, { slots }) => () => h('div', slots.default?.()) }),
})
vi.mock('../../core/components/AppDrawer.vue', () => ({
  default: defineComponent({
    name: 'AppDrawer',
    inheritAttrs: false,
    setup: (_, { attrs, slots }) => () => (attrs.visible ? h('div', slots.default?.()) : null),
  }),
}))
vi.mock('./PraticaContextHeader.vue', () => finto('PraticaContextHeader'))
vi.mock('../../core/components/DrawerActionsBar.vue', () => finto('DrawerActionsBar'))
vi.mock('./AssegnazioneDialog.vue', () => finto('AssegnazioneDialog'))
vi.mock('primevue/select', () => finto('Select'))
vi.mock('primevue/textarea', () => finto('Textarea'))
vi.mock('primevue/tag', () => finto('Tag'))

const { default: FlussoDrawer } = await import('./FlussoDrawer.vue')

function passo(altro = {}) {
  return {
    id: 30, template_flusso_id: 3, template_flusso_codice: 'PASSO', template_flusso_descrizione: 'Passo',
    template_modalita_esito: 'MANUALE', stato_codice_interno: 'IN_CORSO', ...altro,
  }
}

async function apri(flusso = {}, props = {}) {
  const w = mount(FlussoDrawer, { props: { visible: false, praticaId: 7, flusso: passo(flusso), ...props } })
  await w.setProps({ visible: true })
  await flushPromises()
  const nome = (n) => w.findComponent({ name: n })
  const chrome = () => nome('AppDrawer').vm.$attrs
  return {
    w, nome, chrome,
    azione: (k) => nome('DrawerActionsBar').vm.$attrs.actions.find((a) => a.key === k),
    async scegli(e) { nome('Select').vm.$attrs['onUpdate:modelValue'](e); await flushPromises() },
    async salva() { chrome().onSave(); await flushPromises() },
    chiuso: () => w.emitted('update:visible')?.at(-1)?.[0] === false,
  }
}

describe('FlussoDrawer', () => {
  beforeEach(() => {
    attivita = null; dialogo = null; dominio = null
    cambiaStatoFlusso.mockReset().mockResolvedValue({ status: 'ok' })
    assegnaFlusso.mockReset().mockResolvedValue({ status: 'ok' })
  })

  it('1) avvia il passo', async () => {
    const d = await apri({ stato_codice_interno: 'DA_ESEGUIRE' })
    expect(d.chrome().footer).toBe('chiudi')
    expect(d.nome('Select').exists()).toBe(false)
    await d.azione('avvia').command()
    expect(cambiaStatoFlusso).toHaveBeenCalledExactlyOnceWith(7, 30, { nuovo_stato: 'IN_CORSO' })
    expect(d.w.emitted('saved')).toHaveLength(1)
    expect(d.chiuso()).toBe(true)
  })

  it('2) completa con esito e note', async () => {
    const d = await apri()
    expect(d.chrome().footer).toBe('form')
    expect(d.chrome()['save-disabled']).toBe(true)
    await d.scegli('NEGATIVO')
    d.nome('Textarea').vm.$attrs['onUpdate:modelValue']('nota')
    await flushPromises()
    expect(d.chrome().modificato).toBe(true)
    await d.salva()
    expect(cambiaStatoFlusso).toHaveBeenCalledExactlyOnceWith(7, 30, {
      nuovo_stato: 'COMPLETATO', esito: 'NEGATIVO', note_esito: 'nota',
    })
    expect(d.w.emitted('saved')).toHaveLength(1)
    expect(d.chiuso()).toBe(true)
  })

  it('3) l\'esito predefinito e\' gia\' scelto, e non e\' una modifica', async () => {
    const d = await apri({
      stato_codice_interno: 'DA_ESEGUIRE', template_modalita_esito: 'CONTESTUALE', template_esito_default: 'POSITIVO',
    })
    expect(d.nome('Select').vm.$attrs.modelValue).toBe('POSITIVO')
    expect(d.nome('Select').vm.$attrs.options.map((o) => o.value)).toEqual(['POSITIVO', 'NEGATIVO', 'SOSPESO'])
    expect(d.chrome().modificato).toBe(false)
    expect(d.chrome()['save-disabled']).toBe(false)
    expect(d.azione('avvia').visible).toBe(false)
  })

  it('4) il completamento di dominio non fa scegliere l\'esito', async () => {
    dominio = { label: 'completa', complete: vi.fn(async () => ({ status: 'ok' })) }
    const d = await apri({ template_modalita_esito: 'DOMINIO' })
    expect(d.nome('Select').exists()).toBe(false)
    expect(d.chrome().footer).toBe('form')
    expect(d.chrome()['save-label']).toBe('completa')
    expect(d.chrome()['save-disabled']).toBe(false)
    await d.salva()
    expect(dominio.complete).toHaveBeenCalledWith({ praticaId: 7, flusso: expect.objectContaining({ id: 30 }) })
    expect(d.w.emitted('saved')).toHaveLength(1)
  })

  it('5) il passo guidato dal documento agisce sul documento', async () => {
    dialogo = {
      esitoRichiesto: 'POSITIVO', esitoToStato: { POSITIVO: 'A', NEGATIVO: 'R' },
      docAction: vi.fn(async () => ({ status: 'ok' })), loadComponent: async () => finto('DialogoEsito'),
    }
    const d = await apri({ template_attende_sorgente_tipo_id: 5 })
    expect(d.nome('Select').vm.$attrs.options.map((o) => o.value)).toEqual(['POSITIVO', 'NEGATIVO'])
    await d.scegli('POSITIVO')
    await d.salva()
    expect(dialogo.docAction).not.toHaveBeenCalled()
    d.nome('DialogoEsito').vm.$attrs.onConfirm({ billing: 1 })
    await flushPromises()
    expect(dialogo.docAction).toHaveBeenCalledWith({ praticaId: 7, esito: 'POSITIVO', meta: { billing: 1 } })
    expect(cambiaStatoFlusso).not.toHaveBeenCalled()
    expect(d.chiuso()).toBe(true)
  })

  it('6) in sola lettura non si fa niente', async () => {
    attivita = { label: 'apri', icon: 'i' }
    const d = await apri({}, { readonly: true })
    expect(d.chrome().readonly).toBe(true)
    expect(d.chrome().footer).toBe('chiudi')
    expect(d.nome('Select').exists()).toBe(false)
    expect(d.nome('DrawerActionsBar').vm.$attrs.actions.filter((a) => a.visible)).toEqual([])
  })

  it('7) «apri documento» porta il contesto del passo', async () => {
    attivita = { label: 'apri', icon: 'i', requiresActiveClient: true }
    const d = await apri({
      template_azione_ui_key: 'K', pratica_billing_account_id: 11, pratica_istanza_utility_id: 12,
    })
    expect(d.azione('apri-attivita').visible).toBe(true)
    d.azione('apri-attivita').command()
    expect(d.w.emitted('open-attivita')).toEqual([[{
      key: 'K', praticaId: 7, flussoId: 30, templateFlussoId: 3, billingAccountId: 11, istanzaUtilityId: 12,
    }]])
  })

  it('8) un rifiuto lascia il drawer aperto', async () => {
    cambiaStatoFlusso.mockResolvedValue(null)
    const d = await apri()
    await d.scegli('POSITIVO')
    await d.salva()
    expect(d.w.emitted('saved')).toBeUndefined()
    expect(d.w.emitted('update:visible')).toBeUndefined()
  })

  it('9) riaperto su un altro passo riparte pulito', async () => {
    const d = await apri()
    await d.scegli('POSITIVO')
    await d.w.setProps({ visible: false })
    await d.w.setProps({ visible: true, flusso: passo({ id: 31 }) })
    await flushPromises()
    expect(d.nome('Select').vm.$attrs.modelValue).toBeNull()
    expect(d.chrome().modificato).toBe(false)
  })

  it('10) l\'assegnazione emette `saved` e chiude', async () => {
    const d = await apri()
    await d.nome('AssegnazioneDialog').vm.$attrs.assegna({ risorsa_umana_id: 1 })
    expect(assegnaFlusso).toHaveBeenCalledWith(7, 30, { risorsa_umana_id: 1 })
    d.nome('AssegnazioneDialog').vm.$attrs.onSaved()
    expect(d.w.emitted('saved')).toHaveLength(1)
    expect(d.chiuso()).toBe(true)
  })
})
