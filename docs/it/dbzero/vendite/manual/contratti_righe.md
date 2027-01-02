## 📘 Documentazione Concettuale – Tabella `vendite.contratti_righe`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.contratti](/dbzero/vendite/tabelle/contratti) — il contratto
> * [vendite.contratti_righe_componenti](/dbzero/vendite/tabelle/contratti_righe_componenti) — i componenti di una riga di kit
> * [vendite.note_contratto](/dbzero/vendite/tabelle/note_contratto) — le note, anche di riga
> * [vendite.offerte_commerciali_eccezioni](/dbzero/vendite/tabelle/offerte_commerciali_eccezioni) — la riga gemella dell'offerta, da cui questa può venire
> * [config.erogazioni_fonti](/dbzero/config/tabelle/erogazioni_fonti) — le coppie ammesse di erogazione e fonte
> * [config.periodicita](/dbzero/config/tabelle/periodicita) — i periodi del canone
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'articolo
> * [pratiche.pratiche](/dbzero/pratiche/tabelle/pratiche) — la pratica che approva un prezzo
>
> Approfondimento funzioni:
>
> * [vendite.fn_contratti_addebiti_maturati_con_provenienza](/dbzero/vendite/funzioni/fn_contratti_addebiti_maturati_con_provenienza) — che cosa si addebita da queste righe
> * [vendite.fn_contratto_righe_preview](/dbzero/vendite/funzioni/fn_contratto_righe_preview) — la lista che vede l'operatore
> * [vendite.fn_articolo_erogazioni](/dbzero/vendite/funzioni/fn_articolo_erogazioni) — come si può erogare un articolo
> * [script.fn_check_articolo_riga](/dbzero/script/funzioni/fn_check_articolo_riga) — quali articoli ammette una riga
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — la solleva
> * [vendite.fn_documento_listino_operativo](/dbzero/vendite/funzioni/fn_documento_listino_operativo) — la versione di listino con cui si giudica
> * [vendite.trgfn_doc_righe_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_righe_lock_fuori_bozza) — si scrive solo in bozza
> * [script.trgfn_righe_guard_esclusione_immutabile](/dbzero/script/funzioni/trgfn_righe_guard_esclusione_immutabile) — l'esclusione non si modifica
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — la quantità base dalla quantità operativa
> * [script.trgfn_righe_guard_pending](/dbzero/script/funzioni/trgfn_righe_guard_pending) — la riga col prezzo in attesa è ferma
>
> Guide:
>
> * [Gestione contratti](/guide/gestione-contratti) — le eccezioni e gli addebiti del contratto
> * [Righe del documento](/guide/righe-del-documento) — posizione, descrizione e note di riga

---

### 🎯 Scopo Principale

Le eccezioni di un contratto rispetto al suo listino. Una riga non è «un articolo del contratto»: è un modo in cui il contratto si scosta dal listino su un articolo.

Le righe non ricopiano il listino: un articolo senza riga si vende come dice il listino.

---

### I quattro tipi di riga

| Tipo | Che cosa dice | Prezzo sulla riga |
| --- | --- | --- |
| `OVERRIDE` | il prezzo del cliente per un articolo del listino | sì |
| `ESCLUSIONE` | un articolo del listino che non si vende a questo cliente | no |
| `AGGIUNTA` | un articolo fuori listino | sì |
| `ADESIONE` | un articolo del listino che il cliente prende, al prezzo del listino | no |

Su un articolo il contratto ha al più una riga fra `OVERRIDE`, `ESCLUSIONE` e `ADESIONE`, che si escludono, e al più una `AGGIUNTA`.

⭐ **Il tipo non si cambia** (`E_CONTRATTO_RIGA_TIPO_ECCEZIONE_IMMUTABILE`). Ogni tipo ha i suoi dati e i suoi controlli, che valgono quando la riga nasce: un prezzo forzato portato a esclusione salterebbe quelli dell'esclusione. Si elimina la riga e se ne
fa un'altra.

