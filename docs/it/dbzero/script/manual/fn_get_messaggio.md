## 📘 Documentazione Concettuale – Funzione `script.fn_get_messaggio`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.messaggi_errore](/dbzero/config/tabelle/messaggi_errore) — il catalogo dei testi, per codice e lingua
>
> Approfondimento funzioni:
>
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — la usa per la frase dell'errore che solleva
>
> Guide:
>
> * [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) — il catalogo e la lingua dei messaggi

---

### 🎯 Scopo Principale

Restituisce il testo di un codice del catalogo dei messaggi nella lingua richiesta, con ripiego
sull'italiano. Non fallisce mai: per un codice assente restituisce un segnaposto che lo nomina.

---

### La lingua: tre livelli e un ripiego

La lingua si sceglie così, la prima che c'è:

1. la lingua passata alla chiamata;
2. la lingua della sessione, `myapp.user_language`, che il backend imposta a ogni richiesta;
3. l'italiano.

Se il codice non ha la riga in quella lingua, si prende la riga italiana. Così le traduzioni si possono
aggiungere un codice alla volta, senza che un codice non ancora tradotto resti muto.

---

### Il codice assente non è un errore

Se il codice non ha righe né nella lingua scelta né in italiano, la funzione restituisce
`[MESSAGGIO NON DEFINITO: <codice>]`. Chi legge vede quale codice manca; chi chiama non deve gestire
un errore dentro il percorso che sta già riportando un errore.

Un codice **ritirato** (con `obsoleto_dal` valorizzato) si risolve ancora: un errore già registrato
col codice vecchio deve restare leggibile.

---

### È `STABLE`, non `IMMUTABLE`

Legge una tabella: il risultato è lo stesso dentro una query, ma cambia quando cambia il catalogo.
Dichiarata immutabile, il pianificatore potrebbe riusare un testo vecchio dopo una modifica del
catalogo.

---

### ⚠️ Che cosa oggi non copre

* Il valore singolo per un segnaposto, che la funzione sostituisce nel testo quando lo riceve, oggi non
  lo passa nessuno: i due chiamanti, `script.fn_log_and_raise_error` e
  `vendite.fn_ddt_riga_componenti_preview`, chiedono il testo grezzo. I valori di un errore sollevato
  li sostituisce `script.fn_log_and_raise_error`, che ne accetta più d'uno.

---

### Test

* `db/pgtap/script/test-fn-get-messaggio-fallback-lingua.sql` — la cascata delle lingue e il ripiego
  sull'italiano.
* `db/pgtap/config/test-codici-errore-obsoleto-dal.sql` — un codice ritirato si risolve ancora.
* `db/pgtap/config/test-codici-errore-identita.sql` — la legge per verificare il testo di un codice.

---

### Note di migrazione

* 2026-04-23 — nasce il ripiego sull'italiano, e la funzione diventa `STABLE`: prima era dichiarata
  `IMMUTABLE`.

---

{% include-markdown "signature-core.md" %}
