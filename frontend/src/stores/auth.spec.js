// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Test dello store `auth` sugli eventi delle altre schede (brief
//        sicurezza §2): un logout fatto altrove porta questa scheda al login
//        col SUO motivo, non con «sessione scaduta» (rilievo di Tid,
//        2026-09-29).
// Note: `core/api` è finto (niente axios, niente router); `core/sessione` è
//       quello vero tranne l'iscrizione agli eventi, catturata per poterla
//       chiamare come farebbe il BroadcastChannel.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) LOGOUT da un'altra scheda → login col motivo USCITA_ALTRA_SCHEDA
2) login col secondo fattore attivo → sfida, nessun access, nessun profilo
3) secondo passo → access in memoria, profilo, codici di recupero rimasti
4) secondo passo senza codice di recupero → rimasti null
5) obbligo del secondo fattore → dal profilo (`obblighi_pendenti`), non ricalcolato
6) la chiave d'ingresso è del canale: email per PORTALE e SHOP, nome utente per ADMIN (L-4)
7) il profilo consegna il fuso dell'azienda a `core/utils/date` (F-1)
8) emittente di scrittura dal profilo di /me/ (brief-db-emittente-del-super-admin §4.4):
   operatore configurato → la sua azienda; operatore senza riga e admin globale
   senza scelta → null; admin globale con l'emittente scelto → quello attivo
9)  login con più vesti → la scelta, nessun access, nessun profilo (B5)
10) secondo passo con più vesti → la scelta e i codici di recupero rimasti, nessun access
11) scegliVeste → il percorso della scelta del canale, access in memoria, profilo
12) cambiaVeste → access nuovo in memoria, le altre schede avvisate, si riparte dal boot
    della porta (la base del router, P-PERCORSO-2)
13) cambiaEmittenteAttivo / cambiaVeste senza access nella risposta → errore, nessun boot
    (`adottaSessioneRiscritta`, una sede per i due cambi)
14) nome e iniziali sono del soggetto della veste: la società cliente la ragione sociale,
    la persona nome e cognome, la ditta individuale la ditta da cliente e la persona da
    operatore; senza soggetto la credenziale, poi il nome utente (R-PROFILO-1)
15) aggiornaPermessi (D-SO-17): adotta il profilo nuovo; senza profilo non legge;
    con più chiamate insieme una lettura sola; una lettura fallita lascia il profilo di prima
16) la pagina torna in primo piano → rilegge, ma non due volte di seguito a pochi secondi
17) il super admin segue la mappa del DB: un'area o un'azione che non c'è gli è chiusa (Q-S-23)
18) logout: riuscito, o sessione già chiusa → via tutto; senza risposta o col server in
    errore → la sessione resta e lo store risponde `false` (S-7)
19) il dominio riservato (`amm_software`) non è un'area della mappa: aperto al super admin,
    chiuso agli altri
*/

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { createPinia, setActivePinia } from 'pinia'

const redirectToLogin = vi.fn()
const apiPost = vi.fn()
const apiGet = vi.fn()
vi.mock('../core/api', () => ({
  default: { post: (...a) => apiPost(...a), get: (...a) => apiGet(...a) },
  rinnovaAccess: vi.fn()
}))
vi.mock('../core/uscitaSessione', () => ({
  redirectToLogin: (...args) => redirectToLogin(...args),
}))

let suEvento = null
vi.mock('../core/sessione', async importOriginal => ({
  ...(await importOriginal()),
  suEventoAltraScheda: fn => {
    suEvento = fn
    return () => {}
  }
}))

const { useAuthStore } = await import('./auth')
const { registerUserScopedResetter } = await import('../core/pinia-plugins/auto-reset')
const { registraRouter } = await import('../core/routerApp')
const { EVENTO_SESSIONE, MOTIVO_USCITA, getAccessToken, azzeraAccess, sessioneMaiChiusa } = await import('../core/sessione')

// Un access dall'aspetto di un JWT, non scaduto (exp fra un'ora).
function accessFinto() {
  const corpo = btoa(JSON.stringify({ exp: Math.floor(Date.now() / 1000) + 3600 }))
  return `x.${corpo}.y`
}

beforeEach(() => {
  setActivePinia(createPinia())
  redirectToLogin.mockClear()
  apiPost.mockReset()
  apiGet.mockReset()
  azzeraAccess()
  suEvento = null
})

