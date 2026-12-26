## 📘 Documentazione Concettuale – Tabella `anagrafiche.istanze_utilities`

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti](/dbzero/anagrafiche/tabelle/soggetti) — il titolare della fornitura
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — uno per utility dell'istanza, nasce con lei
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — un cliente per billing account
> * [anagrafiche.pdp](/dbzero/anagrafiche/tabelle/pdp) — il punto fisico a cui l'istanza si lega
> * [anagrafiche.indirizzi_dettaglio](/dbzero/anagrafiche/tabelle/indirizzi_dettaglio) — il luogo della fornitura
> * [anagrafiche.istanze_dati_precontrattuali](/dbzero/anagrafiche/tabelle/istanze_dati_precontrattuali) — i dati tecnici per coppia (istanza, utility)
> * [anagrafiche.catasto_unita_immobiliari](/dbzero/anagrafiche/tabelle/catasto_unita_immobiliari) — l'unità catastale dell'istanza
>
> Approfondimento viste:
>
> * [anagrafiche.vw_istanze_utilities_dettaglio](/dbzero/anagrafiche/views/vw_istanze_utilities_dettaglio) — l'istanza con soggetto, PDP e indirizzo
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_istanze_utilities_require_utility_dichiarata](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_require_utility_dichiarata) — l'istanza nasce col suo billing account
> * [anagrafiche.fn_guard_istanza_ba_emittente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_ba_emittente) — un'istanza, un'azienda emittente
> * [anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza) — chi scrive la catena `parent_istanza_id`
> * [anagrafiche.fn_guard_istanza_pdp_con_cliente](/dbzero/anagrafiche/funzioni/fn_guard_istanza_pdp_con_cliente) — un'istanza con un cliente non cambia PDP
> * [anagrafiche.fn_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/fn_guard_pdp_in_servizio) — su un PDP staccato o dismesso non nasce una fornitura
> * [anagrafiche.fn_guard_istanza_fittizia_una_utility](/dbzero/anagrafiche/funzioni/fn_guard_istanza_fittizia_una_utility) — un'istanza fittizia ha una sola utility
> * [anagrafiche.trgfn_clienti_sync_pdp](/dbzero/anagrafiche/funzioni/trgfn_clienti_sync_pdp) — il cliente copia il PDP dell'istanza
> * [anagrafiche.trgfn_istanze_utilities_guard_clienti_chiave](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_guard_clienti_chiave) — l'istanza che entra o esce dalle fittizie
> * [anagrafiche.trgfn_iu_sync_catasto_unita_indirizzo](/dbzero/anagrafiche/funzioni/trgfn_iu_sync_catasto_unita_indirizzo) — il catasto segue l'indirizzo
> * [anagrafiche.trgfn_iu_clone_catasto_from_parent](/dbzero/anagrafiche/funzioni/trgfn_iu_clone_catasto_from_parent) — il catasto clonato dall'istanza precedente
> * [anagrafiche.trgfn_istanze_utilities_gen_codice](/dbzero/anagrafiche/funzioni/trgfn_istanze_utilities_gen_codice) — il codice generato
>
> Guide:
>
> * [Gestione delle istanze utility](/guide/gestione-delle-istanze-utility) — il racconto del modello
> * [Generazione di un cliente](/guide/generazione-cliente) — come l'istanza diventa cliente

---

### 🎯 Scopo Principale

`anagrafiche.istanze_utilities` registra una fornitura: un soggetto, in un luogo, con una o più utility. È il
punto di giunzione a cui si agganciano billing account, clienti, dati precontrattuali, indirizzi, contatti,
conti, pratiche e documenti di vendita.

---

### Un'istanza ha un billing account per utility, e un cliente per billing account

Le utility di un'istanza non stanno sulla riga: le dichiarano i suoi billing account, uno per utility. Un
cliente è di un billing account (`uq_clienti_billing_account`), e un'istanza ha quindi tanti clienti quante
sono le sue utility attivate, nel tempo anche di più.

* **L'istanza nasce col suo billing account.** Al COMMIT un'istanza appena nata deve averne almeno uno
  (`E_ISTANZA_SENZA_BA`). Dopo non lo perde: un billing account non si cancella (`E_BA_NON_SI_CANCELLA`, il
  suo cliente si annulla) e non passa a un'altra istanza (`E_BA_ISTANZA_IMMUTABILE`).
