# Brief DB + BE/FE — I residui della fattura numerata (recupero e correzione)

## ✅ Chiuso il 2026-12-27

**Chiuso su richiesta di Tid.** Tutti i passi sono fatti; l'ultimo è il filtro delle testate uscite dal lotto nella lista delle fatture
(2b, §2.2). Alla chiusura: Django è verde sul database vero (8364 test, uno saltato e un fallimento atteso) e vitest pure
(339 file, 2210 test). I pgTAP li ha eseguiti Tid dopo ogni apply; la loro suite intera non è stata rilanciata, perché l'ultimo giro non
tocca il database.
Resta il collaudo a video di cinque passi, con che cosa guardare, nel
[registro dei residui](../../work-in-progress/registro-residui-aperti.md). Un difetto trovato lì apre un brief nuovo. Ciò che aspetta lo
SDI è parte dello sviluppo SDI. Il giro 2b è passato da `/verifica` (2026-12-27): il numero dell'interruttore si azzera quando la lista si
svuota.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| ~~1a~~ | ✅ Tid | apply di `20261226-78`, pgTAP verdi, doc rigenerata (2026-12-26) | §1.1 | — |
| ~~1b~~ | ✅ BE/FE | `fatture_conservate` nell'esito di «escludi dal giro», e la frase (2026-12-26, non provato a video) | §1.2 | — |
| ~~2a~~ | ✅ DB, Tid | le testate uscite dal lotto: il segno nella vista della lista (D-RF-10); apply di `20261227-19` e dei due CSV, pgTAP verdi, doc rigenerata (2026-12-27) | §2.1 | — |
| ~~2b~~ | ✅ BE/FE | la lista le nasconde di norma, il filtro le mostra col segno, e dice quante ne nasconde (2026-12-27, non provato a video) | §2.2 | — |
| ~~3a~~ | ✅ FE | il messaggio di «togli la fattura» ha il suo spec (2026-12-27) | §3 | — |
| ~~4~~ | ✅ BE | il ricalcolo dopo il plafond (K-19), provato sul database vero: nessun difetto (2026-12-26) | §4.1 | — |
| ~~4b-1~~ | ✅ Tid | apply di `20261226-89 … -94` e del CSV dei legami, pgTAP verdi, doc rigenerata (2026-12-27) | §4.7 | — |
| ~~4b-2~~ | ✅ BE/FE | via i parametri d'importo della riga, la voce «Arrotondamento», i test (2026-12-27, non provato a video) | §4.8 | — |
| ~~4b-3~~ | ✅ DB, Tid | il ritiro di `vendite.fn_parametri_importo_riga` e delle due colonne d'importo (D-RF-5): applicato (2026-12-27) | §4.9, §8.4, §9 | — |
| ~~4c-1~~ | ✅ BE | D-RF-7: la spezzatura del plafond coi prezzi alti corregge il prezzo (2026-12-27) | §4.11 | — |
| ~~4c-2~~ | ✅ DB, BE | il reso di una riga spezzata dal plafond: IVA e quantità di tutte le parti, e il prezzo deciso dal verbo (2026-12-27, non provato a video) | §4.11, §8.1, §9.2 | — |
| ~~4d~~ | ✅ DB, Tid | il modello standard della fattura: dentro «Arrotondamento» e «Totale a pagare», via «Sconto»: applicato (2026-12-27) | §4.10, §8.2, §9 | — |
| ~~4e~~ | ✅ BE, Tid | la forma 8 del contesto di stampa, il riavvio e lo script delle copie (2026-12-27) | §9.2 | — |
| ~~5~~ | ✅ sessione DB | la gara fra due sessioni vere: eseguita il 2026-12-26, nessun difetto | §5 | — |
| ~~6a~~ | ✅ Tid | le risposte fiscali (2026-12-27) | §6 | — |
| ~~6b~~ | ✅ DB, BE/FE | D-RF-6: il recupero con un PDF già uscito chiede la dichiarazione dell'operatore (2026-12-27, non provato a video) | §6.1, §8.3, §9.2 | — |
| ~~7~~ | ✅ BE | la guida dei legami della fattura e dei passaggi (2026-12-27); quella dello SDI è parte dello sviluppo SDI | §7 | — |

**Decisioni aperte di Tid:** nessuna. D-RF-8 e D-RF-9 sono in §8, D-RF-10 in §2.

> **Origine:** la chiusura di
> [brief-db-be-correzione-fattura-numerata](brief-db-be-correzione-fattura-numerata.md), che portava anche
> i residui di [brief-db-fattura-numerata-non-inviata](brief-db-fattura-numerata-non-inviata.md) (qui
> «brief del recupero»).
> **Brief vicini verificati** (2026-12-26): nessuno in `work-in-progress/` tratta il recupero dei numeri, la correzione o le
> fatture uscite dal lotto. Ciò che è dello sviluppo SDI non sta qui: è nel §7.19 del brief della correzione.
> **Guide verificate** (2026-12-26, riga 1): [fatturazione](../../../guide/fatturazione.md) era indietro, non diceva che cosa fa
> «escludi dal giro» su una fattura recuperata e già stampata: aggiornata.
> [cruscotti-fatturazione](../../../guide/cruscotti-fatturazione.md) §7.6 coerente. Nessuna contraddetta.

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

Una bozza uscita dal lotto dopo un recupero resta in archivio: vuota, senza numero, coi suoi PDF superati (brief del recupero, §13.8).
La sua scheda lo dice in testa, ma nella lista delle fatture sembra una bozza qualunque.

**✅ D-RF-10 (Tid, 2026-12-27): si vedono, e nessuno le chiude.** Sono la traccia di un documento che può essere già uscito, non un lavoro
da finire. La lista delle fatture le nasconde di norma e un filtro le mostra, con un segno loro. Scartato: uno stato finale con un gesto
dell'operatore, che aggiunge uno stato e un verbo per un documento vuoto.

### 2.1 Il lato DB (✅ 2026-12-27, applicato)

* [x] `20_code/vendite/20261227-19`: `vendite.vw_fatture_lista` porta in coda **`uscita_dal_lotto`**, mai NULL. Vera quando valgono
  **tutte**: senza numero, senza righe, fuori da ogni lotto, e presente in `vendite.recuperi_numeri_fatture`. Una fattura recuperata e
  ancora nel suo lotto non lo è: si rigenera.
* [x] **La sede unica è la vista**, non una funzione: chiamata dalla lista, una funzione rifarebbe il perimetro a ogni riga
  (`linee-guida-sql` §13.2). La scheda della fattura legge la stessa colonna (§2.2).
