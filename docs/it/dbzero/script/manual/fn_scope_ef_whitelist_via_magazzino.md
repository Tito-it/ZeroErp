## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_whitelist_via_magazzino`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [magazzino.magazzini](/dbzero/magazzino/tabelle/magazzini) — il magazzino di cui si chiede l'emittente
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola del perimetro su un emittente
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la strada dalla riga all'emittente, modo `magazzino`
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usano le policy
> * [magazzino.fn_guard_magazzino_nel_perimetro](/dbzero/magazzino/funzioni/fn_guard_magazzino_nel_perimetro) — il guard dei verbi di magazzino
> * [magazzino.trgfn_ubicazioni_guard_parent](/dbzero/magazzino/funzioni/trgfn_ubicazioni_guard_parent) — il guard del padre di un'ubicazione
>
> Guide:
>
> * [Gestione del magazzino](/guide/gestione-magazzino)
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)

---

### 🎯 Scopo Principale

Dice se l'utente ha nel proprio perimetro l'azienda emittente di un **magazzino**. È un adattatore: chiede l'emittente al risolutore e la risposta alla regola del perimetro, senza logica propria.

---

### La strada fino all'emittente

L'emittente lo dà `script.fn_resolve_emittente_fiscale_id` col modo `magazzino`, la stessa strada che usano le policy del dominio, e lo legge da proprietario: non dipende dalla RLS del magazzino.

La risposta è quella di `script.fn_check_user_emittente_scope`, che ha le sue regole nella propria scheda: in breve, sì se l'azienda è nel perimetro dell'utente, no per un utente senza perimetro, e solo l'azienda attiva quando la sessione ne ha fissata una. Una riga che non esiste non ha emittente: la risposta è no per chi ha un perimetro, sì per chi le vede tutte (il super admin, quando la sessione non ha un'azienda attiva).

---

### Chi la usa

I verbi e i guard di magazzino, che sono `SECURITY DEFINER` e non sono filtrati dalla RLS:

* `magazzino.fn_guard_magazzino_nel_perimetro` — fuori perimetro il magazzino risulta inesistente, senza dire quale dei due casi;
* i verbi che prendono il documento `FOR UPDATE` solo se il suo magazzino è nel perimetro: le registrazioni di inventario, rettifica e trasferimento, i blocchi (`magazzino.fn_apri_blocco`, `magazzino.fn_libera_blocco`, `magazzino.fn_documento_interno_blocca`), `magazzino.fn_modifica_ubicazione`;
* `magazzino.trgfn_ubicazioni_guard_parent` — un padre fuori perimetro si rifiuta come un padre che non c'è.

---

### ⛔ Non sta nelle policy

Nessuna policy la chiama: le policy confrontano il perimetro con `script.fn_scope_ef_perimetro`, che riceve il perimetro calcolato una volta per istruzione, mentre questa funzione lo ricalcolerebbe a ogni riga. Il presidio `test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta ogni adattatore `fn_scope_ef_whitelist_via_*` in una policy.

---

### ⚠️ Che cosa oggi non copre

Altri verbi di magazzino (`magazzino.fn_modifica_magazzino`, `magazzino.fn_modifica_lotto`) chiedono il perimetro direttamente alla regola, con l'emittente letto dalla colonna del magazzino: lo stesso risultato, scritto in un secondo modo.

---

### Test

* `db/pgtap/dbops/test-comment-al-presente-v1.sql` — il suo COMMENT descrive l'oggetto al presente.

---

### Note di migrazione

* 2026-10-18 — l'emittente si chiede al risolutore invece di leggerlo sotto la RLS della riga di partenza, con le stesse risposte; nello stesso giro le policy smettono di chiamarla e passano a `script.fn_scope_ef_perimetro`.

---

{% include-markdown "signature-core.md" %}
