## 📘 Documentazione Concettuale – Tabella `vendite.fatture_arrotondamenti_scope`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture che formano il saldo
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto
> * [config.utilities](/dbzero/config/tabelle/utilities) — l'utility
> * [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale) — il tipo di documento
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — l'emittente
> * [config.valute](/dbzero/config/tabelle/valute) — la valuta
> * [config.termini_pagamento](/dbzero/config/tabelle/termini_pagamento) · [config.modalita_pagamento](/dbzero/config/tabelle/modalita_pagamento) — le condizioni di pagamento
>
> Approfondimento funzioni:
>
> * [vendite.fn_ricalcola_totali_fattura](/dbzero/vendite/funzioni/fn_ricalcola_totali_fattura) — il ricalcolo, che blocca, legge e riscrive il saldo
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — lo svuotamento, che storna
> * [vendite.fn_contributo_arrotondamento](/dbzero/vendite/funzioni/fn_contributo_arrotondamento) — quanto una fattura pesa sul saldo
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il riporto dell'arrotondamento, con un esempio

---

### 🎯 Scopo Principale

Tiene, per ogni ambito di fatturazione, quanto le sue fatture hanno chiesto in più o in meno del dovuto per effetto
dell'arrotondamento del totale a pagare. La fattura successiva lo compensa, così lo scarto non si accumula.

---

### L'ambito è la stessa chiave che separa le fatture

Conto, utility, tipo di documento, emittente e valuta, più termine e modalità di pagamento. Il tipo di documento ne fa
parte: due tipi diversi hanno saldi separati.

⭐ Termine e modalità **possono mancare**, e due ambiti senza termine sono **lo stesso ambito**: il vincolo univoco tratta
i vuoti come uguali. Gli altri cinque sono sempre presenti.

---

### Il segno del saldo

Il saldo è la somma dei contributi delle fatture dell'ambito, arrotondamento precedente più attuale.

* **Positivo**: si è chiesto più del dovuto, e la prossima fattura chiede meno.
* **Negativo**: il contrario.

Non è un totale fiscale: è un valore **tecnico**, che serve a determinare `arrotondamento_precedente` e
`arrotondamento_attuale` sulla testata.

---

### La riga si blocca prima di leggerla

Due ricalcoli nello stesso ambito vanno in fila, e nessuno dei due perde il contributo dell'altro. L'ordine dei
lucchetti è sempre lo stesso: prima la fattura, poi l'ambito.

---

### ⛔ Il saldo non si corregge a mano

Lo muovono solo due lavorazioni del database: il ricalcolo dei totali, che apre la riga dell'ambito se manca e ne
riscrive il saldo, e lo svuotamento di una fattura, che ne toglie il contributo. Una fattura svuotata il cui ambito non
ha riga non ha mai contribuito, e non c'è niente da togliere.

---

### Test

* `db/pgtap/vendite/test-arrotondamento-riporto-v1.sql` — il riporto da una fattura all'altra.
* `db/pgtap/vendite/test-arrotondamento-ambito-idempotenza-v1.sql` — il ricalcolo ripetuto e lo storno.
* `db/pgtap/vendite/test-fatture-arrotondamenti-scope.sql` — lettura e scrittura del saldo.
* `db/pgtap/rls/test-rls-arrotondamenti-scope.sql` — il perimetro.

---

{% include-markdown "signature-core.md" %}
