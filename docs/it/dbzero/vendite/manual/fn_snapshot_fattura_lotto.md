## 📘 Documentazione Concettuale – Funzione `vendite.fn_snapshot_fattura_lotto`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto
> * [vendite.fatture_log](/dbzero/vendite/tabelle/fatture_log) — dove si marca la fattura fallita
> * [vendite.fatture_indirizzi](/dbzero/vendite/tabelle/fatture_indirizzi) — gli indirizzi fotografati
>
> Approfondimento funzioni:
>
> * [vendite.fn_snapshot_indirizzi_fattura](/dbzero/vendite/funzioni/fn_snapshot_indirizzi_fattura) · [vendite.fn_snapshot_intestazione_fattura](/dbzero/vendite/funzioni/fn_snapshot_intestazione_fattura) — le due fotografie, per una fattura
> * [vendite.fn_fatture_cliente_da_risolvere](/dbzero/vendite/funzioni/fn_fatture_cliente_da_risolvere) — le fatture del cliente scartate o in correzione
> * [vendite.fn_assign_numero_fattura](/dbzero/vendite/funzioni/fn_assign_numero_fattura) — ritira l'avviso quando dà il numero
> * [vendite.fn_genera_scadenze_lotto](/dbzero/vendite/funzioni/fn_genera_scadenze_lotto) — costruita su questo modello

---

### 🎯 Scopo Principale

Fotografa su tutte le fatture lavorabili di un lotto gli indirizzi e l'intestazione fiscale, senza che una fattura
definitiva o difettosa fermi le altre.

È il task `snapshot_indirizzi_lotto` dello step **DRAFT**.

---

### 📛 Il nome della funzione e quello del task sono due cose

Il task si chiama ancora `snapshot_indirizzi_lotto`, anche se scrive pure l'intestazione. È il nome del *passo*: vive nella
configurazione della pipeline, e cambiarlo costa una migrazione di dati. Il nome della funzione può cambiare, quello del
task è l'identità **stabile**.

---

### ⛔ Le proprie segnalazioni si riconoscono dal task

Quando una fattura che era fallita riesce, la funzione ritira la propria critica. La riconosce dal **task** scritto nel
`meta`, non dal nome della funzione. Col nome, dopo ogni rinomina il passo non riconoscerebbe più le proprie bandiere e
**smetterebbe di abbassarle**: senza errori, solo fatture che restano marcate per sempre.

Non tocca mai le segnalazioni altrui.

---

### Filtra prima di scrivere

Le fatture **congelate** non si toccano nemmeno: la loro fotografia è quella definitiva. Il confine lo dice il vocabolario
degli stati (`congela_fiscale`), non un elenco scritto qui.

⚠️ «Salta» non è «lascia indietro». Una fattura definitiva **non ha lavoro da fare**: il giro non è fallito, le altre
ricevono il loro lavoro completo, e la traccia è una riga **informativa** nel giornale del lotto. Una critica
fermerebbe il lotto, cioè proprio ciò che si vuole evitare.

---

### Il fallimento di una non uccide il giro

Le due fotografie di una fattura riescono o cadono **insieme**. Se cadono, la fattura riceve una critica col codice
dell'errore, e le altre proseguono: i clienti incompleti si vedono **tutti in una volta**, invece di uno per esecuzione.

Si raccolgono solo gli errori **di dominio**: un guasto di sistema deve continuare a salire.

---

### L'avviso sul cliente con una fattura da risolvere

A fine giro, sulle fatture senza numero, nasce l'avviso `W_FATTURA_CLIENTE_DA_RISOLVERE` se il cliente ha un'altra
fattura scartata dallo SDI o in correzione. Non ferma niente: la bozza nasce, e a fermarsi sarà la numerazione. L'avviso
porta le fatture da risolvere come bersaglio.

Si ritira e si riscrive a ogni giro di bozza. Se il motivo cade dopo, lo ritira `vendite.fn_assign_numero_fattura` quando
dà il numero.

---

### I sei conteggi

Fatture lavorate, indirizzi inseriti, indirizzi aggiornati, intestazioni scritte, fatture saltate, fatture fallite. Si
leggono **per nome**: aggiungerne uno non rompe chi non lo conosce. Le fallite sono contate anche fra le lavorate.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto, o numero di fatture per tornata, assenti o non positivi.

---

### Test

* `db/pgtap/vendite/test-snapshot-indirizzi-lotto-v1.sql` — la fattura difettosa che non ferma le altre, il ritiro della
  critica al rilancio.
* `db/pgtap/config/test-soglia-congelamento-sede-unica.sql` — il confine letto dal vocabolario.
* `db/pgtap/vendite/test-correzione-blocchi-v1.sql` — l'avviso sul cliente da risolvere.

---

### Note di migrazione

* 2026-07-31 — prende il posto di `fn_snapshot_indirizzi_lotto`: il nome cambia quando inizia a scrivere anche
  l'intestazione.
* 2026-12-26 — arriva l'avviso sul cliente con una fattura da risolvere.

---

{% include-markdown "signature-core.md" %}
