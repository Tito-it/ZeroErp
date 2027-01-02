## 📘 Documentazione Concettuale – Funzione `vendite.fn_riporta_lotto_a_draft`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) · [vendite.fatturazione_lotti_fatture](/dbzero/vendite/tabelle/fatturazione_lotti_fatture) — il lotto e le sue fatture
> * [vendite.fatture](/dbzero/vendite/tabelle/fatture) — le fatture che si cancellano
> * [vendite.attivita_fatturabili](/dbzero/vendite/tabelle/attivita_fatturabili) · [vendite.commesse_attivita](/dbzero/vendite/tabelle/commesse_attivita) — ciò che torna da emettere
>
> Approfondimento funzioni:
>
> * [vendite.fn_guard_passaggio_lotto](/dbzero/vendite/funzioni/fn_guard_passaggio_lotto) — il permesso del passaggio verso la bozza
> * [script.fn_check_lotto_riportabile_a_draft](/dbzero/script/funzioni/fn_check_lotto_riportabile_a_draft) — che cosa ferma il gesto
> * [vendite.fn_cleanup_fatture_conservando](/dbzero/vendite/funzioni/fn_cleanup_fatture_conservando) — la pulizia, riservata
> * [vendite.fn_fatture_da_conservare](/dbzero/vendite/funzioni/fn_fatture_da_conservare) — le fatture che si svuotano e restano nel lotto
> * [vendite.fn_lotto_riapri_in_bozza](/dbzero/vendite/funzioni/fn_lotto_riapri_in_bozza) — il nucleo che riapre il lotto, dopo la pulizia
> * [vendite.fn_annulla_lotto_da_draft](/dbzero/vendite/funzioni/fn_annulla_lotto_da_draft) — la sorella, che chiude il lotto
> * [vendite.fn_elimina_fattura_da_lotto](/dbzero/vendite/funzioni/fn_elimina_fattura_da_lotto) — la stessa cosa, su una fattura sola
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il ritorno di un lotto già numerato
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le vie d'uscita da un lotto, e chi le può prendere

---

### 🎯 Scopo Principale

Riporta **in bozza** un lotto già lavorato e non ancora numerato, perché l'operatore possa correggere qualcosa a monte e **rifare
il giro**.

**È un rollback, non una riapertura.** Le fatture del lotto non vengono «riaperte»: vengono **cancellate**, e il rilancio
della pipeline le rigenera dai dati corretti. Il lotto invece **resta vivo** e riparte dal suo primo passo: è questa la
differenza con la sorella `vendite.fn_annulla_lotto_da_draft`, che **chiude** il lotto.

---

### Chi la chiama, con quale permesso e su quale lotto

È il verbo dell'endpoint «riporta in lavorazione». Gira come proprietario (`SECURITY DEFINER`), fuori dalla row security,
quindi perimetro e permesso li controlla lei, all'ingresso e in quest'ordine:

1. **il perimetro**, sul lotto **e** su tutte le sue fatture, con una lettura sola: devono essere di un'azienda di chi agisce. Il
   controllo è doppio perché il modello non lega la fattura all'azienda del lotto. Fuori dal perimetro il lotto «non c'è»
   (`E_LOTTO_NON_TROVATO`, la stessa risposta di un lotto inesistente), anche se fuori è una fattura sola;
2. **il permesso** del passaggio verso la bozza (`vendite.fn_guard_passaggio_lotto`), che dipende dallo stato del lotto:

| Il lotto è in | Che cosa chiede |
| --- | --- |
| `EMESSA` | l'azione della riga `EMESSA → DRAFT`, `numera_fatture_lotti`: chi può numerare può anche tornare indietro finché le fatture non hanno un numero |
| `DRAFT` | non c'è passaggio, e si fa la sola pulizia: conta il livello `TUTTO` sull'area `vendite`, lo stesso controllo dell'endpoint |

