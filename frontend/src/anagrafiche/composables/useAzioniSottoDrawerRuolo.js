// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: Le voci di kebab che aprono i SOTTO-DRAWER di un soggetto o di un
//        ruolo — «Soggetto», «Contatti», «Indirizzi», «Conti bancari» — con
//        etichetta, icona e il conto spento quando l'oggetto `conto_bancario`
//        e' BLOCCATO per l'operatore (eviterebbe un 403), in un posto solo.
//        Ogni voce emette l'evento col nome del suo `tipo` (`soggetto`,
//        `contatti`, `indirizzi`, `conti-bancari`): sono i tipi di
//        `SottoDrawerRuolo.apri(tipo, riga)`.
// Note: ⭐ Regola del 2 (D-BE-T13-2, ok Tid 2026-11-30): erano scritte uguali
//       nelle liste di clienti, fornitori, specializzazioni (vettori, PSP) e
//       soggetti. La lista dei soggetti non ha «Soggetto» (la riga lo e' gia'):
//       `{ conSoggetto: false }`.
//
// Uso:
//   const { azioniSottoDrawer } = useAzioniSottoDrawerRuolo(emit)
//   function buildRowActions(riga) { return [ ...altre, ...azioniSottoDrawer(riga) ] }
// ------------------------------------------------------------

import { useI18n } from 'vue-i18n'
import { MANAGE_ICONS } from '../../core/constants'
import { useAuthStore } from '../../stores/auth'

// Scopo: le voci dei sotto-drawer per `RowActionsMenu`, legate a `emit`.
// @param {Function} emit - l'emit della lista (eventi `soggetto`, `contatti`,
//        `indirizzi`, `conti-bancari`).
// @param {object} [opts]
// @param {boolean} [opts.conSoggetto=true] - la voce «Soggetto».
export function useAzioniSottoDrawerRuolo(emit, { conSoggetto = true } = {}) {
  const { t } = useI18n()
  const auth = useAuthStore()

  function azioniSottoDrawer(riga) {
    const voci = [
      {
        key: 'contatti',
        label: t('anagrafiche.contatto.gestisci_contatti'),
        icon: MANAGE_ICONS.CONTATTI,
        command: () => emit('contatti', riga),
      },
      {
        key: 'indirizzi',
        label: t('anagrafiche.indirizzo_soggetto.gestisci_indirizzi'),
        icon: MANAGE_ICONS.INDIRIZZI,
        command: () => emit('indirizzi', riga),
      },
      {
        key: 'conti-bancari',
        label: t('anagrafiche.conti_bancari.gestisci_conti'),
        icon: MANAGE_ICONS.CONTI_BANCARI,
        disabled: auth.isObjectBlocked('anagrafiche', 'conto_bancario'),
        command: () => emit('conti-bancari', riga),
      },
    ]
    if (!conSoggetto) return voci
    return [
      {
        key: 'soggetto',
        label: t('anagrafiche.soggetti.soggetto'),
        icon: MANAGE_ICONS.SOGGETTO,
        command: () => emit('soggetto', riga),
      },
      ...voci,
    ]
  }

  return { azioniSottoDrawer }
}
