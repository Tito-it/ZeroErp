## 📘 Documentazione Concettuale – Tabella `vendite.note_offerte_commerciali`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella madre, con le regole comuni a tutte le note
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — l'offerta
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — l'eccezione a cui una nota può stare
>
> Approfondimento funzioni:
>
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — la copia delle note di riga

---

### 🎯 Scopo Principale

Le note di un'offerta commerciale, sulla testata o su una singola eccezione. È la partizione `OFFERTA_COMMERCIALE` di `vendite.note`: la struttura e la stampa sono descritte nella pagina della tabella madre.

---

### Dove può stare una nota

Lo dice `anchor_tipo`:

| `anchor_tipo` | Riga indicata | Posizioni |
| --- | --- | --- |
| `DOCUMENTO` | no | `HEADER`, `SEZIONE`, `FOOTER` |
| `RIGA` | sì, un'eccezione dell'offerta | `BEFORE`, `AFTER` |

Una nota non si scrive su un'eccezione spenta. Un'eccezione con note non si spegne.

---

### Il ciclo di vita

Le note se ne vanno con l'offerta, e quelle di riga con la loro eccezione.

Fuori bozza le note che escono **in stampa** sono ferme (`E_NOTA_DOC_NON_BOZZA`), perché il cliente ha già ricevuto il documento; quelle interne si scrivono ancora.

---

### Dove vanno

* **Nella revisione**: le note di riga. Quelle di testata restano alla revisione di partenza.
* **Nell'ordine** generato dall'offerta: le note di riga.
* **Nel contratto** generato dall'offerta: nessuna.

---

### Test

* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — le note di riga nell'ordine.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — il lucchetto sulle note in stampa.
* `db/pgtap/rls/test-rls-offerte-satelliti.sql` — il perimetro.

---

### Note di migrazione

* 2026-10-25 — la partizione prende il codice del documento, `OFFERTA_COMMERCIALE`; prima era `OFFERTA`, perché il nome lungo non ci stava (brief-db-grammatica-unica-documenti).

---

{% include-markdown "signature-core.md" %}
