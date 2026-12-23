## 📘 Documentazione Concettuale – Funzione `script.fn_scope_ef_via`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [config.user_emittenti_fiscali](/dbzero/config/tabelle/user_emittenti_fiscali) — l'azienda su cui un operatore può lavorare
>
> Approfondimento funzioni:
>
> * [script.fn_check_user_emittente_scope](/dbzero/script/funzioni/fn_check_user_emittente_scope) — la regola del perimetro su un emittente
> * [script.fn_resolve_emittente_fiscale_id](/dbzero/script/funzioni/fn_resolve_emittente_fiscale_id) — la strada dalla riga all'emittente, un modo per ogni tipo di riga
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto che usano le policy
> * [dbops.fn_genera_risolutori_emittente](/dbzero/dbops/funzioni/fn_genera_risolutori_emittente) — genera il risolutore dal registro dei modi
> * [script.fn_scope_ef_whitelist_via_sr](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_sr) — la stessa domanda col modo `soggetto_ruolo` già scelto, per il backend
> * [script.fn_scope_ef_whitelist_via_efba](/dbzero/script/funzioni/fn_scope_ef_whitelist_via_efba) — la domanda sul conto, che non è un modo
>
> Guide:
>
> * [Linee guida SQL — §10.3 la logica di scope](/linee-guida-sql#103-logica-di-scope-in-funzioni-scriptfn_scope_)
> * [Gestione del magazzino](/guide/gestione-magazzino)

---

### 🎯 Scopo Principale

Risponde a una domanda sola: **l'utente ha nel proprio perimetro l'azienda emittente di questa riga?** La riga si indica con due argomenti: il **modo** (che tipo di riga è: `fattura`, `ordine`, `commessa`, `magazzino`, `contabile`, `soggetto_ruolo`…) e il **valore** (il suo id).

È la domanda che fanno i verbi, i guard e le funzioni di lettura `SECURITY DEFINER`, cioè tutto ciò che la RLS non filtra e che deve rimettere il perimetro da sé.

---

### Come risponde

Non ha regole proprie. Compone due funzioni:

1. `script.fn_resolve_emittente_fiscale_id(modo, valore)` trova l'azienda della riga. Legge da proprietario, quindi non dipende dalla RLS della riga.
2. `script.fn_check_user_emittente_scope(utente, azienda)` dice se quell'azienda è nel perimetro dell'utente.

I modi ammessi sono le righe del registro `dbops.emittente_modi`. Un modo che non è nel registro non dà «no»: solleva `E_PARAMETRO_INVALIDO`, così un nome sbagliato si vede subito.

---

### ⭐ Non risponde mai «non so»

La risposta è sempre sì o no, mai vuota. Chi la chiama non la avvolge in un `COALESCE`:

| Caso | Risposta |
| --- | --- |
| l'azienda della riga è nel perimetro dell'utente | sì |
| l'azienda della riga è fuori dal perimetro | no |
| utente assente | no |
| utente senza perimetro | no |
| valore assente, o riga che non esiste, per chi ha un perimetro | no |
| la sessione ha un'azienda attiva e la riga è di un'altra, o non esiste | no, per chiunque |
| riga che non esiste, per chi vede tutte le aziende e non ne ha una attiva | **sì** |

⚠️ L'ultimo caso conta: per il super admin senza azienda attiva una riga inesistente risulta «nel perimetro». Che la riga non esista lo dice chi chiama, leggendola. I verbi lo fanno già: prendono la riga con questa funzione nella condizione, e una riga non trovata è «inesistente o fuori perimetro», senza distinguere.

---

### Chi la usa

* I verbi dei documenti di vendita (annullo, cambio di stato, lotto di fatturazione, fattura, listino), che prendono la riga `FOR UPDATE` solo se è nel perimetro.
* I verbi e i guard di magazzino, col modo `magazzino`.
* I verbi di pagamenti, coi modi `contabile`, `fattura` e `soggetto_ruolo`.
* Tre controlli dell'anagrafica, col modo `soggetto_ruolo`.

---

### ⛔ Non sta nelle policy

Una policy che la chiamasse ricalcolerebbe il perimetro a ogni riga. Le policy calcolano il perimetro una volta per istruzione e lo confrontano con `script.fn_scope_ef_perimetro`. Il presidio `test-scope-ef-perimetro-una-volta-per-istruzione-v1` rifiuta questa funzione in una policy.

---

### ⛔ La composizione non si riscrive sul posto

Chi deve fare questa domanda chiama questa funzione. Scrivere a mano `fn_check_user_emittente_scope` sopra `fn_resolve_emittente_fiscale_id` è la stessa cosa in una seconda copia: il pgTAP della funzione elenca chi lo fa, e ammette solo questa funzione e `fn_scope_ef_whitelist_via_sr`.

---

### ⚠️ Che cosa oggi non copre

* `script.fn_scope_ef_whitelist_via_sr` fa la stessa domanda col modo `soggetto_ruolo` già scelto. Resta perché il backend dei pagamenti la chiama per nome.
* La domanda sul **conto** (`script.fn_scope_ef_whitelist_via_efba`) non è un modo: l'azienda di un conto non è un fatto della riga.
* Alcuni verbi di magazzino (`magazzino.fn_modifica_magazzino`, `magazzino.fn_modifica_lotto`) leggono l'azienda dalla colonna e chiedono direttamente alla regola del perimetro: lo stesso risultato, senza passare dal risolutore.

---

### Test

* `db/pgtap/script/test-fn-scope-ef-via-v1.sql` — le risposte della tabella sopra, ogni modo del registro, il modo sbagliato che solleva, e l'elenco di chi scrive la composizione.
* `db/pgtap/dbops/test-emittente-modi-registro-v1.sql` — ogni modo passato a questa funzione è una riga del registro.
* `db/pgtap/rls/test-rls-lotti-satelliti.sql`, `db/pgtap/rls/test-rls-listini-satelliti.sql` — i modi `lotto` e `listino_versione` nei due versi: la propria riga sì, quella di un'altra azienda no.

---

### Note di migrazione

* 2026-12-23 — nasce al posto di undici funzioni `script.fn_scope_ef_whitelist_via_<documento>` (commessa, contratto, ddt, fattura, listino_versione, lotto, magazzino, offerta, ordine, preventivo, reso), uguali fra loro tranne il modo, e della stessa composizione scritta a mano in quindici verbi. Le risposte non cambiano.

---

{% include-markdown "signature-core.md" %}