* [x] Seed: `ui.lista_colonna` id 1316, lista 48, «Uscita dal lotto», gruppo Stato; nel preset standard è **spenta**, perché con le testate
  nascoste direbbe «No» su ogni riga. Non è ordinabile né filtrabile dalla colonna: il filtro è quello del §2.2. Si esporta.
* [x] pgTAP, un caso per ogni condizione che manca: `vendite/test-annulla-lotto-dopo-recupero-v1` da 24 a 27 (uscita dal lotto; ancora nel
  lotto; con una riga; con un numero) e `vendite/test-vw-fatture-lista` da 11 a 12 (bozza mai recuperata).
* [x] La guida [fatturazione](../../../guide/fatturazione.md), «La testata che la rigenerazione non ritrova». Era indietro, non contraddetta.
  `audit-e-tracciabilita` e `automazione-db` nominano la sola tabella dei recuperi, che non cambia: coerenti.
* [x] Apply di `20261227-19` e dei due CSV, pgTAP verdi, doc rigenerata (Tid, 2026-12-27).

**Provato** con `scripts/prova_changeset.py`, sullo scratch, in transazione annullata e da proprietario: 12 su 12 e 27 su 27; verdi anche
`test-colonne-lineage-liste`, `test-rls-viste-security-invoker` e `test-comment-al-presente`. Le due righe di seed sono provate con un
`INSERT` equivalente, non col caricatore di Liquibase.

### 2.2 Il lato BE/FE (✅ 2026-12-27)

* [x] `FattureRepository`: di norma `NOT v.uscita_dal_lotto`; `?uscite_dal_lotto=true` le mostra. L'export segue lo stesso filtro. Le
  condizioni stanno in una sede sola, `_condizioni_lista`, che serve la pagina e il conteggio.
* [x] **In più rispetto alla richiesta**: la risposta porta `uscite_dal_lotto_count`, quante ne nasconde a parità degli altri filtri. Lo
  chiede il building block `FiltroToggle` per ogni interruttore che allarga una lista: senza numero, «nessuna» e «tre nascoste» si leggono
  uguali. È la forma dei lotti annullati (`conta_con_perimetro`).
* [x] La lista: l'interruttore «Mostra uscite dal lotto (N)» e il `Tag` accanto a quello di `in_correzione`. Acceso non conta come filtro
  attivo, perché allarga; un collegamento da soggetti o clienti lo spegne, come gli altri filtri.
* [x] `it.json` e `en.json`: l'etichetta della colonna e i due testi dell'interruttore. `check_i18n_keys` è verde.
* [x] `VenditeRepository.get_fattura_uscita_dal_lotto` legge `v.uscita_dal_lotto`: le tre condizioni ricopiate non ci sono più.
* [x] I test, le due pagine API (lista e dettaglio) e la guida [fatturazione](../../../guide/fatturazione.md), che non parlava del filtro.

**Provato** sul database vero (`test_recupero_numeri_db`): recuperata e ancora nel lotto si vede; tolta dal lotto è nascosta e contata, il
conteggio segue gli altri filtri, l'interruttore la mostra col segno e la scheda dice il numero che portava. Con le sostituzioni: la view,
l'export e lo store. **Non provato**: il giro a video.

## 3. Una rifinitura del frontend

* [x] (2026-12-27) Il messaggio di «togli la fattura» si compone in `useLottoAzioni.testoEliminazioneFattura`, accanto agli altri
  esiti del lotto, e lo spec ne prova i tre casi.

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
e il prezzo unitario non ha un tetto. Le righe a 2 decimali (§4.3) e il riporto (§4.4) sono decisi, e il plafond coi prezzi alti si corregge col prezzo (D-RF-7, §4.11).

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

* [x] (2026-12-26) `vendite.trgfn_fatture_righe_importo`: 2 decimali e `HALF_UP`, senza leggere la configurazione. Cade anche il suo
  `E_CONFIG_MANCANTE` sulla fattura senza utility: la garanzia ritirata va censita.
* [x] (2026-12-27, §9) `vendite.fn_parametri_importo_riga`: non ha più ragione di esistere. ⚠️ La legge anche il backend: si toglie **dopo** di lui.
* [x] (2026-12-27, §9) `vendite.articolo_regole_fatturazione`: `arrotondamento_importi_dec` e `metodo_arrotondamento_importi` restano senza
  lettori, e così nell'ombra di `storico`. Le due colonne delle **quantità** non cambiano.
* [x] (2026-12-26) pgTAP: `vendite/test-parametri-importo-utility-v1`, `vendite/test-articolo-regole-fatturazione`,
  `anagrafiche/test-consuma-plafond-titolo-iva-righe-v1`. Un caso nuovo: emittente a 0 decimali, riga ai centesimi, totale intero.
* [x] (2026-12-26) Guide: [fatturazione](../../../guide/fatturazione.md), la tabella «Due arrotondamenti diversi» e il paragrafo prima; le pagine
  `manual/` che nominano la funzione.

**Lato BE, dopo il primo punto del DB**

* [x] `backend/apps/vendite/db/pipeline_repository.py` (`_GROUP_ATTIVITA_SELECT` e `GroupAttivitaInput`),
  `backend/apps/vendite/types.py`, `backend/apps/vendite/services/fatture_righe_service.py`: via i due parametri d'importo.
* [x] `backend/apps/vendite/tests/db/test_group_attivita_parametri_importo_db.py`: prova la regola revocata.
* [x] `backend/apps/vendite/tests/db/test_plafond_ricalcolo_db.py`: il caso a 0 decimali può usare una capienza coi centesimi.

### 4.4 D-RF-2: il riporto dell'arrotondamento si conteggia correttamente (Tid, 2026-12-26)

⚠️ Il piano di questa sezione è corretto e completato da §4.6.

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

* [x] (2026-12-26) `vendite.fn_ricalcola_totali_fattura`: precedente = −(saldo al netto del **proprio** contributo), e il proprio contributo è
  `precedente + attuale`, non più il solo `attuale` (tocca D-N pezzo 2).
* [x] (2026-12-26) `vendite.fn_svuota_fatture_by_ids`: lo storno alla cancellazione toglie lo stesso contributo (D-N pezzo 3).
* [x] (2026-12-26) Gli altri lettori da censire: `vendite.fn_fattura_incoerenze`, `vendite.fn_fatture_legami`. L'identità della testata
  (documento + fondi + precedente + attuale = a pagare) non cambia.
* [x] (2026-12-26) pgTAP: `vendite/test-arrotondamento-ambito-idempotenza-v1` (il 5 dice «saldo = attuale»: con una fattura sola resta vero),
  `vendite/test-fatture-arrotondamenti-scope`. Un caso nuovo: più fatture di fila, e lo scarto totale non supera mai mezza unità.
