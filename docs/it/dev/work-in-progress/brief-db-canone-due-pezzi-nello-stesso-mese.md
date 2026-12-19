# Brief DB — Il canone: due pezzi nello stesso mese hanno la stessa chiave

## ⏭️ Chi riparte — aggiornato al 2026-12-19 (dopo l'apply, §7.5)

**Riparte: Tid**, col commit del giro (elenco qui sotto) e la PR. Poi tocca al team BE/FE il passo 6, che non blocca
niente. La correzione è applicata su dbdev (2026-12-19). Subito dopo sono girati lo script una tantum e
`make db-ci-apply`. I pgTAP sono verdi, la verifica è fatta e la doc auto-generata è rigenerata (§7.5). Su dbdev non
resta nessuna chiave `:M:` e le due colonne sono a 256. Prima, lo stesso giorno: D-1 e D-2 decise, censimento BE/FE
fatto (§6.2), difetto riprodotto (§3: rossi esattamente 17-21 e 23).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB | [x] 2026-12-19 — il pgTAP che costruisce i casi del §3: parte D di `vendite/test-push-contratto-canoni-v1` (test 16-23) | §3 | — |
| 1-bis | Tid | [x] 2026-12-19 — lanciato: 17/23, rossi 17-21 e 23, come atteso | §3 | 1 |
| 2 | Tid | [x] 2026-12-19 — D-1 approvata: il giorno al posto del mese, per tutti, con la conversione | §4 | — |
| 3 | sessione DB | [x] 2026-12-19 — il censimento BE/FE R-BE-1…4, con la lettura di `backend/` e `frontend/` autorizzata da Tid: nessun lettore dipende da `:M:` o da 128, `#CMP:` confermato | §6.2 | — |
| 4 | sessione DB | [x] 2026-12-19 — la correzione in un giro (chiave a giorno, colonne a 256, upsert, script di conversione), sei pgTAP allineati, due pagine manuali; provata sullo scratch | §7 | — |
| 5 | Tid | [x] 2026-12-19 — apply di `20261218-16`, `-20` … `-23`, lo script una tantum subito dopo, `make db-ci-apply`, i pgTAP verdi, la verifica, la doc auto-generata rigenerata | §7.5 | 4 |
| 5-bis | Tid | Commit del giro (elenco qui sotto) e PR | — | 5 |
| 6 | team BE/FE | Dopo l'apply: allineare le chiavi di un test alla grammatica nuova (coerenza, non un rosso) | §6.3 | 5 |

**Decisioni aperte di Tid**: nessuna. D-1 (§4) approvata e D-2 (§5) decisa a `varchar(256)`, tutte e due il 2026-12-19.
**Da committare**, insieme: i cinque changeSet, lo script una tantum (ora in `scripts/sql/una-tantum/2026/`, §7.5), i
sei pgTAP, le tre pagine manuali (la terza dalla verifica, §7.4), la doc auto-generata rigenerata delle funzioni e delle
viste toccate, questo brief (§7.1).

**Da dove viene**: `work-done/2026/brief-db-listino-versione-chiusa-dalle-date.md` §17.8 («Un limite di prima, non
corretto»), archiviato il 2026-12-18. Tid ha deciso lo stesso giorno che il residuo va in un brief suo.

**Brief vicini verificati** (2026-12-18): nessun brief in `work-in-progress/` lavora su `vendite.fn_contratto_canone_pezzi`,
`script.fn_segment_key` o la chiave delle attività di commessa. L'unico che li nominava è quello da cui viene.
Riverificati il 2026-12-19, con le colonne e le viste del §5: li nomina solo
`fatturazione-modello-utilities-gas-ee-idrico.md`, un modello futuro dei consumi (`CONS:<uid>:COMP:<codice>`) che non
tocca né il canone né la lunghezza. Si scrive su chiavi lunghe: la colonna allungata gli lascia margine.

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del §1, 2026-12-18):

* `gestione-contratti` §4-bis.4 e §6.1: **coerente come modello**. Dice che la fine si sposta finché il contratto è attivo e
  che «alla fine il periodo vale sempre quanto varrebbe con un taglio solo, alla data di fine di oggi». Se il pgTAP
  conferma, è il codice a non fare ciò che la guida descrive: è un difetto, non un cambio di modello;
* `gestione-commesse`, `fatturazione`, `righe-del-documento`: descrivono l'upsert idempotente sulla chiave, **coerenti**;
* `gestione-listini`, `uso-di-obsoleto`, `pgtap-come-si-scrive-un-test`: nominano gli oggetti per altro, non toccate.

