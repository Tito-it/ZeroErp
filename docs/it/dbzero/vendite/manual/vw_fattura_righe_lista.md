## 📘 Documentazione Concettuale – Vista `vendite.vw_fattura_righe_lista`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — il dettaglio
> * [vendite.note_fatture](/dbzero/vendite/tabelle/note_fatture) — le note, anche quelle della testa di un kit
>
> Approfondimento viste:
>
> * [vendite.vw_fattura_righe_esposte](/dbzero/vendite/views/vw_fattura_righe_esposte) — la rappresentazione del documento, che questa vista legge e non ricalcola
> * [vendite.vw_note](/dbzero/vendite/views/vw_note) — le note di ogni documento
>
> Approfondimento funzioni:
>
> * [vendite.fn_numero_documento_fattura](/dbzero/vendite/funzioni/fn_numero_documento_fattura) — il numero parlante della fattura rettificata
> * [script.fn_riga_sezione_documento](/dbzero/script/funzioni/fn_riga_sezione_documento) — articoli prima, oneri in fondo
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento)

---

### 🎯 Scopo Principale

Le **righe di una fattura come lista**: si ordinano, si paginano e si esportano, e un kit si muove intero.

---

### ⭐ Perché non basta la vista madre

`vendite.vw_fattura_righe_esposte` è la rappresentazione del documento per ogni uscita, e ha due caratteristiche che una lista non regge:

* **la testa di un kit è sintetica**: non ha una riga propria, quindi non ha una chiave. Senza chiave non si pagina, non si espande, non si
  esporta;
* **è gerarchica**: i componenti stanno sotto la testa grazie all'ordinamento. Una lista che ordina per un'altra colonna li staccherebbe, e una
  pagina potrebbe tagliare un kit a metà.

Qui escono **solo le righe del primo livello**: righe normali, parti di una riga spezzata dal plafond, teste dei kit. I componenti **esposti** stanno
**dentro** la testa, per la riga che si espande; quelli nascosti no.

Nessun calcolo è rifatto: la regola del kit resta nella vista madre.

---

### La chiave di una riga

`riga_key` identifica ogni riga della lista. Per le righe vere è il loro id; per la testa di un kit si compone di ciò che distingue una testa
dall'altra, cioè fattura, kit, IVA, destinatario, articolo e periodo, più il nome.

⚠️ **`kit_key` non identifica la riga.** È valorizzata solo sulle teste, ed è la chiave a cui si agganciano le note del kit. Lo stesso kit su due periodi
o due aliquote sono due teste con la stessa `kit_key`, e le note vanno su ognuna.

---

### ⚠️ La somma della colonna importo non è il totale

Sulla testa di un kit l'importo è la somma dei componenti **non** valorizzati, ed è vuoto se sono tutti valorizzati. L'importo dei valorizzati sta
dentro i componenti. Il totale del documento si legge dalla testata.

---

### L'ordine del documento

Sezione del documento, ordinamento, numero di riga, chiave. La sezione mette **gli oneri in fondo**, a video e in stampa, con la stessa regola di
preventivo, ordine e bolla. La vista non ordina da sé: lo fa chi la legge.

⚠️ Le due parti di una riga spezzata dal plafond sono righe vere: ordinando per importo possono separarsi.

Una riga è un **onere** quando il suo articolo è un articolo-onere (trasporto, urgenza), da qualunque strada sia arrivata. Vale anche per la
rettifica di un onere.

---

### Il periodo da mostrare

`periodo_dal` e `periodo_al` sono valorizzati solo quando la riga ha un periodo da stampare, e restano vuoti sulle righe puntuali. Le date di
competenza invece ci sono sempre: mostrarle darebbe una data anche dove il documento non stampa nessun periodo. La regola su quando c'è un
periodo è della vista madre.

---

### La nota di credito

Una riga che corregge porta la riga e la fattura corrette, col numero **parlante** del documento e non il contatore.

---

### ⚠️ Che cosa oggi non copre

* **L'aliquota mostrata è quella del catalogo di oggi**, non quella congelata sulla riga. Dopo un cambio di aliquota, o con un'eccezione per lo stato
  di chi emette, la percentuale può non essere quella applicata. Quella giusta sta in `vendite.fatture_righe.aliquota_iva` e sul riepilogo
  IVA (FA-2).
* **Il tipo di movimento è quello di una sola attività.** Una riga può aggregarne più d'una: la vista prende la prima per id, e non dice se le altre
  sono diverse. Sulla testa di un kit è vuoto (FA-8).

---

### Test

* `db/pgtap/vendite/test-vw-fattura-righe-lista-v1.sql` — la chiave, i componenti, la fattura rettificata.
* `db/pgtap/vendite/test-onere-batch-e-sezione-documento-v1.sql` — gli oneri in fondo.
* `db/pgtap/vendite/test-righe-catena-kit-v1.sql` — la chiave del kit e le sue note.

---

### Note di migrazione

* 2026-09-28 — nasce la vista (brief-db-liste-righe-documento).
* 2026-10-01 — i componenti portano modo, prezzo, sconto e importo: da allora la somma della colonna non è il totale.
* 2026-10-03 — arrivano le due date del periodo da mostrare.
* 2026-11-03 — arrivano tipo di movimento, onere e sezione del documento.
* 2026-12-10 — arriva la chiave del kit, per le note.

---

{% include-markdown "signature-core.md" %}
