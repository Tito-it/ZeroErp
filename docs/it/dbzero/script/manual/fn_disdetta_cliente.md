## 📘 Documentazione Concettuale – Funzione `script.fn_disdetta_cliente`

> **Ultimo aggiornamento**: 20 dicembre 2026
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [anagrafiche.clienti](/dbzero/anagrafiche/tabelle/clienti) — la riga che si chiude
> * [anagrafiche.billing_account](/dbzero/anagrafiche/tabelle/billing_account) — il conto, che la disdetta non tocca
> * [config.stati_cliente](/dbzero/config/tabelle/stati_cliente) — lo stato chiuso
> * [config.transizioni_stati_cliente](/dbzero/config/tabelle/transizioni_stati_cliente) — il grafo: da quali stati si chiude
>
> Approfondimento funzioni:
>
> * [anagrafiche.trgfn_clienti_guard_stato_date](/dbzero/anagrafiche/funzioni/trgfn_clienti_guard_stato_date) — il guard che applica il grafo
> * [anagrafiche.trgfn_clienti_set_periodo](/dbzero/anagrafiche/funzioni/trgfn_clienti_set_periodo) — il periodo del cliente, ricavato dalle date
> * [anagrafiche.fn_check_pdp_occupato](/dbzero/anagrafiche/funzioni/fn_check_pdp_occupato) — l'occupazione del punto di prelievo, letta dal periodo
> * [script.fn_subentro_cliente](/dbzero/script/funzioni/fn_subentro_cliente) — la chiusura con subentro
>
> Guide:
>
> * [Generazione di un cliente](/guide/generazione-cliente) — subentro e disdetta nel ciclo di vita del cliente

---

### 🎯 Scopo Principale

La disdetta: chiude un cliente senza che nessuno gli subentri, scrivendo la data di cessazione e lo stato chiuso.

Fa **solo** questo. Il resto lo fanno i trigger del cliente: il periodo si ricalcola dalle date, la riga si storicizza e
l'audit registra chi l'ha chiusa.

---

### Da quale stato si chiude lo decide il grafo

La funzione non sceglie gli stati da cui si può chiudere: scrive lo stato chiuso, e il guard della tabella applica il grafo
delle transizioni. Oggi si chiudono un cliente attivo e uno sospeso (fatturabile o no); un cliente annullato, pre-contrattuale
o già chiuso no. Su un cliente già chiuso parla il guard della data di chiusura, che da uno stato chiuso non la lascia spostare.

Lo stato chiuso si trova per codice interno, non per id: la configurazione resta un dato.

---

### ⭐ La data di cessazione è l'ultimo giorno di servizio

Il cliente è in fornitura fino a tutto il giorno di cessazione; dal giorno dopo il punto di prelievo è libero per un nuovo
contratto. L'occupazione non la scrive nessuno: si legge dal periodo del cliente con `anagrafiche.fn_check_pdp_occupato`,
anche quando la cessazione è futura, e chiunque chiuda un cliente per un'altra strada ottiene lo stesso effetto.

La data di cessazione non può venire prima della data di attivazione: un cliente non cessa prima di essere cominciato.

---

### ⚠️ Il billing account non viene toccato

È una scelta, non una dimenticanza: il conto resta attivo dopo la disdetta, perché servono ancora fatture finali, conguagli e
riconciliazioni. La chiusura del conto è un'operazione separata, da fare quando il ciclo economico è concluso, non quando
finisce la fornitura. Un conto non si riattiva: chi torna apre una catena nuova.

---

### La differenza dal subentro

Questa è la cessazione **senza** subentro: dal giorno dopo il punto di prelievo resta libero. Nel subentro invece passa al
cliente nuovo, e la continuità della fornitura va preservata. Sono due verbi distinti proprio perché l'effetto sul punto di
prelievo è opposto.

---

### ⚠️ Che cosa oggi non copre

* Oggi nessun oggetto del database né il backend la chiama: la provano solo i test. È il verbo della disdetta descritto dalla
  guida del cliente, e aspetta il suo chiamante.
* Il commento dentro il corpo nomina fra i trigger a cascata un `trgfn_clienti_sync_stato_pdp` che non esiste più: il punto di
  prelievo non ha uno stato di occupazione da allineare.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — cliente o data di cessazione mancanti, o id del cliente non positivo.
* `E_CONFIG_MANCANTE` — lo stato chiuso non c'è in `config.stati_cliente`.
* `E_CLIENTE_NON_TROVATO` — il cliente non esiste.
* `E_DATA_CESSAZIONE_INVALIDA` — la data di cessazione viene prima della data di attivazione.
* Dalla tabella, per il guard degli stati: `E_CLIENTE_STATO_TRANSIZIONE_INVALIDA` (il grafo non ammette la chiusura dallo
  stato in cui il cliente si trova) e `E_CLIENTE_DATA_CHIUSURA_IMMUTABILE` (il cliente è già chiuso).

---

### Test

* `db/pgtap/script/test-fn-disdetta-cliente.sql` — i parametri, il cliente che non c'è, la data prima dell'attivazione, la
  chiusura riuscita con stato e periodo, il punto di prelievo occupato l'ultimo giorno e libero il giorno dopo, il conto che
  resta attivo, la disdetta di un cliente già chiuso che fallisce.
* La chiamano anche, come passo di una fixture, i test della chiave unica del cliente manuale e dei punti di canale.

---

### Note di migrazione

* 2026-10-14 — da quale stato si chiude passa al grafo delle transizioni: prima la funzione accettava solo un cliente attivo,
  con un codice suo, oggi ritirato.
* 2026-11-30 — la data di cessazione diventa l'ultimo giorno di servizio, compreso nel periodo, e l'occupazione del punto di
  prelievo si legge dal periodo invece che da uno stato del punto.

---

{% include-markdown "signature-core.md" %}
