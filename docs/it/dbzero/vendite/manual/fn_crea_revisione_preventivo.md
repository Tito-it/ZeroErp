## 📘 Documentazione Concettuale – Funzione `vendite.fn_crea_revisione_preventivo`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.preventivi](/dbzero/vendite/tabelle/preventivi) — la testata che si copia
> * [vendite.preventivi_righe](/dbzero/vendite/tabelle/preventivi_righe) — le righe
> * [vendite.preventivi_righe_componenti](/dbzero/vendite/tabelle/preventivi_righe_componenti) — i componenti dei kit
> * [vendite.preventivi_indirizzi](/dbzero/vendite/tabelle/preventivi_indirizzi) — gli indirizzi
>
> Approfondimento viste:
>
> * [vendite.vw_preventivi](/dbzero/vendite/views/vw_preventivi) — quale revisione è quella valida
>
> Approfondimento funzioni:
>
> * [script.fn_check_prezzi_in_attesa](/dbzero/script/funzioni/fn_check_prezzi_in_attesa) — il divieto con un prezzo in attesa
> * [script.fn_data_consegna_ammessa](/dbzero/script/funzioni/fn_data_consegna_ammessa) — la data chiesta dal cliente, sulla copia
> * [script.fn_note_righe_copia](/dbzero/script/funzioni/fn_note_righe_copia) — le note di riga
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza delle righe copiate
> * [vendite.fn_crea_revisione_offerta](/dbzero/vendite/funzioni/fn_crea_revisione_offerta) — la gemella dell'offerta
>
> Guide:
>
> * [Gestione preventivi](/guide/gestione-preventivi) — le revisioni
> * [Le righe del documento](/guide/righe-del-documento) — che cosa passa da un documento al successivo

---

### 🎯 Scopo Principale

Crea la revisione successiva di un preventivo: stesso numero, `rev` aumentato di uno, in bozza. Copia la testata, le righe attive, i
componenti dei kit, le note di riga e gli indirizzi.

Restituisce l'identificativo della revisione nuova, il numero e il numero di revisione.

---

### Da quali stati si revisiona

Dallo **stato di emissione** e da quello di **scadenza**, che il vocabolario `config.stati_doc_preventivi` dichiara. Un preventivo scaduto
si ripropone così: la revisione nasce in bozza, e lì si riscrive la validità.

⛔ Da un preventivo accettato no. L'accettazione chiude la negoziazione e apre lo smistamento: le righe potrebbero essere già in un ordine o
in una commessa. Per cambiare qualcosa dopo l'accettazione si crea un preventivo nuovo. Lo stesso vale per rifiutato, evaso e annullato.

---

### Una bozza alla volta per numero

Se dello stesso numero c'è già una revisione nello stato iniziale, la funzione rifiuta. È lo stato in cui la revisione nuova nasce: glielo
mette `script.trgfn_doc_stato_iniziale`, letto dal vocabolario.

---

### ⭐ Prima l'esito del prezzo, poi la revisione

Con una riga o un componente attivo **in attesa** di approvazione la revisione non si crea. La copia porta con sé stato e pratica di
approvazione: una riga in attesa resterebbe legata alla pratica della revisione vecchia, e sulla nuova l'attesa non finirebbe mai.

Un prezzo approvato o rifiutato invece non ferma niente, e si copia com'è. Azzerare il rifiuto farebbe passare un prezzo che il
responsabile ha respinto.

Il pulsante «Crea revisione» è spento con lo stesso motivo, perché legge la stessa funzione.

---

### La revisione di prima non si tocca

Nessuno stato e nessun flag cambia sulla revisione di partenza. Quale sia quella valida si **calcola** in `vendite.vw_preventivi`: appena
nasce la nuova, la precedente risulta superata; se la nuova si annulla, la precedente torna valida da sola.

---

### La testata

Copia cliente, istanza, utility, validità, valuta, termine di pagamento, competenza, fatturazione immediata e dati liberi. La data è
quella di oggi. I totali nascono a zero e li ricalcola il trigger delle righe, che scatta a ogni riga copiata: l'ultimo passaggio le vede
tutte.

⭐ **Anche l'azienda che emette si copia.** La revisione è lo stesso documento. Se la si lasciasse riempire dal default della sessione, un
amministratore che lavora su più aziende otterrebbe quella sbagliata, e il guard che confronta emittente e cliente rifiuterebbe la
revisione.

---

### ⚠️ Le righe: un elenco esplicito di colonne

La copia nomina le colonne una per una: una colonna nuova sulla riga **non passa** finché qualcuno non la nomina qui, e si perde senza un
errore. Lo presidia un test, che è rosso se una colonna di `vendite.preventivi_righe` non è né copiata né dichiarata esclusa con la sua
ragione.

Passano le righe attive con quantità maggiore di zero, una alla volta, nel loro ordine. Che cosa **non** si copia, e perché:

* la **posizione**: la assegna il database in coda, e l'ordine resta lo stesso, compattato;
* la **natura di vendita**: la deriva e la congela dall'articolo il trigger della riga;
* identificativi, dati di audit e transazione.

---

### La data chiesta dal cliente

Si copia: l'ha chiesta la controparte, non è una promessa da rinegoziare.

⚠️ **Tranne una data già passata.** La revisione nasce con la data di oggi, e una consegna non viene prima del documento: una richiesta
anteriore arriva vuota, e si riscrive in bozza. Non si rifiuta la revisione, perché sul preventivo di partenza, fuori bozza, la data non
si correggerebbe. E non si porta a oggi, perché sarebbe una richiesta che il cliente non ha fatto. La revisione di partenza conserva la
sua.

