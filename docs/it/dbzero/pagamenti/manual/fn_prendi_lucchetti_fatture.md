## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_prendi_lucchetti_fatture`

> **Ultimo aggiornamento**: 15 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe che occupano lo spazio di una fattura
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — la chiama prima di leggere la capienza
> * [pagamenti.fn_ripensa_righe](/dbzero/pagamenti/funzioni/fn_ripensa_righe) — la chiama per tutte le fatture di destinazione
> * [pagamenti.fn_get_saldi_rate](/dbzero/pagamenti/funzioni/fn_get_saldi_rate) — lo spazio che si legge dopo
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la capienza

---

### 🎯 Scopo Principale

Mette in fila chi abbina denaro alla stessa fattura. Prende, fino alla fine della transazione, un
lucchetto per ogni fattura dell'elenco: chi arriva secondo aspetta, e legge lo spazio che il primo
ha lasciato. Senza, due abbinamenti contemporanei leggerebbero lo stesso spazio e passerebbero
entrambi.

Gli elementi nulli si saltano; un elenco vuoto o nullo vuol dire «nessuna fattura».

---

### ⭐ Una sede sola per la chiave e per l'ordine

Le chiavi si leggono distinte e ordinate, e si prendono una alla volta. Chi tocca più fatture le
passa **tutte insieme, prima di scrivere**: prese riga per riga, nell'ordine dell'elenco, due
ripensamenti incrociati si fermerebbero a vicenda.

---

### 🔐 Chi la esegue

Solo il proprietario: l'applicazione ci arriva dai verbi.

---

### Test

* `db/pgtap/pagamenti/test-righe-contabili-verbi-v1.sql` — il lucchetto si prende
  quando si abbina. La prova è su una sessione sola: guarda che il lucchetto ci sia, non due sessioni
  che si aspettano.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — riservata al proprietario.

---

### Note di migrazione

* 2026-12-15 — nasce con la revisione pagamenti, giro 3.

---

{% include-markdown "signature-core.md" %}
