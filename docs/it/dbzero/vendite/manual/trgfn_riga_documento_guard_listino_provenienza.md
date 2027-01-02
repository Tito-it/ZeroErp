## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_riga_documento_guard_listino_provenienza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — la riga di listino citata
> * [vendite.listini_versioni](/dbzero/vendite/tabelle/listini_versioni) — la versione citata
>
> Approfondimento funzioni:
>
> * [vendite.fn_check_listino_provenienza_emittente](/dbzero/vendite/funzioni/fn_check_listino_provenienza_emittente) — la regola
> * [vendite.fn_riga_documento_emittente](/dbzero/vendite/funzioni/fn_riga_documento_emittente) — l'azienda del documento di una riga
> * [vendite.fn_provenienza_prezzo_coerente](/dbzero/vendite/funzioni/fn_provenienza_prezzo_coerente) — la coerenza dentro la riga
> * [vendite.trgfn_attivita_guard_listino_riga](/dbzero/vendite/funzioni/trgfn_attivita_guard_listino_riga) — il guard gemello di commesse e attività fatturabili
>
> Guide:
>
> * [Gestione listini](/guide/gestione-listini) — la provenienza del prezzo sulle righe

---

### 🎯 Scopo Principale

Rifiuta una riga di documento che cita, per il suo prezzo, un listino che non può citare: di un altro articolo, di un'altra azienda o in
bozza.

Non decide niente da sé: trova l'azienda del documento, chiede alla regola (`vendite.fn_check_listino_provenienza_emittente`) e solleva il
primo motivo.

---

### Dove è montata

Dopo l'inserimento e la modifica, su righe e componenti di preventivi, ordini, contratti, DDT e offerte. Sulle righe l'articolo è quello della
riga, sui componenti è il componente; l'unità è quella **operativa**. Una tabella che non conosce la ferma la funzione che cerca l'azienda.

---

### Quando giudica

Solo se la riga cita una versione o una riga di listino. In modifica, solo se cambia uno dei valori giudicati: la riga o la versione di
listino, l'articolo, l'unità operativa, il documento. Un documento già scritto non si rifiuta per una modifica che non c'entra.

---

### ⭐ Perché l'errore dice poco

Il listino citato può essere di un'azienda che chi scrive non vede. Per questo le frasi sull'azienda e sulla bozza non nominano né listino né
versione; gli identificativi restano nel contesto dell'errore.

---

### Codici errore

* `E_ATTIVITA_LISTINO_RIGA_INCOERENTE` — la riga di listino non c'è, o non è dello stesso articolo, della stessa unità o della versione citata.
* `E_ATTIVITA_LISTINO_EMITTENTE_DIVERSO` — il listino è di un'altra azienda.
* `E_ATTIVITA_LISTINO_VERSIONE_BOZZA` — la versione è in bozza.

I nomi dicono «attività» perché la regola è nata sulle righe di commessa: sono gli stessi codici.

---

### Test

* `db/pgtap/vendite/test-provenienza-prezzo-riga-documento-v1.sql` — i tre rifiuti, la provenienza giusta che passa, il montaggio sulle dieci
  tabelle.
* `db/pgtap/vendite/test-preventivi-righe-componenti-v1.sql` — i componenti del preventivo.

---

### Note di migrazione

* 2026-11-13 — nasce insieme alle colonne della provenienza sulle righe dei documenti.

---

{% include-markdown "signature-core.md" %}
