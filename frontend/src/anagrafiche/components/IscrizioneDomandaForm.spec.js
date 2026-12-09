// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il form della domanda d'iscrizione da se' (pagina anonima
//        `/iscrizione`, brief-db-accessi-area-clienti §5.15.16 A): il CORPO
//        che arriva al BE porta i nomi della firma del verbo
//        (`fn_registra_iscrizione`), e il BE rifiuta una chiave estranea.
//        E' il punto che traduce dai form dell'operatore alla domanda: un
//        nome sbagliato qui e' un 400 per tutti, quindi si prova.
// Note: i form figli sono finti (stub che tengono le props): si scrive nel
//       loro `form` reattivo come farebbe la persona. La fonte e' quella
//       pubblica, sul modulo finto.
//
// Indice test:
//  1. persona fisica: le chiavi del verbo, lo stato in ISO2, nessuna chiave della PG
//  2. societa': ragione sociale, referente e dati societari; niente campi della persona
//  3. campi vuoti: nessuna domanda, l'avviso e i campi accesi
//  4. piu' utility aperte: la scelta e' obbligatoria e va nel corpo
// ------------------------------------------------------------

import { describe, expect, it, vi, beforeEach } from 'vitest'
import { flushPromises } from '@vue/test-utils'

vi.mock('../api/iscrizione', () => ({
  inviaDomandaIscrizione: vi.fn(() => Promise.resolve({ data: { data: { message: 'Ti abbiamo scritto' } } })),
  cercaComuniIscrizione: vi.fn(),
  codiciPostaliIscrizione: vi.fn(),
  stradarioIscrizione: vi.fn(),
  stradarioGeneraleIscrizione: vi.fn(),
}))

const { monta } = await import('../../../test/montaggio')
const { CHIAVE_FONTE_LETTURE } = await import('../composables/fonteLetture')
const { fonteIscrizione } = await import('../composables/fonteIscrizione')
const { default: IscrizioneDomandaForm } = await import('./IscrizioneDomandaForm.vue')
const iscrizione = await import('../api/iscrizione')

// Le chiavi che il BE accetta (`_CHIAVI_DOMANDA` di `iscrizione_service.py`).
const CHIAVI_DEL_VERBO = new Set([
  'email', 'tipo_soggetto_dettaglio_id', 'indirizzi', 'utility_id', 'stato_iso2', 'codice_fiscale',
  'partita_iva', 'cognome', 'nome', 'sesso', 'data_nascita', 'comune_nascita_id', 'ragione_sociale',
  'referente', 'forma_giuridica_id', 'id_prov_iscri_rea', 'iscrizione_rea', 'capitale_sociale',
  'socio_unico', 'liquidazione', 'destinatario_fe', 'pec_fatturazione', 'codice_sdi', 'data_costituzione',
])

const PRIVATO = { id: 12, natura_soggetto: 'PF', sesso_policy: 'REQUIRED', dati_societari_policy: 'NONE' }
const SRL = { id: 20, natura_soggetto: 'PG', sesso_policy: 'NONE', piva_obbligatoria: true, dati_societari_policy: 'OPTIONAL' }
function modulo(over = {}) {
  return {
    utilities: [{ utility_id: 3, descrizione: 'Acqua' }],
    nature: [PRIVATO, SRL],
    default_tipo_soggetto_dettaglio_id: 12,
    per_natura: {},
    stati: [{ id: 1, codice_iso2: 'IT', proposto: true }],
    province: [],
    ...over,
  }
}

async function monte(m = modulo()) {
  const w = monta(IscrizioneDomandaForm, { modulo: m }, {
    provide: { [CHIAVE_FONTE_LETTURE]: fonteIscrizione(() => m) },
    global: { stubs: { SoggettoForm: true, DatiSocietariForm: true, IndirizzoSoggettoForm: true } },
  })
  await flushPromises()
  return w
}
const formDi = (w, nome) => w.findComponent({ name: nome }).props('form')
async function invia(w) {
  await w.find('form').trigger('submit')
  await flushPromises()
}
const corpoInviato = () => iscrizione.inviaDomandaIscrizione.mock.calls.at(-1)[0]

