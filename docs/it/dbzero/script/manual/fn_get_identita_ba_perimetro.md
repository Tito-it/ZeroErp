## 📘 Documentazione Concettuale – Funzione `script.fn_get_identita_ba_perimetro`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.identita_digitali](/dbzero/anagrafiche/tabelle/identita_digitali) — la veste di chi guarda: il suo cliente e la sua azienda
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — i conti che formano il perimetro
>
> Approfondimento funzioni:
>
> * [script.fn_scope_ba_perimetro](/dbzero/script/funzioni/fn_scope_ba_perimetro) — il confronto per riga col perimetro che questa calcola
> * [script.fn_conti_soggetto_ruolo_azienda](/dbzero/script/funzioni/fn_conti_soggetto_ruolo_azienda) — i conti di un cliente con un'azienda: la sede della regola
> * [script.fn_veste_utilizzabile](/dbzero/script/funzioni/fn_veste_utilizzabile) — «la veste è utilizzabile oggi»
> * [script.fn_get_identita_sr_perimetro](/dbzero/script/funzioni/fn_get_identita_sr_perimetro) — il perimetro della veste del fornitore
> * [script.fn_scope_note_cliente_perimetro](/dbzero/script/funzioni/fn_scope_note_cliente_perimetro) — le note che il cliente vede
>
> Guide:
>
> * [Architettura multi-face auth](/guide/architettura-multi-face-auth) — le vesti e i loro perimetri
> * [Contratto GUC app](/guide/contratto-guc-app) — l'identità della sessione che la policy le passa
> * [Linee guida SQL — §10 RLS](/linee-guida-sql#10-row-level-security-rls)

---

### 🎯 Scopo Principale

Il perimetro della veste `CLIENTE`: i conti del cliente della veste con l'azienda della veste, se la veste è utilizzabile
oggi; altrimenti nessun conto.

Un cliente entra nel portale **per un'azienda**: la sua veste porta il suo soggetto e l'azienda con cui lavora. Vede
quindi i documenti dei suoi conti con quell'azienda, non quelli che lo stesso soggetto ha con un'altra azienda
dell'installazione. Quali conti siano lo decide `script.fn_conti_soggetto_ruolo_azienda`: questa funzione non ricopia
la regola, la chiede.

---

### Il perimetro si calcola una volta per istruzione

La risposta dipende da chi guarda, non dalla riga. Le policy della veste `CLIENTE` la chiamano in una sottoquery non
correlata, con l'identità della sessione (`app.current_identita_id`), e PostgreSQL la valuta una volta sola per
istruzione; per ogni riga resta il confronto di `script.fn_scope_ba_perimetro`, puro e incorporato nel piano.

La policy controlla da sé che la sessione sia in veste `CLIENTE`: qui si controlla anche che l'identità passata sia una
veste `CLIENTE`, così un'identità di un'altra veste non dà conti.

---

### ⚠️ Qui `NULL` vuol dire nessuno

Al contrario del perimetro dell'operatore, dove `NULL` vuol dire «tutte le aziende» (il super admin), qui `NULL` vuol
dire **nessun conto**: una controparte non ha mai «tutto». Danno `NULL` un'identità che non c'è, che non è in veste
`CLIENTE` o che non è utilizzabile oggi; un cliente senza conti con quell'azienda dà un elenco vuoto, che vale lo
stesso. In tutti questi casi il confronto per riga risponde «no».

---

### ⭐ Legge la veste senza la RLS di chi la chiama

È `SECURITY DEFINER`: `anagrafiche.identita_digitali` ha la RLS accesa, e il perimetro non deve dipendere da quale
delle sue policy lasci vedere la riga della veste a chi guarda. Se una di quelle policy si stringe, il perimetro del
cliente non cambia. La gemella del fornitore non ha questa protezione (vedi la sua pagina).

---

### Test

* `db/pgtap/rls/test-rls-cliente-perimetro-azienda-v1.sql` e `test-rls-cliente-perimetro-ordini-v1.sql` — il cliente
  vede i conti con l'azienda della veste, non quelli con un'altra azienda.
* `db/pgtap/script/test-fn-veste-utilizzabile-v1.sql` — una veste spenta o fuori date non dà conti.
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` — la forma della policy: il perimetro in
  una sottoquery, calcolato una volta per istruzione.

---

### Note di migrazione

* 2026-12-04 — il perimetro della veste `CLIENTE` passa dal soggetto ai conti con l'azienda della veste; prima il
  cliente usava il perimetro sul soggetto, oggi riservato al fornitore.

---

{% include-markdown "signature-core.md" %}
