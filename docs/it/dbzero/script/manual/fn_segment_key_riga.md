## 📘 Documentazione Concettuale – Funzione `script.fn_segment_key_riga`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — le righe di commessa, con la loro chiave
>
> Approfondimento funzioni:
>
> * [script.fn_segment_key](/dbzero/script/funzioni/fn_segment_key) — il costruttore della chiave e la sua grammatica
> * [script.fn_segment_key_sorgente](/dbzero/script/funzioni/fn_segment_key_sorgente) — legge il tipo di documento
> * [script.fn_segment_key_uid](/dbzero/script/funzioni/fn_segment_key_uid) — legge il documento
> * [vendite.fn_af_merce_per_riga](/dbzero/vendite/funzioni/fn_af_merce_per_riga) — la merce da fatturare per riga di documento
>
> Guide:
>
> * [Guida Tecnica – API Commesse (DB layer)](/guide/gestione-commesse) — il push dei documenti verso la commessa

---

### 🎯 Scopo Principale

Legge dalla chiave di una riga di commessa da quale riga di documento viene.

---

### Quando non c'è

Il risultato è assente quando la chiave non nomina una riga: i consumi, la quota fissa di un contratto, che si nomina
con l'articolo, e le righe scritte a mano. Non è un errore, è la risposta «non viene da una riga precisa».

⚠️ Il numero è l'id della riga nella tabella del **suo** documento. Da solo non basta: bolla e ordine possono avere
righe con lo stesso id. Va letto insieme alla sorgente.

---

### Test

* `db/pgtap/script/test-fn-segment-key-grammatica-v1.sql` — la riga letta dalla chiave intera e da una chiave che non ne
  ha.
* `db/pgtap/vendite/test-push-contratto-canoni-v1.sql` — la riga nelle chiavi dei canoni.

---

{% include-markdown "signature-core.md" %}
