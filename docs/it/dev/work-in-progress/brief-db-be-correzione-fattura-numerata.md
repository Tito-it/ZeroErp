# Brief DB + BE — Correggere la fattura numerata tenendo numero e data (la «strada A»)

## ⏭️ Chi riparte — aggiornato al 2026-12-25, all'apertura

**Riparte: Tid**, col via all'analisi. Aperto, **non iniziato**: raccoglie ciò che è rimasto alla chiusura di
[brief-db-fattura-numerata-non-inviata](../work-done/2026/brief-db-fattura-numerata-non-inviata.md) (qui «il brief
del recupero»).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | il via alla strada A | §1 | — |
| 2 | sessione DB | l'analisi e il censimento, poi il verbo | §2, §3 | 1 |
| 3 | team BE/FE | la rigenerazione delle righe sul posto, e la schermata | §3 | 2 |
| 4 | sessione DB | dopo il giro delle 03:03, controllare che non siano nati utenti `pgtap_…` | §5 | la notte |
| 5 | sessione DB, poi BE/FE | il conto delle fatture uscite vuote in `vendite.fn_escludi_documento_da_giro` | §5 | — |
| 6 | Tid | il gesto «Recupera numeri» anche dalle righe dei lotti? | §4 | — |
| 7 | Tid | le risposte fiscali da far confermare al commercialista | §4 | — |

**Decisioni aperte di Tid:** le righe 1, 6 e 7; senza fretta le due guide del §4.
**Da committare:** niente di codice.

> **Chi scrive:** sessione BE/FE (`dev/backend-tid`), 2026-12-25, alla chiusura del brief del recupero.
> **Brief vicini verificati:** quello del recupero, archiviato, da cui nasce;
> [brief-db-progressivo-numerico-sui-documenti](brief-db-progressivo-numerico-sui-documenti.md) lavora sul
> progressivo dei documenti e dichiara la fattura fuori dal suo perimetro.
> **Guide verificate:** da fare all'avvio dell'analisi. `scripts/guide_coinvolte.py` sulle tabelle della fattura rende
> per prima [fatturazione](../../guide/fatturazione.md), poi
> [righe-del-documento](../../guide/righe-del-documento.md) e tre guide che citano solo `vendite.fatture`.

## 1. Il problema

Una fattura numerata e non inviata oggi si ripara col **recupero dei numeri**, che libera la coda del contatore. In due
casi non basta, perché il numero va tenuto:

* la fattura sbagliata sta **sotto** una già inviata;
* la fattura è stata **scartata dallo SDI**: si rimanda corretta con lo stesso numero e la stessa data.

## 2. Che cosa è già deciso

* **D-1 (Tid, 2026-12-22): si corregge rigenerando dalle sorgenti.** La fattura è una proiezione delle attività
  fatturabili: si corregge la sorgente, e il sistema rigenera righe, riepiloghi IVA e scadenze **tenendo la testata**,
  con numero, data e registro.
* **S-7 (Tid, 2026-12-23), tre regole:**
  * la correzione che cambia la **testata** (cliente, registro, la fattura che diventa nota di credito) si rifiuta: lì
    servono nota di credito e fattura nuova;
  * il **plafond** della fattura si cancella e si riconsuma. Per la scartata la ragione va confermata dal commercialista;
  * la **rigenerazione delle righe** è del backend.

Il testo intero è nel brief del recupero, §3 e §6.2.

## 3. Che cosa va fissato nell'analisi

* **Lo stato** in cui avviene la rigenerazione: restando in DEFINITIVA o tornando a EMESSA.
* **La rigenerazione sul posto**: oggi passa dal reset del lotto, che cancella e ricrea le fatture, e una numerata non si
  cancella (`E_FATTURA_NUMERATA_NON_CANCELLABILE`). Va attraversato anche il congelamento dei satelliti
  (`trgfn_fattura_satellite_guard_congelamento`).
* **Le righe col movimento di plafond**: la FK non ha `ON DELETE`, e D-10 ammette la cancellazione solo per le fatture
  liberate.
* **Lo scarto SDI**: la correzione apre un tentativo nuovo in `vendite.fatture_sdi`. Le regole per chi invia sono K-18,
  nel brief del recupero, §13.2 D.
* **I campi che non vengono dalle sorgenti**, da censire: sono l'unica eccezione possibile alla rigenerazione.

## 4. Decisioni aperte di Tid

* **Il gesto dalle righe dei lotti?** Oggi «Recupera numeri» parte dal contatore, nel drawer del registro, e da Tool
  fatturazione, tab «Recuperi di numeri». Un ingresso dal lotto DEFINITIVA sarebbe una schermata in più.
* **Le risposte fiscali** (D-4, brief del recupero, §3): le quattro di prassi aspettano la conferma del commercialista,
  senza fermare il lavoro.
* **La guida dello SDI** (T-4) e **la guida dei legami della fattura**: senza fretta (brief del recupero, §5.1).

## 5. Residui del recupero dei numeri

* **Gli utenti `pgtap_…`** [DB]: dopo la pulizia del 2026-12-25 sono zero. Se ne nascono dopo il giro delle 03:03, li
  crea anche qualcos'altro oltre alla causa già tolta (brief del recupero, §13.7 B).
* **`vendite.fn_escludi_documento_da_giro`** [DB, poi BE/FE]: se la fattura tolta era recuperata e stampata, il
  consuntivo dice «0 bozze cancellate» senza dire che è uscita vuota (§13.11). Non bloccante.
* **Le testate sganciate si accumulano** [da decidere]: chi le vede e chi le chiude (§13.8). La lista delle fatture non
  ha un segno per la bozza uscita dal lotto: vorrebbe un campo in `vendite.vw_fatture_lista`.
* **Il messaggio di «togli la fattura»** nel drawer del lotto non ha uno spec [FE]. Il gesto è provato a video.
* **Non risultano provati a video** [Tid]: la lista dei recuperi, la scheda «Legami», l'avviso sulla bozza uscita dal
  lotto, il segno «Superata», il motivo che resta nella mail. Il bollino multi-emittente della lista dei recuperi si
  accende quando la si è vista su dati veri.
* **K-19, il ricalcolo dopo il plafond, non provato sul DB vero** [BE]: un kit, un lotto con fondi e arrotondamenti, una
  rata impegnata, un giro di pipeline intero.
* **La gara fra due sessioni** [DB]: un tentativo SDI «in invio» contro un recupero in corso è presidiata sulla forma e
  non eseguita. Gli altri presidi dichiarati e non provati sono nel §5.1 del brief del recupero.
