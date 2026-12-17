// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio della rilettura del saldo quando la fattura cambia da
//        un'altra scheda (R-G4b-4): un riporto confermato o annullato.
// Note: il bus degli eventi e' quello vero; il pannello e' finto e conta i
//       montaggi, perche' e' al montaggio che legge.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) evento sulla propria fattura, o senza id: il saldo si rilegge
2) evento su un'altra fattura o su un'altra entita': non si rilegge
3) smontata, la sezione smette di ascoltare
*/

import { afterEach, beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, nextTick } from 'vue'
import { mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({ t: (k) => k }),
}))

const montaggi = vi.fn()
vi.mock('./SaldoPanel.vue', () => ({
  default: defineComponent({
    name: 'SaldoPanel',
    props: ['livello', 'riferimentoId', 'mostra'],
    setup: () => { montaggi(); return () => h('div') },
  }),
}))

const { useTabEvents } = await import('../../core/composables/useTabEvents')
const { TAB_ENTITIES } = await import('../../core/constants')
const { default: Sezione } = await import('./SaldoFatturaSezione.vue')
const { emitDataChanged } = useTabEvents()

let w
async function emetti(entita, id) {
  emitDataChanged(entita, id)
  await nextTick()
}

describe('SaldoFatturaSezione: il saldo si rilegge', () => {
  beforeEach(() => {
    montaggi.mockClear()
    w = mount(Sezione, { props: { fatturaId: 77 } })
  })
  afterEach(() => w.unmount())

  it('1) sulla propria fattura, e su un evento senza id', async () => {
    await emetti(TAB_ENTITIES.FATTURA, 77)
    expect(montaggi).toHaveBeenCalledTimes(2)
    await emetti(TAB_ENTITIES.FATTURA, null)
    expect(montaggi).toHaveBeenCalledTimes(3)
  })

  it("2) non su un'altra fattura, ne' su un'altra entita'", async () => {
    await emetti(TAB_ENTITIES.FATTURA, 78)
    await emetti(TAB_ENTITIES.DDT, 77)
    expect(montaggi).toHaveBeenCalledTimes(1)
  })

  it('3) smontata non ascolta piu\'', async () => {
    w.unmount()
    await emetti(TAB_ENTITIES.FATTURA, 77)
    expect(montaggi).toHaveBeenCalledTimes(1)
  })
})
