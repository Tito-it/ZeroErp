# Guida — Le unità di misura

> **Ultimo aggiornamento**: 26 dicembre 2026
>
> **Destinatari**: analisti funzionali, operatori del catalogo, sviluppatori backend/frontend, DBA
>
> **Vedi anche** — schemi DB:
>
> * [catalogo.uom_tipi](/dbzero/catalogo/tabelle/uom_tipi) — le famiglie di unità (massa, lunghezza, tempo…)
> * [catalogo.unita_misura](/dbzero/catalogo/tabelle/unita_misura) — le unità del sistema
> * [catalogo.articoli](/dbzero/catalogo/tabelle/articoli) — l'unità base di ogni articolo
> * [catalogo.articoli_uom_operativa](/dbzero/catalogo/tabelle/articoli_uom_operativa) — le unità di un articolo, ciascuna col suo fattore e il suo periodo
> * [catalogo.unita_misura_conversioni](/dbzero/catalogo/tabelle/unita_misura_conversioni) — le conversioni generali, valide per ogni articolo
> * [catalogo.vw_articoli_uom_operativa_dettaglio](/dbzero/catalogo/views/vw_articoli_uom_operativa_dettaglio) — le unità di un articolo per il form, con ciò che si può fare su ognuna
> * [catalogo.vw_unita_misura_conversioni_dettaglio](/dbzero/catalogo/views/vw_unita_misura_conversioni_dettaglio) — le conversioni generali per il form
>
> **Vedi anche** — funzioni e trigger DB:
>
> * [catalogo.fn_get_uom_base](/dbzero/catalogo/funzioni/fn_get_uom_base) — l'unità base di un articolo
> * [catalogo.fn_get_uom_factor](/dbzero/catalogo/funzioni/fn_get_uom_factor) — il fattore di un'unità per un articolo, a una data
> * [catalogo.fn_uom_fonti_conversione](/dbzero/catalogo/funzioni/fn_uom_fonti_conversione) — da dove viene il fattore, e per quali giorni
> * [catalogo.fn_uom_operativa_alla_data](/dbzero/catalogo/funzioni/fn_uom_operativa_alla_data) — l'unità di un articolo a una data, con le regole della quantità
> * [catalogo.fn_uom_primo_giorno_non_convertibile](/dbzero/catalogo/funzioni/fn_uom_primo_giorno_non_convertibile) — il primo giorno di un periodo in cui un'unità non si converte
> * [script.fn_fattore_uom_alla_data](/dbzero/script/funzioni/fn_fattore_uom_alla_data) — il fattore, o il rifiuto
> * [script.trgfn_qta_from_operativa](/dbzero/script/funzioni/trgfn_qta_from_operativa) — la quantità base di una riga di documento
> * [catalogo.trgfn_articoli_seed_uom_base](/dbzero/catalogo/funzioni/trgfn_articoli_seed_uom_base) — la riga base che nasce con l'articolo
> * [catalogo.trgfn_articoli_uom_operativa_guard_base](/dbzero/catalogo/funzioni/trgfn_articoli_uom_operativa_guard_base) — come nasce la riga base
> * [catalogo.trgfn_articoli_uom_operativa_guard_base_ferma](/dbzero/catalogo/funzioni/trgfn_articoli_uom_operativa_guard_base_ferma) — la riga base non si spegne e non si toglie
> * [catalogo.trgfn_uom_guard_storia](/dbzero/catalogo/funzioni/trgfn_uom_guard_storia) — una conversione scritta non riscrive il passato
> * [catalogo.trgfn_uom_guard_chiusura](/dbzero/catalogo/funzioni/trgfn_uom_guard_chiusura) — la data di chiusura di una conversione
> * [script.fn_storia_datata_chiusura](/dbzero/script/funzioni/fn_storia_datata_chiusura) — la regola della chiusura, la stessa della distinta
> * [catalogo.fn_uom_conversione_capability](/dbzero/catalogo/funzioni/fn_uom_conversione_capability) — che cosa si può fare su una conversione, per il form
> * [catalogo.trgfn_uom_guard_listini_attivi](/dbzero/catalogo/funzioni/trgfn_uom_guard_listini_attivi) — una conversione che un listino attivo usa non si chiude
> * [catalogo.trgfn_uom_conversioni_guard_tipo](/dbzero/catalogo/funzioni/trgfn_uom_conversioni_guard_tipo) — una conversione generale resta nella famiglia
> * [catalogo.trgfn_unita_misura_guard_tipo](/dbzero/catalogo/funzioni/trgfn_unita_misura_guard_tipo) — la famiglia di un'unità e il conteggio dal calendario
> * [script.trgfn_lock_columns](/dbzero/script/funzioni/trgfn_lock_columns) — le colonne di una conversione che non si cambiano
> * [vendite.fn_listini_attivi_uom_non_convertibili](/dbzero/vendite/funzioni/fn_listini_attivi_uom_non_convertibili) — i prezzi che una chiusura lascerebbe scoperti
> * [vendite.trgfn_listini_righe_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_righe_guard_uom_periodo) — un prezzo di listino in un'unità che si converte per tutto il periodo
> * [vendite.trgfn_listini_versioni_guard_uom_periodo](/dbzero/vendite/funzioni/trgfn_listini_versioni_guard_uom_periodo) — una versione di listino non si allunga su giorni scoperti
>
> **Vedi anche** — guide correlate:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — la quantità operativa su una riga di documento
> * [Gestione listini](/guide/gestione-listini) — i prezzi, ciascuno nella sua unità
> * [Gestione contratti](/guide/gestione-contratti) — i canoni a durata, contati dal calendario
> * [La distinta dei kit](/guide/distinta-dei-kit) — l'unità di ogni componente, e la stessa regola della chiusura

