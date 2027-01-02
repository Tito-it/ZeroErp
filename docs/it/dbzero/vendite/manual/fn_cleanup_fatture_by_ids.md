## 📘 Documentazione Concettuale – Funzione `vendite.fn_cleanup_fatture_by_ids`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il legame lotto-fattura, che si cancella
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — la testata, che si cancella
> * [vendite.tipi_legami_fattura](/dbzero/vendite/tabelle/tipi_legami_fattura) — chi disfa ogni legame della fattura
>
> Approfondimento funzioni:
>
> * [vendite.fn_svuota_fatture_by_ids](/dbzero/vendite/funzioni/fn_svuota_fatture_by_ids) — il nucleo che svuota le fatture, e che questa funzione chiama
> * [vendite.fn_cleanup_fatture_conservando](/dbzero/vendite/funzioni/fn_cleanup_fatture_conservando) — chi la chiama: il lavoro comune dei tre verbi del reset
> * [script.fn_check_fatture_legami_fermano_pulizia](/dbzero/script/funzioni/fn_check_fatture_legami_fermano_pulizia) — i motivi che fermano la pulizia
> * [vendite.fn_reset_fondi_fattura](/dbzero/vendite/funzioni/fn_reset_fondi_fattura) — il reset dei fondi della fattura
> * [vendite.fn_libera_attivita_fatturabili](/dbzero/vendite/funzioni/fn_libera_attivita_fatturabili) — le due scritture del ripristino
> * [vendite.fn_porta_reset_lotto_aperta](/dbzero/vendite/funzioni/fn_porta_reset_lotto_aperta) — la porta del reset
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — il reset del lotto

---

### 🎯 Scopo Principale

Cancella le fatture indicate e riporta indietro tutto ciò che avevano consumato.

---

### ⭐ Che cosa si ripulisce sta qui, e solo qui

**Cosa si ripulisce** sta in questa funzione e nel nucleo che chiama. **Come resta il documento** (annullato, riaperto o
intatto) appartiene all'operazione che chiede la pulizia. I verbi non contengono nessuna riga di pulizia.

Tre operazioni condividono **la stessa** pulizia:

| Operazione | Come lascia il lotto |
| --- | --- |
| [annulla il lotto](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) | **annullato**: il lotto si chiude |
| [riporta in lavorazione](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) | **in bozza**: il lotto resta vivo e riparte |
| [togli la fattura](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) | **non lo tocca**: agisce su una fattura sola |

La correttezza di ognuna dipende dal fatto che facciano esattamente la stessa cosa. ⛔ Un passo di pulizia scritto dentro
un verbo solo lascerebbe agli altri due una pulizia incompleta: fatture cancellate con le attività ancora marcate come
emesse, cioè righe di commessa **senza fattura e irrecuperabili**, perché la selezione di ciò che è da emettere le
scarterebbe per sempre.

I verbi non arrivano qui direttamente: passano da `vendite.fn_cleanup_fatture_conservando`, che mette da parte le fatture
da svuotare senza cancellare.

---

### Due pezzi: svuotare e cancellare

Lo **svuotamento** sta nel nucleo `vendite.fn_svuota_fatture_by_ids`, chiamato con la regola `PULIZIA`: il controllo dei
legami, lo storno dell'arrotondamento, i fondi, le attività, le note, i riepiloghi, le righe, il diario. Qui resta ciò che
è solo della pulizia: **cancellare il legame col lotto e la testata**, coi satelliti che la seguono in cascata.

Lo stesso nucleo serve al recupero dei numeri e alla correzione, che svuotano le fatture e tengono la testata.

---

### ⛔ Che cosa non cancella mai: si ferma prima

Prima di toccare qualunque riga il nucleo controlla i legami della fattura, e se uno ferma **rifiuta** con un errore che
dice cosa fare, invece di esplodere a metà su una chiave esterna:

| Caso | Codice | Perché non si cancella |
| --- | --- | --- |
| su una riga è già registrato un **accredito** | `E_FATTURE_RIGHE_RETTIFICATE` | il legame è il tetto dell'accredito e il riferimento della nota di credito |
| la fattura ha già **mosso il plafond**: l'ha consumato, o da nota di credito l'ha restituito | `E_FATTURE_PLAFOND_CONSUMATO` | il movimento del plafond è un fatto contabile: il registro non si cancella, e la fattura va portata avanti |
| la fattura ha **un altro legame che la pulizia non toglie**: un incasso, una riga di distinta, un riporto, un fondo dato a un'altra fattura, un consumo; sulla fattura numerata anche il numero, il PDF e il tentativo SDI | `E_FATTURE_LEGAMI_FERMANO` | chi disfa ogni legame lo dice il vocabolario `vendite.tipi_legami_fattura`: l'errore porta l'elenco dei legami e, per ognuno, come si disfa |

I verbi si fermano già prima, nelle loro funzioni di controllo, con gli stessi motivi: questo controllo è la difesa della
porta che nessuno ha ancora scritto.

---

### Chi la chiama, e la porta del reset

È **riservata al proprietario**: l'applicazione non la può eseguire. Chi ci arriva è già passato da un verbo, che ha
controllato permesso e perimetro; qui non si ripetono.

La pulizia scrive su tabelle che i loro guard proteggono. Per farlo accende la GUC
`zeroerp.maintenance_reset_lotto_draft`, che apre solo se chi scrive è il proprietario della tabella. L'accende il nucleo
mentre svuota, e di nuovo questa funzione per le sue due cancellazioni; tutti e due la **spengono prima di uscire**.

