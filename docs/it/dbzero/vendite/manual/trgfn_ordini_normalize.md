## 📘 Documentazione Concettuale – Trigger function `vendite.trgfn_ordini_normalize`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — la testata che normalizza
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il cliente da cui prende ciò che manca
>
> Approfondimento funzioni:
>
> * [script.fn_cliente_dal_billing_account](/dbzero/script/funzioni/fn_cliente_dal_billing_account) — ruolo del cliente e utility dal billing account
> * [vendite.trgfn_ordini_gen_numero](/dbzero/vendite/funzioni/trgfn_ordini_gen_numero) — il numero, che arriva prima
> * [vendite.trgfn_ddt_normalize](/dbzero/vendite/funzioni/trgfn_ddt_normalize) — la gemella della bolla

---

### 🎯 Scopo Principale

Completa la testata dell'ordine prima che si salvi: anno e data, il momento della fatturazione, il ruolo del cliente e la utility.

---

### Le tre regole

1. **Anno e data**, all'inserimento: se il numero c'è e anno o data mancano, prende quelli del giorno operativo (`script.fn_data_operativa`). Di norma non serve: il numero lo dà il
   trigger di numerazione, con il suo anno.
2. **Il momento della fatturazione** (`fatturazione_trigger`), all'inserimento: vale ciò che dice la **testata**; se non dice niente, ciò che il billing account prevede per gli
   ordini; se tace anche lui, `CONFERMATO`.
3. **Ruolo del cliente e utility**, all'inserimento e su una modifica che tocca utility, ruolo o billing account: sono **copie** di ciò che il billing account dice. Se mancano si
   scrivono, se dissentono l'ordine è rifiutato (`E_DOC_CLIENTE_DIVERSO_DA_BA`).

---

### ⭐ Il vuoto vuol dire «non ho scelto»

Per il momento della fatturazione la colonna non ha un valore predefinito, di proposito. Con un predefinito chi non sceglie risulterebbe aver scelto `CONFERMATO`, e ciò che il
cliente prevede non varrebbe mai.

---

### Su una modifica resta la sola utility

Billing account e ruolo del cliente non cambiano dopo la nascita dell'ordine: li ferma prima il blocco di colonna (`E_ORD_CLIENTE_IMMUTABILE`). In bozza la regola 3 giudica quindi la
sola utility, che non può allontanarsi da quella del billing account. Fuori bozza anche la utility è ferma.

Per la stessa ragione il momento della fatturazione non si eredita di nuovo: il cliente da cui prenderlo non cambia.

---

### ⚠️ Che cosa oggi non copre

* **L'anno di un numero arrivato da fuori non guarda la data dell'ordine.** Chi crea un ordine col numero e senza l'anno riceve l'anno del giorno operativo, anche se la data
  dell'ordine è di un altro anno, e l'anno fa parte della chiave del documento. (OR-5)

---

### Codici errore

* `E_DOC_CLIENTE_DIVERSO_DA_BA` — ruolo del cliente o utility non sono quelli del billing account.

---

### Test

* `db/pgtap/vendite/test-ordini-fatturazione-trigger-eredita-v1.sql` — la precedenza fra testata, billing account e ripiego.
* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — utility e ruolo che seguono il billing account, e quelli che dissentono.
* `db/pgtap/vendite/test-ordini-lock-cliente.sql` — il cliente immutabile.

---

### Note di migrazione

* 2026-06-04 — il cliente dell'ordine diventa immutabile: esce il ramo che rileggeva il momento della fatturazione al cambio di billing account.
* 2026-08-17 — la scelta della testata vince su quella del billing account; prima era sovrascritta sempre.
* 2026-10-10 — ruolo del cliente e utility dalla funzione comune (brief-db-esecutivi-ba-coppia).

---

{% include-markdown "signature-core.md" %}
