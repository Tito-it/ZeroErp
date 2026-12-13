## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_identita_digitali_guard_conto_azienda`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste su cui scatta
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti del cliente
>
> Approfondimento funzioni:
>
> * [script.fn_conti_soggetto_ruolo_azienda](/dbzero/script/funzioni/fn_conti_soggetto_ruolo_azienda) — i conti di un ruolo con un'azienda
> * [anagrafiche.fn_crea_veste](/dbzero/anagrafiche/funzioni/fn_crea_veste) — la madre della veste esterna
>
> Guide:
>
> * [Risorse umane e accessi](/guide/risorse-umane-e-accessi) — i guard della veste

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_identita_digitali_guard_conto_azienda` è il guard per cui una veste `CLIENTE`, alla fine della
transazione, ha almeno un billing account del suo ruolo d'impresa con la sua azienda.

---

### Differito, e rilegge la riga

Il trigger scatta quando la veste nasce e quando cambiano il suo ruolo d'impresa, il suo tipo o la sua azienda, ma
giudica al COMMIT: il conto e la veste possono nascere nella stessa transazione, in qualunque ordine. Al COMMIT
rilegge la riga com'è in quel momento: una veste cancellata, o che non è più `CLIENTE`, non si controlla.

Gira come proprietario: al COMMIT la sessione può essere quella anonima della conferma di una domanda d'iscrizione,
che sotto la row level security non vedrebbe la veste, e non vederla vorrebbe dire tacere.

---

### Codici errore

* `E_VESTE_AZIENDA_SENZA_CONTO` — la veste `CLIENTE` è su un'azienda con cui il suo cliente non ha conti; il campo è
  l'azienda della veste.

---

### Test

* `db/pgtap/anagrafiche/test-fn-crea-veste-e-invito-v1.sql` (14) — l'invito su un ruolo cliente senza conto con
  l'azienda: `E_VESTE_AZIENDA_SENZA_CONTO`, coi vincoli resi immediati.
* `db/pgtap/rls/test-rls-vesti-scope-emittente-v1.sql` (16) — è `SECURITY DEFINER`, col `search_path` fissato, e
  PUBLIC non la esegue.
* Il rifiuto `E_VESTE_AZIENDA_SENZA_CONTO` lo prova in pgTAP solo l'invito: nessun test lo prova sulla veste che
  cambia azienda.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
