// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il contratto del consenso al riuso della credenziale
//        (`useRiusoCredenziale`, estratto il 2026-12-07 da `OperatoreDrawer`,
//        regola del 2: lo usa anche l'invito del portale). Fissa cio' che i
//        due chiamanti danno per scontato:
//        - il primo tempo parte SENZA consenso, e se passa non si legge niente;
//        - sul rifiuto confermabile la credenziale si legge con l'EMAIL DEL
//          GESTO e il dialog si apre;
//        - la conferma dichiara `riusa_auth_user_id` = l'id letto, e il
//          successo arriva a `dopoRiuscito`;
//        - una domanda NUOVA alla conferma rilegge la credenziale;
//        - la credenziale sparita chiude la domanda con l'avviso.
// Note: ⛔ `useNotify`, lo store auth, i bersagli e vue-i18n sono mockati come
//        nella spec di `useForzaturaConfermata`: qui si prova il BB.
//
// Indice test:
//  1) passa al primo tempo: `dopoRiuscito`, nessuna lettura, nessun dialog
//  2) rifiuto confermabile -> lettura con l'email del gesto -> dialog;
//     conferma -> dichiarazione con l'id letto -> `dopoRiuscito`
//  3) alla conferma il DB chiede di nuovo: la credenziale si rilegge
//  4) credenziale sparita: avviso, domanda chiusa, niente dialog
//  5) annulla: domanda e credenziale chiuse, conferma non rimanda niente
// ------------------------------------------------------------

import { describe, it, expect, vi, beforeEach } from 'vitest'

const notifiche = {
  success: vi.fn(),
  error: vi.fn(),
  warn: vi.fn(),
  systemError: vi.fn(),
  errorConAzioni: vi.fn(),
}

vi.mock('vue-i18n', () => ({ useI18n: () => ({ t: (k) => k }) }))
vi.mock('../../stores/auth', () => ({ useAuthStore: () => ({ isSuperAdmin: false }) }))
vi.mock('./useNotify', () => ({ useNotify: () => notifiche }))
vi.mock('../bersagli', () => ({ estraiBersagli: () => [] }))
vi.mock('../bersaglioGesto', () => ({ azioniDaBersagli: () => [] }))
vi.mock('../richiestaAmministratore', () => ({ azioniRichiestaAmministratore: () => [] }))

const { useRiusoCredenziale } = await import('./useRiusoCredenziale')

// Il rifiuto confermabile nella forma in cui axios lo consegna.
function domanda(message = 'Email gia\' di mrossi') {
  return { response: { status: 409, data: { error: {
    code: 'E_CREDENZIALE_DA_CONFERMARE', message, ui_action: 'confirm_and_retry',
  } } } }
}
const ok = (data) => ({ data: { data } })
const credenzialeLetta = (credenziale) => Promise.resolve(ok({ credenziale }))

beforeEach(() => {
  Object.values(notifiche).forEach((f) => f.mockClear())
})

describe('useRiusoCredenziale', () => {
  it('passa al primo tempo: dopoRiuscito, nessuna lettura, nessun dialog', async () => {
    const leggiCredenziale = vi.fn()
    const dopoRiuscito = vi.fn()
    const chiamata = vi.fn().mockResolvedValue(ok({ id: 1 }))
    const riuso = useRiusoCredenziale({ leggiCredenziale, dopoRiuscito })

    expect(await riuso.esegui('a@b.it', chiamata)).toEqual({ id: 1 })
    expect(chiamata).toHaveBeenCalledWith({})
    expect(leggiCredenziale).not.toHaveBeenCalled()
    expect(dopoRiuscito).toHaveBeenCalledWith({ id: 1 })
    expect(riuso.dialogVisibile.value).toBe(false)
  })

  it('rifiuto confermabile: lettura, dialog, conferma col suo id', async () => {
    const leggiCredenziale = vi.fn(() => credenzialeLetta({ auth_user_id: 99, username: 'mrossi', vesti: [] }))
    const dopoRiuscito = vi.fn()
    const chiamata = vi.fn()
      .mockRejectedValueOnce(domanda())
      .mockResolvedValueOnce(ok({ id: 2 }))
    const riuso = useRiusoCredenziale({ leggiCredenziale, dopoRiuscito })

    expect(await riuso.esegui('a@b.it', chiamata)).toBeNull()
    expect(leggiCredenziale).toHaveBeenCalledWith('a@b.it')
    expect(riuso.dialogVisibile.value).toBe(true)
    expect(riuso.richiestaConferma.value.messaggio).toBe('Email gia\' di mrossi')
    expect(notifiche.error).not.toHaveBeenCalled()
    expect(dopoRiuscito).not.toHaveBeenCalled()

    expect(await riuso.conferma()).toEqual({ id: 2 })
    expect(chiamata).toHaveBeenLastCalledWith({ riusa_auth_user_id: 99 })
    expect(dopoRiuscito).toHaveBeenCalledWith({ id: 2 })
    expect(riuso.dialogVisibile.value).toBe(false)
  })

  it('alla conferma il DB chiede di nuovo: la credenziale si rilegge', async () => {
    const leggiCredenziale = vi.fn()
      .mockImplementationOnce(() => credenzialeLetta({ auth_user_id: 99, username: 'mrossi', vesti: [] }))
      .mockImplementationOnce(() => credenzialeLetta({ auth_user_id: 77, username: 'mbianchi', vesti: [] }))
    const chiamata = vi.fn()
      .mockRejectedValueOnce(domanda())
      .mockRejectedValueOnce(domanda('Email gia\' di mbianchi'))
    const riuso = useRiusoCredenziale({ leggiCredenziale })

    await riuso.esegui('a@b.it', chiamata)
    expect(await riuso.conferma()).toBeNull()
    expect(leggiCredenziale).toHaveBeenCalledTimes(2)
    expect(riuso.credenziale.value.auth_user_id).toBe(77)
    expect(riuso.dialogVisibile.value).toBe(true)
  })

  it('credenziale sparita: avviso, domanda chiusa, niente dialog', async () => {
    const riuso = useRiusoCredenziale({ leggiCredenziale: () => credenzialeLetta(null) })

    await riuso.esegui('a@b.it', vi.fn().mockRejectedValueOnce(domanda()))
    expect(notifiche.warn).toHaveBeenCalledWith('common.riuso_credenziale.sparita')
    expect(riuso.richiestaConferma.value).toBeNull()
    expect(riuso.dialogVisibile.value).toBe(false)
  })

  it('annulla: domanda e credenziale chiuse, la conferma non rimanda niente', async () => {
    const chiamata = vi.fn().mockRejectedValueOnce(domanda())
    const riuso = useRiusoCredenziale({
      leggiCredenziale: () => credenzialeLetta({ auth_user_id: 99, username: 'mrossi', vesti: [] }),
    })

    await riuso.esegui('a@b.it', chiamata)
    riuso.annulla()
    expect(riuso.dialogVisibile.value).toBe(false)
    expect(await riuso.conferma()).toBeNull()
    expect(chiamata).toHaveBeenCalledTimes(1)
  })
})
