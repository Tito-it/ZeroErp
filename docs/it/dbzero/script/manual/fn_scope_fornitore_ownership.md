## 📘 Documentazione Concettuale – Funzione `script.fn_scope_fornitore_ownership`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste del fornitore
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il fornitore di cui si chiede
> * [config.scope_policy](/dbzero/config/tabelle/scope_policy) — il registro che la nomina come funzione della regola `FORNITORE_OWNERSHIP`
>
> Approfondimento funzioni:
>
> * [script.fn_get_identita_sr_perimetro](/dbzero/script/funzioni/fn_get_identita_sr_perimetro) — il soggetto della veste, che le policy usano direttamente
> * [script.fn_scope_sr_perimetro](/dbzero/script/funzioni/fn_scope_sr_perimetro) — il confronto del fornitore col soggetto della veste
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — quando una veste è utilizzabile oggi
>
> Guide:
>
> * [Architettura Multi-Face Auth](/guide/architettura-multi-face-auth) — le vesti e il registro delle regole di scope
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Dice se una veste di fornitore è il fornitore indicato: è la funzione della regola `FORNITORE_OWNERSHIP` nel registro `config.scope_policy`, e compone i due building block che le policy del fornitore usano direttamente.

---

### Il fornitore vede solo i dati che lo riguardano

La risposta è sì solo se la veste è `FORNITORE_PORTALE`, è utilizzabile oggi (accesa, nelle sue date, soggetto
attivo), e il fornitore indicato è il soggetto_ruolo della veste. In ogni altro caso la risposta è no: veste mancante,
inesistente o non utilizzabile, veste di un altro tipo, fornitore diverso.

Il controllo sul tipo di veste è della funzione, non della policy: la regola regge anche chiamata da sola, senza
contare su come è nata la veste.

---

### Una regola, scritta nei building block

La regola sta in due funzioni, che le policy di controparte chiamano direttamente (per esempio quelle di
`acquisti.ordini` e `acquisti.ddt`):

* `fn_get_identita_sr_perimetro` nella veste `FORNITORE_PORTALE`, il soggetto della veste, calcolato una volta per
  istruzione;
* `fn_scope_sr_perimetro`, il confronto del fornitore della riga con quel soggetto.

Questa funzione li compone per la domanda su una riga sola.

---

### ⚠️ Che cosa oggi non copre

* **Nessuno la chiama.** Nessuna policy, nessuna funzione e nessun file del backend la usa: la nominano solo la riga
  `FORNITORE_OWNERSHIP` di `config.scope_policy` e i pgTAP. Quel registro, a sua volta, non lo legge nessun oggetto
  del database: non governa le policy.

---

### Test

* `db/pgtap/script/test-fn-scope-fornitore-ownership.sql` — le risposte, caso per caso.

---

### Note di migrazione

* 2026-10-07 — la veste deve essere utilizzabile oggi, non solo accesa (`brief-db-veste-utilizzabile`).
* 2026-10-21 — diventa la composizione dei building block delle policy di controparte, e le policy degli acquisti
  smettono di chiamarla (`brief-db-perimetro-una-volta-famiglie-residue`).

---

{% include-markdown "signature-core.md" %}
