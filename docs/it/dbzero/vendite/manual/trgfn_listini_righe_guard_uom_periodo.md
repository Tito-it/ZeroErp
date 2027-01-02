## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_listini_righe_guard_uom_periodo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.listini_righe](/dbzero/vendite/tabelle/listini_righe) — le righe che guarda, e la regola intera
>
> Approfondimento funzioni:
>
> * [catalogo.fn_uom_primo_giorno_non_convertibile](/dbzero/catalogo/funzioni/fn_uom_primo_giorno_non_convertibile) — il primo giorno scoperto
> * [vendite.trgfn_listini_versioni_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_uom_periodo) — il secondo lato, il periodo
> * [catalogo.trgfn_uom_guard_listini_attivi](/dbzero/catalogo/funzioni/trgfn_uom_guard_listini_attivi) — il terzo lato, il catalogo
>
> Guide:
>
> * [Le unità di misura](/guide/unita-di-misura) — i listini e le unità

---

### 🎯 Scopo Principale

Rifiuta un prezzo di listino in un'unità che, anche in un solo giorno del periodo della versione, non si converte per l'articolo.

---

### Quando scatta

Su un prezzo **nuovo** e su un prezzo **riacceso**. Basta: articolo, unità e versione di una riga non cambiano dopo l'inserimento, e una riga spenta non
offre prezzi.

Queste scritture si fanno in bozza: fuori dalla bozza le rifiuta prima il guard di stato. La rettifica cambia il solo prezzo, e non passa di qui.

Una versione che non c'è o che chi scrive non vede non si giudica: parlano la chiave esterna o la policy.

---

### ⭐ Tutto il periodo, non il primo giorno

Una mappatura può finire a metà versione. Guardando il solo giorno di decorrenza passerebbe, e da un certo giorno il listino offrirebbe un prezzo in
un'unità che per l'articolo non si converte. L'errore dice il primo giorno scoperto.

---

### Codici errore

* `E_LISTINO_UOM_NON_CONVERTIBILE` — sul campo dell'unità, con la versione, l'unità, l'articolo e il primo giorno scoperto.

---

### Test

* `db/pgtap/vendite/test-listino-uom-periodo-v1.sql` — la riga nuova senza conversione, con una che copre il periodo, con una che finisce prima; la
  riga riaccesa; in una versione attivata parla il guard di stato.

---

### Note di migrazione

* 2026-11-10 — nasce; prima la regola stava nel solo backend, e guardava il giorno di decorrenza.

---

{% include-markdown "signature-core.md" %}
