## 📘 Documentazione Concettuale – Tabella `vendite.ddt`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.ddt_righe](/dbzero/vendite/tabelle/ddt_righe) — le righe della bolla
> * [vendite.ddt_righe_prelievi](/dbzero/vendite/tabelle/ddt_righe_prelievi) — da dove esce la merce di ogni riga
> * [vendite.ddt_indirizzi](/dbzero/vendite/tabelle/ddt_indirizzi) — l'indirizzo di consegna
> * [vendite.ordini_righe_fulfillment](/dbzero/vendite/tabelle/ordini_righe_fulfillment) — il legame riga d'ordine ↔ riga di bolla
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso da cui nasce la bolla di riconsegna
> * [config.stati_doc_ddt](/dbzero/config/tabelle/stati_doc_ddt) — il vocabolario degli stati
> * [config.transizioni_stati_ddt](/dbzero/config/tabelle/transizioni_stati_ddt) — i passaggi ammessi
> * [config.causali_trasporto](/dbzero/config/tabelle/causali_trasporto) — perché la merce viaggia
> * [config.sorgenti](/dbzero/config/tabelle/sorgenti) — il catalogo dei tipi di documento d'origine
>
> Approfondimento viste:
>
> * [vendite.vw_ddt_lista](/dbzero/vendite/views/vw_ddt_lista) — la lista delle bolle
> * [vendite.vw_ddt_vendita_azioni](/dbzero/vendite/views/vw_ddt_vendita_azioni) — l'azione «conferma la vendita»
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — la bolla che evade un ordine
> * [vendite.fn_genera_ddt_riconsegna](/dbzero/vendite/funzioni/fn_genera_ddt_riconsegna) — la bolla che riconsegna un reso
> * [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt) — il verbo di stato, che muove anche il magazzino
> * [vendite.fn_annulla_ddt](/dbzero/vendite/funzioni/fn_annulla_ddt) — il verbo d'annullo, con la conferma dei legami
> * [vendite.fn_ddt_conferma_vendita](/dbzero/vendite/funzioni/fn_ddt_conferma_vendita) — la vendita confermata a un cliente sospeso
> * [script.fn_check_ddt_emittibile](/dbzero/script/funzioni/fn_check_ddt_emittibile) — tutto ciò che ferma l'emissione
> * [script.fn_available_actions_ddt](/dbzero/script/funzioni/fn_available_actions_ddt) — che cosa si può fare adesso su una bolla
> * [vendite.fn_documento_legami](/dbzero/vendite/funzioni/fn_documento_legami) — i documenti collegati alla bolla
> * [vendite.trgfn_doc_testata_lock_fuori_bozza](/dbzero/vendite/funzioni/trgfn_doc_testata_lock_fuori_bozza) — che cosa si ferma dopo la bozza
> * [vendite.trgfn_doc_guard_delete_solo_bozza](/dbzero/vendite/funzioni/trgfn_doc_guard_delete_solo_bozza) — si cancella solo la bozza vuota
> * [script.trgfn_guard_sorgente](/dbzero/script/funzioni/trgfn_guard_sorgente) — il guard unico della provenienza
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — la bolla, dalla bozza alla consegna
> * [Gestione magazzino](/guide/gestione-magazzino) — uscite, arrivi e storni
> * [Il modello del documento di vendita](/guide/modello-documento-di-vendita) — le regole comuni a tutti i documenti
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza

---

### 🎯 Scopo Principale

La testata della bolla: il documento che accompagna la merce dal magazzino al destinatario. Dice chi spedisce, a chi, perché, con
quale trasporto, da quale magazzino, e a che punto è il viaggio.

Sta fra l'ordine, che è l'impegno a consegnare, e la fattura. Le righe stanno in `vendite.ddt_righe`; da dove esce
fisicamente la merce lo dicono i prelievi di ogni riga.

---

### Cliente, destinatario, mittente e vettore

* Il **cliente** è il billing account. In bozza può mancare: lo pretende l'emissione, quando la causale manda merce a un
  cliente. Cliente e utility vanno insieme: o ci sono tutti e due, o nessuno.
* Il **destinatario** c'è sempre. Con un cliente ne è la copia; senza cliente è libero (il deposito, il terzista), purché non sia
  il cliente di un'azienda che chi scrive non vede.
* Il **mittente** è facoltativo.
* Il **vettore** è facoltativo, ed è un vettore vero, acceso quando la bolla lo sceglie o lo cambia
  (`E_DDT_VETTORE_NON_ATTIVO`). Spento dopo, resta sulla bolla: la bolla è storia.

