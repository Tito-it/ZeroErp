// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: I vocabolari a codice fisso dell'anagrafica — sesso, socio unico,
//        stato di liquidazione, canale della fatturazione elettronica — in una
//        sede sola: le opzioni dei form e l'etichetta di un codice in lettura.
// Note: ⭐ Regola del 2 (ok Tid 2026-12-08, /verifica di R-B6-1): le terne
//        erano scritte dentro `SoggettoForm` e `DatiSocietariForm`, e il
//        dettaglio di una domanda d'iscrizione (`IscrizioneDrawer`) mostrava
//        gli stessi campi col codice grezzo (`SU`, `LN`, `P`, `M`). Il codice e
//        la parola che lo dice sono una coppia: la lettura e la scrittura li
//        prendono da qui, e non possono divergere.
//       ⚠️ I codici sono quelli delle colonne del DB (`sesso`,
//        `anagrafiche.socio_unico_enum`, `anagrafiche.liquidazione_enum`,
//        `destinatario_fe`): un codice nuovo a DB entra qui, e fino ad allora
//        `etichettaCodice` lo mostra grezzo invece di nasconderlo.
// ------------------------------------------------------------
import { etichettaSelezionata } from '../../core/utils/etichettaSelezionata'

// `X`: il sesso serve ma non si puo' stabilire (dati storici, CF estero o non
// riconoscibile). Lo si sceglie esplicitamente; il vuoto vuol dire «non serve».
export function sessoOptions(t) {
  return [
    { label: t('common.sesso_m'), value: 'M' },
    { label: t('common.sesso_f'), value: 'F' },
    { label: t('common.sesso_x'), value: 'X' },
  ]
}

export function socioUnicoOptions(t) {
  return [
    { label: t('dati_societari.su_unico'), value: 'SU' },
    { label: t('dati_societari.su_piu_soci'), value: 'SM' },
  ]
}

export function liquidazioneOptions(t) {
  return [
    { label: t('dati_societari.liq_no'), value: 'LN' },
    { label: t('dati_societari.liq_si'), value: 'LS' },
  ]
}

// Il canale: `P` la PEC, `C` il codice destinatario SDI.
export function destinatarioFeOptions(t) {
  return [
    { label: t('dati_societari.fe_pec'), value: 'P' },
    { label: t('dati_societari.fe_sdi'), value: 'C' },
  ]
}

// Scopo: la parola di un codice fra le `opzioni` di sopra, per la lettura.
//        Vuoto (`null`, `undefined`, `''`) → `null`: non c'e' niente da dire.
//        Un codice che le opzioni non conoscono torna GREZZO (fail-visible):
//        un dato vero non sparisce perche' manca la sua parola.
export function etichettaCodice(opzioni, codice) {
  if (codice === null || codice === undefined || codice === '') return null
  return etichettaSelezionata(opzioni, codice, { campoValore: 'value', etichetta: 'label' }) ?? String(codice)
}