Il rifiuto è `E_PERMESSO_NEGATO`, e arriva **prima** della pulizia.

**Le porte.** Il verbo spegne all'ingresso tre GUC: quella del reset del lotto, quella delle righe contabili del fondo e quella del
recupero dei numeri. L'applicazione non deve poterne portare una accesa dentro un verbo del proprietario. La porta del
reset la riapre solo la pulizia, mentre lavora, e la richiude prima di uscire: lo stato che si scrive dopo lo giudica il guard
di transizione del lotto.

---

### Che cosa ferma il gesto

Le condizioni stanno in `script.fn_check_lotto_riportabile_a_draft`, la stessa regola che accende o spegne il pulsante: il
pulsante e il verbo non possono dire cose diverse.

* Il lotto dev'essere **pre-fiscale**, `DRAFT` o `EMESSA`, e così tutte le sue fatture. Vale per le due corsie, `MASSIVO` e
  `GIORNALIERO`.
* ⚠️ **Una sola fattura con un numero ferma tutto.** Il controllo guarda il **numero** e non lo stato: cancellare un
  documento numerato aprirebbe un buco nella numerazione fiscale, e un presidio che si fida di un'implicazione cade il giorno
  in cui l'implicazione cambia. I numeri li libera solo il recupero (`vendite.fn_recupera_numeri_fatture`).
* Ferma anche una fattura con un legame che la pulizia non toglie, come una riga già rettificata o il plafond già consumato.

---

### Si torna indietro per qualsiasi motivo

Che il lotto contenga fatture **in errore** o fatture **semplicemente da correggere** non fa differenza: chi opera sa perché
lo riporta indietro, e il database deve solo permetterlo. Quindi **nessun controllo sul motivo**.

Ciò che resta vietato non è riaprire un lotto, ma **numerare un documento incoerente**: quel presidio vive altrove, nella
funzione che assegna il numero.

---

### ⭐ Perché le fatture si cancellano invece di riaprirsi

* La generazione delle righe è **solo inserimento**: lasciare in piedi le righe vecchie le farebbe **duplicare** al rilancio.
* Il difetto tipico sta **nella chiave** della fattura. Il termine di pagamento, per esempio, concorre a decidere *quante
  fatture nascono*: corretto il termine, il rilancio calcola una chiave diversa e produce una fattura **diversa**. La testata
  vecchia resterebbe lì, vuota e senza padrone.

Le segnalazioni critiche se ne vanno insieme alle fatture, quindi il lotto riaperto riparte senza doverle disattivare una
per una.

---

### ⭐ La fattura recuperata e già stampata si svuota e resta

Dopo un recupero dei numeri la fattura tiene i PDF già stampati, segnati come superati, e finché ci sono non si cancella.
Qui il lotto resta vivo, quindi la fattura non esce: si **svuota** e resta nel suo lotto, com'era dopo il recupero. La
rigenerazione la ritrova e la riempie; se non la ritrova, esce dal lotto quando il lotto lascia la bozza.

