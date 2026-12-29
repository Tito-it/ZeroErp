// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le voci dell'utente comuni ai layout: che cosa fa ognuna.
//
// Indice test:
//   1) uscita riuscita → login; sessione ancora aperta → si resta, con l'errore
//   2) lingua → la prossima di SUPPORTED_LOCALES, e dopo l'ultima la prima
//   3) tema → cambia il tema, e la voce dice quello opposto
//   4) informazioni → apre il dialog
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { h } from 'vue'
import { createPinia, setActivePinia } from 'pinia'

const push = vi.fn()
const error = vi.fn()
const setAppLanguage = vi.fn()
vi.mock('vue-router', () => ({ useRouter: () => ({ push }) }))
vi.mock('./useNotify', () => ({ useNotify: () => ({ error }) }))
vi.mock('../i18n', async (originale) => ({
  ...(await originale()),
  SUPPORTED_LOCALES: ['en', 'it'],
  setAppLanguage: (...a) => setAppLanguage(...a),
}))

const { monta } = await import('../../../test/montaggio')
const { useAuthStore } = await import('../../stores/auth')
const { useUiStore } = await import('../../stores/ui')
const { useVociUtente } = await import('./useVociUtente')

function usa() {
  let voci
  const w = monta({ setup() { voci = useVociUtente(); return () => h('div') } })
  return { voci, w }
}

describe('voci utente', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    vi.clearAllMocks()
  })

  it('1) uscita: al login solo se la sessione si e\' chiusa', async () => {
    const auth = useAuthStore()
    const { voci } = usa()
    auth.logout = vi.fn().mockResolvedValue(false)
    await voci.uscita.value.command()
    expect(push).not.toHaveBeenCalled()
    expect(error).toHaveBeenCalledWith('auth.logout_non_completato')

    auth.logout = vi.fn().mockResolvedValue(true)
    await voci.uscita.value.command()
    expect(push).toHaveBeenCalledWith('/login')
    expect(error).toHaveBeenCalledTimes(1)
  })

  it('2) lingua: la prossima, e dopo l\'ultima la prima', async () => {
    const { voci, w } = usa()
    await voci.lingua.value.command()
    expect(setAppLanguage).toHaveBeenLastCalledWith('en')
    w.vm.$i18n.locale = 'en'
    expect(voci.lingua.value.label).toContain('EN')
    await voci.lingua.value.command()
    expect(setAppLanguage).toHaveBeenLastCalledWith('it')
  })

  it('3) tema: la voce dice quello a cui si passa', () => {
    const ui = useUiStore()
    const { voci } = usa()
    const prima = ui.isDark
    voci.tema.value.command()
    expect(ui.isDark).toBe(!prima)
    expect(voci.tema.value.label).toBe(ui.isDark ? 'common.light_mode' : 'common.dark_mode')
  })

  it('4) informazioni apre il dialog', () => {
    const { voci } = usa()
    voci.informazioni.value.command()
    expect(voci.informazioniVisibile.value).toBe(true)
  })
})