Riverificate con la correzione scritta (`scripts/guide_coinvolte.py` sui file del §7.1, 2026-12-19): `gestione-contratti`
§4-bis.4 **coerente**, ora anche nel codice; nessuna guida né nota di dominio nomina la forma `:M:` o i 128 caratteri.
La forma della chiave la raccontavano due pagine manuali, **guida indietro**, aggiornate nello stesso giro (§7.1).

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
* ⚠️ *Superato dal §2-bis (2026-12-19): il pezzo non arriva all'upsert.* ~~l'upsert lo scrive **sopra** il pezzo di
  prima, se quello non è ancora emesso: il mezzo mese di prima sparisce dalla commessa e resta solo il secondo. Se è già
  emesso, il giro si ferma con `E_COMMESSA_ATTIVITA_GIA_EMESSA`.~~

Letto dai corpi, **non provato**. ⚠️ *Superato dal §2-bis:* ~~Il §17.8 del brief d'origine diceva «il resto del mese non
esce»; la lettura dell'upsert dice che va peggio: o si perde il primo pezzo, o il giro si ferma.~~

### 2-bis. L'esito corretto: il pezzo sparisce in silenzio (analisi critica, 2026-12-19)

La lettura del §2 andava da `fn_contratto_canone_pezzi` dritta all'upsert e **saltava il lister**.
`vendite.fn_contratti_addebiti_maturati_con_provenienza`, nel filtro finale, fa uscire un pezzo solo se
`script.fn_get_stato_push_segment(segment_key) = 'LIBERA'`. La chiave `…:M:2026-03` del pezzo 16/03 – 31/03 è già
occupata dal primo pezzo (ALLOCATA, o EMESSA se fatturato), quindi:

* il pezzo **non esce dal lister**: niente upsert, niente sovrascrittura, niente `E_COMMESSA_ATTIVITA_GIA_EMESSA`,
  sia col primo pezzo emesso sia con quello non emesso;
* succede **a ogni giro**: il cammino lo ripropone, il lister lo scarta;
* **nessuno lo vede**: la dashboard (`vendite.fn_contratti_addebiti_maturati`) legge la stessa sede, e per lei il pezzo
  non è uno scarto, quindi non nasce un `CANONE_NON_GENERABILE`.

Il §17.8 del brief d'origine aveva ragione sull'esito («il resto del mese non esce»). La gravità è che la perdita è
**silenziosa e permanente**. L'upsert si raggiungerebbe solo se un chiamante saltasse il lister. **Provato**
il 2026-12-19 dal pgTAP del §3: il secondo pezzo esce dal cammino (test 16) e il lister non lo manda (17-21).

Dove può succedere ancora (da verificare nel pgTAP, non dato per certo): ogni volta che un pezzo comincia **dopo il
giorno 1** in un mese che ha già un pezzo addebitato della stessa fonte. Il canone normale (`FINE_PERIODO`) con la fine
spostata in avanti è il caso più diretto; quello anticipato con la fine già nota all'addebito è lo stesso. Il canone
anticipato **tagliato dopo** dallo storno non c'entra: lì il pezzo era intero, lo storno ha la sua chiave `#STO` e il
riaddebito la rovescia.

## 3. Il primo passo: la riproduzione

Un pgTAP che **costruisce** i casi (regola zero: un caso che i dati di oggi non contengono non si prova confrontando
la popolazione):

**Due livelli per ogni caso** (correzione del 2026-12-19, §2-bis): guardare le righe della commessa non basta, perché
lì il secondo pezzo non arriva mai. Ogni caso asserisce che:

* `vendite.fn_contratto_canone_pezzi` **restituisce** il pezzo 16/03 – 31/03 con la chiave del primo;
* il lister (`vendite.fn_list_contratti_da_pushare`) **non lo restituisce**, e la dashboard non lo segnala.

**Come si costruisce senza forzature**: il giro con `p_competenza_mese` = marzo ha come data del giro il 31/03, anche se
«oggi» è il 10/03. Il pezzo 01/03 – 15/03 di un canone `FINE_PERIODO` matura quindi col contratto ancora ATTIVO; poi si
sposta la fine (§6.1 della guida). Non serve un contratto ATTIVO oltre la sua fine.

I casi:

1. canone mensile `FINE_PERIODO`, fine al 15, giro di marzo, fine al 31, giro: i due livelli sopra;
2. lo stesso col primo pezzo già emesso: stesso esito del caso 1, nessun errore (EMESSA non è LIBERA);
3. canone `INIZIO_PERIODO` con la fine al 15 già nota al primo giro, poi la fine al 31: stesso esito;
4. canone **trimestrale** con la fine spostata dentro il **primo** mese del periodo (i due pezzi cominciano nello stesso
   mese: collisione) e dentro il **secondo** (chiavi `:M:` di due mesi diversi: nessuna collisione, presidio). È il caso
   che prova la condizione esatta: due pezzi della stessa fonte con `periodo_dal` nello stesso mese di calendario;
