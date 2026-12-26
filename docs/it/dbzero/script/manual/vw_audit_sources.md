## 📘 Documentazione Concettuale – Vista `script.vw_audit_sources`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [dbops.audit_sources](/dbzero/dbops/tabelle/audit_sources) — il registro delle sorgenti, da cui la vista legge
>
> Approfondimento funzioni:
>
> * [script.fn_audit_summary](/dbzero/script/funzioni/fn_audit_summary) — il diff di una versione, chiamato col codice della sorgente
>
> Guide:
>
> * [Audit e tracciabilità](/guide/audit-e-tracciabilita) — il registro delle modifiche visto dall'amministrazione

---

### 🎯 Scopo Principale

`script.vw_audit_sources` elenca le sorgenti attive del registro delle modifiche: le tabelle di storico che
l'amministrazione può consultare, ciascuna col suo codice, la chiave di traduzione dell'etichetta, l'area funzionale e il
nome della tabella di storico.

È la sede unica dell'elenco: il backend la legge per la tendina delle sorgenti e per sapere quali codici accettare, e
l'interfaccia riceve l'elenco dal backend.

---

### Il codice è l'identità, `storico_table` è il nome fisico

Il **codice** è l'identità logica della sorgente: l'interfaccia ci ordina e ci filtra, e `script.fn_audit_summary` lo
riceve come argomento. Il **nome della tabella di storico** sta in `storico_table`, ed è l'unica sede autorevole: chi
costruisce una lettura dinamica sulla tabella di storico legge questa colonna, mai il codice. I due possono coincidere,
ma una tabella di storico rinominata li separa, e un nome ricostruito dal codice si rompe senza avviso.

Il backend tiene `storico_table` per sé: non entra nella risposta della tendina, perché all'interfaccia il nome fisico
di una tabella non serve.

---

### Solo le sorgenti attive, in ordine di codice

Una sorgente spenta in `dbops.audit_sources` sparisce dalla vista, e chi la legge non deve saperne niente. La colonna
che dice quale colonna della tabella di storico porta l'id della riga resta fuori: la usa solo `script.fn_audit_summary`,
che legge il registro direttamente.

---

### ⛔ La vista si cambia solo aggiungendo in coda

La vista si ricrea con la sostituzione, non con la cancellazione: cancellarla porterebbe via i permessi concessi ai
ruoli dell'applicazione, e nessun changeSet li ri-concede. Per la stessa ragione una colonna nuova entra in coda.

---

### Test

* `db/pgtap/dbops/test-audit-sources-seed.sql` — le sorgenti del registro puntano a tabelle e colonne di storico che
  esistono, l'area funzionale sta nel vocabolario, e la vista espone esattamente codice, etichetta, area e
  `storico_table` (7).

---

### Note di migrazione

* 2026-04-29 — nasce al posto dell'elenco delle sorgenti scritto a mano nel backend e nell'interfaccia.
* 2026-09-02 — entra `storico_table`: il backend ricostruiva il nome della tabella dal codice, e la scorciatoia si era
  rotta su una tabella di storico rinominata.

---

{% include-markdown "signature-core.md" %}