---

### Che cosa si addebita

Una riga non è di per sé un addebito. Il contratto addebita da solo le **adesioni** e le **aggiunte**, una tantum o a canone. Il prezzo forzato dice quanto costa un articolo **se** il cliente lo compra, e si addebita solo su una quota fissa. Le quote
fisse del listino si addebitano anche senza una riga.

---

### Quali articoli ammette la riga

Lo dice una check sola, la stessa per contratto, offerta, preventivo, ordine e bolla. Per le righe del contratto:

* un'**aggiunta** è un articolo che nel listino **non** c'è (`E_CONTRATTO_AGGIUNTA_GIA_IN_LISTINO`): se c'è, si usa il prezzo forzato. Un contratto senza listino ammette qualunque aggiunta;
* un **prezzo forzato**, un'**esclusione** o un'**adesione** si fanno solo su un articolo **del** listino (`E_RIGA_ECCEZIONE_FUORI_LISTINO`, `E_RIGA_ECCEZIONE_SENZA_LISTINO`);
* si esclude il kit, non un suo componente (`E_CONTRATTO_ESCLUSIONE_FIGLIO_BUNDLE_VIETATA`);
* un articolo che si vende solo come componente, o che non ha un'erogazione, non sta in una riga.

«Nel listino» vuol dire nella versione con cui il contratto lavora: quella fissata se porta una versione, cioè a prezzi bloccati, altrimenti quella in vigore oggi, o all'inizio del contratto se deve ancora cominciare.

⚠️ Una riga già scritta non si rigiudica se il listino cambia: la ricontrolla l'attivazione.

---

### Come si eroga: obbligatorio, tranne sull'esclusione

Ogni riga che può finire in fattura dice **come si conteggia** (`E_RIGA_EROGAZIONE_OBBLIGATORIA`) e da dove viene la quantità. Se l'operatore non lo dice, lo propone l'articolo. Le coppie ammesse sono nella configurazione:

| Erogazione | Fonte di partenza | Altre fonti ammesse |
| --- | --- | --- |
| `CANONE` | `FISSA` | `DURATA` |
| `UNA_TANTUM` | `FISSA` | `MANUALE` |
| `ORARIO` | `MANUALE` | `FISSA`, `TIMESHEET` |
| `CONSUMO` | `LETTURE` | `MANUALE` |

Quelle di un articolo possono essere meno: le dice `vendite.fn_articolo_erogazioni`.

Che cosa vuol dire la fonte:

* `FISSA`: la quantità è scritta sulla riga, ed è obbligatoria;
* `DURATA`: la conta il calendario, in giorni o mesi del periodo, nell'unità dell'articolo;
* `MANUALE`: si definisce sul documento, al momento dell'emissione;
* `TIMESHEET` e `LETTURE`: viene dalla rendicontazione delle ore e dalle letture.

⭐ **Un kit si vende solo a quantità fissa**: senza una quantità sulla riga i suoi componenti non nascono, e il prezzo del kit, che è la loro somma, resterebbe a zero.

---

### La quantità: se ne scrive una, l'altra si calcola

Chi compila la riga scrive la **quantità operativa**, nella sua unità di misura. La quantità di base la calcola il database col fattore di conversione, che fotografa sulla riga se non c'è. Zero non è ammesso; un negativo sì.

Con una fonte che porta la quantità a valle la quantità di base è sempre vuota, e una quantità operativa è rifiutata (`E_RIGA_QUANTITA_CON_FONTE_A_VALLE`).

---

### Il canone

* **Periodicità**: su una riga a canone è obbligatoria (`E_RIGA_CANONE_SENZA_PERIODICITA`). Se manca la propone il listino, kit compresi; su un'aggiunta la sceglie l'operatore, perché il listino non la conosce.
* **Anticipato o normale** (`generazione_canone`): se è vuoto vale quello della testata; scritto, lo forza su questa riga.

