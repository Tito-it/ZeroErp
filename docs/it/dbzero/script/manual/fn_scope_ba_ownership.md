## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ba_ownership`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti di cui si chiede
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste del cliente
> * [config.scope_policy](/dbzero/config/tabelle/scope_policy) — il registro che la nomina come funzione della regola `BA_OWNERSHIP`
>
> Approfondimento funzioni:
>
> * [script.fn_get_identita_ba_perimetro](/dbzero/script/funzioni/fn_get_identita_ba_perimetro) — i conti della veste, che le policy usano direttamente
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il confronto del conto coi conti della veste
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste è utilizzabile oggi
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti e il registro delle regole di scope
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Dice se una veste di cliente vede un certo conto di fatturazione: è la funzione della regola `BA_OWNERSHIP` nel registro `config.scope_policy`, e compone i due building block che le policy del cliente usano direttamente.

---

### Il conto è della veste se è del suo cliente con la sua azienda

La risposta è sì solo se la veste è `CLIENTE`, è utilizzabile oggi (accesa, nelle sue date, soggetto attivo), e il
conto è fra i conti del suo cliente con l'azienda della veste. La veste del cliente è per azienda: lo stesso cliente
con un conto sull'azienda A e uno sulla B ha una veste per ciascuna, e da quella su A il conto su B non si vede.

In ogni altro caso la risposta è no: veste mancante, inesistente o non utilizzabile, veste di un altro tipo, conto
mancante o inesistente, conto di un altro cliente o di un'altra azienda.

Il controllo sul tipo di veste è della funzione, non della policy: la regola regge anche chiamata da sola.

---

### Una regola, scritta nei building block

La regola sta in due funzioni, che le policy del cliente chiamano direttamente:

* `fn_get_identita_ba_perimetro`, i conti della veste, calcolati una volta per istruzione;
* `fn_scope_ba_perimetro`, il confronto del conto della riga con quei conti.

Questa funzione li compone per la domanda su un conto solo. Portale e shop sono una porta sola, l'area clienti: non
serve una regola a parte per i dati nati da un canale.

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la chiama.** Nessuna policy, nessuna funzione e nessun file del backend la usa: la nominano solo la riga
  `BA_OWNERSHIP` di `config.scope_policy` e i pgTAP. Quel registro, a sua volta, non lo legge nessun oggetto del
  database: non governa le policy.

---

### Test

* `db/pgtap/script/test-fn-scope-ba-ownership.sql` — le risposte, caso per caso.
* `db/pgtap/rls/test-fn-scope-ba-ownership-ruolo-aware.sql` — la veste di un altro tipo non vede i conti.

---

### Note di migrazione

* 2026-10-07 — la veste deve essere utilizzabile oggi, non solo accesa.
* 2026-12-04 — la regola passa dal soggetto del cliente ai conti del cliente con l'azienda della veste; le vesti
  `CLIENTE_PORTALE` e `SHOP_CUSTOMER` diventano una, `CLIENTE`.

---

{% include-markdown "signature-core.md" %}
