## 📘 Documentazione Concettuale – Tabella `anagrafiche.soggetti_titoli_iva_movimenti`

> **Ultimo aggiornamento**: 23 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — il titolo di cui è il registro
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — il documento che consuma o restituisce
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — la riga che ogni movimento di documento nomina
>
> Approfondimento viste:
>
> * [anagrafiche.vw_stiva_movimenti_dettaglio](/dbzero/anagrafiche/views/vw_stiva_movimenti_dettaglio) — le righe del registro col motivo di blocco dell'annullo
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — chi scrive i movimenti di fattura
> * [anagrafiche.fn_restituisci_plafond_nota_credito](/dbzero/anagrafiche/funzioni/fn_restituisci_plafond_nota_credito) — chi scrive i movimenti di nota di credito
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_guard_documento) — ogni movimento di documento coerente col suo documento
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_accumulatore) — chi tiene la somma
> * [anagrafiche.fn_annulla_movimento_titolo_iva](/dbzero/anagrafiche/funzioni/fn_annulla_movimento_titolo_iva) — l'annullo di una forzatura
> * [script.fn_check_annullo_movimento_titolo_iva](/dbzero/script/funzioni/fn_check_annullo_movimento_titolo_iva) — quando una forzatura si può annullare
> * [anagrafiche.trgfn_stiva_movimenti_guard_annullo](/dbzero/anagrafiche/funzioni/trgfn_stiva_movimenti_guard_annullo) — il presidio della riga di annullo
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — la fattura che ha mosso il plafond non si disfa
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — i tipi `PLAFOND` e `PLAFOND_RIGA`: chi disfa il movimento, e come

---

### 🎯 Scopo Principale

`anagrafiche.soggetti_titoli_iva_movimenti` è il registro del plafond: quanto tetto di un titolo IVA è stato usato,
un movimento alla volta. `anagrafiche.soggetti_titoli_iva.imponibile_utilizzato` è la somma di queste righe, e
nessuno la scrive a mano.

---

### Tre tipi di movimento

| Movimento | Segno | Da dove |
| --- | --- | --- |
| `FATTURA` | positivo o negativo | una riga di fattura sotto il titolo: positiva consuma, negativa (uno sconto, un componente di kit negativo) restituisce. Lo scrive `anagrafiche.fn_consuma_plafond_titolo_iva_righe` |
| `NOTA_CREDITO` | negativo | una riga di rettifica di una nota di credito restituisce ciò che la riga rettificata aveva consumato. Lo scrive `anagrafiche.fn_restituisci_plafond_nota_credito` |
| `FORZATURA` | positivo o negativo | l'operatore, col motivo |

Il plafond si consuma sul **netto** della fattura: la riga negativa scrive il suo movimento col suo segno, e resta
di tipo `FATTURA` perché il tipo dice quale documento l'ha prodotto. La fattura non restituisce mai più di quanto
essa stessa consuma, quindi la sua somma resta fra zero e la capienza. Lo zero non è un movimento.

---

### ⭐ Perché un registro e non una colonna

Il consumato doveva essere memorizzato e correggibile a mano, per le fatturazioni fuori dal sistema, e la nota di
credito doveva restituirlo. Un numero memorizzato e forzabile a mano diverge in silenzio da ciò che rappresenta; su
un plafond è il numero che l'Agenzia delle Entrate verifica.

Col registro la forzatura ha un motivo, un autore e una data; il consumo è algebrico, senza casi speciali per la
nota di credito; la riconciliazione col fatturato è una lettura, non un'indagine.

---

### La forma di ogni riga

* **Una forzatura non nomina nessuna fattura**, gli altri due tipi sì: esiste per registrare ciò che il sistema non
  ha fatturato. Senza, «forzatura» sarebbe la scorciatoia per scrivere un consumo di fattura saltando la funzione
  che lo calcola, la sola che prende il lock.
* **La forzatura ha un motivo**, e uno spazio non è un motivo.
* **La riga di fattura** si nomina solo insieme alla sua fattura.
* **La data è obbligatoria e non ha default**: la porta chi scrive, la data documento della fattura o quella che
  l'operatore dichiara. Un lotto di fatturazione può girare il giorno dopo, e un registro fiscale datato con
  l'orologio del lotto racconterebbe il giorno sbagliato.
* **Lo stesso documento non consuma due volte lo stesso titolo**: un'unicità su titolo, tipo, fattura e riga, sui
  soli movimenti che nominano una fattura. È la rete sotto il lock e sotto l'idempotenza della funzione di consumo,
  che rilegge i movimenti invece di riscriverli. Due forzature identiche invece sono ammesse: possono essere due
  fatti distinti.