* **Un'istanza, un'azienda.** I billing account di un'istanza sono tutti della stessa azienda emittente.
* **Sullo stesso PDP non si sovrappongono due clienti.** Lo dicono un guard su `clienti` (`E_PDP_OCCUPATO`) e, per due
  scritture contemporanee, l'esclusione per periodo `ex_clienti_no_overlap_stesso_pdp`, non un vincolo
  dell'istanza: due istanze possono puntare allo stesso PDP, con clienti in periodi diversi.

---

### ⛔ La fornitura non cambia titolare

Il soggetto dell'istanza è bloccato (`E_ISTANZA_SOGGETTO_IMMUTABILE`), come il codice
(`E_CODICE_NON_MODIFICABILE`). Un nuovo intestatario è una nuova istanza, il subentro; una fornitura creata
sul soggetto sbagliato si annulla e si ricrea. Su questo blocco si appoggiano i guard che chiedono «questa
istanza è dello stesso soggetto della riga?» su indirizzi, conti del ruolo, contatti e billing account: dato
che il soggetto dell'istanza non cambia, basta giudicare la riga che si scrive.

Il soggetto deve essere attivo, e così l'indirizzo, alla nascita e a ogni cambio della colonna: i due
controlli sono differiti al COMMIT.

---

### Istanza vera e istanza fittizia

* Un'istanza **vera** (`fittizia = false`) ha sempre un indirizzo (`chk_istanza_fittizia_indirizzo`).
* Un'istanza **fittizia** nasce per la creazione manuale del cliente, senza un luogo da dichiarare:
  l'indirizzo può mancare, e non può avere un PDP (`chk_iu_pdp_not_fittizia`).
* Il passaggio fra le due rigiudica al COMMIT la chiave unica dei clienti dell'istanza, perché fra le
  fittizie vale la regola «un cliente manuale per soggetto, utility e azienda».

`proprietario_inquilino` dice se il titolare occupa il luogo da proprietario (`P`) o da inquilino (`I`, il
default).

---

### Il PDP è dello stesso indirizzo

`pdp_id` è facoltativo e, quando c'è, richiede l'indirizzo (`chk_iu_pdp_requires_address`). La chiave
esterna composta `fk_iu_pdp_id_addr` lo lega alla coppia (PDP, indirizzo): il PDP collegato è per forza
quello del luogo dell'istanza. Con un PDP per utility e indirizzo (`uq_pdp_addr_utility`), un luogo ha al più
un PDP per ogni utility.

Il collegamento non giudica la utility: che il PDP sia della utility del cliente lo controlla la scrittura
del cliente, che copia il PDP dell'istanza sulla sua riga. Giudica invece lo stato del PDP: un'istanza non
nasce su un PDP staccato o dismesso e non ci passa (`E_PDP_FUORI_SERVIZIO`). Lo stato del PDP dice solo se il
punto è in esercizio, staccato o dismesso, e lo decide la rete: non segue i clienti, la cui occupazione la
dice il loro periodo.

Un'istanza che ha almeno un cliente non cambia PDP e non lo perde (`E_ISTANZA_PDP_CON_CLIENTE`); il primo PDP
di un'istanza nata senza passa, e si copia subito sui suoi clienti. Le tre regole fra istanza, PDP e servizio
sono raccontate nella scheda di [anagrafiche.fn_guard_pdp_in_servizio](/dbzero/anagrafiche/funzioni/fn_guard_pdp_in_servizio).

---

### La catena delle istanze

`parent_istanza_id` lega un'istanza a quella che l'ha preceduta, sullo stesso PDP o, per le istanze
fittizie, sulla stessa chiave soggetto, utility e azienda. Non la sceglie chi scrive l'istanza: la calcola il
database dai clienti che sono o sono stati una fornitura, in fila per prima attivazione e, a parità, per id
dell'istanza. Un'istanza vera senza PDP, o senza clienti, resta senza precedente, e un'istanza non può essere
la precedente di sé stessa (`chk_istanze_utilities_parent_non_se_stessa`).

Il ricalcolo scatta dai clienti (nascita, data di attivazione, stato, cancellazione), dall'istanza
(cambio di PDP, ingresso o uscita dalle fittizie) e dal collegamento del billing account all'azienda. Il
racconto intero, coi perimetri, i trigger e i lucchetti, sta nella scheda di
[anagrafiche.fn_ricalcola_catena_dell_istanza](/dbzero/anagrafiche/funzioni/fn_ricalcola_catena_dell_istanza).

---

### Il catasto dell'istanza

Un'unità catastale è di un'istanza sola: lo scrive l'indice unico parziale
`uq_istanze_utilities_catasto_unita_immobiliare`, sulle sole righe con l'unità. Un'istanza senza unità è
ammessa, e l'indice copre anche la chiave esterna verso `catasto_unita_immobiliari`.

