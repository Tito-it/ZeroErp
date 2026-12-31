// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del drawer della pratica: creazione, e scheda in modifica
//        (`PraticaScheda`). Scritto PRIMA dell'estrazione della scheda
//        (2026-12-30), per provare che non cambia niente.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) all'apertura legge il dettaglio; Salva manda i campi modificabili (priorita' compresa), emette `saved` e rilegge
2) il footer: form sulla scheda Dati, «Chiudi» sulle altre
3) l'assegnazione rilegge il dettaglio senza `saved`, e le modifiche non salvate restano
4) un cambio di stato emette `saved` e rilegge; annullata, le modifiche non salvate si lasciano
5) pratica terminale: sola lettura, nessuna azione visibile
6) modifiche non salvate: segnalate, e uscire chiede conferma
7) riaperto su un'altra pratica mostra quella, dalla scheda Dati
8) creazione: soggetto e fornitura nel payload, Salva spento senza tipo
9) una lettura in ritardo non copre la pratica aperta dopo
*/

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, reactive } from 'vue'
import { flushPromises, mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (vero) => ({ ...(await vero()), useI18n: () => ({ t: (k) => k }) }))
vi.mock('vue-router', () => ({ useRoute: () => ({ path: '/' }) }))
vi.mock('../../stores/tabs', () => ({ useTabsStore: () => ({ schedaDellaRotta: () => null, segnalaModifiche: vi.fn() }) }))
vi.mock('../../core/scheda', () => ({ useSchedaId: () => null }))
const confirmAction = vi.fn()
vi.mock('../../core/composables/useConfirmAction', () => ({ useConfirmAction: () => ({ confirmAction }) }))
vi.mock('../../core/composables/useApiHandler', async () => {
  const { ref } = await import('vue')
  return { useApiHandler: () => ({ execute: (fn) => fn(), loading: ref(false), campiErrati: ref([]) }) }
})
vi.mock('../../core/composables/useLookupCodici', async () => {
  const { ref } = await import('vue')
  return { useLookupCodici: () => ({ load: vi.fn(async () => {}), items: ref([{ id: 2, codice_interno: 'NORMALE' }]) }) }
})
vi.mock('../../core/apiCore', () => ({ getSoggettoRuoloLookupById: vi.fn() }))

const store = {
  fetchDetail: vi.fn(), update: vi.fn(), create: vi.fn(), cambiaStato: vi.fn(), assegna: vi.fn(),
}
vi.mock('../stores/pratiche', () => ({ usePraticheStore: () => store }))

// Un figlio finto: rende lo slot, si ritrova per nome, e i suoi attributi si leggono.
const finto = (name) => ({
  default: defineComponent({ name, inheritAttrs: false, setup: (_, { slots }) => () => h('div', slots.default?.()) }),
})
vi.mock('../../core/components/AppDrawer.vue', () => ({
  default: defineComponent({
    name: 'AppDrawer',
    inheritAttrs: false,
    // Come il vero: il contenuto c'e' solo a drawer aperto.
    setup: (_, { attrs, slots }) => () => (attrs.visible ? h('div', slots.default?.()) : null),
  }),
}))
vi.mock('../../core/components/FormFooter.vue', () => finto('FormFooter'))
vi.mock('../../core/components/DrawerEntityHeader.vue', () => finto('DrawerEntityHeader'))
vi.mock('../../core/components/DrawerActionsBar.vue', () => finto('DrawerActionsBar'))
vi.mock('../../anagrafiche/components/SoggettoResolver.vue', () => finto('SoggettoResolver'))
vi.mock('../../core/components/SoggettoRuoloLookup.vue', () => finto('SoggettoRuoloLookup'))
vi.mock('../../core/components/IstanzaUtilityLookup.vue', () => finto('IstanzaUtilityLookup'))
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
vi.mock('primevue/tabpanels', () => finto('TabPanels'))
vi.mock('primevue/tag', () => finto('Tag'))
vi.mock('primevue/button', () => finto('Button'))

