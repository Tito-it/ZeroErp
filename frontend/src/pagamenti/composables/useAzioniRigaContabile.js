// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// ------------------------------------------------------------
// Scopo: LE AZIONI DI RIGA DI UNA RIGA CONTABILE — «quale voce, spenta con
//        quale motivo» — in UNA sede per le due superfici che le rendono: il
//        drawer della distinta e la coda del riconciliatore (estratto il
//        2026-09-19 alla seconda occorrenza, ok Tid — brief validata-e-tardiva
//        FE-4).
//
// ⭐ LE VOCI VENGONO DALLA MATRICE, per lo stato in cui la riga si trova
//    (`transizioniRiga()[stato]`, letta dal database), e si INCROCIANO col
//    catalogo, che dice come si chiama a video e se e' terminale. ⛔ Nessun
//    elenco di stati scritto qui: una copia nel frontend nasconderebbe lo
//    stato che nasce domani senza dirlo — e prima del 14/09 il drawer offriva
//    SCARTATA su una ABBINATA, che il database rifiutava.
//
// ⭐ L'UNICA transizione esclusa dai «porta a» e' quella col VERBO PROPRIO:
//    ad ABBINATA non ci si porta cambiando stato, ci si arriva scegliendo la
//    fattura — ed e' lei a decidere se «Abbina» si accende: si abbina da dove
//    la matrice ammette ABBINATA, e si RI-abbina da ABBINATA (il dialogo si
//    apre gia' sulla destinazione, D20-e).
//
// ⭐ SOTTO UNA DISTINTA REGISTRATA LE RIGHE NON SI MODIFICANO, SI RIPENSANO
//    (giro 2b della revisione pagamenti): abbina, sospendi, scarta e riprendi
//    restano a video SPENTI col motivo del registro, e compaiono «Ripensa» e
//    «Chiudi lo scarto». ⛔ La tardiva («Abbina e registra») e' uscita: la sospesa,
//    registrando, e' gia' incasso da attribuire. Il fatto «registrata» lo
//    dice chi chiama (`testataDi(riga)` → `registrata`), letto dal backend
//    (`stato_is_registrata` sul dettaglio, `contabile_registrata` sulla coda).
//
// ⭐ OGNI gesto si accende e si spegne dal REGISTRO delle azioni di riga
//    (`useAzioneRiga`, `config.azioni_riga` →
//    `pagamenti.vw_vendite_contabili_righe_azioni`): la stessa check con cui
//    il verbo rifiuta. Dal giro 3 vale anche per «Modifica», «Abbina» e le
//    transizioni. ⛔ Nessuna regola ricopiata qui: riga registrata, distinta
//    registrata, annullata o validata le distingue il database, e il motivo
//    arriva con la sua frase. Finche' il registro non e' letto la voce resta
//    spenta (fail-closed).
//
// ⭐ «Permesso ⇒ nascondi, stato ⇒ disabilita col motivo»: in sola lettura
//    NIENTE (e' un permesso); «Ripensa» e «Chiudi lo scarto» chiedono
//    l'azione `registra_distinta`, e senza non si propongono. Il resto spegne
//    la voce e DICE perche': l'unico motivo composto qui e' quello della
//    MATRICE («da questo stato non si abbina»). Il cestino lo spegne il
//    DATABASE (`elimina_blocco_*`, la stessa check che il guard chiama per
//    rifiutare) — qui si legge, con `bloccoMotivo`.
//
// ⚠️ E' una FABBRICA: ogni chiamante ne ha una sua, col suo `t`. Un oggetto
//    condiviso legherebbe la coda al `t` del drawer montato per primo.
import { useI18n } from 'vue-i18n'

import { useApiHandler } from '../../core/composables/useApiHandler'
import { useConfirmAction } from '../../core/composables/useConfirmAction'
import { useAzioneRiga } from '../../core/composables/useAzioneRiga'
import { bloccoAttivo, motivoBloccoRiga } from '../../core/utils/bloccoMotivo'
import { MANAGE_ICONS } from '../../core/constants'
import { formatCurrency } from '../../core/utils/format'
import { cambiaStatoRiga, eliminaRiga } from '../api/pagamenti'
import {
  AZIONE_REGISTRA_DISTINTA,
  AZIONE_RIGA_ABBINA,
  AZIONE_RIGA_CAMBIA_STATO,
  AZIONE_RIGA_CHIUDI_SCARTO,
  AZIONE_RIGA_MODIFICA,
  AZIONE_RIGA_RIPENSA,
} from '../vocabolari'

