## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_righe_ricalcola_totali`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — la tabella su cui è montato
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la testata, che riceve i totali
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_preventivo](/dbzero/vendite/funzioni/fn_ricalcola_totali_preventivo) — il ricalcolo

---

### 🎯 Scopo Principale

Tiene i totali della testata e il riepilogo IVA allineati alle righe: a ogni inserimento, modifica o cancellazione di righe li fa ricalcolare.

---

### ⭐ Una volta per istruzione, non per riga

Il ricalcolo rilegge tutte le righe del preventivo. Farlo a ogni riga toccata da un'istruzione sola vorrebbe dire rifare lo stesso conto
molte volte. Il trigger scatta alla fine dell'istruzione, raccoglie i preventivi toccati e ricalcola ciascuno una volta.

⚠️ Chi inserisce le righe una alla volta, come fa la revisione, lo fa scattare una volta per riga. Il risultato è lo stesso, perché
l'ultimo passaggio le vede tutte.

---

### Anche quando la riga cambia preventivo

Su una modifica si guardano sia i valori di prima sia quelli nuovi: se una riga passasse da un preventivo a un altro, si ricalcolerebbero
tutti e due.

---

### Quando scatta rispetto agli altri

Per ultimo, dopo i guard e i calcoli della riga: il conto vede valori già controllati e quantità già derivate.

---

### Test

* `db/pgtap/vendite/test-fn-ricalcola-totali-preventivo.sql` — i tre trigger, e i totali dopo inserimento, sconto e cancellazione.

---

### Note di migrazione

* 2026-04-03 — passa da un ricalcolo per riga a uno per istruzione.

---

{% include-markdown "signature-core.md" %}
