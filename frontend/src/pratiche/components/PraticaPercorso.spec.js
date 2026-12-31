// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Presidio del lavoro di una pratica: che cosa c'e' da fare adesso, e il
//        percorso completo detto a parole.
// ------------------------------------------------------------

/*
Indice test eseguiti:
1) il percorso dice ogni passo a parole, compresa la strada non presa
2) da fare adesso: il passo percorribile e ogni istanza aperta, anche su un ramo chiuso
3) sospesa o conclusa: una frase, nessun passo da lavorare; conclusa, niente e' «piu' avanti»
4) «Dettagli» solo dove c'e' un flusso che non si sta gia' lavorando; «Ripeti» lo decide il DB
5) la modalita' tecnica e' del super admin, si accende E si spegne, e l'etichetta lo dice
6) le modifiche non salvate di un passo si vedono da fuori, e uscire le chiede
*/

import { beforeEach, describe, expect, it, vi } from 'vitest'
import { defineComponent, h, ref } from 'vue'
import { mount } from '@vue/test-utils'

vi.mock('vue-i18n', async (vero) => ({ ...(await vero()), useI18n: () => ({ t: (k) => k }) }))
const auth = { isSuperAdmin: false }
vi.mock('../../stores/auth', () => ({ useAuthStore: () => auth }))
const chiedi = vi.fn()
const sporco = ref(false)
vi.mock('./PassoAdesso.vue', () => ({
  default: defineComponent({
    name: 'PassoAdesso',
    props: ['step'],
    setup(props, { expose }) {
      expose({ modificato: sporco, chiudiConConferma: chiedi })
      return () => h('article', props.step.template_flusso_codice)
    },
  }),
}))

const { default: PraticaPercorso } = await import('./PraticaPercorso.vue')
const { provideTechnicalMode } = await import('../../core/composables/useTechnicalMode')

const FATTO = {
  template_flusso_id: 1, sequenza: 10, template_flusso_codice: 'FATTO', template_flusso_descrizione: 'Richiesta',
  ramo: 'COMPLETATO', flusso_id: 31, stato_codice_interno: 'COMPLETATO', stato_descrizione: 'Completato',
  esito: 'POSITIVO', esito_descrizione: 'Positivo', risorsa_umana_display: 'Rossi', ripetibile_adesso: true,
}
const ORA = { template_flusso_id: 2, template_flusso_codice: 'ORA', ramo: 'PERCORRIBILE' }
const CHIUSO = { template_flusso_id: 3, template_flusso_codice: 'CHIUSO', ramo: 'RAMO_CHIUSO' }
const POI = { template_flusso_id: 4, template_flusso_codice: 'POI', ramo: 'FUTURO' }

function monta(percorso = [FATTO, ORA, CHIUSO, POI], stato = 'APERTA') {
  const w = mount(defineComponent({
    setup() {
      provideTechnicalMode(ref(false))
      return () => h(PraticaPercorso, { percorso, pratica: { id: 7, stato_codice_interno: stato } })
    },
  }), {
    global: {
      stubs: { Tag: true, Button: { props: ['label'], template: '<button>{{ label }}</button>' } },
      directives: { tooltip: {} },
    },
  })
  const pannello = w.findComponent(PraticaPercorso)
  return {
    w, pannello,
    righe: () => w.findAll('.percorso-passo').map((r) => r.text().replace(/\s+/g, ' ')),
    adesso: () => w.findAllComponents({ name: 'PassoAdesso' }).map((p) => p.text()),
  }
}

describe('PraticaPercorso', () => {
  beforeEach(() => { auth.isSuperAdmin = false; sporco.value = false; chiedi.mockReset() })

  it('1) dice ogni passo a parole', () => {
    const [fatto, ora, chiuso, poi] = monta().righe()
    expect(fatto).toContain('Richiesta Positivo · Rossi')
    expect(ora).toContain('pratiche.percorso_da_iniziare')
    expect(chiuso).toContain('pratiche.percorso_ramo_chiuso')
    expect(poi).toContain('pratiche.percorso_piu_avanti')
  })

  it('2) un\'istanza aperta e\' lavoro vivo, anche su un ramo chiuso', () => {
    expect(monta().adesso()).toEqual(['ORA'])
    const aperto = { ...CHIUSO, flusso_id: 33, stato_codice_interno: 'IN_CORSO', stato_descrizione: 'In corso' }
    const d = monta([FATTO, ORA, aperto])
    expect(d.adesso()).toEqual(['ORA', 'CHIUSO'])
    expect(d.righe()[2]).toContain('In corso')
  })

  it('3) sospesa o conclusa non hanno passi da lavorare', () => {
    const sospesa = monta(undefined, 'SOSPESA')
    expect(sospesa.adesso()).toEqual([])
    expect(sospesa.w.text()).toContain('pratiche.lavoro_sospesa')
    const conclusa = monta(undefined, 'ANNULLATA')
    expect(conclusa.adesso()).toEqual([])
    expect(conclusa.w.text()).toContain('pratiche.lavoro_conclusa')
    expect(conclusa.righe()[1]).toContain('pratiche.percorso_non_eseguito')
    expect(conclusa.righe()[3]).toContain('pratiche.percorso_non_eseguito')
  })

  it('4) dettagli e ripetizione', async () => {
    const d = monta([FATTO, { ...ORA, flusso_id: 32, stato_codice_interno: 'IN_CORSO' }, POI])
    const pulsanti = d.w.findAll('.percorso-passo button')
    expect(pulsanti.map((b) => b.text())).toEqual(['pratiche.percorso_ripeti', 'pratiche.percorso_dettagli'])
    await pulsanti[0].trigger('click')
    await pulsanti[1].trigger('click')
    expect(d.pannello.emitted('create-flusso')).toEqual([[1]])
    expect(d.pannello.emitted('open-flusso')).toEqual([[31]])
  })

  it('5) la modalita\' tecnica si accende e si spegne', async () => {
    expect(monta().w.find('[data-test="tecnico"]').exists()).toBe(false)
    auth.isSuperAdmin = true
    const d = monta()
    const tecnico = d.w.find('[data-test="tecnico"]')
    for (let giro = 0; giro < 2; giro += 1) {
      expect(tecnico.text()).toBe('pratiche.modalita_tecnica')
      expect(d.w.find('code').exists()).toBe(false)
      await tecnico.trigger('click')
      expect(tecnico.text()).toBe('pratiche.modalita_tecnica_esci')
      expect(d.w.find('code').text()).toBe('#10 · FATTO · COMPLETATO · COMPLETATO · POSITIVO')
      await tecnico.trigger('click')
    }
  })

  it('6) le modifiche non salvate si vedono da fuori', () => {
    const { vm } = monta().pannello
    const esci = vi.fn()
    vm.chiudiConConferma(esci)
    expect(esci).toHaveBeenCalledTimes(1)
    sporco.value = true
    expect(vm.modificato).toBe(true)
    vm.chiudiConConferma(esci)
    expect(chiedi).toHaveBeenCalledWith(esci)
    expect(esci).toHaveBeenCalledTimes(1)
  })
})
