// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: le pagine «Fatture» dell'area clienti: totali, elenco coi filtri,
//        dettaglio, PDF e mail su richiesta.
//
// Indice test:
//   1) i totali: una coppia per valuta; lo scaduto solo se c'e'; il giorno a cui
//      valgono; le due cifre scelgono il filtro
//   2) niente da pagare: senza valute, e con la sola valuta a credito
//   3) l'elenco: il filtro e il periodo vanno al backend e ripartono dalla prima
//      pagina; «Mostra altre» li tiene
//   3-bis) al ritorno dal dettaglio l'elenco riprende da dov'era: filtro,
//      periodo e righe (`useMostraAltre`)
//   4) una risposta partita coi filtri di prima non torna a video
//   5) la riga: che cosa resta e la scadenza solo finche' c'e' da pagare; la
//      modalita' solo se la fattura la porta; l'importo nella sua valuta
//   6) il PDF e la mail: spenti col loro motivo; dopo la richiesta la riga si
//      aggiorna con cio' che il verbo rende, senza rileggere l'elenco
//   7) il dettaglio: rate, pagamenti, altri regolamenti; niente «Come pagare»
//   8) la fattura che non c'e': il messaggio del backend e il ritorno all'elenco
//   9) le chiavi che il backend manda e i valori dei vocabolari hanno un testo,
//      in italiano e in inglese
// ⚠️ Il montaggio dei test non carica i testi: a video c'e' la chiave.
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const api = vi.hoisted(() => ({
  getFattureTotali: vi.fn(), listFatture: vi.fn(), getFattura: vi.fn(), scaricaFatturaPdf: vi.fn(),
  chiediFatturaPerMail: vi.fn(),
}))
vi.mock('./api', () => api)
vi.mock('vue-router', () => ({
  useRoute: () => ({ params: { fatturaId: 9 }, meta: {} }), useRouter: () => ({}), onBeforeRouteLeave: vi.fn(),
}))
const download = vi.hoisted(() => vi.fn())
vi.mock('../../core/composables/useFileDownload', async () => {
  const { ref } = await import('vue')
  return { useFileDownload: () => ({ download, loading: ref(false) }) }
})
vi.mock('../../core/composables/useNotify', () => ({
  useNotify: () => ({ success: vi.fn(), error: vi.fn(), errorConAzioni: vi.fn(), systemError: vi.fn() }),
}))

const { monta } = await import('../../../test/montaggio')
const { default: FiltroPeriodo } = await import('../../core/components/FiltroPeriodo.vue')
const { default: FatturaAzioni } = await import('./components/FatturaAzioni.vue')
const { default: FattureTotali } = await import('./components/FattureTotali.vue')
const { default: FatturaView } = await import('./views/FatturaView.vue')
const { default: FattureView } = await import('./views/FattureView.vue')

const risposta = (data) => ({ data: { data } })
const riga = (id, extra = {}) => ({
  fattura_id: id, numero: `${id}/2026`, natura: 'FATTURA', natura_descrizione: 'Fattura', data: '2026-12-15',
  utility_descrizione: 'Commercio', fornitura_indirizzo: 'Via Roma 1', valuta_codice: 'EUR', valuta_simbolo: '€',
  totale: '1204.80', residuo: '1204.80', scaduto: '0.00', scadenza: '2027-01-14', stato_pagamento: 'DA_PAGARE',
  modalita_pagamento: 'Bonifico bancario', pdf_disponibile: true, pdf_motivo_key: null,
  mail_richiedibile: true, mail_motivo_key: null, mail_stato: 'NESSUNA', mail_data: null, ...extra,
})
const elenco = (righe, count = righe.length) => risposta({ count, results: righe })
const totali = (valute) => risposta({ alla_data: '2027-01-01', valute })
const EUR = { valuta_codice: 'EUR', valuta_simbolo: '€', da_pagare: '1518.00', scaduto: '227.00', a_credito: '0.00' }
const stubs = { global: { stubs: { RouterLink: { template: '<a><slot /></a>' }, TornaIndietro: true } } }
const senzaSpazi = (testo) => testo.replace(/\s+/g, ' ')
const K = 'portale.fatture'