5. una fonte **kit**: la collisione colpisce ogni componente `#CMP`. Con un kit come **quota fissa del listino** il
   caso prova anche la lunghezza della chiave (§5), che oggi sfora;
6. il canone anticipato a pezzo intero, stornato e riaddebitato: deve restare com'è oggi (presidio).

**Come è stato scritto (2026-12-19).** I casi sono la **parte D** di `db/pgtap/vendite/test-push-contratto-canoni-v1.sql`
e non un file nuovo. Quel test è già la casa del push dei canoni, e il suo `pg_temp.invia` (la riga del lister mandata
come la madre) esiste in quattro test: una quinta copia avrebbe violato la regola del 2. Le date sono relative a oggi,
perché la fine non può stare nel passato (`E_CONTRATTO_VALIDO_AL_RETROATTIVO`).

| Test | Caso | Atteso oggi |
| --- | --- | --- |
| 16 | primo livello: il cammino dà il secondo pezzo in tutti e cinque i contratti | verde |
| 17, 18 | caso 1 (D1): il lister manda il pezzo dal 16; inviato, il mese in commessa è intero (due pezzi, somma 1) | **rossi** |
| 19 | caso 2 (D2): primo pezzo EMESSO, il pezzo dal 16 esce | **rosso** |
| 20 | caso 3 (D3): anticipato con la fine al 15 nota al primo giro | **rosso** |
| 21 | caso 4 (D4): trimestrale, fine spostata nel primo mese del periodo | **rosso** |
| 22 | caso 4 (D5): trimestrale, fine spostata nel secondo mese | verde (presidio) |
| 23 | caso 5: la chiave della quota fissa più `#STO:<n>#CMP:<uuid>` sta nella colonna | **rosso** (142 > 128) |

Due casi hanno cambiato forma scrivendo:

* **caso 5**: nel database il kit non si esplode, perché i componenti `#CMP:` li scrive l'espansore del backend. La
  collisione di un kit è quindi quella del pezzo padre, già nei test 17-21. Del caso resta la lunghezza (test 23),
  misurata sulla chiave vera di una quota fissa del listino, senza imitare l'espansore;
* **caso 6**: è già presidiato dai test 10-15 dello stesso file (storno, `#STO:2`, `#STO:3`, riaddebito `#STO:4`), e
  non si duplica.

Sono verdi i cancelli statici (`guardrail_pgtap_preambolo.py`, `guardrail_pgtap_testo_catalogo.py`).

**Esito (Tid, `scripts/testpgtap.sh` su dbdev, 2026-12-19): 17/23, rossi 17-21 e 23, come atteso.** Il difetto è
riprodotto; il §17.8 del brief d'origine è confermato sull'esito. Quello che il runner ha detto:

* 17, 19, 20, 21: il lister al giro dopo non manda **nessun** pezzo (have `nessuno`), anche col primo pezzo EMESSO e
  **nessun errore** (19): il secondo pezzo sparisce, non si ferma il giro né si sovrascrive;
* 18: in commessa resta solo il primo pezzo, `2027-01-01..2027-01-15 = 0.483871`, cioè 15 giorni su 31 di un mese che il
  contratto ha goduto per intero;
* 23: 143 caratteri contro 128. È un carattere più dei 142 della tabella del §5 perché il test misura `#STO:99`, un
  contatore a due cifre;
* 16 e 22 verdi: il cammino dà il pezzo, e con le chiavi di due mesi diversi (D5) il pezzo esce. È la prova che il
  difetto è la chiave, non il calcolo dei periodi.

Fuori dai casi, perché il modello non lo ammette: l'inizio spostato dentro lo stesso mese. Dopo l'attivazione la
decorrenza è ferma (guida §6.1).

Il pgTAP dice se il difetto c'è. Se non c'è, il brief si chiude con l'esito, e il §17.8 del brief d'origine si marca
smentito. Se c'è, il §17.8 resta confermato sull'esito (§2-bis).

## 4. D-1, la forma della chiave (dopo il pgTAP)

⚠️ Riscritto il 2026-12-19 (analisi critica). Le due strade di prima sono in fondo, con il motivo per cui cadono.

**Che cosa deve dire la chiave.** La chiave è l'identità di ciò che si addebita. Un pezzo di canone lo identificano il
contratto, la fonte (riga o quota fissa) e il **giorno d'inizio**: due pezzi che cominciano nello stesso mese sono due
pezzi. Il mese non basta per costruzione, qualunque cosa contengano i database.

**✅ Decisione di Tid (2026-12-19): approvata come proposta**, dopo la riproduzione del §3.