beforeEach(() => iscrizione.inviaDomandaIscrizione.mockClear())

describe('IscrizioneDomandaForm — il corpo della domanda', () => {
  it('1. persona fisica: le chiavi del verbo, lo stato in ISO2', async () => {
    const w = await monte()
    await w.find('#iscrizione-email').setValue('mario.rossi@example.invalid')
    Object.assign(formDi(w, 'SoggettoForm'), {
      cognome: 'Rossi', nome: 'Mario', sesso: 'M', codice_fiscale: ' RSSMRA79C11H501X ',
      data_nascita: new Date(1979, 2, 11), comune_nascita_id: 5190,
    })
    await invia(w)
    const corpo = corpoInviato()
    expect(Object.keys(corpo).filter((k) => !CHIAVI_DEL_VERBO.has(k))).toEqual([])
    expect(corpo).toMatchObject({
      email: 'mario.rossi@example.invalid', tipo_soggetto_dettaglio_id: 12, stato_iso2: 'IT',
      codice_fiscale: 'RSSMRA79C11H501X', cognome: 'Rossi', nome: 'Mario', sesso: 'M',
      data_nascita: '1979-03-11', comune_nascita_id: 5190, indirizzi: [],
    })
    expect(corpo).not.toHaveProperty('ragione_sociale')
    expect(corpo).not.toHaveProperty('utility_id')
    expect(w.emitted('inviata')).toEqual([['Ti abbiamo scritto']])
  })

  it('2. societa\': ragione sociale, referente e dati societari', async () => {
    const w = await monte(modulo({ default_tipo_soggetto_dettaglio_id: 20 }))
    await w.find('#iscrizione-email').setValue('info@example.invalid')
    await w.find('#iscrizione-referente').setValue('Anna Bianchi')
    Object.assign(formDi(w, 'SoggettoForm'), {
      ragione_sociale: 'Acme Srl', codice_fiscale: '01234567890', partita_iva: '01234567890',
    })
    Object.assign(formDi(w, 'DatiSocietariForm'), { forma_giuridica_id: 7, destinatario_fe: 'C', codice_sdi: 'ABC1234' })
    await invia(w)
    const corpo = corpoInviato()
    expect(Object.keys(corpo).filter((k) => !CHIAVI_DEL_VERBO.has(k))).toEqual([])
    expect(corpo).toMatchObject({
      ragione_sociale: 'Acme Srl', referente: 'Anna Bianchi', partita_iva: '01234567890',
      forma_giuridica_id: 7, codice_sdi: 'ABC1234',
    })
    expect(corpo).not.toHaveProperty('cognome')
  })

  it('3. campi vuoti: nessuna domanda, l\'avviso e i campi accesi', async () => {
    const w = await monte()
    await invia(w)
    expect(iscrizione.inviaDomandaIscrizione).not.toHaveBeenCalled()
    expect(w.findComponent({ name: 'SoggettoForm' }).props('campiErrati')).toEqual(
      expect.arrayContaining(['email', 'cognome', 'nome', 'codice_fiscale']),
    )
  })

  it('4. piu\' utility aperte: la scelta e\' obbligatoria e va nel corpo', async () => {
    const w = await monte(modulo({
      utilities: [{ utility_id: 3, descrizione: 'Acqua' }, { utility_id: 4, descrizione: 'Gas' }],
    }))
    expect(w.find('#iscrizione-utility').exists()).toBe(true)
    await w.find('#iscrizione-email').setValue('mario.rossi@example.invalid')
    Object.assign(formDi(w, 'SoggettoForm'), { cognome: 'Rossi', nome: 'Mario', sesso: 'M', codice_fiscale: 'X' })
    await invia(w)
    expect(iscrizione.inviaDomandaIscrizione).not.toHaveBeenCalled()
    expect(w.findComponent({ name: 'SoggettoForm' }).props('campiErrati')).toContain('utility_id')
  })
})