const { default: PraticaDrawer } = await import('./PraticaDrawer.vue')

function dettaglio(id, altro = {}) {
  return {
    id, codice: `PRA-${id}`, stato_codice_interno: 'APERTA', stato_descrizione: 'Aperta',
    tipo_prestazione_id: 4, priorita_id: 2, descrizione: `Descrizione ${id}`, data_scadenza: '2026-12-31', ...altro,
  }
}

async function apri(props = {}) {
  const w = mount(PraticaDrawer, { props: { visible: false, mode: 'edit', praticaId: 7, ...props } })
  await w.setProps({ visible: true })
  await flushPromises()
  const nome = (n) => w.findComponent({ name: n })
  const chrome = () => nome('AppDrawer').vm.$attrs
  return {
    w, nome, chrome,
    azioni: () => nome('DrawerActionsBar').vm.$attrs.actions.filter((a) => a.visible),
    azione: (k) => nome('DrawerActionsBar').vm.$attrs.actions.find((a) => a.key === k),
    async scrivi(testo) { nome('Textarea').vm.$attrs['onUpdate:modelValue'](testo); await flushPromises() },
    async salva() { chrome().onSave(); await flushPromises() },
    testo: () => nome('Textarea').vm.$attrs.modelValue,
  }
}

describe('PraticaDrawer', () => {
  beforeEach(() => {
    confirmAction.mockReset()
    Object.values(store).forEach((f) => f.mockReset().mockResolvedValue({ id: 7 }))
    store.fetchDetail.mockImplementation(async (id) => dettaglio(id))
  })

  it('1) legge il dettaglio e salva i soli campi modificabili', async () => {
    const d = await apri()
    expect(store.fetchDetail).toHaveBeenCalledExactlyOnceWith(7)
    await d.scrivi('Nuova')
    await d.salva()
    expect(store.fetchDetail).toHaveBeenCalledTimes(2)
    expect(store.update).toHaveBeenCalledExactlyOnceWith(7, {
      priorita_id: 2, descrizione: 'Nuova', data_scadenza: '2026-12-31',
    })
    expect(d.w.emitted('saved')).toEqual([[{ id: 7 }]])
    expect(d.chrome().modificato).toBe(false)
  })

  it('2) il footer segue la scheda', async () => {
    const d = await apri()
    expect(d.chrome().footer).toBe('form')
    d.nome('Tabs').vm.$attrs['onUpdate:value']('note')
    await flushPromises()
    expect(d.chrome().footer).toBe('chiudi')
  })

  it('3) l\'assegnazione rilegge il dettaglio e lascia le modifiche', async () => {
    const d = await apri()
    await d.scrivi('Non salvata')
    store.fetchDetail.mockImplementation(async (id) => dettaglio(id, { risorsa_umana_id: 10 }))
    d.nome('AssegnazioneDialog').vm.$attrs.onSaved()
    await flushPromises()
    expect(store.fetchDetail).toHaveBeenCalledTimes(2)
    expect(d.nome('AssegnazioneDialog').vm.$attrs['current-risorsa-id']).toBe(10)
    expect(d.testo()).toBe('Non salvata')
    expect(d.w.emitted('saved')).toBeUndefined()
    await d.nome('AssegnazioneDialog').vm.$attrs.assegna({ risorsa_umana_id: 1 })
    expect(store.assegna).toHaveBeenCalledWith(7, { risorsa_umana_id: 1 })
  })

  it('4) un cambio di stato rilegge ed emette `saved`', async () => {
    const d = await apri()
    await d.scrivi('Non salvata')
    store.fetchDetail.mockImplementation(async (id) => dettaglio(id, { stato_codice_interno: 'ANNULLATA' }))
    d.azione('annulla').command()
    confirmAction.mock.calls[0][0].onAccept()
    await flushPromises()
    expect(store.cambiaStato).toHaveBeenCalledWith(7, { nuovo_stato: 'ANNULLATA' })
    expect(store.fetchDetail).toHaveBeenCalledTimes(2)
    expect(d.w.emitted('saved')).toHaveLength(1)
    expect(d.chrome().modificato).toBe(false)
    expect(d.testo()).toBe('Descrizione 7')
    d.nome('SospensionePraticaDialog').vm.$attrs.onSaved({ id: 7 })
    await flushPromises()
    expect(store.fetchDetail).toHaveBeenCalledTimes(3)
    expect(d.w.emitted('saved')).toHaveLength(2)
  })

  it('5) una pratica terminale e\' in sola lettura, senza azioni', async () => {
    store.fetchDetail.mockImplementation(async (id) => dettaglio(id, { stato_codice_interno: 'CHIUSA' }))
    const d = await apri()
    expect(d.chrome().readonly).toBe(true)
    expect(d.azioni()).toEqual([])
  })

  it('6) le modifiche non salvate si segnalano, e uscire chiede', async () => {
    const d = await apri()
    const esci = vi.fn()
    d.chrome()['conferma-uscita'](esci)
    expect(esci).toHaveBeenCalledTimes(1)
    await d.scrivi('Nuova')
    expect(d.chrome().modificato).toBe(true)
    d.chrome()['conferma-uscita'](esci)
    expect(esci).toHaveBeenCalledTimes(1)
    confirmAction.mock.calls[0][0].onAccept()
    expect(esci).toHaveBeenCalledTimes(2)
  })

  it('7) riaperto su un\'altra pratica mostra quella, dalla scheda Dati', async () => {
    const d = await apri()
    await d.scrivi('Abbandonata')
    d.nome('Tabs').vm.$attrs['onUpdate:value']('note')
    await d.w.setProps({ visible: false })
    await d.w.setProps({ visible: true, praticaId: 8 })
    await flushPromises()
    expect(d.testo()).toBe('Descrizione 8')
    expect(d.nome('Tabs').vm.$attrs.value).toBe('dati')
    expect(d.chrome().modificato).toBe(false)
  })

  it('8) la creazione manda soggetto e fornitura', async () => {
    const d = await apri({ mode: 'create', praticaId: null, presetTipoPrestazioneId: null })
    expect(store.fetchDetail).not.toHaveBeenCalled()
    expect(d.chrome()['save-disabled']).toBe(true)
    expect(d.chrome().footer).toBe('form')
    expect(d.chrome().modificato).toBe(false)
    d.nome('LookupSelect').vm.$attrs['onUpdate:modelValue'](4)
    d.nome('SoggettoRuoloLookup').vm.$attrs['onUpdate:modelValue'](reactive({
      soggetto_id: 's', soggetto_ruolo_id: 3, ruolo_codice_interno: 'CL', billing_account_unico_id: 11,
    }))
    await flushPromises()
    expect(d.chrome().modificato).toBe(true)
    await d.salva()
    expect(store.create).toHaveBeenCalledExactlyOnceWith({
      tipo_prestazione_id: 4, priorita_id: 2, descrizione: null, data_scadenza: null,
      soggetto_id: 's', soggetto_ruolo_id: 3, billing_account_id: 11,
    })
    expect(d.w.emitted('saved')).toEqual([[{ id: 7 }]])
  })

  it('9) una lettura in ritardo non copre la pratica aperta dopo', async () => {
    let lenta
    store.fetchDetail.mockImplementation((id) => (
      id === 7 ? new Promise((r) => { lenta = r }) : Promise.resolve(dettaglio(id))
    ))
    const d = await apri()
    await d.w.setProps({ visible: false })
    await d.w.setProps({ visible: true, praticaId: 8 })
    await flushPromises()
    lenta(dettaglio(7))
    await flushPromises()
    expect(d.testo()).toBe('Descrizione 8')
  })
})