describe('eventi delle altre schede', () => {
  it("1) LOGOUT da un'altra scheda → login col motivo USCITA_ALTRA_SCHEDA", () => {
    useAuthStore()
    expect(suEvento).toBeTypeOf('function')
    suEvento({ tipo: EVENTO_SESSIONE.LOGOUT })
    expect(redirectToLogin).toHaveBeenCalledWith(MOTIVO_USCITA.USCITA_ALTRA_SCHEDA)
  })
})

describe('login a due passi (brief sicurezza §3.4-bis, T-4)', () => {
  it('2) login col secondo fattore attivo → sfida, nessun access, nessun profilo', async () => {
    apiPost.mockResolvedValue({ data: { two_factor_required: true, sfida: 'sfida-1', scade_in_secondi: 300 } })
    const auth = useAuthStore()
    const esito = await auth.login('tid', 'pw', 'ADMIN')
    expect(esito).toEqual({ secondoPasso: true, sfida: 'sfida-1' })
    expect(apiPost).toHaveBeenCalledWith('/admin/token/', { username: 'tid', password: 'pw' })
    expect(getAccessToken()).toBeFalsy()
    expect(apiGet).not.toHaveBeenCalled()
  })

  it('3) secondo passo → access in memoria, profilo, codici di recupero rimasti', async () => {
    const access = accessFinto()
    apiPost.mockResolvedValue({ data: { data: { access, codici_recupero_rimasti: 3 } } })
    apiGet.mockResolvedValue({ data: { data: { utente: { username: 'tid' }, obblighi_pendenti: [] } } })
    const auth = useAuthStore()
    const esito = await auth.completaSecondoPasso('sfida-1', { codiceRecupero: 'AB01-CD23-EF45-GH67' })
    expect(apiPost).toHaveBeenCalledWith(
      '/admin/token/secondo-fattore/', { sfida: 'sfida-1', codice_recupero: 'AB01-CD23-EF45-GH67' },
    )
    expect(getAccessToken()).toBe(access)
    expect(apiGet).toHaveBeenCalledWith('/core/me/')
    expect(esito).toEqual({ codiciRecuperoRimasti: 3, sceltaVeste: false })
  })

  it("7) il profilo consegna il fuso dell'azienda a `core/utils/date` (F-1)", async () => {
    const { fusoAziendale, impostaFusoAziendale } = await import('../core/utils/date')
    impostaFusoAziendale(null)
    apiGet.mockResolvedValue({
      data: { data: { utente: {}, obblighi_pendenti: [], fuso_aziendale: 'Asia/Tokyo' } },
    })
    await useAuthStore().fetchProfile()
    expect(fusoAziendale()).toBe('Asia/Tokyo')
    impostaFusoAziendale(null)
  })

  it('4) secondo passo senza codice di recupero → rimasti null', async () => {
    apiPost.mockResolvedValue({ data: { data: { access: accessFinto() } } })
    apiGet.mockResolvedValue({ data: { data: { utente: {}, obblighi_pendenti: [] } } })
    const auth = useAuthStore()
    const esito = await auth.completaSecondoPasso('sfida-1', { codice: '123456' })
    expect(apiPost).toHaveBeenCalledWith('/admin/token/secondo-fattore/', { sfida: 'sfida-1', codice: '123456' })
    expect(esito).toEqual({ codiciRecuperoRimasti: null, sceltaVeste: false })
  })

  it("6) la chiave d'ingresso è del canale: email per PORTALE e SHOP (L-4)", async () => {
    apiPost.mockResolvedValue({ data: { two_factor_required: true, sfida: 's' } })
    const auth = useAuthStore()
    await auth.login('ada@example.it', 'pw', 'PORTALE')
    expect(apiPost).toHaveBeenLastCalledWith('/portale/token/', { email: 'ada@example.it', password: 'pw' })
    await auth.login('ada@example.it', 'pw', 'SHOP')
    expect(apiPost).toHaveBeenLastCalledWith('/shop/token/', { email: 'ada@example.it', password: 'pw' })
  })

  it('5) obbligo del secondo fattore → dal profilo, non ricalcolato', () => {
    const auth = useAuthStore()
    auth.user = { obblighi_pendenti: [] }
    expect(auth.mustConfigureSecondFactor).toBe(false)
    auth.user = { obblighi_pendenti: ['SECONDO_FATTORE'] }
    expect(auth.mustConfigureSecondFactor).toBe(true)
  })
})

