## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_nature_ammesse_per_ruolo`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.tipi_ruoli_nature_ammesse](/dbzero/config/tabelle/tipi_ruoli_nature_ammesse) — la matrice che legge
> * [config.tipi_soggetto](/dbzero/config/tabelle/tipi_soggetto) — le macro-tipologie, una riga ciascuna
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo](/dbzero/anagrafiche/funzioni/fn_nature_dettaglio_ammesse_per_ruolo) — la sua sola lettrice, che compone la matrice col privato
> * [anagrafiche.fn_tipo_indirizzo_ammesso_per_ruolo](/dbzero/anagrafiche/funzioni/fn_tipo_indirizzo_ammesso_per_ruolo) — la gemella, sulla matrice dei tipi di indirizzo
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici#la-compatibilita-natura-ruolo) — la compatibilità natura ↔ ruolo

---

### 🎯 Scopo Principale

`anagrafiche.fn_nature_ammesse_per_ruolo` dice quali nature (macro-tipologie: persona fisica, persona
giuridica, ente) un tipo di ruolo ammette un dato giorno, secondo la matrice. È la sede unica della lettura
della matrice. La regola intera «natura ↔ ruolo», che aggiunge il privato, la dice
`anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`, che chiede la matrice a questa funzione.

---

### Un elenco, non un sì o un no

Rende una riga per ogni macro-tipologia, con la colonna **`ammessa`**: il ruolo è libero, oppure c'è una riga di
matrice per la coppia, attiva e valida il giorno passato.

Il ruolo è libero solo se non ha **nessuna** riga di matrice. Basta una riga, anche spenta o scaduta, perché non
lo sia più: un ruolo con le righe tutte spente non ammette nessuna natura.

Il tipo di ruolo vuoto, o senza righe, è libero: ogni natura ammessa.

Il giorno lo passa il chiamante; tutti i lettori passano il giorno operativo.

---

### Chi lo legge

Nel database, solo `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo`: il guard dei ruoli, la regola del
cambio di natura e la domanda d'iscrizione chiedono quella, perché la risposta per macro-tipologia non sa del
privato.

Anche il backend chiede la funzione di dettaglio, per le nature che propone.

---

### Test

* `db/pgtap/anagrafiche/test-nature-ammesse-per-ruolo-v1.sql` — su una matrice costruita: il ruolo senza
  righe, la riga attiva, la sola riga spenta, la riga che vale da domani e quella scaduta, il ruolo vuoto; la
  matrice la legge solo questa funzione, e la chiama solo `fn_nature_dettaglio_ammesse_per_ruolo`; il guard
  rifiuta col ruolo che ha la sola riga spenta.
* `db/pgtap/anagrafiche/test-iscrizione-v1.sql` (50-52) — la domanda rifiutata sul campo della natura, anche
  per un soggetto che c'è già; il ruolo cliente con le righe tutte spente; senza righe, la domanda passa.

---

### Note di migrazione

* 2026-12-21 — perde la colonna `vincolato` (`20261221-27`), rimasta senza lettori.
* 2026-12-09 — estratta dal guard dei ruoli, perché la stessa regola la leggano la domanda d'iscrizione e il
  backend. La query del backend intendeva «matrice assente» come «nessuna riga attiva e valida oggi», il
  guard come «nessuna riga»: vale il guard.
* 2026-12-20 — i lettori passano a `anagrafiche.fn_nature_dettaglio_ammesse_per_ruolo` (`20261219-67` …
  `-71`), che la compone col flag del privato.

---

{% include-markdown "signature-core.md" %}
