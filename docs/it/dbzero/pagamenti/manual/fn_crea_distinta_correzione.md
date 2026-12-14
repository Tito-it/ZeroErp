## 📘 Documentazione Concettuale – Funzione `pagamenti.fn_crea_distinta_correzione`

> **Ultimo aggiornamento**: 14 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [pagamenti.vendite_contabili](/dbzero/pagamenti/tabelle/vendite_contabili) — la distinta corretta e la distinta nuova, legate da `contabile_corretta_id`
> * [pagamenti.vendite_contabili_righe](/dbzero/pagamenti/tabelle/vendite_contabili_righe) — le righe registrate che si copiano a segno opposto
> * [pagamenti.vendite_movimenti](/dbzero/pagamenti/tabelle/vendite_movimenti) — i movimenti che la correzione, una volta registrata, compensa
>
> Approfondimento funzioni:
>
> * [pagamenti.fn_posta_contabile](/dbzero/pagamenti/funzioni/fn_posta_contabile) — la registrazione, dell'originale prima e della correzione poi
> * [pagamenti.fn_posta_riga_tardiva](/dbzero/pagamenti/funzioni/fn_posta_riga_tardiva) — la registrazione di una riga rimasta indietro, anche dopo la correzione
> * [pagamenti.fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile) — il building block che condivide, e che qui non si usa
> * [script.fn_guard_azione](/dbzero/script/funzioni/fn_guard_azione) — il permesso in prima riga
> * [pagamenti.trgfn_vendite_contabili_gen_codice](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_gen_codice) — il numero della distinta nuova
> * [pagamenti.trgfn_vendite_contabili_righe_guard_rata](/dbzero/pagamenti/funzioni/trgfn_vendite_contabili_righe_guard_rata) — la capienza della rata, che la correzione incontra all'abbinamento
>
> Guide:
>
> * [Gestione dei pagamenti](/guide/gestione-dei-pagamenti) — la correzione guidata nel giro della distinta

---

### 🎯 Scopo Principale

Corregge una distinta registrata con un atto nuovo: apre una distinta in bozza che contiene,
a segno opposto, le righe che l'originale ha registrato. Non registra niente: la bozza la
registra una persona, dopo averla guardata.

Una distinta registrata non si annulla, perché ha prodotto movimenti: si corregge con una
distinta di segno opposto. Non esiste un concetto di storno: la correzione è una distinta come
le altre, con importi negativi, e a distinguerla è solo il legame `contabile_corretta_id`.

---

### Si corregge solo ciò che è stato registrato

La distinta di partenza deve essere `CHIUSA`. Una bozza non si corregge: si modifica, ed è un
altro gesto. La funzione blocca la distinta di partenza prima di guardarla, così fra la domanda
«è già stata corretta?» e la scrittura del legame non passa nessun altro.

**Una correzione per distinta.** Se la distinta ha già una correzione, la funzione rifiuta
nominandola; sotto il rifiuto parlante c'è l'unicità di `contabile_corretta_id`. Correggere la
**correzione** resta possibile: il legame punta a lei, e la catena si legge.

Una distinta che non esiste e una distinta fuori dal perimetro di chi agisce danno la stessa
risposta (vedi «Chi la esegue»).

---

### ⭐ Le righe: i fatti dell'originale, ma da abbinare

Si copiano **solo le righe `POSTATA`**, quelle che hanno prodotto un movimento. Le altre righe
attive non si copiano: si contano, e l'esito le restituisce in `righe_saltate`.

Ogni riga nuova porta l'importo cambiato di segno e i fatti dell'originale: fattura, cliente,
rata, date e `riferimento_ente`, che è lo stesso pagamento del mondo e l'unico appiglio per
ritrovarlo nell'estratto conto. Lo stato invece è **`DA_ABBINARE`**, non `ABBINATA`: una riga
di segno opposto su una rata saldata dal movimento che si corregge è fuori capienza, e nascere
già abbinata vorrebbe dire forzare al posto dell'operatore. In `DA_ABBINARE` la riga non occupa
spazio e il guard della capienza non la esamina; l'abbinamento, e la sua eventuale forzatura,
restano il gesto di una persona.

---

### La distinta nuova

Nasce in `BOZZA`, `MANUALE`, sullo stesso centro, sullo stesso canale e sullo **stesso
emittente** dell'originale: quindi sullo stesso registro, col progressivo successivo, assegnato
dal numeratore. La data contabile è quella passata, di default il giorno operativo; la data di
registrazione è il giorno operativo. Nel `meta` porta il codice della distinta corretta e il
motivo, se dato.

