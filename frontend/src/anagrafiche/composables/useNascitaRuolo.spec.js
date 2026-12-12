// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il BB della nascita di un ruolo (`useNascitaRuolo`): il picker degli
//        indirizzi segue il soggetto del tipo di ruolo dato, il payload porta
//        contatto e indirizzi solo se compilati, il contatto PARTIAL ferma il
//        salvataggio, il reset riporta tutto a vuoto.
//
// Indice test:
//  1. il picker degli indirizzi segue il soggetto, col tipo di ruolo dato
//  2. payload: soggetto sempre; contatto e indirizzi solo se compilati
//  3. contattoValido: vuoto passa, PARTIAL ferma e scrive gli errori
//  4. seleziona chiude il resolver; reset svuota soggetto, form ed errori
//  5. avvia: form vuoti, ricerca aperta, drawer in attesa, abbandono a chi
//     monta (il meccanismo e' di `useSceltaSoggetto`, provato nel suo spec)
//  6. motivoPermesso: senza la scrittura sui recapiti la nascita dice perche'
// ------------------------------------------------------------
import { describe, it, expect, vi, beforeEach } from 'vitest'
import { ref, reactive } from 'vue'

const stato = {}

vi.mock('./useContattoForm', () => ({
  useContattoForm: () => {
    stato.contatto = {
      form: reactive({ nominativo: '', email: '' }),
      isFilled: vi.fn(() => !!(stato.contatto.form.nominativo || stato.contatto.form.email)),
      validate: vi.fn(() => (stato.contatto.form.nominativo ? [] : ['nominativo obbligatorio'])),
      reset: vi.fn(),
    }
    return stato.contatto
  },
}))
vi.mock('./useIndirizzoSoggettoForm', () => ({
  useIndirizzoSoggettoForm: () => {
    stato.indirizzo = {
      hasIndirizzi: ref(false),
      toPayloadArray: vi.fn(() => [{ tipo: 'SL' }]),
      seguiSoggettoDelRuolo: vi.fn(),
      reset: vi.fn(),
    }
    return stato.indirizzo
  },
}))
vi.mock('./collegaIndirizzoSoggettoForm', () => ({ collegaIndirizzoSoggettoForm: () => ({}) }))
vi.mock('./raccogliFormInline', () => ({ raccogliFormInline: () => ({ 'contatto.email': '' }) }))

const livello = vi.hoisted(() => ({ value: 'TUTTO' }))
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({
    isObjectBlocked: () => false, getLivelloOggetto: () => livello.value,
    aggiornaPermessi: () => Promise.resolve(),
  }),
}))

const { useNascitaRuolo } = await import('./useNascitaRuolo')

describe('useNascitaRuolo', () => {
  let nascita
  beforeEach(() => { nascita = useNascitaRuolo('VT') })

  it('il picker degli indirizzi segue il soggetto, col tipo di ruolo dato', () => {
    const [tipo, getter] = stato.indirizzo.seguiSoggettoDelRuolo.mock.calls[0]
    expect(tipo).toBe('VT')
    expect(getter()).toBeUndefined()
    nascita.seleziona({ id: 'uuid-1' })
    expect(getter()).toBe('uuid-1')
  })

  it('payload: soggetto sempre; contatto e indirizzi solo se compilati', () => {
    nascita.seleziona({ id: 'uuid-1' })
    expect(nascita.payload()).toEqual({ soggetto_id: 'uuid-1' })
    stato.contatto.form.nominativo = 'Ufficio'
    stato.indirizzo.hasIndirizzi.value = true
    expect(nascita.payload()).toEqual({
      soggetto_id: 'uuid-1',
      contatto: { nominativo: 'Ufficio', email: '' },
      indirizzi: [{ tipo: 'SL' }],
    })
  })

  it('motivoPermesso: senza la scrittura sui recapiti la nascita dice perche\'', () => {
    expect(nascita.motivoPermesso.value).toBeUndefined()
    livello.value = 'LETTURA'
    expect(useNascitaRuolo('VT').motivoPermesso.value).toBe('anagrafiche.permessi_figli.scrittura_mancante')
    livello.value = 'TUTTO'
  })

  it('contattoValido: vuoto passa, PARTIAL ferma e scrive gli errori', () => {
    expect(nascita.contattoValido()).toBe(true)
    expect(stato.contatto.validate).not.toHaveBeenCalled()
    stato.contatto.form.email = 'a@b.it'
    expect(nascita.contattoValido()).toBe(false)
    expect(nascita.contattoErrors.value).toEqual(['nominativo obbligatorio'])
  })

  it('seleziona chiude il resolver; reset svuota soggetto, form ed errori', () => {
    nascita.mostraResolver()
    expect(nascita.resolverVisible.value).toBe(true)
    nascita.seleziona({ id: 'uuid-1' })
    expect(nascita.resolverVisible.value).toBe(false)
    nascita.contattoErrors.value = ['x']
    nascita.reset()
    expect(nascita.soggetto.value).toBeNull()
    expect(nascita.contattoErrors.value).toEqual([])
    expect(stato.contatto.reset).toHaveBeenCalled()
    expect(stato.indirizzo.reset).toHaveBeenCalled()
    expect(nascita.fotografia()).toEqual({ soggetto_id: null, 'contatto.email': '' })
  })
})

describe('useNascitaRuolo: l\'avvio (D-BE-T13-5)', () => {
  // Il meccanismo dell'attesa e dell'abbandono e' di `useSceltaSoggetto`
  // (provato nel suo spec): qui che la nascita lo usa e svuota i suoi form.
  it('avvia: form vuoti, ricerca aperta, drawer in attesa; l\'abbandono arriva a chi monta', () => {
    const onAbbandono = vi.fn()
    const nascita = useNascitaRuolo('PSP', { onAbbandono })
    nascita.seleziona({ id: 'u-1' })
    stato.contatto.reset.mockClear()
    stato.indirizzo.reset.mockClear()
    nascita.avvia()
    expect(nascita.soggetto.value).toBeNull()
    expect(stato.contatto.reset).toHaveBeenCalled()
    expect(stato.indirizzo.reset).toHaveBeenCalled()
    expect(nascita.resolverVisible.value).toBe(true)
    expect(nascita.inAttesa.value).toBe(true)
    nascita.mostraResolver(false)
    expect(onAbbandono).toHaveBeenCalledTimes(1)
  })
})
