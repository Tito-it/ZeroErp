## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_listino_operativo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — la testata del contratto
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — la testata dell'offerta
>
> Approfondimento funzioni:
>
> * [vendite.fn_listino_versione_operativa](/dbzero/vendite/funzioni/fn_listino_versione_operativa) — la regola, sui valori della testata
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — la lista delle righe del documento
> * [vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse) — le righe espanse dell'offerta
> * [script.fn_articolo_riga_contesto](/dbzero/script/funzioni/fn_articolo_riga_contesto) — quali articoli sono nel listino del documento
> * [script.trgfn_righe_default_periodicita_da_listino](/dbzero/script/funzioni/trgfn_righe_default_periodicita_da_listino) — la periodicità proposta a una riga
> * [script.fn_check_esclusione_articolo_documento](/dbzero/script/funzioni/fn_check_esclusione_articolo_documento) — l'esclusione di un articolo del listino
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — il contratto segue il listino, salvo i prezzi bloccati

---

### 🎯 Scopo Principale

Dice quale versione del listino governa adesso le righe di un contratto o di un'offerta, partendo dal solo documento.

Restituisce anche la variazione globale della testata (tipo e valore), che serve a chi calcola i prezzi del listino su quelle righe.

---

### La risposta

1. Se il documento ha una versione **fissata** (il contratto a prezzi bloccati, l'offerta emessa), è quella, anche se nel frattempo è
   finita.
2. Altrimenti, se ha un listino, è la versione **in vigore** oggi. Per un contratto che deve ancora cominciare è quella in vigore il suo
   primo giorno. Una bozza non conta.
3. Senza listino, che solo un contratto può non avere, nessuna versione.

La regola non è scritta qui: la dice `vendite.fn_listino_versione_operativa`, la stessa che usano l'emissione dell'offerta e l'attivazione
del contratto. Questa funzione legge la testata e gliela passa.

---

### ⚠️ Non è la versione di un addebito

Serve a comporre il documento e a mostrarne le righe. Il prezzo di ciò che un contratto addebita si chiede alla data dell'addebito, con
[vendite.fn_listino_versione_alla_data](/dbzero/vendite/funzioni/fn_listino_versione_alla_data).

---

### Come si indica il documento

Col codice della sorgente in `config.sorgenti`: `CONTRATTO` o `OFFERTA_COMMERCIALE`. Un altro valore è un errore di chi chiama.

Un documento che non c'è, o che chi chiede non vede, non dà nessuna riga: la funzione legge col perimetro di chi la chiama.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il tipo di documento non è uno dei due.

---

### Test

* `db/pgtap/vendite/test-listino-versione-in-vigore-v1.sql` — la versione operativa viene dalla sede unica.
* `db/pgtap/vendite/test-grammatica-eccezioni-codice-sorgente-v1.sql` — il documento si indica col codice della sorgente.
* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — le regole delle righe che la leggono.

---

### Note di migrazione

* 2026-10-04 — nasce: la stessa domanda era scritta in quattro funzioni, e portare le regole del contratto sull'offerta le avrebbe
  raddoppiate.

---

{% include-markdown "signature-core.md" %}
