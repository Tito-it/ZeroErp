## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatturazione_lotti_esiti_uscita`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_esiti](/dbzero/vendite/tabelle/fatturazione_lotti_esiti) — la tabella su cui è montata
>
> Approfondimento funzioni:
>
> * [vendite.fn_escludi_documento_da_giro](/dbzero/vendite/funzioni/fn_escludi_documento_da_giro) — il verbo dell'uscita
> * [script.fn_nome_utente_di_sessione](/dbzero/script/funzioni/fn_nome_utente_di_sessione) — il nome scritto nel timbro
> * [dbops.trgfn_coda_archiviazione](/dbzero/dbops/funzioni/trgfn_coda_archiviazione) — la stessa idea sulle code di lavoro

---

### 🎯 Scopo Principale

Governa l'uscita di un documento dal giro di fatturazione: rifiuta il rientro di un documento uscito, e scrive quando
è uscito e chi l'ha deciso.

Scatta quando una riga nasce o quando un aggiornamento nomina lo stato.

---

### Perché il timbro non usa `data_update` / `user_update`

Quelle due colonne le riscrive **qualunque** aggiornamento successivo della riga: il momento dell'uscita si perderebbe
in silenzio, e senza nessun errore. Servono colonne dedicate, come per l'archiviazione delle code di lavoro.

---

### Chi nomina lo stato non può scegliere il timbro

* Il documento **esce adesso**: data e nome li mette il database, qualunque cosa passi il chiamante.
* Il documento **era già uscito** e lo stato si riscrive uguale: il timbro resta quello di prima.
* Il documento **non è uscito**: le due colonne si svuotano. Una riga che dicesse «non uscita, uscita il 3 settembre»
  sarebbe un dato a metà, due affermazioni che si smentiscono.

---

### Il rifiuto guarda la direzione, non la menzione

Un aggiornamento che *nomina* la colonna dello stato scatta anche quando le riassegna **lo stesso valore**. Un divieto
scritto sulla menzione rifiuterebbe scritture che non cambiano niente. Si rifiuta solo il passaggio che porta **fuori**
da `ESCLUSO`.

---

### Perché agisce anche in inserimento, e perché non nasconde il vincolo

Il **timbro** deve valere anche su una riga che nasce già esclusa, o quelle due colonne resterebbero vuote su un fatto
avvenuto.

⛔ Ma in inserimento la funzione **non rifiuta mai**: scrive e basta. Un controllo che rifiuta anche in inserimento
nasconderebbe il vincolo di tabella; qui il vincolo che pretende il **motivo** continua a valutare dopo, e a rifiutare
l'uscita muta.

Il divieto di rientro scatta solo in aggiornamento, come per tutte le altre entità con un ciclo di stato.

---

### Perché il nome non dice «guard»

`guard` è riservato alle funzioni che **verificano e basta**. Questa scrive la riga: chiamarla guard direbbe che
l'unica cosa che fa è rifiutare.

---

### ⚠️ Che cosa oggi non copre

* **Il timbro non è immutabile.** Un aggiornamento che tocca solo la data, il nome o il motivo dell'uscita non nomina
  lo stato: la funzione non gira e i valori passano, anche su un documento che non è mai uscito. L'applicazione ha il
  permesso di scrivere sulla tabella; oggi nessuna funzione del database lo fa (LF-1).

---

### Codici errore

* `E_LOTTO_DOC_USCITA_IRREVERSIBILE` — si prova a portare fuori da `ESCLUSO` un documento uscito. È di classe
  **tecnica**, non un conflitto di stato, perché qui non arriva un operatore: il verbo dell'uscita chiede prima alla
  sua funzione di controllo. Il rifiuto nasce solo da una scrittura diretta, cioè da un programma che sbaglia. Dire a
  una persona di «rileggere lo stato» la manderebbe a guardare una cosa che non può cambiare.

---

### Test

* `db/pgtap/vendite/test-uscita-documento-dal-giro-v1.sql` — il timbro scritto dal database, il rientro rifiutato, la
  riassegnazione di `ESCLUSO` che passa, il motivo di soli spazi.

---

### Note di migrazione

* 2026-09-08 — nasce con l'uscita del documento dal giro (brief-db-uscita-documento-dal-giro).

---

{% include-markdown "signature-core.md" %}