* [x] (2026-12-26) La pagina di `vendite.fatture_arrotondamenti_scope`, che non nomina nemmeno termine e modalità nella chiave, e quella del
  ricalcolo.
* Le testate già scritte non si ricalcolano. ⚠️ I saldi d'ambito sì: §4.6 punto 3.

**Lato BE/FE**

* [x] `test_plafond_ricalcolo_db.py`, `test_fondo_e_arrotondamento`: il saldo atteso diventa la somma di precedente più attuale.
* ⚠️ Stampa e drawer leggono solo l'attuale, non i due importi: superato da §4.8.

### 4.5 La precisione a monte resta (Tid, 2026-12-26)

Commesse e attività fatturabili tengono quantità e prezzi con più decimali (la quantità fino a 6): serve a gas, energia e simili.
L'importo va ai 2 decimali **solo in fattura**, sulla riga già aggregata. D-RF-1 non tocca questa parte: ⛔ non si arrotonda
l'importo della singola attività prima di aggregare. Oggi non c'è niente da fare.

### 4.6 Analisi critica del piano, prima di scrivere (2026-12-26)

La formula di §4.4 è giusta: il saldo resta la somma di «chiesto meno dovuto». Il piano ha sei punti da correggere. Le prove di
questa sezione sono simulazioni fuori dal database e lettura dei corpi delle funzioni; quelle sul database stanno in §4.7.

| # | Classe | Che cosa manca | Che cosa si fa |
| --- | --- | --- | --- |
| 1 | A | **Due sessioni si perdono il saldo.** `vendite.fn_get_arrotondamento_scope` legge senza lucchetto e `vendite.fn_set_arrotondamento_scope` scrive il valore assoluto. Due fatture dello stesso ambito ricalcolate insieme leggono lo stesso saldo, e l'ultima cancella il contributo dell'altra. Succede già oggi. §5 non l'ha provato | il ricalcolo blocca la riga d'ambito prima di leggerla (la crea a zero se manca), dopo il lucchetto sulla fattura |
| 2 | A | **Il riporto può portare sotto zero una fattura piccola.** Con `UP` a 0 decimali: 0,87 poi 0,07, la seconda chiede **−1**. Con `HALF_UP` succede sul ricalcolo: 0,20, che chiedeva 0, passa a −1 | ammesso sul solo totale a pagare (D-RF-3) |
| 3 | A | **I saldi scritti con la regola vecchia non si leggono con la nuova.** Il saldo contiene solo l'attuale, il ricalcolo e lo storno ne toglierebbero precedente più attuale | un changeSet rifà ogni saldo d'ambito come somma di precedente più attuale delle sue fatture. Le testate non si toccano |
| 4 | A | **Lo storno salta le fatture con attuale zero.** `vendite.fn_svuota_fatture_by_ids` filtra `arrotondamento_attuale <> 0`, ma il contributo può venire dal solo precedente (saldo −0,30 e fattura da 0,70: attuale 0, contributo +0,30) | il filtro e la quota diventano precedente più attuale. Lo stesso in `vendite.fn_fatture_legami`, ramo `ARROTONDAMENTO`, e la descrizione in `tipi_legami_fattura.csv` |
| 5 | A | **Nessuno mostra il precedente.** §4.4 dice che stampa e drawer leggono i due importi: leggono solo l'attuale. Con un riporto il conto non torna: 10,30, arrotondamento +0,40, da pagare 11 | D-RF-4 |
| 6 | C | «Lo scarto non supera mai mezza unità» vale per `HALF_UP` e `HALF_DOWN`. Con `UP` e `DOWN` resta sotto **una** unità | il pgTAP nuovo prova i quattro metodi, ognuno col suo limite |

**Che cosa regge**

* Ricalcolare una fattura quando ne esistono di successive non sposta il suo totale, tranne con importi sotto l'unità (D-RF-3).
  ⚠️ Può cambiare la coppia precedente/attuale: il precedente diventa «tutto ciò che hanno lasciato le altre», non «quelle prima». Succede già oggi.
* L'identità della testata, quindi la condizione 4 di `vendite.fn_fattura_incoerenze`, non cambia.
* D-RF-1 non lascia scoperta la fattura senza utility: `E_CONFIG_MANCANTE` resta nel ricalcolo dei totali. Cambia il momento,
  dalla scrittura della riga al ricalcolo.
* La correzione di una fattura cambia termine e modalità dopo lo svuotamento, che ha già stornato e azzerato i due importi: il
  contributo non resta nell'ambito vecchio.

**Rischio che resta, uguale a oggi**: due lotti che toccano gli stessi due ambiti in ordine opposto possono fermarsi a vicenda.
PostgreSQL ne annulla uno, senza importi sbagliati.

**Le tre scelte (✅ Tid, 2026-12-26)**

* **D-RF-3**: il segno può cambiare, ma **solo sul totale a pagare**. Il totale della fattura non lo tocca nessun riporto. ⛔ Scartata
  la proposta di fermare il totale a pagare a zero: una fattura da 0,07 dopo una da 0,87, con `UP` a 0 decimali, chiede −1, e il
  piano rate è quello di un credito. Conseguenza accettata: con importi sotto l'unità, il ricalcolo di una fattura che ne ha di
  successive può spostare il suo totale a pagare. Il saldo dell'ambito resta giusto.
* **D-RF-4**: una voce sola, «Arrotondamento», pari a precedente più attuale: è la differenza fra documento più fondi e totale a
  pagare. La fanno BE e FE (§4.8).
* **D-RF-5**: le due colonne d'importo di `vendite.articolo_regole_fatturazione` si tolgono, anche dall'ombra di `storico`,
  insieme a `vendite.fn_parametri_importo_riga` e dopo il BE (§4.9).

**Ordine**

1. DB, primo giro: riga a 2 decimali, lucchetto, formula, storno, legami, saldi rifatti, pgTAP, guida e pagine `manual/`. Il BE
   continua a funzionare: legge ancora la funzione, e l'importo di riga lo scrive il trigger.
2. BE/FE: via i due parametri d'importo, la voce «Arrotondamento», i test di §4.3 e §4.4.
3. DB, secondo giro: via `vendite.fn_parametri_importo_riga` e, con D-RF-5, le due colonne.

**Guide** (2026-12-26, tutte aggiornate o rilette): [fatturazione](../../../guide/fatturazione.md) è contraddetta sull'importo di riga: è il cambio di modello già
deciso con D-RF-1, aggiornata. [emittenti-fiscali](../../../guide/emittenti-fiscali.md) era indietro (i parametri valgono sul totale a
pagare), aggiornata. [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md) e
[architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) nominano solo la funzione dei
totali: coerenti.

