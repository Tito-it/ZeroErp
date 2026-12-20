## 📘 Documentazione Concettuale – Funzione `script.fn_search_stradario`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.stradario](/dbzero/config/tabelle/stradario) — la via di un comune, col suo CAP: è ciò che restituisce
> * [config.stradario_generale](/dbzero/config/tabelle/stradario_generale) — il nome della via e la sua forma normalizzata
> * [config.toponomastica](/dbzero/config/tabelle/toponomastica) — il toponimo, solo se attivo
> * [config.comuni](/dbzero/config/tabelle/comuni) — il filtro principale
> * [config.codici_postali](/dbzero/config/tabelle/codici_postali) — il CAP della via
>
> Approfondimento funzioni:
>
> * [script.fn_search_stradario_generale](/dbzero/script/funzioni/fn_search_stradario_generale) — la ricerca delle vie senza comune
> * [script.fn_norm_via](/dbzero/script/funzioni/fn_norm_via) — la regola che scrive la colonna su cui si cerca
> * [script.fn_norm_testo](/dbzero/script/funzioni/fn_norm_testo) — la stessa regola, applicata al testo cercato
> * [script.fn_like_letterale](/dbzero/script/funzioni/fn_like_letterale) — il testo cercato come letterale
> * [anagrafiche.fn_get_or_create_indirizzo_dettaglio](/dbzero/anagrafiche/funzioni/fn_get_or_create_indirizzo_dettaglio) — il civico sulla via scelta
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — stradario e inserimento di un indirizzo normalizzato

---

### 🎯 Scopo Principale

Cerca le vie di `config.stradario` per l'autocompletamento dell'indirizzo: per comune, per testo
o per tutte e due le cose, e restituisce ogni via con comune, provincia e CAP.

---

### Il percorso dell'utente

1. L'utente sceglie un comune.
2. Cerca la via in quel comune: è questa funzione, chiamata dal backend.
3. Scrive il civico, e il backend trova o crea il civico sulla via scelta con
   `anagrafiche.fn_get_or_create_indirizzo_dettaglio`.

La ricerca dei civici non è una funzione del database: il backend legge
`anagrafiche.vw_indirizzi_dettaglio`.

---

### Che cosa propone

* Almeno un criterio: il comune o un testo non vuoto. Un testo di sola punteggiatura vale come
  assente. Senza il comune il testo cerca in tutti i comuni.
* Solo le vie **vive**: una via soppressa (fusa in un'altra, con `obsoleto_dal` valorizzata) non si
  propone più.
* Solo le vie di un toponimo **attivo**.
* Il testo si cerca dentro la forma normalizzata della via (`indirizzo_normalizzato`: toponimo e
  nome in minuscolo, senza accenti né punteggiatura, per esempio «via roma»), e passa prima dalla
  stessa regola che ha scritto la colonna (`script.fn_norm_testo`): una via con apostrofo o accento
  si trova scritta com'è («Sant'Angelo» trova «sant angelo»).
* Il testo è un letterale (`script.fn_like_letterale`): `%` e `_` sono caratteri, non jolly.
* Ordinate per forma normalizzata, al massimo il numero di righe richiesto (30 se non si dice).

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — né comune né testo, oppure un id di comune zero o negativo.

---

### Test

* `db/pgtap/script/test-fn-search-stradario.sql` — ricerca per comune, per testo e combinata, il
  limite di righe, i due errori; con tre vie costruite, una via con l'apostrofo scritta com'è e il
  `_` che non fa da jolly.
* `db/pgtap/dbops/test-fusioni-comune-stradario-v1.sql` (test 31) — la via soppressa da una fusione
  non si propone.

---

### Note di migrazione

* 2026-12-20 — il testo passa dalla normalizzazione della colonna e diventa un letterale: prima una
  via con apostrofo o accento non si trovava scritta com'è, e `%` e `_` facevano da jolly.

---

{% include-markdown "signature-core.md" %}
