// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: `RecuperoNumeriDialog` — la procedura di recupero dei numeri di
//        fattura dalla riga del contatore (brief-db-fattura-numerata-non-
//        inviata §13.2 K-14). Si prova ciò che la schermata promette: mostra
//        la risposta com'è, manda al gesto ciò che l'operatore ha davanti, e
//        dopo un rifiuto rilegge e fa riconfermare.
// Note: si monta il dialog vero; sono finti il client API, il permesso e i
//       due gusci (`AppDialog`, `MotivoDialog`).
//
// Indice test:
//   1) all'apertura chiede i punti del contatore, e li mostra come arrivano:
//      il punto che ferma coi suoi motivi (frase dai `valori`) e senza «Scegli»
//   2) contatore senza numeri: lo dice, e il pulsante che libera è spento
//   3) il rifiuto della domanda si legge nel dialog
//   4) scelto un punto: contatori prima → dopo, lotti, fatture, avvisi
//   5) ⭐ il gesto parte col `numero_da` e i `fatture_ids` dell'INSIEME, col
//      motivo e con una Idempotency-Key; a successo emette e chiude
//   6) ⭐ gesto rifiutato: rilegge punti e insieme, lo dice, resta aperto
//   7) rifiuto che nomina il motivo: non rilegge
//   8) senza l'azione, o in sola lettura: solo «Chiudi»
//   9) la risposta di un contatore chiuso non finisce su quello riaperto
//  10) rilettura fallita dopo un rifiuto: parla l'errore, non «è stata riletta»
//  11) riaperto mentre rilegge dopo un rifiuto: «è stata riletta» non passa
//      all'apertura nuova
//  12) ⭐ PDF uscito: non si conferma senza la dichiarazione, che parte col gesto
//      e si azzera cambiando punto
//  13) ⭐ PDF uscito DOPO la domanda: il rifiuto nomina il campo, ma si rilegge e
//      compare la casella
//  14) senza PDF uscito: nessuna casella, e il gesto non dichiara
//  15) uscire chiede solo con la dichiarazione segnata (D-14)
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { flushPromises } from '@vue/test-utils'
import Checkbox from 'primevue/checkbox'

const getRecuperoPunti = vi.fn()
const getRecuperoInsieme = vi.fn()
const recuperaNumeri = vi.fn()
vi.mock('../api/recuperoNumeri', () => ({
  getRecuperoPunti: (...a) => getRecuperoPunti(...a),
  getRecuperoInsieme: (...a) => getRecuperoInsieme(...a),
  recuperaNumeri: (...a) => recuperaNumeri(...a),
}))
const permesso = ref(true)
vi.mock('../../core/composables/useActionPermission', () => ({
  useActionPermission: () => ({ isAllowed: permesso }),
}))
const solaLettura = ref(false)
vi.mock('../../core/composables/useReadonlyMode', () => ({
  useInjectReadonly: () => solaLettura,
}))

const confirmAction = vi.fn()
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({ confirmAction }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: RecuperoNumeriDialog } = await import('./RecuperoNumeriDialog.vue')

const AppDialogFinto = defineComponent({
  name: 'AppDialogFinto',
  props: ['visible', 'header', 'closeOnly', 'saveDisabled', 'saveLabel', 'confermaUscita'],
  emits: ['save', 'update:visible'],
  setup(_, { slots }) { return () => h('div', slots.default?.()) },
})
const MotivoDialogFinto = defineComponent({
  name: 'MotivoDialogFinto',
  props: ['visible', 'obbligatorio', 'invalid'],
  emits: ['conferma', 'update:visible'],
  setup(props, { slots }) {
    return () => h('section', props.visible ? slots.default?.() : [])
  },
})

const risposta = (data) => Promise.resolve({ data: { data } })
const rifiuto = (code, message, fields) =>
  Promise.reject({ response: { status: 409, data: { error: { code, message, fields } } } })