La testata si inserisce direttamente e non con
[fn_get_or_create_vendite_contabile](/dbzero/pagamenti/funzioni/fn_get_or_create_vendite_contabile):
quel building block condivide, e le righe di correzione finirebbero nella distinta di lavoro del
giorno. Il building block, dal canto suo, non riusa mai una correzione: il primo incasso
digitato a mano quel giorno, sullo stesso canale, non finisce dentro di lei.

---

### Gli esiti

* `CREATA` — la distinta nuova esiste; la risposta porta il suo id, quante righe sono state
  create e quante saltate.
* `NULLA_DA_CORREGGERE` — la distinta non ha righe registrate: non è un errore, e non nasce
  niente.

---

### 🔐 Chi la esegue

È un verbo: `SECURITY DEFINER` col `search_path` fissato, eseguibile dall'applicazione e non da
`PUBLIC`. L'applicazione legge la testata della distinta ma non la scrive.

* **Il permesso** è la prima riga: l'azione `registra_distinta`, la stessa della
  registrazione, perché correggere una distinta registrata ne apre un'altra da registrare.
  Senza l'azione, o senza utente in sessione, `E_PERMESSO_NEGATO`.
* **Il perimetro** lo rimette la funzione, perché il proprietario non è filtrato dalla row
  security: prende la distinta di partenza bloccata e la giudica sul perimetro di chi agisce.
  Fuori dal perimetro risponde `E_CONTABILE_NON_TROVATA`, come una distinta che non esiste.
* **Le GUC delle porte** «GUC + proprietario» (la registrazione tardiva, la cancellazione delle
  righe contabili, il reset del lotto) si spengono all'ingresso: dentro una funzione del
  proprietario una GUC accesa prima aprirebbe una porta che il gesto non chiede.

---

### ⚠️ Che cosa oggi non copre

* **Le righe registrate dopo non le corregge nessuno.** La correzione copia le `POSTATA` che
  vede, e la registrazione tardiva di una `SOSPESA` dell'originale resta possibile anche dopo:
  quel movimento non entra nella correzione, e una seconda correzione dell'originale è
  rifiutata.

---

### Codici errore

* `E_PERMESSO_NEGATO` — chi agisce non ha l'azione `registra_distinta`.
* `E_PAGAMENTI_CHIAMATA_NON_VALIDA` — la distinta è nulla o non positiva (tecnico).
* `E_CONTABILE_NON_TROVATA` — la distinta non esiste o è fuori dal perimetro di chi agisce.
* `E_CONTABILE_CORREZIONE_NON_REGISTRATA` — la distinta non è `CHIUSA`.
* `E_CONTABILE_GIA_CORRETTA` — la distinta ha già una correzione, che il rifiuto nomina.
* `E_CONTABILE_STATO_NON_CONFIGURATO` — manca a catalogo `BOZZA` della distinta o
  `DA_ABBINARE` della riga (tecnico).
* i codici del numeratore e della sede dell'emittente, dai trigger della testata.

---

### Test

* `db/pgtap/pagamenti/test-fn-crea-distinta-correzione.sql` — una bozza non si corregge; una
  riga nuova per ogni riga registrata, le altre contate; la somma opposta all'originale; le
  righe con fattura e rata in `DA_ABBINARE`, e l'abbinamento che incontra la capienza; la
  testata in `BOZZA`, `MANUALE`, sullo stesso centro e col legame; la seconda correzione
  rifiutata e la correzione della correzione ammessa; il numero sullo stesso registro.
* `db/pgtap/pagamenti/test-distinta-giro-2a-v1.sql` — l'operatore di un'altra azienda riceve
  `E_CONTABILE_NON_TROVATA`; il building block non riusa la distinta di una correzione.
* `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql` — eseguibile dall'applicazione, non
  da `PUBLIC`.

---

### Note di migrazione

* 2026-08-28 — nasce la correzione guidata; lo stato di storno della distinta era già stato
  ritirato dal catalogo.
* 2026-09-15 — la distinta nuova copia l'emittente dell'originale e prende il numero dal suo
  registro.
* 2026-12-14 — diventa `SECURITY DEFINER` con la porta: l'azione `registra_distinta`, il
  perimetro sulla distinta di partenza, le GUC di porta spente all'ingresso. Fino ad allora
  girava coi diritti e la row security di chi la chiamava. Lo stesso giorno la chiave di riuso
  del building block smette di prendere le correzioni.

---

{% include-markdown "signature-core.md" %}
