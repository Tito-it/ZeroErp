// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il pulsante «Vedi» di un file (`VediFileButton`).
//
// Indice test:
//  1. c'e' solo per i file che si sanno mostrare, dal tipo o dall'estensione
//  2. il click lo dice al chiamante, col nome accessibile
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'
import { mount } from '@vue/test-utils'

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))

const { default: VediFileButton } = await import('./VediFileButton.vue')

const monta = (props) => mount(VediFileButton, {
  props,
  global: { directives: { tooltip: {} } },
})

describe('VediFileButton', () => {
  it.each([
    [{ nome: 'a.pdf', mime: 'application/pdf' }, true],
    [{ nome: 'a.pdf' }, true],
    [{ nome: 'a.png', mime: 'application/octet-stream' }, true],
    [{ nome: 'a.docx', mime: 'application/vnd.openxmlformats-officedocument.wordprocessingml.document' }, false],
    [{ nome: 'a.pdf', mime: 'text/html' }, false],
    [{ nome: 'senza-estensione' }, false],
    [{}, false],
  ])('1. %o → %s', (props, atteso) => {
    expect(monta(props).find('button').exists()).toBe(atteso)
  })

  it('2. il click', async () => {
    const w = monta({ nome: 'a.pdf' })
    const b = w.get('button')
    expect(b.attributes('aria-label')).toBe('core.anteprima_file.vedi')
    await b.trigger('click')
    expect(w.emitted('click')).toHaveLength(1)
  })
})
