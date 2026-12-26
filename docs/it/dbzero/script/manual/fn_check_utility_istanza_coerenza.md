## 📘 Documentazione Concettuale – Funzione `script.fn_check_utility_istanza_coerenza`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto della coppia istanza e utility, l'unica fonte
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_preventivi_guard_utility_istanza_coerenza](/dbzero/vendite/funzioni/trgfn_preventivi_guard_utility_istanza_coerenza) — il guard del preventivo che la chiama
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — istanza e billing account, una relazione per utility

---

### 🎯 Scopo Principale

Dice se un'utility è dichiarata su un'istanza: vero se la coppia istanza e utility ha il suo billing account. Non scrive
e non solleva.

---

### Una fonte sola: il billing account della coppia

Un'utility è dichiarata su un'istanza dal billing account di quella coppia, perché istanza e billing account nascono
insieme, una coppia alla volta. Le altre righe che nominano la coppia lo implicano per chiave esterna:

* i dati precontrattuali hanno la chiave esterna composta verso il billing account della loro coppia;
* il cliente ha il billing account della sua istanza, obbligatorio e con chiave esterna composta.

Leggerle ancora vorrebbe dire chiedere tre volte la stessa cosa.

Se manca l'istanza o l'utility la risposta è falsa: un valore mancante è incoerente.

---

### ⚠️ Guarda la coppia, non l'istanza

Non è la regola del vincolo dell'istanza, che chiede almeno un billing account qualsiasi: questa chiede quello
**dell'utility indicata**. Per questo resta una funzione a sé.

---

### Chi la usa

* il guard del preventivo, che parla prima della chiave esterna composta, con un codice leggibile;
* il backend, per filtrare le istanze di un'utility nella ricerca e per dire la regola prima del trigger, quando si crea
  un documento su una coppia.

---

### Test

* `db/pgtap/script/test-fn-check-utility-istanza-coerenza.sql` — la coppia col suo billing account, senza, e con un
  valore mancante.
* `db/pgtap/anagrafiche/test-istanza-nasce-col-ba-v1.sql` — l'istanza che nasce col billing account della sua coppia.

---

### Note di migrazione

* 2026-05-01 — nasce con tre fonti: billing account, dati precontrattuali, clienti.
* 2026-10-08 — una fonte sola, il billing account, quando istanza e billing account nascono insieme per coppia. Firma e
  ritorno invariati.

---

{% include-markdown "signature-core.md" %}
