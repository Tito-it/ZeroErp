## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_offerte_commerciali_default_valuta`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.offerte_commerciali](/dbzero/vendite/tabelle/offerte_commerciali) — la tabella su cui è montato
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la prima valuta che si cerca
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — la seconda
>
> Approfondimento funzioni:
>
> * [vendite.fn_get_valuta_id](/dbzero/vendite/funzioni/fn_get_valuta_id) — la regola della valuta
> * [vendite.trgfn_preventivi_default_valuta](/dbzero/vendite/funzioni/trgfn_preventivi_default_valuta) — la gemella del preventivo
> * [vendite.trgfn_contratti_default_valuta](/dbzero/vendite/funzioni/trgfn_contratti_default_valuta) — la gemella del contratto

---

### 🎯 Scopo Principale

Assegna la valuta a un'offerta nuova quando chi la crea non la indica. La regola non è scritta qui: la chiede a `vendite.fn_get_valuta_id`.

---

### Da dove viene la valuta

Nell'ordine: quella del billing account, quella dell'azienda emittente, quella del gestore. Un valore indicato da chi crea **vince sempre**, e il trigger non lo tocca.

L'azienda emittente a quel punto è già decisa: il trigger che la riempie viene prima.

---

### Solo alla nascita

⚠️ Il trigger lavora solo all'inserimento: svuotare la valuta di un'offerta che esiste non la fa ricalcolare. Fuori bozza la valuta è ferma, col lucchetto della testata.

---

### ⚠️ Senza una valuta l'offerta non nasce

Se nessuno dei tre ne ha una, l'inserimento fallisce con `E_CONFIG_MANCANTE`. Va saputo quando si prepara un ambiente nuovo: finché il gestore non ha la sua valuta non si crea nessuna offerta, e l'errore parla di configurazione, non dell'offerta.

---

### ⚠️ Che cosa oggi non copre

* **La revisione.** Chi la crea non indica la valuta, e quindi la decide questo trigger: se l'offerta di partenza ne aveva una diversa dal default, la revisione la perde (OC-1).

---

### Codici errore

* `E_CONFIG_MANCANTE` — nessuna valuta fra billing account, azienda e gestore. Lo solleva `vendite.fn_get_valuta_id`.

---

### Test

* `db/pgtap/vendite/test-trgfn-documenti-default-valuta.sql` — la regola sui tre documenti: preventivo, offerta, contratto.

---

{% include-markdown "signature-core.md" %}