Il periodo incompleto si paga sempre in proporzione: non è una scelta della riga.

---

### L'esclusione è solo «non si vende»

* **Non porta dati di vendita**: prezzo, quantità, unità, erogazione, periodicità restano vuoti (`E_RIGA_ESCLUSIONE_CON_DATI`).
* **Non si modifica** (`E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE`): si crea e si cancella. Nemmeno si spegne, perché spenta terrebbe occupato il posto dell'articolo.

---

### Il prezzo e la sua provenienza

La riga dice da dove viene il suo prezzo: scritto a mano, o da una versione e una riga di listino. Il prezzo di un kit è la somma dei suoi componenti, e nessuno lo scrive.

Un prezzo fuori soglia porta lo stato dell'approvazione e la pratica. Mentre è in attesa la riga è ferma; un prezzo in attesa o rifiutato ferma l'attivazione del contratto.

---

### Da dove nasce la riga

Una riga copiata da un'offerta lo dichiara, con l'eccezione da cui viene. ⭐ Le due tabelle hanno gli stessi tipi di dato e le stesse regole, colonna per colonna: ciò che è valido sull'offerta non deve poter fallire quando diventa contratto. Un test le
confronta.

---

### Si scrive solo in bozza

Fuori bozza una riga non si aggiunge, non si modifica e non si toglie (`E_RIGA_DOC_NON_BOZZA`). Vale anche per i suoi componenti. Cancellando la riga se ne vanno componenti e note.

Una riga si può spegnere invece che cancellare, ma non finché ha note o componenti accesi.

`meta` è per i parametri che non hanno una colonna.

---

### Codici errore

Oltre a quelli già citati nei temi:

* `E_QTA_MISSING` — manca la quantità su una riga a quantità fissa.

Il testo di ciascuno sta in `config.messaggi_errore`.

---

### Test

* `db/pgtap/vendite/test-righe-eccezioni-articolo-ammesso-v1.sql` — gli articoli che ogni tipo ammette.
* `db/pgtap/vendite/test-righe-esclusione-solo-non-si-vende-v1.sql` e `test-contratto-esclusione-non-modificabile-v1.sql` — l'esclusione.
* `db/pgtap/vendite/test-righe-adesione-v1.sql` — l'adesione.
* `db/pgtap/vendite/test-righe-erogazione-da-articolo-v1.sql` e `test-righe-quantita-per-fonte-v1.sql` — erogazione, fonte e quantità.
* `db/pgtap/vendite/test-righe-gemelle-secondo-giro-v1.sql` — la struttura uguale a quella dell'offerta.
* `db/pgtap/vendite/test-contratti-righe-guard-pending-v1.sql` — il prezzo in attesa.
* `db/pgtap/vendite/test-sorgente-righe-vendita-v1.sql` — la provenienza.

---

### Note di migrazione

* 2026-05-15 — le righe diventano eccezioni al listino; prima ogni riga era un articolo del contratto, in tre modalità di prezzo (brief-db-refactor-contratti-completo).
* 2026-10-04 — l'esclusione perde i dati di vendita e non si modifica; l'erogazione diventa obbligatoria sulle altre (brief-db-righe-esclusione-solo-non-si-vende).
* 2026-10-08 e 2026-10-21 — la quantità si calcola sempre; si ritira la fonte che la derivava dai componenti, perché nessuno la calcolava (brief-db-offerta-emissione-ed-erogazione).
* 2026-10-13 — una check sola dice quali articoli ammette una riga (brief-db-articoli-ammessi-per-documento).
* 2026-10-29 — arrivano l'adesione e il canone a durata; si ritirano il canone a quantità manuale, la generazione `PRORATA` e `competenza_canone`, perché nessuno sapeva che cosa caricare a ogni periodo
  (brief-db-contratto-righe-periodiche-in-commessa).

---

{% include-markdown "signature-core.md" %}
