// @vitest-environment jsdom
// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: l'uscita di `AppDialog` passa da `confermaUscita` (2026-10-03, D-14 di
//        work-done/analisi-fe-chrome-drawer.md).
//
// ⚠️ Il `<Dialog>` di PrimeVue qui e' un FINTO che rende slot e footer ed
//    emette `update:visible` a comando: si prova il guscio, non PrimeVue.
//
// Indice test:
//   1) senza `confermaUscita` l'Annulla esce subito (com'era)
//   2) ⭐ l'Annulla passa da `confermaUscita`: senza conferma non si esce
//   3) ⭐ la X (update:visible false) passa dalla STESSA conferma
//   4) ⭐ l'ESC passa dalla stessa conferma
//   5) lo slot `#footer` riceve `chiudi`, che passa dalla conferma
//   6) ⭐ all'apertura il fuoco entra nel dialog (senza, ESC non si sente)
//   7) un fuoco gia' dentro il dialog (un `autofocus`) resta dov'e'
//   8) ⭐ la X dice il suo tasto, esce dalla stessa conferma; il titolo e'
//      quello di `aria-labelledby`
//   9) dove ESC e' spento la X non c'e'; mentre `loading` la X e' spenta
//  10) ⭐ vista disattivata (KeepAlive): il velo si nasconde, il dialog resta aperto
//  11) ⭐ con un drawer aperto sopra, il velo lascia scoperte topbar e schede
//  12) ⭐ il drawer sotto si chiude (navigazione), l'offerta si riapre: e' sopra
// ------------------------------------------------------------

import { describe, it, expect, beforeEach } from 'vitest'
import { KeepAlive, defineComponent, effectScope, h, nextTick, ref } from 'vue'
import { setActivePinia, createPinia } from 'pinia'

import AppDialog from './AppDialog.vue'
import { useDrawerInCima } from '../composables/useDrawerInCima'
import { monta } from '../../../test/montaggio'

const DialogFinto = defineComponent({
  name: 'DialogFinto',
  props: ['visible', 'header', 'pt', 'closable'],
  emits: ['update:visible', 'show'],
  setup(props, { slots, expose }) {
    // Come PrimeVue: la radice e' esposta come `container`.
    const container = ref(null)
    expose({ container })
    // Come PrimeVue: il dialog sta dentro il velo, che riceve `pt.mask`.
    return () =>
      h('div', { class: 'velo-finto', ...props.pt?.mask }, [
        h('div', { ref: container, class: 'dialog-finto', ...props.pt?.root }, [
          h('header', [slots.header?.({ class: 'p-dialog-title' }), props.closable ? slots.closebutton?.() : null]),
          h('main', slots.default?.()),
          h('footer', slots.footer?.()),
        ]),
      ])
  },
})

function montaDialog(props = {}, opts = {}) {
  return monta(
    AppDialog,
    { visible: true, header: 'Prova', ...props },
    {
      slots: { default: '<p class="contenuto">campi</p>', ...opts.slots },
      global: { stubs: { Dialog: DialogFinto } },
      attachTo: opts.attachTo,
    },
  )
}

function pulsante(w, testo) {
  return w.find('footer').findAll('button').find((b) => b.text() === testo)
}

