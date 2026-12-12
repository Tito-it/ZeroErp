// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `SpecializzazioneDrawer` (vettore, PSP). In MODIFICA: «Salva» e'
//        sempre acceso; senza modifiche chiude senza chiamare il backend (la
//        PATCH vuota e' un 400), con una modifica manda le sole chiavi cambiate.
//        In CREAZIONE: si vede la sola ricerca del soggetto, il drawer si apre
//        dopo la scelta (D-BE-T13-5).
// Note: D-BE-T13-4 (a), Tid 2026-11-30. Il caso: dopo la nascita il drawer si
//       riapre in modifica, e col «Salva» grigio sembrava che il PSP non fosse
//       nato. ⚠️ `AppDrawer` e' FINTO (prop ed evento `save`); lo store e il
//       client sono finti: si prova che cosa il drawer manda, non il backend.
//
// Indice test:
//  1. modifica, nessun cambiamento: «Salva» acceso, chiude, nessuna PATCH
//  2. modifica, `attivo` cambiato: la PATCH col solo `attivo`
//  3. creazione: drawer chiuso e ricerca montata finche' manca il soggetto,
//     poi il drawer si apre
// ------------------------------------------------------------
import { describe, it, expect, vi } from 'vitest'
import { flushPromises, mount } from '@vue/test-utils'

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../core/composables/useApiHandler', async () => {
  const { ref } = await import('vue')
  return {
    useApiHandler: () => ({
      execute: async (fn) => { await fn(); return { updated: true } },
      loading: ref(false),
      campiErrati: ref([]),
    }),
  }
})
vi.mock('../../core/composables/useCodiceField', () => ({
  useCodiceField: () => ({ loaded: { value: true }, load: vi.fn(), isEditable: { value: false } }),
}))
// «Modifiche non salvate» finto: nessuna modifica, come appena aperto.
vi.mock('../../core/composables/useDrawerFormPreserve', async () => {
  const { ref } = await import('vue')
  return { useDrawerFormPreserve: () => ({ fissa: vi.fn(), modificato: ref(false), chiudiConConferma: vi.fn() }) }
})
// La nascita finta: `avvia` accende l'attesa, come il BB (provato nel suo spec).
const nascitaFinta = {}
vi.mock('../composables/useNascitaRuolo', async () => {
  const { ref } = await import('vue')
  return {
    useNascitaRuolo: () => {
      Object.assign(nascitaFinta, {
        reset: vi.fn(), fotografia: () => ({}), soggetto: ref(null), inAttesa: ref(false),
        motivoPermesso: ref(undefined),
        avvia: vi.fn(() => { nascitaFinta.inAttesa.value = true }),
      })
      return nascitaFinta
    },
  }
})
vi.mock('../../core/components/AppDrawer.vue', async () => {
  const { defineComponent, h } = await import('vue')
  return {
    default: defineComponent({
      name: 'AppDrawer',
      props: ['saveDisabled', 'visible'],
      emits: ['save', 'update:visible', 'cancel'],
      setup(_, { slots }) { return () => h('div', slots.default?.()) },
    }),
  }
})
vi.mock('./NascitaSoggettoSezione.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ render: () => null }) }
})
vi.mock('./SceltaSoggettoResolver.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ name: 'SceltaSoggettoResolver', render: () => null }) }
})
vi.mock('./NascitaRecapitiSezione.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ render: () => null }) }
})
vi.mock('./SoggettoPreviewBadges.vue', async () => {
  const { defineComponent } = await import('vue')
  return { default: defineComponent({ render: () => null }) }
})

const { default: SpecializzazioneDrawer } = await import('./SpecializzazioneDrawer.vue')

const DETTAGLIO = { id: 7, codice: 'PSP-1', descrizione: 'D', attivo: true, soggetto_ruolo_id: 70 }

async function apriInModifica() {
  const store = { fetchDetail: vi.fn(async () => ({ ...DETTAGLIO })), update: vi.fn(async () => ({})) }
  const w = mount(SpecializzazioneDrawer, {
    props: {
      visible: false, mode: 'edit', itemId: 7, store,
      tipoRuolo: 'PSP', tabellaCodice: 'psp', prefisso: 'pagamenti.psp', icona: 'pi pi-qrcode',
    },
    global: { stubs: { InputText: true, ToggleSwitch: true } },
  })
  // Come nella pagina: il drawer nasce chiuso e si apre.
  await w.setProps({ visible: true })
  await flushPromises()
  return { w, store }
}

describe('SpecializzazioneDrawer in modifica', () => {
  it('nessun cambiamento: «Salva» acceso, chiude, nessuna PATCH', async () => {
    const { w, store } = await apriInModifica()
    const drawer = w.findComponent({ name: 'AppDrawer' })
    expect(drawer.props('saveDisabled')).toBe(false)
    drawer.vm.$emit('save')
    await flushPromises()
    expect(store.update).not.toHaveBeenCalled()
    expect(w.emitted('update:visible')).toEqual([[false]])
    expect(w.emitted('saved')).toBeUndefined()
  })

  it('attivo cambiato: la PATCH col solo attivo', async () => {
    const { w, store } = await apriInModifica()
    w.vm.$.setupState.form.attivo = false
    await flushPromises()
    w.findComponent({ name: 'AppDrawer' }).vm.$emit('save')
    await flushPromises()
    expect(store.update).toHaveBeenCalledWith(7, { attivo: false })
    expect(w.emitted('saved')).toHaveLength(1)
  })
})

describe('SpecializzazioneDrawer in creazione', () => {
  it('drawer chiuso e ricerca montata finche\' manca il soggetto, poi il drawer si apre', async () => {
    const store = { fetchDetail: vi.fn(), create: vi.fn() }
    const w = mount(SpecializzazioneDrawer, {
      props: {
        visible: false, mode: 'create', itemId: null, store,
        tipoRuolo: 'PSP', tabellaCodice: 'psp', prefisso: 'pagamenti.psp', icona: 'pi pi-qrcode',
      },
      global: { stubs: { InputText: true, ToggleSwitch: true } },
    })
    await w.setProps({ visible: true })
    await flushPromises()
    const drawer = w.findComponent({ name: 'AppDrawer' })
    expect(nascitaFinta.avvia).toHaveBeenCalled()
    expect(drawer.props('visible')).toBe(false)
    expect(w.findComponent({ name: 'SceltaSoggettoResolver' }).exists()).toBe(true)
    nascitaFinta.soggetto.value = { id: 'u-1' }
    nascitaFinta.inAttesa.value = false
    await flushPromises()
    expect(drawer.props('visible')).toBe(true)
  })
})
