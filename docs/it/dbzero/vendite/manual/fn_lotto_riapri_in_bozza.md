## 📘 Documentazione Concettuale – Funzione `vendite.fn_lotto_riapri_in_bozza`

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche**
>
> Approfondimento tabelle:
>
> * [vendite.fatturazione_lotti](/dbzero/vendite/tabelle/fatturazione_lotti) — il lotto che si riapre, e `riaperto_il`
> * [vendite.fatturazione_lotti_task_runs](/dbzero/vendite/tabelle/fatturazione_lotti_task_runs) — le corse che si chiudono ad `ANNULLATO`
> * [vendite.event_log](/dbzero/vendite/tabelle/event_log) — il giornale in cui entra l'atto
>
> Approfondimento funzioni:
>
> * [vendite.fn_riporta_lotto_a_draft](/dbzero/vendite/funzioni/fn_riporta_lotto_a_draft) — «riporta in lavorazione», che la chiama
> * [vendite.fn_recupera_numeri_fatture](/dbzero/vendite/funzioni/fn_recupera_numeri_fatture) — il recupero dei numeri, che la chiama
> * [vendite.fn_resolve_lotto_task_execution_mode](/dbzero/vendite/funzioni/fn_resolve_lotto_task_execution_mode) — perché le corse vanno chiuse
> * [vendite.fn_log_event](/dbzero/vendite/funzioni/fn_log_event) — la scrittura nel giornale
>
> Guide:
>
> * [Fatturazione](/guide/fatturazione) — le vie d'uscita da un lotto

---

### 🎯 Scopo Principale

Riapre un lotto in bozza: è l'ultimo pezzo di ogni ritorno indietro, uguale per tutti.

1. Porta ad `ANNULLATO` le corse dei task del lotto.
2. Scrive lo stato iniziale del lotto. La matrice dei passaggi la giudica il guard del lotto; su un lotto già in bozza non c'è
   passaggio.
3. Mette lo stato operativo ad `APERTO` e valorizza `riaperto_il`.
4. Scrive l'atto nel giornale del lotto, con l'evento che chi chiama indica: `LOTTO_RIAPERTO` per «riporta in lavorazione»,
   `LOTTO_NUMERI_RECUPERATI` per il recupero dei numeri.

Che cosa succede alle fatture del lotto non è affar suo: le ha già sistemate chi chiama.

---

### Chi la chiama

È **riservata al proprietario**: l'applicazione non la può eseguire. Non chiede permessi e non controlla il perimetro: lo fa
il verbo che la chiama, una volta, prima di cominciare, tenendo il lotto bloccato.

---

### ⭐ Perché le corse si chiudono, tutte

Il runner decide se rifare un task guardando la sua **ultima** corsa: completata vuol dire «salta». Senza questo passo il lotto
riaperto rilancerebbe **a vuoto**: i task saltati tutti, in silenzio, nessun errore, nessuna corsa nuova, e il giro che *sembra*
riuscito.

* Si chiudono le corse di **tutti** gli step, non solo della bozza: il lotto risalirà l'intera catena, e ciò che quelle corse
  avevano prodotto non c'è più.
* ⚠️ Non si cancellano: si chiudono con un **esito**, e il giro nuovo apre il tentativo successivo. La storia resta leggibile
  per intero.
* ⚠️ Spegnerle con `attivo` non basterebbe: chi decide se rifare un task non guarda quel flag.

---

### A che cosa serve `riaperto_il`

A distinguere **«riaperto»** da **«rotto»**. Chi rilancia deve sapere se rifare il primo passo o andare avanti. Senza questa data
l'unico segnale sarebbe «il lotto è andato in errore», che su un lotto riaperto di proposito è falso e lo farebbe comparire in
rosso nei cruscotti.

È una **data** e non un interruttore: si spiega da sola e si ordina. ⚠️ Va riportata a vuoto quando il rifacimento ha prodotto di
nuovo delle fatture, altrimenti il lotto rifarebbe lo stesso passo per sempre. Lo fa il runner della pipeline, non questa
funzione.

⚠️ Lo stato della corsa (`stato_lotto`) qui non si tocca: da completato come da errore può solo tornare in esecuzione, che è
quello che farà il giro successivo.

---

### ⭐ Perché l'atto sta nel giornale e non fra le segnalazioni

Il giornale del lotto ([script.vw_giornale_entita](/dbzero/script/views/vw_giornale_entita)) unisce più registri, e due
potevano ospitare questa riga:

| | `vendite.fatturazione_lotti_log` | `vendite.event_log` |
| --- | --- | --- |
| Si può spegnere una riga? | sì, ha `disabilitato` | no |
| Si può modificarla? | sì | no, solo aggiunta |
| Come la si cerca? | dal testo del messaggio | dal codice, che è a catalogo |
| Alimenta le segnalazioni? | **sì** | no |

Un atto che cancella documenti non deve poter essere silenziato, riscritto, o ritrovato solo indovinando la frase. Ma decide la
quarta riga: le segnalazioni del lotto si compongono anche da `fatturazione_lotti_log`, e su di esse si decide se il lotto può
avanzare. Scritta lì, la riapertura diventerebbe **un atto registrato che blocca**.

**La gravità è `WARN`.** Una corsa annullata nel giornale vale già `WARN`, e la riapertura ne produce molte: se la causa restasse
`INFO`, chi filtra per gravità vedrebbe le corse annullate e non il motivo per cui lo sono.

La riga non porta l'identificativo di un giro: è un atto dell'operatore, non il passo di una corsa.

---

### ⭐ La scrittura nel giornale non mette a rischio la riapertura

Il giornale rifiuta una riga solo quando non sa dire di chi è. Qui lo sa sempre: il lotto è un tipo che il giornale conosce, la
sua azienda è obbligatoria, e che il lotto esista l'ha già verificato chi chiama. È una proprietà dello schema, non dei dati.

---

### Codici errore

* `E_VENDITE_CHIAMATA_NON_VALIDA` — mancano il lotto, il motivo dell'annullo delle corse o il codice dell'evento.
* `E_LOTTO_NON_TROVATO` — il lotto non c'è.
* `E_CONFIG_MANCANTE` — il vocabolario non ha uno stato iniziale.

---

### Test

* `db/pgtap/vendite/test-recupera-numeri-fatture-v1.sql` — la funzione è riservata al proprietario; il lotto riaperto dal
  recupero.
* `db/pgtap/vendite/test-riporta-lotto-a-draft-v1.sql` — le corse annullate, lo stato, la data e l'evento, attraverso il verbo.

---

### Note di migrazione

* 2026-12-24 — nasce dalla parte finale di `vendite.fn_riporta_lotto_a_draft`, per servire anche il recupero dei numeri.

---

{% include-markdown "signature-core.md" %}