Ogni movimento richiede un titolo attivo alla conferma dell'operazione (`E_ATTIVO_PADRE_NON_ATTIVO`). La funzione di
consumo un titolo spento lo rifiuta prima, col suo codice.

---

### ⭐ Un movimento di documento è coerente col suo documento

Le regole dei movimenti `FATTURA` e `NOTA_CREDITO` stanno sul registro, così valgono per ogni strada che lo scrive,
non solo per le due funzioni. Le tiene `anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento`, prima
dell'inserimento:

* il movimento nomina la sua riga, e la riga è del documento;
* il titolo è del cliente del documento e dell'emittente che l'ha emesso;
* un `FATTURA` sta su un documento che non è una nota di credito, su una riga capofila che non è una rettifica; un
  `NOTA_CREDITO` sta su una nota di credito, su una riga di rettifica;
* una riga consuma un titolo solo.

---

### ⭐ La nota di credito restituisce entro due tetti

La restituzione va sullo stesso titolo del consumo della riga rettificata, anche se scaduto: il plafond è di quella
dichiarazione. I tetti sono due, e vale il più stretto:

* le restituzioni di tutte le note che rettificano una riga non superano quanto quella riga aveva consumato;
* le restituzioni verso le righe di una fattura non superano quanto la fattura ha consumato al netto. Una fattura
  con la merce a +1000 e uno sconto a −100 ha consumato 900, e una nota sull'intera riga da 1000 ne restituisce 900.

La rettifica di una riga che non ha consumato, come uno sconto, non restituisce niente. La funzione si ferma ai
tetti da sola; una scrittura diretta che li supera la rifiuta il guard (`E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO`).

---

### ⛔ Il registro è solo aggiunte

Una riga scritta non si modifica e non si cancella: `UPDATE` e `DELETE` sono rifiutati con
`E_TITOLO_IVA_MOVIMENTO_IMMUTABILE`. Si vietano tutte e due, e la metà che sembra meno grave è la peggiore: un
`UPDATE` riscrive la storia in silenzio, perché l'accumulatore ricalcola e il totale resta «giusto».

Ne seguono tre cose:

* dell'accumulatore gira solo il ramo dell'inserimento;
* **un titolo con movimenti non si spegne e non si cancella**: la disattivazione è rifiutata
  (`E_ATTIVO_BLOCK_CHILDREN_EXIST`) e la cancellazione la ferma la chiave esterna. Per farlo finire si chiude la sua
  data di fine;
* **un documento che ha mosso il plafond non si disfa**, la fattura che l'ha consumato come la nota di credito che
  l'ha restituito: le porte che riportano una fattura a bozza, annullano un
  lotto o la eliminano la fermano con `E_FATTURE_PLAFOND_CONSUMATO` (`script.fn_check_fatture_legami_fermano_pulizia`,
  che legge i legami della fattura: il movimento è il legame `PLAFOND`, e `PLAFOND_RIGA` quando nomina la riga).

---

### ⭐ Una forzatura sbagliata si annulla con una riga in più

Una forzatura sbagliata non si cancella e non si spegne: si scrive una seconda `FORZATURA` di segno opposto,
collegata alla prima da `annulla_movimento_id`.

* La scrive `anagrafiche.fn_annulla_movimento_titolo_iva`: chi chiama dice quale riga e perché, importo e titolo
  li deriva il database.
* Se si può lo decide `script.fn_check_annullo_movimento_titolo_iva`, la stessa che spegne il pulsante in
  `anagrafiche.vw_stiva_movimenti_dettaglio`.
* La riga di annullo la presidia `anagrafiche.trgfn_stiva_movimenti_guard_annullo`: stesso titolo, importo
  esattamente opposto.

Una riga e non un flag, perché il registro resta solo aggiunte; perché l'accumulatore somma senza filtri e il
contro-movimento riporta il consumato al valore giusto da sé; perché la data dell'annullo (quando qualcuno si è
accorto dell'errore) è un'informazione; perché si vedono l'errore e la correzione, ognuno col suo motivo.

Un movimento si annulla una volta sola (unicità sul collegamento), non annulla sé stesso (un controllo sulla
riga), e un annullo non si annulla: se la forzatura serve di nuovo se ne scrive una nuova. Il collegamento non si
svuota mai da solo: la chiave esterna non ha azioni sulla cancellazione.

