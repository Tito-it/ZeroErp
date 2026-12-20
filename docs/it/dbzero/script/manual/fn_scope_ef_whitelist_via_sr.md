## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_sr`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — il legame fra il soggetto-ruolo e l'azienda emittente
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola del perimetro su un emittente
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la strada dalla riga all'emittente, modo `soggetto_ruolo`
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usano le policy
> * [anagrafiche.fn_guard_gestione_veste](/dbzero/anagrafiche/funzioni/fn_guard_gestione_veste) — uno dei controlli anagrafici che la usano
>
> Guide:
>
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici)
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti)
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)

---

### 🎯 Scopo Principale

Dice se l'utente ha nel proprio perimetro l'azienda emittente indicata col suo **soggetto-ruolo**, la forma in cui fatture, lotti e altri documenti scrivono l'emittente. È un adattatore: traduce il soggetto-ruolo nell'azienda e chiede la risposta alla regola del perimetro.

---

### La strada fino all'emittente

La traduzione la fa `script.fn_resolve_emittente_fiscale_id` col modo `soggetto_ruolo`, che legge da proprietario. Un soggetto-ruolo che non è un'azienda emittente non si traduce, e l'emittente risulta vuoto.

La risposta è quella di `script.fn_check_user_emittente_scope`, che ha le sue regole nella propria scheda: in breve, sì se l'azienda è nel perimetro dell'utente, no per un utente senza perimetro, e solo l'azienda attiva quando la sessione ne ha fissata una. Una riga che non esiste non ha emittente: la risposta è no per chi ha un perimetro, sì per chi le vede tutte (il super admin, quando la sessione non ha un'azienda attiva).

---

### Chi la usa

* Tre controlli dell'anagrafica: `anagrafiche.fn_guard_gestione_veste`, `anagrafiche.fn_check_verifica_soggetto`, `anagrafiche.fn_check_correzione_id_fiscale`, sulle aziende con cui il soggetto ha rapporti.
* Il backend dei pagamenti (`pagamenti_repository.py`), per sapere se un'azienda è nel perimetro dell'utente in sessione.

---

### ⛔ Non sta nelle policy

Nessuna policy la chiama: le policy confrontano il perimetro con `script.fn_scope_ef_perimetro`, che riceve il perimetro calcolato una volta per istruzione, mentre questa funzione lo ricalcolerebbe a ogni riga. Il presidio `test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta ogni adattatore `fn_scope_ef_whitelist_via_*` in una policy.

---

### ⚠️ Che cosa oggi non copre

La stessa domanda, risolutore col modo `soggetto_ruolo` più regola del perimetro, è scritta anche direttamente in altri verbi: `pagamenti.fn_conferma_sistemazione`, `pagamenti.fn_annulla_sistemazione`, `pagamenti.fn_modifica_ente_incasso`, `vendite.fn_applica_cancellazione_fondo_fattura`. Due scritture della stessa composizione.

---

### Test

* `db/pgtap/script/test-fn-scope-ef-whitelist.sql` — l'azienda nel perimetro dà sì, un soggetto-ruolo che non è un'azienda dà no.
* `db/pgtap/script/test-emittente-attivo-impersonazione-scope.sql` — con un'azienda attiva in sessione, un soggetto-ruolo che non si traduce dà no.

---

### Note di migrazione

* 2026-10-18 — l'emittente si chiede al risolutore invece di leggerlo sotto la RLS della riga di partenza, con le stesse risposte; nello stesso giro le policy smettono di chiamarla e passano a `script.fn_scope_ef_perimetro`.

---

{% include-markdown "signature-core.md" %}
