## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_modifica_ente_incasso`

> **Ultimo aggiornamento**: 16 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — la tabella che scrive
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_crea_ente_incasso](/dbzero/pagamenti/funzioni/fn_crea_ente_incasso) — il verbo della nascita
> * [pagamenti.fn_enti_incasso_colonne_ammesse](/dbzero/pagamenti/funzioni/fn_enti_incasso_colonne_ammesse) — i campi che il form compila
> * [pagamenti.trgfn_enti_incasso_guard_identita](/dbzero/pagamenti/funzioni/trgfn_enti_incasso_guard_identita) — conto, centro, tipo e prestatore di un canale usato
> * [script.fn_check_ente_incasso_ritirabile](/dbzero/script/funzioni/fn_check_ente_incasso_ritirabile) — i motivi per cui il ritiro è negato
> * [script.fn_guard_livello_area](/dbzero/script/funzioni/fn_guard_livello_area) — il permesso in prima riga
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — il canale, la sua identità e il ritiro

---

### 🎯 Scopo Principale

È il gesto «modifica il canale», **ritiro compreso**. Riceve l'id e, in `p_dati`, il solo delta:
un campo assente resta com'è, un campo a `null` si svuota, un delta vuoto non scrive niente.
Rende l'id e le colonne modificabili della riga.

Ai campi della nascita aggiunge `attivo` e `obsoleto_dal`. Il canale si ritira scrivendo
`obsoleto_dal`, e torna in uso svuotandola. Non c'è la cancellazione.

---

### Il canale si prende bloccato

Il verbo legge il canale `FOR UPDATE`. Una distinta che nasce sullo stesso canale tiene un
lucchetto che si scontra con questo: i due gesti si mettono in fila, e il secondo giudica ciò che
il primo ha scritto.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`. La prima riga chiede il livello `TUTTO` sull'area `pagamenti`. Il perimetro lo rimette
la funzione: un canale che non c'è e uno di un'altra azienda rispondono allo stesso modo.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha il livello, o non c'è un utente in sessione.
* `E_CAMPO_NON_AMMESSO` — `p_dati` nomina una colonna che il form non compila.
* `E_ENTE_INCASSO_NON_TROVATO` — il canale non c'è, o è fuori dal perimetro.
* `E_ENTE_INCASSO_IDENTITA_IMMUTABILE` — il canale ha già delle distinte.
* `E_ATTIVO_BLOCK_SI_RITIRA` — si spegne un canale con delle distinte.
* i codici del ritiro, dalla check, e quelli degli altri guard della tabella.

---

### Test

* `db/pgtap/pagamenti/test-enti-incasso-verbi-e-ritiro-v1.sql` — i casi da 10 a 19 e da 23 a 41.

---

{% include-markdown "signature-core.md" %}
