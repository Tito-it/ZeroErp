// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la forma del numero nel drawer del registro quando la check del
//        database la dichiara bloccata (`forma_blocco_reason`): prefisso e
//        suffisso si spengono e non partono, le cifre restano accese e
//        partono SOLO se aumentate (brief-db-revisione-script §7, le cifre in
//        aumento). A rifiutare e' il guard del database: qui si prova che il
//        payload gli manda il solo cambio che ammette.
// Note: si monta il drawer vero; sono finti solo i contorni — le letture
//       (rispondono come axios), lo store e il guscio `AppDrawer`.
//
// Indice test:
//   1) forma bloccata: prefisso e suffisso spenti, cifre accese col minimo
//      alle cifre salvate
//   2) forma bloccata, cifre non toccate: la forma non parte
//   3) forma bloccata, cifre aumentate: partono le sole cifre
//   4) forma bloccata, cifre gia' al massimo: il campo si spegne
//   5) forma libera: prefisso, suffisso e cifre partono insieme
//   6) «Recupera numeri» sui contatori: solo se il database dice che la
//      procedura vale per il registro (`can_recuperare_numeri`)
//   7) … e solo per chi ha l'azione
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { REGISTRO_CIFRE_MAX, REGISTRO_CIFRE_MIN } from '../constants'

const REGISTRO = {
  id: 7,
  codice: 'FT',
  descrizione: 'Fatture',
  famiglia_documento: 'FATTURA',
  utility_id: null,
  serie_default: null,
  prefisso: 'FT',
  suffisso: '',
  lunghezza_numero: 4,
  reset_policy: 'ANNUALE',
  anno_nel_numero: false,
}
const BLOCCO = {
  forma_blocco_reason: 'HA_NUMERATO',
  forma_blocco_reason_key: 'amministrazione.registri_fatturazione.forma_blocco.ha_numerato',
  forma_blocco_dettaglio: { codice: 'FT', ultimo_numero: 9999 },
}

const getRegistro = vi.fn()
vi.mock('../api/registriNumerazione', () => ({
  getRegistro: (...a) => getRegistro(...a),
  listRegistri: () => Promise.resolve({ data: { data: { results: [] } } }),
}))
vi.mock('../api/famiglieDocumento', () => ({
  lookupFamiglie: () => Promise.resolve({ data: { data: { results: [] } } }),
}))
const aggiorna = vi.fn()
vi.mock('../stores/registriNumerazione', () => ({
  useRegistriNumerazioneStore: () => ({
    emittenteSoggettoRuoloId: 1,
    aggiorna: (...a) => aggiorna(...a),
    crea: vi.fn(),
  }),
}))

const azioneConcessa = { value: true }
vi.mock('../../core/composables/useActionPermission', () => ({
  useActionPermission: () => ({ isAllowed: azioneConcessa }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: Drawer } = await import('./RegistroNumerazioneDrawer.vue')
const { default: InputNumber } = await import('primevue/inputnumber')
const { default: InputText } = await import('primevue/inputtext')

const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  emits: ['save'],
  setup(_, { slots }) { return () => h('div', slots.default?.()) },
})

async function apri(dati) {
  getRegistro.mockResolvedValue({ data: { data: dati } })
  const w = monta(Drawer, { visible: false, registroId: dati.id }, {
    global: { stubs: { AppDrawer: AppDrawerFinto } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}
// Il campo delle cifre: l'unico InputNumber col tetto delle cifre.
const campoCifre = (w) => w.findAllComponents(InputNumber)
  .find((c) => c.props('max') === REGISTRO_CIFRE_MAX)
// Prefisso e suffisso: i due InputText con `maxlength`, dopo codice e descrizione.
const campiLetterali = (w) => w.findAllComponents(InputText)
  .filter((c) => c.attributes('maxlength') !== undefined).slice(-2)

async function salva(w) {
  aggiorna.mockResolvedValue({ ...REGISTRO })
  w.findComponent(AppDrawerFinto).vm.$emit('save')
  await flushPromises()
  return aggiorna.mock.calls.at(-1)?.[1]
}

describe('RegistroNumerazioneDrawer — la forma del numero a registro che ha numerato', () => {
  beforeEach(() => { aggiorna.mockReset() })

  it('1) forma bloccata: prefisso e suffisso spenti, cifre accese col minimo alle cifre salvate', async () => {
    const w = await apri({ ...REGISTRO, ...BLOCCO })
    expect(campiLetterali(w).map((c) => c.props('disabled'))).toEqual([true, true])
    expect(campoCifre(w).props('disabled')).toBe(false)
    expect(campoCifre(w).props('min')).toBe(REGISTRO.lunghezza_numero)
  })

  it('2) forma bloccata, cifre non toccate: la forma non parte', async () => {
    const w = await apri({ ...REGISTRO, ...BLOCCO })
    const payload = await salva(w)
    expect(payload).not.toHaveProperty('prefisso')
    expect(payload).not.toHaveProperty('suffisso')
    expect(payload).not.toHaveProperty('lunghezza_numero')
  })

  it('3) forma bloccata, cifre aumentate: partono le sole cifre', async () => {
    const w = await apri({ ...REGISTRO, ...BLOCCO })
    campoCifre(w).vm.$emit('update:modelValue', REGISTRO.lunghezza_numero + 1)
    await flushPromises()
    const payload = await salva(w)
    expect(payload.lunghezza_numero).toBe(REGISTRO.lunghezza_numero + 1)
    expect(payload).not.toHaveProperty('prefisso')
    expect(payload).not.toHaveProperty('suffisso')
  })

  it('4) forma bloccata, cifre gia\' al massimo: il campo si spegne', async () => {
    const w = await apri({ ...REGISTRO, ...BLOCCO, lunghezza_numero: REGISTRO_CIFRE_MAX })
    expect(campoCifre(w).props('disabled')).toBe(true)
  })

  it('5) forma libera: prefisso, suffisso e cifre partono insieme', async () => {
    const w = await apri({ ...REGISTRO })
    expect(campoCifre(w).props('min')).toBe(REGISTRO_CIFRE_MIN)
    const payload = await salva(w)
    expect(payload).toMatchObject({ prefisso: 'FT', suffisso: '', lunghezza_numero: 4 })
  })
})

describe('RegistroNumerazioneDrawer — il pulsante del recupero dei numeri', () => {
  const CONTATORI = { progressivi: [{ anno: 2026, serie: '', last_numero: 109, ultima_data: null }] }
  const pulsante = (w) => w.find('[data-test="recupera-2026-"]')
  beforeEach(() => { azioneConcessa.value = true })

  it('6) c\'e\' solo se la procedura vale per il registro', async () => {
    const vale = await apri({ ...REGISTRO, ...CONTATORI, can_recuperare_numeri: true })
    expect(pulsante(vale).exists()).toBe(true)
    // ⛔ La famiglia non decide: qui e' FATTURA e il verdetto dice no.
    const nonVale = await apri({ ...REGISTRO, ...CONTATORI, can_recuperare_numeri: false })
    expect(nonVale.text()).toContain('109')
    expect(pulsante(nonVale).exists()).toBe(false)
  })

  it('7) senza l\'azione non c\'e\'', async () => {
    azioneConcessa.value = false
    const w = await apri({ ...REGISTRO, ...CONTATORI, can_recuperare_numeri: true })
    expect(pulsante(w).exists()).toBe(false)
  })
})