### 4.7 Il primo giro DB (✅ scritto il 2026-12-26, applicato il 2026-12-27)

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/vendite/20261226-89` | nasce `vendite.fn_contributo_arrotondamento`: precedente più attuale, la sede unica dei quattro punti che la usano |
| `20_code/vendite/20261226-90` | la riga sempre a 2 decimali `HALF_UP`; il COMMENT di `vendite.fn_parametri_importo_riga` dice «in ritiro», e quelli di sette colonne (importo di riga, parametri dell'articolo, dell'utility e dell'azienda) dicono la regola nuova |
| `20_code/vendite/20261226-91` | il riporto che compensa, e il lucchetto sulla riga d'ambito prima di leggerla; i COMMENT dei due arrotondamenti di testata e del saldo |
| `20_code/vendite/20261226-92` | lo storno toglie il contributo intero, e le fatture si bloccano prima |
| `20_code/vendite/20261226-93` | il legame `ARROTONDAMENTO` segue il contributo |
| `00_schema/vendite/20261226-94` | i saldi d'ambito rifatti dalle fatture (solo DML) |
| `80_data/sql/vendite/tipi_legami_fattura.csv` | la frase del tipo `ARROTONDAMENTO` |

**Garanzie ritirate**: la scrittura di una riga rifiutava la fattura senza utility (`E_CONFIG_MANCANTE`). Lettori lato DB: il solo
ricalcolo dei totali dipende dall'utility, e la controlla da sé con lo stesso codice.

**Provato**

* `scripts/prova_changeset.py` sullo scratch, da proprietario, in transazione annullata: il test nuovo
  `vendite/test-arrotondamento-riporto-v1` 12 su 12; `vendite/test-arrotondamento-ambito-idempotenza-v1` 13 su 13;
  `vendite/test-parametri-importo-utility-v1` 24 su 24; `anagrafiche/test-consuma-plafond-titolo-iva-righe-v1` 22 su 22. Tutti rossi
  senza i changeSet.
* 181 pgTAP che nominano gli oggetti toccati, col runner vero (come applicazione), su due copie usa-e-getta dello scratch, senza
  e con i changeSet: nessuna regressione. Tre rossi uguali nelle due copie, su dati che lo scratch non ha:
  `config/test-soglia-congelamento-sede-unica`, `vendite/test-af-emit-batch-marchio-v1`, `vendite/test-guard-congelamento-fusione-v1`.
* Due sessioni vere sulla stessa copia, da proprietario. In tutti i casi la seconda ha aspettato la prima.

| Gara | Prima dei changeSet | Dopo |
| --- | --- | --- |
| ricalcolo contro ricalcolo, due fatture dello stesso ambito | saldo −0,30, contributi −0,60: uno è perso | saldo 0,40, contributi 0,40 |
| ricalcolo con importo nuovo contro svuotamento della stessa fattura | saldo −0,15, contributi −0,30 | saldo −0,30, contributi −0,30 |

* Il ricalcolo dei saldi: un saldo guastato a mano torna giusto, e una seconda corsa tocca zero righe.

**`/verifica-db`** (2026-12-27): corpi uguali al vivo salvo le modifiche dichiarate, nessun difetto di calcolo. Mancavano i COMMENT
delle colonne, che descrivevano ancora la regola revocata, e tre pagine `manual/`: corretti. Completati gli elenchi di §4.8 e §4.9.
Note di dominio: `_iscrizione` e `_emittente-del-billing-account` nominano la tabella dei parametri per altro, coerenti.

**Applicato** (Tid, 2026-12-27): changeSet e CSV, pgTAP verdi, doc rigenerata.

**Non provato**: il giro del backend.

**All'apply**: su dbdev un ambito ha un saldo diverso da zero e nessuna fattura con arrotondamento (misura del 2026-12-26): il
`-94` lo ha riportato a zero.

### 4.8 La richiesta al BE/FE (✅ 2026-12-27)

**Com'è venuta**: `get_fattura_testata` porta `arrotondamento`, precedente più attuale, **al posto** di `arrotondamento_attuale`,
che non aveva altri lettori. La chiave del contesto di stampa resta `totali.arrotondamento`. Nel drawer la voce sta fra i due totali.

**Garanzia ritirata**: il gruppo delle attività non rifiuta più quella senza utility risolta (`E_CONFIG_MANCANTE`). Non ne dipende
nessuno: senza emittente si ferma la risoluzione dell'IVA, e l'utility la controlla il ricalcolo dei totali (§4.7).

**Censimento di `totale_a_pagare`**: nel backend solo proiezioni e ordinamenti, nessun confronto col segno. In `pagamenti` il verso
di una rata si legge già dal segno del suo importo, non dalla natura del documento (`etichette.js`, `rataACreditoDelCliente`). Niente
da adeguare.

**Provato**: sul database vero `test_plafond_ricalcolo_db` (10 test; a 0 decimali con capienza 1400,64 e riporto non zero, più la
testata letta dal repository e le due letture del gruppo a confronto) e `test_correzione_fattura_db`; i moduli Django che leggono
la testata o il gruppo; gli spec toccati, eslint, chiavi i18n e mypy. **Non provato**: il giro a video.

**Revisione** (2026-12-27): le due etichette corrette erano quelle del pannello di configurazione (`config_panel.campi`). La scheda
dove si scrivono i parametri **dell'azienda** (`EmittenteFiscaleUtilitiesTab.vue`, colonne «Dec.» e «Metodo») non diceva su che
cosa valgono: ora lo dice il suggerimento delle due intestazioni.

La richiesta di partenza:

Sostituisce le liste «Lato BE» di §4.3 e «Lato BE/FE» di §4.4.

* [x] ⚠️ **Da riguardare all'apply**: `test_plafond_ricalcolo_db.py`, `test_fondo_e_arrotondamento`. Il saldo atteso diventa la
  somma di precedente più attuale, e a 0 decimali le righe restano ai centesimi: il caso può usare una capienza coi centesimi.
* [x] `test_group_attivita_parametri_importo_db.py` si toglie coi due parametri. Dall'apply **resta verde**, perché la funzione
  che legge c'è ancora: non dice niente sull'importo di riga.
* [x] Via i due parametri d'importo dal gruppo delle attività: `pipeline_repository.py` (`_GROUP_ATTIVITA_SELECT`,
  `GroupAttivitaInput`), `types.py`, `fatture_righe_service.py`, col loro errore «Parametri di arrotondamento dell'importo non risolti».
  ⛔ I due delle **quantità** restano.
* [x] La voce «Arrotondamento» (D-RF-4): `vendite_repository.py` legge
  `vendite.fn_contributo_arrotondamento(f.arrotondamento_precedente, f.arrotondamento_attuale)`; la usano il contesto di stampa
  (`fattura_document_context_builder.py`, `totali.arrotondamento`) e `FatturaDrawer.vue`, che la mostra quando non è zero. Non si
  somma in Python né in Vue. ⚠️ Il drawer oggi la nasconde se il solo attuale è zero.
* [x] Il commento di `FatturaDrawer.vue` dice che `totale_doc` include bollo e arrotondamento: l'arrotondamento non c'è, sta fra
  `totale_doc` e `totale_a_pagare`. La voce va mostrata fra i due.
* [x] Le etichette dei parametri dell'azienda per l'utility (`it.json`, `en.json`: «Decimali degli importi», «Arrotondamento degli
  importi»): valgono sul **totale a pagare**.
* [x] `docs/it/backend/vendite/manual/api_fattura_dettaglio.md`, `docs/it/backend/anagrafiche/manual/api_emittenti_fiscali.md`,
  `docs/it/backend/vendite/manual/fn_group_attivita_fatturabili.md` (le «regole di arrotondamento» del gruppo: restano le quantità).
* [x] `backend/apps/vendite/tests/services/test_fattura_document_context_builder.py`: la fixture porta il solo attuale.
* [x] Censire i lettori di `vendite.fatture.totale_a_pagare` che contano su «una fattura non nota di credito chiede sempre un
  importo positivo»: col riporto può essere negativo anche senza fondi.

### 4.9 Il secondo giro DB, dopo il BE

* [x] (2026-12-27, §9) `DROP` di `vendite.fn_parametri_importo_riga`, coi test 21-24 di `vendite/test-parametri-importo-utility-v1` e le sue pagine.
* [x] (2026-12-27, §9) ⚠️ L'ombra non ha queste colonne: §8.4. Via `arrotondamento_importi_dec` e `metodo_arrotondamento_importi` da `vendite.articolo_regole_fatturazione` e dall'ombra di
  `storico`, col test 5 di `vendite/test-articolo-regole-fatturazione`. Prima si cerca nelle fasi `80_data` e `90_end` chi le
  nomina (`80_data/changelog/20260721-10`).
* [x] (2026-12-27, §9) Due fixture scrivono quelle colonne per provare che non contano, e vanno adattate prima del `DROP`: il test 11 di
  `vendite/test-parametri-importo-utility-v1` e il 22 di `anagrafiche/test-consuma-plafond-titolo-iva-righe-v1`.

### 4.10 Il modello standard della fattura non spiega il totale a pagare (trovato il 2026-12-27)

Il modello di seed `STANDARD` della fattura (`80_data/changelog/20261020-18`, poi `20261028-01` e `20261208-59`) stampa imponibile,
sconto, IVA e totale documento. **Non stampa né l'arrotondamento né il totale a pagare**, che il contesto gli dà già
(`totali.arrotondamento`, `totali.a_pagare`). Le rate invece seguono il totale a pagare: con un arrotondamento o un fondo, la loro
somma non è il totale stampato, e il cliente non legge perché. D-RF-4 chiede la voce in stampa: per il modello standard è un seed
del database.

* [x] (2026-12-27, §9) **DB, deciso (Tid, 2026-12-27)**: le due voci nel modello standard, «Arrotondamento» quando non è zero e «Totale a pagare» quando
  è diverso dal totale documento. ⚠️ Nel contesto gli importi sono **testi già formattati** (`"0,00"`), non numeri. ⚠️ Anche i **fondi** separano i due totali, e il contesto di stampa non li porta: per dirli serve prima il BE.
* [x] (2026-12-27, §9) **DB, deciso (Tid, 2026-12-27)**: nella stessa revisione del modello si toglie la voce **sconto**, che stampa sempre «-».
  `vendite.fatture` non ha uno sconto di testata, e `totali.sconto` è sempre vuoto. Lo sconto di riga resta.
* [x] (2026-12-27, §9.2) ⚠️ È una forma nuova dei dati: §8.2. **BE, dopo il DB**: via `totali.sconto` da `fattura_document_context_builder.py`. ⛔ Non prima: il motore rifiuta una chiave
  mancante, e la stampa si fermerebbe. Prima si cerca chi la legge ancora fra le versioni di modello in uso, comprese quelle
  personalizzate delle aziende.

### 4.11 D-RF-7: coi prezzi alti si corregge il prezzo della parte (Tid, 2026-12-27)

Chiude il difetto a) di §4.2. La quantità ha 6 decimali e da circa 10.000 di prezzo unitario non sa dire un centesimo. **Tid ha scelto di
correggere il prezzo, così l'importo calcolato è la quota esatta.** Scartate: ridurre la quota coperta (lascia plafond inutilizzato), più
decimali alla quantità (sposta solo la soglia), l'importo scritto a mano (rompe `qta × prezzo`).

Esempio: 10 pezzi da 250.000, coperti 1.000.000,01. Esce 4 × 250.000,0025 al titolo e 6 × 249.999,998333 all'ordinaria.

**Lato BE (✅ 2026-12-27)**, `plafond_fattura_service.py`, `_dividi`

* [x] Il prezzo resta quello della riga finché la quantità basta. Se no si corregge la sola parte che non torna. Con decine di migliaia di
  pezzi si prova la quantità vicina, un milionesimo alla volta. Se niente torna il giro si ferma senza scrivere.
* [x] Ogni parte si verifica prima di scriverla: coperta e scoperta ricalcolano il loro importo, e le quantità sommano la riga.
* [x] ⚠️ **La correzione non è sempre di frazioni di centesimo.** Con una quota piccola cresce: 100,01 coperti su un pezzo da 250.000 danno
  0,0004 × 250.025. Per questo la riga conserva in `meta.prezzo_unitario_concordato` il prezzo di prima, e la nota di credito legge
  quello: rende anche i pezzi dell'altra parte, e su 10 pezzi il prezzo corretto darebbe 250 euro di troppo.

**Provato**: `test_plafond_ricalcolo_db` sul database vero (prezzo alto, kit, secondo giro, numerazione, prezzo letto dalla nota di credito)
e i casi di `PlafondPrezzoTests` (sconto, riga negativa, un centesimo coperto o scoperto, 20.000 pezzi). **Non provato**: un reso intero,
dalla merce alla nota di credito.

**Lato DB**

⚠️ Corretto da §8.1: la nota di credito di una riga spezzata non esce giusta, e il prezzo viene dopo.

* [x] (2026-12-27, §9) `vendite.fn_accredita_riga_reso` copia `fatture_righe.prezzo_unitario` sull'attività di rettifica (N-1). Deve copiare
  `COALESCE((fr.meta->>'prezzo_unitario_concordato')::numeric, fr.prezzo_unitario)`. La nota di credito esce già giusta, perché il
  prezzo lo decide il backend: fino ad allora è l'attività di commessa a portare il prezzo corretto. Un pgTAP col reso di una riga spezzata.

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

## 6. Le risposte fiscali (✅ portate da Tid il 2026-12-27)

Chiudono le conferme lasciate aperte da D-4 (brief del recupero, §3).

| # | Domanda | Risposta | Il programma |
| --- | --- | --- | --- |
| 1 | la scartata si rimanda con lo stesso numero e la stessa data, entro cinque giorni | sì. Oltre il termine c'è la sanzione, e non si può fare diversamente | resta un avviso: è dello sviluppo SDI |
| 2 | il numero mai trasmesso si riusa | sì. ⚠️ **Se la fattura è stata consegnata al cliente**, prima ci si assicura che abbia eliminato la copia; se non è possibile, **non si rinumera** | **da adeguare**, §6.1 |
| 3 | la fattura rinumerata tiene la sua data, e fuori termine si avvisa | sì | com'è |
| 4 | se la data non è più ammessa si sceglie fra la precedente e la successiva del registro | sì | com'è |
| 5 | il plafond della scartata si annulla e si ricalcola sulla fattura corretta | sì (S-7) | com'è |
| 6 | la scartata si corregge anche se il cliente ha già una successiva | nessuna controindicazione | com'è |

### 6.1 D-RF-6: la copia uscita, da avviso a conferma obbligatoria (Tid, 2026-12-27)

Oggi il recupero **avvisa e non ferma** (S-6 e P-4, 2026-12-23): `pdf_uscito` conta i PDF scaricati o spediti per mail, e l'operatore
può proseguire senza dichiarare niente. La risposta 2 **corregge S-6 e P-4**: con una copia dal cliente il recupero chiede una
dichiarazione, e senza non si fa.

Il programma sa che il PDF è uscito dal sistema, non se è arrivato al cliente: lo sa l'operatore. Quindi è una
conferma esplicita, non un divieto. ✅ Forma decisa da Tid il 2026-12-27.

* [x] (2026-12-27, §9) **DB**: `vendite.fn_recupera_numeri_fatture` riceve la dichiarazione «nessun cliente ha più una
  copia: non è stata consegnata, oppure è stata eliminata». Se l'insieme ha `pdf_uscito` e la dichiarazione manca, rifiuta con un codice
  suo. La dichiarazione resta nella traccia del recupero, con chi l'ha fatta.
* [x] (2026-12-27, §9.2) **BE/FE**, dopo il DB: il campo nel payload e la casella in `RecuperoNumeriDialog.vue`, solo quando c'è l'avviso; policy e ripiego
  del codice nuovo; il testo di `recupero_avviso.pdf_uscito`.
* [x] (2026-12-27, §9) La guida [fatturazione](../../../guide/fatturazione.md), «Che cosa avvisa e non ferma», nel giro DB.

## 7. Due guide

* [x] (2026-12-27) La guida dei legami della fattura e dei passaggi fra documenti:
  [legami-della-fattura](../../../guide/legami-della-fattura.md). In `fatturazione` resta il paragrafo breve, col rimando.
* La guida dello SDI (T-4) si scrive con lo sviluppo dell'invio (parte dello sviluppo SDI; Tid, 2026-12-27): oggi le regole stanno in
  `fatturazione`.

## 8. Analisi critica del giro DB, prima di scrivere (2026-12-27)

Fatta leggendo i corpi delle funzioni (doc auto-generata), i seed e il backend. **Niente è stato provato sul database.**

### 8.1 Il reso di una riga spezzata dal plafond è sbagliato, non solo nel prezzo (classe A)

Vale per ogni riga spezzata, non solo coi prezzi alti, e c'era già prima di D-RF-7. L'attività fatturabile resta legata alla sola
**capofila**: la spezzatura le toglie quantità e crea la parte all'ordinaria, ma nessuno lega l'attività alla parte.
`vendite.fn_accredita_riga_reso` prende la quantità dall'attività (tutti i pezzi) e rettifica la capofila. Con 10 pezzi, 4 al titolo e 6
al 22%:

| Reso | Che cosa succede |
| --- | --- |
| fino a 4 pezzi | la nota esce tutta con l'IVA del titolo: nessuna quota al 22%, e il plafond torna tutto |
| da 5 a 10 pezzi | rifiutato: `vendite.trgfn_resi_accrediti_guard` confronta coi 4 della capofila (`E_RESO_ACCREDITO_SUPERA_RIGA_FATTURA`). Il reso intero non si accredita |

Quindi §4.11 («la nota di credito esce già giusta») vale per il prezzo, non per la nota. Il test del backend non lo vede: legge il prezzo di
una rettifica costruita a mano e non passa dal reso.

* ✅ **D-RF-8 (Tid, 2026-12-27)**: un reso parziale si divide fra le parti **in proporzione**, con la stessa frazione della fattura. I pezzi
  non si distinguono, e un kit resta coerente perché i componenti hanno già la stessa frazione. Scartate: prima la parte all'ordinaria,
  prima quella al titolo. Resta consigliata la conferma del commercialista; non ferma il lavoro.
* Il lavoro: una rettifica per ogni parte, ognuna con la sua riga di fattura, la sua IVA e il suo tetto. La chiave `#RET:` oggi dà un segmento
  per componente, e due parti dello stesso componente si scontrerebbero.
