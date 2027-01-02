## 📘 Documentazione Concettuale – Funzione `vendite.fn_push_preventivo_a_ordine`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — il preventivo accettato
> * [vendite.ordini](/dbzero/vendite/tabelle/ordini) — l'ordine che nasce
> * [pratiche.pratiche_sorgenti](/dbzero/pratiche/tabelle/pratiche_sorgenti) — l'aggancio alla pratica, se c'è
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi_righe_smistabili_ordine](/dbzero/vendite/views/vw_preventivi_righe_smistabili_ordine) — quali righe passano
>
> Approfondimento funzioni:
>
> * [vendite.fn_preventivo_proietta_stato_smistamento](/dbzero/vendite/funzioni/fn_preventivo_proietta_stato_smistamento) — il preventivo diventa evaso
> * [vendite.fn_ordine_riga_componenti_init](/dbzero/vendite/funzioni/fn_ordine_riga_componenti_init) — i componenti dei kit sull'ordine
> * [vendite.trgfn_ordini_normalize](/dbzero/vendite/funzioni/trgfn_ordini_normalize) — la corsia di fatturazione dell'ordine
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza di testata e righe
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — le note di riga
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — lo smistamento
> * [Gestione ordini](/guide/gestione-ordini) — l'ordine e le date di consegna
> * [Le righe del documento](/guide/righe-del-documento) — che cosa passa da un documento al successivo

---

### 🎯 Scopo Principale

Porta la merce di un preventivo accettato in un ordine nuovo, in bozza: testata, indirizzi, righe, componenti dei kit e note, tutto in una
transazione.

Restituisce l'identificativo dell'ordine.

---

### Quali righe passano

Quelle che la vista delle righe smistabili dà per il preventivo: merce, attive, non ancora in un ordine. Chi chiama può chiederne solo
alcune, e dallo stesso preventivo possono nascere più ordini. Una riga già ordinata, anche se richiesta, non passa di nuovo. Se non ne
resta nessuna la funzione rifiuta.

I servizi non passano di qui: vanno in commessa.

---

### L'ordine dichiara da dove viene

La testata porta la provenienza: il tipo `PREVENTIVO` e la chiave del preventivo. Ogni riga ha **due** legami con la riga del preventivo, e
fanno due lavori diversi:

* il **consumo** (`preventivo_riga_id`) dice che la riga è occupata. L'annullo dell'ordine lo azzera, e la riga torna da ordinare;
* la **provenienza** resta per sempre, anche dopo l'annullo: dice da dove la riga è nata.

---

### Che cosa viaggia con la riga

* Prezzo e sconto del preventivo, con la provenienza del prezzo. L'ordine non ricalcola i prezzi delle righe semplici.
* La **natura di vendita** con cui il preventivo ha venduto la riga, anche se nel frattempo l'articolo è cambiato.
* La descrizione, la quantità nell'unità scelta dall'operatore, e l'ordine delle righe.
* Le note di riga, col loro segno di stampa.
* Gli indirizzi del preventivo, fra i tipi ammessi sull'ordine.

---

### La data chiesta dal cliente

Passa come richiesta del cliente. La data confermata nasce vuota: è la nostra promessa, e si decide sull'ordine.

⚠️ **Una richiesta già passata arriva vuota.** L'ordine nasce con la data di oggi, e una consegna non viene prima del documento. Le altre
due strade sono state scartate:

* rifiutare lo smistamento: il preventivo è accettato, la sua data non si correggerebbe più, e tutto resterebbe fermo;
* portarla alla data dell'ordine: nella colonna della richiesta del cliente finirebbe una richiesta che il cliente non ha fatto.

La richiesta vera resta sulla riga del preventivo.

---

### La corsia di fatturazione

Quella che chiede chi chiama passa com'è. Se non la indica, resta vuota di proposito: «non ho scelto» è ciò che permette all'ordine di
ereditarla dal billing account del cliente.

---