// Lo stato col VERBO PROPRIO: ci si arriva con «Abbina», non con «Porta a».
export const STATO_RIGA_CON_VERBO_PROPRIO = 'ABBINATA'

// ⭐ Le icone delle transizioni. ⚠️ E' una mappa COSMETICA: se il catalogo
//    cresce, uno stato sconosciuto prende l'icona generica e funziona lo
//    stesso — mentre un elenco cablato semplicemente non lo mostrerebbe.
// ⛔ SCARTATA NON E' IL CESTINO (D17-e, 14/09): «scarta» vuol dire «denaro
//    arrivato, non nostro» e conta nella quadratura; «elimina» toglie una riga
//    digitata male. Il cestino e' di «Elimina», e basta.
export const ICONA_TRANSIZIONE_RIGA = Object.freeze({
  DA_ABBINARE: MANAGE_ICONS.ABBINA,
  SOSPESA: MANAGE_ICONS.SOSPENDI,
  SCARTATA: MANAGE_ICONS.DISATTIVA,
})

// ⭐ I VERBI delle transizioni, al posto di «Porta a <stato>» (FE-4): «Sospendi»,
//    «Scarta», «Riporta da abbinare» — e «Riprendi» quando una SCARTATA torna
//    SOSPESA (D20-c: si riprende in mano, non si «sospende»). La chiave e' la
//    COPPIA quando il verbo dipende da dove si parte, lo stato di ARRIVO
//    altrimenti; uno stato senza verbo ripiega su «Porta a …». Mappa
//    cosmetica come le icone: la matrice decide se la voce c'e'.
// 🔴 Le chiavi qui NON le vede `check_i18n_keys` (sono valori di una mappa,
//    non `t('…')`): il presidio e' `useAzioniRigaContabile.spec.js`, che le
//    risolve contro i locales veri.
export const VERBO_TRANSIZIONE_RIGA = Object.freeze({
  'SCARTATA>SOSPESA': 'pagamenti.righe.verbo_riprendi',
  SOSPESA: 'pagamenti.righe.verbo_sospendi',
  SCARTATA: 'pagamenti.righe.verbo_scarta',
  DA_ABBINARE: 'pagamenti.righe.verbo_riporta_da_abbinare',
})

// Scopo: i due gesti di una riga sotto una distinta REGISTRATA — «Ripensa» e
//        «Chiudi lo scarto» — in una sede per il drawer della distinta (via
//        `useAzioniRigaContabile`) e per l'elenco degli incassi da risolvere
//        (estratta il 2026-12-15 alla seconda occorrenza, ok Tid).
// ⭐ Il REGISTRO delle azioni di riga dice se si accendono e perche' no
//    (fail-closed finche' non e' letto); il cancello e' l'azione della
//    registrazione (permesso ⇒ nascondi). ⚠️ Che la distinta sia registrata e
//    che la superficie non sia in sola lettura lo garantisce chi chiama.
// @param {object} deps
//   - onRipensa / onChiudiScarto: (riga) => apre il dialogo; senza, la voce
//                                 non c'e'
// @returns {{ azioniRigaRegistrata }}
export function useAzioniRigaRegistrata({ onRipensa = null, onChiudiScarto = null }) {
  const { t } = useI18n()
  const ripensa = useAzioneRiga(AZIONE_RIGA_RIPENSA)
  const chiudiScarto = useAzioneRiga(AZIONE_RIGA_CHIUDI_SCARTO)

  function azioniRigaRegistrata(riga) {
    const azioni = []
    if (onRipensa) {
      const motivo = ripensa.motivo(riga)
      azioni.push({
        key: 'ripensa',
        label: t('pagamenti.ripensa.azione'),
        icon: MANAGE_ICONS.CORREZIONE,
        severity: 'warn',
        action: AZIONE_REGISTRA_DISTINTA,
        disabled: motivo !== undefined,
        tooltip: motivo,
        command: () => onRipensa(riga),
      })
    }
    if (onChiudiScarto) {
      const motivo = chiudiScarto.motivo(riga)
      azioni.push({
        key: 'chiudi-scarto',
        label: t('pagamenti.chiudi_scarto.azione'),
        icon: MANAGE_ICONS.CONFIRM,
        action: AZIONE_REGISTRA_DISTINTA,
        disabled: motivo !== undefined,
        tooltip: motivo,
        command: () => onChiudiScarto(riga),
      })
    }
    return azioni
  }

  return { azioniRigaRegistrata }
}

