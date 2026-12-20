## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_check_ba_reseller_modificabile`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account di cui si chiede
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_billing_account_guard_reseller_storia](/dbzero/anagrafiche/funzioni/trgfn_billing_account_guard_reseller_storia) — il guard che la usa
> * [anagrafiche.fn_ba_ha_storia_emittente](/dbzero/anagrafiche/funzioni/fn_ba_ha_storia_emittente) — la stessa domanda, per il cambio d'azienda
> * [anagrafiche.fn_get_storia_emittente_ba](/dbzero/anagrafiche/funzioni/fn_get_storia_emittente_ba) — i documenti per famiglia, per la frase
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il reseller del cliente

---

### 🎯 Scopo Principale

Risponde se il reseller di un billing account si può ancora cambiare: sì finché il billing account non ha
documenti. Non solleva: restituisce i motivi, vuoti se si può.

---

### ⭐ Il primo documento chiude il reseller

Contano i documenti che il cambio d'azienda conta, con la stessa funzione: fattura, DDT, ordine, commessa e reso
del billing account, in qualunque stato, anche in bozza. Da lì il reseller è già nella storia del cliente (la
fattura lo ha nella chiave), e cambiarlo gliene darebbe due.

⚠️ Preventivo, offerta e contratto non contano: con un contratto firmato e nessun ordine il reseller si cambia
ancora.

La check è la metà «capability» della coppia: il guard la chiama per rifiutare, il pulsante la legge per
spegnersi, e le due risposte non possono divergere.

---

### Codici errore

* `E_BA_RESELLER_CON_STORIA` (motivo `BA_CON_STORIA`, `reason_key`
  `anagrafiche.clienti.reseller_blocco.ba_con_storia`) — il billing account ha già documenti. Il `dettaglio` porta
  il codice del billing account e il numero dei documenti, i segnaposto della frase del pulsante; i `valori` danno
  alla frase del guard l'elenco dei documenti per famiglia.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — la risposta con e senza il primo documento, la
  `reason_key`, e il rifiuto del verbo.

---

{% include-markdown "signature-core.md" %}
