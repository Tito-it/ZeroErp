## 📘 Documentazione Concettuale – Tabella `vendite.ordini_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — la testata
> * [vendite.ordini_righe_componenti](/dbzero/vendite/tabelle/ordini_righe_componenti) — i componenti, quando l'articolo è un kit
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — che cosa della riga è in bolla
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe di bolla che ne nascono
>
> Approfondimento viste:
>
> * [vendite.vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio) — la riga con importo, evaso, residuo e i motivi delle azioni
> * [vendite.vw_situazione_merce_ordine](/dbzero/vendite/views/vw_situazione_merce_ordine) — residuo e ritardo
>
> Approfondimento funzioni:
>
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — le righe solo in bozza
> * [vendite.trgfn_dlt_block_ordrig_ddtrig](/dbzero/vendite/funzioni/trgfn_dlt_block_ordrig_ddtrig) — la riga con legami a valle non si toglie
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — la quantità in unità base
> * [script.fn_check_ordine_riga_data_consegna_confermata](/dbzero/script/funzioni/fn_check_ordine_riga_data_consegna_confermata) — quando la data promessa si cambia
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard unico della provenienza
> * [script.trgfn_righe_natura_vendita](/dbzero/script/funzioni/trgfn_righe_natura_vendita) — la natura con cui la riga è venduta
>
> Guide:
>
> * [Gestione ordini](/guide/gestione-ordini) — righe, oneri e date di consegna
> * [Le righe del documento](/guide/righe-del-documento) — posizione, descrizione e note della riga
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

Le righe dell'ordine di vendita: ognuna dice quale articolo il cliente ha ordinato, in che quantità, a che prezzo e per quando. Descrizione, unità di misura e IVA sono la fotografia presa alla scrittura.

---

### Quali articoli entrano

La merce e gli articoli-onere (trasporto, urgenza, spese). Un articolo «solo componente» si vende dentro il suo kit, non da solo; un altro servizio va in commessa o in contratto, non in un ordine.

Un onere accompagna la merce ma non si evade: non tiene aperto l'ordine, e non porta date di consegna.

---

### La quantità: si scrive l'operativa, si calcola la base

Ogni riga ha due quantità: quella **operativa**, nell'unità che l'operatore usa, e quella in unità **base** (`quantita`), su cui si calcolano residui, confronti e importi. `factor_to_base` è il fattore che le lega, fotografato
alla scrittura: quello portato da chi copia la riga, oppure quello valido alla data dell'ordine.

* La base è l'operativa per il fattore, e la calcola il database. Si ricalcola quando cambiano articolo, quantità operativa, unità o fattore.
* La quantità operativa serve sempre (`E_QTA_MISSING`) e rispetta le regole dell'unità: intera, con quanti decimali, a quali passi. Senza un fattore la riga non si salva.
* Tutte e due sono maggiori di zero. L'omaggio è una quantità positiva a prezzo zero.

---

### Il prezzo, e da dove viene

Il prezzo c'è sempre, e porta la sua **provenienza**: a mano, dal listino (con versione e riga), o dai componenti del kit. Un prezzo da listino cambiato a mano diventa a mano. Su un kit il prezzo è la somma dei componenti.

Lo sconto percentuale sta fra 0 e 100.

---

### Da dove nasce la riga

La riga dichiara il documento da cui nasce con le colonne della provenienza: il tipo, la chiave del documento in una sola fra `sorgente_id` e `sorgente_uid`, e la riga di quel documento (`sorgente_riga`).

* dal **preventivo**: l'uid del preventivo e la sua riga. Accanto resta il legame diretto `preventivo_riga_id`, che è **unico**: una riga di preventivo sta in una sola riga d'ordine alla volta. Annullando l'ordine il legame
  si stacca, e la riga di preventivo torna libera;
* dall'**offerta**: l'uid dell'offerta e l'eccezione da cui viene la riga;
* una riga scritta a mano, o scelta dal cliente nel negozio, le ha tutte vuote.

