// Scopo: registra scorciatoie da tastiera globali per operatori ERP power user.
//        Una voce (di norma da `SHORTCUTS`, `core/constants.js`) dice:
//          ctrl / alt / shift — i modificatori, ESATTI (Ctrl vale anche ⌘)
//          key  — il carattere (`event.key`), per i tasti che non cambiano
//                 con la tastiera: 'PageDown', 'Home', 'k'
//          code — il tasto FISICO (`event.code`, 'KeyW'), da usare con Alt:
//                 su Mac Option+W scrive «∑», e `key` non sarebbe mai 'w'
//          neiCampi — agisce anche col fuoco in un campo (default no: la
//                 scorciatoia non deve rubare la digitazione)
//          soloSenzaDialog — non agisce con un dialog davanti (uno sotto un drawer non conta)
//        Il nome a video si compone dalla STESSA voce (`nomeTasto` di
//        `core/utils/scorciatoie.js`): binding e tooltip non divergono.
// ⭐ I TASTI DELLE SCHEDE FANNO CIO' CHE PUO' FARE IL MOUSE (Tid, 2026-11-29).
//    Con un dialog aperto la barra delle schede e' coperta dalla maschera:
//    i tasti delle schede non agiscono.
//    ⚠️ Fino al 2026-12-07 valeva anche col drawer aperto («pagina libera»).
//    Da D16 (giro 4 di brief-fe-content-tab-piu-schede-stessa-pagina) il velo
//    del drawer lascia scoperte topbar e barra delle schede: col mouse si
//    cambia e si chiude la scheda, quindi anche coi tasti. Il drawer della
//    scheda lasciata resta aperto, nascosto (`AppDrawer`); chiudere la scheda
//    passa dalla conferma di `useConfirmCloseTab`, che conta le modifiche
//    non salvate dei suoi drawer.
// ⛔ Un tasto che il browser si riserva (Ctrl+Tab, Ctrl+W, Ctrl+Shift+W,
//    Ctrl+T, Ctrl+N, Ctrl+PagGiu') NON arriva alla pagina: non si dichiara.
//    Ctrl+W e Ctrl+Shift+W chiudevano la scheda e la finestra del BROWSER,
//    cioe' l'app intera, invece della scheda dell'app (fino al 2026-11-29).
import { onMounted, onUnmounted } from 'vue'
import { dialogDavanti } from '../utils/escapeSoloInCima'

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

// Scopo: la voce puo' agire su questo evento, adesso? `sottoDialog` dice se
//        un dialog copre la pagina (iniettabile nei test).
export function agisce(voce, e, sottoDialog = () => dialogDavanti()) {
  if (!corrisponde(voce, e)) return false
  if (!voce.neiCampi && inUnCampo(e.target)) return false
  if (voce.soloSenzaDialog && sottoDialog()) return false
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
