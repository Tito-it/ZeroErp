// Scopo: LA CHIUSURA GLOBALE DEI DRAWER — un segnale solo che chiude tutto
// quello che e' aperto sopra la pagina, a qualunque profondita'.
//
// ⭐ IL PROBLEMA CHE RISOLVE (rilievo in-app di Tid, 2026-08-19). I drawer di
// questo software si IMPILANO: da un ordine si apre il DDT collegato, dal DDT il
// reso, e ogni drawer monta a sua volta la barra collegamenti col proprio
// `DocumentoDrawerHost`. La pila non ha una profondita' fissa e nessuno la
// conosce per intero. Quando qualcosa porta l'utente su un'ALTRA ROTTA — il
// «apri la coda filtrata» del pannello merce, una voce di menu, un link — i
// drawer sono teleportati sul body e vivono sotto KeepAlive: la rotta cambia
// sotto e loro restano davanti. Si atterra sulla lista con tre pannelli sopra.
//
// ⛔ LA STRADA CHE NON FUNZIONA e' quella provata per prima: far emettere a chi
// naviga un evento che il drawer OSPITE intercetta. Chiude un anello solo — il
// suo — e la pila sopra resta intera. Ogni anello nuovo vorrebbe il suo
// cablaggio, e basta dimenticarne uno perche' il difetto torni in un punto solo.
//
// ⭐ LA FORMA GIUSTA e' quella dei formati a pila dei gestionali classici: una
// PROPRIETA' SOLA, uguale per tutte le finestre; quando si alza, tutto quello
// che sta sotto si chiude. Qui la proprieta' e' questo modulo: ogni drawer
// registra COME si chiude, e `chiudiDrawerDellaScheda()` lo chiede a tutti insieme.
// Chi apre drawer non deve sapere chi altro e' aperto — che e' il solo modo per
// cui una pila di profondita' ignota si chiude tutta.
//
// Dove si registra: nei DUE proprietari dello stato di apertura —
// `useDrawerState` (il drawer di testa di ogni view lista) e
// `useDocumentoDrawer` (ogni drawer impilato dalla barra collegamenti). I drawer
// interni a un drawer (note, indirizzi, dialog) non servono: il loro contenuto
// vive DENTRO il genitore e sparisce quando il genitore si chiude.
//
// Dove si alza il segnale: `router/navigazioneDrawer.js`, alla navigazione
// verso un'altra pagina (sotto, il giro 4). Non sulla query: i filtri di lista e i deep-link si ripuliscono da soli con
// `router.replace` sulla stessa pagina, e chiudere i drawer li' sarebbe un
// pannello che sparisce da solo mentre si filtra.
// Le protezioni del segnale (iterazione su una copia, chiusure isolate l'una
// dall'altra, de-registrazione allo smontaggio) stanno nel BB `creaSegnale`:
// una chiusura puo' smontare un componente e de-registrare se stessa mentre il
// ciclo gira, e un drawer rotto non e' una buona ragione per lasciarne aperti
// altri quattro sopra la pagina d'arrivo.
// ⭐ I DRAWER SONO DELLA LORO SCHEDA (giro 4 di brief-fe-content-tab-piu-
//    schede-stessa-pagina, D4, 2026-12-07). Cambiare scheda non chiude piu'
//    niente: il drawer di una scheda lasciata si NASCONDE da se' (`AppDrawer`,
//    alla disattivazione della sua vista) e ricompare al ritorno, con le sue
//    modifiche. Chiude ancora la NAVIGAZIONE verso un'altra pagina (menu, link,
//    indietro del browser), ma solo i drawer della scheda che si lascia:
//    quelli nascosti delle altre schede hanno il loro lavoro in corso, e
//    chiuderli lo butterebbe senza conferma.
//    Ogni drawer si registra quindi con la sua scheda (`useSchedaId`, letta
//    alla registrazione). Un drawer fuori da ogni scheda (l'ospite del
//    bersaglio in `App.vue`, i drawer della topbar) non e' di nessuna, e si
//    chiude a ogni navigazione e a ogni cambio di scheda: come prima del
//    giro 4, perche' non ha una scheda dietro cui nascondersi.
import { creaSegnale } from '../segnale'
import { useSchedaId } from '../scheda'

const chiusura = creaSegnale('chiusura globale drawer')

/**
 * Registra la chiusura di un drawer nel segnale globale, con la scheda di chi
 * lo registra. Dentro uno scope reattivo si de-registra da sola allo
 * smontaggio.
 *
 * @param {Function} chiudi - come si chiude QUESTO drawer
 * @returns {Function} de-registrazione manuale (per chi non ha uno scope)
 */
export function registraDrawerChiudibile(chiudi) {
  const scheda = useSchedaId()
  return chiusura.ascolta((daChiudere) => {
    if (scheda === null || scheda === daChiudere) chiudi()
  })
}

/**
 * Chiude i drawer della scheda `schedaId` e quelli fuori da ogni scheda. Con
 * `null` chiude solo questi ultimi. Non ritorna niente e non fallisce: e' un
 * segnale, non un'operazione.
 *
 * @param {string|null} schedaId
 */
export function chiudiDrawerDellaScheda(schedaId) {
  chiusura.emetti(schedaId ?? null)
}
