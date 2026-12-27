## 📘 Documentazione Concettuale – Funzione `script.fn_ragione_sociale_completa`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la colonna generata col nominativo usa questa regola
>
> Approfondimento viste:
>
> * [anagrafiche.vw_iscrizioni_lista](/dbzero/anagrafiche/views/vw_iscrizioni_lista) — la lista delle domande d'iscrizione, che mostra il nominativo dichiarato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_soggetto_pf](/dbzero/anagrafiche/funzioni/fn_crea_soggetto_pf) — la creazione di una persona fisica
>
> Guide:
>
> * [Soggetti e Ruoli Anagrafici](/guide/soggetti-e-ruoli-anagrafici) — l'identità del soggetto

---

### 🎯 Scopo Principale

Dice con quale nome si mostra un soggetto: la ragione sociale se c'è, altrimenti cognome e nome.

La regola serve in due posti, sul soggetto e sulla domanda d'iscrizione di chi un soggetto ancora non è. Sta qui perché
la stessa persona si chiami allo stesso modo prima e dopo la conferma.

---

### La regola

* La ragione sociale, quando è presente, vince sempre.
* Altrimenti cognome e nome, in quest'ordine, separati da uno spazio e senza spazi ai bordi: se ne manca uno resta l'altro.
* Se non c'è niente il risultato è assente, non una stringa vuota.

⚠️ Presente vuol dire **non assente**: una ragione sociale scritta come stringa vuota vincerebbe su cognome e nome.

---

### ⚠️ Cambiare la regola non ricalcola i soggetti

La colonna del soggetto è generata e **salvata**: il valore si calcola quando la riga si scrive. Se un giorno la regola
cambia, i soggetti già scritti tengono il nome vecchio finché qualcuno non li riscrive, e il cambio deve prevederlo.

---

### Test

* `db/pgtap/script/test-fn-ragione-sociale-completa-v1.sql` — la regola sui valori, e che colonna e vista la usino
  senza averne una copia.

---

{% include-markdown "signature-core.md" %}