* la parte di data della chiave porta il **giorno**: `:D:<AAAA-MM-DD>` al posto di `:M:<AAAA-MM>`, e il parametro di
  `script.fn_segment_key` diventa `p_dal`. Il segnaposto cambia lettera perché dice che cosa contiene: un `:M:` con dentro
  un giorno sarebbe una chiave che mente;
* vale per **tutti** i chiamanti che passano una data. Sono i due di `CONTRATTO`: il cammino dei canoni e l'una tantum,
  che passa `valido_dal` (ferma dopo l'attivazione, guida §6.1). Una grammatica sola, non una per i canoni e una per
  l'una tantum;
* le chiavi già scritte si convertono con uno SQL una tantum, **insieme all'apply**, su ogni database di sviluppo. È la
  stessa strada di G-8 (brief della grammatica, sotto-giro 2e). Senza conversione, un'una tantum già in commessa con la
  chiave `:M:` risulterebbe LIBERA sotto la chiave nuova e ripartirebbe: l'una tantum riconosce il «già inviato» **solo
  dalla chiave**. Il canone no, perché la copertura la legge dalle date;
* chi legge `:M:` (catalogo di dbdev, `prosrc` e definizioni delle viste, 2026-12-19): solo `script.fn_segment_key` e la
  copertura di `vendite.fn_contratto_canone_pezzi` (l'intervallo da `<prefisso>:M:` a `<prefisso>:M;`). Lo storno parte
  da `segment_base` e il segnaposto non lo legge. Il backend non lo legge la sessione DB: è una richiesta al team BE/FE
  (§6).

**Rispetto alla grammatica unica** (`work-done/2026/brief-db-grammatica-unica-documenti.md`, G-8 del 2026-10-18 e 2e
del 2026-10-20): la proposta **cambia** un pezzo di quella decisione, perché `[:M:<mese>]` diventa `[:D:<giorno>]`. Il
resto **lo conferma**: un costruttore solo, il codice lungo della sorgente nel prefisso, la conversione una tantum.

**Strade scartate:**

* ~~(b) la chiave resta a mese, e il secondo pezzo prende un suffisso suo, come `#STO` o `#CMP`.~~ Tutto ciò che sta
  dopo `#` resta fuori da `segment_base` (`split_part(segment_key, '#', 1)`), ed è `segment_base` che identifica il pezzo
  per la copertura, per lo stato del push e per lo storno. Lo storno si chiama `<segment_base>#STO[:<n>]`, con `n` contato
  per attività e non per base: due pezzi con la stessa base danno lo stesso nome al loro primo storno, e il secondo
  collide. Il pezzo che distingue deve stare **prima** del `#`, cioè nella base;
* (a) come era scritta: diceva che `fn_segment_key` passa il mese per «tutte le sorgenti», mentre lo passano solo i due
  chiamanti di `CONTRATTO`, e non vedeva l'una tantum. È assorbita nella proposta.

## 5. D-2, la lunghezza della chiave (Tid, 2026-12-19: in questo brief, si allunga)

**Il difetto, che c'è già oggi e non dipende da D-1.** `segment_key` e `segment_base` sono `varchar(128)`, e
`vendite.fn_upsert_commessa_attivita` rifiuta una chiave oltre 128 caratteri con `E_PARAMETRO_INVALIDO`. La chiave di
una **quota fissa del listino** porta due uuid, il contratto e l'articolo (`CONTRATTO:<uid>:A:<articolo>:M:<AAAA-MM>`).
Lunghezze calcolate con `script.fn_segment_key` vera (2026-12-19):

| Chiave | Caratteri |
| --- | --- |
| il pezzo della quota fissa | 95 |
| il componente di un **kit** come quota fissa (`#CMP:<uuid>`) | **136** |
| lo storno del componente (`#STO:2#CMP:<uuid>`) | **142** |
| lo stesso con la chiave a giorno di D-1 | **145** |

Un kit usato come quota fissa del listino **non entra in commessa**, e nessun pgTAP lo copre. Le righe del contratto
(`:R:<id>`) restano intorno ai 104 caratteri. Il formato `#CMP:<uuid>` l'ha letto la sessione DB dalle righe di ordini e
preventivi su dbdev (fatto del 2026-12-19). Sui contratti il suffisso lo aggiunge l'espansore del backend: il formato è
**confermato** dal censimento del §6.2 (R-BE-3), `#CMP:<uuid dell'articolo componente>`.

**Decisione di Tid (2026-12-19)**: si allunga a **`varchar(256)`**, per avere margine anche sulle forme future. La
forma più lunga che si vede oggi è intorno ai 155 caratteri: chiave a giorno (98) più `#RET:<n>`, `#STO:<n>` e
`#CMP:<uuid>`.

**Che cosa si tocca** (catalogo di dbdev, 2026-12-19):

* `vendite.commesse_attivita.segment_key` e `segment_base`, che è generata da `segment_key`: si allargano insieme.
  PostgreSQL non cambia il tipo di una colonna letta da una colonna generata o da una vista, quindi si ricreano
  `segment_base` col suo indice (`ix_commesse_attivita_segment_base`) e le sette viste che leggono le due colonne:
  `vendite.vw_dash_fatturazione_ordini`, `vendite.vw_dash_fatturazione_ddt`, `vendite.vw_lotti_gruppi_serviti`,
  `script.vw_lotto_documento_righe`, `vendite.vw_commesse_attivita_emittibilita`, `vendite.vw_dash_competenza_attivita`,
  `vendite.vw_preventivi_smistamento_righe`. L'ordine dei passi si prova con `scripts/prova_changeset.py`;
* il controllo `length(…) > 128` dentro `vendite.fn_upsert_commessa_attivita` è una **seconda copia** della lunghezza:
  si ritira e decide la colonna, oppure si legge dal catalogo. Non si riscrive con un altro numero;
* `db/pgtap/vendite/test-commesse-attivita-segment-base-v1.sql`, test 1: asserisce `character varying(128)`;
* `trg_commesse_attivita_a10_guard_sorgente_segment_ins_upd`: legge la colonna, va riletto per dire se la ricreazione lo
  tocca;
* le variabili `segment_key%TYPE` delle funzioni seguono da sole;
* un pgTAP nuovo: il kit come quota fissa del listino arriva in commessa (§3, caso 5).

## 6. Richiesta al team BE/FE (2026-12-19, dopo D-1 e D-2)

**In breve.** La chiave del push dei **contratti** (`vendite.commesse_attivita.segment_key`) cambia forma e la colonna
si allunga. Il censimento dei lettori applicativi l'ha fatto la sessione DB (§6.2): nessuno si rompe. Al team BE/FE
resta solo un allineamento di coerenza dopo l'apply (§6.3).

**Perché.** Due pezzi di canone della stessa fonte che cominciano nello stesso mese (la fine del contratto spostata in
avanti dopo un addebito) prendono la stessa chiave `…:M:<AAAA-MM>`. Il lister scarta il secondo come «già inviato», in
silenzio: il cliente paga mezzo mese invece di uno, e nessuna dashboard lo segnala (§2-bis, riprodotto dal pgTAP del
§3). In più la chiave di un kit usato come **quota fissa del listino** supera già oggi i 128 caratteri della colonna
(§5).

### 6.1 Che cosa cambia (il contratto che il DB vi consegna)

| Che cosa | Oggi | Dopo |
| --- | --- | --- |
| Chiave di un pezzo di canone, riga del contratto | `CONTRATTO:<uid>:R:<riga>:M:<AAAA-MM>` | `CONTRATTO:<uid>:R:<riga>:D:<AAAA-MM-DD>`, col giorno d'inizio del pezzo |
| Chiave di un pezzo di canone, quota fissa del listino | `CONTRATTO:<uid>:A:<articolo>:M:<AAAA-MM>` | `CONTRATTO:<uid>:A:<articolo>:D:<AAAA-MM-DD>` |
| Chiave dell'una tantum del contratto | `CONTRATTO:<uid>:R:<riga>:M:<AAAA-MM>` (mese di `valido_dal`) | `CONTRATTO:<uid>:R:<riga>:D:<AAAA-MM-DD>` (`valido_dal`) |
| Suffissi `#STO[:<n>]`, `#CMP:<…>`, `#RET:<n>` | dopo la base | invariati, dopo la base nuova |
| Chiavi di ordini, DDT, preventivi, consumi | senza data | **invariate** |
| `script.fn_segment_key` | `(p_sorgente, p_uid, p_riga, p_mese)` | `(p_sorgente, p_uid, p_riga, p_dal)`: il quarto parametro cambia nome |
| `segment_key`, `segment_base` | `varchar(128)` | `varchar(256)` |
| Limite nell'upsert (`E_PARAMETRO_INVALIDO` oltre 128) | 128, scritto nella funzione | tolto: decide la colonna |
| Righe già in commessa con la chiave `:M:` | — | **riscritte** a `:D:` da uno SQL una tantum, insieme all'apply, su ogni database di sviluppo |

Le colonne del lister (`vendite.fn_list_contratti_da_pushare`) non cambiano: cambia il **valore** di `segment_key`.

### 6.2 Il censimento BE/FE, fatto dalla sessione DB (2026-12-19)

Tid ha autorizzato la sessione DB a leggere `backend/` e `frontend/` per questo censimento. È solo lettura: nessun
file applicativo è stato modificato. Ricerca per significato (chi usa la chiave del push) e per testo (`segment_key`,
`segment_base`, `fn_segment_key`, `p_mese`, `:M:`, `CONTRATTO:`, `128`, `max_length`), sul codice, sui test, sugli
smoke e sulla doc `docs/it/dev/`.

| Richiesta | Esito |
| --- | --- |
| **R-BE-1, la forma `:M:`** | **Nessun lettore ne dipende.** Il BE tratta la chiave come opaca: la riceve dal lister (`commesse_repository.fetch_pushable_rows`), la passa all'upsert (`p_segment_key`), ritrova le righe sulla coppia `(commessa_id, segment_key)` (`commesse_repository`, risoluzione degli id dopo il push; `commesse_source_handlers`, righe fallite del batch). Nessun parse del mese, nessuna copia del costruttore, nessuna chiamata a `script.fn_segment_key`, quindi niente `p_mese` per nome |
| R-BE-1, il kit | `_kit_meta.segment_key_componente` aggiunge `#CMP:<componente>` alla chiave del padre; `kit_key_da_segment` la spezza su `#CMP:`. Tutte e due lavorano **dopo** la base: **non ne dipendono** |
| R-BE-1, i test | `apps/vendite/tests/services/test_commesse_source_handlers.py`, `test_contratto_apre_la_commessa_senza_periodo` (righe 450-452), scrive a mano due chiavi `CONTRATTO:uid-1:R:1:M:2026-06` e `…:M:2026-07`. Sono valori di un mock e il test asserisce su commessa e periodi, non sulla chiave: **non ne dipende**. Dopo l'apply descriverebbe però una grammatica che non esiste più: **si allinea** a `:D:2026-06-01` e `:D:2026-07-01` (§6.3) |
| **R-BE-2, i 128 caratteri** | **Nessun lettore ne dipende.** `commesse_attivita` non ha un modello Django: nessun `max_length`, serializer o validazione sulla chiave. L'unico `max_length=255` vicino (`api/views.py:1926`) è la `descrizione` della testata di commessa, un'altra cosa. Nel FE la chiave si vede in `CommessaGestioneDrawer.vue` (colonna `segment_key`), troncata a 10rem con l'ellissi e intera nel `title`: una chiave più lunga si legge uguale |
| **R-BE-3, il `#CMP:` sui contratti** | **Confermato: `#CMP:<uuid dell'articolo componente>`**, 41 caratteri, come per ordini e preventivi. L'espansore (`commesse_source_handlers._build_componente_pushable_row`) prende `componente_id` da `vendite.fn_contratto_kit_componenti` (`contratti_repository.py:714`), che restituisce `af.id`, l'uuid dell'articolo. Il conto del §5 vale: 136 caratteri per il componente, 142 per il suo storno |
| **R-BE-4, la doc applicativa** | **Niente da aggiornare.** `api.md`, `frontend-standards.md` e i due cataloghi dei building block non descrivono la forma della chiave né un limite di lunghezza. `BoMComponentExpander` (catalogo BE) descrive il suffisso `#CMP:`, che non cambia |

Fuori perimetro, solo segnalato: `HandlerConsumi._expand_rows` comporrebbe `<chiave>:COMP:<codice>`, con un `:` e non
un `#`, quindi dentro la base, fuori dalla grammatica dei suffissi. È uno stub (`_fetch_componenti` restituisce `[]`,
rimandato da Tid il 2026-06-16): oggi non scrive niente. Riguarda il modello futuro dei consumi
(`fatturazione-modello-utilities-gas-ee-idrico.md`), non questo brief.

### 6.3 Che cosa resta al team BE/FE, e chi cambia per primo

Il censimento **non blocca il DB**: nessun lettore applicativo si rompe con la chiave a giorno o con la colonna a 256.
L'ordine è quindi:

1. **Il DB scrive la correzione in un giro solo**: chiave a giorno, colonne a 256, upsert, conversione delle chiavi,
   pgTAP, doc.
2. **Il BE, dopo l'apply**, allinea il test del §6.2 (`test_commesse_source_handlers.py`, righe 450-452) alla
   grammatica nuova: `CONTRATTO:uid-1:R:1:D:2026-06-01` e `CONTRATTO:uid-1:R:1:D:2026-07-01`. Il test resta verde in
   tutte e due le forme: è coerenza, non un rosso.

Nient'altro: nessuna modifica al codice applicativo e nessuna migrazione Django.

## 7. La correzione (sessione DB, 2026-12-19)

### 7.1 Che cosa è scritto

| File | Che cosa |
| --- | --- |
| `00_schema/vendite/20261218-16-alter-segment-key-varchar-256` | Toglie chi blocca il cambio di tipo, letto da `pg_depend` su dbdev: 21 viste e 6 funzioni `BEGIN ATOMIC` (quelle che leggono `segment_key` o `segment_base` e quelle che poggiano su di loro), il trigger con `UPDATE OF segment_key` e la colonna generata `segment_base` col suo indice. Porta `segment_key` a `varchar(256)`, rifà `segment_base` a 256 (generata, `NOT NULL`, indice e COMMENT al presente) e il trigger identico. Precondition: `segment_key` è `varchar(128)`. |
| `20_code/script/20261218-20-recreate-fn-segment-key-chiave-al-giorno` | `script.fn_segment_key` con `DROP` + `CREATE`: `:D:<AAAA-MM-DD>`, parametro `p_dal` ancorato a `competenza_dal`. `p_uid` resta `text`, con la ragione: `sorgente_uid` oggi è `uuid`, e la chiave della quota fissa vi aggiunge `:A:<articolo>`. COMMENT al presente, anche quello di `fn_segment_key_uid`. Ricrea le due viste e funzioni di `script`. |
| `20_code/vendite/20261218-21-recreate-dipendenti-segment-key` | Ricrea le 20 viste e le 5 funzioni di `vendite`, dalle radici alle foglie. Corpi vivi, testate ancorate dall'ultimo YAML di ciascuna, opzioni, COMMENT e GRANT dal vivo. |
| `20_code/vendite/20261218-22-update-fn-contratto-canone-pezzi-chiave-al-giorno` | I tratti già addebitati si cercano nell'intervallo `[<prefisso>:D:, <prefisso>:D;)`; COMMENT di `fn_list_contratti_da_pushare` con la forma nuova. |
| `20_code/vendite/20261218-23-update-fn-upsert-commessa-attivita-segment-256` | Tolto il controllo `> 128` dalla madre: la lunghezza la decide la colonna. Resta il controllo sulla chiave vuota. |
| `scripts/sql/una-tantum/2026/sql-una-tantum-chiavi-contratto-al-giorno.sql` (lanciato il 2026-12-19, §7.5) | Converte le chiavi già scritte: il giorno di ogni base al mese è il `competenza_dal` del suo pezzo. Si ferma senza scrivere se una base ha più giorni, nessun pezzo o un giorno fuori dal mese. Su dbdev, a secco: 418 basi, tutte con un giorno solo. Non tocca lo storico né il log del push. |
| sei pgTAP | `test-push-contratto-canoni-v1` (test 1 e testata), `test-fn-list-contratti-da-pushare-v1`, `test-listino-kit-e-periodicita-v1`, `test-push-contratto-dalla-madre-v1`, `test-vw-dash-fatturazione-v1` (commento), `test-commesse-attivita-segment-base-v1` (256). |
| tre pagine manuali | `dbzero/vendite/manual/fn_list_contratti_da_pushare.md`, `dbzero/script/manual/fn_get_stato_push_segment.md`; `dbzero/vendite/manual/fn_upsert_commessa_attivita.md` (i 128 caratteri, aggiunta dalla verifica, §7.4). |

I COMMENT delle viste e delle funzioni ricreate si ripetono **identici dal vivo**, con l'eccezione dichiarata in testa
ai file (come `20261208-08`). Il giro cambia la lunghezza di una colonna letta, non i loro testi. Quelli che portano
marche restano debito della famiglia `vendite`/`script` (linee-guida-sql §5d).

Le funzioni che ancorano `segment_key%TYPE` fuori dalla chiusura non si ricreano. Il typmod di un `varchar` cade nelle
firme, quindi il tipo che risolvono resta `character varying`. Nessun corpo plpgsql dichiara un `varchar(128)` per una
chiave (censimento su `pg_get_functiondef`): l'unico 128 era nella madre.

### 7.2 L'ordine dell'apply

1. Apply dei cinque changeSet, in una corsa.
2. **Subito dopo**, lo script una tantum (`psql -X -v ON_ERROR_STOP=1 -f …`, con `db/internal.env`). Finché non gira,
   `fn_contratto_canone_pezzi` non vede addebitati i pezzi con la chiave al mese, e un giro di push li riproporrebbe.
3. `make db-ci-apply`. Le viste ricreate nascono col DML all'app per i privilegi di default; il loop dei grant le
   riporta a sola lettura (linee-guida-sql §11.8).

Da zero (CI, scratch) lo script non serve: le chiavi nascono già al giorno.

### 7.3 La prova (scratch, in ROLLBACK, 2026-12-19)

* **Estratto dei cinque changeSet**: eseguito per intero; catalogo identico prima e dopo.
* **Firme e attributi**: con un pgTAP di controllo, confrontati col vivo di dbdev per le 27 viste e funzioni ricreate e
  per le cinque toccate. Argomenti, risultato, volatilità, `SECURITY`, `SET`, `COST`, `ROWS`, proprietario, opzioni e
  colonne delle viste sono uguali. Le differenze sono tre, tutte attese: `p_mese` diventa `p_dal`; l'ordine delle voci
  nell'ACL delle funzioni; il DML di default sulle viste nuove, che il punto 3 del §7.2 riporta a sola lettura.
* **pgTAP**, senza → con l'estratto:

| pgTAP | senza | con |
| --- | --- | --- |
| `vendite/test-push-contratto-canoni-v1` | 16/23 | **23/23** |
| `vendite/test-fn-list-contratti-da-pushare-v1` | 7/8 | **8/8** |
| `vendite/test-listino-kit-e-periodicita-v1` | 20/21 | **21/21** |
| `vendite/test-push-contratto-dalla-madre-v1` | 11/12 | **12/12** |
| `vendite/test-commesse-attivita-segment-base-v1` | 5/6 | **6/6** |
| `vendite/test-vw-dash-fatturazione-v1`, `rls/test-rls-viste-security-invoker`, `vendite/test-vw-dash-competenza-gruppi-v1`, `vendite/test-vw-preventivi-smistamento-v1`, `vendite/test-vw-commesse-attivita-emittibilita-v1` | verdi | verdi |
| `script/test-fn-get-stato-push-segment-v1` e i quattro `vendite/test-fn-*-chiusura-v1` (merce per riga, partite, resi da accreditare, situazione merce) | un rosso | lo stesso rosso |

Il rosso dell'ultima riga è il test di perimetro (`app.current_user_id` di un utente che non vede la commessa): da owner
è rosso per costruzione, come app è verde. La prova gira da owner. Da Tid, con il runner, sono da lanciare i file della
tabella.

### 7.4 La verifica (`/verifica-db`, sessione nuova, 2026-12-19)

Rivisti i cinque changeSet, lo script, i pgTAP e le pagine, insieme al giro 2 del reseller che va nello stesso apply.

* **Le viste ricreate non regrediscono.** Sullo scratch, in ROLLBACK, l'impronta del catalogo prima e dopo i changeSet
  (definizione con `128` → `256`, COMMENT, opzioni, proprietario, GRANT di ogni vista e funzione di `vendite`, `script`
  e degli altri schemi applicativi): le 21 viste hanno definizione, COMMENT e `security_invoker` identici. Cambiano solo i
  GRANT delle viste (`zeroerp_app` da `r` ad `arwd`, il default dei privilegi), che il `ci_apply` riporta (§7.3). Le
  funzioni cambiate sono quelle del giro: `fn_segment_key`, `fn_contratto_canone_pezzi` (solo l'intervallo `:D:`),
  `fn_upsert_commessa_attivita` (solo il controllo dei 128).
* **Nessun altro lettore della forma `:M:`**: cercato nei corpi (`prosrc` e `pg_get_functiondef`), nelle viste e nei pgTAP.
* **Corretto**: lo script una tantum stava in `scripts/sql/una-tantum/2026/`, la cartella di ciò che è già lanciato
  (`.codex/AGENTS.md` §Documentazione): è stato spostato in `scripts/sql/una-tantum/` finché non girava. Dopo il lancio
  è tornato nella cartella dell'anno (§7.5).
* **Corretto**: la pagina `fn_upsert_commessa_attivita.md` diceva ancora «più lunga di 128 caratteri».
* **Prova** (scratch, ROLLBACK, i 28 changeSet dei due brief nell'ordine del migrate): i sei pgTAP del §7.1 verdi con
  l'estratto (`test-push-contratto-canoni-v1` 23/23); le guardie DB della CI verdi sul working tree.

### 7.5 L'esito (Tid, dbdev, 2026-12-19)

* **Apply** dei cinque changeSet, **subito dopo** lo script una tantum e poi `make db-ci-apply`.
* **pgTAP** del §7.3, lanciati da Tid col runner: verdi.
* **Verifica** fatta e **doc auto-generata** rigenerata.
* **Controllo su dbdev** (sessione DB, in sola lettura, dopo l'apply):
  * nessuna chiave `CONTRATTO:…:M:…`; 418 righe con `:D:`;
  * `segment_key` e `segment_base` sono `character varying(256)`;
  * la firma di `script.fn_segment_key` è `(p_sorgente character varying, p_uid text, p_riga bigint, p_dal date)`.
* **Lo script una tantum** è lanciato. È passato in `scripts/sql/una-tantum/2026/`, e il riferimento in testa a
  `20261218-20` è aggiornato. È un commento YAML, quindi non cambia il checksum del changeSet applicato.

Resta il passo 6 del team BE/FE (§6.3): coerenza di un test, non un rosso. Con il merge della PR il brief si può
archiviare in `work-done/2026/`; il passo 6 lo segue la richiesta al BE.
