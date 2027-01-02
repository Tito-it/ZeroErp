## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ordini_righe_ricalcola_totali`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini_righe](/dbzero/vendite/tabelle/ordini_righe) — la tabella su cui è montata
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — la testata coi totali
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_ordine](/dbzero/vendite/funzioni/fn_ricalcola_totali_ordine) — il calcolo
> * [vendite.trgfn_preventivi_righe_ricalcola_totali](/dbzero/vendite/funzioni/trgfn_preventivi_righe_ricalcola_totali) — la gemella del preventivo

---

### 🎯 Scopo Principale

Tiene i totali di testata dell'ordine allineati alle sue righe: dopo ogni scrittura sulle righe ricalcola gli ordini toccati.

---

### ⭐ Una volta per ordine, non una volta per riga

Scatta dopo l'**istruzione**, non dopo ogni riga, e legge tutte le righe che l'istruzione ha toccato. Venti righe inserite insieme sullo stesso ordine fanno un ricalcolo solo;
una modifica su più ordini ne fa uno per ordine.

---

### Quali ordini ricalcola

* Inserimento: gli ordini delle righe nuove.
* Modifica: gli ordini delle righe prima **e** dopo. Se una riga passasse da un ordine all'altro, si aggiornerebbero tutti e due.
* Cancellazione: gli ordini delle righe tolte. È un caso ordinario: in bozza una riga si toglie, se non ha legami a valle.

Sulla modifica scatta per qualunque colonna, anche quando il totale non cambia: PostgreSQL non permette di limitare alle colonne un trigger che legge l'insieme delle righe
toccate.

Gira per ultima, dopo i controlli e i calcoli della riga.

---

### Test

* `db/pgtap/vendite/test-ordini-riepilogo-iva-totali.sql` — i trigger ci sono sulle tre operazioni, e i totali tornano.

---

{% include-markdown "signature-core.md" %}
