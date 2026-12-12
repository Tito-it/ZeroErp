## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_utility_del_billing_account`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — l'utility del conto
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento che la riceve
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_emittenti_fiscali_ba_set_utility](/dbzero/anagrafiche/funzioni/trgfn_emittenti_fiscali_ba_set_utility) — il trigger che la usa
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — «Le utilities che l'azienda gestisce»

---

### 🎯 Scopo Principale

`anagrafiche.fn_utility_del_billing_account` risponde l'utility di un billing account, letta da proprietario.

---

### Perché da proprietario

Il collegamento del billing account alla sua azienda nasce subito dopo il billing account, nella stessa
scrittura, e deve copiarne l'utility. Il billing account è sotto row level security, e appena nato può non essere
ancora nel perimetro di chi scrive: il collegamento che lo mette nel perimetro è proprio quello che sta nascendo.
Letto coi diritti di chi scrive, il conto non si vedrebbe, e il collegamento nascerebbe senza utility.

La funzione è `SECURITY DEFINER`, col `search_path` fissato, e risponde solo l'utility: niente del conto.

Un id `NULL`, o che non è un billing account, dà `NULL`. Non solleva.

---

### Codici errore

Nessuno.

---

### Test

* `db/pgtap/anagrafiche/test-utility-gestita-fk-v1.sql` (2, 4) — la riga predefinita non ha utility; il
  collegamento porta l'utility del billing account.

---

{% include-markdown "it/dbzero/anagrafiche/_emittente-del-billing-account.md" %}

---

{% include-markdown "signature-core.md" %}
