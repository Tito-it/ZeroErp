## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_ruoli_guard_indirizzi_required`

> **Ultimo aggiornamento**: 4 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — la tabella su cui è montato
> * [anagrafiche.indirizzi](/dbzero/anagrafiche/tabelle/indirizzi) — gli indirizzi che il ruolo deve avere
> * [config.tipi_ruolo_tipi_indirizzo](/dbzero/config/tabelle/tipi_ruolo_tipi_indirizzo) — la matrice del tipo di ruolo
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_indirizzi_obbligatori_ruolo](/dbzero/anagrafiche/funzioni/fn_guard_indirizzi_obbligatori_ruolo) — il controllo, a cui delega
> * [anagrafiche.fn_indirizzi_obbligatori_ruolo](/dbzero/anagrafiche/funzioni/fn_indirizzi_obbligatori_ruolo) — il requisito, sulla natura del soggetto
> * [anagrafiche.trgfn_indirizzi_guard_obbligatori_ruolo](/dbzero/anagrafiche/funzioni/trgfn_indirizzi_guard_obbligatori_ruolo) — lo stesso controllo quando un indirizzo se ne va
> * [anagrafiche.trgfn_soggetti_guard_obbligatori_ruoli](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_obbligatori_ruoli) — lo stesso controllo quando cambia la natura
> * [anagrafiche.trgfn_soggetti_guard_indirizzi_required](/dbzero/anagrafiche/funzioni/trgfn_soggetti_guard_indirizzi_required) — il gemello del livello soggetto
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la regola R9, gli indirizzi obbligatori

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_ruoli_guard_indirizzi_required` controlla, alla conferma della transazione, che il
ruolo scritto abbia gli indirizzi che il suo tipo di ruolo chiede sulla natura del soggetto, o il loro ripiego.

---

### Quando scatta

È montato su `anagrafiche.soggetti_ruoli` da un constraint trigger differito all'INSERT,
`trg_soggetti_ruoli_a10_guard_indirizzi_required_ins`: copre la nascita del ruolo, che riceve i suoi indirizzi
nella stessa transazione (di solito dalla copia degli obbligatori di
[fn_crea_indirizzi_ruolo](/dbzero/anagrafiche/funzioni/fn_crea_indirizzi_ruolo)). Un UPDATE non lo fa scattare:
il tipo di ruolo e il soggetto sono bloccati, e nessuna colonna del ruolo cambia il requisito.

Il trigger passa il ruolo, e `NULL` come `tx_id`, a `anagrafiche.fn_guard_indirizzi_obbligatori_ruolo`, la sede unica
del controllo del livello ruolo, che chiamano anche il trigger della cancellazione di un indirizzo e quello del
cambio di natura del soggetto. Qui il tipo che esce non c'è: si giudicano tutte le righe del requisito.

---

{% include-markdown "it/dbzero/anagrafiche/_indirizzi-obbligatori.md" %}

---

### Un requisito nuovo non blocca chi esiste

Una riga della matrice che diventa obbligatoria o entra nella sua validità vale per i ruoli che nascono dopo:
un ruolo che esiste resta scrivibile, anche se gli manca l'indirizzo che la riga nuova chiede. Lo si giudica di
nuovo al cambio di natura del soggetto, e i mancanti li dice al form
`anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli`.

---

### Codici errore

* `E_INDIRIZZO_OBBLIGATORIO_MANCANTE` — manca un indirizzo che il requisito del ruolo chiede; lo solleva
  `anagrafiche.fn_guard_indirizzi_obbligatori_ruolo`, sul primo tipo mancante.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzo-obbligatorio-mancante-frase-v1.sql` — il codice del livello ruolo e la
  frase intera, senza ripiego e col ripiego.
* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-ripiego-e-cancellazione-v1.sql` — il trigger che chiama il
  guard senza copie della regola, il fornitore privato che nasce completo col solo ripiego.
* `db/pgtap/anagrafiche/create-cliente.sql` — il cliente che nasce coi suoi indirizzi obbligatori.
* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-requisito-nuovo-v1.sql` (6) — sul ruolo a cui un obbligatorio
  nato dopo chiede un indirizzo che non ha, una scrittura su un'altra colonna passa.

---

### Note di migrazione

* 2026-11-17 — il controllo passa in `anagrafiche.fn_guard_indirizzi_obbligatori_ruolo`, sul requisito letto
  sulla natura del soggetto, condiviso coi trigger della cancellazione di un indirizzo e del cambio di natura;
  la frase nomina ruolo e tipi per descrizione.
* 2026-11-24 — il montaggio scatta alla sola nascita del ruolo (prima a ogni UPDATE): una riga di matrice nata dopo
  non ferma più la scrittura del ruolo su un'altra colonna.
* 2026-12-04 — passa `NULL` come `tx_id`, e il log del rifiuto prende la transazione in corso: il `tx_id` della
  riga è la sua scrittura precedente quando il controllo scatta (linee guida SQL §5).

---

{% include-markdown "signature-core.md" %}