---

## 1. Unità, famiglie e unità base

Un'**unità di misura** è il modo in cui si conta una quantità: il pezzo, il chilogrammo, il metro, il giorno.
Ogni unità appartiene a una **famiglia** (massa, lunghezza, tempo…), e la famiglia serve a una regola sola:
fra unità di famiglie diverse non esiste una conversione valida per tutti (i metri non diventano grammi).

Ogni articolo ha la sua **unità base**, quella in cui si conta: magazzino, commesse e fatture confrontano le
quantità in quell'unità. L'unità base di un articolo non si cambia.

Alcune unità di tempo **si contano dal calendario**: il giorno e il mese. Un canone a durata le usa per contare i
giorni o i mesi del periodo (la guida [Gestione contratti](/guide/gestione-contratti)). Solo un'unità della
famiglia del tempo si può contare così.

Un'unità ancora usata da righe attive (articoli, conversioni, listini, documenti) non si spegne.

---

## 2. Due modi di convertire

Un articolo si vende, si compra o si movimenta anche in unità diverse dalla base. Il fattore che porta un'unità
alla base viene da due posti:

| Dove | Che cosa | Esempio |
| --- | --- | --- |
| **le unità dell'articolo** | un rapporto che dipende dal prodotto, anche fra famiglie diverse | la scatola da 50 pezzi, il cartone da 6 bottiglie |
| **le conversioni generali** | un rapporto valido per ogni articolo, solo nella stessa famiglia | il chilogrammo in grammi, il metro in centimetri |

Per un articolo, a una data, il fattore si cerca in quest'ordine:

1. l'unità base stessa: fattore 1;
2. l'unità dell'articolo in vigore quel giorno;
3. la conversione generale in vigore quel giorno, fra l'unità e la base dell'articolo, scritta in un verso o
   nell'altro: l'inversa non si scrive, la calcola il sistema.

Se nessuna delle tre risponde, l'unità quel giorno per quell'articolo **non si converte**.

---

## 3. La riga base

