## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_fattura`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la fattura di cui si chiede l'emittente
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola del perimetro su un emittente
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la strada dalla riga all'emittente, modo `fattura`
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usano le policy
> * [vendite.fn_fattura_proietta_stato](/dbzero/vendite/funzioni/fn_fattura_proietta_stato) — il verbo dello stato della fattura
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — uno dei verbi del lotto che la usano
> * [script.fn_resolve_controparte_ba_id](/dbzero/script/funzioni/fn_resolve_controparte_ba_id) — la strada del cliente, modo `fattura`
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione)
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)

---

### 🎯 Scopo Principale

Dice se l'utente ha nel proprio perimetro l'azienda emittente di una **fattura**. È un adattatore: chiede l'emittente al risolutore e la risposta alla regola del perimetro, senza logica propria.

---

### La strada fino all'emittente

L'emittente lo dà `script.fn_resolve_emittente_fiscale_id` col modo `fattura`, che legge da proprietario e quindi non dipende dalla RLS della fattura. La funzione non passa da `fn_scope_ef_whitelist_via_sr` né da altri adattatori.

La risposta è quella di `script.fn_check_user_emittente_scope`, che ha le sue regole nella propria scheda: in breve, sì se l'azienda è nel perimetro dell'utente, no per un utente senza perimetro, e solo l'azienda attiva quando la sessione ne ha fissata una. Una riga che non esiste non ha emittente: la risposta è no per chi ha un perimetro, sì per chi le vede tutte (il super admin, quando la sessione non ha un'azienda attiva).

Per lo scope del **cliente** la stessa strada la fa il modo `fattura` di `script.fn_resolve_controparte_ba_id`, che dà il conto della fattura invece dell'azienda.

---

### Chi la usa

I verbi di vendite che toccano una fattura: `vendite.fn_fattura_proietta_stato`, che prende la fattura `FOR UPDATE` solo se è nel perimetro, e i verbi del lotto di fatturazione che lavorano sulle sue fatture (`vendite.fn_elimina_fattura_da_lotto`, `vendite.fn_riporta_lotto_a_draft`, `vendite.fn_annulla_lotto_da_draft`). Sono `SECURITY DEFINER` e la RLS non li filtra: la funzione rimette il perimetro, e una fattura fuori perimetro risulta inesistente.

---

### ⛔ Non sta nelle policy

Nessuna policy la chiama: le policy confrontano il perimetro con `script.fn_scope_ef_perimetro`, che riceve il perimetro calcolato una volta per istruzione, mentre questa funzione lo ricalcolerebbe a ogni riga. Il presidio `test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta ogni adattatore `fn_scope_ef_whitelist_via_*` in una policy.

---

### ⚠️ Che cosa oggi non copre

La stessa domanda, risolutore col modo `fattura` più regola del perimetro, è scritta anche direttamente in altri verbi: i verbi di pagamenti che abbinano o prenotano fatture (`pagamenti.fn_crea_sistemazione`, `pagamenti.fn_prenota_fatture_distinta`, `pagamenti.fn_get_cliente_fattura_da_abbinare`, `pagamenti.fn_get_ripensamento_fuori_capienza`) e `vendite.fn_sync_contabili_fondo_fattura`. Due scritture della stessa composizione, e i commenti delle copie si sono già allontanati dal codice.

---

### Test

* `db/pgtap/rls/test-rls-fatture-residuo.sql`, `db/pgtap/rls/test-rls-fatture-stampa-coda.sql` — il perimetro delle tabelle della fattura, che oggi passa da `script.fn_scope_ef_perimetro`; la funzione vi compare solo nei commenti.

---

### Note di migrazione

* 2026-10-18 — l'emittente si chiede al risolutore invece di leggerlo sotto la RLS della riga di partenza, con le stesse risposte; nello stesso giro le policy smettono di chiamarla e passano a `script.fn_scope_ef_perimetro`.
* 2026-12-04 — per lo scope del cliente la strada della fattura è il modo `fattura` di `script.fn_resolve_controparte_ba_id`; prima la davano `fn_resolve_controparte_sr_id` e, ancora prima, `fn_scope_ba_ownership_via_fattura`, tutte e due ritirate.

---

{% include-markdown "signature-core.md" %}
