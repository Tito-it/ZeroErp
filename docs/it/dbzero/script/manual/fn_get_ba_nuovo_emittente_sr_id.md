## 📘 Documentazione Concettuale – Funzione `script.fn_get_ba_nuovo_emittente_sr_id`

> **Ultimo aggiornamento**: 9 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_billing_account_link_ef](/dbzero/anagrafiche/manual/trgfn_billing_account_link_ef) — il trigger che scrive il collegamento con questa azienda
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/manual/fn_get_ba_emittente_sr_id) — l'azienda di un billing account, che per quello non ancora collegato risponde con questa
> * [dbops.fn_pgtap_crea_cliente_ba](/dbzero/dbops/manual/fn_pgtap_crea_cliente_ba) — il builder dei pgTAP, che sceglie l'utility fra quelle di questa azienda
> * [anagrafiche.fn_check_decisione_iscrizione](/dbzero/anagrafiche/funzioni/fn_check_decisione_iscrizione) — chi può decidere una domanda d'iscrizione: l'operatore dell'azienda che riceverà il conto
> * [script.fn_resolve_emittente_for_user](/dbzero/script/manual/fn_resolve_emittente_for_user) — l'azienda di chi agisce
> * [script.fn_utente_di_sessione](/dbzero/script/funzioni/fn_utente_di_sessione) — l'utente della richiesta
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali_billing_account](/dbzero/anagrafiche/tabelle/emittenti_fiscali_billing_account) — dove sta l'azienda predefinita

---

### 🎯 Scopo Principale

Risponde a una domanda:

> **A quale azienda nasce legato un billing account creato adesso?**

Restituisce il `soggetto_ruolo_id` dell'azienda (l'emittente fiscale), oppure `NULL` se l'installazione non
ne ha nessuna.

---

### Logica Operativa

1. **Chi agisce.** Se c'è un utente in sessione (`app.current_user_id`), l'azienda è la sua, con la regola di
   [`script.fn_resolve_emittente_for_user`](/dbzero/script/manual/fn_resolve_emittente_for_user): l'azienda di
   lavoro scelta in sessione, se è nel suo perimetro, altrimenti quella a cui l'utente appartiene.
2. **La predefinita.** Senza utente in sessione (seed, migrazioni, job, provisioning), o se l'utente non ha
   un'azienda: l'azienda marcata `is_default`, al massimo una (`uq_emittenti_fiscali_ba_default`).
3. **Nessuna.** Senza aziende la risposta è `NULL`, e decide chi chiama: il trigger di nascita rifiuta il
   billing account (`E_EMITTENTE_DEFAULT_MISSING`), le policy leggono «nessuna azienda».

Un `app.current_user_id` che non è l'id di un utente lo rifiuta `script.fn_utente_di_sessione`
(`E_SCRIPT_CHIAMATA_NON_VALIDA`). Il parametro `p_chi` è il nome del chiamante, che il rifiuto riporta nel
registro errori.

---

### ⭐ Perché una funzione sola

La stessa scelta serve in quattro momenti, e deve dare la stessa risposta in tutti:

* il trigger di nascita la usa per **scrivere** il collegamento;
* la risoluzione dell'azienda di un billing account la usa per **rispondere** nell'istante fra l'inserimento
  e il collegamento, che è il momento in cui la policy giudica il `RETURNING`;
* il builder dei pgTAP la usa per sapere **prima** di creare il billing account a quale azienda andrà, e
  scegliere un'utility che quell'azienda gestisce: l'utility del billing account non cambia più;
* la check della decisione su una domanda d'iscrizione (`anagrafiche.fn_check_decisione_iscrizione`, che i
  due verbi dell'operatore e la coda delle domande chiamano) la usa per dire se chi agisce lavora
  sull'azienda della domanda: è l'azienda che riceverà il conto del cliente approvato.

Più copie della stessa regola prima o poi rispondono in modo diverso. Qui ce n'è una.

---

### Che cosa non fa

* **Non guarda un billing account**: risponde per uno che ancora non c'è. Per uno esistente l'azienda è il
  suo collegamento, e la dice `script.fn_get_ba_emittente_sr_id`.
* **Non applica il perimetro di chi legge**: è `SECURITY INVOKER`, e legge con gli occhi di chi la chiama,
  come i suoi chiamanti.

---

### Test

* `db/pgtap/dbops/test-fn-pgtap-crea-cliente-ba-utility-gestita-v1.sql` — in sessione l'azienda di chi agisce;
  il trigger e la risoluzione la leggono, senza ricopiare la predefinita; il builder sceglie un'utility gestita.
* `db/pgtap/script/test-ba-emittente-risoluzione-v1.sql` — i livelli della risoluzione, in sessione e senza.
* `db/pgtap/anagrafiche/test-billing-account-auto-link-ef.sql` — il collegamento alla nascita.

---

{% include-markdown "signature-core.md" %}
