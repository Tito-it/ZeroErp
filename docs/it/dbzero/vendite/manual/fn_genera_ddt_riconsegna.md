## 📘 Documentazione Concettuale – Funzione `vendite.fn_genera_ddt_riconsegna`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.resi](/dbzero/vendite/tabelle/resi) — il reso, da cui la bolla nasce
> * [vendite.resi_righe_riconsegne](/dbzero/vendite/tabelle/resi_righe_riconsegne) — il legame che chiude la voce di coda
> * [vendite.ddt](/dbzero/vendite/tabelle/ddt) — la bolla generata
>
> Approfondimento viste:
>
> * [vendite.vw_resi_da_riconsegnare](/dbzero/vendite/views/vw_resi_da_riconsegnare) — la coda delle riconsegne
> * [vendite.vw_partite_merce](/dbzero/vendite/views/vw_partite_merce) — perché la riconsegna non si rifattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_genera_ddt_da_ordine](/dbzero/vendite/funzioni/fn_genera_ddt_da_ordine) — la gemella, da un ordine
> * [vendite.fn_conferma_reso](/dbzero/vendite/funzioni/fn_conferma_reso) — la conferma del reso
> * [vendite.fn_resi_riga_residuo_riconsegna](/dbzero/vendite/funzioni/fn_resi_riga_residuo_riconsegna) — quanto resta da riconsegnare
> * [vendite.fn_chiudi_riconsegna_reso](/dbzero/vendite/funzioni/fn_chiudi_riconsegna_reso) — l'altra uscita: la merce che non torna al cliente
> * [vendite.fn_ddt_trigger_ordine_testata](/dbzero/vendite/funzioni/fn_ddt_trigger_ordine_testata) — la corsia di fatturazione dell'ordine dietro il reso
> * [script.fn_sorgente_provenienza](/dbzero/script/funzioni/fn_sorgente_provenienza) — la provenienza da scrivere
> * [script.fn_guard_livello](/dbzero/script/funzioni/fn_guard_livello) — il permesso
> * [script.trgfn_righe_guard_articolo_ammesso](/dbzero/script/funzioni/trgfn_righe_guard_articolo_ammesso) — il controllo che la porta della riconsegna apre
>
> Guide:
>
> * [Gestione DDT](/guide/gestione-ddt) — il reso e la riconsegna
> * [Sorgente polimorfa](/guide/sorgente-polimorfa) — il modello della provenienza
> * [Architettura permessi](/guide/architettura-permessi-e-autorizzazioni) — il verbo e la porta

---

### 🎯 Scopo Principale

Genera la bolla che rispedisce al cliente la merce di un reso confermato, e chiude quella parte della coda delle riconsegne.

Restituisce l'id della bolla, in bozza. Si può chiedere, per riga di reso, la quantità di una riconsegna parziale; senza richiesta si riconsegna tutto ciò che resta. Senza una data vale quella operativa.

È una transazione sola.

---

### Chi la chiama, e su quale reso

Gira con i permessi del proprietario, fuori dalla policy di riga. Permesso e perimetro li controlla quindi lei, all'ingresso:

* **il permesso**, prima di tutto: il livello `TUTTO` sull'oggetto `vendite.reso`, o sull'area vendite se l'oggetto non ha un livello suo. È ciò che l'endpoint controlla già, quindi chi arriva dall'interfaccia non riceve un rifiuto nuovo;
* **il perimetro**, una volta, sul reso. Un reso di un'altra azienda risponde come uno che non c'è, prima di dire il suo stato. Il resto discende dal reso, e la bolla nuova la giudica anche il guard di perimetro della tabella.

Il reso dev'essere **emesso**, cioè nello stato che il vocabolario marca così: la conferma.

---

### La porta della riconsegna

Mentre scrive le righe apre una porta che nomina quel reso. Il controllo degli articoli esenta allora i suoi: si restituisce ciò che è uscito, anche se l'articolo nel frattempo è diventato «solo componente».

La porta vale solo per il proprietario della tabella, cioè qui dentro: un'applicazione che la aprisse e scrivesse una riga di bolla sarebbe rifiutata. La funzione la spegne all'ingresso e la richiude subito dopo le righe; in errore la riporta indietro
l'annullamento della transazione.

