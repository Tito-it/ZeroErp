## 📘 Documentazione Concettuale – Funzione `script.fn_colonne_audit`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_tecniche](/dbzero/script/funzioni/fn_colonne_tecniche) — le colonne che il database riscrive a ogni salvataggio, da cui questa parte
> * [config.fn_pannello_colonne_scrivibili](/dbzero/config/funzioni/fn_pannello_colonne_scrivibili) — le colonne che il pannello generico lascia scrivere
> * [dbops.fn_seed_primo_impianto_argomenti](/dbzero/dbops/funzioni/fn_seed_primo_impianto_argomenti) — gli argomenti del seed di primo impianto: le colonne libere, che nessun elenco nomina
>
> Guide:
>
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — i campi di audit standard

---

### 🎯 Scopo Principale

`script.fn_colonne_audit` dice quali sono le colonne di audit, che il database scrive e l'utente mai: le tecniche di
`script.fn_colonne_tecniche` più `data_insert` e `user_insert`.

La legge chi deve elencare le colonne che un'interfaccia, un verbo o un seed possono scrivere: le esclude, e vi aggiunge le
proprie (l'id, i metadati).

---

### La domanda: «quali colonne l'utente non scrive?»

Non è la stessa domanda di «la riga è cambiata?». Per decidere se una riga è cambiata le colonne da lasciar fuori sono le
sole tecniche: `data_insert` e `user_insert` non le riscrive nessun trigger, e un loro cambio è un cambio vero. Per
decidere che cosa offrire a chi scrive, invece, anche le colonne della nascita sono del database.

L'elenco delle tecniche non è ripetuto: questa funzione lo legge da `script.fn_colonne_tecniche` e aggiunge le due della
nascita.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/script/test-colonne-tecniche-e-audit-v1.sql` — le colonne di audit sono le tecniche più `data_insert` e
  `user_insert`, nient'altro (3), e la funzione dipende da `script.fn_colonne_tecniche` (4).

---

### Note di migrazione

* 2026-11-29 — nasce insieme a `script.fn_colonne_tecniche`, al posto delle copie scritte a mano.

---

{% include-markdown "signature-core.md" %}
