## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_identita_digitali_guard_conto_azienda`

> **Ultimo aggiornamento**: 14 dicembre 2026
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
> * [anagrafiche.trgfn_efba_guard_vesti_accese_conto](/dbzero/anagrafiche/funzioni/trgfn_efba_guard_vesti_accese_conto) — lo stesso rifiuto dal lato del conto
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

Il trigger scatta quando la veste nasce, quando cambiano il suo ruolo d'impresa, il suo tipo o la sua azienda, e
quando si accende o si spegne, ma giudica al COMMIT: il conto e la veste possono nascere nella stessa transazione,
in qualunque ordine. Al COMMIT rilegge la riga com'è in quel momento: una veste cancellata, o che non è più
`CLIENTE`, non si controlla.

---

### La nascita, la chiave e l'accensione

* Alla **nascita** e a ogni **cambio della chiave** la veste si controlla anche spenta: l'invito sull'azienda
  sbagliata si ferma subito.
* All'**accensione** si controlla: una veste rimasta su un'azienda dove il conto non c'è più (il conto è passato a
  un'altra azienda mentre lei era spenta o revocata) non si riaccende, né col link dell'invito né con la conferma
  di un'iscrizione.
* Un cambio che lascia la chiave e trova la veste **spenta** non si controlla: la revoca e lo spegnimento passano
  sempre.

Il conto che cambia azienda sotto una veste **accesa** lo ferma, con lo stesso codice,
[anagrafiche.trgfn_efba_guard_vesti_accese_conto](/dbzero/anagrafiche/funzioni/trgfn_efba_guard_vesti_accese_conto).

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
* `db/pgtap/anagrafiche/test-veste-cliente-conto-che-cambia-v1.sql` (4, 6, 7) — la revoca e il nuovo invito di una veste spenta su
  un'azienda senza conti passano; la veste che si riaccende lì si ferma.
* Il rifiuto sulla veste che cambia azienda non ha un caso pgTAP.

---

{% include-markdown "it/dbzero/anagrafiche/_veste-esterna.md" %}

---

{% include-markdown "signature-core.md" %}