describe("l'emittente di scrittura dal profilo (brief-db-emittente-del-super-admin §4.4)", () => {
  const configurato = {
    is_admin_globale: false,
    emittente: { emittente_fiscale_id: 7, soggetto_ruolo_id: 70, user_emittente_fiscale_id: 1 },
    emittente_attivo: { emittente_fiscale_id: 7, puo_scegliere: false },
  }
  const senzaRiga = {
    is_admin_globale: false,
    emittente: null,
    emittente_attivo: { emittente_fiscale_id: null, puo_scegliere: false },
  }
  const adminGlobale = {
    is_admin_globale: true,
    emittente: null,
    emittente_attivo: { emittente_fiscale_id: null, puo_scegliere: true },
  }

  it('8) configurato → la sua azienda; senza riga e admin in «tutti» → null; admin con scelta → quella', () => {
    const auth = useAuthStore()
    auth.user = configurato
    expect(auth.emittenteCorrente?.id).toBe(7)
    expect(auth.emittenteScritturaId).toBe(7)
    expect(auth.emittenteScritturaSoggettoRuoloId).toBe(70)

    // ⭐ Il caso che cambia: prima il blocco era il gestore globale.
    auth.user = senzaRiga
    expect(auth.emittenteCorrente).toBeNull()
    expect(auth.emittenteScritturaId).toBeNull()
    expect(auth.emittenteScritturaSoggettoRuoloId).toBeNull()

    auth.user = adminGlobale
    expect(auth.emittenteCorrente).toBeNull()
    expect(auth.emittenteScritturaId).toBeNull()

    auth.user = {
      ...adminGlobale,
      emittente_attivo: { emittente_fiscale_id: 9, soggetto_ruolo_id: 90, puo_scegliere: true },
    }
    expect(auth.emittenteScritturaId).toBe(9)
    expect(auth.emittenteScritturaSoggettoRuoloId).toBe(90)
  })
})

describe('login «per chi» (B5 di brief-db-accessi-area-clienti §5.5.8)', () => {
  const VESTI = [
    { identita_id: 7, ruolo_applicativo: 'CLIENTE', denominazione: 'Alfa Srl' },
    { identita_id: 8, ruolo_applicativo: 'CLIENTE', denominazione: 'Beta Spa' },
  ]

  it('9) login con più vesti → la scelta, nessun access, nessun profilo', async () => {
    apiPost.mockResolvedValue({ data: { veste_da_scegliere: true, sfida: 'scelta-1', vesti: VESTI } })
    const auth = useAuthStore()
    const esito = await auth.login('ada@example.it', 'pw', 'PORTALE')
    expect(esito).toEqual({ secondoPasso: false, sceltaVeste: true, sfida: 'scelta-1', vesti: VESTI })
    expect(getAccessToken()).toBeFalsy()
    expect(apiGet).not.toHaveBeenCalled()
  })

  it('10) secondo passo con più vesti → la scelta e i codici rimasti, nessun access', async () => {
    apiPost.mockResolvedValue({
      data: { data: { veste_da_scegliere: true, sfida: 'scelta-2', vesti: VESTI, codici_recupero_rimasti: 4 } },
    })
    const auth = useAuthStore()
    auth.setLoginChannel('PORTALE')
    const esito = await auth.completaSecondoPasso('sfida-1', { codice: '123456' })
    expect(apiPost).toHaveBeenCalledWith('/portale/token/secondo-fattore/', { sfida: 'sfida-1', codice: '123456' })
    expect(esito).toEqual({ codiciRecuperoRimasti: 4, sceltaVeste: true, sfida: 'scelta-2', vesti: VESTI })
    expect(getAccessToken()).toBeFalsy()
    expect(apiGet).not.toHaveBeenCalled()
  })

  it('11) scegliVeste → il percorso della scelta del canale, access, profilo', async () => {
    const access = accessFinto()
    apiPost.mockResolvedValue({ data: { data: { access } } })
    apiGet.mockResolvedValue({ data: { data: { utente: {}, obblighi_pendenti: [] } } })
    const auth = useAuthStore()
    auth.setLoginChannel('PORTALE')
    await auth.scegliVeste('scelta-1', 8)
    expect(apiPost).toHaveBeenCalledWith('/portale/token/veste/', { sfida: 'scelta-1', identita_id: 8 })
    expect(getAccessToken()).toBe(access)
    expect(apiGet).toHaveBeenCalledWith('/core/me/')
  })

  it('12) cambiaVeste → access nuovo, altre schede avvisate, si riparte dal boot', async () => {
    const access = accessFinto()
    apiPost.mockResolvedValue({ data: { data: { access } } })
    const assign = vi.fn()
    vi.stubGlobal('location', { ...window.location, assign })
    // ⭐ Il boot riparte dalla BASE del router, cioe' dalla porta da cui si e'
    //    entrati (P-PERCORSO-2, 2026-12-04): il cliente di Rossi resta su
    //    `/Rossi/`. Il router finto risolve `/` come quello vero con la base.
    registraRouter({ resolve: (percorso) => ({ href: `/Rossi${percorso}` }) })
    try {
      await useAuthStore().cambiaVeste(8)
    } finally {
      vi.unstubAllGlobals()
    }
    expect(apiPost).toHaveBeenCalledWith('/core/me/veste/', { identita_id: 8 })
    expect(getAccessToken()).toBe(access)
    expect(assign).toHaveBeenCalledWith('/Rossi/')
  })

  it('13) i due cambi senza access nella risposta → errore, la sessione resta e niente boot', async () => {
    apiPost.mockResolvedValue({ data: { data: {} } })
    const assign = vi.fn()
    vi.stubGlobal('location', { ...window.location, assign })
    try {
      const auth = useAuthStore()
      await expect(auth.cambiaVeste(8)).rejects.toThrow('Cambio di veste senza token')
      await expect(auth.cambiaEmittenteAttivo(3)).rejects.toThrow('Cambio emittente senza token')
    } finally {
      vi.unstubAllGlobals()
    }
    expect(assign).not.toHaveBeenCalled()
  })
})

