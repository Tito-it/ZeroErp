// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: «Invia per email» una stampa (`EmailDocumentoDrawer`,
//        brief-db-email-documenti-stampati giro FE): all'apertura nasce la
//        bozza e il form la mostra (testo dall'HTML); il destinatario proposto
//        si sceglie; l'invio scrive la bozza SOLO se e' cambiata, con le due
//        forme del corpo; l'esito si dice dalla bozza che torna; uscire senza
//        inviare chiede e annulla la bozza.
// Note: si monta il drawer vero; finti il guscio `AppDrawer` (corpo + Salva
//       che emette `save`, e la sua uscita che passa da `confermaUscita`), il
//       client API, le notifiche e la conferma.
//
// Indice test:
//  1. all'apertura nasce la bozza: destinatario, oggetto e testo dal suo HTML
//  2. la nascita rifiutata chiude il drawer
//  3. il proposto si sceglie come A; l'invio con modifiche scrive prima la
//     bozza (testo e HTML riscritto) e poi spedisce
//  4. invio senza modifiche: nessun PATCH; READY si dice «in invio»
//  5. destinatario non valido: Invia spento
//  6. uscire senza inviare chiede, e alla conferma annulla la bozza
//  7. chiuso mentre la bozza nasce: quella che arriva dopo si annulla, e la
//     riapertura su un'altra stampa compone la SUA bozza
//  8. la stampa cambia a drawer aperto: la bozza di prima si annulla
//  9. la bozza torna DRAFT dopo l'invio: fallita, il drawer resta aperto
// 10. l'autore sceglie «personale»: un PATCH del solo ambito, e a video va
//     l'ambito della bozza che torna; il testo che sta scrivendo resta
// 11. chi non ha un reparto e chiede il reparto resta personale: lo si dice
// 12. chi non e' l'autore ha la scelta spenta; una bozza SISTEMA non ce l'ha
// 13. aperto dentro un documento emesso (catena in sola lettura): il corpo e'
//     vivo e «Invia» c'e'. ⚠️ Col guscio VERO: quello finto non legge la
//     catena, e il difetto del 2026-12-21 passava con dodici casi verdi
// 14. «Vedi» apre l'allegato a video; un Word non ce l'ha, si scarica soltanto
// 15. l'invio rifiutato per un allegato: il motivo resta a video e l'allegato
//     si toglie; tolto lui, il motivo se ne va
// 16. la stampa scelta dal picker e rifiutata: il motivo resta a video
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref, watch } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { READONLY_KEY } from '../../core/composables/useReadonlyMode'

const api = vi.hoisted(() => ({
  creaBozzaDaDocumento: vi.fn(),
  getBozza: vi.fn(),
  modificaBozza: vi.fn(),
  inviaBozza: vi.fn(),
  annullaBozza: vi.fn(),
  allegaFileBozza: vi.fn(),
  allegaDocumentoBozza: vi.fn(),
  togliAllegatoBozza: vi.fn(),
  downloadEmailAllegato: vi.fn(),
}))
vi.mock('../../core/api/email', () => api)

const notify = vi.hoisted(() => ({
  success: vi.fn(), info: vi.fn(), warn: vi.fn(), error: vi.fn(),
  systemError: vi.fn(), errorConAzioni: vi.fn(),
}))
vi.mock('../../core/composables/useNotify', () => ({ useNotify: () => notify }))

