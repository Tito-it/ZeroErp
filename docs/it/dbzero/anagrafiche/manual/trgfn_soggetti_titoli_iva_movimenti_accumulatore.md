## 📘 Documentazione Concettuale – Trigger function `anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro su cui è montata
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — il titolo di cui scrive il consumato
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — chi scrive i movimenti di fattura, i positivi prima dei negativi
> * [anagrafiche.fn_restituisci_plafond_nota_credito](/dbzero/anagrafiche/funzioni/fn_restituisci_plafond_nota_credito) — chi scrive i movimenti di nota di credito
> * [anagrafiche.fn_annulla_movimento_titolo_iva](/dbzero/anagrafiche/funzioni/fn_annulla_movimento_titolo_iva) — il contro-movimento, che questo trigger somma come gli altri
> * [anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_guard_utilizzato) — il guard che lascia passare solo la somma, cioè questo trigger

---

### 🎯 Scopo Principale

`anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore` riporta il consumato del titolo
(`imponibile_utilizzato`) alla somma del registro dei movimenti, dopo ogni scrittura sul registro, e rifiuta una
somma sotto zero. È ciò che rende vero il consumato memorizzato: nessuno lo scrive a mano.

---

### ⭐ Ricalcola dalla somma, non aggiunge un delta

A ogni movimento scritto rilegge la somma dei movimenti del titolo e la scrive sul titolo, se è cambiata. Un
accumulatore che aggiunge l'importo a quello che c'è va fuori sincrono al primo caso imprevisto; il ricalcolo non
ha casi: qualunque cosa succeda al registro, la colonna dice ciò che il registro dice. Una correzione è una riga
nuova (il contro-movimento di un annullo) e si somma come le altre, senza filtri.

Il registro è solo aggiunte, quindi del trigger gira solo il ramo dell'inserimento. Gli altri due (la modifica e
la cancellazione, che ricalcolano anche il titolo abbandonato quando un movimento cambia titolo) restano come
difesa, nel caso il divieto venisse spento: in quel caso il consumato continuerebbe a dire la verità.

---

### ⭐ Prende il titolo prima di sommare

Prima di leggere la somma prende il titolo `FOR UPDATE`, lo stesso lucchetto delle funzioni di consumo e di
restituzione, e quando i titoli sono due li prende in ordine di identificativo. Chi scrive il registro fuori da
quelle funzioni (una forzatura, un annullo) e corre accanto a un'altra scrittura sullo stesso titolo aspetta che
l'altra chiuda, e poi somma vedendo anche le sue righe. Senza il lucchetto sommava senza le righe dell'altra e
scriveva sul titolo una somma vecchia, che il guard del plafond usato rifiuterebbe con un messaggio che parla di
una scrittura a mano.

---

### ⛔ Il conto sotto zero si rifiuta qui

Una somma negativa è rifiutata con `E_TITOLO_IVA_UTILIZZATO_NEGATIVO`, col tipo del titolo e l'importo. Il caso
arriva da una forzatura negativa sbagliata, o dall'annullo di una forzatura dopo che le restituzioni l'hanno
superata: una nota di credito non restituisce più di quanto la riga e la fattura rettificate hanno consumato, e lo
tiene il guard del registro. Non è un controllo
sulla colonna perché la colonna la scrive questo trigger, dentro una scrittura su un'altra tabella: un errore di
vincolo lì sarebbe muto per chi scrive il movimento.

Il controllo vale a ogni riga scritta: per questo la funzione di consumo scrive prima i movimenti positivi di una
fattura e poi i negativi.

---

### ⛔ Il tetto non si controlla qui, ed è una decisione

Sulle fatture il superamento non si presenta: la funzione di consumo spezza le righe sulla capienza, sotto un lock
sul titolo. Sulle forzature è un'informazione: se le fatturazioni fuori sistema sfondano il plafond, è il plafond
registrato a essere sbagliato, e impedire di scriverlo impedirebbe di accorgersene.

Un titolo sfondato da una forzatura è quindi ammesso, e lo mostra la lista dei titoli sfondati del backend
([API dei titoli IVA del soggetto](/backend/anagrafiche/manual/api_titoli_iva_soggetto)).

---

### Nessun altro scrive il consumato

Questo trigger è l'unico che scrive `imponibile_utilizzato`. Un aggiornamento diretto della colonna con un valore
diverso dalla somma del registro lo rifiuta `anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato`, che lascia
passare questo trigger perché scrive proprio la somma.

---

### Codici errore

* `E_TITOLO_IVA_UTILIZZATO_NEGATIVO` — la somma del registro scenderebbe sotto zero.

---

### Test

* `db/pgtap/anagrafiche/test-soggetti-titoli-iva.sql` — il registro che alimenta il consumato, il movimento negativo
  (una forzatura) che lo riduce, la somma sotto zero rifiutata.
* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — la nota di credito che restituisce e il
  consumato che scende, fino a zero.
* `db/pgtap/anagrafiche/test-stiva-movimenti-annullo-v1.sql` — il contro-movimento che riporta il consumato al
  valore precedente.
* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql`, caso 30 — il lucchetto preso prima della
  somma. È un presidio di forma: la corsa fra due scritture vuole due sessioni, e un pgTAP ne ha una.

---

### Note di migrazione

* 2026-08-31 — il registro diventa solo aggiunte: i rami della modifica e della cancellazione smettono di essere
  raggiungibili.
* 2026-12-02 — il consumato non si può più scrivere a mano: nasce il guard che lascia passare solo la somma. Lo
  stesso giorno nasce la restituzione della nota di credito, e il COMMENT smette di citare la forma a una riga
  ritirata il 2026-10-04. Poi il trigger prende il titolo prima di sommare: una forzatura o un annullo
  concorrenti non lasciano più una somma vecchia.

---

{% include-markdown "signature-core.md" %}