const REGISTRO = { id: 7, codice: 'FT', descrizione: 'Fatture' }
const MOTIVO = {
  codice: 'E_FATTURE_LEGAMI_FERMANO', reason: 'LEGAMI_FERMANO', dettaglio: 1,
  reason_key: 'vendite.fatture.recupero_reason.legami_fermano',
  valori: ['1', 'una riga di distinta'],
}
const PUNTI = [
  { numero_da: 109, liberabile: true, lotti_ids: [1], fatture_ids: [11], contatori: [], motivi: [], avvisi: [] },
  { numero_da: 108, liberabile: false, lotti_ids: [1, 2], fatture_ids: [11, 12], contatori: [], motivi: [MOTIVO], avvisi: [] },
]
const INSIEME = {
  numero_da: 109, liberabile: true, lotti_ids: [1], fatture_ids: [11], motivi: [],
  avvisi: [{ avviso: 'PDF_USCITO', avviso_key: 'vendite.fatture.recupero_avviso.pdf_uscito', dettaglio: 1, valori: ['1'] }],
  contatori: [{
    progressivo_id: 10, registro_id: 7, registro_codice: 'FT', anno: 2026, serie: 'A',
    last_numero: 109, last_numero_nuovo: 108, ultima_data: '2026-09-30', ultima_data_nuova: '2026-09-14',
  }],
  fatture: [{ id: 11, anno: 2026, serie: 'A', numero: 109, data: '2026-09-30', totale_doc: '263.94', registro_codice: 'FT', cliente: 'Rossi', lotto_id: 1 }],
  lotti: [{ id: 1, codice: 'LTF-1', tipo_lotto: 'MASSIVO', competenza_mese: '2026-09-01' }],
}

