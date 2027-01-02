## 📘 Documentazione Concettuale – Funzione `vendite.fn_get_valuta_id`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la valuta del conto
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la valuta dell'azienda
> * [anagrafiche.gestori](/dbzero/anagrafiche/tabelle/gestori) — la valuta del gestore
> * [config.valute](/dbzero/config/tabelle/valute) — il catalogo
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_attivita_fatturabili_normalize](/dbzero/vendite/funzioni/trgfn_attivita_fatturabili_normalize) — la usa quando l'attività non dice la valuta

---

### 🎯 Scopo Principale

Dice in quale valuta nasce un documento o un'attività di vendita quando nessuno l'ha indicata.

---

### La catena: conto, azienda, gestore

Risponde il primo che ha una valuta:

1. il **billing account**;
2. l'**azienda** che emette;
3. il **gestore**, che è uno solo.

Conto e azienda sono facoltativi: senza, o se non esistono, o se non hanno una valuta, si passa al livello dopo **senza errore**. Solo
quando nemmeno il gestore ha una valuta la funzione solleva: è una configurazione mancante, e una valuta inventata finirebbe su un
documento fiscale.

---

### Codici errore

* `E_CONFIG_MANCANTE` — nessuno dei tre livelli ha una valuta.

---

### Test

* `db/pgtap/vendite/test-fn-get-valuta-id-v1.sql` — ogni livello, la precedenza, e i conti o le aziende che non esistono.
* `db/pgtap/vendite/test-trgfn-documenti-default-valuta.sql` — la valuta proposta alla nascita dei documenti.

---

{% include-markdown "signature-core.md" %}
