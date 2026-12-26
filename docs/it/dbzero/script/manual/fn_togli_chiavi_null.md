## 📘 Documentazione Concettuale – Funzione `script.fn_togli_chiavi_null`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb) — scrive la riga coi campi rimasti
> * [script.fn_guard_campi_ammessi](/dbzero/script/funzioni/fn_guard_campi_ammessi) — il controllo dei campi, che viene prima

---

### 🎯 Scopo Principale

**Alla nascita, un campo mandato a `null` vale come un campo non mandato**: la colonna prende il suo valore
predefinito. La funzione riceve i campi e restituisce gli stessi campi, senza quelli a `null`.

---

### ⭐ Solo il primo livello

Un campo può contenere a sua volta un oggetto, per esempio le note strutturate `meta`. I `null` che stanno **dentro**
quell'oggetto sono un dato di chi chiama, e restano.

* un campo di primo livello a `null` (per esempio `descrizione`) esce dall'oggetto, e gli altri restano;
* un campo che contiene un oggetto (per esempio `meta`) resta com'è, anche se dentro ha chiavi a `null`.

⛔ Non si usa `jsonb_strip_nulls` al suo posto: quella scende a ogni livello, e toglierebbe anche le chiavi a `null` dentro `meta`.

---

### Dove non si usa

In **modifica**: lì un campo a `null` vuol dire «svuota la colonna». Per questo la regola non sta dentro
[script.fn_scrivi_riga_da_jsonb](/dbzero/script/funzioni/fn_scrivi_riga_da_jsonb), che serve la nascita e la modifica.

---

### Che cosa non controlla

La forma di ciò che riceve: un valore che non è un oggetto torna com'è, e lo rifiuta il controllo dei campi.

---

### Chi la usa

Le nascite che ricevono i campi in un oggetto: canali d'incasso e righe contabili in `pagamenti`; magazzini, ubicazioni,
lotti, seriali e documenti interni in `magazzino`; billing account, clienti e specializzazioni di ruolo in `anagrafiche`.

---

### Test

* `db/pgtap/script/test-fn-togli-chiavi-null-v1.sql` — la regola, e le nascite che la usano.
* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — il canale d'incasso (caso 48).
* `db/pgtap/magazzino/test-colonne-ammesse-e-nascita-anagrafiche-v1.sql` — le anagrafiche di magazzino (casi 23 e 24).

---

{% include-markdown "signature-core.md" %}
