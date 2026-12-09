## 📘 Documentazione Concettuale – Funzione `dbops.fn_lucchetto_colonne_origine`

> **Ultimo aggiornamento**: 7 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.lock_columns_conditional](/dbzero/dbops/tabelle/lock_columns_conditional) — le regole di blocco che dipendono dalla riga
> * [dbops.automation_lock_columns](/dbzero/dbops/tabelle/automation_lock_columns) — le colonne bloccate sempre
>
> Approfondimento viste:
>
> * [dbops.vw_non_editable_fields](/dbzero/dbops/views/vw_non_editable_fields) — i blocchi incondizionati, letti dai trigger di lock vivi, col loro codice
>
> Approfondimento funzioni:
>
> * [dbops.fn_lucchetto_colonne](/dbzero/dbops/funzioni/fn_lucchetto_colonne) — lo stesso lucchetto come elenco di colonne: il form e le capability dei documenti
> * [script.fn_check_ordine_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_data_consegna_confermata) — la promessa di consegna, che distingue il lock vivo dalla regola
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — il trigger del lock vivo, che solleva il codice che qui si legge
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — §4.1, LOCK_COLUMNS

---

### 🎯 Scopo Principale

Il **lucchetto di colonna di una riga, con l'origine**: le colonne di una tabella che su quella
riga non si modificano, una riga per colonna e per motivo. È la sede del lucchetto:
`dbops.fn_lucchetto_colonne` ne dà il solo elenco, per chi non ha bisogno di sapere perché.

| `origine` | Da dove | `codice_errore`, `trigger_nome` |
| --- | --- | --- |
| `LOCK` | un trigger di lock vivo blocca la colonna (`dbops.vw_non_editable_fields`, `codice_interno` compreso) | il codice che il trigger solleva e il suo nome; le righe vengono nell'ordine in cui i trigger scattano |
| `REGOLA` | una regola accesa di `dbops.lock_columns_conditional` vale per la riga | vuoti: a rifiutare la modifica è il guard della tabella, col suo codice |

Una colonna ferma in tutti e due i modi dà due righe.

---

### ⭐ Perché l'origine

Per una riga sola le due origini dicono la stessa cosa: la colonna non si cambia. Diventano
diverse quando un gesto tocca **più righe insieme**. Il lock vivo ferma la colonna su ogni riga,
e il gesto si rifiuta per intero; una regola ferma una riga sola, che si può saltare e contare.
Chi decide fra i due legge l'origine qui, e non rilegge da sé il registro o la vista.

Il codice del lock vivo serve allo stesso scopo: una capability che dichiara il motivo con quel
codice dice all'operatore ciò che il database poi rifiuta, e non un codice generico.

---

### Senza una riga

Chi chiede senza una riga non ha una risposta da dare a una regola condizionale: la regola
accesa conta come bloccata, senza valutarla, e la sua riga ha origine `REGOLA`. Chi deve
ignorare le regole senza una riga (la promessa di consegna sull'ordine intero) filtra l'origine
`LOCK`.

---

### La condizione, e chi la legge

Le regole, la sicurezza della loro valutazione e il presidio delle funzioni volatili sono quelli
della pagina di `dbops.fn_lucchetto_colonne` e di `dbops.lock_columns_conditional`: la
valutazione sta qui, e la descrizione lì non cambia. La funzione è stabile, gira coi privilegi
di chi chiama e con la row level security di chi chiama. Una tabella che non esiste non dà righe.

---

### Test

* `db/pgtap/dbops/test-lucchetto-colonne-v1.sql` — l'origine sulla riga e sull'altra, la colonna
  ferma due volte, l'elenco che ne è la proiezione, le dipendenze in `pg_depend`.
* `db/pgtap/vendite/test-data-consegna-confermata-lock-vivo-v1.sql` — il codice del lock vivo
  arriva al motivo della promessa di consegna.

---

### Note di migrazione

* 2026-12-07 — nasce dal corpo di `dbops.fn_lucchetto_colonne`, con le righe al posto dell'array
  (`20261207-08`, brief-db-immutabilita-parla-per-prima §10.17, Q-IM-DC-1 (b)).

---

{% include-markdown "signature-core.md" %}
