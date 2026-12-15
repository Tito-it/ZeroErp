## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_chiave_lucchetto_porta_indirizzo`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_porte](/dbzero/anagrafiche/tabelle/emittenti_fiscali_porte) — le porte, il cui indirizzo è di una sola azienda
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_crea_porta_emittente](/dbzero/anagrafiche/funzioni/fn_crea_porta_emittente) — l'apertura, che prende il lucchetto
> * [anagrafiche.fn_modifica_porta_emittente](/dbzero/anagrafiche/funzioni/fn_modifica_porta_emittente) — la modifica, che prende lo stesso lucchetto
> * [script.fn_porta_indirizzo_canonico](/dbzero/script/funzioni/fn_porta_indirizzo_canonico) — la forma dell'indirizzo da cui si calcola
>
> Guide:
>
> * [Gli Emittenti Fiscali](/guide/emittenti-fiscali) — le porte: da dove entrano i clienti dell'azienda

---

### 🎯 Scopo Principale

`anagrafiche.fn_chiave_lucchetto_porta_indirizzo` calcola il numero del lucchetto di transazione di un indirizzo di
porta, nella forma della chiave del confronto (`script.fn_porta_indirizzo_canonico`).

Resta **eseguibile dall'applicazione**, come le altre chiavi di lucchetto: non legge tabelle, e le regole di
visibilità non ne cambiano la risposta.

---

### ⭐ Due aziende sullo stesso indirizzo si mettono in fila

Un indirizzo è di una sola azienda. I due verbi delle porte prendono il lucchetto sull'azienda, che da solo non
mette in fila due aziende diverse: per questo, prima del controllo dell'occupato, prendono anche il lucchetto con
questo numero. Due aperture, o due modifiche, o una modifica e un'apertura, che portano due porte di aziende diverse
sullo stesso indirizzo si mettono in fila: la seconda aspetta il COMMIT della prima, ne vede la porta e riceve
`E_PORTA_INDIRIZZO_OCCUPATO`.

Il numero sta in una funzione sola perché lo prendono due verbi: se ciascuno lo calcolasse a modo suo, i due
lucchetti potrebbero divergere senza errore. Il calcolo non legge nessuna tabella.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-porte-lucchetto-indirizzo-v1.sql` — l'apertura lo prende dopo il lucchetto
  dell'azienda e prima del controllo dell'occupato (1, 2); la modifica dopo il lucchetto della porta e prima del
  controllo (3); prima dell'apertura non è preso, l'apertura lo tiene (4, 5).

---

### Note di migrazione

* 2026-12-15 — nasce col lucchetto dell'indirizzo nei due verbi delle porte: due aziende che scrivono insieme lo
  stesso indirizzo ricevono `E_PORTA_INDIRIZZO_OCCUPATO`, non più l'errore dell'indice unico (`23505`).

---

{% include-markdown "it/dbzero/anagrafiche/_porte-azienda.md" %}

---

{% include-markdown "signature-core.md" %}
