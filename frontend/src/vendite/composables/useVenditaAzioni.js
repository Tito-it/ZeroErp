// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: due azioni dell'operatore fuori dagli stati del documento, uguali
//        nella lista e nel drawer (guida negozio-area-clienti):
//        - `useConfermaVendita`: la vendita a un cliente SOSPESO, sull'ordine o
//          sulla bolla senza ordine. Finche' manca, le bolle non si emettono;
//        - `useRipartiConfermaMail`: la conferma per mail di un ordine nato dal
//          negozio, rimasta fallita.
//        Ognuna rende `azione(documento)`, l'azione per `RowActionsMenu` e
//        `DrawerActionsBar`.
// Note: ⭐ Il motivo del pulsante spento viene dal registro del DB
//       (`useAzioneRiga`). Qui si decide solo se il gesto ha senso mostrarlo:
//       cliente sospeso e vendita da confermare; mail fallita.
//       ⭐ Far ripartire la mail e' un gesto del NEGOZIO, non dell'ordine: lo
//       vede chi scrive sull'area del negozio, come chiedono la rotta e il
//       verbo del DB. Il livello sull'ordine qui non conta.
//       ⚠️ `dopo` gira anche a gesto rifiutato: di solito un collega l'ha gia'
//       fatto, e la riga a video e' vecchia.
// ------------------------------------------------------------
import { useI18n } from 'vue-i18n'
import { useActionPermission } from '../../core/composables/useActionPermission'
import { useApiHandler } from '../../core/composables/useApiHandler'
import { useAzioneRiga } from '../../core/composables/useAzioneRiga'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { LIVELLO_ACCESSO, MANAGE_ICONS, READONLY_DOMAINS, STATO_INVIO_NEGOZIO } from '../../core/constants'
import { useAuthStore } from '../../stores/auth'
import { AZIONE_CONFERMA_VENDITA, AZIONE_RIGA_VENDITA } from '../constants'

// Scopo: la vendita e' confermata? La bolla lo dice da se' (anche per i suoi
//        ordini), l'ordine con la data del segno.
export const venditaConfermata = (documento) =>
  documento?.vendita_confermata ?? Boolean(documento?.vendita_confermata_at)

// Scopo: il cliente e' sospeso e nessuno ha ancora confermato la vendita.
export const venditaDaConfermare = (documento) =>
  Boolean(documento?.cliente_sospeso) && !venditaConfermata(documento)

// `codice`: AZIONE_RIGA_VENDITA.CONFERMA_ORDINE | CONFERMA_DDT.
// `messaggioKey`: la frase della conferma. `conferma(id)`: il verbo dello store.
export function useConfermaVendita({ codice, messaggioKey, conferma, dopo, readonly }) {
  const { t } = useI18n()
  const { execute, loading } = useApiHandler()
  const { confirmAction } = useConfirmAction()
  const { isAllowed } = useActionPermission(AZIONE_CONFERMA_VENDITA)
  const registro = useAzioneRiga(codice)

  function chiedi(documento) {
    confirmAction({
      header: t('vendite.vendita.conferma'),
      message: t(messaggioKey),
      onAccept: async () => {
        await execute(() => conferma(documento.id), { successMessage: t('vendite.vendita.confermata') })
        await dopo()
      },
    })
  }

  return {
    azione: (documento) => ({
      key: 'conferma-vendita',
      kind: 'state',
      label: t('vendite.vendita.conferma'),
      icon: MANAGE_ICONS.APPROVE,
      severity: 'warn',
      visible: isAllowed.value && !readonly() && venditaDaConfermare(documento),
      disabled: loading.value || registro.bloccata(documento),
      tooltip: registro.motivo(documento),
      command: () => chiedi(documento),
    }),
  }
}

export function useRipartiConfermaMail({ riparti, dopo }) {
  const { t } = useI18n()
  const auth = useAuthStore()
  const scriveIlNegozio = () => auth.getLivelloArea(READONLY_DOMAINS.NEGOZIO) === LIVELLO_ACCESSO.TUTTO
  const { execute, loading } = useApiHandler()
  const registro = useAzioneRiga(AZIONE_RIGA_VENDITA.RIPARTI_MAIL)

  return {
    azione: (ordine) => ({
      key: 'riparti-conferma-mail',
      kind: 'manage',
      label: t('vendite.vendita.riparti_mail'),
      icon: MANAGE_ICONS.RIPROVA,
      // Solo sulla mail fallita: sulle altre righe non e' un gesto da spiegare.
      visible: scriveIlNegozio() && ordine?.conferma_mail_stato === STATO_INVIO_NEGOZIO.FALLITA,
      disabled: loading.value || registro.bloccata(ordine),
      tooltip: registro.motivo(ordine),
      command: async () => {
        await execute(() => riparti(ordine.id), { successMessage: t('vendite.vendita.mail_ripartita') })
        await dopo()
      },
    }),
  }
}
