// Scopo: decodifica i18n fail-visible per vocabolari estensibili DB-side
//        (motivi fermo, classi backlog, stadi funnel, azioni giornale, ...):
//        ritorna la label tradotta se la chiave esiste, altrimenti il
//        fallback (tipicamente il codice grezzo, o una label generica) —
//        MAI il path della chiave i18n mancante a video.
//        Estratto 2026-07-06 (regola del 2, ok Tid): unifica i micro-helper
//        `te(key) ? t(key) : code` sparsi in dashboard/pratiche/catalogo.
//        t/te vengono iniettati dal chiamante (useI18n del componente) per
//        restare reattivi al cambio locale.
//        `params` (opzionale, 2026-09-24): i parametri della frase — lista
//        per i segnaposto posizionali `{0}`, oggetto per quelli con nome.
//        Omesso = `t(key)` come prima.
export function labelOrCode(t, te, key, fallback, params) {
  if (!te(key)) return fallback
  return params === undefined ? t(key) : t(key, params)
}

// Scopo: L'etichetta di un RUOLO APPLICATIVO (la veste: OPERATORE,
//        CLIENTE, ...), dalla chiave `auth.ruolo_applicativo.<CODICE>`;
//        chiave mancante ⇒ il codice (fail-visible, `labelOrCode`); codice
//        assente ⇒ '' (il segnaposto a video lo sceglie il chiamante).
//        Estratto 2026-09-27 (regola del 2, ok Tid): la regola era scritta tre
//        volte — lista operatori, profilo del portale, dialog del riuso — e le
//        copie gia' divergevano (il profilo non ripiegava sul codice e avrebbe
//        mostrato il path della chiave).
export function etichettaRuoloApplicativo(t, te, codice) {
  if (!codice) return ''
  return labelOrCode(t, te, `auth.ruolo_applicativo.${codice}`, codice)
}

// Scopo: Il NOME DI UNA VESTE in una riga o in un tag: il tipo
//        (`etichettaRuoloApplicativo`) e, quando la veste ne ha una,
//        l'azienda (`azienda`, il codice dell'emittente) — «Cliente · AZ1».
//        La veste CLIENTE e' per azienda dal 2026-12-04, e la stessa persona
//        ne puo' avere una per azienda: senza l'azienda due vesti si leggono
//        uguali. Il fornitore e l'operatore non hanno azienda: il solo tipo.
//        Estratto 2026-12-04 (regola del 2, ok Tid, brief-db-accessi-area-
//        clienti §5.10.5): stava in `AccessiAltriTab` (badge e kebab) e, come
//        due tag affiancati, in `AccessoAltroDrawer`.
export function etichettaVeste(t, te, veste) {
  const tipo = etichettaRuoloApplicativo(t, te, veste?.ruolo_applicativo)
  return veste?.azienda ? `${tipo} · ${veste.azienda}` : tipo
}

// Scopo: Il NOME del soggetto di una veste (`denominazione` delle vesti di
//        `…/token/veste/` e di `/core/me/veste/`), o «Soggetto senza nome»
//        quando e' vuota: `ragione_sociale_completa` e' nullable, e un
//        pulsante o una voce di menu senza testo non si sceglie.
//        Estratto 2026-11-28 (regola del 2, ok Tid): la regola era scritta in
//        `LoginView` (passo della scelta) e in `SchedaUtentePopover` («Entra
//        per»), e la seconda copia era nata senza il ripiego.
export function nomeDellaVeste(t, veste) {
  return veste?.denominazione || t('auth.scelta_veste.senza_nome')
}

// Scopo: L'etichetta dello STATO VISIBILE di una versione di listino
//        (`stato_visibile`: il codice che il DB calcola dalle date in
//        `vendite.fn_listino_versione_stato_visibile`). Codice sconosciuto ⇒ il
//        codice (fail-visible, `labelOrCode`), assente ⇒ ''. Nel core perche'
//        la mostrano due domini: vendite (tab «Versioni», drawer della
//        versione) e catalogo (chiusura di un legame coi prezzi dei kit). Il
//        colore e' `statoVersioneListinoSeverity`.
// ⚠️ Chiavi LETTERALI: e' la forma che `scripts/check_i18n_keys.py` verifica.
const STATO_VERSIONE_LISTINO_LABEL = {
  IN_BOZZA: 'vendite.listini.stato_visibile.in_bozza',
  FUTURA: 'vendite.listini.stato_visibile.futura',
  IN_VIGORE: 'vendite.listini.stato_visibile.in_vigore',
  FINITA: 'vendite.listini.stato_visibile.finita',
}
export function etichettaStatoVersioneListino(t, te, codice) {
  const key = STATO_VERSIONE_LISTINO_LABEL[codice]
  return key ? labelOrCode(t, te, key, codice) : (codice ?? '')
}

// Scopo: ⭐ L'INTESTAZIONE DI UNA COLONNA DI LISTA, tradotta. Il catalogo
//        `ui.lista_colonna` porta DUE cose: l'`etichetta` (italiana, scritta
//        nel seed) e la `etichetta_i18n_key`, che è la vera fonte multilingua.
//        Qui si sceglie fra le due, una volta per tutti i consumatori.
//
// ⚠️ NASCE DA UN DIFETTO MISURATO (2026-08-22, rilievo di Tid). Le colonne non
// si traducevano MAI — in nessuna lista, in nessuna lingua — e non perché
// mancassero le traduzioni: 506 colonne su 47 liste dichiarano la loro chiave e
// tutte e 506 esistono in `it.json` E in `en.json`. Il difetto era di
// PLUMBING, in due punti che si nascondevano a vicenda:
//   1. `ListaConfigurabile` cercava la chiave nei metadati del CATALOGO, ma
//      l'endpoint del catalogo non la restituiva (mancava nella SELECT);
//      quella della CONFIG, che arrivava a ogni richiesta, non veniva letta;
//   2. la modale «personalizza colonne» leggeva direttamente l'`etichetta`.
// E il guard `te(key)` — giusto in sé — rendeva il tutto SILENZIOSO: chiave
// non trovata, nessun avviso, ripiego sull'italiano. Un difetto che si vede
// solo cambiando lingua e leggendo le intestazioni.
//
// 📌 Le chiavi si prendono in ordine: prima la config (arriva sempre, è la
// risoluzione per QUESTO utente), poi il catalogo, poi le etichette letterali.
export function etichettaColonna(t, te, { config = null, meta = null } = {}) {
  const key = config?.etichetta_i18n_key || meta?.etichetta_i18n_key
  if (key && te(key)) return t(key)
  return meta?.etichetta || config?.etichetta || config?.codice || meta?.codice || ''
}