* Il prezzo si decide dopo. Una parte resa per intero deve rendere il suo importo esatto, cioè il prezzo **corretto**; il concordato serve
  solo se è resa in parte. Il `COALESCE` di §4.11 da solo sbaglierebbe di un centesimo il primo caso.
* Il `COALESCE` esiste già nel backend (`_GROUP_ATTIVITA_SELECT`): la seconda copia chiede una funzione DB letta da tutti e due, come
  `vendite.fn_contributo_arrotondamento`.
* Censimento chiuso: fuori da qui il prezzo di `fatture_righe` lo leggono, lato DB, solo il trigger dell'importo, le due viste delle righe e
  una fixture.

### 8.2 Togliere `totali.sconto` è una forma nuova dei dati (classe B)

Il builder è alla forma 7, e togliere o aggiungere una chiave è sempre stata una forma nuova (6 e 7). Con la forma 8 il motore rifiuta ogni
modello alla 7 (`E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`). Il piano di §4.10 (DB alla 7, poi BE) chiede quindi **due** revisioni del modello
standard. In più la 4d da sola lascia senza spiegazione il caso dei fondi: il cliente legge due totali diversi e nessun motivo.

* ✅ **D-RF-9 (Tid, 2026-12-27)**: **un salto solo alla forma 8**. Il DB pubblica una versione senza sconto, con «Fondi», «Arrotondamento» e
  «Totale a pagare»; il BE porta insieme `CONTEXT_VERSION = 8`, `totali.fondi` e via `totali.sconto`. Fra i due passi la fattura standard non
  si stampa (409, nessun PDF sbagliato), come il 2026-12-09.
