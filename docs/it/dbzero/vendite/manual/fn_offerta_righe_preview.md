## 📘 Documentazione Concettuale – Funzione `vendite.fn_offerta_righe_preview`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — le eccezioni dell'offerta
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — il corpo comune, con la regola
> * [vendite.fn_contratto_righe_preview](/dbzero/vendite/funzioni/fn_contratto_righe_preview) — la gemella del contratto
> * [vendite.fn_offerta_righe_espanse](/dbzero/vendite/funzioni/fn_offerta_righe_espanse) — le righe da portare in un ordine: un'altra domanda
>
> Guide:
>
> * [Gestione offerte commerciali](/guide/gestione-offerte-commerciali) — le eccezioni dell'offerta

---

### 🎯 Scopo Principale

Le righe di un'offerta come le vede l'operatore nel drawer, con i verbi che il database ammette su ciascuna.

È un ingresso di una riga: il corpo è `vendite.fn_documento_righe_preview`, chiamato per il documento `OFFERTA_COMMERCIALE`, e vale anche per il contratto. Le colonne, le
origini e i verbi sono quelli descritti nella pagina gemella del contratto.

---

### Che cosa mostra

Prima gli articoli del listino, con sopra i prezzi forzati, le adesioni e le esclusioni; poi le aggiunte fuori listino. Un articolo escluso **resta in elenco**, senza prezzo, col
solo verbo per ripristinarlo.

Un'offerta che non c'è, o che chi chiama non vede, dà un elenco vuoto.

---

### ⭐ I verbi li dice il database

Ogni riga porta l'elenco di ciò che ci si può fare, e il motivo per cui «Escludi» è spento. Il drawer li mostra e non li deduce: altrimenti la regola starebbe in due posti.

---

### ⚠️ Non è la lista per l'ordine

`vendite.fn_offerta_righe_espanse` risponde a un'altra domanda, quali righe porterebbe un ordine: lì le esclusioni sono tolte e ogni riga ha una quantità.

---

### Test

* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` — righe, verbi ed esclusioni dell'offerta.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — la lista gemella di quella del contratto.

---

### Note di migrazione

* 2026-10-04 — nasce: prima il drawer leggeva la tabella delle eccezioni e deduceva i verbi da sé (brief-db-righe-esclusione-solo-non-si-vende).
* 2026-10-31 — arrivano la periodicità e la generazione del canone (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
