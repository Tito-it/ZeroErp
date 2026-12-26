# Brief DB + BE/FE — I residui della fattura numerata (recupero e correzione)

## ⏭️ Chi riparte — aggiornato al 2026-12-26, righe 1 e 4 chiuse

**Riparte: il DB**, con la riga 4b: le righe sempre a 2 decimali (D-RF-1) e il riporto che compensa davvero (D-RF-2). Il BE/FE può fare
intanto la riga 3. Il lavoro delle righe 1b e 4 è **da committare**.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| ~~1a~~ | ✅ Tid | apply di `20261226-78`, pgTAP verdi, doc rigenerata (2026-12-26) | §1.1 | — |
| ~~1b~~ | ✅ BE/FE | `fatture_conservate` nell'esito di «escludi dal giro», e la frase (2026-12-26, non provato a video) | §1.2 | il commit |
| 2 | Tid, poi DB e BE/FE | le testate sganciate dal lotto: chi le vede e chi le chiude | §2 | la decisione |
| 3 | FE | il messaggio di «togli la fattura» senza spec; il bollino multi-emittente dei recuperi | §3 | — |
| ~~4~~ | ✅ BE | il ricalcolo dopo il plafond (K-19), provato sul database vero: nessun difetto (2026-12-26) | §4.1 | il commit |
| 4b | DB, poi BE | le righe di fattura sempre a 2 decimali: la configurazione non le tocca più (D-RF-1). Il riporto dell'arrotondamento sul totale a pagare (D-RF-2) | §4.3, §4.4 | — |
| 4c | Tid, poi DB | la spezzatura del plafond coi prezzi unitari alti | §4.2 a | la decisione |
| ~~5~~ | ✅ sessione DB | la gara fra due sessioni vere: eseguita il 2026-12-26, nessun difetto | §5 | — |
| 6 | Tid | le risposte fiscali da far confermare al commercialista | §6 | il commercialista |
| 7 | Tid | la guida dello SDI e quella dei legami della fattura | §7 | senza fretta |

**Decisioni aperte di Tid:** le righe 2, 4c, 6 e 7.

> **Origine:** la chiusura di
> [brief-db-be-correzione-fattura-numerata](../work-done/2026/brief-db-be-correzione-fattura-numerata.md), che portava anche
> i residui di [brief-db-fattura-numerata-non-inviata](../work-done/2026/brief-db-fattura-numerata-non-inviata.md) (qui
> «brief del recupero»).
> **Brief vicini verificati** (2026-12-26): nessuno in `work-in-progress/` tratta il recupero dei numeri, la correzione o le
> fatture uscite dal lotto. Ciò che è dello sviluppo SDI non sta qui: è nel §7.19 del brief della correzione.
> **Guide verificate** (2026-12-26, riga 1): [fatturazione](../../guide/fatturazione.md) era indietro, non diceva che cosa fa
> «escludi dal giro» su una fattura recuperata e già stampata: aggiornata.
> [cruscotti-fatturazione](../../guide/cruscotti-fatturazione.md) §7.6 coerente. Nessuna contraddetta.

## 1. La fattura tolta dal lotto che esce vuota

`vendite.fn_escludi_documento_da_giro` rende `fatture_cancellate` e niente sulle fatture uscite vuote. Se la fattura tolta era
recuperata e stampata, non si cancella: esce dal lotto vuota, e il consuntivo dice «0 bozze cancellate». Serve un conto in più
nella risposta, poi la frase nel frontend (brief del recupero, §13.11).

### 1.1 Il lato DB (✅ 2026-12-26, applicato)

* [x] `20_code/vendite/20261226-78`: il `jsonb` porta in più **`fatture_conservate`**, le fatture uscite dal lotto vuote e
  non cancellate. Il nome è quello che il backend usa già per gli altri tre reset. Il conto viene dalla stessa domanda,
  `vendite.fn_fatture_da_conservare`, fatta su ogni fattura prima di toglierla. Le altre chiavi non cambiano.
* [x] pgTAP: `vendite/test-annulla-lotto-dopo-recupero-v1` passa da 21 a 24 test. Il caso nuovo è un documento su due bozze,
  una stampata e una no, che condivide la prima con un altro documento. Prova anche il **trascinamento** positivo, che
  `vendite/test-uscita-documento-dal-giro-v1` dichiarava come debito.
