## 📘 Documentazione Concettuale – Funzione `script.fn_get_emittenti_scope_sr_ids`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.emittenti_fiscali](/dbzero/anagrafiche/tabelle/emittenti_fiscali) — da cui si legge il soggetto_ruolo di ogni azienda
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — la famiglia di tabelle le cui policy la usano
>
> Approfondimento funzioni:
>
> * [script.fn_get_emittenti_scope_pk_ids](/dbzero/script/funzioni/fn_get_emittenti_scope_pk_ids) — il perimetro e le sue regole, che questa traduce
> * [script.fn_scope_ef_perimetro](/dbzero/script/funzioni/fn_scope_ef_perimetro) — il confronto col perimetro, nelle policy
> * [script.fn_get_ba_emittente_sr_id](/dbzero/script/funzioni/fn_get_ba_emittente_sr_id) — l'azienda di un conto di fatturazione, in soggetto_ruolo
>
> Guide:
>
> * [Emittenti fiscali](/guide/emittenti-fiscali) — l'assegnazione delle aziende all'operatore
> * [Soggetti e ruoli anagrafici](/guide/soggetti-e-ruoli-anagrafici) — la chiave dell'azienda e il suo soggetto_ruolo

---

### 🎯 Scopo Principale

Restituisce il perimetro emittente di un utente espresso coi soggetto_ruolo delle aziende invece che con le loro chiavi. Non ha regole proprie: le chiede tutte a `fn_get_emittenti_scope_pk_ids` e traduce il risultato.

---

### Gli stessi tre stati del perimetro

| Il perimetro in chiavi | Il risultato |
| --- | --- |
| `NULL` (tutte le aziende) | `NULL` |
| vuoto (nessuna azienda) | vuoto |
| un elenco di aziende | i soggetto_ruolo di quelle aziende |

Una chiave che non corrisponde a nessuna azienda non allarga il perimetro: se nessuna si traduce, il risultato è vuoto,
non `NULL`. L'azienda di lavoro della sessione è già applicata dalla funzione delle regole.

---

### Chi la usa

* **Le policy della famiglia del conto di fatturazione**: `anagrafiche.billing_account`, `anagrafiche.clienti`,
  `anagrafiche.identita_digitali`, `anagrafiche.istanze_dati_precontrattuali`, `anagrafiche.iscrizioni`,
  `anagrafiche.resellers`, `vendite.attivita_consumi`. La chiamano in una sottoquery, una volta per istruzione, e
  confrontano il risultato con `fn_scope_ef_perimetro` contro l'azienda della riga in soggetto_ruolo: quella del
  conto (`fn_get_ba_emittente_sr_id`) per conti, clienti, istanze e consumi, la colonna `emittente_soggetto_ruolo_id`
  per identità, iscrizioni e rivenditori.
* **L'adattatore del conto** `fn_scope_ef_whitelist_via_efba`, per la domanda su un conto solo.
* **Il backend**, per le liste che filtrano a mano su una colonna in soggetto_ruolo.

I documenti che portano l'azienda in soggetto_ruolo (fatture, commesse, listini) **non** la usano: le loro policy
partono dal perimetro in chiavi e ricavano l'azienda della riga col risolutore. Le due strade danno la stessa risposta.

---

### Test

* `db/pgtap/script/test-fn-get-emittenti-scope-pk-ids-and-parity.sql` — la parità con il perimetro in chiavi.
* `db/pgtap/script/test-scope-emittenti-fail-closed-v1.sql` — vuoto, non `NULL`, quando non c'è niente da vedere.
* `db/pgtap/script/test-emittente-attivo-impersonazione-scope.sql` — l'azienda di lavoro arriva anche qui.

---

### Note di migrazione

* 2026-05-02 — smette di ripetere i controlli e li chiede alla funzione in chiavi (`refactor-emittente-id-canonico`).
* 2026-08-04 — una traduzione vuota dà l'insieme vuoto, non `NULL`.

---

{% include-markdown "signature-core.md" %}
