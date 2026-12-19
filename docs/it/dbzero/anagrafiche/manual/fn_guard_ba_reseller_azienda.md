## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_guard_ba_reseller_azienda`

> **Ultimo aggiornamento**: 19 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il reseller che il guard giudica
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — la riga del reseller, con la sua azienda
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — l'azienda del billing account
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_guard_ba_reseller_azienda](/dbzero/anagrafiche/funzioni/trgfn_guard_ba_reseller_azienda) — il trigger differito che la chiama, sulle due tabelle
> * [anagrafiche.fn_resellers_proponibili](/dbzero/anagrafiche/funzioni/fn_resellers_proponibili) — la stessa regola detta in positivo, per il picker
> * [anagrafiche.fn_guard_albero_ba_reseller](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_reseller) — l'altro guard del reseller: una famiglia, un reseller
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account, senza guardare chi agisce
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il reseller del cliente
> * [Emittenti fiscali](/guide/emittenti-fiscali) — l'azienda del billing account

---

### 🎯 Scopo Principale

Rifiuta un billing account il cui reseller è di un'altra azienda: la riga del reseller nominata dal billing
account ha la stessa azienda del collegamento del billing account.

---

### ⭐ Perché il reseller è dell'azienda

Un reseller è una riga per azienda: lo stesso rivenditore che lavora con due aziende ha due righe, due codici,
due ritiri. Il reseller di un billing account è quindi il rivenditore **presso l'azienda che fattura**: la riga
di un'altra azienda porterebbe sulla fattura un codice e una storia che a quell'azienda non appartengono.

---

### Le due strade, giudicate al COMMIT

La regola si rompe da due lati, e il guard li copre tutti e due con lo stesso controllo:

* **il reseller dato o cambiato** sul billing account;
* **il billing account che cambia azienda**, cioè il suo collegamento che passa a un'altra azienda tenendo il
  reseller della prima.

Il controllo è differito al COMMIT. Il billing account nasce collegato a un'azienda da un trigger che scatta
dopo l'inserimento, e il verbo che lo crea, senza sessione, può cambiare quell'azienda subito dopo: l'azienda
vera si conosce solo a transazione finita.

L'azienda del billing account è quella del suo collegamento, per l'installazione: la risposta non dipende da chi
agisce. Un billing account senza reseller, o che non c'è più, non chiede niente.

---

### ⚠️ La frase non nomina il reseller

La funzione è `SECURITY DEFINER`: il reseller è sotto la row level security della sua azienda, e chi scrive non
vede quello dell'altra. Il guard legge fuori dalla policy, altrimenti troverebbe «nessun reseller» e tacerebbe.
Per lo stesso motivo il rifiuto nomina il billing account, non il reseller che chi scrive non può vedere.

---

### Codici errore

* `E_BA_RESELLER_ALTRA_AZIENDA` — il reseller del billing account è di un'altra azienda. Il campo è
  `reseller_id`, la frase porta il codice del billing account.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` (4, 5, 6, 8) — il billing account di un'azienda col
  reseller dell'altra è rifiutato, col reseller della sua passa; il cambio d'azienda che lascia il reseller di
  prima è rifiutato; il reseller ritirato presso un'azienda resta buono presso l'altra.

---

### Note di migrazione

* 2026-12-19 — nasce quando il reseller diventa una riga per azienda.

---

{% include-markdown "signature-core.md" %}