* [x] La pagina `manual/` della funzione e la guida della fatturazione.
* [x] Apply, pgTAP verdi e doc rigenerata (Tid, 2026-12-26). I test: i due qui sopra e
  `vendite/test-porta-reset-lotto-e-fondo-v1`.

**Provato** con `scripts/prova_changeset.py`, sullo scratch, in transazione annullata e da proprietario: 24 su 24 (senza il
changeSet il 21 è rosso); verdi anche `test-uscita-documento-dal-giro`, `test-catalogo-messaggi-errore-completo`,
`test-punti-canale-campo`, `test-rubinetto-primo-motivo` e `test-comment-al-presente`. In `test-porta-reset-lotto-e-fondo`
restano i tre rossi da proprietario già noti, uguali senza il changeSet.

### 1.2 Il lato BE/FE (✅ 2026-12-26)

* [x] Il repository, il tipo, il test del consuntivo e la pagina dell'API portano `fatture_conservate`.
* [x] Il testo dell'esito si compone in `useLottoAzioni.testoEsclusione`, accanto agli altri tre reset, e riusa la loro frase
  `reset_esito_conservate`. Lo spec ne prova i quattro casi.
* [x] Anche l'esito **parziale** dice bozze cancellate, fatture uscite vuote e documenti riaperti, poi quanti documenti sono
  rimasti e il motivo del primo. La chiave `gruppo_escludi_parziale` è sostituita da `gruppo_escludi_non_usciti`.

**Provato**: il modulo Django (11 test) e lo spec del composable (13). **Non provato**: il giro a video, e il backend sul
database vero (il conto lo prova il pgTAP di §1.1).

La richiesta di partenza:

* `backend/apps/vendite/db/pipeline_repository.py`, `escludi_documento_da_giro`: ricompone il dizionario chiave per chiave,
  quindi oggi `fatture_conservate` si perde lì. Va aggiunta.
* `backend/apps/vendite/types.py`, `EsclusioneDocumentoDaGiroResult`: il campo, e il commento di `fatture_cancellate` che dice
  «il consuntivo non la conta».
* `backend/apps/vendite/tests/services/test_escludi_documento_da_giro.py`: la chiave nel consuntivo atteso.
* `frontend/src/vendite/components/LottoDrawer.vue`, il messaggio `vendite.lotti.gruppo_escludi_esito`: dire quante fatture
  sono uscite vuote, quando ce ne sono, in `it.json` e `en.json`. Si sommano come le bozze cancellate: una fattura esce una
  volta sola. ⚠️ Il messaggio dell'esito **parziale** (`gruppo_escludi_parziale`) non parla nemmeno delle bozze cancellate.
* `docs/it/backend/vendite/manual/api_reset_lotto_fattura_draft.md`: l'avviso «il consuntivo della funzione DB non la
  dichiara» non è più vero.

## 2. Le testate sganciate si accumulano

Una bozza uscita dal lotto resta in archivio senza che nessuno la veda come tale o la chiuda (brief del recupero, §13.8). Da
decidere chi la vede e chi la chiude. La lista delle fatture non ha un segno per lei: vorrebbe un campo in
`vendite.vw_fatture_lista`.

## 3. Due rifiniture del frontend

* Il messaggio di «togli la fattura» nel drawer del lotto non ha uno spec. Il gesto è provato a video.
* Il bollino multi-emittente della lista dei recuperi è spento: si poteva accendere dopo averla vista su dati veri.

## 4. K-19, il ricalcolo dopo il plafond

### 4.1 Provato sul database vero (✅ 2026-12-26)

I quattro casi che mancavano sono in `backend/apps/vendite/tests/db/test_plafond_ricalcolo_db.py`, che passa da 5 a 10 test,
tutti verdi. **Il ricalcolo è giusto**: nessuna modifica al codice.