⭐ Così la porta resta aperta solo mentre la pulizia lavora. Quello che il verbo scrive dopo, come lo stato del lotto, lo
giudicano di nuovo i guard. Per l'applicazione la porta è sempre chiusa: accendere la GUC da sé e scrivere diretta non
apre niente.

---

### ⛔ Prima si ripristina, poi si cancella

L'ordine è portante, non una preferenza di stile. L'attività fatturata punta alla riga di fattura: finché è agganciata, la
cancellazione della riga si ferma sulla chiave esterna. E le attività da liberare si cercano **dalla riga**: senza le
righe non se ne troverebbe nessuna.

⚠️ Chi aggiunge un passo non lo mette fra il ripristino e le cancellazioni.

---

### Che cosa torna indietro

* **L'arrotondamento** delle fatture esce dal saldo del suo ambito, **prima** di tutto il resto: si legge dalle fatture
  ancora intatte.
* **I fondi** si resettano. Un atto di fondo mai eseguito è una proposta, e si cancella: il giro successivo ne fa una
  nuova sul residuo di adesso. Un atto già eseguito, o bloccato per un'altra ragione, non si tocca: lo si segnala con un
  avviso.
* **Le attività fatturabili** tornano libere.
* **Le attività di commessa** tornano da emettere. Senza questo passo il ripristino sarebbe **inutile**: il giro successivo
  non le riprenderebbe mai più. Quelle **annullate** non si toccano: sono state annullate di proposito.

⭐ Le due popolazioni sono una sola per costruzione: l'insieme delle attività si calcola **una volta**, mentre il legame con
la riga è ancora vivo, e le due scritture stanno insieme in `vendite.fn_libera_attivita_fatturabili`. Con due filtri
separati basterebbe che divergessero per liberare un insieme di attività e rimetterne in coda un altro, in silenzio.

⚠️ Quella primitiva non apre la porta del reset, e non deve: il guard di riga rifiuta di toccare un'attività ancora
agganciata a una fattura, ed è ciò che impedisce di usare il ripristino per **scollegare una fattura viva**.

---

### ⚠️ Il marchio del giro: `p_lock_batch_id`

Passandolo si liberano **tutte** le attività di quel giro, non solo quelle finite su una riga:

* quelle agganciate al lotto che non sono mai diventate riga;
* quelle **emesse e non ancora agganciate**. Il giro marca le attività prima di prenderle, e fra i due passi c'è una
  finestra: un lotto che si ferma lì lascia attività col marchio e senza lucchetto, che nessun altro giro riprenderebbe.
  Un lucchetto **altrui** non si tocca.

È corretto nel reset di un lotto intero. ⛔ Chi toglie una fattura sola **non** lo passa: libererebbe anche le attività
delle altre fatture.

Un lotto fermo prima di generare le righe non ha fatture ma può avere attività da liberare: la funzione esce senza fare
niente solo se mancano **sia** le fatture **sia** il marchio.

---

### 🔴 Se aggiungi una tabella figlia di `vendite.fatture`

**O la gestisci nella pulizia, o la motivi nel test.** Non c'è una terza strada: un test legge dal catalogo **ogni** figlia
di `vendite.fatture` e pretende che sia classificata, con la motivazione scritta. Una tabella nuova lo fa diventare rosso,
col proprio nome dentro il messaggio.

Senza, una figlia nuova fallisce in **due modi opposti**, e nessuno dei due è «continua a funzionare»:

| La figlia nasce con… | Che cosa succede |
| --- | --- |
| la cancellazione in cascata | viene cancellata **in silenzio**, anche se doveva sopravvivere |
| nessuna azione | la cancellazione **esplode** con una violazione di chiave esterna grezza, davanti all'operatore |

⚠️ **Un rosso non si spegne aggiungendo la voce all'inventario.** Si decide a quale categoria appartiene la tabella. Il
rosso non è il problema: è la domanda.

---

### I quattro conteggi

Fatture cancellate, righe cancellate, attività fatturabili liberate, attività di commessa tornate da emettere. Gli ultimi
due sono separati di proposito: un numero unico direbbe «dieci cose fatte» senza distinguere due fatti che possono
divergere.

---

### Codici errore

I tre della tabella qui sopra, sollevati dal nucleo prima di scrivere.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: l'app non
  esegue la funzione, e dopo il verbo che la usa la GUC è vuota.
* `db/pgtap/vendite/test-cleanup-fattura-copertura-figlie-v1.sql` — ogni figlia di
  `vendite.fatture` è classificata.
* `db/pgtap/vendite/test-af-emessa-non-lockata-reset-e-riporto-v1.sql` — le attività col marchio
  del giro e senza lucchetto.

---

### Note di migrazione

* 2026-08-03 — il ripristino delle attività di commessa, nato dentro il ritorno in bozza, passa nella pulizia comune.
* 2026-08-26 — il ripristino viene prima delle cancellazioni: a valle non trovava più il legame con la riga, e le attività
  restavano emesse senza fattura, senza un errore.
* 2026-09-12 — si liberano anche le attività emesse e non ancora agganciate, e il lotto senza fatture
  (brief-db-rilancio-step-non-rivede-le-proprie-commesse §10.4).
* 2026-11-25 — riservata al proprietario; la GUC del reset si spegne prima di uscire. Prima
  restava accesa fino alla fine della transazione (brief-db-porte-aperte-dalla-sola-guc).
* 2026-12-23 — i motivi li dà una sola funzione di controllo, che legge i legami della fattura; si aggiunge
  `E_FATTURE_LEGAMI_FERMANO`.
* 2026-12-24 — lo svuotamento esce nel nucleo comune.
* 2026-12-25 — i tre verbi passano da `vendite.fn_cleanup_fatture_conservando`.

---

{% include-markdown "signature-core.md" %}
