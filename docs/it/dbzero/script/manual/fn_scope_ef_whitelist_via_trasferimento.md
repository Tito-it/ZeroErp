## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_trasferimento`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.trasferimenti](/dbzero/magazzino/tabelle/trasferimenti) — la riga da cui si risale all'emittente
> * [dbops.emittente_modi](/dbzero/dbops/tabelle/emittente_modi) — il registro dei modi, fra cui `trasferimento`
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola del perimetro su un emittente
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la strada dalla riga all'emittente, modo `trasferimento`
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usano le policy
> * [magazzino.trgfn_trasferimenti_guard_stesso_emittente](/dbzero/magazzino/funzioni/trgfn_trasferimenti_guard_stesso_emittente) — partenza e destinazione dello stesso emittente
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino)
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)

---

### 🎯 Scopo Principale

Dice se l'utente ha nel proprio perimetro l'azienda emittente di un **trasferimento**. È un adattatore: chiede l'emittente al risolutore e la risposta alla regola del perimetro, senza logica propria.

---

### La strada fino all'emittente

L'emittente lo dà `script.fn_resolve_emittente_fiscale_id` col modo `trasferimento`, che legge da proprietario e quindi non dipende dalla RLS della riga di partenza. L'emittente è quello del magazzino di **partenza**. Una risalita basta: il guard `magazzino.trgfn_trasferimenti_guard_stesso_emittente` vuole la destinazione dello stesso emittente.

La risposta è quella di `script.fn_check_user_emittente_scope`, che ha le sue regole nella propria scheda: in breve, sì se l'azienda è nel perimetro dell'utente, no per un utente senza perimetro, e solo l'azienda attiva quando la sessione ne ha fissata una. Una riga che non esiste non ha emittente: la risposta è no per chi ha un perimetro, sì per chi le vede tutte (il super admin, quando la sessione non ha un'azienda attiva).

---

### ⚠️ Che cosa oggi non copre

Nessun oggetto del database la usa, né il backend: nessuna policy, nessun verbo, nessun guard. Le policy della tabella e delle sue figlie confrontano il perimetro con `script.fn_scope_ef_perimetro`, che riceve l'emittente dallo stesso risolutore; chi deve chiedere il perimetro su una riga sola scrive la stessa composizione (risolutore più regola del perimetro) per conto suo.

---

### Note di migrazione

* 2026-10-18 — l'emittente si chiede al risolutore invece di leggerlo sotto la RLS della riga di partenza; nello stesso giro le policy smettono di chiamarla e passano a `script.fn_scope_ef_perimetro`.

---

{% include-markdown "signature-core.md" %}
