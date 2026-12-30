// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio della scheda della pratica NELLA PAGINA: la scheda «Lavoro»,
//        il Salva in fondo ai Dati, le schede montate quando si aprono. Il
//        resto lo prova `PraticaDrawer.spec`.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) con lo slot `lavoro` si apre sul lavoro; senza, sui dati
2) una scheda si monta quando la si apre, e poi resta; cambiando pratica si riparte
3) riletta la pratica, le schede di storia si rimontano e una nota a meta' no
4) `con-salva`: Salva spento senza modifiche, e «Annulla le modifiche» rimette com'era
5) in sola lettura il Salva non c'e', e il lavoro non e' coperto dalla protezione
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
const store = { update: vi.fn(async () => ({})) }
vi.mock('../stores/pratiche', () => ({ usePraticheStore: () => store }))
const finto = (name) => ({
  default: defineComponent({ name, inheritAttrs: false, setup: (_, { slots }) => () => h('div', slots.default?.()) }),
})
vi.mock('../../core/components/FormFooter.vue', () => finto('FormFooter'))
vi.mock('../../core/components/DrawerEntityHeader.vue', () => finto('DrawerEntityHeader'))
vi.mock('../../core/components/DrawerActionsBar.vue', () => finto('DrawerActionsBar'))
vi.mock('../../core/components/LookupSelect.vue', () => finto('LookupSelect'))
vi.mock('./PraticaFlussiTab.vue', () => finto('PraticaFlussiTab'))
vi.mock('./PraticaNoteTab.vue', () => finto('PraticaNoteTab'))
vi.mock('./PraticaAllegatiTab.vue', () => finto('PraticaAllegatiTab'))
vi.mock('./PraticaSospensioniTab.vue', () => finto('PraticaSospensioniTab'))
vi.mock('./PraticaGiornaleTab.vue', () => finto('PraticaGiornaleTab'))
vi.mock('./AssegnazioneDialog.vue', () => finto('AssegnazioneDialog'))
vi.mock('./SospensionePraticaDialog.vue', () => finto('SospensionePraticaDialog'))
vi.mock('primevue/textarea', () => finto('Textarea'))
vi.mock('primevue/inputtext', () => finto('InputText'))
vi.mock('primevue/datepicker', () => finto('DatePicker'))
vi.mock('primevue/tabs', () => finto('Tabs'))
vi.mock('primevue/tab', () => finto('Tab'))
vi.mock('primevue/tablist', () => finto('TabList'))
vi.mock('primevue/tabpanel', () => finto('TabPanel'))
vi.mock('primevue/tabpanels', () => ({
  default: defineComponent({ name: 'TabPanels', setup: (_, { slots }) => () => h('div', slots.default?.()) }),
}))
vi.mock('primevue/tag', () => finto('Tag'))

const { default: PraticaScheda } = await import('./PraticaScheda.vue')

const pratica = (id = 7, altro = {}) => ({
  id, stato_codice_interno: 'APERTA', priorita_id: 2, descrizione: `Descrizione ${id}`, ...altro,
})

function monta(props = {}, slots = { lavoro: () => h('b', 'lavoro') }) {
  const w = mount(PraticaScheda, { props: { pratica: pratica(), conSalva: true, ...props }, slots })
  const nome = (n) => w.findComponent({ name: n })
  return {
    w, nome,
    async apri(scheda) { nome('Tabs').vm.$attrs['onUpdate:value'](scheda); await flushPromises() },
    async scrivi(testo) { nome('Textarea').vm.$attrs['onUpdate:modelValue'](testo); await flushPromises() },
  }
}

describe('PraticaScheda nella pagina', () => {
  beforeEach(() => store.update.mockClear())

  it('1) si apre sul lavoro, se c\'e\'', () => {
    expect(monta().nome('Tabs').vm.$attrs.value).toBe('lavoro')
    expect(monta({}, {}).nome('Tabs').vm.$attrs.value).toBe('dati')
  })

  it('2) una scheda si monta quando la si apre', async () => {
    const d = monta()
    expect(d.nome('PraticaNoteTab').exists()).toBe(false)
    await d.apri('note')
    await d.apri('dati')
    expect(d.nome('PraticaNoteTab').exists()).toBe(true)
    await d.w.setProps({ pratica: pratica(8) })
    expect(d.nome('PraticaNoteTab').exists()).toBe(false)
    expect(d.nome('Tabs').vm.$attrs.value).toBe('lavoro')
  })

  it('3) riletta la pratica, la storia si rimonta e la nota resta', async () => {
    const d = monta()
    await d.apri('note')
    await d.apri('giornale')
    await d.apri('lavoro')
    await d.w.setProps({ pratica: pratica() })
    expect(d.nome('PraticaGiornaleTab').exists()).toBe(false)
    expect(d.nome('PraticaNoteTab').exists()).toBe(true)
  })

  it('4) Salva e «Annulla le modifiche»', async () => {
    const d = monta()
    const footer = () => d.nome('FormFooter').vm.$attrs
    expect(footer().disabled).toBe(true)
    await d.scrivi('Nuova')
    expect(footer().disabled).toBe(false)
    footer().onCancel()
    await flushPromises()
    expect(d.nome('Textarea').vm.$attrs.modelValue).toBe('Descrizione 7')
    expect(footer().disabled).toBe(true)
    await d.scrivi('Nuova')
    footer().onSave()
    await flushPromises()
    expect(store.update).toHaveBeenCalledWith(7, { priorita_id: 2, descrizione: 'Nuova', data_scadenza: null })
    expect(d.w.emitted('ricarica')).toHaveLength(1)
    expect(footer().disabled).toBe(true)
  })

  it('5) in sola lettura', async () => {
    const d = monta({ pratica: pratica(7, { stato_codice_interno: 'CHIUSA' }) })
    expect(d.nome('FormFooter').exists()).toBe(false)
    expect(d.nome('TabPanels').classes()).not.toContain('app-readonly')
    await d.apri('dati')
    expect(d.nome('TabPanels').classes()).toContain('app-readonly')
  })
})
