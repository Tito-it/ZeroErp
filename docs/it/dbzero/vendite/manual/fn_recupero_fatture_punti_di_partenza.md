## 📘 Documentazione Concettuale – Funzione `vendite.fn_recupero_fatture_punti_di_partenza`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [vendite.fn_recupero_fatture_insieme](/dbzero/vendite/funzioni/fn_recupero_fatture_insieme) — l'insieme di un punto, che questa funzione chiama
> * [vendite.fn_recupero_fatture_contatore](/dbzero/vendite/funzioni/fn_recupero_fatture_contatore) — il contatore e la sua fascia
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)

---

### 🎯 Scopo Principale

Risponde alla domanda «su questo contatore, da dove posso ripartire?». Restituisce i punti di partenza possibili,
dall'ultimo numero consegnato all'indietro, ognuno con tutto ciò che libererebbe.

L'operatore non sceglie un numero qualunque: sceglie uno di questi punti.

---

### I punti sono i confini fra i lotti

Si libera a lotti interi, quindi non ha senso proporre un numero a metà di un lotto. La funzione parte dall'ultimo
numero, calcola l'insieme che gli corrisponde, e riparte dal numero subito sotto quello da cui l'insieme comincia.

Ogni riga ha la stessa forma dell'insieme di un punto (numero di partenza, se è liberabile, lotti, fatture,
contatori, motivi, avvisi) e contiene le righe che la precedono: ripartire da più in basso libera anche tutto ciò
che sta sopra.

---

### ⛔ Si ferma al primo punto non liberabile

Quel punto viene restituito, coi suoi motivi: è la spiegazione del perché non si scende oltre. Sotto non c'è niente
da proporre, perché una coda più lunga conterrebbe anche ciò che ha fermato.

Nessuna riga vuol dire che il contatore non ha numeri liberabili.

---

### ⚠️ Non scrive e non prende lock

È una lettura. Chi poi scrive rifà la domanda per il punto scelto, sotto il lock delle sequenze.

---

### Codici errore

* Quelli di [vendite.fn_recupero_fatture_contatore](/dbzero/vendite/funzioni/fn_recupero_fatture_contatore), se il
  contatore non esiste o non è di un registro di fatture.

---

### Test

* `vendite/test-recupero-fatture-domanda-v1.sql` — i punti di due contatori; il punto sopra che resta e l'arresto al
  primo non liberabile.

---

### Note di migrazione

* 2026-12-23 — nasce, come domanda della procedura di recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