// Scopo: la fabbrica delle azioni di riga.
// @param {object} deps
//   - statiRiga:        () => catalogo degli stati di riga (con `is_final`)
//   - transizioniRiga:  () => `{ stato_da: [stato_a…] }` dalla matrice
//   - testataDi:        (riga) => `{ registrata }` — se la distinta della
//                       riga e' registrata, letto dal backend: decide se
//                       «Ripensa» e «Chiudi lo scarto» ci sono, non se si
//                       accendono
//   - readonly:         () => bool — il readonly da PERMESSI
//   - onAbbina:         (riga) => apre il dialogo di abbinamento
//   - onModifica:       (riga) => apre il form dei fatti; senza, la voce non
//                       c'e' (dalla coda la riga si lavora, non si corregge)
//   - onRipensa:        (riga) => apre il dialogo del ripensamento; senza, la
//                       voce non c'e' (la coda non mostra righe registrate)
//   - onChiudiScarto:   (riga) => apre il dialogo della chiusura dello
//                       scarto; senza, la voce non c'e'
//   - ricarica:         () => ricarica la superficie dopo un gesto riuscito
//   - conElimina:       bool — «Elimina» c'e' solo dove il contenuto si lavora
//                       (il drawer); dalla coda non si elimina niente
// @returns {{ buildRowActions, catalogoRiga }}
export function useAzioniRigaContabile({
  statiRiga,
  transizioniRiga,
  testataDi,
  readonly,
  onAbbina,
  onModifica = null,
  onRipensa = null,
  onChiudiScarto = null,
  ricarica,
  conElimina = false,
}) {
  const { t, te } = useI18n()
  const { execute } = useApiHandler()
  const { confirmAction } = useConfirmAction()
  const { azioniRigaRegistrata } = useAzioniRigaRegistrata({ onRipensa, onChiudiScarto })
  const abbinaRegistro = useAzioneRiga(AZIONE_RIGA_ABBINA)
  const cambiaStatoRegistro = useAzioneRiga(AZIONE_RIGA_CAMBIA_STATO)
  const modificaRegistro = useAzioneRiga(AZIONE_RIGA_MODIFICA)

  // Scopo: la riga di catalogo di uno stato. ⚠️ `is_final` viene da li' e NON
  //        si deduce dal nome: `POSTATA` non e' l'unico stato terminale
  //        possibile, e un confronto col nome lascerebbe lavorabile una riga
  //        terminale — cioe' offrirebbe gesti che finiscono in errore.
  function catalogoRiga(codice) {
    return statiRiga().find((s) => s.codice_interno === codice) || null
  }

  // Scopo: il verbo di una transizione, dalla mappa o dal ripiego «Porta a».
  function etichettaTransizione(da, a, descrizione) {
    const chiave = VERBO_TRANSIZIONE_RIGA[`${da}>${a}`] || VERBO_TRANSIZIONE_RIGA[a]
    if (chiave && te(chiave)) return t(chiave)
    return t('pagamenti.righe.porta_a', { stato: descrizione })
  }

  // Scopo: conferma e chiede il cambio di stato; a esito buono ricarica.
  function onCambiaStato(riga, codice, descrizione, terminale) {
    confirmAction({
      header: t('confirm.cambio_stato_title'),
      // ⚠️ La conferma NOMINA lo stato: «vuoi cambiare stato?» non basta a
      //    decidere, adesso che le transizioni possibili sono piu' di due.
      message: t('pagamenti.righe.conferma_stato_a', { stato: descrizione || codice }),
      // ⭐ Rosso = si va in uno stato TERMINALE, e lo dice il catalogo — non il
      //    nome: SCARTATA NON e' terminale (`is_final = false`), ed e' un gesto
      //    reversibile che non merita un allarme.
      danger: terminale === true,
      onAccept: async () => {
        const esito = await execute(
          () => cambiaStatoRiga(riga.id, codice),
          { successMessage: t('pagamenti.righe.stato_cambiato') },
        )
        if (esito !== null) ricarica()
      },
    })
  }

  // Scopo: elimina una riga (attivo = false) dopo conferma. ⭐ Rossa: la riga
  //        sparisce dall'elenco e dalla quadratura. Il rifiuto — se il foglio
  //        non e' piu' in bozza — arriva dal database con la sua frase.
  function onElimina(riga) {
    confirmAction({
      header: t('confirm.delete_title'),
      message: t('pagamenti.righe.conferma_elimina', {
        importo: formatCurrency(riga.importo),
        riferimento: riga.riferimento_ente || '—',
      }),
      danger: true,
      onAccept: async () => {
        const esito = await execute(
          () => eliminaRiga(riga.id),
          { successMessage: t('pagamenti.righe.eliminata') },
        )
        if (esito !== null) ricarica()
      },
    })
  }

  // Scopo: le voci del kebab per UNA riga.
  function buildRowActions(riga) {
    // ⛔ In sola lettura si NASCONDE: li' non e' lo stato, e' il permesso — e
    //    «non hai il permesso» non e' qualcosa che l'operatore possa risolvere
    //    da li'. ⚠️ `RowActionsMenu` non conosce `hideWhenReadonly` (lo onora
    //    `DrawerActionsBar`, non lui): il filtro va fatto qui.
    if (readonly()) return []

    const uscite = transizioniRiga()[riga.stato_codice] || []

    // ── Abbina ──────────────────────────────────────────────────────
    // Si abbina da dove la matrice ammette ABBINATA, e si RI-abbina da
    // ABBINATA. Da SCARTATA no: prima «Riprendi» (→ SOSPESA), e la voce lo dice.
    const abbinabile = riga.stato_codice === STATO_RIGA_CON_VERBO_PROPRIO
      || uscite.includes(STATO_RIGA_CON_VERBO_PROPRIO)
    // ⭐ Prima il motivo del registro: sotto una distinta chiusa «Riprendi»
    //    non e' un rimedio, e la matrice lo consiglierebbe.
    const motivoAbbina = abbinaRegistro.motivo(riga)
      ?? (!abbinabile ? t('pagamenti.abbina.non_da_questo_stato') : undefined)
    const abbina = {
      key: 'abbina',
      label: t('pagamenti.abbina.azione'),
      icon: MANAGE_ICONS.BILLING_ACCOUNT,
      disabled: motivoAbbina !== undefined,
      tooltip: motivoAbbina,
      command: () => onAbbina(riga),
    }

    // ── Le transizioni, dalla matrice ───────────────────────────────
    const motivoStato = cambiaStatoRegistro.motivo(riga)
    const transizioni = uscite
      .filter((codice) => codice !== STATO_RIGA_CON_VERBO_PROPRIO)
      .map((codice) => {
        const stato = catalogoRiga(codice)
        const descrizione = stato?.descrizione || codice
        return {
          key: `stato-${codice}`,
          label: etichettaTransizione(riga.stato_codice, codice, descrizione),
          icon: ICONA_TRANSIZIONE_RIGA[codice] || MANAGE_ICONS.CONFIRM,
          severity: stato?.is_final ? 'danger' : undefined,
          disabled: motivoStato !== undefined,
          tooltip: motivoStato,
          command: () => onCambiaStato(riga, codice, descrizione, stato?.is_final),
        }
      })

    const azioni = [abbina, ...transizioni]

    // ── Modifica (giro 3), solo dove il contenuto si lavora ─────────
    // Prima voce: e' lo stesso gesto del click sulla riga, e sotto una
    // distinta validata e' l'unico posto che dice perche' il click non apre.
    if (onModifica) {
      const motivoModifica = modificaRegistro.motivo(riga)
      azioni.unshift({
        key: 'modifica',
        label: t('common.edit'),
        icon: MANAGE_ICONS.EDIT,
        disabled: motivoModifica !== undefined,
        tooltip: motivoModifica,
        command: () => onModifica(riga),
      })
    }

    // ── Ripensa e Chiudi lo scarto (giro 2b), sotto una registrata ──
    if (testataDi(riga)?.registrata === true) azioni.push(...azioniRigaRegistrata(riga))

    // ── Elimina (D17), solo dove il contenuto si lavora ─────────────
    // Il cestino, spento COL MOTIVO che manda il database: la stessa check
    // che il guard chiama per rifiutare, quindi tooltip e 409 non possono dire
    // due cose diverse. ⛔ Nessun `if stato === …` qui.
    if (conElimina) {
      const eliminaBloccata = bloccoAttivo(riga, 'elimina_blocco', 'can_eliminare')
      azioni.push({
        key: 'elimina',
        label: t('pagamenti.righe.elimina'),
        icon: MANAGE_ICONS.DELETE,
        severity: 'danger',
        disabled: eliminaBloccata,
        tooltip: eliminaBloccata ? motivoBloccoRiga(t, te, riga, 'elimina_blocco') : undefined,
        command: () => onElimina(riga),
      })
    }

    return azioni
  }

  return { buildRowActions, catalogoRiga }
}
