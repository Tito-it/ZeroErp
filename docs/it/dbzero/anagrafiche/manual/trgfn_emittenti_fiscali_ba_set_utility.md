## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_emittenti_fiscali_ba_set_utility`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — il collegamento su cui è montato
> * [anagrafiche.emittenti_fiscali_utilities](/dbzero/anagrafiche/tabelle/emittenti_fiscali_utilities) — le utility che l'azienda gestisce, a cui la coppia punta
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_utility_del_billing_account](/dbzero/anagrafiche/funzioni/fn_utility_del_billing_account) — l'utility del billing account, letta da proprietario
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — «Le utilities che l'azienda gestisce»

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_emittenti_fiscali_ba_set_utility` scrive, alla nascita del collegamento di un billing account
alla sua azienda, l'utility del billing account: con l'azienda forma la coppia che dice che l'azienda gestisce
quell'utility.

---

### L'utility la decide il billing account

Il trigger scatta prima dell'inserimento, in fase `a20`, e scrive `utility_id` con
`anagrafiche.fn_utility_del_billing_account`. Un valore passato da chi inserisce si sostituisce: l'utility del
collegamento non è una scelta, è quella del suo conto. La riga dell'azienda predefinita, che non ha billing
account, nasce senza utility.

Dopo la nascita l'utility non cambia: il collegamento non passa a un altro billing account, e la modifica diretta
di `utility_id` la ferma un lucchetto di colonna. Il trigger perciò non giudica le modifiche.

Che l'azienda gestisca davvero quell'utility lo dice la chiave esterna composta verso
`anagrafiche.emittenti_fiscali_utilities`, al COMMIT: il trigger scrive il valore, non lo giudica.

---

### Codici errore

Nessuno suo. Intorno:

* una coppia azienda e utility che l'azienda non gestisce viola la chiave esterna
  `fk_emittenti_fiscali_ba_utility_gestita`, che l'applicazione traduce in `E_UTILITY_NON_GESTITA`;
* la modifica di `utility_id` la ferma il lucchetto di colonna, con `E_BA_COLLEGAMENTO_UTILITY_IMMUTABILE`.

---

### Test

* `db/pgtap/anagrafiche/test-utility-gestita-fk-v1.sql` (2, 4, 7, 9, 10) — la riga predefinita non ha utility; il
  collegamento porta l'utility del billing account; un billing account su un'utility che l'azienda non gestisce,
  e il cambio verso un'azienda che non la gestisce, sono rifiutati dalla chiave esterna; l'utility del
  collegamento non si cambia.

---

### Note di migrazione

* 2026-11-27 — nasce con le utility gestite dall'azienda.

---

{% include-markdown "it/dbzero/anagrafiche/_emittente-del-billing-account.md" %}

---

{% include-markdown "signature-core.md" %}
