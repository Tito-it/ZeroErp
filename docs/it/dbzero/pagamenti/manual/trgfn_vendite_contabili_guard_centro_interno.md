## 📘 Documentazione Concettuale – Trigger function `pagamenti.trgfn_vendite_contabili_guard_centro_interno`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta, dove è montato
> * [pagamenti.centri_riscossione](/dbzero/pagamenti/tabelle/centri_riscossione) — i due centri interni e le loro bandiere
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_apri_distinta](/dbzero/pagamenti/funzioni/fn_apri_distinta) — il verbo dell'operatore, che riceve il rifiuto
> * [pagamenti.trgfn_enti_incasso_guard_centro_interno](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_centro_interno) — la stessa regola sui canali
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — i centri, e perché due non sono cassa

---

### 🎯 Scopo Principale

Sui due centri interni, fondi fattura e compensazioni, stanno solo le distinte prodotte dal sistema
(`GENERATA`). Una distinta compilata a mano o arrivata da un file porta denaro entrato davvero: su un
centro interno salderebbe la fattura senza contare nell'`incassato`.

---

### Quando scatta

Solo alla nascita. Il centro e l'origine di una distinta non cambiano dopo, quindi una modifica non può
portarla su un centro interno. Con un canale la regola è già vera, perché nessun canale sta su un centro
interno: il guard serve alla distinta **senza canale**.

⚠️ **Che cosa non copre.** Un centro con distinte compilate a mano, ma senza canali, può ancora diventare
interno: lo decide un SUPER_ADMIN, e cambia all'indietro l'`incassato` di quelle distinte.

---

### Codici errore

* `E_CONTABILE_CENTRO_INTERNO` (`DATO_ERRATO`) — il centro scelto è interno. Il campo è
  `centro_riscossione_id`.

---

### Test

* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — i casi 18a … 18e: il verbo sui due centri, una
  automatica, una generata che nasce, il controllo sulla banca.

---

{% include-markdown "signature-core.md" %}
