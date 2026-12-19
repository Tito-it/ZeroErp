## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_resellers_proponibili`

> **Ultimo aggiornamento**: 19 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.resellers](/dbzero/anagrafiche/tabelle/resellers) — le righe che propone
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il billing account per cui propone
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_assegna_reseller_billing_account](/dbzero/anagrafiche/funzioni/fn_assegna_reseller_billing_account) — il verbo che riceve la scelta
> * [anagrafiche.fn_guard_ba_reseller_azienda](/dbzero/anagrafiche/funzioni/fn_guard_ba_reseller_azienda) — il guard dell'azienda, di cui il picker è il rovescio
> * [script.fn_get_ba_emittente_sr_id_installazione](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id_installazione) — l'azienda del billing account
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — il reseller del cliente

---

### 🎯 Scopo Principale

Il picker del reseller di un billing account: i reseller della sua azienda, accesi e non ritirati, in ordine di
codice.

---

### ⭐ La regola dei guard, detta in positivo

La lista propone esattamente le righe che il billing account può prendere senza un rifiuto: della sua azienda (il
guard dell'azienda), non ritirate alla data operativa (il guard del ritirato), accese (il blocco del reseller
spento). Non è una seconda regola: un picker che proponesse di più farebbe solo rifiutare il salvataggio, uno
che proponesse di meno nasconderebbe una scelta lecita.

Il valore restituito come `reseller_id` è quello della colonna del billing account e del verbo che la assegna.

---

### Che cosa non propone

* **Il reseller già dato e poi ritirato** non torna nella lista: lo mostra la riga del billing account, che lo
  tiene.
* **Un billing account che non c'è**, o che chi chiama non vede, non ha proposte. Il controllo è esplicito: per
  un billing account inesistente il risolutore dell'azienda risponde con l'azienda predefinita, e senza il
  controllo il picker ne proporrebbe i reseller.

Gira coi permessi di chi chiama: la row level security del reseller vale anche qui, e la lista è dell'operatore
dell'azienda. Non solleva errori.

---

### Test

* `db/pgtap/anagrafiche/test-reseller-per-azienda-v1.sql` (10, 17) — i reseller accesi e non ritirati
  dell'azienda del billing account; per un billing account che non c'è nessuna riga, anche se l'azienda
  predefinita ha un reseller acceso.

---

### Note di migrazione

* 2026-12-19 — nasce quando il reseller diventa una riga per azienda.

---

{% include-markdown "signature-core.md" %}
