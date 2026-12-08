// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: la conferma delle modifiche non salvate per la navigazione che lascia
//        una scheda (`chiediUscita`, 2026-12-08, collaudo del giro 4 di
//        brief-fe-content-tab-piu-schede-stessa-pagina): la solita dialog, e
//        una promessa che dice se si va.
//
// Indice test:
//   1) la solita dialog «Modifiche non salvate», col testo dell'uscita
//   2) «Chiudi senza salvare» risponde vero, «Annulla» falso
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'

const confirmAction = vi.fn()
vi.mock('./useConfirmAction', () => ({ useConfirmAction: () => ({ confirmAction }) }))
vi.mock('vue-router', () => ({ useRouter: () => ({ push: vi.fn() }) }))
vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../navigation', () => ({ DOMAIN_MENUS: {}, resolveTabIcon: () => null }))
vi.mock('../storage', () => ({
  session: { get: () => null, set: () => {}, remove: () => {} }, STORAGE_KEYS: {},
}))

import { useConfirmCloseTab } from './useConfirmCloseTab'

describe('useConfirmCloseTab — chiediUscita', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    confirmAction.mockReset()
  })

  it('1) la solita dialog «Modifiche non salvate», col testo dell\'uscita', () => {
    useConfirmCloseTab().chiediUscita()
    expect(confirmAction).toHaveBeenCalledTimes(1)
    expect(confirmAction.mock.calls[0][0]).toMatchObject({
      header: 'common.modifiche_non_salvate.titolo',
      message: 'common.modifiche_non_salvate.messaggio_uscita',
      acceptLabel: 'common.modifiche_non_salvate.chiudi',
    })
  })

  it('2) «Chiudi senza salvare» risponde vero, «Annulla» falso', async () => {
    const { chiediUscita } = useConfirmCloseTab()
    const va = chiediUscita()
    confirmAction.mock.calls[0][0].onAccept()
    expect(await va).toBe(true)
    const resta = chiediUscita()
    confirmAction.mock.calls[1][0].onReject()
    expect(await resta).toBe(false)
  })
})
