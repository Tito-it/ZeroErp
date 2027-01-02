## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_preventivi_guard_utility_istanza_coerenza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la tabella su cui è montato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — chi lega istanza e utility
>
> Approfondimento funzioni:
>
> * [script.fn_check_utility_istanza_coerenza](/dbzero/script/funzioni/fn_check_utility_istanza_coerenza) — la regola
> * [anagrafiche.trgfn_istanze_utilities_require_utility_dichiarata](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_require_utility_dichiarata) — l'istanza nasce col suo billing account
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — perché ogni istanza ha il suo billing account

---

### 🎯 Scopo Principale

Rifiuta un preventivo la cui istanza e la cui utility non hanno un billing account insieme.

La regola non è scritta qui: la dice `script.fn_check_utility_istanza_coerenza`, e il guard solleva soltanto.

---

### ⭐ Coerente vuol dire «la coppia ha il suo billing account»

Un'istanza può avere più utility, ognuna col suo billing account. Un preventivo per il gas su un'istanza che ha solo l'elettricità non ha un
cliente a cui intestarsi.

Una fonte basta: istanza e billing account nascono insieme, per coppia, e chi ha un contratto o una fornitura su quella coppia ha per forza
anche il billing account.

---

### Il guard e la chiave esterna fanno due lavori

Il preventivo ha anche una chiave esterna sulla terna billing account, istanza e utility. Servono tutti e due:

| Che cosa si scrive | Chi risponde |
| --- | --- |
| una coppia col suo billing account, e quel billing account | passa |
| una coppia senza billing account | il guard, che parla prima e con una frase leggibile |
| una coppia buona, ma col billing account di un'altra | la chiave esterna |

La chiave esterna impedisce anche di cancellare un billing account usato da un preventivo: la coppia non può diventare incoerente dopo.

---

### Quando scatta

Alla nascita, e quando si scrive l'istanza o la utility. Su ogni altra modifica non fa niente.

---

### Codici errore

* `E_PREV_UTILITY_ISTANZA_INCOERENTE` — istanza e utility non hanno un billing account insieme. L'errore indica la utility come campo da
  correggere.

---

### Test

* `db/pgtap/vendite/test-trgfn-preventivi-default-emittente-e-guard-coerenza.sql` — il guard sul preventivo.
* `db/pgtap/script/test-fn-check-utility-istanza-coerenza.sql` — la regola.

---

### Note di migrazione

* 2026-05-01 — nasce: prima niente impediva una utility estranea all'istanza.
* 2026-10-08 — la fonte diventa una sola, il billing account; prima valevano anche i dati precontrattuali e il cliente. Arriva la chiave
  esterna sulla terna (brief-db-istanza-nasce-col-ba).

---

{% include-markdown "signature-core.md" %}