---

### Da quale documento nasce la bolla

La bolla dice il documento da cui nasce con le colonne del modello della provenienza: il tipo, e la chiave del documento
(`sorgente_id`, perché ordine e reso si riconoscono dall'id). I tipi sono due:

* **l'ordine** (`ORDINE_VENDITA`) — la bolla che lo evade. È la condizione perché `vendite.trgfn_ddt_normalize` erediti
  dall'ordine cliente, utility, valuta ed emittente;
* **il reso** (`RESO_VENDITA`) — la bolla di riconsegna, che riporta al cliente la merce rientrata.

La bolla nata da sola le ha tutte vuote. Il documento d'origine deve esistere, e finché una bolla lo cita non si cancella. Fuori bozza
la provenienza è ferma (`E_DOC_SORGENTE_FUORI_BOZZA`), e il cliente della bolla è sempre quello del documento da cui nasce. Le
righe portano a loro volta la provenienza della riga d'ordine o di reso.

Un ordine può dare più bolle, una per consegna. Gli ordini dietro una bolla si leggono dai legami delle righe, oppure dalla
provenienza della testata: non c'è un oggetto che leghi le due testate.

---

### Il ciclo della bolla

```text
DRAFT → EMESSO → SPEDITO → CONSEGNATO ⇄ RESO
  └────────┴──→ ANNULLATO
```

Una bolla si annulla da bozza o da emessa. Spedita o consegnata non si annulla più. Diventa `RESO` solo da `CONSEGNATO`, e quel
passaggio, come il ritorno, non lo chiede l'operatore: lo scrivono i verbi del reso.

* **Lo stato non si scrive a mano.** Una bolla nasce nello stato iniziale del vocabolario, e cambia stato solo dal suo verbo
  (`vendite.fn_cambia_stato_ddt`, o `vendite.fn_annulla_ddt` per l'annullo). Una scrittura diretta è rifiutata
  (`E_DOC_STATO_SOLO_DAL_VERBO`).
* **I passaggi sono righe di configurazione**, con il permesso che chiedono e l'etichetta del pulsante. Quelli che non ci sono, o sono
  spenti, sono rifiutati (`E_STATO_DDT_TRANSIZIONE_NON_VALIDA`).
* **Lo stato dell'ordine non dipende da questi passaggi.** Dipende dai legami fra le righe: l'ordine risulta evaso quando la
  bolla nasce, non quando arriva. Torna indietro quando un legame si ritira.

---

### Che cosa ferma l'emissione

Una bozza può essere incompleta. I controlli stanno tutti all'emissione, in una check sola (`script.fn_check_ddt_emittibile`) letta
dal pulsante e dai guard: almeno una riga di merce, la causale, il cliente quando la causale lo vuole, i prezzi e le aliquote
quando la bolla vende, i prezzi autorizzati, gli oneri che hanno un senso su quella bolla, l'indirizzo di consegna, il cliente verificato
e non sospeso, e infine la merce.

Il **numero** si assegna in quel momento, dal registro, perché una bozza scartata non lasci buchi. Numero e progressivo non si
scrivono a mano, nemmeno in bozza: li ferma il lucchetto di colonna.

---

### Il magazzino: da dove esce la merce, e dove arriva

`magazzino_id` è il magazzino di partenza. Se manca alla nascita, la bolla prende quello predefinito della sua azienda.
`magazzino_arrivo_id` c'è solo sulla bolla di trasferimento fra depositi, ed è diverso dalla partenza. Tutti e due sono
dell'azienda che emette (`E_DDT_MAGAZZINO_INCOERENTE`), e fuori bozza sono fermi (`E_DDT_MAGAZZINO_IMMUTABILE`).

Una bolla **muove merce** quando la sua causale di trasporto è collegata a una causale di magazzino e almeno un articolo è gestito a
magazzino. Allora:

| Passaggio | Che cosa succede nel registro di magazzino |
| --- | --- |
| emissione | un'uscita per ogni prelievo, dal magazzino di partenza |
| spedizione | niente |
| consegna di un trasferimento | un arrivo per ogni prelievo, nel magazzino d'arrivo |
| consegna di una vendita | niente: la merce è già uscita |
| annullo | lo storno di tutti i movimenti che la bolla ha scritto |

I movimenti li scrive il verbo di stato, nella stessa transazione: o cambiano lo stato e il magazzino, o nessuno dei due.

---

### La vendita confermata

A un cliente sospeso la merce parte solo se un operatore ha confermato la vendita. La bolla che evade un ordine guarda il segno
dell'ordine; quella senza ordine porta il suo, in `vendita_confermata_at` e `vendita_confermata_da_auth_user_id` (quando e chi, tutti
e due o nessuno). Il segno lo scrive `vendite.fn_ddt_conferma_vendita`.

---

### Che cosa si cambia dopo la bozza

* **Fermi** appena la bolla esce dalla bozza: data, valuta, anno, serie, registro, causale, cliente e destinatario, magazzini,
  azienda che emette, documento d'origine.
* **Aperti** finché la bolla è emessa, spedita o consegnata: mittente, vettore, aspetto dei beni, modalità di addebito, colli, pesi,
  volume, targa, autista, partenza, consegna prevista, tracciamento, `meta`. Sono i dati del viaggio, che spesso si sanno dopo. Resa o
  annullata, la bolla è chiusa (`E_DOC_CHIUSO`).

---

### ⛔ Si cancella solo la bozza vuota

Una bolla si cancella nello stato in cui nasce e senza righe attive (`E_DELETE_DOC_NON_BOZZA`, `E_DELETE_DOC_CON_RIGHE`). Una bolla
emessa si annulla.

In bozza una riga si toglie anche se evade un ordine: il legame si ritira con lei e la quantità torna da evadere. Non si toglie
solo la riga che è l'origine di un reso (`E_DELETE_RIGA_DOC_REFERENZIATA`).

Alla modifica e alla cancellazione, dall'emissione in poi, testata e righe lasciano una copia nello storico.

---

### L'azienda che emette, e chi vede la bolla

L'azienda (`emittente_fiscale_id`) c'è sempre, ed è la chiave del perimetro. Su una bolla nata da un ordine è quella dell'ordine;
senza documento d'origine è quella predefinita dell'operatore o, se l'operatore non ne ha una, quella del cliente. Con un cliente
dev'essere comunque la sua (`E_DOC_EMITTENTE_BA_INCOERENTE`).

* **In lettura** la policy di riga mostra a un operatore solo le bolle delle sue aziende. L'applicazione non è proprietaria della
  tabella, quindi la policy vale per lei; il proprietario del database ne è esente.
* **In scrittura** un guard rifiuta una bolla di un'azienda fuori dal perimetro (`E_SCOPE_EMITTENTE`). Una sessione applicativa
  senza utente si ferma (`E_SCOPE_SENZA_UTENTE`): non passa in silenzio.

⛔ **Chi legge l'emittente gira dopo chi lo risolve.** Su una bolla nata da un ordine l'emittente arriva solo col trigger di
normalizzazione, che viene dopo tutta la fascia `_a10_`. Per questo il magazzino predefinito, il numero e i guard di perimetro e di
magazzino stanno in fascia `_z10_`: prima, la bolla generata da un ordine nascerebbe senza magazzino e non si emetterebbe. Un
trigger nuovo che legge l'emittente all'inserimento va lì.

---

### La corsia di fatturazione: `fatturazione_immediata`

Dice se la bolla si fattura subito o nel giro differito.

| Valore | Corsia | Arriva a |
| --- | --- | --- |
| vero | immediata (lotto `GIORNALIERO`) | `DEFINITIVA`: si numera da sola |
| falso, il valore di nascita | differita (lotto `MASSIVO`) | `EMESSA`: la numerazione è un atto separato |

**Si stabilisce prima dell'invio a commessa.** Il valore si legge una volta sola, quando le righe vanno in commessa, e lì decide in
quale commessa finiscono. Dopo non conta più, e la modifica è rifiutata (`E_FATT_IMMEDIATA_NON_MODIFICABILE`). Chi cambia idea dopo usa
l'emissione mirata per gruppo fatturabile.

⚠️ **Non governa il prezzo bloccato.** Sui preventivi i due valori vanno insieme; qui sono indipendenti, e vanno tenuti tali.

---

### Dall'altra parte: la commessa

Una riga di bolla va in commessa quando la bolla è arrivata allo stato che l'ordine ha scelto per la fatturazione; senza ordine, da
spedita in poi. La causale deve essere fatturabile e il cliente ci deve essere. Perché una riga non ci va lo dice, riga per riga,
[vendite.fn_ddt_push_diagnosi](/dbzero/vendite/funzioni/fn_ddt_push_diagnosi).

---

### La chiave del documento

Il numero è unico per registro, anno e serie. Registro, anno, serie, numero e progressivo sono una cosa sola: si scrivono insieme,
all'emissione. Il progressivo è il numero nudo del contatore, e c'è solo se il numero viene dal registro.

---

### ⚠️ Che cosa oggi non copre

* **Il segno della vendita confermata si scrive anche senza il suo verbo.** L'applicazione può scrivere direttamente le due colonne,
  e nessun guard le nomina: il permesso e la regola «solo in bozza» valgono per chi passa dal verbo. (DD-3)
* **L'anno di un numero arrivato da fuori viene da oggi, non dalla data della bolla.** Se chi crea la bolla porta il numero e non
  l'anno, l'anno è quello del giorno operativo. Nessun verbo di oggi porta il numero. (DD-7)
* **La consegna di un trasferimento si decide sulla configurazione del momento.** Se la causale di trasporto ha cambiato
  collegamento durante il viaggio, l'arrivo non si scrive: lo racconta
  [vendite.fn_cambia_stato_ddt](/dbzero/vendite/funzioni/fn_cambia_stato_ddt). (DD-2)

---

### Codici errore

I codici che la tabella solleva, per famiglia; quelli dell'emissione stanno nelle pagine dei guard.

* Stato: `E_DOC_STATO_SOLO_DAL_VERBO`, `E_DOC_STATO_INIZIALE_NON_VALIDO`, `E_STATO_DDT_TRANSIZIONE_NON_VALIDA`,
  `E_DOC_ANNULLO_CON_LEGAMI`.
* Fuori bozza: `E_DOC_IDENTITA_FUORI_BOZZA`, `E_DDT_CAUSALE_IMMUTABILE`, `E_DDT_CLIENTE_IMMUTABILE`, `E_DDT_MAGAZZINO_IMMUTABILE`,
  `E_DOC_EMITTENTE_FUORI_BOZZA`, `E_DOC_SORGENTE_FUORI_BOZZA`, `E_DOC_CHIUSO`.
* Cliente e origine: `E_DOC_CLIENTE_DIVERSO_DA_BA`, `E_DOC_CLIENTE_DIVERSO_DA_SORGENTE`, `E_DOC_SORGENTE_NON_TROVATA`,
  `E_DOC_EMITTENTE_BA_INCOERENTE`.
* Numero: `E_CODICE_NON_MODIFICABILE`.
* Cancellazione: `E_DELETE_DOC_NON_BOZZA`, `E_DELETE_DOC_CON_RIGHE`.

---

### Test

* `db/pgtap/vendite/test-ddt-stati-dal-vocabolario-v1.sql` — gli stati letti dal vocabolario, il numero all'emissione.
* `db/pgtap/vendite/test-ddt-da-ordine-emittente-prima-dei-lettori-v1.sql` — chi legge l'emittente gira dopo chi lo risolve.
* `db/pgtap/vendite/test-ddt-magazzino-testata-v1.sql` — il magazzino predefinito, e fermo fuori bozza.
* `db/pgtap/vendite/test-ddt-causale-immutabile-v1.sql` — la causale ferma dopo l'emissione.
* `db/pgtap/vendite/test-esecutivi-ba-coppia-v1.sql` — cliente, utility, destinatario e documento d'origine.
* `db/pgtap/magazzino/test-ddt-scarico-v1.sql` e `db/pgtap/magazzino/test-ddt-trasferimento-v1.sql` — uscite, arrivi e storni.
* `db/pgtap/rls/test-rls-ddt-ef-whitelist-write.sql` — il perimetro in scrittura.

---

### Note di migrazione

* 2026-07-27 — arriva `fatturazione_immediata`: prima il flag esisteva solo sul preventivo
  (brief-db-emissione-fattura-per-documento-sorgente).
* 2026-08-05 — si ritira la vista materializzata `mv_ddt_ordini`, che nessuno leggeva né aggiornava.
* 2026-08-26 — la testata si cancella solo in bozza.
* 2026-08-31 — numero e forma passano dal catalogo dei formati al motore dei registri.
* 2026-09-28 — la bolla porta i magazzini, e l'emissione scrive lo scarico (brief-db-magazzino-lotto-3-scarico-da-ddt).
* 2026-10-13 — i trigger che leggono l'emittente passano in fascia `_z10_`.
* 2026-10-25 — lo stato si cambia solo dal verbo, per ogni bolla (brief-modello-documento-vendita).
* 2026-11-06 — la provenienza passa alla chiave tipizzata, e la bolla di riconsegna dichiara come origine il reso
  (brief-db-sorgente-documento-e-riga).
* 2026-11-07 — la cancellazione, fino ad allora concessa a ogni bozza, vuole la bozza vuota.

---

{% include-markdown "signature-core.md" %}
