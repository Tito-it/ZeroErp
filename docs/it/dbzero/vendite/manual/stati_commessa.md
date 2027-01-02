## 📘 Documentazione Concettuale – Tabella `vendite.stati_commessa`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — le commesse, ognuna nel suo stato
> * [vendite.transizioni_stati_commessa](/dbzero/vendite/tabelle/transizioni_stati_commessa) — i passaggi ammessi fra uno stato e l'altro
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_or_create_commessa](/dbzero/vendite/funzioni/fn_get_or_create_commessa) — riusa solo una commessa non chiusa
> * [vendite.fn_upsert_commessa_attivita](/dbzero/vendite/funzioni/fn_upsert_commessa_attivita) — scrive solo in una commessa modificabile
> * [vendite.fn_list_commesse_emittibili](/dbzero/vendite/funzioni/fn_list_commesse_emittibili) — visita solo le commesse emittibili
>
> Guide:
>
> * [Gestione commesse](/guide/gestione-commesse) — il ciclo di vita della commessa

---

### 🎯 Scopo Principale

Il vocabolario degli stati di una commessa. Di ogni stato dice il nome e, con cinque segnali, che cosa vuol dire per il resto del
sistema.

---

### ⭐ Conta il significato, non il nome

Chi deve decidere qualcosa legge il segnale, non il codice dello stato:

| Segnale | Che cosa vuol dire |
| --- | --- |
| `iniziale` | una commessa nasce qui |
| `modificabile` | si possono ancora scrivere le sue righe |
| `emittibile` | il giro di fatturazione la può prendere |
| `chiude_commessa` | è finita: non si riusa, e non trattiene più i suoi documenti |
| `is_abortito` | è finita perché annullata |

⚠️ Lo stato emittibile attivo deve essere **uno solo**: la push porta lì la commessa, e si ferma se ne trova zero o più d'uno. Nessun vincolo
della tabella lo impone, a differenza di `iniziale` e `is_abortito`, che hanno un indice unico.

---

### Gli stati

| Stato | Che cosa vuol dire |
| --- | --- |
| `BOZZA` | appena nata: si riempie |
| `APERTA` | riaperta, dopo essere stata pronta |
| `PRONTA_FATTURAZIONE` | il giro la può prendere; si può ancora riempire |
| `CHIUSA` | finita |
| `ANNULLATA` | annullata |
| `IN_ESECUZIONE` | ritirato, spento: «una lavorazione in corso» è lo stato del processo, non della commessa |

---

### Che cosa non si cambia

Il codice interno non si modifica: è quello che le funzioni conoscono. Il nome e la descrizione sì. Uno stato usato da una commessa, o da
un passaggio attivo, non si può spegnere.

---

### Test

* `db/pgtap/vendite/test-commesse-stati-commessa-v1.sql` — gli stati e i loro segnali.

---

### Note di migrazione

* 2026-10-26 — `IN_ESECUZIONE` si ritira (brief-modello-documento-vendita).

---

{% include-markdown "signature-core.md" %}
