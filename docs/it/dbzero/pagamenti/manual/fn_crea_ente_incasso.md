## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_crea_ente_incasso`

> **Ultimo aggiornamento**: 17 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella che scrive
> * [anagrafiche.soggetti_ruoli_conti_bancari](/dbzero/anagrafiche/tabelle/soggetti_ruoli_conti_bancari) — il conto, da cui viene l'azienda
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_modifica_ente_incasso](/dbzero/pagamenti/funzioni/fn_modifica_ente_incasso) — il verbo della modifica e del ritiro
> * [pagamenti.fn_enti_incasso_colonne_ammesse](/dbzero/pagamenti/funzioni/fn_enti_incasso_colonne_ammesse) — i campi che il form compila
> * [pagamenti.trgfn_enti_incasso_emittente](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_emittente) — l'azienda dal conto
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il permesso in prima riga
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

È il gesto «nuovo canale d'incasso». Riceve i campi del form in `p_dati` e rende l'id del canale.

Il canale nasce **acceso e non ritirato**: `attivo` e `obsoleto_dal` non sono campi della nascita.
Un campo assente, o mandato a `null`, prende il valore predefinito della colonna. I `null` **dentro** `regole_match` e
`meta` sono dati di chi compila, e restano ([script.fn_togli_chiavi_null](/dbzero/script/funzioni/fn_togli_chiavi_null)).

---

### ⭐ L'azienda non si sceglie

L'azienda del canale è il titolare del suo conto: la scrive la tabella. Mandarla è
`E_CAMPO_NON_AMMESSO`. Il conto di un'azienda fuori dal perimetro di chi agisce è
`E_SCOPE_EMITTENTE`.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`. La prima riga chiede il livello `TUTTO` sull'area `pagamenti`.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello, o non c'è un utente in sessione.
* `E_CAMPO_NON_AMMESSO` — `p_dati` nomina una colonna che il form non compila.
* `E_SCOPE_EMITTENTE` — il conto è di un'azienda fuori dal perimetro.
* `uq_enti_incasso_emittente_codice` — il codice c'è già in quell'azienda.
* i codici dei guard della tabella: conto, centro, prestatore.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i casi da 1 a 9, e il 48 sui `null`.
* `db/pgtap/rls/test-rls-pagamenti-perimetro.sql` — sul proprio conto sì, su quello di un'altra azienda no.

---

{% include-markdown "signature-core.md" %}
