## 📘 Documentazione Concettuale – Funzione `script.fn_colonne_tecniche`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_colonne_audit](/dbzero/script/funzioni/fn_colonne_audit) — le colonne che l'utente non scrive mai: le tecniche più quelle della nascita
> * [script.fn_colonne_fuori_confronto](/dbzero/script/funzioni/fn_colonne_fuori_confronto) — le tecniche più le generate di una tabella, per i confronti `BEFORE`
> * [script.trgfn_audit_data_user_generic](/dbzero/script/funzioni/trgfn_audit_data_user_generic) — il trigger che riscrive `data_update` e `user_update`
> * [script.trgfn_storico_generic](/dbzero/script/funzioni/trgfn_storico_generic) — lo storico, che non scrive una versione se cambiano solo queste
>
> Guide:
>
> * [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle) — niente versione se la riga non cambia
> * [Linee guida trigger](/linee-guida-trigger) — un `BEFORE` che confronta la riga toglie le colonne fuori dal confronto

---

### 🎯 Scopo Principale

`script.fn_colonne_tecniche` dice quali sono le colonne tecniche: quelle che il database riscrive a ogni salvataggio,
anche quando la riga resta identica (`data_update`, `user_update`, `tx_id`).

È la sede unica dell'elenco: chi confronta la riga di prima con quella nuova per decidere se è cambiata lo legge da qui,
e non lo riscrive.

---

### La domanda: «la riga è cambiata?»

Un salvataggio che riscrive la riga identica cambia comunque le tecniche: le scrivono il trigger di audit e quello del
`tx_id`. Chi deve decidere se una riga è cambiata le lascia fuori: lo storico, che non scrive una versione per un
salvataggio identico, i guard che lasciano passare una modifica che non cambia niente, la regola dei documenti che
decide che cosa si può ancora toccare.

`data_insert` e `user_insert` non sono tecniche: nessun trigger le riscrive alla modifica, e un loro cambio è un cambio
vero.

---

### Tre domande, tre funzioni

| Domanda | Funzione |
| --- | --- |
| La riga è cambiata? (confronto dopo la scrittura, o senza colonne generate) | `script.fn_colonne_tecniche` |
| La riga è cambiata, in un trigger `BEFORE`, dove le generate sono ancora vuote? | `script.fn_colonne_fuori_confronto` |
| Quali colonne l'utente non scrive mai? | `script.fn_colonne_audit` |

Le altre due leggono questa: l'elenco delle tecniche sta in un posto solo.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/script/test-colonne-tecniche-e-audit-v1.sql` — le tecniche sono esattamente le tre (2); nessuna funzione,
  fuori da qui, scrive a mano i tre nomi (5); le copie ritirate leggono la funzione (6). I due presidi leggono il corpo
  delle funzioni: fermano una copia scritta coi tre nomi, non una costruita in un altro modo.
* `db/pgtap/storico/test-audit-summary-colonne-tecniche-v1.sql` — il diff dell'audit non mostra le tecniche, e mostra
  `user_insert`.

---

### Note di migrazione

* 2026-11-29 — nasce al posto di quindici copie dell'elenco scritte a mano; alcune lasciavano fuori anche `data_insert` e
  `user_insert`, e tornano a vederle.

---

{% include-markdown "signature-core.md" %}
