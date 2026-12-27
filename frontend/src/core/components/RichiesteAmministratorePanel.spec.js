// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: il pannello delle richieste in home: quali gesti offre a chi ha
//        chiesto e a chi risponde.
//
// Indice test:
//  1) l'operatore legge le sue: ritira o segna letta secondo la riga
//  2) il SUPER_ADMIN legge quelle di ogni azienda: in un'altra azienda puo'
//     solo passarci, nella sua prende e risponde
//  3) una sospesa non offre la risposta
//  4) senza richieste il pannello non c'e'; una lettura fallita lo tiene
//  5) chiuso il dialog della risposta l'elenco si rilegge, anche dopo un rifiuto
//  6) senza scadenza non si scrive «entro»
// ------------------------------------------------------------
import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, KeepAlive } from 'vue'
import { flushPromises } from '@vue/test-utils'
import { monta } from '../../../test/montaggio'
import RowActionsMenu from './RowActionsMenu.vue'
import RispostaAmministratoreDialog from './RispostaAmministratoreDialog.vue'

const api = vi.hoisted(() => ({
  listMieRichieste: vi.fn(),
  listRichiesteTutteLeAziende: vi.fn(),
  ritiraRichiesta: vi.fn(),
  segnaRispostaLetta: vi.fn(),
  chiudiRichiesta: vi.fn(),
}))
const auth = vi.hoisted(() => ({
  isSuperAdmin: false, isOperatoreInterno: true, emittenteAttivo: { emittente_fiscale_id: 1 },
}))
vi.mock('../api/richiesteAmministratore', () => api)
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))
vi.mock('../bersaglioGesto', () => ({ azioniDaBersagli: () => [] }))

const Panel = (await import('./RichiesteAmministratorePanel.vue')).default

const riga = (extra) => ({
  pratica_id: 7, pratica_codice: 'PRA-7', emittente_fiscale_id: 1, emittente_ragione_sociale: 'Alfa',
  target_tipo: 'PSP', target_etichetta_key: 'config.tipi_entita.psp', target_chiave: '12',
  stato_pratica: 'APERTA', stato_flusso: 'DA_ESEGUIRE', flusso_id: 70,
  in_carico_risorsa_umana_id: null, data_scadenza: '2099-01-01',
  aperta: true, ritirabile: true, risposta_da_leggere: false, ...extra,
})
const pagina = (...righe) => ({ data: { data: { count: righe.length, results: righe } } })

// La home vive sotto KeepAlive: senza, `onActivated` non scatta.
async function montaPannello() {
  const w = monta(defineComponent({ render: () => h(KeepAlive, null, { default: () => h(Panel) }) }))
  await flushPromises()
  return w
}
const gesti = (w) => w.findAllComponents(RowActionsMenu).map(m => m.props('actions').map(a => a.key))

beforeEach(() => {
  Object.values(api).forEach(f => f.mockReset())
  auth.isSuperAdmin = false
})

describe('RichiesteAmministratorePanel', () => {
  it('1) chi ha chiesto ritira, o segna letta la risposta', async () => {
    api.listMieRichieste.mockResolvedValue(pagina(
      riga(),
      riga({ pratica_id: 8, aperta: false, ritirabile: false, risposta_da_leggere: true,
        stato_pratica: 'CHIUSA', esito: 'ESEGUITA', risposta: 'Fatto.' }),
    ))
    api.segnaRispostaLetta.mockResolvedValue({ data: { data: {} } })
    const w = await montaPannello()
    expect(api.listRichiesteTutteLeAziende).not.toHaveBeenCalled()
    expect(gesti(w)).toEqual([['ritira'], ['letta']])
    expect(w.text()).toContain('Fatto.')
    w.findAllComponents(RowActionsMenu)[1].props('actions')[0].command()
    await flushPromises()
    expect(api.segnaRispostaLetta).toHaveBeenCalledWith(8)
    expect(api.listMieRichieste).toHaveBeenCalledTimes(2)
  })

  it('2) il SUPER_ADMIN lavora solo dentro l’azienda della richiesta', async () => {
    auth.isSuperAdmin = true
    api.listRichiesteTutteLeAziende.mockResolvedValue(pagina(
      riga({ pratica_id: 8, emittente_fiscale_id: 2 }),
      riga(),
      riga({ pratica_id: 9, in_carico_risorsa_umana_id: 3 }),
    ))
    const w = await montaPannello()
    expect(gesti(w)).toEqual([['passa'], ['prendi', 'rispondi'], ['rispondi']])
  })

  it('3) una sospesa non si chiude', async () => {
    auth.isSuperAdmin = true
    api.listRichiesteTutteLeAziende.mockResolvedValue(
      pagina(riga({ aperta: false, ritirabile: false, stato_pratica: 'SOSPESA' })))
    const w = await montaPannello()
    expect(gesti(w)).toEqual([[]])
    expect(w.text()).toContain('core.richiesta_amministratore.sospesa')
  })

  it('4) vuoto: niente pannello; lettura fallita: resta e lo dice', async () => {
    api.listMieRichieste.mockResolvedValue(pagina())
    expect((await montaPannello()).find('section').exists()).toBe(false)
    api.listMieRichieste.mockRejectedValue(new Error('rete'))
    expect((await montaPannello()).text()).toContain('core.richiesta_amministratore.errore_lettura')
  })

  it('5) chiuso il dialog l’elenco si rilegge, anche se la risposta e’ stata rifiutata', async () => {
    auth.isSuperAdmin = true
    api.listRichiesteTutteLeAziende.mockResolvedValue(pagina(riga()))
    const w = await montaPannello()
    const voce = w.findComponent(RowActionsMenu).props('actions').find(a => a.key === 'rispondi')
    voce.command()
    await flushPromises()
    expect(api.listRichiesteTutteLeAziende).toHaveBeenCalledTimes(1)
    // Il backend ha rifiutato, e l'amministratore esce dal dialog.
    w.findComponent(RispostaAmministratoreDialog).vm.$emit('update:visible', false)
    await flushPromises()
    expect(api.listRichiesteTutteLeAziende).toHaveBeenCalledTimes(2)
  })

  it('6) senza scadenza non scrive «entro»', async () => {
    api.listMieRichieste.mockResolvedValue(pagina(riga({ data_scadenza: null })))
    expect((await montaPannello()).text()).not.toContain('core.richiesta_amministratore.entro')
    api.listMieRichieste.mockResolvedValue(pagina(riga()))
    expect((await montaPannello()).text()).toContain('core.richiesta_amministratore.entro')
  })
})