| Caso | Che cosa è provato |
| --- | --- |
| un kit | i pezzi si spezzano insieme, ogni metà dice gli stessi kit; riepilogo, totali e rate tornano, e la fattura si numera |
| fondi e arrotondamenti, due fatture | il fondo già applicato resta uno; il saldo d'ambito resta la somma degli arrotondamenti; la fattura non cambiata non si muove |
| una rata impegnata da un incasso | `E_SCADENZE_RATE_IMPEGNATE` e niente di scritto; se l'IVA non cambia, il giro passa |
| il giro intero | dalla commessa pronta alla `DEFINITIVA`, col runner e la configurazione veri |

### 4.2 Due difetti trovati provando, tutti e due nel database (classe A)

Non li ha portati K-19 e non dipendono dal ricalcolo. Il caso lo ammette il modello: i decimali dell'emittente vanno da 0 a 2,
e il prezzo unitario non ha un tetto. Le righe a 2 decimali (§4.3) e il riporto (§4.4) sono decisi; il plafond coi prezzi alti aspetta Tid (riga 4c).

**a) La spezzatura del plafond e il registro dicono due importi diversi.** `anagrafiche.fn_consuma_plafond_titolo_iva_righe`
dà la quota coperta ai centesimi. Il backend ne ricava la quantità della riga (`quota / prezzo`), e
`vendite.trgfn_fatture_righe_importo` ricalcola l'imponibile da quella. Il giro non torna in due casi (misure del 2026-12-26):

| Caso | Riga prima | Quota nel registro | Righe dopo |
| --- | --- | --- | --- |
| emittente a 0 decimali | 1000 | 400,64 | 401 + 600 = **1001** |
| emittente a 1 decimale | 1000,30 | 400,64 | 400,60 + 599,70 |
| 2 decimali, prezzo unitario 250.000 | 2.500.000,00 | 1.000.000,01 | 1.000.000,00 + 1.500.000,00 |

* Nel primo caso cambia l'imponibile della fattura. In tutti e tre la riga esente non è il movimento del titolo.
* Nel terzo un secondo giro del consumo è rifiutato («Ripartizione del plafond incoerente», frazione 1,00000001).
* Le cause sono due: la quota non segue i decimali della riga, e `fatture_righe.qta` ha 6 decimali. La seconda si vede da un
  prezzo unitario di circa 10.000.
* La prima causa la toglie D-RF-1 (§4.3). Per la seconda la quota non si può dire con la sola quantità: è una scelta di modello.

**b) L'arrotondamento riportato si somma invece di compensare.** `vendite.fn_ricalcola_totali_fattura` aggiunge al totale il saldo
d'ambito col segno dell'arrotondamento già dato. Se la fattura prima ha chiesto 3 centesimi in meno, la successiva parte da altri
3 in meno. Sei fatture da 10,03 a 1 decimale chiedono **60,00** invece di 60,18, con lo scarto che cresce di 0,03 a ogni
fattura. La pagina di `vendite.fatture_arrotondamenti_scope` dice che il saldo serve a **evitare** gli scostamenti cumulativi.

* Si vede solo sotto i 2 decimali: a 2 l'arrotondamento è zero.
* La decisione D-N (`work-done/2026/piano-db-satelliti-fattura.md`) ha fissato la chiave e lo storno del proprio contributo, non il
  segno.
* Chi cambia il segno tocca anche il senso di `arrotondamento_precedente`, che sta in testata e può andare in stampa.

### 4.3 D-RF-1: le righe di fattura stanno sempre a 2 decimali (Tid, 2026-12-26)

**«Le righe non devono mai essere arrotondate e devono essere a 2 decimali.»** L'arrotondamento configurabile, quello delle
bollette col riporto sulla successiva, vale solo sul **totale a pagare**. L'importo di riga è sempre ai centesimi, senza
eccezioni: né i parametri dell'emittente, né la regola dell'articolo.

Precisata lo stesso giorno: **«solo sul totale a pagare, mai sulle righe o comunque sugli imponibili»**. Quindi restano ai
centesimi anche imponibile e imposta del riepilogo IVA e il totale del documento. Lì oggi è già così:
`vendite.fn_ricalcola_riepilogo_iva_fattura` arrotonda a 2 fissi, e `vendite.fn_ricalcola_totali_fattura` usa i parametri
dell'emittente solo sul totale a pagare. L'unico punto da correggere è la riga.

