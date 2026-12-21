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
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'

const azioni = vi.hoisted(() => ({
  setSorgente: vi.fn(), download: vi.fn(), ristampaFedele: vi.fn(),
  listFiles: vi.fn(), downloadFile: vi.fn(),
}))
const errore = vi.hoisted(() => vi.fn())
vi.mock('../stores/documentiPerSorgente', () => ({ useDocumentiPerSorgenteStore: () => azioni }))
vi.mock('../stores/documentiSorgenteLista', () => ({
  useDocumentiSorgenteListaStore: () => ({ items: [{ id: 9, titolo: 'P-1' }], totalRecords: 1 }),
}))
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ error: errore, warn: vi.fn(), success: vi.fn(), info: vi.fn() }),
}))
vi.mock('../../core/composables/useDrawerTabLista', () => ({
  useDrawerTabLista: () => ({
    searchText: ref(''), onPage: vi.fn(), onSort: vi.fn(), paginatorProps: ref({}), tablePage: ref(0),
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