Vale solo se il PDF superato è l'unica cosa che la ferma. Il numero delle fatture svuotate è nel giornale
(`fatture_svuotate` nell'evento `LOTTO_RIAPERTO`); `deleted_fatture` conta le sole cancellate.

---

### Il verbo decide, la pulizia e la riapertura le fanno altri

⚠️ Qui non c'è nessuna riga di pulizia. Il ripristino (fatture, righe, riepiloghi IVA, note, segnalazioni, legame col lotto,
saldo d'arrotondamento, fondi, attività fatturabili **e** attività di commessa) è tutto di
`vendite.fn_cleanup_fatture_conservando`. Questa funzione decide **che cosa** si riporta indietro; il **come si ripulisce** non le
appartiene. Chi domani aggiunge un livello tocca un punto solo, e tutte le uscite dal lotto lo ereditano.

La parte finale è del nucleo `vendite.fn_lotto_riapri_in_bozza`, in comune col recupero dei numeri:

* lo stato fiscale torna a quello iniziale e lo stato operativo ad `APERTO`, con la data in `riaperto_il`;
* le corse dei task si chiudono ad `ANNULLATO`, perché il rilancio non le trovi completate e non salti i passi in silenzio;
* l'atto entra nel giornale con l'evento `LOTTO_RIAPERTO`.

⚠️ `stato_lotto` non si tocca: racconta com'è andata la corsa, e da completato come da errore può solo tornare in
esecuzione, che è ciò che farà il giro successivo.

Le ragioni di questi passi, e perché l'atto sta nel giornale e non fra le segnalazioni, sono nella pagina del nucleo.

---

### Una chiamata alla volta per lotto

Passati tutti i controlli, il verbo prende un lucchetto sul lotto prima di pulire. Sta dopo i controlli di proposito: una
chiamata non valida non deve mettere in fila le altre.

---

### I sei contatori

Restano separati: un numero unico direbbe «dieci cose fatte» senza distinguere le fatture cancellate dalle attività
rimesse in coda, che per chi guarda il cruscotto sono fatti diversi. `updated_attivita` conta le attività fatturabili liberate,
`riemesse_attivita` le attività di commessa tornate da emettere, `annullati_task_run` le corse chiuse.

⭐ Cinque di questi finiscono anche nell'evento del giornale, insieme allo stato da cui il lotto è tornato. «Riaperto» si
deduce già dalle corse annullate; «riaperto, e ha cancellato tante fatture e tante righe» no, e chi indaga dopo mesi non ha
altro modo di saperlo.

---

### Codici errore

* `E_PARAMETRO_INVALIDO` — lotto mancante o non positivo.
* `E_LOTTO_NON_TROVATO` — il lotto non esiste, oppure il lotto o una sua fattura sono fuori dal perimetro di chi agisce.
* `E_PERMESSO_NEGATO` — da `EMESSA` manca `numera_fatture_lotti`; da `DRAFT` manca il livello `TUTTO` sull'area `vendite`.
* `E_LOTTO_NON_RIPORTABILE_A_DRAFT`, `E_LOTTO_FATTURE_NUMERATE` e gli altri motivi di
  `script.fn_check_lotto_riportabile_a_draft`: esce il primo, con l'elenco completo e il lotto nel contesto.

---

### Test

* `db/pgtap/vendite/test-porta-reset-lotto-e-fondo-v1.sql` — gira come l'applicazione: il verbo è `SECURITY DEFINER`; il
  lotto già in bozza con l'area a `LETTURA` rifiuta; da `EMESSA` con l'area a `TUTTO` rifiuta senza `numera_fatture_lotti` e
  passa con l'azione.
* `db/pgtap/vendite/test-riporta-lotto-a-draft-v1.sql` — che cosa fa il ritorno in bozza.
* `db/pgtap/vendite/test-annulla-lotto-dopo-recupero-v1.sql` — il lotto passato da un recupero dei numeri.

---

### Note di migrazione

* 2026-08-03 — nasce: la matrice ammetteva il ritorno in bozza, ma nessuna funzione lo eseguiva.
* 2026-08-31 — l'atto entra nel giornale (`LOTTO_RIAPERTO`); prima si leggeva solo di rimbalzo, dalle corse annullate.
* 2026-11-25 — `SECURITY DEFINER`: il perimetro su lotto e fatture all'ingresso, il permesso del passaggio prima della
  pulizia e, sul lotto già in bozza, il livello sull'area; le porte spente all'ingresso.
* 2026-12-24 — la riapertura passa al nucleo comune `vendite.fn_lotto_riapri_in_bozza`.
* 2026-12-25 — la fattura recuperata con soli PDF superati si svuota e resta nel lotto, invece di fermare il ritorno
  (deciso da Tid).

---

{% include-markdown "signature-core.md" %}
