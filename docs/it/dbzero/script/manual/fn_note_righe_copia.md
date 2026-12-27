## 📘 Documentazione Concettuale – Funzione `script.fn_note_righe_copia`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — le note dei documenti di vendita
>
> Approfondimento funzioni:
>
> * [vendite.fn_push_preventivo_a_ordine](/dbzero/vendite/funzioni/fn_push_preventivo_a_ordine) — dal preventivo all'ordine
> * [vendite.fn_genera_ordine_da_offerta](/dbzero/vendite/funzioni/fn_genera_ordine_da_offerta) — dall'offerta all'ordine
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — dall'ordine alla bolla
> * [vendite.fn_emit_attivita_fatturabili_da_commessa](/dbzero/vendite/funzioni/fn_emit_attivita_fatturabili_da_commessa) — l'emissione delle attività
> * [vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_note_alla_riga_fattura) — dalle attività alla riga di fattura
>
> Guide:
>
> * [Le righe del documento di vendita](/guide/righe-del-documento#il-viaggio-delle-note-di-riga) — il viaggio delle note di riga

---

### 🎯 Scopo Principale

Copia le note di riga da un documento a quello che ne nasce, così ciò che è stato scritto su una riga la segue fino alla fattura.

La chiamano tutte le funzioni che generano un documento da un altro: le revisioni di preventivo e offerta, l'ordine, la
bolla, la riconsegna, le attività fatturabili e la fattura.

---

### Che cosa viaggia

Il testo, la posizione sopra o sotto la riga, la scelta di stamparla, lo stile e la lingua. Le note copiate si mettono
**dopo** quelle che la riga di arrivo ha già, nell'ordine che avevano.

Le note di **testata** non viaggiano: parlano di quel documento, non della merce.

---

### «Una volta sola»

Una riga di fattura può raccogliere più attività, e ognuna porta la stessa nota. Con questa scelta una nota uguale, nella
stessa posizione, si scrive una volta. Le altre generazioni non la usano: lì ogni riga ha la sua, e si copia tutto.

---

### ⭐ Il kit in fattura non ha una riga d'origine

In commessa e in fattura un kit è fatto dei suoi pezzi, e la nota scritta sul kit non è di nessun pezzo. Viaggia quindi
agganciata al **kit** e non a una riga, e in fattura si lega alla testa del kit con la sua chiave.

---

### Copia coi diritti di chi chiama

Valgono le policy e i guard delle note, compreso il lucchetto fuori dalla bozza. La funzione non apre nessuna porta.

---

### Codici errore

* `E_DBOPS_CHIAMATA_NON_VALIDA`: le righe di partenza e di arrivo non si corrispondono, manca un argomento, o il kit è
  nominato senza agganciare la nota al kit.

---

### Test

* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — le note lungo la catena di vendita, e chi chiama la copia.
* `db/pgtap/vendite/test-righe-catena-kit-v1.sql` — le note del kit fino alla fattura.

---

{% include-markdown "signature-core.md" %}