describe('chi è entrato, a video (R-PROFILO-1 di brief-db-accessi-area-clienti)', () => {
  const SOCIETA = { nome: null, cognome: null, ragione_sociale: 'Beta Spa' }
  const PERSONA = { nome: 'Anna', cognome: 'Neri', ragione_sociale: null }
  const DITTA = { nome: 'Anna', cognome: 'Neri', ragione_sociale: 'Officina Neri' }
  const CREDENZIALE = { first_name: 'Ugo', last_name: 'Bianchi', username: 'ugo@example.invalid' }

  it.each([
    ['società cliente', 'CLIENTE', SOCIETA, CREDENZIALE, 'Beta Spa', 'BE'],
    ['persona cliente', 'CLIENTE', PERSONA, CREDENZIALE, 'Anna Neri', 'AN'],
    ['ditta individuale cliente', 'CLIENTE', DITTA, CREDENZIALE, 'Officina Neri', 'OF'],
    ['la stessa, da operatore', 'OPERATORE', DITTA, CREDENZIALE, 'Anna Neri', 'AN'],
    ['soggetto senza nome', 'CLIENTE', {}, CREDENZIALE, 'Ugo Bianchi', 'UB'],
    ['solo il nome utente', 'CLIENTE', null, { username: 'ugo@example.invalid' }, 'ugo@example.invalid', 'UG'],
  ])('14) %s', (_caso, ruolo, soggetto, utente, nome, iniziali) => {
    const auth = useAuthStore()
    auth.user = { ruolo_applicativo: ruolo, soggetto, utente }
    expect(auth.displayName).toBe(nome)
    expect(auth.iniziali).toBe(iniziali)
  })

  it('14-bis) nessun profilo → nome vuoto e «?»', () => {
    const auth = useAuthStore()
    expect(auth.displayName).toBe('')
    expect(auth.iniziali).toBe('?')
  })
})

