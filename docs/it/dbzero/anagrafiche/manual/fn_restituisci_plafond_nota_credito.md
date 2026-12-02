## 📘 Documentazione Concettuale – Funzione `anagrafiche.fn_restituisci_plafond_nota_credito`

> **Ultimo aggiornamento**: 2 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.soggetti_titoli_iva_movimenti](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva_movimenti) — il registro in cui scrive i movimenti di nota di credito
> * [anagrafiche.soggetti_titoli_iva](/dbzero/anagrafiche/tabelle/soggetti_titoli_iva) — il titolo a cui il plafond torna
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la nota di credito e la fattura che rettifica
> * [vendite.fatture_righe](/dbzero/vendite/tabelle/fatture_righe) — le righe di rettifica, e le righe che rettificano
>
> Approfondimento funzioni:
>
> * [anagrafiche.fn_consuma_plafond_titolo_iva_righe](/dbzero/anagrafiche/funzioni/fn_consuma_plafond_titolo_iva_righe) — la gemella del consumo, che scrive i movimenti di fattura
> * [anagrafiche.fn_plafond_restituibile](/dbzero/anagrafiche/funzioni/fn_plafond_restituibile) — i due tetti, nella sede che legge anche il guard del registro
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_guard_documento](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_guard_documento) — il guard del registro, che rilegge appartenenza e tetti
> * [anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore](/dbzero/anagrafiche/funzioni/trgfn_soggetti_titoli_iva_movimenti_accumulatore) — chi riporta il plafond usato alla somma
> * [vendite.fn_accredita_riga_reso](/dbzero/vendite/funzioni/fn_accredita_riga_reso) — una delle strade che fanno nascere una riga di rettifica
>
> Guide:
>
> * [Il risolutore IVA di riga](/guide/iva-risolutore-di-riga) — il plafond, chi lo consuma e chi lo restituisce

---

### 🎯 Scopo Principale

`anagrafiche.fn_restituisci_plafond_nota_credito` restituisce ai titoli IVA il plafond che le righe rettificate da
una nota di credito avevano consumato. Per ogni riga della nota che rettifica una riga con un consumo, scrive un
movimento di nota di credito sullo stesso titolo, entro quanto quella riga e la sua fattura hanno ancora da
rendere.

La chiama il backend dal passo del lotto che consuma il plafond, per le note di credito del lotto, prima della
numerazione.

---

### ⭐ Il plafond torna al titolo che l'aveva dato

Una riga di rettifica copia l'IVA della riga che rettifica: se quella era coperta da una dichiarazione d'intento,
anche la rettifica esce non imponibile, e il plafond che la riga aveva consumato deve tornare indietro.

Il movimento va sullo **stesso titolo** del consumo della riga rettificata, anche se nel frattempo è scaduto: il
plafond è di quella dichiarazione, non di quella in vigore oggi. Il titolo invece non può essere spento: un titolo
con movimenti non si spegne.

Il movimento nomina la nota di credito e la sua riga di rettifica, e porta la data che chi chiama passa: il lotto
può girare il giorno dopo la data della nota.

---

### ⭐ Due tetti: la riga e la sua fattura

La restituzione non ha una capienza, ha due tetti, e vale il più stretto:

* **la riga rettificata**: le note di credito che la rettificano, sommate, non restituiscono più di quanto la riga
  aveva consumato;
* **la fattura rettificata**: le restituzioni verso le sue righe, sommate, non superano quanto la fattura ha
  consumato al netto. Il plafond si consuma sul netto della fattura, e la nota lo legge allo stesso modo.

Per esempio: la fattura ha la merce a +1000 e uno sconto a −100, tutto sotto il titolo, e ha consumato 900. Una
nota di credito sull'intera riga da 1000 restituisce 900, non 1000: lo sconto aveva già reso gli altri 100. Una
prima nota da 400 sulla merce ne restituisce 400; una seconda da 800 sulla stessa riga ne restituisce 500, il
residuo della fattura, e non 600, il residuo della riga.