---

### Che cosa nasce

1. **La testata**, in bozza, che eredita dalla bolla d'origine ciò che è una scelta (sotto). Dichiara il **reso** come documento d'origine, sempre, anche quando dietro c'è un ordine: quello si ritrova dai legami.
2. **Gli indirizzi** della bolla d'origine, dei tipi che la bolla ammette oggi. Senza, il database avrebbe generato una bolla che non si può emettere.
3. **Le righe**, una per riga di reso con qualcosa da riconsegnare, con la natura di vendita della riga che era uscita.
4. **Il legame col reso**, che chiude la voce di coda, e quello **con l'ordine**, se c'è, che richiude il suo residuo.
5. **Le note di riga** del reso, con la loro scelta di stampa.

Infine lo stato degli ordini coinvolti si ricalcola.

Chiamarla due volte non riconsegna due volte: le righe già coperte si saltano. Se non resta niente è un errore (`E_RESO_NESSUNA_RICONSEGNA_PENDENTE`), e la testata già creata sparisce.

---

### Quanto si riconsegna

Ciò che resta è la quantità resa, meno quella già rispedita, meno quella a cui si è **rinunciato** chiudendo la riconsegna.

Una richiesta più grande **si riduce** a ciò che resta: chiesti dieci pezzi con sette rinunciati, ne partono tre. È diverso dall'evasione di un ordine, dove è un errore, ed è voluto: la quantità è giusta in partenza, invece di essere rifiutata dopo che la bolla è nata.

Riconsegna e chiusura sono le due uscite della stessa attività: la merce torna al cliente, oppure no.

---

### ⭐ Eredita ciò che è una scelta, non ciò che è una misura

Una scelta vale finché non la si cambia; una misura vale per il viaggio in cui è stata presa.

**Si eredita la relazione**: con chi e perché la merce si muove. È la stessa relazione commerciale eseguita una seconda volta.

| Che cosa | Perché |
| --- | --- |
| cliente, destinatario, utility, valuta, azienda | sono gli stessi |
| causale di trasporto | il perché del movimento non cambia, ed è obbligatoria per emettere |
| aspetto dei beni | è la stessa merce, tornata indietro |
| modalità di addebito del trasporto | è un patto sulle spese |
| mittente e vettore | spedisce lo stesso soggetto, di solito con lo stesso corriere |
| corsia di fatturazione | è un patto commerciale; che non si fatturi due volte lo garantisce la partita |

⛔ **Non si eredita il viaggio.** Copiarlo scriverebbe fatti falsi su un documento di trasporto.

| Che cosa | Perché no |
| --- | --- |
| colli, pesi, volume | sbagliati per costruzione: parte una parte delle righe, e una parte della quantità |
| targa, autista | sono di un viaggio già fatto |
| partenza, consegna prevista | date di un viaggio concluso |
| codice di tracciamento | punterebbe il cliente al collo **precedente**: non un campo vuoto, un'informazione sbagliata |

---

### ⚠️ Il vettore vuoto dice qualcosa

Gli altri dati di trasporto vuoti non si stampano. Il vettore sì: senza, la stampa scrive «Mezzo proprio», cioè afferma che la merce viaggia col mezzo di chi vende. Fra due affermazioni non verificate, il corriere dell'andata è quella che di solito è vera. Se è sbagliato si cambia, in bozza o anche
dopo, finché la bolla non è chiusa.

Se il corriere dell'andata è stato **spento** non si eredita, e il campo nasce vuoto: lo sceglie l'operatore. Se non lo fa, la stampa dice «Mezzo proprio».

---

### ⚠️ Ereditare non deve impedire di generare

Causale, aspetto, modalità di addebito, aliquota, vettore e tipi di indirizzo passano **solo se sono ancora accesi**. Una bolla non accetta un elemento ritirato, e copiarlo da una bolla vecchia farebbe fallire la generazione: un errore duro al posto di un campo vuoto.

Il controllo sui tipi di indirizzo sembra ridondante, perché la bolla d'origine li ha già passati. Serve per un tipo ritirato dopo.

Per la stessa ragione, se la bolla d'origine non si trova la funzione non si ferma: la testata nasce coi campi vuoti, e i controlli dell'emissione fanno il loro mestiere.

