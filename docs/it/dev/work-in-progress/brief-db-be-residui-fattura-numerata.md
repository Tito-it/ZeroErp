# Brief DB + BE/FE — I residui della fattura numerata (recupero e correzione)

## ⏭️ Chi riparte — aggiornato al 2026-12-26, aperto, non iniziato

**Riparte: la sessione DB**, con la riga 1. Niente è bloccante: recupero e correzione sono costruiti e collaudati.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB, poi BE/FE | il conto delle fatture uscite vuote in `vendite.fn_escludi_documento_da_giro` | §1 | — |
| 2 | Tid, poi DB e BE/FE | le testate sganciate dal lotto: chi le vede e chi le chiude | §2 | la decisione |
| 3 | FE | il messaggio di «togli la fattura» senza spec; il bollino multi-emittente dei recuperi | §3 | — |
| 4 | BE | il ricalcolo dopo il plafond (K-19), non provato sul database vero | §4 | — |
| 5 | sessione DB | la gara fra due sessioni vere, mai eseguita | §5 | — |
| 6 | Tid | le risposte fiscali da far confermare al commercialista | §6 | il commercialista |
| 7 | Tid | la guida dello SDI e quella dei legami della fattura | §7 | senza fretta |

**Decisioni aperte di Tid:** le righe 2, 6 e 7.

> **Origine:** la chiusura di
> [brief-db-be-correzione-fattura-numerata](../work-done/2026/brief-db-be-correzione-fattura-numerata.md), che portava anche
> i residui di [brief-db-fattura-numerata-non-inviata](../work-done/2026/brief-db-fattura-numerata-non-inviata.md) (qui
> «brief del recupero»).
> **Brief vicini verificati** (2026-12-26): nessuno in `work-in-progress/` tratta il recupero dei numeri, la correzione o le
> fatture uscite dal lotto. Ciò che è dello sviluppo SDI non sta qui: è nel §7.19 del brief della correzione.
> **Guide verificate:** da fare al primo giro, con `scripts/guide_coinvolte.py`, sugli oggetti di quel giro.

## 1. La fattura tolta dal lotto che esce vuota

`vendite.fn_escludi_documento_da_giro` rende `fatture_cancellate` e niente sulle fatture uscite vuote. Se la fattura tolta era
recuperata e stampata, non si cancella: esce dal lotto vuota, e il consuntivo dice «0 bozze cancellate». Serve un conto in più
nella risposta, poi la frase nel frontend (brief del recupero, §13.11).

## 2. Le testate sganciate si accumulano

Una bozza uscita dal lotto resta in archivio senza che nessuno la veda come tale o la chiuda (brief del recupero, §13.8). Da
decidere chi la vede e chi la chiude. La lista delle fatture non ha un segno per lei: vorrebbe un campo in
`vendite.vw_fatture_lista`.

## 3. Due rifiniture del frontend

* Il messaggio di «togli la fattura» nel drawer del lotto non ha uno spec. Il gesto è provato a video.
* Il bollino multi-emittente della lista dei recuperi è spento: si poteva accendere dopo averla vista su dati veri.

## 4. K-19, il ricalcolo dopo il plafond

Non provato sul database vero nel giro del lotto: un kit, un lotto con fondi e arrotondamenti, una rata impegnata, un giro di
pipeline intero. ⚠️ Il kit è provato nella correzione (`test_correzione_fattura_db.py`), che passa da un'altra strada.

## 5. La gara fra due sessioni

I lucchetti sono asseriti sulla forma: nessuna prova apre due sessioni vere. Tre casi:

* un tentativo SDI «in invio» contro un recupero in corso;
* l'apertura di una correzione contro la numerazione di una successiva dello stesso cliente;
* il salvataggio di una stampa contro l'apertura di una correzione o un recupero.

## 6. Le risposte del commercialista

Non fermano il lavoro (D-4, brief del recupero, §3):

* le quattro risposte di prassi sul recupero;
* il plafond di una fattura scartata dallo SDI, che la correzione cancella e riconsuma (S-7);
* la scartata corretta con lo stesso numero e la stessa data anche se il cliente ha già una successiva.

## 7. Due guide

La guida dello SDI (T-4) e quella dei legami della fattura, con la lineage: brief del recupero, §5.1.