La forma la dice `chk_ordini_righe_sorgente_forma`; che documento e riga esistano e vadano insieme lo verifica il guard unico.

⭐ Gli indici sulla provenienza **non** sono unici: una regola generica «una riga per sorgente» non esiste. L'unicità che il dominio vuole è quella di `preventivo_riga_id`.

Quando una riga d'ordine si cancella, le righe che la dichiarano come origine (quelle di bolla) fanno valere la regola che hanno dichiarato.

---

### La natura di vendita è quella del momento

`natura_vendita_id` è la natura con cui la riga è stata venduta, e c'è sempre. La porta chi copia la riga (dal preventivo); altrimenti è quella dell'articolo. Si riscrive solo se cambia l'articolo, e a mano non si cambia
(`E_RIGA_NATURA_VENDITA_IMMUTABILE`). Così un articolo che in anagrafica cambia natura non cambia gli ordini già fatti.

---

### Si toccano solo in bozza, con una eccezione

Fuori bozza una riga non si aggiunge, non si cambia e non si toglie (`E_RIGA_DOC_NON_BOZZA`).

⭐ **L'eccezione è la data promessa.** `data_consegna_confermata` si decide alla conferma e può cambiare dopo: si scrive anche con l'ordine `CONFERMATO` o `PARZIALMENTE_EVASO`. Nessun'altra colonna.

In bozza una riga si toglie, e con lei se ne vanno i componenti; poi le righe si rinumerano. Non si toglie se ha già legami a valle: una riga di bolla che la evade (`E_DELETE_BLOCKED_FUL`) o una riga di reso
(`E_DELETE_RIGA_DOC_REFERENZIATA`). A rifiutare sono le chiavi esterne; il trigger ne fa una frase.

La posizione (`riga_nr`) è unica nell'ordine e la assegna il database. Le righe si spostano solo col verbo che le scambia (`E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`).

---

### Le date di consegna, sulla riga

Due date facoltative: `data_consegna_richiesta_cliente`, quando il cliente la vuole, e `data_consegna_confermata`, quando **noi** ci impegniamo a darla. La differenza fra le due è la promessa. Il suffisso `_cliente` segue la regola
dei documenti: non marcato = nostro, marcato = della controparte.

* **Sulla riga, non sulla testata**: una riga può essere pronta e un'altra no. La testata la espone come minimo delle righe attive ([vw_ordini_lista](/dbzero/vendite/views/vw_ordini_lista)).
* **Nessun vincolo fra le due**: si può confermare prima di quanto chiesto.
* ⛔ **Nessuna delle due viene prima della data dell'ordine** (`E_DOC_RIGA_DATA_CONSEGNA_ANTERIORE`). Il giorno stesso va bene. Chi retrodata, retrodata l'ordine.
* La richiesta arriva dal preventivo; la conferma si decide alla conferma dell'ordine.
* Con il residuo da spedire danno il **ritardo** ([vw_situazione_merce_ordine](/dbzero/vendite/views/vw_situazione_merce_ordine)).

---

### Quando la data promessa è ferma

* **La riga è già partita.** Basta una bolla uscita dalla bozza e non annullata, anche per una parte della quantità: la data è quella con cui la merce è partita (`E_ORDINE_RIGA_DATA_CONSEGNA_SPEDITA`). Una bolla in bozza non conta.
  La risposta vede anche le bolle fuori dal perimetro di chi scrive: altrimenti la riga sembrerebbe libera.
* **La riga è un onere**: nessuna delle due date si scrive, in nessuno stato (`E_RIGA_ONERE_DATA_CONSEGNA`). Un onere non si spedisce, e falserebbe il ritardo e la data minima dell'ordine.
* **L'ordine è in uno stato che non la ammette**, o un lucchetto di colonna la ferma.

La regola sta in una check sola, letta dal guard e dalla colonna `data_consegna_confermata_blocco` di [vw_ordini_righe_dettaglio](/dbzero/vendite/views/vw_ordini_righe_dettaglio): il pulsante spento e il rifiuto dicono la stessa
cosa.