⚠️ **È un cambio di modello.** Revoca R-3 (`20261021-14` e `-15`, 2026-10-20,
`work-done/2026/brief-db-modelli-documento-standard.md` §10.9), che dava alla riga la stessa catena del totale, e la regola
dell'articolo sugli importi. Il metodo per arrivare ai centesimi è quello commerciale (`HALF_UP`), com'era prima di R-3 senza
regola dell'articolo.

*Perché conta.* Con l'emittente a 0 decimali una riga da 1000,33 diventa 1000: i 33 centesimi escono dall'imponibile e il
riporto non li vede.

**Lato DB**

* [ ] `vendite.trgfn_fatture_righe_importo`: 2 decimali e `HALF_UP`, senza leggere la configurazione. Cade anche il suo
  `E_CONFIG_MANCANTE` sulla fattura senza utility: la garanzia ritirata va censita.
* [ ] `vendite.fn_parametri_importo_riga`: non ha più ragione di esistere. ⚠️ La legge anche il backend: si toglie **dopo** di lui.
* [ ] `vendite.articolo_regole_fatturazione`: `arrotondamento_importi_dec` e `metodo_arrotondamento_importi` restano senza
  lettori, e così nell'ombra di `storico`. Le due colonne delle **quantità** non cambiano.
* [ ] pgTAP: `vendite/test-parametri-importo-utility-v1`, `vendite/test-articolo-regole-fatturazione`,
  `anagrafiche/test-consuma-plafond-titolo-iva-righe-v1`. Un caso nuovo: emittente a 0 decimali, riga ai centesimi, totale intero.
* [ ] Guide: [fatturazione](../../guide/fatturazione.md), la tabella «Due arrotondamenti diversi» e il paragrafo prima; le pagine
  `manual/` che nominano la funzione.

**Lato BE, dopo il primo punto del DB**

* [ ] `backend/apps/vendite/db/pipeline_repository.py` (`_GROUP_ATTIVITA_SELECT` e `GroupAttivitaInput`),
  `backend/apps/vendite/types.py`, `backend/apps/vendite/services/fatture_righe_service.py`: via i due parametri d'importo.
* [ ] `backend/apps/vendite/tests/db/test_group_attivita_parametri_importo_db.py`: prova la regola revocata.
* [ ] `backend/apps/vendite/tests/db/test_plafond_ricalcolo_db.py`: il caso a 0 decimali può usare una capienza coi centesimi.

### 4.4 D-RF-2: il riporto dell'arrotondamento si conteggia correttamente (Tid, 2026-12-26)

Sul totale a pagare, ciò che una fattura chiede in meno si aggiunge alla successiva, e ciò che chiede in più si toglie.

⚠️ **Girare il segno non basta: cambia anche il saldo.** Oggi il saldo d'ambito è la somma degli `arrotondamento_attuale`. Se il
precedente cambia segno, il saldo dev'essere ciò che si è chiesto meno ciò che era dovuto, cioè la somma di
`arrotondamento_precedente + arrotondamento_attuale`. Simulazione fuori dal database (2026-12-26), dieci fatture da 10,30 a 0
decimali, 103,00 dovuti:

| Formula | Chiesto | Scarto |
| --- | --- | --- |
| quella di oggi | 100 | −3,00, e cresce |
| solo il segno girato | 105 | +2,00, e cresce |
| precedente = −saldo, saldo = Σ(precedente + attuale) | 103 | 0,00 |

**Lato DB**

* [ ] `vendite.fn_ricalcola_totali_fattura`: precedente = −(saldo al netto del **proprio** contributo), e il proprio contributo è
  `precedente + attuale`, non più il solo `attuale` (tocca D-N pezzo 2).
* [ ] `vendite.fn_svuota_fatture_by_ids`: lo storno alla cancellazione toglie lo stesso contributo (D-N pezzo 3).
* [ ] Gli altri lettori da censire: `vendite.fn_fattura_incoerenze`, `vendite.fn_fatture_legami`. L'identità della testata
  (documento + fondi + precedente + attuale = a pagare) non cambia.
