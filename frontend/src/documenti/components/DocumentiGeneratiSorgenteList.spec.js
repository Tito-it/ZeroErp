// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: i file delle stampe si scaricano, e un rifiuto dice il messaggio del
//        backend: nella riga della lista (`DocumentiGeneratiSorgenteList`,
//        originale e ristampa fedele) e nel suo dettaglio (`DocumentoFileElenco`).
// Note: finti la lista a catalogo, gli store e il toast. ⚠️ Le rotte sono
//       `responseType: 'blob'`: anche il corpo dell'errore e' un Blob.
//
// Indice test:
//  1. «Scarica originale» e «Ristampa fedele» rifiutati: il messaggio del backend
//  2. il file del dettaglio rifiutato: il messaggio del backend
//  3. senza un messaggio leggibile resta la frase della lista
//  4. la stampa superata porta il segno, le altre no
//  5. «Genera il PDF» solo se acceso, a elenco vuoto e senza una ricerca; poi rilegge
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const azioni = vi.hoisted(() => ({
  setSorgente: vi.fn(), download: vi.fn(), ristampaFedele: vi.fn(),
  listFiles: vi.fn(), downloadFile: vi.fn(), genera: vi.fn(),
}))
const errore = vi.hoisted(() => vi.fn())
const fetchList = vi.hoisted(() => vi.fn())
const ricerca = vi.hoisted(() => ({ testo: '' }))
const righe = vi.hoisted(() => ({ elenco: [{ id: 9, titolo: 'P-1' }] }))
vi.mock('../stores/documentiPerSorgente', () => ({ useDocumentiPerSorgenteStore: () => azioni }))
vi.mock('../stores/documentiSorgenteLista', () => ({
  useDocumentiSorgenteListaStore: () => ({
    items: righe.elenco, totalRecords: righe.elenco.length, fetchList,
  }),
}))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ error: errore, warn: vi.fn(), success: vi.fn(), info: vi.fn(), systemError: vi.fn(), errorConAzioni: vi.fn() }),
}))
vi.mock('../../core/composables/useDrawerTabLista', () => ({
  useDrawerTabLista: () => ({
    searchText: ref(ricerca.testo), onPage: vi.fn(), onSort: vi.fn(), paginatorProps: ref({}), tablePage: ref(0),
    listaRef: ref(null), dirty: ref(false), onConfigLoaded: vi.fn(), pageActions: ref([]),
    perimetroBloccato: ref(false),
  }),
}))
vi.mock('../../core/composables/useAzioneRiga', () => ({ useAzioneRiga: () => ({ motivo: () => undefined }) }))
vi.mock('../../core/composables/useActionPermission', () => ({
  useActionPermission: () => ({ isAllowed: ref(false) }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: Lista } = await import('./DocumentiGeneratiSorgenteList.vue')
const { default: Elenco } = await import('./DocumentoFileElenco.vue')

const TabellaFinta = defineComponent({
  props: ['rows'],
  setup: (props, { slots }) => () => h('div', props.rows.map((data) => slots.actions?.({ data }))),
})
const Kebab = defineComponent({ name: 'KebabFinto', props: ['row', 'actions'], render: () => null })
const rifiuto = (corpo) => ({ response: { data: new Blob([corpo]) } })
const PARLANTE = JSON.stringify({ error: { message: 'file mancante' } })

function comando(key) {
  const w = monta(Lista, { sorgenteCode: 'PREVENTIVO', sorgenteId: 5, emittenteFiscaleId: 1 }, {
    global: { stubs: { DrawerTabLista: TabellaFinta, RowActionsMenu: Kebab, AnteprimaFileDialog: true } },
  })
  return w.findComponent(Kebab).props('actions').find((a) => a.key === key).command
}

describe('le stampe di un documento — il download rifiutato', () => {
  beforeEach(() => {
    vi.spyOn(console, 'error').mockImplementation(() => {})
    errore.mockReset()
  })

  it.each([['download', 'download'], ['ristampa', 'ristampaFedele']])(
    '1. %s: il messaggio del backend', async (key, verbo) => {
      azioni[verbo].mockRejectedValue(rifiuto(PARLANTE))
      await comando(key)()
      await vi.waitFor(() => expect(errore).toHaveBeenCalledWith('file mancante'))
    },
  )

  it('2. il file del dettaglio: il messaggio del backend', async () => {
    azioni.listFiles.mockResolvedValue({ results: [{ id: 3, file_name: 'a.docx' }] })
    azioni.downloadFile.mockRejectedValue(rifiuto(PARLANTE))
    const w = monta(Elenco, { sorgenteCode: 'PREVENTIVO', sorgenteId: 5, documentoId: 9 }, {
      global: { stubs: { AnteprimaFileDialog: true } },
    })
    await flushPromises()
    await w.find('button').trigger('click')
    await vi.waitFor(() => expect(errore).toHaveBeenCalledWith('file mancante'))
  })

  it('3. senza messaggio leggibile, la frase della lista', async () => {
    azioni.download.mockRejectedValue(rifiuto('<html>502</html>'))
    await comando('download')()
    await vi.waitFor(() => expect(errore).toHaveBeenCalledWith('documenti.genera_pdf.download_error'))
  })
})

describe('le stampe di un documento — la stampa superata', () => {
  it('4. il segno viene dalla riga, e solo da lei', () => {
    righe.elenco = [
      { id: 9, stato: 'GENERATO', superata: true },
      { id: 10, stato: 'GENERATO', superata: false },
    ]
    const TabellaStato = defineComponent({
      props: ['rows'],
      setup: (props, { slots }) => () => h('div', props.rows.map(
        (data) => h('p', { 'data-id': data.id }, slots['cell-stato']?.({ data })),
      )),
    })
    const w = monta(Lista, { sorgenteCode: 'FATTURA', sorgenteId: 5, emittenteFiscaleId: 1 }, {
      global: { stubs: { DrawerTabLista: TabellaStato, AnteprimaFileDialog: true } },
    })
    expect(w.find('[data-id="9"]').text()).toContain('documenti.lista.superata')
    expect(w.find('[data-id="10"]').text()).not.toContain('documenti.lista.superata')
  })
})

describe('le stampe di un documento — la prima', () => {
  const Vuota = defineComponent({ setup: (_, { slots }) => () => h('div', slots.empty?.()) })
  const apri = (props) => monta(Lista, {
    sorgenteCode: 'ORDINE_VENDITA', sorgenteId: 5, emittenteFiscaleId: 1, ...props,
  }, { global: { stubs: { DrawerTabLista: Vuota, AnteprimaFileDialog: true } } })

  it('5. «Genera il PDF»', async () => {
    righe.elenco = []
    expect(apri({}).find('button').exists()).toBe(false)
    expect(apri({ generaSeVuota: true, scelta: true }).find('button').exists()).toBe(false)
    ricerca.testo = 'abc'
    expect(apri({ generaSeVuota: true }).find('button').exists()).toBe(false)
    ricerca.testo = ''

    const w = apri({ generaSeVuota: true })
    azioni.genera.mockRejectedValueOnce(new Error('no'))
    await w.find('button').trigger('click')
    await flushPromises()
    expect(fetchList).not.toHaveBeenCalled()
    azioni.genera.mockResolvedValue({ id: 1 })
    await w.find('button').trigger('click')
    await flushPromises()
    expect(azioni.setSorgente).toHaveBeenLastCalledWith('ORDINE_VENDITA', 5)
    expect(fetchList).toHaveBeenCalledTimes(1)
  })
})
