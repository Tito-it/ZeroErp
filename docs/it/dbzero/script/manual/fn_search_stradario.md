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

* Almeno un criterio: il comune o un testo non vuoto (gli spazi in testa e in coda non contano).
  Senza il comune il testo cerca in tutti i comuni.
* Solo le vie **vive**: una via soppressa (fusa in un'altra, con `obsoleto_dal` valorizzata) non si
  propone più.
* Solo le vie di un toponimo **attivo**.
* Il testo si cerca dentro la forma normalizzata della via (`indirizzo_normalizzato`: toponimo e
  nome in minuscolo, senza accenti né punteggiatura, per esempio «via roma»), senza distinguere
  maiuscole e minuscole.
* Ordinate per forma normalizzata, al massimo il numero di righe richiesto (30 se non si dice).

---

### ⚠️ Che cosa oggi non copre

* **Il testo cercato non passa dalla regola che ha scritto la colonna.** La colonna è senza accenti
  e con la punteggiatura cambiata in spazio, il testo cercato no: una via con apostrofo o accento
  non si trova scrivendola come si scrive («sant'angelo» non trova niente, «sant angelo» sì).
  La stessa cosa vale per `script.fn_search_stradario_generale`.
* I caratteri `%` e `_` nel testo valgono come caratteri jolly.

---

### Codici errore

* `E_ADMIN_VALIDAZIONE` — né comune né testo, oppure un id di comune zero o negativo.

---

### Test

* `db/pgtap/script/test-fn-search-stradario.sql` — ricerca per comune, per testo e combinata, il
  limite di righe, i due errori. Il testo usato è preso dalla colonna normalizzata, quindi non
  prova un testo con accenti o apostrofi.
* `db/pgtap/dbops/test-fusioni-comune-stradario-v1.sql` (test 31) — la via soppressa da una fusione
  non si propone.

---

{% include-markdown "signature-core.md" %}
