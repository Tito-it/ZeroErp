## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_arrotondamento_scope`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture_arrotondamenti_scope](/dbzero/vendite/tabelle/fatture_arrotondamenti_scope) — il saldo, uno per ambito
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture che formano il saldo
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il ricalcolo, che legge il saldo
> * [vendite.fn_set_arrotondamento_scope](/dbzero/vendite/funzioni/fn_set_arrotondamento_scope) — la scrittura del saldo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il riporto dell'arrotondamento

---

### 🎯 Scopo Principale

Restituisce il saldo tecnico degli arrotondamenti di un ambito di fatturazione: conto, utility, tipo di documento,
emittente, valuta, termine e modalità di pagamento. Se l'ambito non ha ancora una riga, il saldo è zero.

---

### Termine e modalità possono mancare

I due parametri delle condizioni di pagamento sono facoltativi, e il vuoto è un valore della chiave: due fatture
senza termine stanno nello stesso ambito. Gli altri cinque identificano sempre un ambito vero, perché sulla tabella
sono obbligatori.

---

### Non blocca la riga

Chi legge per riscrivere la blocca prima, come fa `vendite.fn_ricalcola_totali_fattura`.

---

### ⚠️ Che cosa oggi non copre

* **Utility, tipo di documento e valuta vuoti rispondono zero.** La funzione rifiuta solo il conto e l'emittente
  mancanti. Con uno degli altri tre vuoto non trova nessuna riga e torna zero, che si legge come un saldo vero.
  Nessun ambito può avere quei tre valori vuoti, quindi chi li passa così sta sbagliando e non lo viene a sapere (LF-5).

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — conto o emittente nulli o non positivi.

---

### Test

* `db/pgtap/vendite/test-fatture-arrotondamenti-scope.sql` — ambito assente, lettura dopo la scrittura, rifiuto dei
  parametri.
* `db/pgtap/rls/test-rls-arrotondamenti-scope.sql` — il perimetro sulla tabella.

---

{% include-markdown "signature-core.md" %}
