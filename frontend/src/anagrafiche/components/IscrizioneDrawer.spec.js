// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il dettaglio di una domanda d'iscrizione (R-B6-1 del
//        brief-db-accessi-area-clienti): i gesti solo su una domanda in
//        `RICHIESTA` e a chi puo' decidere, e il drawer li EMETTE soltanto;
//        i due motivi (codice tradotto, testo com'e'); le righe vuote non si
//        mostrano.
// Note: `AppDrawer` ridotto al contenuto, `DrawerActionsBar` a un finto che
//       espone le azioni; l'API del dettaglio e' finta.
//
// Indice test:
//   1) `RICHIESTA` e chi puo' decidere: «Approva» e «Rifiuta» emettono la domanda
//   2) niente gesti fuori da `RICHIESTA`, e niente gesti a chi non puo' decidere
//   3) il motivo dal codice tradotto, il testo dell'operatore com'e'; la
//      sezione societaria sparisce se non ha valori
//   4) i codici dichiarati (sesso, socio unico, liquidazione, canale FE) con la
//      loro parola (BB `vocabolariAnagrafici`), il capitale come importo
// ------------------------------------------------------------

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { createPinia, setActivePinia } from 'pinia'

const getIscrizione = vi.fn()
vi.mock('../api/anagrafiche', () => ({ getIscrizione: (...a) => getIscrizione(...a) }))

const { monta } = await import('../../../test/montaggio')
const { default: IscrizioneDrawer } = await import('./IscrizioneDrawer.vue')

const DrawerFinto = defineComponent({
  name: 'AppDrawer',
  setup: (_, { slots }) => () => h('div', slots.default?.()),
})
const BarraFinta = defineComponent({
  name: 'DrawerActionsBar',
  props: { actions: { type: Array, default: () => [] } },
  render: () => null,
})

const MESSAGGI = {
  anagrafiche: { iscrizioni: { motivo: { da_verificare: 'Il soggetto è da verificare' } } },
  common: { sesso_f: 'Femmina' },
  dati_societari: { su_piu_soci: 'Più soci', liq_si: 'In liquidazione', fe_sdi: 'Codice SDI' },
}

const DOMANDA = {
  id: 7, stato: 'RICHIESTA', stato_key: 'anagrafiche.iscrizioni.stato.richiesta',
  motivo: 'DA_VERIFICARE', motivo_key: 'anagrafiche.iscrizioni.motivo.da_verificare',
  motivo_rifiuto: null, ragione_sociale_completa: 'Rossi Mario',
  cognome: 'Rossi', nome: 'Mario', indirizzi: [],
}

async function montaDrawer(domanda, { puoDecidere = true } = {}) {
  getIscrizione.mockResolvedValue({ data: { data: domanda } })
  const w = monta(IscrizioneDrawer, { visible: true, iscrizioneId: domanda.id, puoDecidere }, {
    messages: MESSAGGI,
    global: { stubs: { AppDrawer: DrawerFinto, DrawerActionsBar: BarraFinta } },
  })
  await flushPromises()
  return w
}

const barra = w => w.findComponent({ name: 'DrawerActionsBar' })

describe('IscrizioneDrawer — il dettaglio della domanda', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
    getIscrizione.mockReset()
  })

  it('1) in RICHIESTA i due gesti emettono la domanda', async () => {
    const w = await montaDrawer(DOMANDA)
    expect(getIscrizione).toHaveBeenCalledWith(7)
    const azioni = barra(w).props('actions')
    expect(azioni.map(a => a.key)).toEqual(['approva', 'rifiuta'])
    azioni[0].command()
    azioni[1].command()
    expect(w.emitted('approva')[0][0].id).toBe(7)
    expect(w.emitted('rifiuta')[0][0].id).toBe(7)
  })

  it('2) niente gesti fuori da RICHIESTA o a chi non puo\' decidere', async () => {
    const chiusa = await montaDrawer({ ...DOMANDA, stato: 'CONFERMATA' })
    expect(barra(chiusa).exists()).toBe(false)
    const senzaLivello = await montaDrawer(DOMANDA, { puoDecidere: false })
    expect(barra(senzaLivello).exists()).toBe(false)
  })

  it('3) i due motivi e le sezioni senza valori', async () => {
    const w = await montaDrawer({ ...DOMANDA, stato: 'RIFIUTATA', motivo_rifiuto: 'Non è il titolare' })
    const testo = w.text()
    expect(testo).toContain('Il soggetto è da verificare')
    expect(testo).toContain('Non è il titolare')
    expect(testo).not.toContain('anagrafiche.iscrizioni.sezione_dati_societari')
    expect(testo).toContain('anagrafiche.iscrizioni.nessun_indirizzo')
  })

  it('4) i codici dichiarati si leggono con la loro parola', async () => {
    const w = await montaDrawer({
      ...DOMANDA, sesso: 'F', socio_unico: 'SM', liquidazione: 'LS', destinatario_fe: 'C',
      capitale_sociale: '10000.00',
    })
    const testo = w.text()
    for (const parola of ['Femmina', 'Più soci', 'In liquidazione', 'Codice SDI']) {
      expect(testo).toContain(parola)
    }
    expect(testo).toMatch(/10\.000,00\s€/)
    expect(testo).not.toMatch(/\b(SM|LS)\b/)
  })
})
