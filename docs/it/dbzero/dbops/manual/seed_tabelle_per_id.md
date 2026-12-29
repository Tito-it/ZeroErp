## 📘 Documentazione Concettuale – Tabella `dbops.seed_tabelle_per_id`

> **Ultimo aggiornamento**: 29 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [dbops.fn_tabelle_id_riservato](/dbzero/dbops/funzioni/fn_tabelle_id_riservato) — legge questo registro e rende sequenza e soglia di ogni tabella
>
> Approfondimento tabelle:
>
> * [dbops.automazione_seed_primo_impianto](/dbzero/dbops/tabelle/automazione_seed_primo_impianto) — l'altro registro dei seed: lì le righe che l'azienda ha modificato, qui i numeri delle righe
>
> Guide:
>
> * [Configurazione iniziale e aggiornamenti](/guide/configurazione-iniziale-e-aggiornamenti) — la regola raccontata a chi usa il programma
> * [Linee guida SQL §11.2](/linee-guida-sql) — la regola per chi aggiunge un seed

---

### 🎯 Scopo Principale

L'elenco delle tabelle che il programma semina da un CSV **con l'`id` scritto**. In queste
tabelle l'`id` è diviso in due intervalli:

| Intervallo | Di chi è | Da dove viene il numero |
| --- | --- | --- |
| sotto la soglia | del programma | dall'`id` scritto nel CSV di seed |
| dalla soglia in su | dell'installazione | dalla sequenza della tabella |

La soglia è 100.000; 10.000 dove l'`id` è `smallint`.

---

### ⭐ Perché serve

Il mirror di queste tabelle ritrova la riga dall'`id`. Se programma e installazione prendessero
i numeri dalla stessa fila, una riga creata dall'installazione avrebbe il primo numero libero, lo
stesso che il CSV userà per la sua prossima riga: al migrate successivo il mirror la riscriverebbe
con i valori del programma, senza errore. Con i due intervalli i numeri non si incontrano.

---

### ⭐ Perché un registro

Che un CSV porti l'`id` sta nei file, non nel catalogo del database: il database da solo non può
saperlo. Il registro dice la **causa** (il programma sceglie l'`id`). Non conta se oggi la tabella
è nel pannello di configurazione, se l'applicazione può inserirvi righe o da quale pagina: una
tabella che oggi nessuno scrive e domani sì è già coperta.

---

### Chi lo scrive e chi lo tiene allineato

* Lo scrive solo la migrazione, dal CSV `80_data/sql/dbops/seed_tabelle_per_id.csv`, con un
  mirror per chiave naturale (`schema_name`, `table_name`). Il CSV del registro non porta l'`id`:
  il registro non è fra le tabelle che elenca.
* `scripts/guardrail_forme_changeset.py`, regola `seed-id-non-iscritto`: un caricamento con l'`id`
  su una tabella non iscritta ferma il commit. La regola `csv-id-sopra-soglia` rifiuta un `id`
  del CSV dalla soglia in su.
* Una tabella ritirata esce dal CSV e, con un `DELETE` in un changeSet, dal registro: il mirror
  non cancella.

---

### ⚠️ Che cosa non fa

* Non rinumera le righe già nate sotto la soglia: restano dove sono.
* Non protegge i **valori** di una riga del programma che l'azienda ha modificato: quello è il
  seed di primo impianto ([dbops.automazione_seed_primo_impianto](/dbzero/dbops/tabelle/automazione_seed_primo_impianto)).
* Una tabella iscritta il cui `id` non ha un generatore (né identity né serial) non ha niente da
  riservare: lì nessuna riga nasce senza l'`id` scritto.

---

### Test

`db/pgtap/dbops/test-id-riservato-seed-per-id-v1.sql`: ogni riga del registro è una tabella viva
con l'`id` intero; nessuna sequenza del perimetro è sotto la soglia; una riga inserita senza `id`
nasce dalla soglia in su.