### ⭐ L'ordine e il preventivo evaso, o tutti e due o nessuno

In coda la funzione riproietta lo stato del preventivo: se non resta residuo né di merce né di servizi, diventa `EVASO`. Sta nella stessa
transazione, così non può esistere un ordine creato con un preventivo rimasto fermo ad accettato.

---

### L'aggancio alla pratica

Se chi chiama indica una pratica, il preventivo vi entra come origine e l'ordine come documento collegato. Il collegamento dell'ordine
porta anche il flusso che lo ha generato, se indicato. Ripeterlo non crea doppioni.

---

### Il rifiuto porta dove serve

Un preventivo non accettato e uno che non c'è danno lo stesso errore. Nel primo caso l'errore porta anche il bersaglio, cioè il preventivo
da aprire per accettarlo; nel secondo no, perché non ci sarebbe dove andare. Il bersaglio si cita per `id`, la chiave con cui
l'applicazione raggiunge il preventivo, non per `uid`, la chiave con cui lo cita la provenienza.

Gira coi diritti di chi la chiama: il perimetro delle aziende resta il suo.

---

### ⚠️ Che cosa oggi non copre

* **I kit non passano come sono sul preventivo.** All'ordine arrivano i prezzi dei soli componenti attivi e diversi da zero; poi i
  componenti si creano da capo, tutti attivi, dalla distinta alla data dell'ordine. Un componente **spento** torna quindi acceso col prezzo
  di listino, e uno **a prezzo zero** prende il prezzo di listino. Se il listino non ce l'ha, lo smistamento si ferma. Un componente
  aggiunto o tolto dalla distinta dopo il preventivo cambia la composizione dell'ordine (PR-3).
* **Una revisione superata si smista.** La funzione guarda solo che il preventivo sia accettato, non che sia la revisione valida del suo
  numero (PR-4).
* **Una riga di merce con quantità negativa ferma tutto.** La vista la dà fra le righe da smistare, ma la riga d'ordine ammette solo quantità
  positive: il vincolo della tabella la rifiuta, senza un codice di dominio (PR-2).
* **Nessun lucchetto sul preventivo.** A differenza dei verbi di stato, questa funzione non blocca la testata mentre conta le righe. A
  impedire che una riga finisca in due ordini resta il vincolo di unicità (PR-6).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_VALIDAZIONE` | identificativo del preventivo assente, zero o negativo |
| `E_VENDITA_PREVENTIVO_PUSH_STATO_NON_AMMESSO` | il preventivo non è accettato, non esiste o non è visibile |
| `E_VENDITA_PREVENTIVO_NESSUNA_RIGA_ORDINE` | nessuna riga di merce da ordinare, fra quelle chieste |

In più passano, col loro codice, gli errori dell'ordine, dei suoi componenti e del resolver dei prezzi.

---

### Test

* `db/pgtap/vendite/test-fn-push-preventivo-a-ordine-v1.sql` — provenienza, legame di riga, evaso atomico, bersaglio del rifiuto.
* `db/pgtap/vendite/test-annullo-documento-con-legami-v1.sql` — l'annullo dell'ordine libera le righe, e lo smistamento si rifà.
* `db/pgtap/vendite/test-date-consegna-ordine-v1.sql`, `db/pgtap/vendite/test-data-consegna-vs-data-documento-v1.sql` — la data chiesta dal
  cliente.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — la provenienza del prezzo.
* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — le note di riga.

---

### Note di migrazione

* 2026-07-08 — il passaggio a evaso entra nella funzione: prima era una chiamata separata del backend. Nello stesso giro, il flusso sul
  collegamento alla pratica.
* 2026-10-12 — la regola di evaso si sposta nella proiezione, comune all'annullo e all'invio in commessa.
* 2026-11-06 — la testata dichiara la provenienza con le colonne comuni a tutti i documenti (brief-db-sorgente-documento-e-riga).

---

{% include-markdown "signature-core.md" %}
