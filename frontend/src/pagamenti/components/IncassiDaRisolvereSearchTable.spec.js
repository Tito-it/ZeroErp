// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio della GIUNTURA fra l'elenco degli incassi da risolvere e i
//        due dialoghi nati per il drawer della distinta: la riga dell'elenco
//        ha `contabile_riga_id` e non `id`, e nessuno stato. Senza adattatore
//        il verbo partirebbe con `undefined` al posto della riga.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) la lista ha la sua chiave di riga, e si legge al montaggio
2) «Ripensa» apre il dialogo con id, distinta e situazione a parole
3) «Chiudi lo scarto» apre il suo dialogo con l'id della riga
4) dopo ognuno dei due gesti la lista si rilegge
5) in sola lettura il kebab e' vuoto
*/

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, reactive, ref } from 'vue'
import { mount } from '@vue/test-utils'

const RIGA = {
  contabile_riga_id: 7, contabile_id: 3, importo: 10, situazione: 'NON_NOSTRO',
  chiusura_scarto_blocco_reason: null,
}
const store = reactive({ items: [RIGA], totalRecords: 1, loading: false, filters: {}, fetchList: vi.fn() })
const readonly = ref(false)

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({ t: (k) => k, te: () => true }),
}))
vi.mock('../stores/incassiDaRisolvere', () => ({ useIncassiDaRisolvereStore: () => store }))
vi.mock('../../core/composables/useReadonlyMode', () => ({
  useInjectBlocked: () => ref(false), useInjectReadonly: () => readonly,
}))
vi.mock('../../core/composables/useListaConfigurabilePage', () => ({
  useListaConfigurabilePage: () => ({
    searchText: ref(''), onPage: vi.fn(), onSort: vi.fn(), applyFilters: vi.fn(),
    paginatorProps: ref({}), tablePage: ref(0), listaRef: ref(null), dirty: ref(false),
    onConfigLoaded: vi.fn(), pageActions: ref([]), perimetroBloccato: ref(false),
  }),
}))
vi.mock('../../core/composables/useStoreFilterBindings', () => ({
  useStoreFilterBindings: () => ({ bindSelect: () => ({ value: ref(null), onChange: vi.fn() }) }),
}))
vi.mock('../../core/composables/useAzioneRiga', () => ({
  useAzioneRiga: () => ({ motivo: () => undefined, bloccata: () => false }),
}))

// I figli: gusci con le sole prop che qui contano.
function stub(nome, props = [], slots = null) {
  return defineComponent({
    name: nome,
    props,
    emits: ['ripensata', 'chiuso', 'update:visible'],
    setup: (p, { slots: s }) => () => h('div', slots ? slots(p, s) : []),
  })
}
const STUBS = {
  AccessoBloccatoPanel: stub('AccessoBloccatoPanel'),
  FiltriLista: stub('FiltriLista'),
  PageActionsBar: stub('PageActionsBar'),
  ListaConfigurabile: stub('ListaConfigurabile', ['rows', 'dataKey', 'codice'],
    (p, s) => p.rows.flatMap((data) => [s['cell-situazione']({ data }), s.actions({ data })])),
  RowActionsMenu: stub('RowActionsMenu', ['row', 'actions']),
  RipensaRigaDialog: stub('RipensaRigaDialog', ['visible', 'riga', 'contabileId']),
  ChiudiScartoDialog: stub('ChiudiScartoDialog', ['visible', 'riga']),
  Tag: stub('Tag', ['value', 'severity']),
}

const { default: Tabella } = await import('./IncassiDaRisolvereSearchTable.vue')

let w
const monta = () => { w = mount(Tabella, { global: { stubs: STUBS } }) }
const figlio = (nome) => w.findComponent(STUBS[nome])
const azione = (key) => figlio('RowActionsMenu').props('actions').find((a) => a.key === key)

describe('IncassiDaRisolvereSearchTable — i gesti sulla riga', () => {
  beforeEach(() => { readonly.value = false; store.fetchList.mockClear() })
  afterEach(() => w.unmount())

  it('1) la lista ha la sua chiave di riga, e si legge al montaggio', () => {
    monta()
    expect(figlio('ListaConfigurabile').props('dataKey')).toBe('contabile_riga_id')
    expect(store.fetchList).toHaveBeenCalledTimes(1)
  })

  it('2) «Ripensa» apre il dialogo con id, distinta e situazione a parole', async () => {
    monta()
    azione('ripensa').command()
    await w.vm.$nextTick()
    const d = figlio('RipensaRigaDialog')
    expect(d.props('visible')).toBe(true)
    expect(d.props('contabileId')).toBe(3)
    expect(d.props('riga')).toMatchObject({
      id: 7, stato_descrizione: 'pagamenti.incassi_da_risolvere.situazione_non_nostro',
    })
    expect(figlio('ChiudiScartoDialog').props('visible')).toBe(false)
  })

  it('3) «Chiudi lo scarto» apre il suo dialogo con l\'id della riga', async () => {
    monta()
    azione('chiudi-scarto').command()
    await w.vm.$nextTick()
    const d = figlio('ChiudiScartoDialog')
    expect(d.props('visible')).toBe(true)
    expect(d.props('riga').id).toBe(7)
    expect(figlio('RipensaRigaDialog').props('visible')).toBe(false)
  })

  it('4) dopo ognuno dei due gesti la lista si rilegge', () => {
    monta()
    store.fetchList.mockClear()
    figlio('RipensaRigaDialog').vm.$emit('ripensata')
    figlio('ChiudiScartoDialog').vm.$emit('chiuso')
    expect(store.fetchList).toHaveBeenCalledTimes(2)
  })

  it('5) in sola lettura il kebab e\' vuoto', () => {
    readonly.value = true
    monta()
    expect(figlio('RowActionsMenu').props('actions')).toEqual([])
  })
})
