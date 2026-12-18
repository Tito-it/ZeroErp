# Brief DB — Il privato non ammette titoli IVA: si ritira la L. 104

## ⏭️ Chi riparte — aggiornato al 2026-12-18

**Nessuno: il brief è chiuso e archiviato il 2026-12-18.** Applicato su dbdev, pgTAP verdi sul runner,
verifica a video fatta, suite pgTAP intera verde (Tid, 2026-12-18).

**Decisioni aperte di Tid**: nessuna. **Residui**: nessuno.

**Brief vicini verificati** (2026-12-18): `collaudo-in-app-titoli-iva-restituzione-plafond.md`, il
collaudo del plafond, non tocca la matrice; nessun altro in `work-in-progress/` nomina la matrice o
la L. 104.
**Guide verificate** (2026-12-18, `scripts/guide_coinvolte.py` sulla matrice, sul guard del ritiro e
su `anagrafiche.fn_titolo_iva_ammesso`):

* `guide/soggetti-e-ruoli-anagrafici.md`: **guida indietro**, aggiornata nello stesso giro (§«I titoli
  IVA ammessi dalla natura»: il privato non ne ammette nessuno);
* `dbzero/anagrafiche/_titolo-iva-per-natura.md`: **coerente**, descrive il meccanismo e non nomina
  le coppie;
* `guide/iva-risolutore-di-riga.md` (letta perché è il lettore dei titoli): **coerente**, non nomina
  la L. 104 né il privato.

## 0. Il piano da percorrere

**Fase DB**

- [x] R-1, la riga `AGEVOLATA_104` × `PR` a `attivo = f` nel CSV (2026-12-18, §5.1)
- [x] R-2, i pgTAP (2026-12-18, §5.2)
- [x] R-3, la documentazione, il COMMENT della tabella e la causa del messaggio d'errore (2026-12-18, §5.1)
- [x] prova in transazione annullata sullo scratch (2026-12-18, §5.3)

**Fase Tid**

- [x] migrate su dbdev e pgTAP sul runner (2026-12-18, §6)
- [x] doc auto-generata di `config` rigenerata (2026-12-18)
- [x] verifica finale a video (2026-12-18, §4)

**Chiusura**

- [x] commit e suite pgTAP intera verde (Tid, 2026-12-18)
- [x] archiviazione in `work-done/2026/` (2026-12-18)

## 1. La decisione

**D-1 (Tid, 2026-12-17).** Un privato non ha titoli IVA: l'agevolazione per disabilità
(`AGEVOLATA_104`) si ritira. La ditta individuale **resta** com'è, con dichiarazione d'intento e
uso industriale: ha partita IVA e può essere esportatore abituale.

Cambia la D-3 di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md` («l'agevolazione
L. 104 spetta a una persona fisica»). Il meccanismo non cambia: si spegne una riga della matrice, e si
riaccende se un giorno servirà.

## 2. Richieste al team DB

✅ Fatte il 2026-12-18: come, e con quale prova, in §5.

**R-1. Ritirare la riga `AGEVOLATA_104` × `PR`.** In
`80_data/sql/config/tipi_titolo_iva_tipi_soggetto_dettaglio.csv` la riga `3,1` passa ad
`attivo = f`. Non si cancella (D-6 del brief d'origine).

⚠️ `config.trgfn_tipi_titolo_iva_tipi_soggetto_dettaglio_guard_ritiro` rifiuta il ritiro
(`E_TITOLO_IVA_AMMISSIONE_IN_USO`) se un privato ha una L. 104 in vigore. Va controllato **come
owner**, perché come app la RLS nasconde i titoli. Se ce ne sono, si chiudono prima (`valido_al`), e li
guarda Tid.

**R-2. I pgTAP.** `anagrafiche/test-soggetti-titoli-iva-tipo-soggetto-v1.sql` dà per ammessa la coppia:

* l'asserzione 1 elenca la riga `('AGEVOLATA_104', 'PR')`;
* la 17 vuole che il titolo passi su un privato;
* la 18 e la 19 partono da un privato con l'agevolazione in vigore.

La regola che provano resta valida: il caso si costruisce riaccendendo la riga dentro la transazione
del test. Da verificare anche gli altri due che usano il tipo: `vendite/test-fn-resolve-iva-riga.sql` e
`anagrafiche/test-consuma-plafond-titolo-iva-righe-v1.sql`.

**R-3. La documentazione.** In `dbzero/config/manual/tipi_titolo_iva_tipi_soggetto_dettaglio.md` la
tabella «Nature che lo ammettono» dice «solo il privato» per la L. 104: diventa «nessuna, ritirata il …
(D-1)». Lo stesso vale per il commento della tabella. Restano coerenti la nota
`dbzero/anagrafiche/_titolo-iva-per-natura.md` e la guida `guide/soggetti-e-ruoli-anagrafici.md`.

## 3. La metà BE/FE (fatta, 2026-12-17)

* Il lookup dei tipi soggetto (`SQL_TIPI_SOGGETTO_DETTAGLIO`) porta `titoli_iva_ammessi`: vero se il
  tipo ammette almeno un titolo attivo, secondo `anagrafiche.fn_titolo_iva_ammesso`, la stessa sede del
  guard e della tendina.
* La scheda del soggetto mostra i titoli IVA solo se quel campo è vero, **oppure** se il soggetto ha già
  un titolo: uno registrato non sparisce.
* Nessun tipo è scritto nel codice. Finché R-1 non è applicata, il privato continua a vedere la sezione.

## 4. Verifica finale

Dopo R-1: la scheda di un privato senza titoli non ha la sezione «Titoli IVA», quella di una ditta
individuale sì. Poi il brief si chiude.

## 5. Il lavoro DB (2026-12-18)

### 5.1 Che cosa cambia

* **R-1.** `80_data/sql/config/tipi_titolo_iva_tipi_soggetto_dettaglio.csv`: la riga `3,1` passa ad
  `attivo = f` (con `data_update` del 2026-12-17). La carica il mirror `20261010-89`, che non si tocca:
  è `runOnChange`. La sua intestazione `#` dice del ritiro.
  * Il guard del ritiro non la ferma: su dbdev, come owner, nessun titolo `AGEVOLATA_104` esiste, in
    vigore o no (fatto del 2026-12-18; `fn_titolo_iva_vigente_su_natura_esiste(3, 1)` = falso). Non
    c'era niente da chiudere.
  * La riga non ha figlie per FK: il guard ATTIVO delle figlie non scatta (linee-guida-sql §11.2).