---

### ⭐ Il prezzo: con un ordine no, senza ordine sì

| Il reso | Prezzo, sconto, aliquota | Perché |
| --- | --- | --- |
| ha un ordine dietro | restano vuoti | il prezzo si legge dalla riga d'ordine, attraverso il legame. Una copia sarebbe un secondo numero, che diverge al primo cambio di prezzo |
| non ha un ordine | si copiano dalla riga di bolla d'origine, con la provenienza del prezzo | non c'è un altro posto da cui leggerli, e senza la bolla non si emette |

⚠️ Il prezzo sta sulla riga di **bolla** d'origine, non su quella di reso: il reso fotografa quantità, non valore.

⚠️ L'**aliquota** copiata è una misura di attesa. È stata scritta quando non c'era ancora il risolutore dell'aliquota di riga, per non avere una riga con un prezzo e imposta zero. Il risolutore oggi c'è, e questa funzione continua a copiare.

---

### Non si fattura due volte

Una riconsegna non si rifattura, nemmeno quando la riga ha un prezzo: quella merce è già contata sulla bolla d'origine, e la riga nuova non ha un conto suo.

L'eccezione è giusta: i pezzi **accreditati** con una nota di credito sono usciti dal fatturato, e riconsegnarli è una vendita nuova. Lo racconta la partita di merce.

---

### ⚠️ Che cosa oggi non copre

* **Il kit rinasce senza componenti.** La funzione copia le righe e non i loro componenti. Se il kit si muove a magazzino per componenti, la merce rientrata col reso riparte e nessuno la scarica: la giacenza resta più alta del vero, e un secondo reso di quella bolla non farebbe rientrare niente. La vista di controllo `dbops.vw_ddt_emessi_senza_scarico`
  non lo vede, perché conta i prelievi, e non ce ne sono. (DD-1)
* **La riga di reso e la bolla citata dal reso possono non corrispondere.** Nessun controllo impone che la riga resa sia di quella bolla. La testata si eredita dalla bolla citata dal reso, il prezzo dalla riga resa: è il motivo per cui il prezzo si legge dalla riga. (RE-1)

---

### Codici errore

* `E_PERMESSO_NEGATO` — manca il livello sul reso.
* `E_VALIDAZIONE` — reso mancante.
* `E_RESO_NOT_FOUND` — il reso non c'è, o è fuori dal perimetro.
* `E_RESO_NON_CONFERMATO` — il reso non è confermato. È la stessa porta di chi chiude e riapre la riconsegna.
* `E_RESO_NESSUNA_RICONSEGNA_PENDENTE` — non resta niente da riconsegnare.

---

### Test

* `db/pgtap/vendite/test-fn-genera-ddt-riconsegna-eredita-v1.sql` — che cosa si eredita e che cosa no, il prezzo, la bolla che si emette, la partita. ⚠️ Le misure del viaggio devono restare vuote **anche quando l'origine le ha**: è ciò che impedisce a chi allarga la copia di portarsele dietro.
* `db/pgtap/vendite/test-porta-ddt-riconsegna-v1.sql` — il permesso, il perimetro e la porta.
* `db/pgtap/vendite/test-ponte-riconsegna-copre-riga-v1.sql` — il legame col reso.

---

### Note di migrazione

* 2026-07-26 — ciò che resta si legge al netto delle rinunce.
* 2026-08-28 — la bolla eredita la testata e gli indirizzi dalla bolla d'origine e, senza ordine, il valore della riga: prima non si emetteva. Lo stesso giorno si decide di non copiare i componenti del kit, quando la bolla non muoveva ancora il magazzino (brief-db-ddt-riconsegna-eredita-testata).
* 2026-11-06 — la bolla nasce sempre dal reso; prima, con un ordine dietro, dichiarava l'ordine (brief-db-sorgente-documento-e-riga).
* 2026-11-25 — gira coi permessi del proprietario, e controlla da sé permesso e perimetro (brief-db-porte-aperte-dalla-sola-guc).
* 2026-11-27 — il vettore spento non si eredita (brief-db-revisione-anagrafiche).

---

{% include-markdown "signature-core.md" %}
