## 📘 Documentazione Concettuale – Funzione `script.fn_check_scadenza_di_fattura`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_scadenze](/dbzero/vendite/tabelle/fatture_scadenze) — le rate, con la row security attiva
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — la riga che nomina rata e fattura
>
> Approfondimento funzioni:
>
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — l'unico chiamante, nel ramo della coerenza
> * [dbops.fn_sync_functions_owner](/dbzero/dbops/funzioni/fn_sync_functions_owner) — riallinea il proprietario che la rende davvero definer
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — le due domande sulla rata: coerenza e capienza

---

### 🎯 Scopo Principale

Risponde a **una** domanda di fatto — *«questa rata appartiene a questa
fattura?»* — **fuori dalla row security**.

---

### 🔴 Perché non può farla il guard da solo

`vendite.fatture_scadenze` ha la RLS attiva. Un guard che leggesse le scadenze
sotto RLS **non distinguerebbe due verità opposte**:

| Che cosa è successo davvero | Che cosa vede il guard |
| --- | --- |
| la rata **non appartiene** a quella fattura → è un'incoerenza da rifiutare | `EXISTS` falso |
| la rata **c'è ed è di quella fattura**, ma l'operatore non ha diritto di vederla | `EXISTS` falso |

Rifiutarle con lo stesso messaggio significa **dirne una falsa** in uno dei due
casi. Per questo la domanda di fatto si fa fuori dalla row security.

ℹ️ **Diverso è il caso della chiave esterna**: i controlli di integrità
referenziale PostgreSQL li esegue **già** fuori dalla row security. La FK sa che
la rata **esiste**; questa funzione sa **di chi è**.

---

### ⚠️ Non allarga nessun perimetro

Risponde un **booleano** su una coppia che il chiamante ha **già nominato**:
nessuna riga esce, nessun elenco si popola, nessun dato della rata viene
raccontato. ⭐ Ed è il motivo per cui il messaggio d'errore del guard porta
l'**id** della rata e non il suo numero e la sua scadenza: raccontarli
disferebbe la ragione per cui la funzione è fatta così.

---

### Regole principali

* `fn_check_*` per convenzione: **verifica e risponde, non solleva**. A decidere
  che farne è il guard che la chiama, che è anche l'unico che sa quale messaggio
  dare all'operatore.
* Su un parametro nullo risponde **NULL**: «la domanda non si pone» non è né
  vero né falso, e chi chiama non la fa mai con un nullo.
* È `STABLE`: legge e basta, e dentro lo stesso statement la risposta non cambia.

---

### ⚠️ `SECURITY DEFINER`: tre cose da sapere

1. il `search_path` è fissato, come in ogni `SECURITY DEFINER`, e qui è il più
   stretto possibile: solo il catalogo di sistema e lo schema temporaneo, senza
   `public`. Da cui gli identificatori qualificati per intero nel corpo;
2. l'**owner** lo riallinea `dbops.fn_sync_functions_owner` in `90_end`
   (`runAlways`): è quello che la rende davvero definer;
3. è l'unica cosa che la distingue da una lettura qualunque — e va tenuta
   piccola apposta: **una domanda, un booleano**.

---

### Chi la usa

`pagamenti.trgfn_vendite_contabili_righe_guard_rata`, nel ramo della coerenza.

---

### Test

* `db/pgtap/pagamenti/test-abbinamento-rata.sql` — la rata di un'altra fattura rifiutata dal
  guard, la rata senza fattura su cui la domanda non si pone.

---

### Note di migrazione

* 2026-08-22 — nasce con l'abbinamento alla rata, per far rispondere il guard della coerenza
  fuori dalla row security.

---

{% include-markdown "signature-core.md" %}
