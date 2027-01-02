## 📘 Documentazione Concettuale – Tabella `vendite.note_fatture`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.note](/dbzero/vendite/tabelle/note) — la tabella madre: ancore, posizioni, stampa
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) · [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — a che cosa si attaccano
> * [vendite.note_attivita_fatturabili](/dbzero/vendite/tabelle/note_attivita_fatturabili) — da dove vengono le note di riga e di kit
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_note_fatture_guard_riga_dalla_generazione](/dbzero/vendite/funzioni/trgfn_note_fatture_guard_riga_dalla_generazione) — le note di riga e di kit non si scrivono a mano
> * [vendite.trgfn_attivita_fatturabili_note_alla_riga_fattura](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_note_alla_riga_fattura) — le copia dall'attività
> * [vendite.trgfn_fattura_satellite_guard_congelamento](/dbzero/vendite/funzioni/trgfn_fattura_satellite_guard_congelamento) — ferma le note da stampare
>
> Guide:
>
> * [Le righe del documento](/guide/righe-del-documento) — le note di riga lungo la catena dei documenti

---

### 🎯 Scopo Principale

Le **note della fattura**: la partizione di `vendite.note` per il tipo `FATTURA`. Ancore, posizioni e stampa sono quelle comuni, spiegate nella
pagina della tabella madre.

---

### Tre ancore, due modi di nascere

* **Di testata**: le scrive l'operatore.
* **Di riga**: di una riga della fattura.
* **Di kit**: della testa di un kit, che in fattura non ha una riga sua. La dice `target_kit_key`, la stessa chiave delle righe dei pezzi.

⛔ **Le note di riga e di kit le scrive solo la generazione**, che le copia dall'attività fatturabile quando l'attività si lega alla riga. Più
attività nella stessa riga con la stessa nota la portano una volta sola. A mano non si aggiungono, non si cambiano e non si tolgono, e una
nota di testata non diventa di riga né viceversa (`E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`).

Le toglie anche la pulizia delle fatture di un lotto, dalla porta del reset.

⭐ La chiave del kit non ha una chiave esterna, perché non è unica sulle righe: che sia di un kit di **quella** fattura lo verifica il guard.

---

### 🔒 Dopo il congelamento

Le note **da stampare** sono ferme come il resto del documento (`E_FATTURA_NOTA_CONGELATA`). Quelle **interne** no: una nota di testata interna si
aggiunge, si cambia e si toglie anche dopo, ma non diventa da stampare.

---

### Test

* `db/pgtap/vendite/test-note-riga-fattura-dalla-generazione-v1.sql` — la copia dalla generazione e il divieto di scriverle a mano.
* `db/pgtap/vendite/test-righe-catena-kit-v1.sql` — le note del kit.
* `db/pgtap/vendite/test-note-lock-in-stampa-v1.sql` — note da stampare e note interne dopo il congelamento.

---

{% include-markdown "signature-core.md" %}
