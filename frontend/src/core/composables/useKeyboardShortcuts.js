// Scopo: registra scorciatoie da tastiera globali per operatori ERP power user.
//        Una voce (di norma da `SHORTCUTS`, `core/constants.js`) dice:
//          ctrl / alt / shift — i modificatori, ESATTI (Ctrl vale anche ⌘)
//          key  — il carattere (`event.key`), per i tasti che non cambiano
//                 con la tastiera: 'PageDown', 'Home', 'k'
//          code — il tasto FISICO (`event.code`, 'KeyW'), da usare con Alt:
//                 su Mac Option+W scrive «∑», e `key` non sarebbe mai 'w'
//          neiCampi — agisce anche col fuoco in un campo (default no: la
//                 scorciatoia non deve rubare la digitazione)
//          soloPaginaLibera — non agisce con un drawer o un dialog aperti
//        Il nome a video si compone dalla STESSA voce (`nomeTasto` di
//        `core/utils/scorciatoie.js`): binding e tooltip non divergono.
// ⭐ PAGINA LIBERA (Tid, 2026-11-29): i tasti delle schede fanno cio' che il
//    mouse puo' fare. Con un drawer o un dialog aperti la barra delle schede
//    e' coperta dalla maschera, e Alt+W chiuderebbe la scheda sotto un drawer
//    con modifiche, saltando la sua conferma.
// ⛔ Un tasto che il browser si riserva (Ctrl+Tab, Ctrl+W, Ctrl+Shift+W,
//    Ctrl+T, Ctrl+N, Ctrl+PagGiu') NON arriva alla pagina: non si dichiara.
//    Ctrl+W e Ctrl+Shift+W chiudevano la scheda e la finestra del BROWSER,
//    cioe' l'app intera, invece della scheda dell'app (fino al 2026-11-29).
import { onMounted, onUnmounted } from 'vue'
import { dialogAperto } from '../utils/escapeSoloInCima'
import { drawerAperti } from './useDrawerInCima'

// Scopo: l'evento e' la combinazione della voce? Modificatori esatti: Alt+W
//        non scatta con Ctrl+Alt+W (AltGr su Windows), Ctrl+K non con Ctrl+Shift+K.
export function corrisponde(voce, e) {
  if ((voce.ctrl || false) !== (e.ctrlKey || e.metaKey)) return false
  if ((voce.alt || false) !== e.altKey) return false
  if ((voce.shift || false) !== e.shiftKey) return false
  return voce.code ? voce.code === e.code : voce.key === e.key
}

// Scopo: il fuoco e' in un campo dove si scrive?
export function inUnCampo(target) {
  if (!target) return false
  if (['INPUT', 'TEXTAREA', 'SELECT'].includes(target.tagName)) return true
  return target.isContentEditable === true
}

// Scopo: la voce puo' agire su questo evento, adesso? `coperta` dice se un
//        drawer o un dialog coprono la pagina (iniettabile nei test).
export function agisce(voce, e, coperta = () => dialogAperto() || drawerAperti() > 0) {
  if (!corrisponde(voce, e)) return false
  if (!voce.neiCampi && inUnCampo(e.target)) return false
  if (voce.soloPaginaLibera && coperta()) return false
  return true
}

export function useKeyboardShortcuts(shortcuts) {
  function handler(e) {
    for (const s of shortcuts) {
      if (agisce(s, e)) {
        e.preventDefault()
        s.action()
        return
      }
    }
  }

  onMounted(() => document.addEventListener('keydown', handler))
  onUnmounted(() => document.removeEventListener('keydown', handler))
}