describe('AppDialog — uscita', () => {
  beforeEach(() => {
    setActivePinia(createPinia())
  })

  it('1) senza confermaUscita l`Annulla esce subito', async () => {
    const w = montaDialog()
    await pulsante(w, 'common.cancel').trigger('click')
    expect(w.emitted('cancel')).toHaveLength(1)
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('2) l`Annulla passa da confermaUscita: senza conferma non si esce', async () => {
    // 🔴 D-14: i dialog con campi si chiudevano in silenzio, buttando cio' che
    //    si era scritto (il dialog dei componenti BoM, rilievo di Tid).
    let procedi = null
    const w = montaDialog({ confermaUscita: (chiudi) => { procedi = chiudi } })
    await pulsante(w, 'common.cancel').trigger('click')
    expect(w.emitted('update:visible')).toBeUndefined()
    procedi()
    expect(w.emitted('update:visible')).toEqual([[false]])
  })

  it('3) la X passa dalla stessa conferma', () => {
    let chiamate = 0
    const w = montaDialog({ confermaUscita: () => { chiamate++ } })
    w.findComponent(DialogFinto).vm.$emit('update:visible', false)
    expect(chiamate).toBe(1)
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('4) l`ESC passa dalla stessa conferma', async () => {
    let chiamate = 0
    const w = montaDialog({ confermaUscita: () => { chiamate++ } })
    await w.find('.dialog-finto').trigger('keydown', { code: 'Escape' })
    expect(chiamate).toBe(1)
    expect(w.emitted('update:visible')).toBeUndefined()
  })

  it('5) lo slot #footer riceve chiudi, che passa dalla conferma', async () => {
    let chiamate = 0
    const w = montaDialog(
      { confermaUscita: () => { chiamate++ } },
      { slots: { footer: '<template #footer="{ chiudi }"><button class="mio" @click="chiudi">Esci</button></template>' } },
    )
    await w.find('button.mio').trigger('click')
    expect(chiamate).toBe(1)
  })

  it('6) all`apertura il fuoco entra nel dialog', () => {
    // 🔴 Rilievo di Tid (2026-10-11): senza un campo `autofocus` il fuoco
    //    restava fuori, l'ESC arrivava a `document` e non chiudeva niente.
    const fuori = document.createElement('button')
    document.body.appendChild(fuori)
    fuori.focus()
    const w = montaDialog({}, { attachTo: document.body })
    w.findComponent(DialogFinto).vm.$emit('show')
    expect(document.activeElement).toBe(w.find('.dialog-finto').element)
    fuori.remove()
  })

  it('7) un fuoco gia` dentro il dialog resta dov`e`', () => {
    const w = montaDialog(
      {},
      { attachTo: document.body, slots: { default: '<input class="campo" />' } },
    )
    const campo = w.find('input.campo').element
    campo.focus()
    w.findComponent(DialogFinto).vm.$emit('show')
    expect(document.activeElement).toBe(campo)
  })

  // ⭐ 2026-12-08 (Tid): la X col tooltip «Chiudi (Esc)» al posto
  // dell'etichetta «Esc». La X e' nostra ed esce da `onCancel`: `cancel` e
  // conferma, come Annulla ed ESC.
  it('8) la X dice il suo tasto ed esce dalla stessa conferma; il titolo e` quello di aria-labelledby', async () => {
    let procedi = null
    const w = montaDialog({ confermaUscita: (chiudi) => { procedi = chiudi } })
    expect(w.find('header kbd').exists()).toBe(false)
    const x = w.find('header button')
    // La forma «azione (tasto)» passa dalla chiave, non e' scritta qui.
    expect(x.attributes('aria-label')).toContain('common.con_scorciatoia')
    await x.trigger('click')
    expect(w.emitted('update:visible')).toBeUndefined()
    procedi()
    expect(w.emitted('cancel')).toHaveLength(1)
    expect(w.emitted('update:visible')).toEqual([[false]])
    const titolo = w.find('header .p-dialog-title')
    expect(titolo.text()).toBe('Prova')
    expect(w.find('.dialog-finto').attributes('aria-labelledby')).toBe(titolo.attributes('id'))
  })

  it('9) dove ESC e` spento la X non c`e`; mentre loading la X e` spenta', () => {
    const senzaEsc = montaDialog({ closeOnEscape: false })
    expect(senzaEsc.findComponent({ name: 'DialogFinto' }).props('closable')).toBe(false)
    const inVolo = montaDialog({ loading: true })
    expect(inVolo.find('header button').attributes('disabled')).toBeDefined()
  })

  // ⭐ 2026-12-08 (collaudo del giro 4 di brief-fe-content-tab-piu-schede-
  // stessa-pagina, Tid): la dialog dei passaggi resta sotto il drawer
  // dell'offerta, e fa parte della scheda come i drawer.
  it('10) vista disattivata: il velo si nasconde, il dialog resta aperto', async () => {
    const Pagina = defineComponent({
      name: 'PaginaConDialog',
      setup: () => () => h(AppDialog, { visible: true, header: 'Passaggi' }, { default: () => h('p', 'tappe') }),
    })
    const AltraPagina = defineComponent({ name: 'AltraPagina', setup: () => () => h('p', 'altra') })
    const quale = ref('a')
    const w = monta(
      defineComponent({ setup: () => () => h(KeepAlive, null, [quale.value === 'a' ? h(Pagina, { key: 'a' }) : h(AltraPagina, { key: 'b' })]) }),
      {},
      { global: { stubs: { Dialog: DialogFinto } } },
    )
    const velo = w.findComponent(DialogFinto).element
    expect(velo.style.display).toBe('')
    quale.value = 'b'
    await nextTick()
    expect(velo.style.display).toBe('none')
    quale.value = 'a'
    await nextTick()
    expect(velo.style.display).toBe('')
    expect(w.findComponent(AppDialog).emitted('update:visible')).toBeUndefined()
  })

  it('11) con un drawer aperto sopra, il velo lascia scoperte topbar e schede', async () => {
    const w = montaDialog()
    const velo = () => w.find('.velo-finto').element
    expect(velo().style.clipPath).toBe('')
    // L'offerta si apre dalla dialog: la pila dei drawer cresce.
    const offerta = ref(false)
    const scope = effectScope()
    scope.run(() => useDrawerInCima(() => offerta.value))
    offerta.value = true
    await nextTick()
    expect(velo().style.clipPath).toBe('inset(var(--app-drawer-inizio, 0px) 0 0 0)')
    offerta.value = false
    await nextTick()
    expect(velo().style.clipPath).toBe('')
    scope.stop()
  })

  // Il dialog si apre dall'ordine; una navigazione verso un'altra pagina chiude
  // l'ordine e lascia il dialog; da li' si riapre l'offerta. Il numero dei
  // drawer torna quello dell'apertura, ma l'offerta sta SOPRA.
  it('12) il drawer sotto si chiude, quello riaperto dal dialog e\' sopra', async () => {
    const ordine = ref(true)
    const offerta = ref(false)
    const scope = effectScope()
    scope.run(() => useDrawerInCima(() => ordine.value))
    const w = montaDialog()
    const velo = () => w.find('.velo-finto').element
    scope.run(() => useDrawerInCima(() => offerta.value))
    ordine.value = false
    await nextTick()
    expect(velo().style.clipPath).toBe('')
    offerta.value = true
    await nextTick()
    expect(velo().style.clipPath).toBe('inset(var(--app-drawer-inizio, 0px) 0 0 0)')
    scope.stop()
  })
})
