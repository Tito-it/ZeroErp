## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_guard_uscita_draft`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la tabella su cui è montato
> * [vendite.fatture_indirizzi](/dbzero/vendite/tabelle/fatture_indirizzi) — gli indirizzi che pretende
> * [config.tipi_indirizzi_allowed](/dbzero/config/tabelle/tipi_indirizzi_allowed) — quali indirizzi sono obbligatori
> * [config.stati_doc_fiscale](/dbzero/config/tabelle/stati_doc_fiscale) — quale stato è la bozza
>
> Approfondimento funzioni:
>
> * [script.fn_indirizzi_obbligatori_mancanti](/dbzero/script/funzioni/fn_indirizzi_obbligatori_mancanti) — il building block che interroga la matrice degli indirizzi
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) · [vendite.fn_snapshot_intestazione_fattura](/dbzero/vendite/funzioni/fn_snapshot_intestazione_fattura) — chi produce ciò che qui si verifica
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — i passi della bozza

---

### 🎯 Scopo Principale

Impedisce a una fattura di **lasciare la bozza** finché non ha ciò che il documento stampa: gli indirizzi obbligatori e
l'intestazione fiscale congelata delle due parti, con la **sede legale** di chi emette.

La bozza è lo stato marcato `iniziale` nel vocabolario `config.stati_doc_fiscale`: il guard legge la colonna, non un codice.

---

### Un codice solo, con dentro tutto ciò che manca

Il rifiuto è sempre `E_FATTURA_NON_EMETTIBILE_INCOMPLETA`: chi lo riceve rilancia comunque il passo della bozza. Il messaggio nomina
**tutte** le mancanze insieme, e il contesto le separa: indirizzi mancanti, intestazione mancante, intestazione incompleta.

---

### Gli indirizzi obbligatori sono un dato

Li dice la matrice `config.tipi_indirizzi_allowed`, per l'ambito `FATTURA`, attraverso `script.fn_indirizzi_obbligatori_mancanti`: lo
stesso building block dell'emissione di un DDT. Nessun tipo di indirizzo è scritto nel guard: renderne obbligatorio un altro è una
riga di configurazione.

---

### La sede legale di chi emette

L'intestazione congelata dell'emittente porta la sede quando l'azienda ce l'ha: si cerca sul ruolo e poi sul soggetto, come
l'indirizzo del cliente. Il guard la pretende **dentro** un'intestazione che c'è.

Il rimedio è anagrafico: inserire la sede legale dell'azienda e rieseguire il passo della bozza, che riscrive la fotografia.

---

### ⚠️ «Vuota» non vuol dire «assente»

La fotografia dell'intestazione non contiene chiavi vuote, quindi una fotografia senza dati arriva come un **oggetto vuoto**, non come
un campo vuoto. Il guard controlla perciò il tipo e il contenuto: un test sulla sola assenza la dichiarerebbe **presente**. Lo stesso
vale per la sede.

È una dipendenza reale fra due oggetti: chi facesse scrivere le chiavi vuote a `vendite.fn_snapshot_intestazione_fattura`
romperebbe questo guard.

---

### Le scelte da non ridiscutere

* **Presidia l'uscita dalla bozza, non ogni avanzamento.** Oltre la bozza il presidio è del guard di congelamento. Allargarlo
  darebbe una **seconda occasione di fallire** su un documento già emesso: trasformerebbe un errore prevenuto in un errore subito.
* **Solo in modifica.** Una fattura nasce sempre in bozza, per il trigger della nascita: alla creazione non c'è niente da fermare.
* **Lo stato annullato è esente.** Una bozza incompleta deve restare **chiudibile**: non si può costringere qualcuno a completare un
  documento solo per poterlo annullare. Oggi lo stato annullato non si applica alla fattura, e il passaggio lo ferma prima il guard di
  transizione: l'esenzione vale per il giorno in cui si applicasse.
* ⛔ **Nessuna porta di servizio**, a differenza del resto della famiglia. Il reset del lotto *rientra* nella bozza, non ne esce: una
  porta qui sarebbe un passaggio aperto sull'emissione, in cambio di nulla.

---

### Il nome ordina, e l'ordine è sostanza

Per nome scatta **dopo** il guard di transizione (`guard_stato`). Se scattasse prima, una transizione **illegale** sarebbe respinta
come «documento incompleto»: la diagnosi sbagliata su un problema diverso. Un test presidia quest'ordine.

---

### Codici errore

* `E_FATTURA_NON_EMETTIBILE_INCOMPLETA` — manca almeno un indirizzo obbligatorio, un'intestazione o la sede legale di chi emette.

---

### Test

* `db/pgtap/vendite/test-fattura-guard-uscita-draft-v1.sql` — ogni mancanza, l'oggetto vuoto, la sede, l'ordine rispetto al guard di
  transizione.
* `db/pgtap/vendite/test-stato-fiscale-dal-vocabolario-v1.sql` — la bozza letta dal vocabolario.

---

### Note di migrazione

* 2026-10-21 — l'intestazione chiede anche la sede legale di chi emette (brief-db-modelli-documento-standard).

---

{% include-markdown "signature-core.md" %}
