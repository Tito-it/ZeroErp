## 📘 Documentazione Concettuale – Funzione `vendite.fn_documento_righe_eccezione`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti_righe](/dbzero/vendite/tabelle/contratti_righe) — le righe del contratto
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — quelle dell'offerta
>
> Approfondimento funzioni:
>
> * [vendite.fn_documento_righe_preview](/dbzero/vendite/funzioni/fn_documento_righe_preview) — la lista delle righe, che la legge

---

### 🎯 Scopo Principale

Dà le righe scritte su un contratto o su un'offerta, con le stesse colonne per tutti e due: i prezzi forzati, le esclusioni, le adesioni e le
aggiunte al listino.

Stanno in due tabelle gemelle, una per documento. Con questa funzione chi legge le righe sceglie la tabella in un punto solo.

---

### Che cosa dà, e che cosa lascia a chi legge

* Il documento si nomina col codice della sua sorgente: `CONTRATTO` o `OFFERTA_COMMERCIALE`. Ogni altro valore è un errore di chi chiama.
* Dà **tutte** le righe, attive e spente: il filtro lo decide chi legge.
* Legge con la visibilità di chi chiede: un documento fuori perimetro non ha righe.

---

### Codici errore

* `E_DOC_TIPO_NON_GESTITO` — il documento non è un contratto né un'offerta.

---

### Test

* `db/pgtap/vendite/test-grammatica-eccezioni-codice-sorgente-v1.sql` — il codice con cui si nomina il documento.

---

{% include-markdown "signature-core.md" %}
