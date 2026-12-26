## 📘 Documentazione Concettuale – Funzione `script.fn_identificativo_fiscale_forma`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — codice fiscale, partita IVA e partita IVA di gruppo, scritti in questa forma
> * [anagrafiche.iscrizioni](/dbzero/anagrafiche/tabelle/iscrizioni) — la domanda d'iscrizione, il cui vincolo pretende questa forma
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_soggetti_normalize](/dbzero/anagrafiche/funzioni/trgfn_soggetti_normalize) — il trigger che la applica a ogni scrittura del soggetto
> * [anagrafiche.fn_registra_iscrizione](/dbzero/anagrafiche/funzioni/fn_registra_iscrizione) — la domanda d'iscrizione, che salva l'identificativo in questa forma
> * [script.fn_id_fiscale_univoco_cf_piva](/dbzero/script/funzioni/fn_id_fiscale_univoco_cf_piva) — la chiave fiscale composta dai valori in questa forma
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — l'identificativo fiscale del soggetto

---

### 🎯 Scopo Principale

Dà la forma unica di un identificativo fiscale (codice fiscale, partita IVA, partita IVA di gruppo): maiuscole, nessuno spazio, e una stringa vuota o di soli spazi diventa assente.

È la forma che confrontano l'indice unico dei soggetti, il guard dell'identificativo che non si cambia e i
validatori del formato. Sta in un building block perché la applicano due strade: il trigger di normalizzazione
del soggetto, che gira prima di tutti i guard, e la domanda d'iscrizione, che salva l'identificativo dichiarato
già in questa forma, con un vincolo che lo pretende.

---

### Forma, non validità

La funzione non dice se un codice è valido: un codice nella forma giusta può essere sbagliato, e lo dicono i
validatori del formato e della coerenza. Le conseguenze della forma unica, cioè che il minuscolo urta l'indice
come il maiuscolo, che riscriverlo in minuscolo non è un cambio, che uno spazio solo è un campo vuoto, le racconta
la nota qui sotto.

---

### Test

* `db/pgtap/anagrafiche/test-iscrizioni-tabella-v1.sql` — la forma (spazi tolti, maiuscole, vuoto e soli spazi
  che diventano assenti) e il vincolo della domanda d'iscrizione.

---

{% include-markdown "it/dbzero/anagrafiche/_identificativo-fiscale.md" %}

---

{% include-markdown "signature-core.md" %}
