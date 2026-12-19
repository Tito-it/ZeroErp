## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_assegna_reseller_billing_account`

> **Ultimo aggiornamento**: 19 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la famiglia a cui si dà il reseller
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — il reseller che si dà
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_albero_ba_reseller](/dbzero/anagrafiche/funzioni/fn_guard_albero_ba_reseller) — padre e figli con lo stesso reseller
> * [anagrafiche.fn_check_ba_reseller_modificabile](/dbzero/anagrafiche/funzioni/fn_check_ba_reseller_modificabile) — il reseller si cambia finché non ci sono documenti
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il reseller del cliente

---

### 🎯 Scopo Principale

Dà un reseller, o lo toglie, a una **famiglia intera** di billing account: il padre e tutti i suoi figli, in
un'istruzione sola. Si chiama col padre o con uno qualunque dei figli. Restituisce quante righe ha cambiato.

---

### ⭐ Perché un verbo per la famiglia

Una famiglia ha un reseller solo. Cambiare il reseller di un billing account alla volta fallirebbe al primo
passo: per un istante padre e figlio avrebbero reseller diversi, e il guard dell'albero lo rifiuta. Il verbo
cambia tutte le righe insieme, e il guard giudica la famiglia quando è già coerente.

Le righe che hanno già quel reseller non si toccano: riassegnare lo stesso reseller restituisce zero.

---

### Che cosa giudicano gli altri

* **Il primo documento.** Un billing account della famiglia che ha già documenti ferma tutto
  (`E_BA_RESELLER_CON_STORIA`): lo dice il suo guard, a ogni riga.
* **Il reseller ritirato.** Su una famiglia che esiste un reseller ritirato non è rifiutato: il ritiro ferma solo
  le nascite.
* **L'azienda del reseller.** Il reseller (`p_reseller_id`, la riga di `anagrafiche.resellers`) dev'essere
  dell'azienda della famiglia: alla conferma lo giudica `anagrafiche.fn_guard_ba_reseller_azienda`
  (`E_BA_RESELLER_ALTRA_AZIENDA`). Quelli che si possono dare li propone `anagrafiche.fn_resellers_proponibili`.
* **Il permesso.** La funzione gira coi permessi di chi la chiama, e sotto la sua RLS: un billing account che
  non vede non esiste.

---

### Codici errore

* `E_SCRIPT_CHIAMATA_NON_VALIDA` — il billing account non è passato, o non è un id valido.
* `E_BILLING_ACCOUNT_NOT_FOUND` — il billing account non c'è, o chi chiama non lo vede.

Gli altri li sollevano i guard del billing account.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-billing-account-v1.sql` — la famiglia intera dal figlio, la riassegnazione
  che non tocca niente, il rifiuto dopo il primo documento.

---

{% include-markdown "signature-core.md" %}