const conferma = vi.hoisted(() => ({ ultima: null }))
vi.mock('../../core/composables/useConfirmAction', () => ({
  useConfirmAction: () => ({
    confirmAction: (opzioni) => { conferma.ultima = opzioni },
  }),
}))
vi.mock('../../core/composables/useFileDownload', () => ({
  useFileDownload: () => ({ download: vi.fn() }),
}))
const IO = 42
vi.mock('../../stores/auth', () => ({
  useAuthStore: () => ({
    isActionAllowed: () => true, isSuperAdmin: false,
    user: { utente: { auth_user_id: 42 } },
  }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: EmailDocumentoDrawer } = await import('./EmailDocumentoDrawer.vue')

// Il guscio: il corpo com'e', un Salva che emette `save`, e un'uscita che
// passa da `confermaUscita` come quella vera.
const AppDrawerFinto = defineComponent({
  name: 'AppDrawerFinto',
  props: {
    visible: { type: Boolean, default: false },
    saveDisabled: { type: Boolean, default: false },
    confermaUscita: { type: Function, default: (chiudi) => chiudi() },
  },
  emits: ['save', 'update:visible'],
  setup(props, { slots, emit }) {
    return () => h('div', [
      slots.default?.(),
      h('button', { class: 'salva-finto', onClick: () => emit('save') }, 'salva'),
      h('button', {
        class: 'esci-finto',
        onClick: () => props.confermaUscita(() => emit('update:visible', false)),
      }, 'esci'),
    ])
  },
})
const Vuoto = defineComponent({ render: () => null })

const BOZZA = {
  id: 7,
  stato: 'DRAFT',
  ambito: 'REPARTO',
  creato_da_user_id: IO,
  destinatario: null,
  destinatari_cc: [],
  oggetto: 'Preventivo n. P-1 - Acme',
  corpo_html: '<p>Buongiorno,</p><p>in allegato il preventivo.</p>',
  corpo_testo: 'Buongiorno, in allegato il preventivo.',
  allegati: [{ id: 1, origine: 'DOCUMENTO', nome_file: 'P-1.pdf', dimensione_bytes: 1024 }],
}
const PROPOSTI = [
  { parte: 'CONTROPARTE', soggetto_ruolo_id: 3, contatto_id: 11, nominativo: 'Rossi', email: 'rossi@example.invalid', predefinito: true },
]

const risposta = (data) => Promise.resolve({ data: { data } })

async function apri() {
  const w = monta(EmailDocumentoDrawer, {
    visible: false, documentoGeneratoId: 99, sorgenteCode: 'PREVENTIVO', sorgenteId: 5,
  }, {
    global: { stubs: { AppDrawer: AppDrawerFinto, PdfDocumentiSorgenteDialog: Vuoto } },
  })
  await w.setProps({ visible: true })
  await flushPromises()
  return w
}

async function clic(w, selettore) {
  await w.find(selettore).trigger('click')
  await flushPromises()
}

describe('EmailDocumentoDrawer — la mail di una stampa', () => {
  beforeEach(() => {
    Object.values(api).forEach((f) => f.mockReset())
    Object.values(notify).forEach((f) => f.mockReset())
    conferma.ultima = null
    api.creaBozzaDaDocumento.mockImplementation(
      () => risposta({ bozza: { ...BOZZA }, destinatari_proposti: PROPOSTI }),
    )
  })

  it('1. all\'apertura nasce la bozza e il form la mostra', async () => {
    const w = await apri()
    expect(api.creaBozzaDaDocumento).toHaveBeenCalledWith(99)
    expect(w.find('#email-doc-oggetto').element.value).toBe(BOZZA.oggetto)
    expect(w.find('#email-doc-testo').element.value).toBe('Buongiorno,\n\nin allegato il preventivo.')
    expect(w.text()).toContain('P-1.pdf')
    expect(w.text()).toContain('rossi@example.invalid')
  })

  it('2. la nascita rifiutata chiude il drawer', async () => {
    api.creaBozzaDaDocumento.mockRejectedValue({ response: { data: { error: { code: 'E_EMAIL_DOCUMENTO_SENZA_FILE', message: 'senza file' } } } })
    const w = await apri()
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('3. il proposto come A; l\'invio scrive la bozza e poi spedisce', async () => {
    api.modificaBozza.mockImplementation(() => risposta({ ...BOZZA, destinatario: 'rossi@example.invalid' }))
    api.inviaBozza.mockImplementation(() => risposta({ ...BOZZA, stato: 'SENT' }))
    const w = await apri()
    const usaA = w.findAll('button').find((b) => b.text() === 'documenti.email.usa_come_a')
    await usaA.trigger('click')
    await w.find('#email-doc-testo').setValue('Ciao,\n\necco il <preventivo>.')
    await clic(w, '.salva-finto')

    expect(api.modificaBozza).toHaveBeenCalledWith(7, {
      destinatario: 'rossi@example.invalid',
      destinatari_cc: [],
      oggetto: BOZZA.oggetto,
      corpo_testo: 'Ciao,\n\necco il <preventivo>.',
      corpo_html: '<p>Ciao,</p><p>ecco il &lt;preventivo&gt;.</p>',
    })
    expect(api.inviaBozza).toHaveBeenCalledWith(7)
    expect(api.modificaBozza.mock.invocationCallOrder[0]).toBeLessThan(api.inviaBozza.mock.invocationCallOrder[0])
    expect(notify.success).toHaveBeenCalledTimes(1)
    expect(w.emitted('inviata')).toHaveLength(1)
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('4. invio senza modifiche: nessun PATCH; READY e\' «in invio»', async () => {
    api.creaBozzaDaDocumento.mockImplementation(() => risposta({
      bozza: { ...BOZZA, destinatario: 'rossi@example.invalid' }, destinatari_proposti: PROPOSTI,
    }))
    api.inviaBozza.mockImplementation(() => risposta({ ...BOZZA, stato: 'READY' }))
    const w = await apri()
    await clic(w, '.salva-finto')
    expect(api.modificaBozza).not.toHaveBeenCalled()
    expect(api.inviaBozza).toHaveBeenCalledWith(7)
    expect(notify.warn).toHaveBeenCalledTimes(1)
    expect(notify.success).not.toHaveBeenCalled()
  })

  it('5. destinatario non valido: Invia spento', async () => {
    const w = await apri()
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
    await w.find('#email-doc-a').setValue('non-un-indirizzo')
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(true)
    await w.find('#email-doc-a').setValue('ok@example.invalid')
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(false)
  })

  it('6. uscire senza inviare chiede, e alla conferma annulla la bozza', async () => {
    api.annullaBozza.mockImplementation(() => risposta({ ...BOZZA, stato: 'CANCELLED' }))
    const w = await apri()
    await clic(w, '.esci-finto')
    expect(conferma.ultima?.header).toBeTruthy()
    expect(api.annullaBozza).not.toHaveBeenCalled()
    expect(w.emitted('update:visible')).toBeUndefined()

    await conferma.ultima.onAccept()
    await flushPromises()
    expect(api.annullaBozza).toHaveBeenCalledWith(7)
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  // La risposta della nascita puo' arrivare a drawer gia' chiuso: quella
  // bozza non e' di nessuno, e non deve restare in mano al componente.
  it('7. chiuso mentre la bozza nasce: si annulla, e la riapertura compone la sua', async () => {
    let arriva
    api.creaBozzaDaDocumento.mockImplementationOnce(() => new Promise((r) => { arriva = r }))
    api.annullaBozza.mockImplementation(() => risposta({ ...BOZZA, stato: 'CANCELLED' }))
    const w = monta(EmailDocumentoDrawer, {
      visible: true, documentoGeneratoId: 99, sorgenteCode: 'PREVENTIVO', sorgenteId: 5,
    }, {
      global: { stubs: { AppDrawer: AppDrawerFinto, PdfDocumentiSorgenteDialog: Vuoto } },
    })
    await flushPromises()
    await w.setProps({ visible: false })
    arriva({ data: { data: { bozza: { ...BOZZA, id: 7 }, destinatari_proposti: [] } } })
    await flushPromises()
    expect(api.annullaBozza).toHaveBeenCalledWith(7)

    api.creaBozzaDaDocumento.mockImplementation(() => risposta({
      bozza: { ...BOZZA, id: 8, oggetto: 'Ordine n. O-2' }, destinatari_proposti: [],
    }))
    await w.setProps({ documentoGeneratoId: 100, visible: true })
    await flushPromises()
    expect(api.creaBozzaDaDocumento).toHaveBeenLastCalledWith(100)
    expect(w.find('#email-doc-oggetto').element.value).toBe('Ordine n. O-2')
  })

  it('8. la stampa cambia a drawer aperto: la bozza di prima si annulla', async () => {
    api.annullaBozza.mockImplementation(() => risposta({ ...BOZZA, stato: 'CANCELLED' }))
    const w = await apri()
    api.creaBozzaDaDocumento.mockImplementation(() => risposta({
      bozza: { ...BOZZA, id: 8, oggetto: 'Ordine n. O-2' }, destinatari_proposti: [],
    }))
    await w.setProps({ documentoGeneratoId: 100 })
    await flushPromises()
    expect(api.annullaBozza).toHaveBeenCalledWith(7)
    expect(api.creaBozzaDaDocumento).toHaveBeenLastCalledWith(100)
    expect(w.find('#email-doc-oggetto').element.value).toBe('Ordine n. O-2')
  })

  // D-28: DRAFT dopo l'invio vuol dire tentativi finiti. Non e' «in invio».
  it('9. la bozza torna DRAFT dopo l\'invio: fallita, il drawer resta aperto', async () => {
    api.creaBozzaDaDocumento.mockImplementation(() => risposta({
      bozza: { ...BOZZA, destinatario: 'rossi@example.invalid' }, destinatari_proposti: PROPOSTI,
    }))
    api.inviaBozza.mockImplementation(() => risposta({ ...BOZZA, destinatario: 'rossi@example.invalid', stato: 'DRAFT' }))
    const w = await apri()
    await clic(w, '.salva-finto')
    expect(notify.error).toHaveBeenCalledTimes(1)
    expect(notify.warn).not.toHaveBeenCalled()
    expect(w.emitted('inviata')).toBeUndefined()
    expect(w.emitted('update:visible')).toBeUndefined()
    expect(w.findComponent(AppDrawerFinto).props('saveDisabled')).toBe(false)
  })

  const scelta = (w) => w.findComponent({ name: 'SelectButton' })

  it('10. l\'autore sceglie «personale»: PATCH del solo ambito, il testo resta', async () => {
    api.modificaBozza.mockImplementation(() => risposta({ ...BOZZA, ambito: 'OPERATORE' }))
    const w = await apri()
    expect(scelta(w).props('modelValue')).toBe('REPARTO')
    expect(scelta(w).props('disabled')).toBe(false)
    await w.find('#email-doc-testo').setValue('Sto scrivendo.')

    scelta(w).vm.$emit('update:modelValue', 'OPERATORE')
    await flushPromises()

    expect(api.modificaBozza).toHaveBeenCalledWith(7, { ambito: 'OPERATORE' })
    expect(scelta(w).props('modelValue')).toBe('OPERATORE')
    expect(w.find('#email-doc-testo').element.value).toBe('Sto scrivendo.')
    expect(notify.info).not.toHaveBeenCalled()

    // La stessa scelta, o il clic che la svuota: nessuna chiamata.
    scelta(w).vm.$emit('update:modelValue', 'OPERATORE')
    scelta(w).vm.$emit('update:modelValue', null)
    await flushPromises()
    expect(api.modificaBozza).toHaveBeenCalledTimes(1)
  })

  it('11. senza reparto il reparto chiesto resta personale, e lo si dice', async () => {
    api.creaBozzaDaDocumento.mockImplementation(
      () => risposta({ bozza: { ...BOZZA, ambito: 'OPERATORE' }, destinatari_proposti: [] }),
    )
    api.modificaBozza.mockImplementation(() => risposta({ ...BOZZA, ambito: 'OPERATORE' }))
    const w = await apri()

    scelta(w).vm.$emit('update:modelValue', 'REPARTO')
    await flushPromises()

    expect(api.modificaBozza).toHaveBeenCalledWith(7, { ambito: 'REPARTO' })
    expect(scelta(w).props('modelValue')).toBe('OPERATORE')
    expect(notify.info).toHaveBeenCalledWith('documenti.email.ambito_senza_reparto')
  })

  it('12. non autore: scelta spenta; bozza SISTEMA: nessuna scelta', async () => {
    api.creaBozzaDaDocumento.mockImplementation(
      () => risposta({ bozza: { ...BOZZA, creato_da_user_id: IO + 1 }, destinatari_proposti: [] }),
    )
    const altrui = await apri()
    expect(scelta(altrui).props('disabled')).toBe(true)
    expect(altrui.text()).toContain('documenti.email.ambito_solo_autore')

    api.creaBozzaDaDocumento.mockImplementation(
      () => risposta({ bozza: { ...BOZZA, ambito: 'SISTEMA' }, destinatari_proposti: [] }),
    )
    const sistema = await apri()
    expect(scelta(sistema).exists()).toBe(false)
  })

  it('13. aperto da un documento in sola lettura si compone e si invia', async () => {
    // Il Drawer di PrimeVue senza teleport ne' animazione: resta vero `AppDrawer`.
    const DrawerNudo = defineComponent({
      props: { visible: { type: Boolean, default: false } },
      emits: ['after-show', 'update:visible'],
      setup(props, { slots, emit }) {
        watch(() => props.visible, (v) => { if (v) emit('after-show') }, { flush: 'post' })
        return () => (props.visible ? h('div', [slots.default?.(), slots.footer?.()]) : null)
      },
    })
    api.creaBozzaDaDocumento.mockImplementation(() => risposta({
      bozza: { ...BOZZA, destinatario: 'rossi@example.invalid' }, destinatari_proposti: [],
    }))
    api.inviaBozza.mockImplementation(() => risposta({ ...BOZZA, stato: 'SENT' }))
    const w = monta(EmailDocumentoDrawer, {
      visible: false, documentoGeneratoId: 99, sorgenteCode: 'PREVENTIVO', sorgenteId: 5,
    }, {
      provide: { [READONLY_KEY]: ref(true) },
      global: { stubs: { Drawer: DrawerNudo, PdfDocumentiSorgenteDialog: Vuoto } },
    })
    await w.setProps({ visible: true })
    await flushPromises()

    expect(w.find('#email-doc-oggetto').exists()).toBe(true)
    expect(w.find('.app-readonly').exists()).toBe(false)
    const invia = w.findAll('.app-form-footer button')
      .find((b) => b.text().includes('documenti.email.invia'))
    expect(invia).toBeTruthy()
    await invia.trigger('click')
    await flushPromises()
    expect(api.inviaBozza).toHaveBeenCalledWith(7)
  })

  it('14. «Vedi» legge l\'allegato; un Word si scarica soltanto', async () => {
    api.creaBozzaDaDocumento.mockImplementation(() => risposta({
      bozza: {
        ...BOZZA,
        allegati: [
          { id: 1, origine: 'DOCUMENTO', nome_file: 'P-1.pdf', mime_type: 'application/pdf', dimensione_bytes: 10 },
          { id: 2, origine: 'UPLOAD', nome_file: 'lettera.docx', mime_type: 'application/msword', dimensione_bytes: 10 },
        ],
      },
      destinatari_proposti: [],
    }))
    const blob = new Blob(['%PDF'], { type: 'application/pdf' })
    api.downloadEmailAllegato.mockResolvedValue({ data: blob })
    const Dialogo = defineComponent({ name: 'DialogoFinto', props: ['file'], render: () => null })
    const w = monta(EmailDocumentoDrawer, {
      visible: true, documentoGeneratoId: 99, sorgenteCode: 'PREVENTIVO', sorgenteId: 5,
    }, {
      global: { stubs: { AppDrawer: AppDrawerFinto, PdfDocumentiSorgenteDialog: Vuoto, AnteprimaFileDialog: Dialogo } },
    })
    await flushPromises()
    const vedi = w.findAll('button[aria-label="core.anteprima_file.vedi"]')
    expect(vedi).toHaveLength(1)
    await vedi[0].trigger('click')
    const file = w.findComponent(Dialogo).props('file')
    expect(file.nome).toBe('P-1.pdf')
    expect(await file.carica()).toBe(blob)
    expect(api.downloadEmailAllegato).toHaveBeenCalledWith(1)
  })

  const rifiutata = (message) => ({
    response: { data: { error: { code: 'E_EMAIL_DOCUMENTO_SUPERATO', message } } },
  })

  it('15. l\'invio rifiutato lascia il motivo a video finché l\'allegato non si toglie', async () => {
    const conDestinatario = { ...BOZZA, destinatario: 'rossi@example.invalid' }
    api.creaBozzaDaDocumento.mockImplementation(
      () => risposta({ bozza: conDestinatario, destinatari_proposti: PROPOSTI }),
    )
    api.getBozza.mockImplementation(() => risposta(conDestinatario))
    api.inviaBozza.mockRejectedValue(rifiutata('la stampa è superata'))
    const w = await apri()
    await clic(w, '.salva-finto')
    expect(w.emitted('update:visible')).toBeUndefined()
    expect(w.find('[data-rifiuto]').text()).toContain('la stampa è superata')

    api.togliAllegatoBozza.mockImplementation(() => risposta({}))
    api.getBozza.mockImplementation(() => risposta({ ...conDestinatario, allegati: [] }))
    await clic(w, '.app-elenco-voce .p-button-danger')
    expect(api.togliAllegatoBozza).toHaveBeenCalledWith(1)
    expect(w.find('[data-rifiuto]').exists()).toBe(false)
    expect(w.text()).not.toContain('P-1.pdf')
  })

  it('16. la stampa rifiutata dal picker lascia il motivo a video', async () => {
    api.allegaDocumentoBozza.mockRejectedValue(rifiutata('fattura non inviata'))
    const w = await apri()
    w.findComponent(Vuoto).vm.$emit('scegli-file', { id: 33 })
    await flushPromises()
    expect(api.allegaDocumentoBozza).toHaveBeenCalledWith(7, 33)
    expect(w.find('[data-rifiuto]').text()).toContain('fattura non inviata')
  })
})
