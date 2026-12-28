## 📘 Documentazione Concettuale – Funzione `script.fn_segment_key_sorgente`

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
> * [script.fn_segment_key_uid](/dbzero/script/funzioni/fn_segment_key_uid) — legge il documento
> * [script.fn_segment_key_riga](/dbzero/script/funzioni/fn_segment_key_riga) — legge la riga del documento
> * [vendite.trgfn_commesse_attivita_guard_sorgente_segment](/dbzero/vendite/funzioni/trgfn_commesse_attivita_guard_sorgente_segment) — il guard che confronta chiave e provenienza
>
> Guide:
>
> * [Guida Tecnica – API Commesse (DB layer)](/guide/gestione-commesse) — il push dei documenti verso la commessa
> * [Sorgente polimorfa — da quale documento nasce una riga](/guide/sorgente-polimorfa) — la provenienza scritta nelle colonne

---

### 🎯 Scopo Principale

Legge dalla chiave di una riga di commessa da che tipo di documento viene: il codice della sorgente, oppure `MAN` per una riga scritta a mano.

---

### ⭐ Perché dalla chiave e non dalla provenienza

La riga di commessa ha anche le colonne della provenienza, ma **rettifiche** e **oneri** per regola non ne hanno una. Una
rettifica da reso conta però nella merce della bolla da cui viene, e quel legame sta solo nella chiave.

Dove la provenienza c'è, un guard controlla che dica la stessa cosa della chiave.

---

### Test

* `db/pgtap/script/test-fn-segment-key-grammatica-v1.sql` — la sorgente letta dalle chiavi del costruttore.

---

{% include-markdown "signature-core.md" %}