describe('area clienti: le fatture', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    Object.values(api).forEach((f) => f.mockReset())
    download.mockReset()
    api.getFattureTotali.mockResolvedValue(totali([EUR]))
    api.listFatture.mockResolvedValue(elenco([]))
  })

  it('1) i totali: una coppia per valuta, e le cifre scelgono il filtro', async () => {
    const USD = { valuta_codice: 'USD', valuta_simbolo: '$', da_pagare: '70.00', scaduto: '0.00', a_credito: '0.00' }
    const w = monta(FattureTotali, { totali: { alla_data: '2027-01-01', valute: [EUR, USD] } })
    const cifre = w.findAll('button')
    // EUR: da pagare e scaduto; USD: il solo da pagare.
    expect(cifre).toHaveLength(3)
    expect(senzaSpazi(cifre[0].text())).toMatch(/1\.?518,00/)
    expect(senzaSpazi(cifre[1].text())).toContain('227,00')
    expect(senzaSpazi(cifre[2].text())).toContain('70,00')
    expect(w.text()).toContain(`${K}.totali.situazione`)
    await cifre[0].trigger('click')
    await cifre[1].trigger('click')
    expect(w.emitted('filtra')).toEqual([['DA_PAGARE'], ['SCADUTE']])
  })

  it('2) niente da pagare: senza valute, e con la sola valuta a credito', () => {
    const credito = { ...EUR, da_pagare: '0.00', scaduto: '0.00', a_credito: '45.75' }
    for (const valute of [[], [credito]]) {
      const w = monta(FattureTotali, { totali: { alla_data: '2027-01-01', valute } })
      expect(w.findAll('button')).toHaveLength(0)
      expect(w.text()).toContain(`${K}.totali.niente_titolo`)
      expect(w.text()).not.toContain('45,75')
    }
  })

  it('3) filtro e periodo vanno al backend e ripartono dalla prima pagina', async () => {
    api.listFatture
      .mockResolvedValueOnce(elenco([riga(1), riga(2)], 3))
      .mockResolvedValueOnce(elenco([riga(7)], 2))
      .mockResolvedValueOnce(elenco([riga(8)], 2))
      .mockResolvedValueOnce(elenco([riga(9)], 2))
    const w = monta(FattureView, {}, stubs)
    await flushPromises()
    expect(api.listFatture).toHaveBeenLastCalledWith({ filtro: 'TUTTE', data_da: null, data_a: null, limit: 10, offset: 0 })

    // La cifra «di cui scaduti» in testa sceglie il filtro.
    w.findComponent(FattureTotali).vm.$emit('filtra', 'SCADUTE')
    await flushPromises()
    expect(api.listFatture).toHaveBeenLastCalledWith(expect.objectContaining({ filtro: 'SCADUTE', offset: 0 }))
    expect(w.find('.negozio-scelte [aria-pressed="true"]').text()).toBe(`${K}.filtro.SCADUTE`)

    w.findComponent(FiltroPeriodo).props('periodo').setDa(new Date(2026, 11, 1))
    await flushPromises()
    expect(api.listFatture).toHaveBeenLastCalledWith(
      { filtro: 'SCADUTE', data_da: '2026-12-01', data_a: null, limit: 10, offset: 0 },
    )

    await w.findAll('button').find((b) => b.text().startsWith(`${K}.mostra_altre`)).trigger('click')
    await flushPromises()
    expect(api.listFatture).toHaveBeenLastCalledWith(
      { filtro: 'SCADUTE', data_da: '2026-12-01', data_a: null, limit: 10, offset: 1 },
    )
  })

  it('3-bis) al ritorno dal dettaglio: il filtro, il periodo e le righe di prima', async () => {
    history.replaceState({ mostraAltre: { fatture: {
      righe: 40, filtri: { filtro: 'SCADUTE', data_da: '2026-12-01', data_a: null },
    } } }, '')
    api.listFatture.mockResolvedValue(elenco([riga(1), riga(2)], 57))
    const w = monta(FattureView, {}, stubs)
    await flushPromises()
    history.replaceState(null, '')
    expect(api.listFatture).toHaveBeenCalledTimes(1)
    expect(api.listFatture).toHaveBeenLastCalledWith({ filtro: 'SCADUTE', data_da: '2026-12-01', data_a: null, limit: 40, offset: 0 })
    // I filtri rimessi si vedono: la scelta premuta e il periodo.
    expect(w.find('.negozio-scelte [aria-pressed="true"]').text()).toBe(`${K}.filtro.SCADUTE`)
    expect(w.findComponent(FiltroPeriodo).props('periodo').da.value).toEqual(new Date(2026, 11, 1))
  })

  it('4) una risposta partita coi filtri di prima non torna a video', async () => {
    let sblocca
    api.listFatture
      .mockReturnValueOnce(new Promise((ok) => { sblocca = ok }))
      .mockResolvedValueOnce(elenco([riga(5)]))
    const w = monta(FattureView, {}, stubs)
    await w.findAll('.negozio-scelte button')[1].trigger('click')
    await flushPromises()
    sblocca(elenco([riga(1)]))
    await flushPromises()
    expect(w.text()).toContain('5/2026')
    expect(w.text()).not.toContain('1/2026')
  })

  it('5) la riga dice che cosa resta solo finche\' c\'e\' da pagare', async () => {
    api.listFatture.mockResolvedValueOnce(elenco([
      riga(1),
      riga(2, { stato_pagamento: 'PAGATA', residuo: '0.00', modalita_pagamento: null }),
      riga(3, { stato_pagamento: 'SCADUTA', totale: '854.00', residuo: '227.00', valuta_codice: 'USD' }),
    ]))
    const w = monta(FattureView, {}, stubs)
    await flushPromises()
    const [aperta, pagata, scaduta] = w.findAll('.fattura-voce').map((v) => senzaSpazi(v.text()))
    expect(aperta).toContain('Fattura 1/2026')
    expect(aperta).toContain(`${K}.stato_pagamento.DA_PAGARE`)
    expect(aperta).toContain(`${K}.restano`)
    expect(aperta).toContain(`${K}.scadenza`)
    expect(aperta).toContain('Bonifico bancario')
    expect(aperta).toContain('Commercio, Via Roma 1')
    expect(aperta).toMatch(/1\.?204,80.€/)
    expect(pagata).toContain(`${K}.stato_pagamento.PAGATA`)
    expect(pagata).not.toContain(`${K}.restano`)
    expect(pagata).not.toContain('Bonifico')
    expect(scaduta).toContain(`${K}.stato_pagamento.SCADUTA`)
    // L'importo nella valuta della fattura, non in euro.
    expect(scaduta).toContain('USD')
    expect(scaduta).not.toContain('€')
  })

  it('6) PDF e mail: spenti col motivo; la richiesta aggiorna la riga', async () => {
    const spenta = riga(4, {
      pdf_disponibile: false, pdf_motivo_key: 'shop.documenti.pdf_reason.non_disponibile',
      mail_richiedibile: false, mail_motivo_key: 'portale.fatture.mail_reason.senza_pdf',
    })
    const w = monta(FatturaAzioni, { fattura: spenta })
    const [pdf, mail] = w.findAll('button')
    expect(pdf.attributes('disabled')).toBeDefined()
    expect(mail.attributes('disabled')).toBeDefined()
    expect(w.text()).toContain('shop.documenti.pdf_reason.non_disponibile')
    expect(w.text()).toContain(`${K}.mail_reason.senza_pdf`)

    api.listFatture.mockResolvedValueOnce(elenco([riga(1)]))
    api.chiediFatturaPerMail.mockResolvedValueOnce(risposta({
      fattura_id: 1, mail_richiedibile: false, mail_motivo_key: 'portale.fatture.mail_reason.gia_richiesta',
      mail_stato: 'IN_CORSO', mail_data: '2027-01-01T10:00:00+01:00',
    }))
    const pagina = monta(FattureView, {}, stubs)
    await flushPromises()
    const [scarica, chiedi] = pagina.findAll('.fattura-azioni button')
    await scarica.trigger('click')
    expect(download).toHaveBeenCalledTimes(1)
    await chiedi.trigger('click')
    await flushPromises()
    expect(api.chiediFatturaPerMail).toHaveBeenCalledWith(1)
    expect(pagina.findAll('.fattura-azioni button')[1].attributes('disabled')).toBeDefined()
    expect(pagina.text()).toContain(`${K}.mail_reason.gia_richiesta`)
    // La richiesta in corso la dice il motivo: lo stato non si ripete.
    expect(pagina.text()).not.toContain(`${K}.mail_stato.IN_CORSO`)
    // L'elenco non si rilegge, e l'indirizzo non compare.
    expect(api.listFatture).toHaveBeenCalledTimes(1)
    expect(pagina.text()).not.toContain('@')
  })

  it('7) il dettaglio: rate, pagamenti e altri regolamenti', async () => {
    api.getFattura.mockResolvedValueOnce(risposta(riga(9, {
      stato_pagamento: 'SCADUTA', totale: '854.00', residuo: '227.00', scaduto: '227.00',
      imponibile: '700.00', imposta: '154.00', totale_documento: '854.00',
      riepilogo_iva: [{ aliquota: '22.00', natura: null, imponibile: '700.00', imposta: '154.00' }],
      rate: [
        { numero_rata: 1, rate_totali: 2, data_scadenza: '2026-11-29', importo: '427.00', pagato: '427.00', residuo: '0.00', stato: 'PAGATA' },
        { numero_rata: 2, rate_totali: 2, data_scadenza: '2026-12-20', importo: '427.00', pagato: '200.00', residuo: '227.00', stato: 'SCADUTA' },
      ],
      pagamenti: [{ data: '2026-11-27', importo: '427.00', numero_rata: 1 }],
      altri_regolamenti: [{ data: '2026-12-18', importo: '200.00', numero_rata: 2, tipo: 'COMPENSAZIONE' }],
      mail_stato: 'INVIATA', mail_data: '2026-12-21T09:00:00+01:00',
    })))
    const w = monta(FatturaView, {}, stubs)
    await flushPromises()
    const testo = senzaSpazi(w.text())
    expect(api.getFattura).toHaveBeenCalledWith(9)
    expect(testo).toContain('Fattura 9/2026')
    expect(testo).toContain(`${K}.totali.da_pagare`)
    expect(testo).toContain(`${K}.di_cui_scaduti`)
    expect(testo.match(/portale\.fatture\.rata_di/g)).toHaveLength(2)
    // L'acconto si dice sulla rata ancora aperta, non su quella pagata.
    expect(testo.match(/portale\.fatture\.gia_pagati/g)).toHaveLength(1)
    expect(testo).toContain(`${K}.pagamenti`)
    expect(testo).toContain(`27 novembre 2026, ${K}.rata_n`)
    // Un tipo di regolamento senza testo si legge col suo codice.
    expect(testo).toContain(`18 dicembre 2026, COMPENSAZIONE, ${K}.rata_n`)
    expect(testo).toContain(`${K}.iva_aliquota`)
    expect(testo).toContain(`${K}.mail_stato.INVIATA`)
    // D-F1: nessun riquadro «Come pagare», nessun IBAN.
    expect(testo).not.toMatch(/come_pagare|iban/i)
  })

  it('7-bis) la nota a credito: sotto «A tuo credito» la cifra e\' senza il meno', async () => {
    api.getFattura.mockResolvedValueOnce(risposta(riga(9, {
      natura: 'NOTA_CREDITO', natura_descrizione: 'Nota di credito', stato_pagamento: 'A_CREDITO',
      totale: '-45.75', residuo: '-45.75', scaduto: '0.00', scadenza: null,
      imponibile: '-37.50', imposta: '-8.25', totale_documento: '-45.75',
      riepilogo_iva: [], rate: [], pagamenti: [], altri_regolamenti: [],
    })))
    const w = monta(FatturaView, {}, stubs)
    await flushPromises()
    const riquadro = senzaSpazi(w.find('.fattura-resta').text())
    expect(riquadro).toContain(`${K}.a_credito`)
    expect(riquadro).toContain('45,75')
    // Il residuo arriva negativo: col segno, «a tuo credito −45,75» direbbe un debito.
    expect(riquadro).not.toMatch(/[-−]/)
    // Il totale del documento resta col suo segno.
    expect(senzaSpazi(w.find('.negozio-voci').text())).toMatch(/[-−]\s?45,75/)
  })

  it('8) la fattura che non c\'e\': il messaggio del backend e il ritorno', async () => {
    api.getFattura.mockRejectedValueOnce({
      response: { status: 404, data: { error: { code: 'E_FATTURA_NON_TROVATA', message: 'Fattura non trovata.' } } },
    })
    const w = monta(FatturaView, {}, stubs)
    await flushPromises()
    expect(w.text()).toContain('Fattura non trovata.')
    expect(w.text()).toContain(`${K}.titolo`)
    expect(w.find('.fattura-azioni').exists()).toBe(false)
  })

  it('9) le chiavi del backend e i valori dei vocabolari hanno un testo', async () => {
    const { default: itJson } = await import('../../locales/it.json')
    const { default: enJson } = await import('../../locales/en.json')
    const { FILTRI, STATO_PAGAMENTO } = await import('./formato')
    const chiavi = [
      // Le manda il backend in `mail_motivo_key` e `pdf_motivo_key`.
      `${K}.mail_reason.senza_pdf`, `${K}.mail_reason.senza_contatto`, `${K}.mail_reason.gia_richiesta`,
      'shop.documenti.pdf_reason.non_disponibile',
      ...FILTRI.map((f) => `${K}.filtro.${f}`),
      ...Object.values(STATO_PAGAMENTO).map((v) => `${K}.stato_pagamento.${v}`),
      ...['NESSUNA', 'IN_CORSO', 'INVIATA', 'FALLITA'].map((v) => `${K}.mail_stato.${v}`),
      ...['FONDO', 'COMPENSAZIONE', 'ALTRO'].map((v) => `${K}.regolamento.${v}`),
      'nav_menu.portale.fatture',
    ]
    const testo = (lingua, chiave) => chiave.split('.').reduce((nodo, parte) => nodo?.[parte], lingua)
    for (const lingua of [itJson, enJson]) {
      for (const chiave of chiavi) expect(typeof testo(lingua, chiave), chiave).toBe('string')
    }
  })
})