* Le copie degli emittenti alla forma 7 smettono di stampare: serve uno script una tantum, come `sql-una-tantum-copie-note-di-stampa.sql`.
* Le voci si mostrano se almeno una fra fondi e arrotondamento non è zero, non se i due totali sono diversi: possono compensarsi.
* pgTAP da rivedere: `documenti/test-template-standard-fattura-forma-6-v1`, `documenti/test-template-standard-note-di-stampa-v1`. Da
  aggiornare la pagina `template_fattura_contratto.md`.

### 8.3 La dichiarazione nel recupero (§6.1): si può fare, con cinque precisazioni

* Il parametro va in coda con `DEFAULT false`, con `DROP` e `CREATE`. Il backend chiama coi sei argomenti e continua a funzionare, ma fino
  alla casella ogni recupero con un PDF uscito è rifiutato.
* Il test 2 di `vendite/test-recupera-numeri-fatture-v1` cerca la firma esatta: va aggiornato. Nessun changeSet di `90_end` la nomina.
* `PDF_USCITO` conta anche le stampe già superate da un **recupero precedente**, che portano un numero già liberato: l'operatore
  dichiarerebbe due volte la stessa copia. Si escludono quelle; restano quelle superate da una **correzione**, che portano ancora il numero.
  ⚠️ Precisato dalla verifica (§9.1): la stampa corretta **e poi** recuperata non conta più.
