## 📘 Documentazione Concettuale – Tabella `anagrafiche.bank_branches`

> **Ultimo aggiornamento**: 12 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_ruoli](/dbzero/anagrafiche/tabelle/soggetti_ruoli) — il ruolo `BANK_B` della banca, a cui la filiale appartiene
> * [anagrafiche.conti_bancari](/dbzero/anagrafiche/tabelle/conti_bancari) — i conti, che nominano tutti una filiale
> * [pagamenti.enti_incasso](/dbzero/pagamenti/tabelle/enti_incasso) — i canali di incasso, che nominano la filiale
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_bank_branches_normalize](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_normalize) — codici e BIC nella forma di confronto
> * [anagrafiche.trgfn_bank_branches_guard_unica_per_paese](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_unica_per_paese) — lo sportello esiste una volta nel paese
> * [anagrafiche.trgfn_bank_branches_guard_iban_conti](/dbzero/anagrafiche/funzioni/trgfn_bank_branches_guard_iban_conti) — i codici restano quelli degli IBAN dei conti
> * [anagrafiche.trgfn_bank_guard_ruolo_bank_branches](/dbzero/anagrafiche/funzioni/trgfn_bank_guard_ruolo_bank_branches) — il ruolo della filiale è una banca
> * [dbops.trgfn_prevent_deactivate_if_children](/dbzero/dbops/funzioni/trgfn_prevent_deactivate_if_children) — una filiale usata non si spegne
> * [script.trgfn_delete_block_by_guc](/dbzero/script/funzioni/trgfn_delete_block_by_guc) — una filiale non si cancella
>
> Guide:
>
> * [Gestione dei conti bancari](/guide/gestione-conti-bancari) — il registro degli IBAN e i suoi legami

---

### 🎯 Scopo Principale

`anagrafiche.bank_branches` è il catalogo delle filiali delle banche: ogni riga è uno sportello, col suo codice
banca, il suo codice filiale e il suo BIC, sotto il ruolo «istituto di credito» del soggetto che è la banca.

---

### La banca è un ruolo, la filiale è una sua riga

Una banca è un soggetto come gli altri, con il ruolo `BANK_B` («istituti di credito»). Le sue filiali stanno qui,
e ognuna nomina quel ruolo con `soggetto_ruolo_id`: il guard di ruolo rifiuta un ruolo di altro tipo. È l'unica
specializzazione di ruolo in cui più righe stanno sotto lo stesso ruolo: una banca ha tutte le sue filiali.

La filiale è identificata dal ruolo della banca più la coppia codice banca e codice filiale
(`uq_bank_branches_soggetto_ruolo_bank_branch_code`); lo sportello, poi, esiste una volta sola nel paese della
banca, sotto qualunque soggetto (vedi il blocco in fondo). In Italia i due codici sono l'ABI e il CAB; il modello
non li lega a un paese: sono da 1 a 16 lettere o cifre (`chk_bank_branches_codici_fmt`). Il BIC è facoltativo, e
quando c'è ha 8 o 11 caratteri (`check_bank_branches_bic_swift_fmt`). Codici e BIC si scrivono come si leggono: la
normalizzazione li porta nella forma di confronto prima di ogni controllo. `name` è la descrizione completa, banca e filiale, per le
schermate e le stampe.

---

### Chi la usa

* **I conti bancari.** Ogni conto nomina la sua filiale, obbligatoriamente: un IBAN non entra nel registro senza
  la banca che lo tiene.
* **I canali di incasso** (`pagamenti.enti_incasso`), che nominano la filiale su cui arrivano i soldi.

---

### ⛔ Una filiale usata non si spegne, e nessuna si cancella

* **Lo spegnimento.** `attivo` toglie la filiale dall'uso senza perderla. Non si spegne finché un conto **attivo**
  o un canale di incasso **attivo** la nomina (`E_ATTIVO_BLOCK_CHILDREN_ACTIVE`): prima si spengono loro. Dal verso
  opposto, un conto attivo non si scrive su una filiale spenta: lo controlla il conto, al COMMIT.
* **La cancellazione.** È rifiutata sempre, salvo che la sessione abbia acceso l'interruttore di manutenzione dei
  ruoli: la filiale è un dato che altri nominano, e il suo ritiro è lo spegnimento.

---

### Codici errore

* `E_FILIALE_DUPLICATA` — lo stesso sportello (codice della banca e codice della filiale) esiste già nel paese
  della banca.
* `E_FILIALE_CODICI_CONTI_INCOERENTI` — i codici nuovi non sono quelli che gli IBAN dei conti della filiale portano.
* `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` — la filiale si spegne mentre un conto o un canale d'incasso attivo la nomina.

---

### Test

* `db/pgtap/anagrafiche/test-conti-bancari-forma-e-legami-v1.sql` (12-16) — i codici che non cambiano sotto i
  conti, la filiale salvata normalizzata, lo sportello unico nel paese e libero in un altro paese.

* `db/pgtap/anagrafiche/create-soggetto-bank-branches.sql` — un soggetto banca col ruolo `BANK_B` e una sua
  filiale, attiva, coi codici attesi.
* `dbops.fn_pgtap_crea_filiale_bancaria` è l'aiuto con cui le altre prove costruiscono la filiale su cui agganciare
  i loro conti.

---

### Note di migrazione

* 2026-11-14 — l'indice dedicato a `soggetto_ruolo_id` è tolto: lo serve il vincolo unico, che comincia con quella
  colonna.

---

{% include-markdown "it/dbzero/anagrafiche/_filiale-e-iban.md" %}

---

{% include-markdown "signature-core.md" %}
