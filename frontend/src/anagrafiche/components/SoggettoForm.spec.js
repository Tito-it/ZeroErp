// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: lo stato dell'identificativo fiscale nel form del soggetto (B8 di
//        brief-db-accessi-area-clienti, 2026-12-08): si corregge con CF e
//        P.IVA, nella stessa finestra. QUALI campi sono spenti lo dice
//        `non_editable_fields`; il motivo (la terna
//        `can_correggere_id_fiscale_*`, composta dal drawer) si dice una volta
//        sola, sotto i tre campi, e solo se ne spegne almeno uno.
// Note: si monta il form vero; finta solo l'API (genera e valida il CF).
//
// Indice test:
//  1. finestra aperta: lo stato si sceglie, legato a `form.stato_id`
//  2. stato in `non_editable_fields`: il select e' spento
//  3. campi spenti col motivo: la frase sotto i tre campi
//  4. motivo senza campi spenti (un CF vuoto si riempie): nessuna frase
//  5. senza lookup degli stati il campo non c'e'
//  6. fonte dell'operatore: «Genera CF» c'e' e il CF si valida al blur
//  7. fonte senza aiuti (la pagina anonima dell'iscrizione): niente «Genera
//     CF», niente validazione al blur (avviserebbe dei duplicati)
//  8. «Genera CF» rifiutato dal DB (`E_CF_CALCOLO_*`): sotto il campo la frase
//     del DB, non un testo fisso (2026-12-09, il calcolo e' del DB)
//  9. `tipiAmmessiIds` (creazione dal resolver): `null` non filtra, un elenco
//     tiene i suoi, un elenco VUOTO non propone nessun tipo (2026-12-21)
// ------------------------------------------------------------

import { describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { ref, toRaw } from 'vue'

vi.mock('../api/anagrafiche', () => ({
  generaCF: vi.fn(),
  validaCFPIVA: vi.fn(() => Promise.resolve({ data: { data: { errors: [], warnings: [] } } })),
}))

const { monta } = await import('../../../test/montaggio')
const { default: SoggettoForm } = await import('./SoggettoForm.vue')
const { default: Select } = await import('primevue/select')
const { CHIAVE_FONTE_LETTURE, FONTE_OPERATORE } = await import('../composables/fonteLetture')
const { MANAGE_ICONS } = await import('../../core/constants')
const anagrafiche = await import('../api/anagrafiche')

const STATI = [
  { id: 1, descrizione: 'Italia', codice_iso2: 'IT', proposto: true },
  { id: 2, descrizione: 'Francia', codice_iso2: 'FR', proposto: false },
]
const MOTIVO = 'Il soggetto non è solo della tua azienda.'

function monte({ nonEditableFields = [], motivoIdFiscale = '', statiLookup = 'si' } = {}) {
  return monta(SoggettoForm, {
    form: { tipo_soggetto_dettaglio_id: null, codice_fiscale: 'X', partita_iva: '', stato_id: 2 },
    tipiSoggetto: { items: ref([]), loading: ref(false) },
    isPF: false,
    isEdit: true,
    nonEditableFields,
    motivoIdFiscale,
    statiLookup: statiLookup === 'si' ? { items: ref(STATI), loading: ref(false) } : null,
  })
}

// Il select degli stati: quello che ha gli stati per opzioni (`ref()` li
// avvolge in un proxy: si confronta l'array crudo).
const selectStato = (w) => w.findAllComponents(Select).find((s) => toRaw(s.props('options')) === STATI)

describe('SoggettoForm — lo stato dell\'identificativo fiscale', () => {
  it('1. finestra aperta: lo stato si sceglie, legato a form.stato_id', () => {
    const select = selectStato(monte())
    expect(select.props('modelValue')).toBe(2)
    expect(select.props('disabled')).toBe(false)
  })

  it('2. stato in non_editable_fields: il select e\' spento', () => {
    const select = selectStato(monte({ nonEditableFields: ['stato_id'] }))
    expect(select.props('disabled')).toBe(true)
  })

  it('3. campi spenti col motivo: la frase sotto i tre campi, una volta', () => {
    const w = monte({
      nonEditableFields: ['codice_fiscale', 'partita_iva', 'stato_id'], motivoIdFiscale: MOTIVO,
    })
    const frasi = w.findAll('.app-field-hint').filter((h) => h.text() === MOTIVO)
    expect(frasi).toHaveLength(1)
  })

  it('4. motivo senza campi spenti: nessuna frase', () => {
    const w = monte({ nonEditableFields: [], motivoIdFiscale: MOTIVO })
    expect(w.text()).not.toContain(MOTIVO)
  })

  it('5. senza lookup degli stati il campo non c\'e\'', () => {
    const w = monte({ statiLookup: 'no' })
    expect(selectStato(w)).toBeUndefined()
  })
})

// Una persona fisica col CF intero, montata con la fonte data.
function montePF(fonte, persona = {}) {
  return monta(SoggettoForm, {
    form: {
      tipo_soggetto_dettaglio_id: 1, cognome: 'Rossi', nome: 'Mario', sesso: 'M',
      data_nascita: null, comune_nascita_id: null, codice_fiscale: 'RSSMRA79C11H501X', partita_iva: '',
      ...persona,
    },
    tipiSoggetto: { items: ref([]), loading: ref(false) },
    isPF: true,
  }, { provide: { [CHIAVE_FONTE_LETTURE]: fonte } })
}
const pulsanteGenera = (w) => w.findAll('button').find((b) => b.html().includes(MANAGE_ICONS.GENERA))
const campoCF = (w) => w.findAll('input').find((i) => i.element.value === 'RSSMRA79C11H501X')

describe('SoggettoForm — gli aiuti dalla fonte delle letture', () => {
  it('6. fonte dell\'operatore: «Genera CF» c\'e\' e il CF si valida al blur', async () => {
    anagrafiche.validaCFPIVA.mockClear()
    const w = montePF(FONTE_OPERATORE)
    expect(pulsanteGenera(w)).toBeDefined()
    await campoCF(w).trigger('blur')
    expect(anagrafiche.validaCFPIVA).toHaveBeenCalled()
  })

  it('7. fonte senza aiuti: niente «Genera CF», niente validazione al blur', async () => {
    anagrafiche.validaCFPIVA.mockClear()
    const w = montePF({ ...FONTE_OPERATORE, generaCF: null, validaCFPIVA: null })
    expect(pulsanteGenera(w)).toBeUndefined()
    await campoCF(w).trigger('blur')
    expect(anagrafiche.validaCFPIVA).not.toHaveBeenCalled()
  })

  it('8. «Genera CF» rifiutato dal DB: la frase del DB sotto il campo', async () => {
    const frase = 'Il comune di nascita non ha il codice per il codice fiscale: il calcolo non si puo\' fare.'
    anagrafiche.generaCF.mockRejectedValueOnce({
      response: { data: { error: { code: 'E_CF_CALCOLO_LUOGO_SENZA_CODICE', message: frase } } },
    })
    const w = montePF(FONTE_OPERATORE, { data_nascita: new Date(1980, 0, 1), comune_nascita_id: 7 })
    await pulsanteGenera(w).trigger('click')
    await flushPromises()
    expect(anagrafiche.generaCF).toHaveBeenCalled()
    expect(w.text()).toContain(frase)
  })
})

describe('SoggettoForm — i tipi ammessi dal resolver', () => {
  const TIPI = [{ id: 1, descrizione: 'Privato' }, { id: 2, descrizione: 'Ditta individuale' }]
  const proposti = (tipiAmmessiIds) => {
    const w = monta(SoggettoForm, {
      form: { tipo_soggetto_dettaglio_id: null, codice_fiscale: '', partita_iva: '' },
      tipiSoggetto: { items: ref(TIPI), loading: ref(false) },
      tipiAmmessiIds,
    })
    return w.findAllComponents(Select)
      .find((s) => s.props('placeholder') === 'common.select_tipo_soggetto')
      .props('options').map((o) => o.id)
  }

  it('9. null non filtra, un elenco tiene i suoi, l\'elenco vuoto non propone niente', () => {
    expect(proposti(null)).toEqual([1, 2])
    expect(proposti([2])).toEqual([2])
    expect(proposti([])).toEqual([])
  })
})