In una nota con più righe il tetto della fattura si consuma nell'ordine delle righe della nota. La parte di una
rettifica che supera i tetti non ha plafond da rendere: resta senza movimento.

I due tetti non li calcola lei: li legge da `anagrafiche.fn_plafond_restituibile`, la stessa funzione che legge il
guard del registro. Quello che la madre scrive è esattamente quello che il registro accetta, e la regola non può
rispondere in due modi.

---

### Le righe che non restituiscono niente

* **Una rettifica non negativa** non restituisce.
* **La rettifica di una riga che non aveva consumato**, per esempio uno sconto (il cui movimento è negativo), non
  restituisce: il suo tetto è zero.
* **Le righe senza riga rettificata**, la nota di credito che nasce dal segno di un'attività, restano fuori: non
  nominano un consumo da cui togliere.

Per ogni riga di rettifica la cui riga rettificata ha un movimento di fattura, anche negativo come quello di uno
sconto, la funzione restituisce una riga di risposta, anche quando non c'è niente da rendere: importo zero e nessun
movimento. Una rettifica di una riga che non era sotto nessun titolo non compare.

---

### Le regole della chiamata

* **Il documento** deve esistere ed essere una nota di credito; **la data** deve esserci
  (`E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE`).
* **Il lock**: prima di leggere consumi e restituzioni blocca i titoli toccati, in ordine di identificativo. Due
  note che restituiscono sugli stessi titoli si mettono in fila, e la seconda legge ciò che la prima ha già reso.
* **Idempotenza**: se il movimento di una riga della nota su quel titolo c'è già, la funzione lo rilegge invece di
  scriverlo di nuovo. L'unicità del registro sui movimenti di documento è la rete sotto.
* **Gira coi permessi di chi chiama**: la scrittura passa dalla policy del registro. Il guard del registro, che gira
  coi privilegi del proprietario, rilegge appartenenza del titolo e tetti per ogni strada.

Non è la madre del consumo: il netto della fattura stessa, sconti compresi, lo fa
`anagrafiche.fn_consuma_plafond_titolo_iva_righe`.

---

### ⚠️ Che cosa oggi non copre

* **La nota di credito dal segno non restituisce.** Le sue righe non nominano una riga rettificata, quindi non c'è
  un consumo da cui togliere: la regola resta quella del netto, letta sulla fattura che consuma.

---

### Codici errore

* `E_TITOLO_IVA_RESTITUZIONE_NON_INVOCABILE` — una chiamata rotta: nota di credito non indicata, documento che non
  è una nota di credito, data assente.

Una scrittura che supera un tetto o non è coerente col documento non nasce qui: la funzione si ferma al tetto da
sola, e i rifiuti del guard del registro (`E_TITOLO_IVA_MOVIMENTO_INCOERENTE`,
`E_TITOLO_IVA_RESTITUZIONE_OLTRE_CONSUMO`) riguardano le scritture dirette.

---

### Test

* `db/pgtap/anagrafiche/test-titoli-iva-restituzione-plafond-v1.sql` — la nota che restituisce sullo stesso titolo
  con la sua riga e la data, la rettifica dello sconto che non muove niente, la riga senza consumo e quella dal
  segno lasciate fuori, il plafond usato che scende, l'idempotenza, il tetto della fattura più stretto di quello
  della riga, il tetto della riga più stretto di quello della fattura, la restituzione su un titolo scaduto, i
  rifiuti della chiamata; i due tetti letti da `fn_plafond_restituibile` e non ricalcolati qui.

---

### Note di migrazione

* 2026-12-02 — nasce. Il registro aveva già il tipo di movimento della nota di credito, ma nessuna funzione lo
  scriveva: una nota su una riga coperta da una dichiarazione d'intento usciva non imponibile e il plafond non
  tornava.
* 2026-12-02 — i due tetti escono dal corpo e si leggono da `anagrafiche.fn_plafond_restituibile`, la sede che
  legge anche il guard del registro: prima erano due copie della stessa regola, che davano lo stesso numero.

---

{% include-markdown "signature-core.md" %}
