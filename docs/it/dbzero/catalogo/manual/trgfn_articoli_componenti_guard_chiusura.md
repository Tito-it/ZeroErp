## 📘 Documentazione Concettuale – Trigger function `catalogo.trgfn_articoli_componenti_guard_chiusura`

> **Ultimo aggiornamento**: 27 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [catalogo.articoli_componenti](/dbzero/catalogo/tabelle/articoli_componenti) — la distinta di cui giudica la chiusura
>
> Approfondimento viste:
>
> * [catalogo.vw_articoli_componenti_dettaglio](/dbzero/catalogo/views/vw_articoli_componenti_dettaglio) — le capability di chiusura offerte al frontend, dalla stessa regola
>
> Approfondimento funzioni:
>
> * [script.fn_storia_datata_chiusura](/dbzero/script/funzioni/fn_storia_datata_chiusura) — la regola della chiusura, in una sede sola
> * [catalogo.trgfn_articoli_componenti_guard_legame_chiuso](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_legame_chiuso) — un legame già finito non si tocca: parla prima
> * [catalogo.trgfn_articoli_componenti_guard_componente](/dbzero/catalogo/funzioni/trgfn_articoli_componenti_guard_componente) — giudica la fine che si allontana, come composizione nuova
> * [script.trgfn_guard_date_validita](/dbzero/script/funzioni/trgfn_guard_date_validita) — giudica l'ordine delle date, che qui non si guarda
> * [script.fn_data_operativa](/dbzero/script/funzioni/fn_data_operativa) — il giorno aziendale, a cui si misura «già passato»
> * [script.fn_log_and_raise_error](/dbzero/script/funzioni/fn_log_and_raise_error) — registra e solleva l'errore
> * [catalogo.fn_chiudi_legame_distinta](/dbzero/catalogo/funzioni/fn_chiudi_legame_distinta) — il verbo che chiude un legame coi suoi prezzi bundle
> * [script.fn_check_legame_distinta_chiudibile](/dbzero/script/funzioni/fn_check_legame_distinta_chiudibile) — perché un legame non si chiude, per i suoi prezzi
>
> Guide:
>
> * [La distinta dei kit](/guide/distinta-dei-kit#4-la-distinta-e-una-storia) — chiudi e nuova versione

---

### 🎯 Scopo Principale

Giudica la **chiusura** di un legame di distinta, cioè la fine nuova (`valido_al`): non deve togliere giorni già
passati, e non deve lasciar fuori prezzi bundle senza dirlo. È un guard di valore (fase `a10`), montato solo quando la
fine cambia.

L'immutabilità del legame sta altrove, e parla prima:

* i campi di struttura (`prodotto_id`, `componente_id`, `coeff_qta`, `obbligatorio`, `esposizione_in_fattura`,
  `valido_dal`) li ferma il **lucchetto delle colonne**, dal registro `dbops.automation_lock_columns`
  (`E_BOM_MODIFICA_VIETATA`), e il form li legge come non modificabili dallo stesso registro;
* il DELETE lo rifiuta `script.trgfn_prevent_modification_generic` (`E_BOM_MODIFICA_VIETATA`): un legame non si
  elimina, si chiude;
* un legame la cui fine è già passata non si tocca più: lo dice
  `catalogo.trgfn_articoli_componenti_guard_legame_chiuso`, in `a03` (`E_BOM_LEGAME_CHIUSO`).

Così le commesse e le fatture che hanno già usato una versione della distinta restano ancorate alla struttura e ai
giorni di allora.

---

### ⭐ La fine non cambia i giorni già passati

Il riferimento è il giorno aziendale (`script.fn_data_operativa`), e la regola è quella di
`script.fn_storia_datata_chiusura`, la stessa delle conversioni delle unità e della vista di dettaglio.

* **La fine nuova è vuota, oppure da ieri in avanti** (mai prima dell'inizio del legame). Una fine prima di ieri
  toglierebbe al legame giorni in cui era in vigore, e i documenti di quei giorni lo rileggono
  (`E_BOM_CHIUSURA_RETROATTIVA`, con la prima data ammessa nel messaggio).
* **Chiudere a ieri è ammesso**: non cambia la storia, ed è il modo di far valere da oggi la versione nuova, perché la
  validità comprende i due estremi.
* **Anticipare una fine futura è ammesso**, con la stessa data minima: è una chiusura come le altre.
* **Togliere una fine futura, o spostarla in avanti, è ammesso**: non tocca il passato. È però una composizione
  nuova, e la giudica il guard del legame (`catalogo.trgfn_articoli_componenti_guard_componente`).

---

### ⭐ Una fine che lascia fuori dei prezzi bundle

Un prezzo bundle sta dentro il periodo del suo legame (chiave esterna temporale dei prezzi verso la distinta). Se la
fine nuova lascia fuori dei prezzi del legame (`vendite.fn_prezzi_legame_oltre_la_fine`), la chiusura non passa in
silenzio:

* **prima ciò che vieta**, il primo motivo di `script.fn_check_legame_distinta_chiudibile`: prezzi di una
  versione non in bozza che cominciano dopo la fine (`E_BOM_CHIUSURA_PRIMA_DEI_PREZZI`, con la prima fine ammessa), poi
  prezzi in listini che chi chiude non vede (un operatore legge `E_MODIFICA_RISERVATA_AMMINISTRATORE`);
* **poi l'avviso** `E_BOM_CHIUSURA_CON_PREZZI`, coi numeri dei prezzi e delle versioni. La chiusura si conferma col
  verbo `catalogo.fn_chiudi_legame_distinta`, che chiude (o toglie) i prezzi prima di arrivare qui: a quel punto
  non ne resta nessuno, e il guard lascia passare.

Senza questi due passi la chiusura moriva sulla chiave esterna, con un errore grezzo.

---

### ⭐ L'ordine delle date ha un'altra sede

Che `valido_al` non preceda `valido_dal` lo giudica il guard comune delle date, montato su ogni tabella con la
coppia di date (`E_DATA_AL_MINORE_DAL`): una fine prima dell'inizio qui non si giudica, così l'operatore legge la
frase giusta. `valido_al` uguale a `valido_dal` è un legame di un giorno, ed è ammesso. Che due versioni della
stessa coppia non si sovrappongano lo garantisce il vincolo `uq_articoli_componenti_no_overlap` della tabella.

---

### Su quale oggetto

Il rifiuto porta come bersaglio il kit che chi agisce sta modificando, mai un oggetto di un'altra azienda. Da lì parte la
richiesta all'amministratore, quando il motivo è riservato ([Gestione pratiche](/guide/gestione-pratiche)).

---

### Codici errore

* `E_BOM_CHIUSURA_RETROATTIVA` — campo `valido_al`: la fine nuova è prima di ieri; il messaggio dice la prima data
  ammessa.
* `E_BOM_CHIUSURA_PRIMA_DEI_PREZZI` — campo `valido_al`: un prezzo bundle comincia dopo la fine.
* `E_MODIFICA_RISERVATA_AMMINISTRATORE` — campo `valido_al`: prezzi in listini di aziende che chi chiude non vede; il motivo completo,
  `E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE`, lo leggono solo i processi: il `SUPER_ADMIN`
  vede i prezzi di tutte le aziende, e riceve l'avviso.
* `E_BOM_CHIUSURA_CON_PREZZI` — campo `valido_al`: l'avviso, coi numeri; bersaglio il kit.

---

### Test

* `db/pgtap/catalogo/test-articoli-componenti-immutabilita.sql` — il DELETE e la modifica di ogni campo di
  struttura sono rifiutati; la chiusura, anche nello stesso giorno dell'inizio, e le modifiche a note, `meta` e
  `attivo` passano; una data di fine prima dell'inizio la ferma il guard comune; una nuova versione dal giorno
  dopo la chiusura si inserisce.
* `db/pgtap/catalogo/test-distinta-storia-e-ritorni-v1.sql` — il padre non cambia; la fine di un legame finito non
  si sposta né si toglie; la fine prima di ieri è rifiutata, quella a ieri passa; una fine futura si toglie; una
  fine prima dell'inizio la ferma la regola del periodo.
* `db/pgtap/catalogo/test-chiudi-legame-con-prezzi-v1.sql` — la chiusura coi prezzi bundle aperti: l'avviso e i
  due motivi che vietano, dall'UPDATE diretto.
* `db/pgtap/script/test-fn-storia-datata-chiusura-v1.sql` — la regola condivisa, e il guard che la chiama.

---

### Note di migrazione

* 2026-04-22 — nasce `catalogo.trgfn_articoli_componenti_block_modifica_struttura`: la distinta diventa immutabile
  sui campi di struttura.
* 2026-09-24 — l'ordine delle date esce dal trigger e passa al guard comune; il codice suo che lo giudicava è
  ritirato.
* 2026-10-01 — il booleano `esposto_in_fattura` diventa `esposizione_in_fattura`, sempre fra i campi bloccati.
* 2026-10-02 — escono dall'elenco `partecipa_qta` e `determina_qta_padre`, ritirate dalla tabella.
* 2026-11-09 — `prodotto_id` entra fra i campi di struttura, e la fine di un legame non cambia più i giorni già
  passati: nascono `E_BOM_LEGAME_CHIUSO` ed `E_BOM_CHIUSURA_RETROATTIVA` (brief-db-revisione-catalogo, giro 1).
* 2026-11-09 — una fine che lascia fuori dei prezzi bundle non passa in silenzio: prima i motivi che vietano, poi
  l'avviso `E_BOM_CHIUSURA_CON_PREZZI`, e la conferma dal verbo (brief-db-revisione-catalogo, giro 3).
* 2026-12-08 — la funzione mista si divide per fase (brief-db-immutabilita-parla-per-prima, giro 4b): la struttura
  passa al lucchetto delle colonne, il DELETE al rifiuto generico, il legame già finito a
  `catalogo.trgfn_articoli_componenti_guard_legame_chiuso` (`a03`). Resta qui, col nome di ciò che fa, la chiusura
  (`a10`), che legge la data minima da `script.fn_storia_datata_chiusura`.

---

{% include-markdown "signature-core.md" %}