describe('i permessi riletti a sessione aperta (D-SO-17, brief-db-be-fe-permessi-sotto-oggetti §5.11)', () => {
  const PRIMA = { permessi_oggetto: { 'anagrafiche.indirizzo': 'TUTTO' } }
  const DOPO = { permessi_oggetto: { 'anagrafiche.indirizzo': 'LETTURA' } }

  it('15) adotta il profilo nuovo, una lettura per volta; senza profilo non legge', async () => {
    const auth = useAuthStore()
    await auth.aggiornaPermessi()
    expect(apiGet).not.toHaveBeenCalled()

    auth.user = PRIMA
    apiGet.mockResolvedValue({ data: { data: DOPO } })
    await Promise.all([auth.aggiornaPermessi(), auth.aggiornaPermessi()])
    expect(apiGet).toHaveBeenCalledTimes(1)
    expect(apiGet).toHaveBeenCalledWith('/core/me/')
    expect(auth.getLivelloOggetto('anagrafiche', 'indirizzo')).toBe('LETTURA')
  })

  it('15-bis) una lettura fallita lascia il profilo di prima', async () => {
    const auth = useAuthStore()
    auth.user = PRIMA
    apiGet.mockRejectedValue(new Error('rete'))
    await auth.aggiornaPermessi()
    expect(auth.user).toEqual(PRIMA)
  })

  // ⚠️ Gli store dei test precedenti ascoltano ancora la finestra (uno per
  //    Pinia): si conta la DIFFERENZA fra i due eventi, non il totale.
  it('16) la pagina torna in primo piano → rilegge, non due volte a pochi secondi', async () => {
    const auth = useAuthStore()
    auth.user = PRIMA
    apiGet.mockResolvedValue({ data: { data: DOPO } })
    window.dispatchEvent(new Event('focus'))
    await vi.waitFor(() => expect(auth.getLivelloOggetto('anagrafiche', 'indirizzo')).toBe('LETTURA'))
    const letture = apiGet.mock.calls.length
    document.dispatchEvent(new Event('visibilitychange'))
    await Promise.resolve()
    expect(apiGet.mock.calls.length).toBe(letture)
  })
})

describe('il super admin e le mappe del DB (Q-S-23, brief-db-revisione-script)', () => {
  it("17) passa dove la mappa dice sì; un'area spenta o un'azione ritirata gli è chiusa", () => {
    const auth = useAuthStore()
    auth.user = {
      is_super_admin: true,
      permessi_area: { vendite: 'TUTTO' },
      azioni_abilitate: { genera_fatture_lotti: true },
    }
    expect(auth.isAreaBlocked('vendite')).toBe(false)
    expect(auth.isAreaBlocked('magazzino')).toBe(true)
    expect(auth.isActionAllowed('genera_fatture_lotti')).toBe(true)
    expect(auth.isActionAllowed('azione_ritirata')).toBe(false)
  })
})

describe('logout (S-7, brief-be-fe-db-verifica-sicurezza-2026-12)', () => {
  const conSessione = async () => {
    const auth = useAuthStore()
    apiPost.mockResolvedValueOnce({ data: { data: { access: accessFinto() } } })
    apiGet.mockResolvedValue({ data: { data: { username: 'mario' } } })
    await auth.scegliVeste('sfida', 1)
    return auth
  }

  it.each([
    ['riuscito', () => apiPost.mockResolvedValueOnce({ status: 204 })],
    ['401: la sessione non c\'è più', () => apiPost.mockRejectedValueOnce({ response: { status: 401 } })],
    ['nessun cookie da revocare', () => apiPost.mockRejectedValueOnce({
      response: { status: 400, data: { error: { code: 'E_LOGOUT_NO_TOKEN' } } }
    })],
  ])('18) %s → sessione tolta', async (_nome, rispondi) => {
    const auth = await conSessione()
    const reset = vi.fn()
    registerUserScopedResetter(reset)
    rispondi()
    expect(sessioneMaiChiusa()).toBe(true)
    expect(await auth.logout()).toBe(true)
    // Dopo un'uscita voluta il login non dice «sessione scaduta».
    expect(sessioneMaiChiusa()).toBe(false)
    expect(reset).toHaveBeenCalledOnce()
  })

  it.each([
    ['nessuna risposta', new Error('Network Error')],
    ['server in errore', { response: { status: 500 } }],
  ])('18) %s → la sessione resta, e si risponde false', async (_nome, errore) => {
    const auth = await conSessione()
    const reset = vi.fn()
    registerUserScopedResetter(reset)
    apiPost.mockRejectedValueOnce(errore)
    expect(await auth.logout()).toBe(false)
    expect(reset).not.toHaveBeenCalled()
    expect(getAccessToken()).not.toBeNull()
    expect(sessioneMaiChiusa()).toBe(true)
  })
})

describe('il dominio riservato al super admin non è un\'area del catalogo', () => {
  it('19) amm_software: aperto al super admin, chiuso agli altri, anche se la mappa non lo nomina', () => {
    const auth = useAuthStore()
    auth.user = { is_super_admin: true, permessi_area: { vendite: 'TUTTO' } }
    expect(auth.isAreaBlocked('amm_software')).toBe(false)
    expect(auth.isAreaReadonly('amm_software')).toBe(false)
    auth.user = { is_super_admin: false, permessi_area: { vendite: 'TUTTO' } }
    expect(auth.isAreaBlocked('amm_software')).toBe(true)
  })
})
