## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_commessa`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.commesse](/dbzero/vendite/tabelle/commesse) — la commessa di cui si chiede l'emittente
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola del perimetro su un emittente
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la strada dalla riga all'emittente, modo `commessa`
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usano le policy
> * [vendite.fn_annulla_commessa](/dbzero/vendite/funzioni/fn_annulla_commessa) — un verbo che la usa
> * [vendite.fn_cambia_stato_commessa](/dbzero/vendite/funzioni/fn_cambia_stato_commessa) — l'altro verbo che la usa
>
> Guide:
>
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)

---

### 🎯 Scopo Principale

Dice se l'utente ha nel proprio perimetro l'azienda emittente di una **commessa**. È un adattatore: chiede l'emittente al risolutore e la risposta alla regola del perimetro, senza logica propria.

---

### La strada fino all'emittente

L'emittente lo dà `script.fn_resolve_emittente_fiscale_id` col modo `commessa`, che legge da proprietario e quindi non dipende dalla RLS della commessa. La funzione non passa da altri adattatori.

La risposta è quella di `script.fn_check_user_emittente_scope`, che ha le sue regole nella propria scheda: in breve, sì se l'azienda è nel perimetro dell'utente, no per un utente senza perimetro, e solo l'azienda attiva quando la sessione ne ha fissata una. Una riga che non esiste non ha emittente: la risposta è no per chi ha un perimetro, sì per chi le vede tutte (il super admin, quando la sessione non ha un'azienda attiva).

---

### Chi la usa

I verbi della commessa, `vendite.fn_annulla_commessa` e `vendite.fn_cambia_stato_commessa`. Sono `SECURITY DEFINER` e la RLS non li filtra: rimettono il perimetro scrivendo la funzione nella condizione con cui prendono la commessa `FOR UPDATE`. Una commessa fuori perimetro risulta così inesistente, e non viene bloccata.

---

### ⛔ Non sta nelle policy

Nessuna policy la chiama: le policy confrontano il perimetro con `script.fn_scope_ef_perimetro`, che riceve il perimetro calcolato una volta per istruzione, mentre questa funzione lo ricalcolerebbe a ogni riga. Il presidio `test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta ogni adattatore `fn_scope_ef_whitelist_via_*` in una policy.

---

### ⚠️ Che cosa oggi non copre

La stessa domanda, risolutore più regola del perimetro, è scritta anche direttamente nei corpi di altre funzioni, con il modo scritto a mano: ci sono quindi due scritture della stessa composizione, e i commenti delle copie si sono già allontanati dal codice.

---

### Note di migrazione

* 2026-10-18 — l'emittente si chiede al risolutore invece di leggerlo sotto la RLS della riga di partenza, con le stesse risposte; nello stesso giro le policy smettono di chiamarla e passano a `script.fn_scope_ef_perimetro`.

---

{% include-markdown "signature-core.md" %}
