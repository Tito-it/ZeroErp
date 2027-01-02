## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_fatture_guard_registro_emittente`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la tabella su cui è montato
> * [vendite.registri_fatturazione](/dbzero/vendite/tabelle/registri_fatturazione) — il registro, con la sua azienda
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_registro_id](/dbzero/vendite/funzioni/fn_get_registro_id) — chi sceglie il registro di una fattura
> * [vendite.fn_get_next_progressivo](/dbzero/vendite/funzioni/fn_get_next_progressivo) — il motore che numera su quel registro
>
> Guide:
>
> * [Numerazione dei documenti e codici automatici](/guide/numerazione-documenti-e-codici) — «Ogni azienda ha la sua numerazione»

---

### 🎯 Scopo Principale

Impedisce che una fattura stia su un registro che non è della sua azienda.

---

### ⚠️ Il difetto che ferma è muto

Due aziende sullo stesso registro **non producono numeri doppi**: il contatore è uno solo, i numeri escono tutti diversi,
e l'unicità non ha niente da respingere.

⛔ Si rompe l'**attribuzione**: due partite IVA pescano dalla stessa serie, e nessuna delle due ha una progressione
propria. Nessun errore lo direbbe, ed è la ragione per cui serve un controllo apposta.

---

### ⭐ Un controllo, non un vincolo di tabella

Un vincolo si verificherebbe su tutte le fatture, comprese quelle storiche. E ripuntare una fattura già numerata non è una
correzione: le cambia il sezionale, cioè l'identità del suo numero. Il controllo presidia ciò che si scrive e lascia stare
la storia.

---

### Scatta solo quando serve

Alla nascita della fattura, e quando si toccano registro o azienda. Non a ogni modifica: un passaggio di stato su una
fattura storica non più coerente fallirebbe, con un errore che parla di due colonne che nessuno stava toccando.

---

### Tace su ciò che non è suo

Se il registro non esiste non dice niente, e lascia parlare la chiave esterna. Un controllo che diagnostica anche i
problemi degli altri produce due messaggi per un difetto solo.

---

### Codici errore

* `E_FATTURA_REGISTRO_EMITTENTE_INCOERENTE` — il registro è di un'altra azienda. È un errore tecnico: il registro non lo
  sceglie una persona, lo risolve il programma. La frase nomina il documento, il codice del registro e l'azienda, e non
  c'è nessun campo da accendere né un documento da aprire.

---

### Test

* `db/pgtap/vendite/test-fatture-guard-registro-emittente.sql` — il registro proprio passa, quello di un'altra azienda no,
  né alla nascita né con una modifica.

---

### Note di migrazione

* 2026-08-30 — nasce insieme all'obbligo dell'azienda sul registro: prima esistevano registri senza azienda.

---

{% include-markdown "signature-core.md" %}
