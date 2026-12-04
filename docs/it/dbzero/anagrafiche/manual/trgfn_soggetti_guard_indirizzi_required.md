## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_guard_indirizzi_required`

> **Ultimo aggiornamento**: 4 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — la tabella su cui è montato
> * [anagrafiche.indirizzi_soggetti](/dbzero/anagrafiche/tabelle/indirizzi_soggetti) — gli indirizzi che il soggetto deve avere
> * [config.tipi_soggetto_dettaglio_tipi_indirizzo](/dbzero/config/tabelle/tipi_soggetto_dettaglio_tipi_indirizzo) — la matrice della natura, coi tipi obbligatori
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_guard_indirizzi_obbligatori_soggetto](/dbzero/anagrafiche/funzioni/fn_guard_indirizzi_obbligatori_soggetto) — il controllo, a cui delega
> * [anagrafiche.trgfn_indirizzi_soggetti_guard_obbligatori_soggetto](/dbzero/anagrafiche/funzioni/trgfn_indirizzi_soggetti_guard_obbligatori_soggetto) — lo stesso controllo quando un indirizzo se ne va
> * [anagrafiche.trgfn_soggetti_ruoli_guard_indirizzi_required](/dbzero/anagrafiche/funzioni/trgfn_soggetti_ruoli_guard_indirizzi_required) — il gemello del livello ruolo
>
> Guide:
>
> * [Gestione degli indirizzi](/guide/gestione-degli-indirizzi) — la regola R9, gli indirizzi obbligatori

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_guard_indirizzi_required` controlla, alla conferma della transazione, che il
soggetto scritto abbia gli indirizzi che la sua natura dichiara obbligatori, o il loro ripiego.

---

### Quando scatta

È montato su `anagrafiche.soggetti` da due constraint trigger differiti, che scattano quando il requisito si
applica:

* `trg_soggetti_a10_guard_indirizzi_required_ins`, all'INSERT: la nascita del soggetto, che riceve i suoi
  indirizzi nella stessa transazione;
* `trg_soggetti_a10_guard_indirizzi_required_upd`, all'UPDATE che cambia la natura: la natura nuova può chiedere
  tipi che quella di prima non chiedeva.

Si giudica lo stato finale, alla conferma. Una scrittura che non cambia la natura non rigiudica il soggetto.

Il trigger non decide niente: passa il soggetto, e `NULL` come `tx_id`, a
`anagrafiche.fn_guard_indirizzi_obbligatori_soggetto`, la sede unica del controllo del livello soggetto, che
chiama anche il trigger della cancellazione di un indirizzo, col tipo che esce. Qui il tipo non c'è: si giudicano
tutte le righe obbligatorie della natura. Un soggetto senza natura non deve avere niente.

---

{% include-markdown "it/dbzero/anagrafiche/_indirizzi-obbligatori.md" %}

---

### Un requisito nuovo non blocca chi esiste

Il requisito può cambiare senza che si scriva il soggetto: una riga della matrice che diventa obbligatoria, che
entra nella sua validità, che si aggiunge. Come per i tipi ammessi, vale per le scritture che toccano il
requisito: un soggetto che esiste resta scrivibile su ogni altra colonna, anche se gli manca l'indirizzo che la
riga nuova chiede. Lo si giudica al prossimo cambio di natura, e i mancanti li dice al form
`anagrafiche.fn_indirizzi_obbligatori_mancanti_soggetto_e_ruoli`.

---

### Codici errore

* `E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO` — manca un indirizzo che la natura chiede; lo solleva
  `anagrafiche.fn_guard_indirizzi_obbligatori_soggetto`, sul primo tipo mancante.

---

### Test

* `db/pgtap/anagrafiche/test-indirizzo-obbligatorio-mancante-frase-v1.sql` — il codice del livello soggetto e la
  frase intera, col tipo richiesto senza ripiego e col ripiego, su una riga obbligatoria costruita dal test.
* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-ripiego-e-cancellazione-v1.sql` — il trigger che chiama il
  guard senza copie della regola, e la società che perde la sede legale.
* `db/pgtap/anagrafiche/test-indirizzi-obbligatori-requisito-nuovo-v1.sql` (3) — sul soggetto a cui un obbligatorio
  nato dopo chiede un indirizzo che non ha, una scrittura su un'altra colonna passa.

---

### Note di migrazione

* 2026-11-17 — il controllo passa in `anagrafiche.fn_guard_indirizzi_obbligatori_soggetto`, condiviso col
  trigger della cancellazione di un indirizzo; il codice diventa proprio del livello soggetto, distinto da
  quello del ruolo, e la frase nomina natura e tipi per descrizione.
* 2026-11-24 — i montaggi diventano due, all'INSERT e al cambio di natura (prima uno solo, a ogni UPDATE): una riga
  di matrice nata dopo non ferma più la scrittura del soggetto su un'altra colonna.
* 2026-12-04 — passa `NULL` come `tx_id`, e il log del rifiuto prende la transazione in corso: il `tx_id` della
  riga è la sua scrittura precedente quando il controllo scatta (linee guida SQL §5).

---

{% include-markdown "signature-core.md" %}
