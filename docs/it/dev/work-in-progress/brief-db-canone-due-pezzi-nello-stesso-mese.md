# Brief DB — Il canone: due pezzi nello stesso mese hanno la stessa chiave

## ⏭️ Chi riparte — aggiornato al 2026-12-18

**Riparte: sessione DB**, con la riproduzione in un pgTAP (§3). Il brief è **aperto, non iniziato**: il difetto è
letto dal corpo delle funzioni, non provato.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB | Il pgTAP che costruisce i casi del §2 e dice che cosa succede davvero: sovrascrittura, errore, o niente | §3 | — |
| 2 | Tid | D-1, la forma della chiave, se il pgTAP conferma | §4 | 1 |
| 3 | sessione DB | La correzione, i pgTAP verdi, la doc | §4 | 2 |
| 4 | team BE/FE | Le ricadute, se la correzione ne ha (oggi nessuna nota) | — | 3 |

**Decisioni aperte di Tid**: D-1 (§4), dopo la riproduzione.
**Da committare**: questo brief.

**Da dove viene**: `work-done/2026/brief-db-listino-versione-chiusa-dalle-date.md` §17.8 («Un limite di prima, non
corretto»), archiviato il 2026-12-18. Tid ha deciso lo stesso giorno che il residuo va in un brief suo.

**Brief vicini verificati** (2026-12-18): nessun brief in `work-in-progress/` lavora su `vendite.fn_contratto_canone_pezzi`,
`script.fn_segment_key` o la chiave delle attività di commessa. L'unico che li nominava è quello da cui viene.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del §1, 2026-12-18):
* `gestione-contratti` §4-bis.4 e §6.1: **coerente come modello**. Dice che la fine si sposta finché il contratto è attivo e
  che «alla fine il periodo vale sempre quanto varrebbe con un taglio solo, alla data di fine di oggi». Se il pgTAP
  conferma, è il codice a non fare ciò che la guida descrive: è un difetto, non un cambio di modello;
* `gestione-commesse`, `fatturazione`, `righe-del-documento`: descrivono l'upsert idempotente sulla chiave, **coerenti**;
* `gestione-listini`, `uso-di-obsoleto`, `pgtap-come-si-scrive-un-test`: nominano gli oggetti per altro, non toccate.

## 1. Gli oggetti (letti dalla doc auto-generata, 2026-12-18)

* `script.fn_segment_key(sorgente, uid, riga, mese)`: la chiave è `<sorgente>:<uid>[:R:<riga>][:M:<AAAA-MM>]`. Del
  giorno d'inizio tiene **solo il mese**.
* `vendite.fn_contratto_canone_pezzi`: il cammino dei periodi. Salta i giorni già coperti dai pezzi addebitati
  (`datemultirange` sulle date di competenza, non sulla chiave) e dà a ogni pezzo la chiave
  `fn_segment_key('CONTRATTO', uid, riga, periodo_dal)`.
* `vendite.commesse_attivita`: `UNIQUE (commessa_id, segment_key)`.
* `vendite.fn_upsert_commessa_attivita`: `ON CONFLICT (commessa_id, segment_key) DO UPDATE`; se la riga che c'è non è
  più `NON_EMESSA` solleva `E_COMMESSA_ATTIVITA_GIA_EMESSA`.

## 2. Il caso

Un contratto con un canone mensile finisce il 15 marzo. Il pezzo 01/03 – 15/03 è addebitato con la chiave `…:M:2026-03`.
Poi la fine si sposta al 31 marzo (§6.1 della guida lo ammette). Al giro dopo:

* la copertura dice che 01/03 – 15/03 è già addebitato, e il cammino riparte dal 16/03;
* il pezzo 16/03 – 31/03 riceve la **stessa chiave** `…:M:2026-03`;
* l'upsert lo scrive **sopra** il pezzo di prima, se quello non è ancora emesso: il mezzo mese di prima sparisce dalla
  commessa e resta solo il secondo. Se è già emesso, il giro si ferma con `E_COMMESSA_ATTIVITA_GIA_EMESSA`.

Letto dai corpi, **non provato**. Il §17.8 del brief d'origine diceva «il resto del mese non esce»; la lettura dell'upsert
dice che va peggio: o si perde il primo pezzo, o il giro si ferma.

Dove può succedere ancora (da verificare nel pgTAP, non dato per certo): ogni volta che un pezzo comincia **dopo il
giorno 1** in un mese che ha già un pezzo addebitato della stessa fonte. Il canone normale (`FINE_PERIODO`) con la fine
spostata in avanti è il caso più diretto; quello anticipato con la fine già nota all'addebito è lo stesso. Il canone
anticipato **tagliato dopo** dallo storno non c'entra: lì il pezzo era intero, lo storno ha la sua chiave `#STO` e il
riaddebito la rovescia.

## 3. Il primo passo: la riproduzione

Un pgTAP che **costruisce** i casi (regola zero: un caso che i dati di oggi non contengono non si prova confrontando
la popolazione):

1. canone `FINE_PERIODO`, fine al 15, giro, fine al 31, giro: quante righe ha la commessa per marzo, e con quali date;
2. lo stesso con il primo pezzo già emesso: che cosa solleva il giro;
3. canone `INIZIO_PERIODO` con la fine al 15 già nota al primo giro, poi la fine al 31;
4. il canone anticipato a pezzo intero, stornato e riaddebitato: deve restare com'è oggi (presidio).

Il pgTAP dice se il difetto c'è. Se non c'è, il brief si chiude con l'esito, e il §17.8 del brief d'origine si marca
smentito.

## 4. D-1, la forma della chiave (dopo il pgTAP)

Da decidere solo se il pgTAP conferma. Le strade che si vedono oggi, da rileggere allora:

* (a) la chiave del pezzo porta il **giorno** d'inizio, non il mese. `fn_segment_key` è il costruttore unico di tutte le
  sorgenti (ordine, DDT, preventivo, contratto, consumi): va visto chi passa il mese e se il cambio vale per tutti o solo
  per i canoni. La copertura si legge dalle date, non dalla chiave: i pezzi già addebitati con la chiave vecchia
  non dovrebbero riuscire, ma va provato;
* (b) la chiave resta a mese, e un pezzo che comincia dopo il giorno 1 di un mese già coperto prende un suffisso suo,
  come `#STO` o `#CMP`.

Una parte di questa scelta tocca la grammatica unica delle chiavi (`work-done/2026/brief-db-grammatica-unica-documenti.md`
§13.3): la proposta dice se completa quella decisione o la cambia.
