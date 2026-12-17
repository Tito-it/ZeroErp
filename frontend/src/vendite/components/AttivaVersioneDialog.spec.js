// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: L'ATTIVAZIONE DI UNA VERSIONE: la decorrenza che si cambia dal dialog, e
//        la BOZZA GIA' FINITA che chiede una conferma esplicita
//        (D-6 di brief-db-listino-versione-chiusa-dalle-date). Che la versione
//        nascerebbe finita lo dice l'anteprima del backend (`stato_visibile`),
//        non un confronto di date qui.
// Note: si monta il dialog VERO; si fingono l'API e la cornice `AppDialog`.
//
// Indice test:
//  1) versione che nasce in vigore: nessun avviso, si conferma subito
//  2) gia' finita: avviso col giorno dopo la fine, e la conferma e' spenta
//     finche' la casella non e' spuntata
//  3) un'anteprima nuova azzera la conferma data
//  4) cambiata la decorrenza e rimessa quella di prima, si salva anche il ritorno
//  5) un salvataggio rifiutato rimette la data che sta a DB, non quella di apertura
//  6) P-3: quanti contratti restano senza prezzi dopo la fine; non vieta
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent } from 'vue'
import { flushPromises } from '@vue/test-utils'

vi.mock('vue-router', () => ({ useRoute: () => ({ query: {} }) }))
vi.mock('../api/listini', () => ({ changeVersioneStato: vi.fn(), updateVersione: vi.fn() }))

const { changeVersioneStato, updateVersione } = await import('../api/listini')
const { monta } = await import('../../../test/montaggio')
const { default: AttivaVersioneDialog } = await import('./AttivaVersioneDialog.vue')

const CorniceFinta = defineComponent({
  name: 'AppDialog',
  props: { saveDisabled: { type: Boolean, default: false } },
  emits: ['save'],
  template: '<div><slot /></div>',
})
const VERSIONE = { id: 101, codice_versione: 'V1', valido_dal: '2026-01-01', valido_al: '2026-03-31' }

const anteprima = (stato_visibile) => ({ data: { data: { dry_run: true, stato_visibile, auto_close: [] } } })

async function apri() {
  const w = monta(AttivaVersioneDialog, { visible: true, listinoId: 10, versione: VERSIONE }, {
    messages: { vendite: { listini: { attivazione_gia_finita: 'finita il {fine}, scoperta dal {dal}', contratti_senza_prezzi: 'uno dal {dal} | {n} dal {dal}' } } },
    global: { stubs: { AppDialog: CorniceFinta, DatePicker: true } },
  })
  await flushPromises()
  return w
}
const spento = (w) => w.findComponent(CorniceFinta).props('saveDisabled')
const casella = (w) => w.findComponent({ name: 'Checkbox' })
async function scegli(w, data) {
  const campo = w.findComponent({ name: 'DatePicker' })
  campo.vm.$emit('update:modelValue', data)
  campo.vm.$emit('date-select', data)
  await flushPromises()
}

describe('AttivaVersioneDialog', () => {
  beforeEach(() => {
    changeVersioneStato.mockReset()
    updateVersione.mockReset().mockResolvedValue({})
  })

  it('1) nasce in vigore: nessun avviso, si conferma subito', async () => {
    changeVersioneStato.mockResolvedValue(anteprima('IN_VIGORE'))
    const w = await apri()
    expect(casella(w).exists()).toBe(false)
    expect(spento(w)).toBe(false)
  })

  it('2) gia\' finita: avviso, e si conferma solo dopo la casella', async () => {
    changeVersioneStato.mockResolvedValue(anteprima('FINITA'))
    const w = await apri()
    expect(w.text()).toContain('finita il 31/03/2026, scoperta dal 01/04/2026')
    expect(spento(w)).toBe(true)
    casella(w).vm.$emit('update:modelValue', true)
    await flushPromises()
    expect(spento(w)).toBe(false)
  })

  it('3) un\'anteprima nuova azzera la conferma data', async () => {
    changeVersioneStato.mockResolvedValue(anteprima('FINITA'))
    const w = await apri()
    casella(w).vm.$emit('update:modelValue', true)
    w.findComponent({ name: 'DatePicker' }).vm.$emit('date-select', new Date(2026, 1, 1))
    await flushPromises()
    expect(updateVersione).toHaveBeenCalledWith(10, 101, { valido_dal: '2026-02-01' })
    expect(spento(w)).toBe(true)
  })

  it('4) rimessa la decorrenza di prima, si salva anche il ritorno', async () => {
    changeVersioneStato.mockResolvedValue(anteprima('IN_VIGORE'))
    const w = await apri()
    await scegli(w, new Date(2026, 1, 1))
    await scegli(w, new Date(2026, 0, 1))
    expect(updateVersione.mock.calls.map((c) => c[2].valido_dal)).toEqual(['2026-02-01', '2026-01-01'])
    await scegli(w, new Date(2026, 0, 1)) // gia' a DB: niente PATCH
    expect(updateVersione).toHaveBeenCalledTimes(2)
  })

  it('5) un salvataggio rifiutato rimette la data che sta a DB', async () => {
    changeVersioneStato.mockResolvedValue(anteprima('IN_VIGORE'))
    const w = await apri()
    await scegli(w, new Date(2026, 1, 1))
    updateVersione.mockRejectedValue(new Error('rifiuto'))
    await scegli(w, new Date(2026, 2, 1))
    expect(w.findComponent({ name: 'DatePicker' }).props('modelValue')).toEqual(new Date(2026, 1, 1))
  })

  it('6) i contratti che restano senza prezzi: un avviso, non un divieto', async () => {
    const risposta = anteprima('IN_VIGORE')
    risposta.data.data.contratti_senza_prezzi = { contratti: 3, dal: '2026-04-01' }
    changeVersioneStato.mockResolvedValue(risposta)
    const w = await apri()
    expect(w.text()).toContain('3 dal 01/04/2026')
    expect(spento(w)).toBe(false)
    risposta.data.data.contratti_senza_prezzi = { contratti: 0, dal: null }
    expect((await apri()).text()).not.toContain(' dal ')
  })
})
