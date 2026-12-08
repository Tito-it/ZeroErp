// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Il consenso al riuso della credenziale di un'email: il gesto che crea
//        una veste per un'email (la creazione di un operatore, l'invito al
//        portale) e' a DUE TEMPI quando l'email porta gia' una credenziale. Il
//        DB rifiuta il primo tentativo (`E_CREDENZIALE_DA_CONFERMARE`,
//        `ui_action = confirm_and_retry`) e accetta il secondo che DICHIARA
//        l'id della credenziale vista (`riusa_auth_user_id`). In mezzo, la
//        credenziale si legge (username e vesti) e la si mostra a chi decide:
//        il dialog e' `RiusoCredenzialeDialog`.
// Note: ⭐ ESTRATTO IL 2026-12-07 (regola del 2, ok Tid; brief-db-accessi-
//       area-clienti §5.15.16 punto 11, Q-FE-C11-1): la macchina stava in
//       `OperatoreDrawer` (F-4, brief-db-credenziale-per-email §3), e l'invito
//       del portale (`PortaleAccessoPanel`) e' il secondo gesto che crea una
//       veste per un'email. Il doppio tempo e' di `useForzaturaConfermata`;
//       qui sta cio' che e' proprio del consenso: la LETTURA della credenziale
//       fra i due tempi, e la dichiarazione `{ riusa_auth_user_id }`.
//       ⛔ Il primo tentativo parte sempre senza `riusa_auth_user_id`:
//       dichiararlo d'ufficio sarebbe il riuso silenzioso che il DB ha chiuso
//       (`20260925-51`).
//       ⚠️ La credenziale si legge con l'endpoint del DOMINIO del gesto
//       (`leggiCredenziale`), col suo permesso: l'amministrazione per
//       l'operatore, il cliente o il fornitore per l'invito. Le vesti che il
//       dialog mostra sono quelle del perimetro di chi chiede: lo decide il DB
//       (row level security), non questo BB.
// ------------------------------------------------------------

import { computed, ref } from 'vue'
import { useI18n } from 'vue-i18n'

import { useApiHandler } from './useApiHandler'
import { useForzaturaConfermata } from './useForzaturaConfermata'
import { useNotify } from './useNotify'

// Scopo: il gesto col consenso al riuso.
// @param {object} opts
// @param {(email: string) => Promise} opts.leggiCredenziale - la chiamata API
//        che rende `{ credenziale: {auth_user_id, username, vesti} | null }`.
// @param {(esito) => (void|Promise)} [opts.dopoRiuscito] - cio' che il
//        chiamante fa quando il gesto passa, al primo tempo o dopo la conferma.
// @returns {{esegui, conferma, annulla, credenziale, richiestaConferma,
//            dialogVisibile, loading, campiErrati}}
//
// Uso:
//   const riuso = useRiusoCredenziale({ leggiCredenziale: getCredenzialePerEmail,
//                                       dopoRiuscito: (esito) => … })
//   await riuso.esegui(email, (dichiarazione) => crea({ ...payload, ...dichiarazione }),
//                      { successMessage: t('…') })
//   // nel template: <RiusoCredenzialeDialog :riuso="riuso" :spiegazione="…" />
export function useRiusoCredenziale({ leggiCredenziale, dopoRiuscito } = {}) {
  const { t } = useI18n()
  const notify = useNotify()
  const lettura = useApiHandler()
  const gesto = useForzaturaConfermata()
  const { richiestaConferma } = gesto

  // La credenziale letta per il dialog: {auth_user_id, username, vesti}.
  const credenziale = ref(null)
  // L'email del tentativo in corso: quella della chiamata che si ripetera',
  // non quella del form al momento del dialog (non reattiva: non si rende).
  let emailInDomanda = null

  const dialogVisibile = computed(() =>
    richiestaConferma.value !== null && credenziale.value !== null)
  const loading = computed(() => gesto.loading.value || lettura.loading.value)

  // Scopo: il primo tempo. `chiamata(dichiarazione)` e' la chiamata del gesto,
  //        che stende la dichiarazione nel payload.
  async function esegui(email, chiamata, opts = {}) {
    emailInDomanda = email
    credenziale.value = null
    return dopoTentativo(await gesto.esegui(chiamata, opts))
  }

  // Scopo: il secondo tempo: si ripete il gesto DICHIARANDO l'id della
  //        credenziale che il dialog ha mostrato.
  async function conferma() {
    if (credenziale.value === null) return null
    const domanda = richiestaConferma.value
    const esito = await gesto.conferma({ riusa_auth_user_id: credenziale.value.auth_user_id })
    return dopoTentativo(esito, domanda)
  }

  // Scopo: l'esito di un tentativo (primo o confermato). Riuscito -> il
  //        chiamante; domanda NUOVA del DB -> si rilegge la credenziale. Anche
  //        dopo la conferma: se la credenziale e' cambiata nel frattempo, il DB
  //        chiede di nuovo e il dialog si ripropone coi dati nuovi. Dopo un
  //        errore vero alla conferma la domanda resta quella di prima, e il
  //        dialog anche.
  async function dopoTentativo(esito, domandaPrecedente = null) {
    if (esito !== null) {
      credenziale.value = null
      await dopoRiuscito?.(esito)
      return esito
    }
    if (richiestaConferma.value !== null && richiestaConferma.value !== domandaPrecedente) {
      await leggi()
    }
    return null
  }

  // Scopo: la credenziale dell'email per il dialog: la STESSA lettura del
  //        rifiuto del DB (`fn_get_credenziale_per_email`), quindi dialog e
  //        rifiuto dicono la stessa cosa.
  async function leggi() {
    credenziale.value = null
    const dati = await lettura.execute(() => leggiCredenziale(emailInDomanda))
    credenziale.value = dati?.credenziale ?? null
    if (credenziale.value === null) {
      // Lettura fallita (toast gia' mostrato) o credenziale sparita nel
      // frattempo: non c'e' niente da confermare, la domanda si chiude.
      if (dati !== null) notify.warn(t('common.riuso_credenziale.sparita'))
      gesto.annulla()
    }
  }

  // Scopo: chi decide rinuncia: la domanda si chiude, il form resta com'e'
  //        (si puo' correggere l'email e riprovare).
  function annulla() {
    gesto.annulla()
    credenziale.value = null
  }

  return {
    esegui,
    conferma,
    annulla,
    credenziale,
    richiestaConferma,
    dialogVisibile,
    loading,
    campiErrati: gesto.campiErrati,
  }
}