* La traccia (`vendite.recuperi_numeri`) è di sola aggiunta: serve una colonna booleana con default `false`, vera solo se la dichiarazione era
  richiesta. Niente `CHECK` contro gli avvisi: i recuperi già fatti non la portano. Chi dichiara è già in `auth_user_id`.
* Il PDF può uscire fra la domanda e la conferma: al codice nuovo il frontend rilegge la domanda e mostra la casella. Va nella richiesta al FE.

La frase «un avviso non ferma» sta anche nel COMMENT e nella pagina di `script.fn_check_fatture_recupero_avvisi`: si aggiornano insieme.

### 8.4 Il ritiro della funzione e delle colonne (§4.9): si può fare

* `storico.articolo_regole_fatturazione` **non ha** le due colonne: conserva la riga in `snapshot` (jsonb). Lì non c'è niente da togliere.
* Nessun lettore resta: il backend non chiama più la funzione, che è l'unico oggetto del DB a leggere le due colonne. Si toglie prima lei.
* In `80_data` il seed `20260721-10` carica il solo `articolo_id`, e nessun changeSet di `80_data` o `90_end` nomina le colonne: il `DROP`
  può stare in `00_schema`, con un numero dopo quello della funzione.
* Da aggiornare anche le pagine `manual/` di `emittenti_fiscali_utilities` e `fn_parametri_importo_utility`, che nominano la funzione.

### 8.5 Guide e ordine

**Guide** (`guide_coinvolte.py`): [fatturazione](../../../guide/fatturazione.md) contraddetta da §6.1, cambio già deciso (D-RF-6), si aggiorna nel
giro; [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md) non dice come si rende una riga spezzata: si completa con D-RF-8.

**Ordine proposto**: 4b-3 e 6b subito; poi 4d con 4e (forma 8); la 4c-2 per ultima, perché è la più grande e aspetta la risposta fiscale.

## 9. Il secondo giro DB (✅ scritto e applicato il 2026-12-27)

### 9.1 Che cosa si è applicato

* [x] (2026-12-27) Apply di `20261227-08 … -16` e dei due CSV, pgTAP verdi, doc rigenerata (Tid).
* [x] (2026-12-27) Lo script delle copie, dopo la forma 8 del backend (Tid).

| ChangeSet | Che cosa |
| --- | --- |
| `20_code/vendite/20261227-08` | via `vendite.fn_parametri_importo_riga` (4b-3) |
| `00_schema/vendite/20261227-09` | via le due colonne d'importo di `vendite.articolo_regole_fatturazione` (4b-3) |
| `00_schema/vendite/20261227-10` | `vendite.recuperi_numeri.dichiarata_nessuna_copia` (6b) |
| `20_code/script/20261227-11` | `PDF_USCITO` non conta le uscite di prima di un recupero della stessa fattura, lette dalla sua traccia (6b) |
| `20_code/vendite/20261227-12` | il recupero con un PDF uscito pretende la dichiarazione (6b) |
| `80_data/changelog/20261227-13` | lo standard della fattura in forma 8 (4d) |
| `20_code/vendite/20261227-14`, `-15` | il tetto del documento conta tutte le parti di una riga spezzata (4c-2) |
| `20_code/vendite/20261227-16` | il reso si divide fra le parti in proporzione, e il verbo decide il prezzo (4c-2) |
| `codici_errore.csv`, `messaggi_errore.csv` | `E_RECUPERO_COPIA_NON_DICHIARATA` |

**Un difetto in più, trovato e corretto nel `-16`** (classe B): il generatore fonde in una riga di fattura le attività uguali di più bolle, e il
verbo contava «già accreditato» per riga di fattura. Accreditata la prima bolla, il reso della seconda era rifiutato
(`E_ACCREDITO_QUOTA_NON_COPERTA`). Ora si conta per attività.

**Limite dichiarato**: su un kit la quota di ogni parte si arrotonda ai decimali che lasciano esatta la quantità dei componenti. Con un
coefficiente a 3 decimali la quota ne ha 3; con uno a 6 decimali si va al kit intero, e la proporzione è approssimata.

**Garanzie ritirate**: «ogni accredito di una riga di reso sta sulla capofila» e «un `#RET` per unità consumata». Lettori lato DB censiti:
`vendite.fn_resi_riga_accreditato_partita` (somma per `gruppo`: ogni parte ha il suo), `vendite.fn_af_merce_per_riga` (somma per
`#RET`), l'annullo dell'accredito e la sua capability (lavorano sull'insieme della riga di reso), la restituzione del plafond (legge il
movimento della riga rettificata: solo la capofila ne ha). Nessuno da adeguare.