Quattro trigger, dopo la scrittura, fanno seguire il catasto all'istanza:

* `trg_istanze_utilities_z40_sync_catasto_unita_indirizzo_ins` e `_upd` — alla nascita con unità e civico, e al
  cambio di unità o di civico, la ponte fra unità e civici segue l'istanza: la coppia di prima esce, l'unità che
  nessuno nomina più si cancella, la coppia nuova entra.
* `trg_istanze_utilities_z50_clone_catasto_from_parent_ins` e `_upd` — quando nasce il legame con l'istanza
  precedente (alla nascita con la precedente già scritta, o al cambio della precedente), l'istanza senza unità e
  col civico riceve una copia dell'unità della precedente. Una riscrittura uguale della precedente non clona.

Il racconto del catasto sta nella guida [Il catasto delle istanze](/guide/catasto-delle-istanze).

---

### Il codice

Il codice si genera dalla configurazione `istanze_utilities` di `config.sistema_codici` quando chi scrive non
lo passa, si salva nella forma normalizzata (maiuscolo) ed è unico (`uq_istanze_utilities_codice`).

---

### ⚠️ Che cosa oggi non copre

* **La cancellazione dell'istanza non tocca la sua unità catastale**, che resta senza nessuno che la nomini.
* **Nessuno storico.** La tabella non ha il trigger di storico: una modifica dell'istanza (indirizzo, PDP,
  catena) non lascia la versione di prima.
* **Le chiavi esterne non dicono che cosa succede alla cancellazione.** Hanno solo `ON UPDATE CASCADE`: la
  cancellazione di un'istanza ancora nominata da un'altra tabella la ferma la chiave esterna della figlia,
  con un errore tecnico e non con un codice di catalogo.

---

### Codici errore

* `E_ISTANZA_SENZA_BA` — al COMMIT, un'istanza appena nata senza billing account.
* `E_ISTANZA_SOGGETTO_IMMUTABILE` — cambio del soggetto.
* `E_CODICE_NON_MODIFICABILE` — cambio del codice.
* `E_PDP_FUORI_SERVIZIO` — l'istanza nasce su un PDP staccato o dismesso, o ci passa.
* `E_ISTANZA_PDP_CON_CLIENTE` — un'istanza con almeno un cliente cambia o perde il PDP.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — lo stesso, quando chi agisce non vede nessuno di quei clienti.

---

### Test

* `db/pgtap/anagrafiche/test-istanza-nasce-col-ba-v1.sql` — l'istanza senza BA, il BA che non si cancella
  (né l'ultimo, né insieme all'istanza: `E_BA_NON_SI_CANCELLA`), un'istanza un'azienda, la coppia bloccata.
* `db/pgtap/anagrafiche/test-create-istanza-from-pdp.sql` — l'istanza legata al PDP del suo indirizzo.
* `db/pgtap/anagrafiche/test-istanza-cliente-chain.sql` — la catena delle istanze sullo stesso PDP.
* `db/pgtap/anagrafiche/test-catena-istanze-v1.sql` — la catena sul PDP e sulla chiave delle fittizie,
  l'istanza con cliente che non cambia PDP, il primo PDP che si copia sul cliente.
* `db/pgtap/anagrafiche/test-pdp-in-servizio-e-occupazione-v1.sql` — l'istanza che non nasce su un PDP
  dismesso.
* `db/pgtap/anagrafiche/test-simula-subentro.sql` — il subentro: nuova istanza sullo stesso PDP, la catena e
  il catasto clonato.
* `db/pgtap/anagrafiche/test-catasto-unita-della-sua-istanza-v1.sql` — un'unità per istanza, il clone quando
  nasce il legame con la precedente, la ponte e l'unità lasciata che seguono l'istanza.

---

### Note di migrazione

* 2026-10-08 — l'istanza nasce col suo billing account; prima bastava un satellite qualunque fra BA, dati
  precontrattuali e cliente.
* 2026-10-14 — la catena vale anche fra le istanze fittizie, per chiave soggetto, utility e azienda.
* 2026-11-25 — un'unità catastale per istanza, con un indice unico; i trigger del catasto scattano al cambio di
  valore, il clone anche alla nascita, e prendono i nomi `trg_istanze_utilities_z40_…` e `trg_istanze_utilities_z50_…`.
* Il modello «un'istanza, al massimo un cliente», con un vincolo unico sull'istanza in `clienti`, non c'è
  più: il vincolo unico del cliente è sul billing account.

---

{% include-markdown "signature-core.md" %}
