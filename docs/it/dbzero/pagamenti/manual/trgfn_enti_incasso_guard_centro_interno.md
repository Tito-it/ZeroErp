## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_enti_incasso_guard_centro_interno`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella su cui è montata
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — i due centri interni
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_centri_riscossione_guard_interno](/dbzero/pagamenti/funzioni/trgfn_centri_riscossione_guard_interno) — il verso opposto
> * [pagamenti.trgfn_vendite_contabili_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_guard_centro_interno) — la stessa regola sulla distinta
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

Il centro di un canale non è un centro interno, fondi fattura o compensazioni: da un canale arriva denaro
vero, e su quei centri non sarebbe contato come incassato.

---

### Codici errore

* `E_ENTE_INCASSO_CENTRO_INTERNO` (`DATO_ERRATO`) — il centro scelto è interno.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — il caso 9.

---

{% include-markdown "signature-core.md" %}