Un annullo si può rifiutare anche per un motivo che sorprende: se nel frattempo le note di credito hanno superato
le fatture, togliere la forzatura porterebbe la somma sotto zero (`PLAFOND_NEGATIVO`). Il motivo spegne il
pulsante, così l'operatore lo scopre guardando e non premendo.

---

### Il conto non va sotto zero, e il tetto non si controlla qui

L'accumulatore rifiuta una somma negativa (`E_TITOLO_IVA_UTILIZZATO_NEGATIVO`): nessuna lettura del dominio la
ammette.

Il superamento del tetto invece non si blocca. Sulle fatture non si presenta, perché la funzione di consumo
spezza le righe sulla capienza; sulle forzature è un'informazione sul mondo: se le fatturazioni fuori sistema
sfondano il plafond, è il plafond registrato a essere sbagliato, e impedire di scriverlo impedirebbe di
accorgersene. Un titolo sfondato lo mostra la lista dei titoli sfondati del backend.

---

### Chi li vede

La tabella ha la RLS, e la eredita dal titolo: una sessione con ruolo applicativo `OPERATORE` vede e scrive i
movimenti dei titoli presentati a un emittente del suo perimetro; le sessioni degli altri ruoli applicativi non ne
vedono nessuno. I controlli dell'annullo che devono rileggere un movimento fuori perimetro (la check e il guard)
girano coi privilegi del proprietario.

---

### ⚠️ Che cosa oggi non copre

* **La nota di credito dal segno non restituisce.** Le sue righe non nominano una riga rettificata, quindi non c'è
  un consumo da cui togliere.
* **I tetti della restituzione non hanno un lock nel guard.** Il lock sul titolo lo prende la funzione di
  restituzione; due scritture dirette concorrenti potrebbero leggere lo stesso «già restituito». È la strada che
  il backend non espone.

---

### Codici errore

* `E_TITOLO_IVA_MOVIMENTO_IMMUTABILE` — una modifica o una cancellazione di un movimento.
* `E_TITOLO_IVA_MOVIMENTO_INCOERENTE` — un movimento di documento non coerente col documento che nomina.
* `E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO` — una restituzione oltre il consumo della riga o della fattura
  rettificata.
* `E_TITOLO_IVA_UTILIZZATO_NEGATIVO` — la somma del registro scenderebbe sotto zero.
* `E_TITOLO_IVA_ANNULLO_NON_AMMESSO`, `E_TITOLO_IVA_ANNULLO_INCOERENTE` — una riga di annullo non ammessa o
  incoerente.
* `E_ATTIVO_PADRE_NON_ATTIVO` — un movimento su un titolo spento, alla conferma.

I controlli sulla forma della riga (tipo, segno, fattura, motivo, auto-annullo) rispondono con l'errore del
vincolo.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-titoli-iva.sql` — il registro che alimenta l'accumulatore, il movimento
  negativo che riduce il plafond usato, la somma sotto zero, la forzatura senza motivo o con una fattura.
* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — la nota di credito che restituisce, i due
  tetti, il titolo scaduto, e ogni rifiuto del guard dei movimenti di documento.
* `db/pgtap/anagrafiche/test-soggetti-titoli-iva-due-emittenti.sql` — il titolo di un altro emittente su una fattura
  rifiutato.
* `db/pgtap/anagrafiche/test-stiva-movimenti-annullo-v1.sql` — l'annullo e i suoi rifiuti, `UPDATE` e `DELETE` sul
  registro rifiutati.
* `db/pgtap/vendite/test-reset-fattura-plafond-consumato-v1.sql` — la fattura che ha consumato plafond fermata dalle
  tre porte e dalla pulizia col codice, invece che da un errore grezzo della chiave esterna.

---

### Note di migrazione

* 2026-08-29 — nasce col titolo.
* 2026-08-31 — il registro diventa solo aggiunte, e nasce l'annullo col contro-movimento. Prima la regola era una
  promessa del backend, senza nulla nel database che la imponesse.
* 2026-10-04 — un movimento `FATTURA` può essere negativo: il plafond si consuma sul netto della fattura. Lo stesso
  giorno si decide che una fattura che ha consumato plafond non si disfa.
* 2026-12-02 — nasce la restituzione della nota di credito, e il guard dei movimenti di documento: prima i movimenti
  `NOTA_CREDITO` non li scriveva nessuna funzione, il titolo non si confrontava col documento e un movimento di
  fattura poteva non nominare la riga.
* 2026-12-23 — il motivo del plafond consumato lo dà la check dei legami della fattura; la check dedicata è ritirata.

---

{% include-markdown "signature-core.md" %}