async function apri() {
  const w = monta(
    RecuperoNumeriDialog,
    { visible: false, registroId: 7, anno: 2026, serie: 'A' },
    {
      global: { stubs: { AppDialog: AppDialogFinto, MotivoDialog: MotivoDialogFinto } },
      // Le due frasi che il test 1 prova: segnaposto come nei locales.
      messages: {
        vendite: { fatture: { recupero_reason: { legami_fermano: 'Fermano {0} fattura/e ({1}).' } } },
        amministrazione: { registri_numerazione: { recupero: { titolo: 'Recupero {registro} {contatore}' } } },
      },
    },
  )
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
const guscio = (w) => w.findComponent(AppDialogFinto)
const motivoDialog = (w) => w.findComponent(MotivoDialogFinto)

const casella = (w) => w.find('[data-test="dichiarazione"]')
async function dichiara(w) {
  if (casella(w).exists()) await w.findComponent(Checkbox).vm.$emit('update:modelValue', true)
  await flushPromises()
}

async function scegliEConferma(w, motivo = 'lotto da rifare') {
  await w.find('[data-test="scegli-109"]').trigger('click')
  await flushPromises()
  await dichiara(w)
  guscio(w).vm.$emit('save')
  await flushPromises()
  motivoDialog(w).vm.$emit('conferma', motivo)
  await flushPromises()
}

describe('RecuperoNumeriDialog', () => {
  beforeEach(() => {
    permesso.value = true
    solaLettura.value = false
    getRecuperoPunti.mockReset().mockImplementation(() => risposta({ registro: REGISTRO, punti: PUNTI }))
    getRecuperoInsieme.mockReset().mockImplementation(() => risposta(INSIEME))
    recuperaNumeri.mockReset()
    confirmAction.mockReset()
  })

  it('1) mostra i punti come arrivano, e il punto che ferma coi suoi motivi', async () => {
    const w = await apri()
    expect(getRecuperoPunti).toHaveBeenCalledWith(7, { anno: 2026, serie: 'A' })
    const righe = w.find('[data-test="punti"]').findAll('tbody tr')
    expect(righe.map((r) => r.find('td').text())).toEqual(['109', '108'])
    expect(w.find('[data-test="scegli-109"]').exists()).toBe(true)
    expect(w.find('[data-test="scegli-108"]').exists()).toBe(false)
    // La frase viene dai `valori`: il `dettaglio` (1) non c'entra.
    expect(righe[1].text()).toContain('Fermano 1 fattura/e (una riga di distinta).')
    expect(guscio(w).props('header')).toBe('Recupero FT 2026/A')
  })

  it('2) contatore senza numeri: lo dice, e non si conferma niente', async () => {
    getRecuperoPunti.mockImplementation(() => risposta({ registro: REGISTRO, punti: [] }))
    const w = await apri()
    expect(w.find('[data-test="nessun-punto"]').exists()).toBe(true)
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('3) il rifiuto della domanda si legge nel dialog', async () => {
    getRecuperoPunti.mockImplementation(() =>
      rifiuto('E_RECUPERO_REGISTRO_NON_DI_FATTURE', 'Il registro DDT non è di fatture.'))
    const w = await apri()
    expect(w.find('[data-test="errore-punti"]').text()).toContain('non è di fatture')
    expect(w.find('[data-test="nessun-punto"]').exists()).toBe(false)
  })

  it('4) il punto scelto: contatori prima e dopo, lotti, fatture, avvisi', async () => {
    const w = await apri()
    expect(guscio(w).props('saveDisabled')).toBe(true)
    await w.find('[data-test="scegli-109"]').trigger('click')
    await flushPromises()
    expect(getRecuperoInsieme).toHaveBeenCalledWith(7, { anno: 2026, serie: 'A', numero_da: 109 })
    expect(w.find('[data-test="contatori"]').text()).toContain('109 → 108')
    expect(w.find('[data-test="lotti"]').text()).toContain('LTF-1')
    expect(w.find('[data-test="fatture"]').text()).toContain('Rossi')
    expect(w.find('[data-test="fatture"]').text()).toContain('n. 109')
    expect(w.findAll('[data-test="avviso"]')).toHaveLength(1)
  })

  it('5) il gesto parte con ciò che dice l\'insieme, e a successo chiude', async () => {
    // A metà di un lotto il database scende: il numero che parte è il suo.
    getRecuperoInsieme.mockImplementation(() => risposta({ ...INSIEME, numero_da: 107, fatture_ids: [11, 12] }))
    recuperaNumeri.mockImplementation(() => risposta({ recupero_id: 16 }))
    const w = await apri()
    await scegliEConferma(w)
    expect(recuperaNumeri).toHaveBeenCalledTimes(1)
    const [id, corpo, config] = recuperaNumeri.mock.calls[0]
    expect(id).toBe(7)
    expect(corpo).toEqual({
      anno: 2026, serie: 'A', numero_da: 107, motivo: 'lotto da rifare', fatture_attese: [11, 12],
      dichiarata_nessuna_copia: true,
    })
    expect(config.headers['Idempotency-Key']).toBeTruthy()
    expect(w.emitted('recuperato')).toEqual([[{ recupero_id: 16 }]])
    expect(w.emitted('update:visible').at(-1)).toEqual([false])
  })

  it('6) gesto rifiutato: rilegge punti e insieme, lo dice, resta aperto', async () => {
    recuperaNumeri.mockImplementation(() =>
      rifiuto('E_RECUPERO_INSIEME_CAMBIATO', 'L\'insieme è cambiato.'))
    const w = await apri()
    await scegliEConferma(w)
    expect(getRecuperoPunti).toHaveBeenCalledTimes(2)
    expect(getRecuperoInsieme).toHaveBeenCalledTimes(2)
    expect(w.find('[data-test="riletto"]').exists()).toBe(true)
    expect(motivoDialog(w).props('visible')).toBe(false)
    expect(w.emitted('recuperato')).toBeUndefined()
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('7) rifiuto che nomina il motivo: non rilegge, il motivo resta da correggere', async () => {
    recuperaNumeri.mockImplementation(() =>
      rifiuto('E_RECUPERO_MOTIVO_OBBLIGATORIO', 'Il motivo è obbligatorio.', ['motivo']))
    const w = await apri()
    await scegliEConferma(w)
    expect(getRecuperoPunti).toHaveBeenCalledTimes(1)
    expect(motivoDialog(w).props('visible')).toBe(true)
    expect(motivoDialog(w).props('invalid')).toBe(true)
  })

  it('8) senza l\'azione, o in sola lettura: solo «Chiudi»', async () => {
    permesso.value = false
    expect(guscio(await apri()).props('closeOnly')).toBe(true)
    permesso.value = true
    solaLettura.value = true
    expect(guscio(await apri()).props('closeOnly')).toBe(true)
    solaLettura.value = false
    expect(guscio(await apri()).props('closeOnly')).toBe(false)
  })

  it('9) la risposta di un contatore chiuso non finisce su quello riaperto', async () => {
    let rispondi
    getRecuperoPunti.mockImplementationOnce(() => new Promise((r) => { rispondi = r }))
    const w = await apri()
    await w.setProps({ visible: false })
    getRecuperoPunti.mockImplementation(() => risposta({ registro: REGISTRO, punti: [] }))
    await w.setProps({ anno: 2025, visible: true })
    await flushPromises()
    rispondi({ data: { data: { registro: REGISTRO, punti: PUNTI } } })
    await flushPromises()
    expect(w.find('[data-test="punti"]').exists()).toBe(false)
    expect(w.find('[data-test="nessun-punto"]').exists()).toBe(true)
  })

  it('10) rilettura fallita dopo un rifiuto: parla l\'errore', async () => {
    recuperaNumeri.mockImplementation(() => rifiuto('E_RECUPERO_INSIEME_CAMBIATO', 'Cambiato.'))
    const w = await apri()
    getRecuperoPunti.mockImplementation(() => rifiuto('E_X', 'Rilettura fallita.'))
    await scegliEConferma(w)
    expect(w.find('[data-test="riletto"]').exists()).toBe(false)
    expect(w.find('[data-test="errore-punti"]').text()).toContain('Rilettura fallita.')
  })

  it('11) la rilettura di un\'apertura chiusa non segna quella nuova', async () => {
    recuperaNumeri.mockImplementation(() => rifiuto('E_RECUPERO_INSIEME_CAMBIATO', 'cambiato'))
    const w = await apri()
    let lenta
    getRecuperoPunti.mockImplementationOnce(() => new Promise((r) => { lenta = r }))
    await scegliEConferma(w)
    await w.setProps({ visible: false })
    await w.setProps({ visible: true })
    await flushPromises()
    lenta({ data: { data: { registro: REGISTRO, punti: PUNTI } } })
    await flushPromises()
    expect(w.find('[data-test="riletto"]').exists()).toBe(false)
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('12) PDF uscito: senza la dichiarazione non si conferma', async () => {
    const w = await apri()
    await w.find('[data-test="scegli-109"]').trigger('click')
    await flushPromises()
    expect(casella(w).exists()).toBe(true)
    expect(guscio(w).props('saveDisabled')).toBe(true)
    await dichiara(w)
    expect(guscio(w).props('saveDisabled')).toBe(false)
    // Un insieme riletto è un altro: la dichiarazione di prima non vale.
    await w.find('[data-test="scegli-109"]').trigger('click')
    await flushPromises()
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('13) PDF uscito dopo la domanda: si rilegge e compare la casella', async () => {
    getRecuperoInsieme.mockImplementationOnce(() => risposta({ ...INSIEME, avvisi: [] }))
    recuperaNumeri.mockImplementation(() =>
      rifiuto('E_RECUPERO_COPIA_NON_DICHIARATA', 'Serve la dichiarazione.', ['dichiarata_nessuna_copia']))
    const w = await apri()
    await scegliEConferma(w)
    expect(recuperaNumeri.mock.calls[0][1].dichiarata_nessuna_copia).toBe(false)
    expect(getRecuperoInsieme).toHaveBeenCalledTimes(2)
    expect(motivoDialog(w).props('visible')).toBe(false)
    expect(w.find('[data-test="riletto"]').exists()).toBe(true)
    expect(casella(w).exists()).toBe(true)
    expect(guscio(w).props('saveDisabled')).toBe(true)
  })

  it('14) senza PDF uscito: nessuna casella, e il gesto non dichiara', async () => {
    getRecuperoInsieme.mockImplementation(() => risposta({ ...INSIEME, avvisi: [] }))
    recuperaNumeri.mockImplementation(() => risposta({ recupero_id: 17 }))
    const w = await apri()
    await w.find('[data-test="scegli-109"]').trigger('click')
    await flushPromises()
    expect(casella(w).exists()).toBe(false)
    expect(guscio(w).props('saveDisabled')).toBe(false)
    await scegliEConferma(w)
    expect(recuperaNumeri.mock.calls[0][1].dichiarata_nessuna_copia).toBe(false)
  })

  it('15) uscire chiede solo con la dichiarazione segnata', async () => {
    const w = await apri()
    await w.find('[data-test="scegli-109"]').trigger('click')
    await flushPromises()
    const chiudi = vi.fn()
    guscio(w).props('confermaUscita')(chiudi)
    expect(chiudi).toHaveBeenCalledTimes(1)
    expect(confirmAction).not.toHaveBeenCalled()
    await dichiara(w)
    guscio(w).props('confermaUscita')(chiudi)
    expect(chiudi).toHaveBeenCalledTimes(1)
    expect(confirmAction).toHaveBeenCalledTimes(1)
  })
})
