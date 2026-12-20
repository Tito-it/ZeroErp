## 📘 Documentazione Concettuale – Trigger function `script.trgfn_config_sistema_codici_sync_gen_codice`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sistema_codici](/dbzero/config/tabelle/sistema_codici) — la tabella su cui è montato: una riga per tipo di codice
>
> Approfondimento funzioni:
>
> * [script.fn_generate_codice](/dbzero/script/funzioni/fn_generate_codice) — compone il codice, chiamata dai trigger generati
>
> Guide:
>
> * [Automazione DB](/guide/automazione-db) — §7, la generazione automatica di codici e numeri

---

### 🎯 Scopo Principale

`script.trgfn_config_sistema_codici_sync_gen_codice` tiene allineata la generazione dei codici con `config.sistema_codici`:
per ogni riga con la generazione accesa crea la sequenza della colonna da numerare, una funzione e un trigger sulla
tabella che la porta; li toglie quando la riga si spegne, si cancella o cambia bersaglio.

È montata `AFTER INSERT, UPDATE, DELETE` su `config.sistema_codici`. Funzioni e trigger generati non si scrivono a mano:
su un database costruito da zero nascono quando il seed scrive la configurazione.

---

### Che cosa genera

Per una riga con `usa_sequenza` acceso, nella tabella e nello schema che la riga indica:

* la **sequenza** `<tabella>_<colonna>_seq`, se non c'è ancora: la crea questo trigger, non `script.fn_generate_codice`,
  che la richiede già presente;
* la **funzione** `trgfn_<tabella>_gen_codice`, col suo COMMENT: quando la colonna arriva vuota (NULL o zero per una
  colonna numerica, NULL o solo spazi per una di testo) ci scrive `script.fn_generate_codice` del tipo; un valore dato da
  chi scrive resta il suo;
* il **trigger** `trg_<tabella>_a10_gen_codice_ins_upd`, `BEFORE INSERT OR UPDATE` della sola colonna numerata.

Una riga accesa senza schema, tabella o colonna, o con una colonna che non esiste, è rifiutata.

---

### Che cosa toglie

Quando la riga si cancella, spegne la generazione o cambia schema, tabella o colonna, il trigger e la funzione del
bersaglio vecchio si tolgono. La **sequenza resta**: la numerazione non riparte da capo se la generazione si riaccende.

---

### ⚠️ Che cosa oggi non copre

* **Due righe sulla stessa tabella si sovrascrivono.** Funzione e trigger generati portano nel nome la sola tabella, non
  la colonna, e `config.sistema_codici` è unica solo sul `codice_interno` e sul prefisso. Una seconda riga sulla stessa
  tabella, per un'altra colonna, riscrive la funzione e il trigger della prima; cancellarne una toglie il generatore
  anche all'altra. La regola «un generatore per tabella», col vincolo di unicità, è decisa e non ancora fatta.
* **Un bersaglio ritirato scritto nel corpo.** Ogni ramo che toglie un generatore prova anche a togliere il trigger del
  generatore di `vendite.attivita_fatturabili_lotti`, una tabella che non esiste più, qualunque sia la riga toccata.
  Oggi il tentativo fallisce in silenzio; se una tabella con quel nome rinascesse, qualunque riga spenta le toglierebbe
  il generatore.
* **Nomi solo minuscoli.** La sequenza si nomina quotando a parte schema, tabella e colonna: regge solo con nomi in
  minuscolo.

---

### Codici errore

* `E_SEQUENZA_NON_CONFIGURATA` — la riga ha la generazione accesa ma le manca lo schema, la tabella o la colonna.
* `E_QUERY_FAILED_SCHEMA_TABLE` — la colonna indicata non esiste nella tabella.

---

### Test

* `db/pgtap/config/test-sistema-codici-gen-codice.sql` — per i tipi con la generazione accesa esistono la funzione e il
  trigger generati, e la funzione chiama `script.fn_generate_codice`.
* `db/pgtap/anagrafiche/test-vettori-gen-codice.sql` — collaudo dell'automazione su un tipo: sequenza, funzione e
  trigger creati dalla riga di configurazione, codice generato all'inserimento.

---

{% include-markdown "signature-core.md" %}
