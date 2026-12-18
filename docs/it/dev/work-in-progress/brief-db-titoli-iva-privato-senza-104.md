# Brief DB — Il privato non ammette titoli IVA: si ritira la L. 104

## ⏭️ Chi riparte — aggiornato al 2026-12-17

**Riparte: il team DB** (R-1 … R-3). La metà BE/FE è fatta il 2026-12-17 (§3) e regge prima e
dopo il lavoro DB: l'ordine è libero.

## 1. La decisione

**D-1 (Tid, 2026-12-17).** Un privato non ha titoli IVA: l'agevolazione per disabilità
(`AGEVOLATA_104`) si ritira. La ditta individuale **resta** com'è, con dichiarazione d'intento e
uso industriale: ha partita IVA e può essere esportatore abituale.

Cambia la D-3 di `work-done/2026/brief-db-dati-fiscali-e-societari-del-soggetto.md` («l'agevolazione
L. 104 spetta a una persona fisica»). Il meccanismo non cambia: si spegne una riga della matrice, e si
riaccende se un giorno servirà.

## 2. Richieste al team DB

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