* **R-3.**
  * `00_schema/config/20261217-34`: il COMMENT della tabella al presente («l'agevolazione L. 104 non
    la ammette nessuna natura»), senza le sigle e il rimando al brief di ottobre. Il COMMENT della
    colonna `attivo` era già vero e resta. Il cancello `guardrail_comment_al_presente` è verde.
  * `messaggi_errore.csv`, la causa di `E_TITOLO_IVA_NON_AMMESSO_PER_TIPO_SOGGETTO`: diceva
    «l'agevolazione L. 104 una persona fisica»; ora dice che nessuna natura la ammette.
  * `manual/` di `config`: la matrice (la tabella «Nature che lo ammettono», lo scopo, come si
    riaccende una riga) e il vocabolario `tipi_titolo_iva` (la riga della L. 104 rimanda alla matrice).
  * La guida dei soggetti (§«Guide verificate» in testa).
  * `backend/anagrafiche/manual/api_titoli_iva_soggetto.md`: diceva «il privato al più la
    `AGEVOLATA_104`, che si ritira»; ora dice che il privato non ha tipi. È doc, non codice: la
    correzione la fa la sessione DB.

### 5.2 I pgTAP

* `anagrafiche/test-soggetti-titoli-iva-tipo-soggetto-v1.sql` (plan 21 → 22):
  * l'asserzione 1 vuole il seed senza `('AGEVOLATA_104', 'PR')`;
  * nuova, **13-bis**: col seed com'è, l'agevolazione su un privato è rifiutata (il privato non ha
    titoli IVA);
  * subito dopo, la riga si **riaccende dentro la transazione**, come la riscrive il mirror (il guard
    del ritiro guarda solo il passaggio a false): i casi 14-15 (il titolo di un altro emittente ferma
    il cambio di natura) e 17-20 provano la stessa regola di prima, che non dipende da quale coppia la
    matrice ammette.
* `vendite/test-fn-resolve-iva-riga.sql`: riaccendeva già le righe che gli servono (`ON CONFLICT DO
  UPDATE SET attivo = true`); cambia solo il commento.
* `anagrafiche/test-consuma-plafond-titolo-iva-righe-v1.sql` e `anagrafiche/test-soggetti-titoli-iva.sql`:
  non usano la coppia (la fixture è una società, e il vocabolario resta di quattro tipi). Le note
  «rev 2026-10-10» che dicono «la L. 104 spetta al solo privato» sono datate e restano.

### 5.3 La prova (scratch `zeroerp_ruoli`, 2026-12-18)

`scripts/prova_changeset.py` con `20261217-34` e una **simulazione** del mirror (l'`UPDATE` della
riga `3,1`, nello scratchpad: non prova il caricatore, prova chi viene dopo):

| Test | Senza | Con |
| --- | --- | --- |
| `test-soggetti-titoli-iva-tipo-soggetto-v1` | interrotto (1 e 13-bis rossi: il seed è quello vecchio) | 20 ok / 2 not ok |
| `test-fn-resolve-iva-riga` | 18 / 0 | 18 / 0 |
| `test-consuma-plafond-titolo-iva-righe-v1` | 22 / 0 | 22 / 0 |
| `test-soggetti-titoli-iva` | 23 / 0 | 23 / 0 |

⚠️ I due rossi del primo sono **14 e 15**, i casi di perimetro: la prova gira come `zeroerp_owner`, che
passa sopra la RLS, e l'operatore dell'altro emittente vede il titolo. Sono rossi allo stesso modo col
test di HEAD sul seed di oggi (19 / 2): non li porta questo giro. Sul runner vanno verdi, ed è lì che
si leggono (riga 2 della testata).

## 6. Applicato e verificato (2026-12-18)

* **Apply su dbdev** (Tid): `20261217-34` alle 17:47, il mirror `20261010-89` alle 17:48
  (`databasechangelog`). Riletto sul catalogo: la riga `AGEVOLATA_104` × `PR` è `attivo = false`, il
  COMMENT della tabella è quello nuovo. Il mirror è rientrato perché è `runOnChange`; Tid ne ha
  corretto anche il `comment:` («AGEVOLATA_104 su nessuna natura»), che con `validCheckSums: ANY`
  non rompe il checksum.
* **pgTAP sul runner** (Tid): verdi, compresi i casi 14-15 di perimetro, rossi solo nella prova da
  owner (§5.3).
* **Doc auto-generata** di `config` rigenerata (Tid): la scheda della matrice porta il COMMENT nuovo.
* **Verifica finale a video** (Tid, §4): fatta.

