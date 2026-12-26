## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_documento_da_chiave`

> **Ultimo aggiornamento**: 21 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve, a cui passa la chiave
> * [script.fn_sorgente_chiave_id](/dbzero/script/funzioni/fn_sorgente_chiave_id) — riconosce un id in forma canonica
> * [script.fn_sorgente_chiave_uuid](/dbzero/script/funzioni/fn_sorgente_chiave_uuid) — riconosce un uuid in forma canonica
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — le chiavi in testo: dove esistono, e chi le legge

---

### 🎯 Scopo Principale

Il ponte del building block che risolve la provenienza, per le chiavi che sono **testo per
costruzione**: dal tipo e da una chiave in testo, l'id, l'uid e il numero del documento, gli stessi di
`script.fn_sorgente_documento`. La data del documento la rende solo il building block: chi ha la chiave in
testo non la chiede.

---

### Per chi ha la chiave solo in testo

Le tabelle non lo usano: scrivono la chiave nelle colonne tipizzate e leggono con il BB che risolve.
Esistono però chiavi che nascono come testo e restano tali: i nodi della lineage, la chiave del gruppo
fatturabile (costruita con l'uid del documento), il riferimento al documento d'origine di un gruppo.
Sono loro a passare di qui.

---

### Riconosce solo la forma canonica

La chiave si legge come id se è un numero in forma canonica, come uid se è un uuid in forma canonica,
con le stesse due funzioni che usa chi scrive. Poi si risolve con il BB che risolve: una riga sempre,
mai un errore.

⚠️ Una chiave scritta in un'altra forma (zeri davanti, spazi, maiuscole) **non si risolve**: la riga
torna vuota, come per un documento che non c'è. La forma la garantisce chi costruisce la chiave.

---

### Test

* `db/pgtap/script/test-sorgente-documento-e-chiave-v1.sql` — la bolla per uid e per id in testo, e
  una chiave non canonica che non si risolve.
* `db/pgtap/vendite/test-vw-dash-competenza-gruppi-riferimento-sorgente-v1.sql` — il riferimento al
  documento d'origine di un gruppo fatturabile.

---

### Note di migrazione

* 2026-11-06 — nasce insieme al BB che risolve, per le chiavi in testo che restano tali dopo il
  passaggio delle tabelle alle colonne tipizzate.

---

{% include-markdown "signature-core.md" %}
