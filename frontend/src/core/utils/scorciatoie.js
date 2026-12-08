// ------------------------------------------------------------
// SPDX-License-Identifier: AGPL-3.0-or-later
// Copyright (C) 2026 Tid (Michele Carlo Titini)
// Doc: JavaScript
// Scopo: ⭐ COME SI DICE UNA SCORCIATOIA A VIDEO (2026-10-04, ok Tid). La
//        forma e' una sola, «azione (tasto)» — «Chiudi (Esc)», «Salva
//        (Ctrl+S)» — quella dei programmi che l'operatore conosce gia'. La
//        usano la X di `AppDrawer` e il Salva di `FormFooter`: una scorciatoia
//        che funziona e non si dice non esiste per chi non la sa.
//
// ⭐ MULTILINGUA: anche il NOME del tasto si traduce (`common.tasti.*`), non
//    solo l'azione — la tastiera tedesca scrive «Strg», non «Ctrl». E la
//    forma «azione (tasto)» e' anch'essa una frase (`common.con_scorciatoia`):
//    una lingua puo' volerla diversa.
// ⚠️ Il tasto dipende anche dalla MACCHINA: su Mac il Salva e' ⌘S
//    (`FormFooter` accetta `metaKey`), e scrivere «Ctrl+S» li' sarebbe dire
//    un tasto che l'operatore non preme. Chiave `<CODICE>_MAC`, se c'e'.
// ⛔ Qui si DICE il tasto, non lo si aggancia: i binding restano dove sono
//    (`SHORTCUTS` per quelli globali, `FormFooter` per Ctrl+S, PrimeVue per
//    Esc). Chi aggiunge una scorciatoia mostrata aggiunge qui il codice e le
//    sue chiavi nei locales.
// ⭐ UNA SCORCIATOIA GLOBALE SI DICE DALLA SUA DEFINIZIONE (Tid, 2026-11-29):
//    `nomeTasto`/`conScorciatoia` accettano anche una voce di `SHORTCUTS`, e
//    il nome lo compongono dai SUOI modificatori e dal SUO tasto — la stessa
//    voce che `useKeyboardShortcuts` aggancia. Binding e nome a video non
//    possono piu' divergere: fino a quel giorno la documentazione prometteva
//    Ctrl+Tab e Ctrl+W, che il browser non consegna alla pagina, e nessun
//    tooltip lo diceva. Si traducono i pezzi (`common.tasti.CTRL`, `ALT`,
//    `SHIFT`, il nome del tasto in `tasto`), con la variante `_MAC`: su Mac
//    i modificatori si scrivono attaccati (⌥⇧W), altrove col «+».

function suMac() {
  if (typeof navigator === 'undefined') return false
  const piattaforma = navigator.userAgentData?.platform || navigator.platform || ''
  return /mac/i.test(piattaforma)
}

// I tasti che l'interfaccia DICHIARA: il codice e' la chiave nei locales.
export const TASTO = Object.freeze({
  ESC: 'ESC',
  SALVA: 'SALVA',
  // I tasti funzione delle liste (`useScorciatoie`): il codice e' il
  // nome del tasto, ma passa lo stesso dai locales (una tastiera puo'
  // chiamarli diversamente, e la regola resta una).
  F2: 'F2',
  F4: 'F4',
  F5: 'F5',
  F6: 'F6',
  F8: 'F8',
  F9: 'F9',
  // I gesti del mouse che aprono una pagina in una scheda nuova (2026-12-08,
  // giro 5 di brief-fe-content-tab-piu-schede-stessa-pagina): non sono tasti,
  // ma la guida rapida li deve poter NOMINARE come i tasti. Li riconosce
  // `chiedeNuovaScheda` (`core/navigaDalMenu.js`).
  CTRL_CLIC: 'CTRL_CLIC',
  CLIC_CENTRALE: 'CLIC_CENTRALE',
})

// I pezzi di una combinazione, nell'ordine in cui si dicono.
const MODIFICATORI = Object.freeze([
  ['ctrl', 'CTRL'],
  ['alt', 'ALT'],
  ['shift', 'SHIFT'],
])

// Scopo: il pezzo tradotto; su Mac la variante `_MAC` se esiste.
function pezzo(t, te, codice, mac) {
  const chiaveMac = `common.tasti.${codice}_MAC`
  return mac && te(chiaveMac) ? t(chiaveMac) : t(`common.tasti.${codice}`)
}

// Scopo: il tasto (senza modificatori) di una voce di `SHORTCUTS`: il nome
//        tradotto se la voce lo dichiara (`tasto`), altrimenti quello fisico
//        (`code` 'KeyW' → «W») o il carattere (`key`).
function tastoDiVoce(t, te, voce, mac) {
  if (voce.tasto) return pezzo(t, te, voce.tasto, mac)
  if (voce.code) return voce.code.replace(/^(Key|Digit)/, '')
  return voce.key?.length === 1 ? voce.key.toUpperCase() : voce.key
}

// Scopo: il nome del tasto, tradotto; su Mac la variante `_MAC` se esiste.
//        `codice` e' un valore di `TASTO` oppure una voce di `SHORTCUTS`, di
//        cui si compone la combinazione. `t`/`te` dal chiamante, per restare
//        reattivi al cambio lingua.
export function nomeTasto(t, te, codice, mac = suMac()) {
  if (codice && typeof codice === 'object') {
    const parti = MODIFICATORI
      .filter(([campo]) => codice[campo])
      .map(([, chiave]) => pezzo(t, te, chiave, mac))
    parti.push(tastoDiVoce(t, te, codice, mac))
    return parti.join(mac ? '' : '+')
  }
  return pezzo(t, te, codice, mac)
}

// Scopo: l'etichetta «azione (tasto)», tradotta (`common.con_scorciatoia`).
//        `codice` come in `nomeTasto`: un `TASTO` o una voce di `SHORTCUTS`.
export function conScorciatoia(t, te, azione, codice, mac = suMac()) {
  return t('common.con_scorciatoia', { azione, tasto: nomeTasto(t, te, codice, mac) })
}
