// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il pulsante «Scarica» di un file (`ScaricaFileButton`).
//
// Indice test:
//  1. icona di download, nome accessibile, e il click lo dice al chiamante
// ------------------------------------------------------------
import { describe, expect, it, vi } from 'vitest'
import { mount } from '@vue/test-utils'
import { MANAGE_ICONS } from '../constants'

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))

const { default: ScaricaFileButton } = await import('./ScaricaFileButton.vue')

describe('ScaricaFileButton', () => {
  it('1. icona, nome e click', async () => {
    const w = mount(ScaricaFileButton, { global: { directives: { tooltip: {} } } })
    const b = w.get('button')
    expect(b.attributes('aria-label')).toBe('core.anteprima_file.scarica')
    expect(b.find(`.${MANAGE_ICONS.DOWNLOAD.split(' ').pop()}`).exists()).toBe(true)
    await b.trigger('click')
    expect(w.emitted('click')).toHaveLength(1)
  })
})