* [ ] pgTAP: `vendite/test-arrotondamento-ambito-idempotenza-v1` (il 5 dice «saldo = attuale»: con una fattura sola resta vero),
  `vendite/test-fatture-arrotondamenti-scope`. Un caso nuovo: più fatture di fila, e lo scarto totale non supera mai mezza unità.
* [ ] La pagina di `vendite.fatture_arrotondamenti_scope`, che non nomina nemmeno termine e modalità nella chiave, e quella del
  ricalcolo.
* I saldi e le testate già scritti con decimali sotto 2 sono dati di sviluppo: nessun ricalcolo dei documenti congelati.

**Lato BE/FE**

* [ ] `test_plafond_ricalcolo_db.py`, `test_fondo_e_arrotondamento`: il saldo atteso diventa la somma di precedente più attuale.
* [ ] I due importi si leggono in `fattura_document_context_builder.py` (stampa), `vendite_repository.py` e `FatturaDrawer.vue`:
  cambia il segno del precedente, da rivedere a video e in stampa.

### 4.5 La precisione a monte resta (Tid, 2026-12-26)

Commesse e attività fatturabili tengono quantità e prezzi con più decimali (la quantità fino a 6): serve a gas, energia e simili.
L'importo va ai 2 decimali **solo in fattura**, sulla riga già aggregata. D-RF-1 non tocca questa parte: ⛔ non si arrotonda
l'importo della singola attività prima di aggregare. Oggi non c'è niente da fare.

## 5. La gara fra due sessioni

✅ **Eseguita il 2026-12-26: nessun difetto, nessuno stallo.** I pgTAP asseriscono i lucchetti sulla forma, perché hanno una
sessione sola. Qui le sessioni erano due, vere, come `zeroerp_app`, su un clone usa-e-getta dello scratch (PostgreSQL 19,
cancellato dopo la prova). La prima teneva la transazione aperta mentre la seconda partiva; in tutti i casi la seconda ha
**aspettato la prima**, letto da `pg_stat_activity` e `pg_blocking_pids`.

| Prima sessione | Seconda sessione | Esito della seconda, dopo il COMMIT della prima |
| --- | --- | --- |
| recupero | `INSERT` di un tentativo SDI `INVIATA` | rifiutata: `E_SDI_TENTATIVO_FATTURA_SENZA_NUMERO` |
| `INSERT` di un tentativo `INVIATA` | recupero | rifiutato: `E_RECUPERO_FATTURA_PARTITA_SDI` |
| recupero | `UPDATE` del tentativo da `DA_INVIARE` a `INVIATA` | **zero righe**: il recupero ha tolto il tentativo |
| `UPDATE` del tentativo a `INVIATA` | recupero | rifiutato: `E_RECUPERO_FATTURA_PARTITA_SDI` |
| recupero, poi `ROLLBACK` | `INSERT` di un tentativo `INVIATA` | passa: la fattura ha ancora il numero |
| numerazione della successiva | apertura della correzione | rifiutata: `E_CORREZIONE_ESISTE_SUCCESSIVA` |
| apertura della correzione | numerazione della successiva | rifiutata: `E_FATTURA_CLIENTE_DA_RISOLVERE` |
| numerazione della successiva, poi `ROLLBACK` | apertura della correzione | si apre |
| salvataggio di una stampa | apertura della correzione | si apre, e segna superata anche la stampa appena salvata |
| apertura della correzione | salvataggio di una stampa | rifiutato: `E_CORREZIONE_GIA_APERTA` |
| salvataggio di una stampa | recupero | riesce, e segna superata anche la stampa appena salvata |
| recupero | salvataggio di una stampa | rifiutato: `E_DOCUMENTI_SORGENTE_CAMBIATA` |

⚠️ **Per lo sviluppo SDI** (parte di quello sviluppo, niente da fare qui): nella terza riga il database non solleva nessun
errore. Chi porterà il tentativo a `INVIATA` deve leggere il numero di righe toccate **prima** di spedire il file: zero vuol
dire che la fattura non ha più quel numero.

**Che cosa non copre**: il giro col backend (le sue transazioni, la spedizione vera del file) e più di due sessioni insieme.

I tre casi di partenza:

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
