// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio dell'avvertenza prima della conferma: un riporto si puo'
//        annullare, un rimborso e una compensazione no, e la frase lo dice.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) riporto: la frase del riporto
2) rimborso e compensazione: la frase di chi non torna indietro
*/

import { afterEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (importOriginal) => ({
  ...(await importOriginal()),
  useI18n: () => ({ t: (k) => k, te: () => true }),
}))
vi.mock('../../core/composables/useApiHandler', () => ({
  useApiHandler: () => ({ execute: vi.fn(), loading: ref(false) }),
}))
vi.mock('../../core/composables/useFotografiaDialog', () => ({
  useFotografiaDialog: () => ({ chiudiConConferma: (chiudi) => chiudi() }),
}))
vi.mock('../composables/useCanaliIncasso', () => ({
  useCanaliIncasso: () => ({
    canali: ref([]), caricati: ref(true), errore: ref(null), loading: ref(false),
    carica: vi.fn(), azzera: vi.fn(), etichettaCanale: (c) => c.descrizione,
  }),
}))
vi.mock('../api/pagamenti', () => ({ confermaSistemazione: vi.fn() }))

const conSlot = (nome) => defineComponent({
  name: nome, setup: (_p, { slots }) => () => h('div', slots.default?.()),
})

const { default: Dialogo } = await import('./ConfermaSistemazioneDialog.vue')

let w
function testo(destinazione) {
  w = mount(Dialogo, {
    props: { visible: true, sistemazione: { id: 9, destinazione, importo: 10 } },
    global: {
      stubs: { AppDialog: conSlot('AppDialog'), Message: conSlot('Message'), Select: true },
    },
  })
  return w.text()
}
afterEach(() => w.unmount())

describe('ConfermaSistemazioneDialog: che cosa succede, detto prima', () => {
  it('1) riporto', () => {
    const frase = testo('RIPORTO')
    expect(frase).toContain('pagamenti.sistemazioni.conferma_riporto')
    expect(frase).not.toContain('conferma_irreversibile')
  })

  it.each(['RIMBORSO', 'COMPENSAZIONE'])('2) %s', (destinazione) => {
    const frase = testo(destinazione)
    expect(frase).toContain('pagamenti.sistemazioni.conferma_irreversibile')
    expect(frase).not.toContain('conferma_riporto')
  })
})
