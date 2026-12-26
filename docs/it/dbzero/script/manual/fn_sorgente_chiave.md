## 📘 Documentazione Concettuale – Funzione `script.fn_sorgente_chiave`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi: `key_selector` dice quale chiave si scrive
>
> Approfondimento funzioni:
>
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la porta dei verbi, che parte dal codice del tipo e passa di qui
> * [script.fn_sorgente_documento](/dbzero/script/funzioni/fn_sorgente_documento) — il BB che risolve, usato per tradurre e per verificare
> * [script.fn_sorgente_chiave_id](/dbzero/script/funzioni/fn_sorgente_chiave_id) — riconosce un id in forma canonica
> * [script.fn_sorgente_chiave_uuid](/dbzero/script/funzioni/fn_sorgente_chiave_uuid) — riconosce un uuid in forma canonica
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard che verifica la riga scritta
>
> Guide:
>
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza: tipo, documento, riga

---

### 🎯 Scopo Principale

Il building block che **scrive** la provenienza: da un tipo di documento e da una chiave qualsiasi del
documento, l'id o l'uid in testo, restituisce la coppia da scrivere nelle colonne `sorgente_id` e
`sorgente_uid`, con la sola chiave che il tipo dichiara.

Un verbo che genera righe da un documento non compone la coppia da sé: la chiede qui (di solito
attraverso `script.fn_sorgente_provenienza`, che parte dal codice del tipo). Così la scelta fra le
due colonne e la traduzione fra le due specie di chiave stanno in un posto solo.

---

### La chiave scritta è quella del tipo, non quella ricevuta

Ogni tipo del catalogo si cita con una chiave sola, quella del suo `key_selector`: `id` o `uid`. La
funzione risponde sempre con una sola delle due colonne valorizzata, l'altra vuota.

Chi chiama può passare l'una o l'altra specie:

* una chiave della specie giusta si verifica e si restituisce;
* un uid per un tipo citato per id si **traduce**, leggendo il documento: se la tabella del documento
  non ha la colonna `uid`, o nessun documento ha quell'uid, la traduzione fallisce;
* un id per un tipo citato per uid si traduce allo stesso modo, nell'uid del documento.

La chiave si riconosce solo in **forma canonica** (l'id come numero senza zeri davanti né spazi,
l'uuid in minuscolo con i trattini), con la stessa regola di chi poi la cerca: una chiave scritta in
un'altra forma è un errore di formato, non un documento che manca.

---

### ⛔ Solleva su tutto ciò che non è un documento esistente e visibile

È la porta di chi scrive, e una provenienza sbagliata non deve arrivare alla riga. La funzione
solleva, in quest'ordine: il tipo assente, spento o senza tabella; la chiave vuota; la chiave che non
è né un id né un uuid; l'uid che non si traduce; il documento che non esiste.

Gira come chi la chiama (`SECURITY INVOKER`): sotto la row security dei documenti, un documento che
chi scrive non vede è un documento che non esiste.

La riga e il dettaglio del documento non passano di qui: li mette il verbo, riga per riga, e li
verifica il guard unico al momento della scrittura.

---

### Codici errore

* `E_SORG_CONF` — il tipo manca, è spento, non dichiara la tabella del documento o la chiave.
* `E_SORG_KEY_MISSING` — la chiave è vuota.
* `E_SORG_FORMATO` — la chiave non è né un id né un uuid in forma canonica.
* `E_SORG_NORM_NON_RISOLTA` — un uid per un tipo citato per id che non si traduce: la tabella non ha
  l'uid, o nessun documento ha quell'uid.
* `E_SORG_NOT_FOUND` — il documento non esiste o non è visibile a chi scrive.

---

### Test

* `db/pgtap/script/test-sorgente-documento-e-chiave-v1.sql` — la coppia per un tipo a chiave id e per
  uno a chiave uid, la traduzione fra le due specie e ogni codice d'errore.

---

### Note di migrazione

* 2026-11-06 — nasce come sede unica della scelta fra `sorgente_id` e `sorgente_uid`, quando la
  provenienza passa dalla chiave in testo alle colonne tipizzate.

---

{% include-markdown "signature-core.md" %}