**Provato** (`scripts/prova_changeset.py`, sullo scratch, da proprietario, in transazione annullata)

* Test nuovi: `vendite/test-accredita-riga-spezzata-plafond-v1` 11 su 11; `documenti/test-template-standard-fattura-forma-8-v1` 4 su 4.
  Cambiati: `vendite/test-recupera-numeri-fatture-v1` (31 test, tre nuovi), `vendite/test-parametri-importo-utility-v1` (20, tolti i
  quattro della funzione ritirata), `vendite/test-articolo-regole-fatturazione`, `anagrafiche/test-consuma-plafond-titolo-iva-righe-v1`,
  `documenti/test-template-standard-note-di-stampa-v1`.
* I pgTAP di resi, accrediti, partite di merce, lineage e modelli di stampa: nessuna regressione. Restano rossi solo da proprietario i tre
  delle porte del recupero (8-10) e i test di perimetro. `dbops/test-definer-senza-public-v1` è rosso nella sola prova: il `PUBLIC` lo
  toglie il loop dei grant al migrate.
* Il riquadro dei totali reso con Jinja in quattro casi: niente, solo fondi, solo arrotondamento, fondi e arrotondamento che si compensano.
* Lo script delle copie, su una copia costruita: una versione nuova, forma 8.

**`/verifica-db`** (2026-12-27): un difetto, corretto nel `-11` prima dell'apply. L'esclusione delle copie vecchie leggeva l'evento
`SUPERATO` del recupero, ma una stampa già superata da una **correzione** non ne prende un secondo: al recupero successivo la
dichiarazione sarebbe stata chiesta di nuovo per la stessa copia. Ora la legge da `vendite.recuperi_numeri_fatture`. Il caso è nel test
28 di `vendite/test-recupera-numeri-fatture-v1`, rosso prima della correzione. I corpi riscritti sono uguali al vivo, salvo le
modifiche dichiarate.

**Guide verificate** (2026-12-27, sugli oggetti del §9): `fatturazione` e `iva-risolutore-di-riga` aggiornate nel giro;
`audit-e-tracciabilita`, `automazione-db`, `documenti-e-stampe` e `storicizzazione-tabelle` coerenti.

**Non provato**: il database da zero, il giro del backend.

**Dopo la 4e**: su dbdev due copie di emittenti (modelli 77 e 2527, misura del 2026-12-27) sono alla forma 7, col riquadro dei totali uguale
allo standard. Le porta alla 8 `scripts/sql/una-tantum/2026/sql-una-tantum-copie-fattura-forma-8.sql`, **dopo** il riavvio del backend.

### 9.2 La richiesta al BE/FE

**La forma 8 della stampa (4e)**, per prima

* [x] (2026-12-27) `fattura_document_context_builder.py`: `CONTEXT_VERSION = 8`; `totali.fondi`, formattato come gli altri importi (`"0,00"` se non ce ne
  sono); via `totali.sconto`. La somma la fa il DB: `vendite.fn_get_totale_fondi_fattura`, da leggere in `get_fattura_testata`.
* [x] (2026-12-27) `docs/it/backend/vendite/manual/template_fattura_contratto.md` e i test del builder. Il campo della testata è
  `fondi_tot`, e arriva anche nel dettaglio della fattura. `test_plafond_ricalcolo_db` rende il modello standard vero su due fatture
  costruite con fondo e arrotondamento: le voci e il totale a pagare tornano.
* [x] (2026-12-27) Backend riavviato e script delle copie lanciato (Tid). Lo standard e i modelli 77 e 2527 stampano dalla forma 8, e
  nessuno legge più `totali.sconto`; `smoke-fatturazione-render-stampa` è verde.

**La dichiarazione nel recupero (6b)**

* [x] (2026-12-27) `recupero_numeri_repository.py` (`recupera`) e il payload: il settimo argomento, `p_dichiarata_nessuna_copia`.
* [x] (2026-12-27) `RecuperoNumeriDialog.vue`: la casella quando fra gli avvisi c'è `PDF_USCITO`, e la conferma spenta finché non è segnata.
  ⚠️ Il PDF può uscire fra la domanda e la conferma: su `E_RECUPERO_COPIA_NON_DICHIARATA` si rilegge la domanda e si mostra la casella.
  Il rifiuto nomina un campo (`dichiarata_nessuna_copia`), e il dialog non rileggeva dopo un rifiuto con un campo: ora l'eccezione vale
  per il solo motivo. La dichiarazione si azzera a ogni lettura dell'insieme: vale per ciò che l'operatore ha davanti.
* [x] (2026-12-27) Policy e testo di ripiego del codice nuovo (il file generato), e `recupero_avviso.pdf_uscito` in `it.json` e `en.json`.

**Il prezzo della nota di credito (4c-2)**

* [x] (2026-12-27) `_GROUP_ATTIVITA_SELECT`: su una rettifica il prezzo è quello dell'**attività** (`a.prezzo_unitario`), non più il
  `COALESCE` sul `meta` della riga. Lo decide il verbo: quello della riga se è resa per intero, il concordato se in parte. Il campo
  `rett_prezzo_unitario` è ritirato; sconto, IVA e periodo restano della riga rettificata.
  Verificato: il puntatore `fattura_riga_rettificata_id` lo scrive solo `vendite.fn_accredita_riga_reso` (il batch delle commesse e la
  porta degli oneri non lo passano), e il cambio di prezzo dal pannello della commessa si ferma sul guard della rettifica.
* [x] (2026-12-27) `test_plafond_ricalcolo_db.py`: al posto della rettifica scritta a mano, `PlafondNotaDiCreditoDbTests` va dalla bolla alle
  righe della nota passando dal verbo, sul database vero. 10 pezzi da 250.000, coperti 100,01: il reso intero rende ogni parte al
  centesimo, quello di 5 pezzi esce al prezzo concordato.
* [x] (2026-12-27) Censiti i lettori di «una rettifica per riga di fattura del reso»: nessuno da adeguare. Il servizio e il repository dei
  resi scorrono l'elenco, l'annullo lavora sull'insieme, la quota accreditata la somma il DB, il frontend conta le righe di reso e non le
  rettifiche. `docs/it/backend/vendite/manual/api_resi.md` dice la regola.

**Guide verificate** (2026-12-27, 4c-2): `iva-risolutore-di-riga` coerente, descrive già i due prezzi e la divisione fra le parti;
`fatturazione` era indietro, e si è aggiornata nella revisione: «La rettifica non si aggrega con nient'altro» diceva ancora che il prezzo
si legge dalla riga rettificata. `gestione-listini` e `righe-del-documento` non parlano del prezzo di una rettifica.