Ogni articolo nasce con la sua **riga base** fra le sue unità: sulla sua unità base, con fattore 1, senza date,
accesa. La crea il sistema insieme all'articolo.

La riga base è ferma:

* nasce sull'unità dell'articolo, e accesa;
* non cambia unità, articolo né fattore, e non ha date;
* resta la base: una riga base non smette di esserlo, e una riga normale non lo diventa;
* non si spegne e non si cancella. Va via solo cancellando l'articolo.

Dalla riga base l'unità base prende le regole della quantità (§5).

---

## 4. Una conversione è una storia

Un documento di ieri ha letto il fattore di ieri. Se il fattore si cambiasse sul posto, ogni riga che lo rilegge
cambierebbe passato. Per questo le unità di un articolo e le conversioni generali **si chiudono, non si
correggono**: valgono per un periodo, e un fattore nuovo è una riga nuova.

* **Il fattore, le unità, l'articolo e il primo giorno non si cambiano**, nemmeno su una riga che comincia domani.
  Il form li mostra non modificabili.
* **Si cambia un fattore** chiudendo la riga vecchia e inserendo la nuova dal giorno dopo. Il periodo comprende il
  primo e l'ultimo giorno: per far valere il fattore nuovo già da oggi, la riga vecchia si chiude **a ieri**.
* **La chiusura non toglie giorni già passati**: la prima fine ammessa è ieri (o il primo giorno della riga, se
  viene dopo), e una riga già finita non si riapre e non si accorcia. È la stessa regola della distinta dei kit.
* **Spegnere, riaccendere o cancellare** si può solo su una riga che non ha ancora giorni passati, cioè quella
  inserita per errore. Una riga già in vigore si chiude.
* Due righe della stessa unità per lo stesso articolo, o della stessa coppia di unità, **non valgono nello stesso
  giorno**. Anche una riga spenta conta: per ritirare un fattore si chiude il periodo.
* Le altre informazioni di un'unità dell'articolo (a cosa serve, il codice a barre della confezione, le regole
  della quantità) si cambiano liberamente.

Il form sa in anticipo che cosa si può fare su ogni riga (cancellarla, spegnerla, chiuderla, e da quale data),
con la stessa regola del database.

Spegnere un articolo o un'unità non tocca le sue conversioni: restano come erano, e si ritrovano alla
riaccensione.

---

## 5. Come la usano i documenti

Su preventivi, ordini, DDT, resi, contratti e offerte l'operatore scrive la quantità **nell'unità che ha scelto**
(la quantità operativa), e il sistema ne ricava la quantità base: 3 scatole da 50 pezzi sono 150 pezzi.

* **Un'unità vuota** diventa l'unità base dell'articolo.
* **Il fattore si legge alla data del documento**, nell'ordine del §2. Senza fattore la riga è rifiutata: una
  quantità base inventata è peggio di nessuna.
* **Il fattore si fotografa sulla riga.** Da lì in poi la riga tiene il suo, e una conversione nuova non cambia
  le righe già scritte. Se cambia l'unità della riga, il fattore si rilegge per l'unità nuova.
* **Se cambia l'articolo della riga**, la riga prende l'unità base dell'articolo nuovo e il suo fattore, e la
  quantità base si ricalcola: 3 cartoni di viti che diventano dadi sono 3 dadi, finché non si sceglie un'altra
  unità. Se con l'articolo si cambia anche l'unità, vale quella scelta.
* **Le regole della quantità** sono quelle dell'unità dell'articolo a quella data: una quantità intera, un numero
  massimo di decimali, un multiplo di un passo. Un'unità convertita da una conversione generale non ha regole.
* La quantità base si arrotonda a 6 decimali.

Le attività delle commesse seguono la stessa regola, alla data dell'attività.

---

## 6. I listini e le unità

Un prezzo di listino è scritto in un'unità, e quell'unità deve convertirsi per l'articolo in **ogni giorno** del
periodo della versione. La regola si tiene da tre lati:

* **il prezzo scritto**: un prezzo nuovo, o riacceso, in un'unità che in un giorno del periodo non si converte è
  rifiutato;
* **il periodo allungato**: una versione di listino non si allunga, e non si riapre se era finita, su giorni in cui
  l'unità di un suo prezzo non si converte;
* **il catalogo che cambia sotto**: un'unità dell'articolo o una conversione generale non si chiude, non si spegne
  e non si toglie se lascia scoperto il prezzo di una versione di listino **attivata e non ancora finita**,
  in vigore o futura. Si giudica alla fine
  dell'operazione, quindi «chiudi la vecchia e inserisci la nuova» insieme passa. Il rimedio, altrimenti, è
  chiudere prima quelle versioni di listino.

I prezzi di listini di altre aziende, che l'operatore non vede, fermano la chiusura ma non entrano nel messaggio: se restano
scoperti solo quelli, il rifiuto è generico (`E_MODIFICA_RISERVATA_AMMINISTRATORE`).

---

## 7. Per chi sviluppa

* **Chi parla per primo.** Su una conversione, il rifiuto di ciò che non si cambia mai (la colonna ferma, la riga
  già finita) arriva prima del giudizio sulla data di chiusura. L'ordine dei controlli è descritto nelle
  [linee guida dei trigger](/linee-guida-trigger), «La fase».
* **Le colonne ferme** stanno nel registro dei lucchetti (`dbops.automation_lock_columns`), da cui le leggono il
  database e il form. La porta di manutenzione dei lucchetti le apre, solo per chi esegue una manutenzione. Sulla
  riga base può lasciare un articolo senza base, e per questo si usa solo con cognizione.
* **Che cosa si può fare su una riga** lo dicono le viste di dettaglio, con la stessa regola dei controlli: il
  form la legge, e non la ricalcola.

---

## Errori

| Codice | Quando |
| --- | --- |
| `E_UOM_MISSING` | l'unità di una riga di documento non si converte per l'articolo alla data del documento |
| `E_UOM_STORIA_IMMUTABILE` | si cambia sul posto il fattore, un'unità, l'articolo o il primo giorno di una conversione |
| `E_UOM_STORIA_CHIUSA` | si cambia la fine di una conversione già finita |
| `E_UOM_STORIA_CHIUSURA_RETROATTIVA` | la fine nuova è prima di ieri (il messaggio dice la prima data ammessa) |
| `E_UOM_STORIA_IN_VIGORE` | si spegne, si riaccende o si cancella una conversione che ha già giorni passati |
| `E_UOM_CHIUSURA_CON_LISTINI_ATTIVI` | la chiusura lascerebbe scoperto un prezzo di una versione di listino attivata e non finita |
| `E_LISTINO_UOM_NON_CONVERTIBILE` | un prezzo di listino in un'unità che in un giorno del periodo non si converte, o una versione allungata su quei giorni |
| `E_UOM_RIGA_BASE_NASCITA_ERRATA` | la riga base nasce su un'unità diversa da quella dell'articolo, o spenta |
| `E_UOM_RIGA_BASE_IMMUTABILE` | si spegne o si toglie la riga base |
| `E_UOM_IS_BASE_IMMUTABILE` | si cambia quale riga è la base |
| `E_UOM_CONVERSIONE_TIPO_DIVERSO` | una conversione generale fra unità di famiglie diverse |
| `E_UOM_TIPO_IN_USO` | si cambia la famiglia di un'unità che ha conversioni generali |
| `E_UOM_CALENDARIO_NON_TEMPO` | un'unità che si conta dal calendario non è della famiglia del tempo |
| `E_ATTIVO_BLOCK_CHILDREN_ACTIVE` | si spegne un'unità che righe attive usano ancora |
| `E_DATA_AL_MINORE_DAL` | la fine viene prima dell'inizio |