---

### Con le bolle

La riga va in bolla attraverso un legame, che porta la quantità evasa in unità base. Lo stato dell'ordine non lo aggiorna la riga, e nemmeno un trigger del legame: lo ricalcola
[vendite.fn_ordine_proietta_stato_evasione](/dbzero/vendite/funzioni/fn_ordine_proietta_stato_evasione), chiamata dai verbi che creano, correggono o ritirano un legame.

⚠️ `stato_doc_ordine_id` **sulla riga** non è lo stato dell'ordine: si scrive alla nascita e nessuno lo aggiorna. Lo stato si legge dalla testata.

---

### ⚠️ Che cosa oggi non copre

* **Il prezzo negativo.** La tabella vuole un prezzo finito, non un prezzo positivo: nessun vincolo ferma un prezzo sotto lo zero, che entra nei totali e nel riepilogo IVA. (OR-3)
* **La quantità base scritta da sola.** Il calcolo riparte quando cambiano articolo, quantità operativa, unità o fattore. Una modifica diretta della sola quantità base, in bozza, resta com'è scritta e si stacca dalla quantità
  operativa.

---

### Codici errore

* `E_RIGA_DOC_NON_BOZZA` — l'ordine non è più in bozza.
* `E_DELETE_BLOCKED_FUL`, `E_DELETE_RIGA_DOC_REFERENZIATA` — si toglie una riga che è già in bolla, o in un reso.
* `E_DOC_RIGA_DATA_CONSEGNA_ANTERIORE` — una consegna prima della data dell'ordine.
* `E_ORDINE_RIGA_DATA_CONSEGNA_SPEDITA`, `E_RIGA_ONERE_DATA_CONSEGNA` — la data promessa è ferma.
* `E_RIGA_NATURA_VENDITA_IMMUTABILE` — si cambia a mano la natura.
* `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE` — si cambia a mano la posizione.
* `E_QTA_MISSING` — manca la quantità operativa.

Un articolo non ammesso, e una quantità che non rispetta la sua unità, hanno il codice della regola che li ferma.

---

### Test

* `db/pgtap/vendite/test-trgfn-doc-righe-lock-fuori-bozza-v1.sql` — le righe solo in bozza.
* `db/pgtap/vendite/test-date-consegna-ordine-v1.sql` — le due date, e la richiesta che arriva dal preventivo.
* `db/pgtap/vendite/test-data-consegna-confermata-riga-spedita-v1.sql` — la data promessa dopo la conferma, e ferma dopo la spedizione.
* `db/pgtap/vendite/test-ordine-onere-evasione-v1.sql` — la riga-onere.
* `db/pgtap/vendite/test-righe-natura-vendita-congelata-v1.sql` — la natura congelata.
* `db/pgtap/rls/test-rls-ordini-satelliti.sql` — il perimetro delle righe e dei loro figli.

---

### Note di migrazione

* 2026-06-03 — `chk_ordini_v_r_qta_pos` controlla la quantità (prima ripeteva per errore il controllo del prezzo) e nasce il vincolo che tiene insieme quantità operativa e unità.
* 2026-09-13 — arrivano le due date di consegna (brief-db-modifiche-certe-ciclo-vendita-e-articolo §2).
* 2026-09-22 — le righe di un ordine fuori bozza non si cancellano più; poi il blocco si estende a inserimento e modifica, con la sola data promessa aperta.
* 2026-10-11 — la data promessa si ferma sulla riga spedita (brief-db-date-consegna-righe-in-blocco).
* 2026-10-13 — arriva la natura di vendita (brief-db-articoli-ammessi-per-documento).
* 2026-11-03 — la riga-onere non porta date di consegna (brief-db-addebito-trasporto-ordine).
* 2026-11-06 — la provenienza passa al modello (tipo, chiave del documento, riga) col guard unico; l'indice unico di «idempotenza» su tipo e uid lascia il posto a indici non unici (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
