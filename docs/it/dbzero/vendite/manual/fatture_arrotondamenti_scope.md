## 📘 Documentazione Concettuale – Tabella `vendite.fatture_arrotondamenti_scope`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
**Approfondimento tabelle:**
>
• [vendite.fatture](/dbzero/vendite/tabelle/fatture)  
> • [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account)  
> • [anagrafiche.utilities](/dbzero/anagrafiche/tabelle/utilities)  
> • [config.tipi_doc_fiscale](/dbzero/config/tabelle/tipi_doc_fiscale)  
> • [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli)  
> • [config.valute](/dbzero/config/tabelle/valute)  
>
### 🎯 Scopo Principale
`vendite.fatture_arrotondamenti_scope` tiene, per ogni **ambito di fatturazione**, quanto le sue fatture hanno
chiesto in più o in meno del dovuto per effetto dell'arrotondamento del totale a pagare. La fattura successiva lo
compensa, così lo scarto non si accumula.

---

### Chiave di ambito (univoca)

L'ambito e` definito dalla combinazione:

* `billing_account_id`
* `utility_id`
* `tipo_doc_fiscale_id`
* `emittente_soggetto_ruolo_id`
* `valuta_id`
* `termine_pagamento_id` e `modalita_pagamento_id`, che possono mancare: due ambiti senza termine sono lo stesso ambito

Questa chiave permette di isolare correttamente gli arrotondamenti per
cliente/utility/tipo documento/emittente/valuta/condizioni di pagamento. È la stessa chiave che separa le fatture.

---

### 🧾 Campi chiave (semantica)

* **Saldo**: `saldo_arrotondamento` = somma dei contributi delle fatture dell'ambito, arrotondamento precedente
  più attuale ([vendite.fn_contributo_arrotondamento](/dbzero/vendite/funzioni/fn_contributo_arrotondamento)).
  **Positivo**: si è chiesto più del dovuto, e la prossima fattura chiede meno. **Negativo**: il contrario.
* **Governance**: audit standard per modifiche e tracciabilita`.

---

### Note operative

* Il saldo non e` un totale fiscale, ma un valore **tecnico** usato per
  determinare `arrotondamento_precedente` e `arrotondamento_attuale` in testata.
* Il tipo di documento fa parte della chiave: due tipi diversi hanno saldi separati.
* La riga si **blocca** prima di leggerla: due ricalcoli nello stesso ambito vanno in fila, e nessuno dei due
  perde il contributo dell'altro.
* Una fattura che si svuota toglie il suo contributo (`vendite.fn_svuota_fatture_by_ids`).
* L’aggiornamento del saldo deve avvenire **in modo deterministico** tramite
  funzioni dedicate (get/set), evitando aggiornamenti manuali.

---

{% include-markdown "signature-core.md" %}
