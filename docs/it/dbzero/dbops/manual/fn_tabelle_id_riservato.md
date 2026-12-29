## 📘 Documentazione Concettuale – Funzione `dbops.fn_tabelle_id_riservato`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.seed_tabelle_per_id](/dbzero/dbops/tabelle/seed_tabelle_per_id) — il registro che la funzione legge, e la regola dei due intervalli
>
> Guide:
>
> * [Linee guida SQL §11.2](/linee-guida-sql) — la regola per chi aggiunge un seed

---

### 🎯 Scopo Principale

Il punto unico in cui stanno il perimetro e la soglia della regola «i numeri bassi dell'`id`
sono del programma, quelli alti dell'installazione». La leggono il passo di fine migrazione che
porta le sequenze alla soglia e il pgTAP che lo presidia: nessuno dei due ricopia l'elenco delle
tabelle né i due numeri.

---

### Che cosa restituisce

Una riga per tabella iscritta a `dbops.seed_tabelle_per_id` che esiste e ha la colonna `id`
intera.

| Colonna | Significato |
| --- | --- |
| `schema_tabella`, `nome_tabella` | la tabella |
| `sequenza` | il nome qualificato della sequenza dell'`id`; `NULL` se l'`id` non ha un generatore |
| `primo_id_installazione` | il primo numero che una riga creata dall'installazione può prendere: 100.000, oppure 10.000 dove l'`id` è `smallint` |

Una tabella iscritta che non esiste più, o il cui `id` non è intero, non esce: il pgTAP la
segnala confrontando il registro con ciò che la funzione rende.

---

### ⚠️ `sequenza` NULL

Vuol dire che in quella tabella nessuna riga nasce senza l'`id` scritto: non c'è niente da
riservare, e il passo di fine migrazione la salta. È lo stato di alcuni registri che scrive solo
la migrazione. È invece un difetto dove il pannello di configurazione accetta righe nuove, perché
lì una riga non potrebbe nascere: il pgTAP lo controlla.

---

### ⚠️ Le soglie stanno in due posti

Gli stessi due numeri stanno in `scripts/guardrail_forme_changeset.py` (regola
`csv-id-sopra-soglia`), che lavora sui file e non ha un database da interrogare. Chi cambia una
soglia la cambia in tutti e due.

---

### Il passo di fine migrazione

Gira a ogni migrate, dopo il riallineamento delle sequenze al massimo `id` presente. Porta ogni
sequenza del perimetro a «soglia − 1 già distribuito», così il numero successivo è la soglia. Va
solo in avanti: una sequenza già oltre non si tocca.

---

### Test

`db/pgtap/dbops/test-id-riservato-seed-per-id-v1.sql`.
