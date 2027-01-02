## 📘 Documentazione Concettuale – Funzione `vendite.fn_set_arrotondamento_scope`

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
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il ricalcolo, che la chiama
> * [vendite.fn_get_arrotondamento_scope](/dbzero/vendite/funzioni/fn_get_arrotondamento_scope) — la lettura del saldo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il riporto dell'arrotondamento

---

### 🎯 Scopo Principale

Scrive il saldo tecnico degli arrotondamenti di un ambito di fatturazione: se l'ambito non ha ancora una riga la
crea, altrimenti la aggiorna.

---

### Scrive il saldo per intero

Il valore passato **sostituisce** quello che c'era: non si somma. Chi la chiama ha già bloccato la riga d'ambito e
ha calcolato il saldo nuovo a partire da quello letto.

---

### ⭐ Due ambiti senza termine sono lo stesso ambito

La scrittura poggia sul vincolo univoco della tabella, che tratta i vuoti come uguali. Senza, due ambiti con il
termine vuoto non si riconoscerebbero, e il saldo si sdoppierebbe.

---

### ⚠️ Che cosa oggi non copre

* **Un saldo vuoto azzera l'ambito.** La funzione non controlla nessun parametro, e un saldo nullo si scrive come
  zero, senza errore (LF-5).
* **Un identificativo mancante esce come errore grezzo.** Conto, utility, tipo di documento, emittente e valuta
  vuoti li ferma il vincolo della tabella, non un codice della funzione (LF-5).

---

### Test

* `db/pgtap/vendite/test-fatture-arrotondamenti-scope.sql` — creazione e aggiornamento del saldo.

---

{% include-markdown "signature-core.md" %}
