## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_commesse_attivita_guard_tipo_doc_emittibile`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — la tabella su cui è montato
> * [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — i tipi di documento fiscale
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il tipo predefinito di ogni documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — riempie il tipo predefinito
> * [vendite.fn_list_emittibili_lane](/dbzero/vendite/funzioni/fn_list_emittibili_lane) — raggruppa per tipo di documento
> * [vendite.trgfn_commesse_guard_transizione](/dbzero/vendite/funzioni/trgfn_commesse_guard_transizione) — il controllo sulla testata

---

### 🎯 Scopo Principale

Una riga di commessa approvata e non ancora emessa deve avere il tipo di documento fiscale. Il guard rifiuta la scrittura che la
lascerebbe senza.

---

### Perché proprio in quello stato

Un lotto lavora un tipo di documento. Una riga emittibile senza tipo non cadrebbe in nessuna corsia, e **nessun altro processo la
ripescherebbe**: fatturato perso in silenzio. Il guard sposta l'errore sulla creazione o sull'approvazione, dove si vede e si corregge.

Negli altri stati (bozza, emessa, annullata) il tipo può mancare.

---

### Vale per ogni riga, da ogni strada

Scatta quando la riga nasce, e quando cambia l'approvazione, l'emissione o il tipo di documento. Non basta che **una** riga della
commessa sia a posto: ogni riga che diventa emittibile deve avere il suo tipo, chiunque la scriva.

Si incatena col controllo della testata: una riga senza tipo non si può approvare, e una commessa senza righe approvate non diventa pronta.

---

### Il vincolo è la rete, il guard è la voce

La stessa regola è anche un vincolo della tabella, validato su tutte le righe (`chk_commesse_attivita_tipo_doc_emittibile`). Il guard
serve a dire la ragione in parole. Scatta prima della scrittura proprio per questo: i vincoli si controllano dopo i trigger che vengono
prima e prima di quelli che vengono dopo, e un guard che scattasse dopo arriverebbe sempre secondo.

---

### Codici errore

* `E_COMMESSA_ATTIVITA_TIPO_DOC_OBBLIGATORIO` — la riga è approvata e da emettere, e non ha il tipo di documento fiscale.

---

### Test

* `db/pgtap/vendite/test-guard-tipo-doc-emittibile-v1.sql` — la riga rifiutata nei diversi passaggi, gli altri stati ammessi.

---

### Note di migrazione

* 2026-06-19 — nasce.
* 2026-08-15 — il vincolo gemello si valida sulle righe che c'erano già.

---

{% include-markdown "signature-core.md" %}