---

### Il prezzo e la sua storia

Con il prezzo viaggiano la sua provenienza (origine, versione e riga di listino, contesto del calcolo) e le marche di approvazione.

⭐ I controlli sul prezzo scattano quando lo si **modifica**, non alla revisione. Lo stato di approvazione è quindi l'unico segno che un
prezzo fuori dai limiti è stato autorizzato: se si perdesse, la revisione avrebbe lo stesso prezzo senza la marca.

⚠️ La pratica di approvazione resta agganciata alle righe di tutte e due le revisioni, e nomina quella di partenza.

---

### La riga copiata dice da dove viene

Ogni riga nuova porta la provenienza: il tipo `PREVENTIVO`, la chiave della revisione di partenza e la riga copiata. Non eredita quella
della riga vecchia, che dice da dove veniva lei.

---

### ⭐ I componenti dei kit si copiano tutti, anche quelli spenti

Spegnere un componente opzionale è una scelta che si può annullare. Se la copia lasciasse indietro gli spenti, sulla revisione nuova non
si potrebbero più riaccendere. Arrivano spenti, e il prezzo del kit resta quello di prima, perché lo sommano i soli componenti attivi.

* Ogni componente si lega alla riga nuova per identità: l'identificativo che la riga ha appena ricevuto.
* Le quantità le ricalcola il trigger del componente, dal coefficiente e dalla quantità della riga.
* ⚠️ Un componente spento passa dagli stessi guard di uno attivo. Se il catalogo lo ha tolto dalla distinta dopo la revisione di partenza,
  la revisione si ferma e dice quale.
* Un componente **spento e in attesa** di approvazione arriva senza marca e senza pratica: sulla revisione nuova quella richiesta non
  avrebbe mai un esito. ⚠️ Quando lo si riaccende nessuno chiede di nuovo l'approvazione di quel prezzo.

---

### Note di riga e indirizzi

Le note di riga passano sulle righe nuove, col loro segno di stampa. Le note di testata no. Gli indirizzi si copiano tutti, così come
sono: non si rileggono dall'anagrafica.

---

### Chi la può chiamare

Gira coi diritti di chi la chiama: il perimetro delle aziende resta il suo. Chi ha creato la revisione lo scrive il trigger di audit.

---

### ⚠️ Che cosa oggi non copre

* **Una revisione superata si può revisionare.** La funzione guarda lo stato e la presenza di una bozza, non se esiste già una revisione
  successiva viva. Con due revisioni emesse dello stesso numero, la nuova può nascere dalla vecchia (PR-4).
* **Le righe con quantità negativa non passano.** La riga si salva e si vede sul preventivo, ma sulla revisione nuova non c'è, senza un
  avviso (PR-2).
* **Un preventivo che non c'è risponde «stato corrente non trovato».** Succede con un identificativo inesistente o fuori perimetro; gli
  altri verbi del preventivo rispondono `E_PREV_NOT_FOUND` (PR-5).
* **Nessun lucchetto sulla testata di partenza.** A differenza dei verbi di stato, questa funzione non blocca il preventivo mentre calcola
  il numero di revisione. A difendere il dato resta il vincolo di unicità di numero e revisione (PR-6).

---

### Codici errore

| Codice | Quando |
| --- | --- |
| `E_PARAMETRO_INVALIDO` | identificativo del preventivo assente, zero o negativo |
| `E_PREV_STATO_CORRENTE_NON_TROVATO` | preventivo inesistente o non visibile |
| `E_PREV_REVISIONE_STATO_NON_AMMESSO` | il preventivo non è né nello stato di emissione né in quello di scadenza |
| `E_PREV_REVISIONE_BOZZA_ESISTENTE` | c'è già una revisione in bozza con lo stesso numero |
| `E_DOC_PREZZO_PENDENTE` | una riga o un componente attivo ha il prezzo in attesa di approvazione |

---

### Test

* `db/pgtap/vendite/test-fn-crea-revisione-preventivo.sql` — stati ammessi, righe e indirizzi copiati, emittente.
* `db/pgtap/vendite/test-fn-crea-revisione-preventivo-riga-completa-v1.sql` — l'elenco delle colonne di riga, completo o dichiarato.
* `db/pgtap/vendite/test-righe-e-componenti-le-altre-famiglie-v1.sql`, `db/pgtap/vendite/test-righe-e-componenti-debiti-residui-v1.sql` —
  i componenti spenti, e lo spento in attesa.
* `db/pgtap/vendite/test-data-consegna-vs-data-documento-v1.sql`, `db/pgtap/vendite/test-date-consegna-ordine-v1.sql` — la data chiesta dal
  cliente.
* `db/pgtap/script/test-trgfn-default-emittente-fiscale-v1.sql` — l'emittente copiato e non ricavato dalla sessione.
* `db/pgtap/vendite/test-righe-catena-descrizione-note-v1.sql` — le note di riga.
* `db/pgtap/vendite/test-provenienza-prezzo-copie-v1.sql` — la provenienza del prezzo.

---

### Note di migrazione

* 2026-05-03 — l'accettato esce dagli stati ammessi: con lo smistamento già partito la revisione era ambigua.
* 2026-05-15 — il flag persistito della revisione attiva sparisce dalla tabella: la revisione valida si calcola nella vista.
* 2026-09-24 — il divieto con un prezzo in attesa.
* 2026-10-08 — i componenti si copiano tutti e si legano per identità; prima solo gli attivi, abbinati per ordine di creazione.
* 2026-10-31 — si revisiona anche da scaduto (brief-db-scadenza-preventivi).

---

{% include-markdown "signature-core.md" %}
