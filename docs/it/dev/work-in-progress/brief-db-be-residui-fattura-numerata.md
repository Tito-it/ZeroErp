# Brief DB + BE/FE — I residui della fattura numerata (recupero e correzione)

## ⏭️ Chi riparte — aggiornato al 2026-12-26, lato DB chiuso

**Riparte: il BE/FE**, con la riga 1b (`20261226-78` è applicato). Niente è bloccante: recupero e correzione sono
costruiti e collaudati.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| ~~1a~~ | ✅ Tid | apply di `20261226-78`, pgTAP verdi, doc rigenerata (2026-12-26) | §1.1 | — |
| 1b | BE/FE | `fatture_conservate` nell'esito di «escludi dal giro», e la frase | §1.2 | — |
| 2 | Tid, poi DB e BE/FE | le testate sganciate dal lotto: chi le vede e chi le chiude | §2 | la decisione |
| 3 | FE | il messaggio di «togli la fattura» senza spec; il bollino multi-emittente dei recuperi | §3 | — |
| 4 | BE | il ricalcolo dopo il plafond (K-19), non provato sul database vero | §4 | — |
| ~~5~~ | ✅ sessione DB | la gara fra due sessioni vere: eseguita il 2026-12-26, nessun difetto | §5 | — |
| 6 | Tid | le risposte fiscali da far confermare al commercialista | §6 | il commercialista |
| 7 | Tid | la guida dello SDI e quella dei legami della fattura | §7 | senza fretta |

**Decisioni aperte di Tid:** le righe 2, 6 e 7.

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

### 1.2 Richiesta al team BE/FE

Il DB è applicato: si può cominciare. Finché il BE non legge la chiave non si rompe niente: la risposta di oggi resta valida.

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

Non provato sul database vero nel giro del lotto: un kit, un lotto con fondi e arrotondamenti, una rata impegnata, un giro di
pipeline intero. ⚠️ Il kit è provato nella correzione (`test_correzione_fattura_db.py`), che passa da un'altra strada.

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
