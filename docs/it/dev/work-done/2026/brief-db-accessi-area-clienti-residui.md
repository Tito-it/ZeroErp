# Brief DB — Gli accessi e l'area clienti: i residui dopo la chiusura

## ⏭️ Chi riparte — aggiornato al 2026-12-14

**Riparte: nessuno. Chiuso e archiviato in `work-done/2026/` il 2026-12-14.** Tid ha fatto il collaudo a video del gesto
(dalla scheda del soggetto e dal ruolo) e la verifica del giro BE/FE, il 2026-12-14; la suite Django e la suite vitest
intere sono girate alla chiusura (§4.8). Su richiesta di Tid l'archiviazione la fa la sessione BE/FE, non quella DB.
Ciò che resta va avanti altrove (§3): D-M6 e la guida multi-face in `analisi-modello-area-clienti`, i collaudi a video
nei loro copioni. ⚠️ Fino al 2026-12-14 qui c'era «Riparte: Tid col commit del giro BE/FE (riga 4-quater), poi la
sessione DB archivia (riga 5)»: il commit entra con l'archiviazione. ⚠️ Fino al 2026-12-13 qui c'era «Riparte: Tid (riga
4-ter: D-RS-4 …)»: decisa e costruita lo stesso giorno. ⚠️ Fino al 2026-12-13 qui c'era
«Riparte: il team BE/FE (riga 4-bis: le due richieste del §4.5)»: fatte, salvo D-RS-4. Il lato DB di R-RS-1 … R-RS-4 è chiuso il
2026-12-13: sei changeSet, `20261212-06` … `-11`, verificati (§4.6), applicati da Tid su dbdev, coi pgTAP del giro verdi
come app e la doc rigenerata; committati lo stesso giorno. Dopo il BE/FE, la sessione DB archivia (riga 5). Il brief
madre [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) è chiuso e archiviato dal
2026-12-12.

⚠️ Fino al 2026-12-13 qui c'era «Riparte: Tid (riga 4: apply, `ci_apply`, pgTAP su dbdev come app, doc rigenerata,
commit)»: fatto da Tid il 2026-12-13. ⚠️ Fino al 2026-12-13 qui c'era «Riparte: la sessione DB, col via e il range di Tid (riga 3). Aperto, non iniziato»:
il via è di Tid, il 2026-12-13, col primo numero libero. ⚠️ Fino al 2026-12-12 qui c'era «Riparte: nessuno finché il
brief madre non è chiuso. È una bozza, …»: il brief madre è chiuso.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~sessione DB~~ | ~~La bozza si rilegge alla chiusura del brief madre~~ ✅ 2026-12-12, riletta alla chiusura: nessun residuo DB nuovo. L'occhio sulle pagine dell'iscrizione è passato al copione `collaudo-in-app-accessi-clienti-invito-e-porta` §5-bis, e il link «Iscriviti» dal login della porta è lavoro FE, fatto lo stesso giorno | — | — |
| 2 | ~~Tid~~ | ~~D-RS-1 … D-RS-3~~ ✅ decise da Tid il 2026-12-12, come proposto | §2 | — |
| 3 | ~~sessione DB~~ | ~~R-RS-1 … R-RS-4 lato DB~~ ✅ 2026-12-13, scritto e provato sullo scratch (`20261212-06` … `-11`; il via di Tid col primo numero libero). Con la richiesta al team BE/FE | §4 | — |
| 3-bis | ~~`/verifica-db`~~ | ~~La verifica del giro, in una sessione nuova~~ ✅ 2026-12-13: i test dei due builder estesi al soggetto estero, due guide indietro corrette | §4.6 | — |
| 4 | ~~Tid~~ | ~~Apply e `ci_apply`; i pgTAP del giro su dbdev come app; doc rigenerata; commit~~ ✅ 2026-12-13: applicato, pgTAP verdi come app (il test RLS compreso), doc rigenerata, committato | §4.4 | — |
| 4-bis | ~~team BE/FE~~ | ~~Le due richieste del §4.5~~ ✅ 2026-12-13: R-BE-1 fatto; R-FE-1, il percorso del bersaglio verificato e provato, senza modifiche al FE | §4.7 | — |
| 4-ter | ~~Tid~~ | ~~D-RS-4~~ ✅ 2026-12-13, decisa (a): il chiamante dichiara il bersaglio già aperto | §4.7 | — |
| 4-quater | ~~team BE/FE, Tid~~ | ~~D-RS-4 costruita; collaudo a video e verifica~~ ✅ 2026-12-13 la costruzione, 2026-12-14 collaudo e verifica di Tid | §4.7 | — |
| 5 | ~~sessione BE/FE~~ | ~~Archiviazione in `work-done/`~~ ✅ 2026-12-14, con le suite intere (§4.8) | §4.8 | — |

**Decise da Tid il 2026-12-12:** D-RS-1 … D-RS-3, come proposto (§2).
**Decise da Tid il 2026-12-13:** D-RS-4, (a) (§4.7).
**Decisioni aperte di Tid:** nessuna.
**Da committare:** il giro BE/FE del 2026-12-13 (§4.7) e l'archiviazione del 2026-12-14 (§4.8).

## 0. Il piano da percorrere

- **Il lato DB** (sessione DB)
  - [x] R-RS-1: i builder del soggetto estero, e i test 8 con due soggetti — 2026-12-13, scritto e provato
  - [x] R-RS-2: il quinto parametro di `fn_pgtap_crea_cliente`, e «Altri accessi» sul cliente di due aziende — 2026-12-13, scritto e provato (da owner: §4.4)
  - [x] R-RS-3: `vw_accessi_sistema` legge la categoria per insieme — 2026-12-13, scritto e provato
  - [x] R-RS-4: `E_SOGGETTO_NO_CONTATTI` col bersaglio `SOGGETTO` — 2026-12-13, scritto e provato
  - [x] `/verifica-db` — 2026-12-13 (§4.6)
- **Applicazione** (Tid)
  - [x] apply, `ci_apply`, pgTAP su dbdev come app, doc rigenerata, commit — 2026-12-13, pgTAP del giro verdi come app
- **Il lato BE/FE** (team BE/FE)
  - [x] la lista degli operatori con la categoria per insieme (§4.5, R-BE-1) — 2026-12-13 (§4.7)
  - [x] il gesto del bersaglio di `E_SOGGETTO_NO_CONTATTI` (§4.5, R-FE-1): il percorso, verificato e provato — 2026-12-13 (§4.7)
  - [x] D-RS-4, il gesto dal drawer dei contatti del soggetto (§4.7) — 2026-12-13, decisa (a) e costruita
- **Chiusura**
  - [x] collaudo a video del gesto e verifica (Tid) — 2026-12-14
  - [x] suite Django e vitest intere, archiviazione in `work-done/` — 2026-12-14 (§4.8)

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-12. **A chi:** Tid e team DB.
> **Origine:** i residui dichiarati in [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) e nel suo
> archivio [brief-db-accessi-area-clienti-storia](brief-db-accessi-area-clienti-storia.md), censiti
> il 2026-12-12. Le voci rimandano al paragrafo di origine del brief madre: alla sua archiviazione i rimandi
> passano a `work-done/2026/`.
> **Brief vicini verificati:** [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md): tiene D-M6 (il negozio)
> e la riscrittura della guida multi-face. Queste voci restano lì e qui hanno solo un rimando (§3).
> [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md): il §3.6 è chiuso (l'azienda del cliente
> iscritto da sé, Tid 2026-11-28), e nessuna delle voci qui sotto ci entra.
> [clienti-temi-aperti](../../work-in-progress/clienti-temi-aperti.md): non nomina accessi, builder o le liste dell'area Accessi.
> Nessun altro brief aperto nomina gli oggetti di questo.
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti`, 7 oggetti, 2026-12-12; rilanciato il 2026-12-13 sugli
> 8 oggetti del giro, prima di analizzare):
>
> | Guida | Esito |
> | --- | --- |
> | [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md) | **guida indietro, aggiornata nel giro** (2026-12-13): le righe dei builder dicono la persona giuridica e il privato di un altro stato, e il cliente completo su un ruolo che esiste |
> | [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **guida indietro, aggiornata nel giro** (2026-12-13): la categoria ha la sua sede in `script.fn_categorie_accesso`, letta per insieme; il resto coerente |
> | [generazione-cliente](../../../guide/generazione-cliente.md) | **coerente**: il padre del conto «dello stesso cliente» è l'identità fiscale, e i test 8 la costruiscono su due soggetti |
> | [sorgente-polimorfa](../../../guide/sorgente-polimorfa.md), nota `catalogo/_note-partizioni` | **coerenti**: `config.tipi_entita` non cambia, il bersaglio usa la riga `SOGGETTO` che c'è |
> | [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md), nota `anagrafiche/_soggetto-acceso` | **guida indietro, aggiornate da `/verifica-db`** (2026-12-13): descrivevano `E_SOGGETTO_NO_CONTATTI` senza il bersaglio. Mancavano da questa tabella: lo script le trova sui due guard |
> | nota `anagrafiche/_contatto-predefinito` | **coerente** (`/verifica-db`, 2026-12-13): nomina il codice dell'ultimo contatto, non la sua forma |
> | [automazione-db](../../../guide/automazione-db.md) | **coerente** (`/verifica-db`, 2026-12-13): descrive `script.fn_bersaglio_di_riga` per il require, e i due guard lo usano allo stesso modo |
>
> Nessun orfano.

---

## 1. I residui

| # | Residuo | Da dove viene | Chi | Proposta |
| --- | --- | --- | --- | --- |
| R-RS-1 | **I builder non costruiscono un soggetto estero.** `dbops.fn_pgtap_crea_soggetto_pg` fuori dall'Italia si ferma sulla forma giuridica, e `dbops.fn_pgtap_crea_soggetto_pf` non ha un privato per gli altri stati (provati il 2026-12-08: AT, DE, FR, SM). Il modello ammette un conto padre e un conto figlio su due soggetti diversi solo se il soggetto ha lo stesso identificativo fiscale in due stati (`anagrafiche.trgfn_billing_account_guard_normalize`). Per questo il caso padre/figlio con due soggetti non è provato: `vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1`, test 8, passa dal ramo del padre sullo stesso soggetto, ed è dichiarato in testa al file | brief madre §5.15.16, «Il nucleo INVOKER, la costruzione» e «L'analisi critica di ciò che resta» | sessione DB | I builder si estendono: lo stato è un parametro facoltativo, e la forma giuridica e i dati obbligatori dipendono dallo stato. Non si ricopiano nel test (regola del 2). Poi il test 8 con due soggetti |
| R-RS-2 | **I clienti della veste per azienda in «Altri accessi» non sono coperti da un pgTAP.** Servono le righe di `anagrafiche.clienti` di un cliente su due aziende, e `dbops.fn_pgtap_crea_cliente` non ha il parametro del ruolo cliente che esiste già, quello che `-05` ha dato a `fn_pgtap_crea_cliente_ba` | archivio §5.13, «Il G6», «Non coperti dal G6» | sessione DB | D-RS-1 |
| R-RS-3 | **`anagrafiche.vw_accessi_sistema` e la lista degli operatori del BE chiamano `script.fn_categoria_accesso` una riga alla volta.** Le risposte sono giuste. Il building block per insieme, `script.fn_categorie_accesso`, esiste dal 2026-12-11 | brief madre §5.15.16, F, «R-P26-2, la costruzione», «Resta fuori, dichiarato» | sessione DB, poi team BE/FE | D-RS-2 |
| R-RS-4 | **`E_SOGGETTO_NO_CONTATTI` ed `E_FORNITORE_NON_ATTIVO` senza bersaglio.** Dalla riga `SOGGETTO` di `config.tipi_entita` (R-F-3) potrebbero averne uno. Il bersaglio si accende codice per codice (T-5b), e la riga da sola non ne accende nessuno | brief madre §5.15.16, R-F-3, «Fuori perimetro, residuo» | sessione DB, poi team BE/FE | D-RS-3 |

## 2. Le decisioni di Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-RS-1 | R-RS-2: si copre «Altri accessi» per i clienti su due aziende? | ✅ **Tid, 2026-12-12: come proposto.** **Sì.** Si estende `dbops.fn_pgtap_crea_cliente` con un quarto parametro, nella stessa forma del `-05` (un changeSet, un progressivo), e il caso va in `rls/test-rls-vesti-scope-emittente-v1`. La regola del perimetro per azienda vale anche per la lista: oggi la provano solo le vesti |
| D-RS-2 | R-RS-3: è un debito o una scelta? | ✅ **Tid, 2026-12-12: come proposto.** **Un debito, con la cura di R-P26-2.** La regola ha già una sede sola (`fn_categoria_accesso` legge `fn_categorie_accesso`), quindi non diverge. Resta il costo: una funzione chiamata per ogni credenziale letta, che è il caso di `linee-guida-sql` §13.2. Nessuna delle due liste è piccola per modello: gli operatori crescono con l'azienda. Lato DB, `vw_accessi_sistema` legge la categoria per insieme, come `vw_accessi_altri`. Lato BE, la richiesta è la stessa per la lista degli operatori |
| D-RS-3 | R-RS-4: i due codici prendono il bersaglio `SOGGETTO`? | ✅ **Tid, 2026-12-12: come proposto.** Il criterio è chi li vede a video: il bersaglio serve se l'operatore, dal rifiuto, deve aprire il soggetto per correggerlo. `E_SOGGETTO_NO_CONTATTI` sì (si correggono i contatti del soggetto). `E_FORNITORE_NON_ATTIVO` no: si corregge il fornitore, non il soggetto |

## 3. Che cosa non sta qui, e dove sta

- **D-M6** (il negozio: chi lo vede, a che cosa si lega la ricevuta): [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md)
  §7, aspetta il cantiere del negozio.
- **La guida multi-face riscritta sul modello nuovo**: [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md), riga 4
  della tabella in testa (team BE/FE e doc).
- **I collaudi a video**: [collaudo-in-app-accessi-clienti-invito-e-porta](../../work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md)
  e [collaudo-in-app-accessi-sessioni-per-veste](../../work-in-progress/collaudo-in-app-accessi-sessioni-per-veste.md). Il secondo va
  riallineato sulla veste `CLIENTE` prima di eseguirlo (`PROJECT_CONTEXT`). Sono documenti a sé.

## 4. Il giro DB del 2026-12-13

Il via è di Tid il 2026-12-13 («parti, prendi il primo numero disponibile»): `20261212-06` … `-11`, il primo libero
dell'ultima data usata (`scripts/prossimo_changeset.py`), occupati tutti subito.

### 4.1 Che cosa è emerso analizzando

- **R-RS-1 era più stretto di come era scritto.** Il giuridico estero si fermava sulla forma giuridica solo con la
  natura di default (3, che i dati societari li pretende): con una natura che li ammette facoltativi (4, 5) nasceva
  già, senza dati societari, perché il verbo `anagrafiche.fn_scrivi_dati_societari_alla_nascita` non scrive la riga
  senza forma (provato sullo scratch il 2026-12-13, SM e DE). Le forme giuridiche della configurazione sono tutte
  italiane, e una forma di un altro stato la rifiuta `E_FORMA_GIURIDICA_PAESE`. Il privato estero, invece, non
  nasceva davvero: senza natura il builder cercava il privato dello stato, e le nature sono tutte italiane. Ma natura
  e stato sono indipendenti nel modello: la madre e l'iscrizione li ricevono separati, nessun guard li lega.
- **D-RS-1 diceva «il quarto parametro»**: il quarto di `fn_pgtap_crea_cliente` è già lo stato del cliente. Il ruolo
  entra come **quinto**, in coda, e le chiamate di oggi (pgTAP e test Django) restano valide.
- **La firma del giuridico non si ancora tutta.** `p_tipo_soggetto_dettaglio_id` è `integer` e la colonna `bigint`:
  ancorarla cambia la firma, e la firma `(text,integer,integer,text)` la nominano due test Django
  (`richiedi_db_provvisto` in `anagrafiche/tests/db/test_contatto_predefinito_db.py` e
  `portale/tests/db/test_email_suggerita_db.py`). Resta `integer`, col motivo scritto nella firma; gli altri tre
  parametri e il risultato sono ancorati. ⚠️ Una prima stesura col DROP e la firma `bigint` è stata ritirata prima di
  consegnare, trovato il censimento.
- **Il bersaglio ha già il suo building block**: `script.fn_bersaglio_di_riga('anagrafiche', 'soggetti', 'id', …)`
  compone il tipo `SOGGETTO` dal vocabolario, come fanno gli altri guard. I due guard di `E_SOGGETTO_NO_CONTATTI`
  sono le sole sedi del codice.

### 4.2 La costruzione

| ChangeSet | Che cosa |
| --- | --- |
| `20261212-06` | `dbops.fn_pgtap_crea_soggetto_pg`: i dati societari se la natura li ammette **e** lo stato ha una forma per lei; una natura che li pretende in uno stato senza forma è un errore della fixture, che nomina la via. Firma identica, CREATE OR REPLACE |
| `20261212-07` | `dbops.fn_pgtap_crea_soggetto_pf`: senza natura, il privato dello stato o quello della configurazione. Firma ancorata, identica |
| `20261212-08` | `dbops.fn_pgtap_crea_cliente`: il quinto parametro `p_soggetto_ruolo_id`, passato al builder del conto. DROP e CREATE (un argomento in più) |
| `20261212-09` | `anagrafiche.vw_accessi_sistema`: la categoria `SISTEMA` da `script.fn_categorie_accesso` con un `EXISTS`, come «Altri accessi»; `security_invoker` riscritto |
| `20261212-10`, `-11` | `anagrafiche.trgfn_soggetti_guard_soggetto_contatti` e `trgfn_contatti_guard_soggetto_senza_contatti`: il rifiuto porta il bersaglio `SOGGETTO` |

I pgTAP:

- **nuovo** `anagrafiche/test-soggetto-no-contatti-bersaglio-v1` (6): la nascita senza contatto (il solo vincolo dei
  contatti reso immediato, la madre lo fa parlare) e l'ultimo contatto cancellato, ognuno col bersaglio; i due guard
  chiamano il building block; `SOGGETTO` è nel vocabolario;
- `vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1` (13): il padre del conto è un soggetto di San
  Marino con la partita IVA del figlio italiano. **8**: il padre da verificare ferma il gruppo del figlio, col
  soggetto del padre come bersaglio; **8-bis**: il solo figlio da verificare non lo ferma. Il limite dichiarato in
  testa è tolto, e con lui i tre `skip` («nessuna seconda utility»): con due soggetti il padre non ne chiede una;
- `rls/test-rls-vesti-scope-emittente-v1` (20): il cliente c7 con la riga di `anagrafiche.clienti` su A e su B, la
  credenziale u7 con una veste su ciascuna. **13-bis/13-ter**: l'operatore di A vede la veste su A col solo cliente
  di A, quello di B la sua; **13-quater**: il SUPER_ADMIN senza azienda le due, ognuna col suo;
- `anagrafiche/test-fn-crea-cliente-v1`: i casi 23-24 nominano la firma nuova;
- `anagrafiche/test-fn-pgtap-crea-soggetto-pg-v1` (6) e `test-fn-pgtap-crea-soggetto-pf-v1` (10), i test dei due
  builder, estesi da `/verifica-db` (§4.6): il giuridico di San Marino con la natura 4, che nasce senza dati
  societari, e con la natura 3, fermato dall'errore della fixture; il privato tedesco senza natura.

Anche: la nota di `E_SOGGETTO_NO_CONTATTI` in `codici_errore.csv` (il bersaglio); le pagine `manual/` dei tre builder,
di `vw_accessi_sistema` e dei due guard. Quella di `trgfn_soggetti_guard_soggetto_contatti` era **indietro dal
2026-12-01** (diceva il controllo su ogni modifica e il contatto «predefinito o con recapito») ed è riscritta al
presente. Le guide del §«Guide verificate».

### 4.3 I file

- `db/changelog/migrations_v2/20_code/dbops/20261212-06-update-fn-pgtap-crea-soggetto-pg-stato-estero-mctit.yaml`
- `db/changelog/migrations_v2/20_code/dbops/20261212-07-update-fn-pgtap-crea-soggetto-pf-stato-estero-mctit.yaml`
- `db/changelog/migrations_v2/20_code/dbops/20261212-08-update-fn-pgtap-crea-cliente-ruolo-esistente-mctit.yaml`
- `db/changelog/migrations_v2/20_code/anagrafiche/20261212-09-replace-vw-accessi-sistema-categoria-per-insieme-mctit.yaml`
- `db/changelog/migrations_v2/20_code/anagrafiche/20261212-10-update-trgfn-soggetti-guard-soggetto-contatti-bersaglio-mctit.yaml`
- `db/changelog/migrations_v2/20_code/anagrafiche/20261212-11-update-trgfn-contatti-guard-soggetto-senza-contatti-bersaglio-mctit.yaml`
- `db/changelog/migrations_v2/80_data/sql/config/codici_errore.csv` (la nota di `E_SOGGETTO_NO_CONTATTI`)
- `db/pgtap/anagrafiche/test-soggetto-no-contatti-bersaglio-v1.sql` (nuovo),
  `db/pgtap/vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1.sql`,
  `db/pgtap/rls/test-rls-vesti-scope-emittente-v1.sql`, `db/pgtap/anagrafiche/test-fn-crea-cliente-v1.sql`,
  `db/pgtap/anagrafiche/test-fn-pgtap-crea-soggetto-pg-v1.sql`, `db/pgtap/anagrafiche/test-fn-pgtap-crea-soggetto-pf-v1.sql`
- `docs/it/dbzero/dbops/manual/fn_pgtap_crea_soggetto_pg.md`, `fn_pgtap_crea_soggetto_pf.md`, `fn_pgtap_crea_cliente.md`;
  `docs/it/dbzero/anagrafiche/manual/vw_accessi_sistema.md`, `trgfn_soggetti_guard_soggetto_contatti.md`,
  `trgfn_contatti_guard_soggetto_senza_contatti.md`
- `docs/it/guide/pgtap-come-si-scrive-un-test.md`, `docs/it/guide/risorse-umane-e-accessi.md`,
  `docs/it/guide/gestione-dei-contatti.md`, `docs/it/dbzero/anagrafiche/_soggetto-acceso.md`
- questo brief

### 4.4 La prova

`scripts/prova_changeset.py` coi sei changeSet e 96 pgTAP (i chiamanti dei tre builder, i test della lista e il nuovo),
sullo scratch, il 2026-12-13: l'estratto passa per intero e il catalogo resta identico. Nessun rosso nuovo, salvo quelli
del test RLS qui sotto. Il nuovo è verde con l'estratto (6/6; senza, 3 rossi: il bersaglio che non c'è ancora). I
rossi preesistenti sono identici prima e dopo (`anagrafiche/test-catena-istanze-v1` 1, `test-fn-scrivi-dati-societari-v1`
1, `test-soggetti-titoli-iva-tipo-soggetto-v1` 2, `pagamenti/test-distinta-numerazione-registro-v1` 2,
`rls/test-rls-billing-account-returning-secondo-emittente` 1, `rls/test-rls-pagamenti-perimetro` 9: da owner), e
`anagrafiche/test-clienti-garanzia-tipo-catalogo-v1` si interrompe uguale prima e dopo
(`E_SEED_RIGA_NON_CANCELLABILE` da owner).

⚠️ **La prova corre i pgTAP da proprietario**, e da proprietario la RLS non scatta. `rls/test-rls-vesti-scope-emittente-v1`
gira come app: da owner la versione di HEAD ha 9 rossi per costruzione (2, 3, 5-8, 10, 12, 13), e quella nuova gli
stessi più 13-bis e 13-ter, che da owner vedono tutte e due le vesti. La conferma è il runner come app su dbdev
(riga 4): ✅ 2026-12-13, verde come app dopo l'apply di Tid. Lo stesso vale, per prudenza, per gli altri pgTAP di perimetro del lotto.

Il filtro nuovo di `vw_accessi_sistema` e il vecchio danno lo stesso insieme su dbdev, il 2026-12-13 (24 credenziali,
nessuna differenza): un riscontro, non la prova. La prova della partizione è `anagrafiche/test-area-accessi-v1` (7).

### 4.5 Le richieste al team BE/FE

Chi cambia per primo: il DB (riga 4), poi il BE/FE. Nessuna delle due blocca l'apply.

- **R-BE-1 (D-RS-2), la lista degli operatori.** Il tab «Operatori» lo legge il backend, e oggi chiama
  `script.fn_categoria_accesso` per ogni credenziale (brief madre §5.15.16, F, «R-P26-2»). La richiesta: leggere la
  categoria per insieme da `script.fn_categorie_accesso()` (`auth_user_id`, `categoria`), come fanno dal 2026-12-13
  le due viste, con un `EXISTS … categoria = 'OPERATORE'`. **Censire** anche gli altri lettori applicativi di
  `script.fn_categoria_accesso` che la chiamano su un insieme di righe: l'elenco qui non è chiuso.
- **R-FE-1 (D-RS-3), il gesto del bersaglio.** Dall'apply `E_SOGGETTO_NO_CONTATTI` esce col bersaglio `SOGGETTO`
  (il soggetto che nasce senza contatto, o quello che il contatto cancellato lascia). La destinazione `SOGGETTO` nel
  FE c'è dal 2026-12-09 (R-F-3 del brief madre). La richiesta: verificare il percorso intero, dal rifiuto della
  cancellazione di un contatto (soggetto e ruolo: `delete_contatto`, `delete_contatto_ruolo`) e della nascita, fino
  al gesto nel toast. Un punto da decidere lì: dalla pagina dei contatti del soggetto il gesto porta alla pagina già
  aperta. `E_FORNITORE_NON_ATTIVO` resta senza bersaglio.

### 4.6 La verifica del giro (`/verifica-db`, 2026-12-13)

Riletti i sei changeSet contro il catalogo di dbdev (nessuno applicato): i rollback coincidono coi corpi vivi, le firme
dei tre builder restano quelle di oggi (`%TYPE` sciolti negli stessi tipi), il `DROP`/`CREATE` di
`fn_pgtap_crea_cliente` riprende i privilegi dai default dello schema `dbops`, e la vista dopo il giro non dipende
più da `script.fn_categoria_accesso` (la chiamano ancora, su una credenziale sola, `fn_check_credenziale_bloccabile`
e `fn_imposta_totp_obbligatorio`). Corretto:

- **i test dei builder non provavano il ramo nuovo.** `test-fn-pgtap-crea-soggetto-pf-v1` non costruiva un privato
  di un altro stato, e nessun pgTAP lo faceva; `test-fn-pgtap-crea-soggetto-pg-v1` non provava l'errore della
  fixture sulla natura che pretende i dati societari. Aggiunti: pg 5-6, pf 10;
- **due guide indietro, assenti dal §«Guide verificate»**: `gestione-dei-contatti` e la nota
  `anagrafiche/_soggetto-acceso` dicevano il codice senza il bersaglio. Aggiornate, e le quattro guide che lo script
  trova sui due guard sono nella tabella in testa.

La prova (`scripts/prova_changeset.py`, sullo scratch, i sei changeSet e i sei pgTAP del giro): pg 6/6 (senza
l'estratto 5/1), pf 10/10 (senza, interrotto), bersaglio 6/6, dashboard 13/13, crea-cliente 25/25. Il test RLS da
proprietario ha i rossi per costruzione del §4.4; una sua copia con `FORCE ROW LEVEL SECURITY` su
`anagrafiche.identita_digitali` e `anagrafiche.clienti`, accesa dopo la fixture, dà 13-bis, 13-ter e 13-quater
verdi, e due rossi della sola prova: il 10 (il proprietario ha l'`INSERT`, che all'app manca) e il 14
(`fn_revoca_veste` è DEFINER del proprietario, e sotto `FORCE` subisce la policy). La conferma resta il runner come
app su dbdev (riga 4): ✅ verde come app su dbdev, dopo l'apply di Tid del 2026-12-13.

### 4.7 Il giro BE/FE del 2026-12-13

`scripts/guide_coinvolte.py` sul repository degli operatori e sui quattro oggetti (le due funzioni della categoria, i
due guard), prima di analizzare. Esiti: [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) §«Le liste
degli accessi» **coerente**, e lo diventa per intero: diceva già che le liste leggono la categoria per insieme, e la
lista degli operatori era la sola che non lo faceva; [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md)
§«Il soggetto ha almeno un contatto» **coerente** (il bersaglio sul soggetto). Le altre guide trovate nominano gli
oggetti per altro (permessi, emittenti, soggetti) e il giro non cambia ciò che descrivono.

**R-BE-1, fatto.** Il censimento dei lettori applicativi di `script.fn_categoria_accesso`:

| Lettore | Su che cosa | Esito |
| --- | --- | --- |
| `amm_software_repository._CATEGORIA_OPERATORE`, usato da `list_operatori` (la lista) e `get_permessi_riepilogo` (le chip della pagina) | un insieme | **adeguato**: `EXISTS` su `script.fn_categorie_accesso()`, come le due viste. Un frammento, due lettori |
| `amm_software_repository.get_categoria_accesso` (le rotte `/operatori/<id>/`) | una credenziale | non cambia: è il caso della funzione per id |
| `accessi_repository.get_credenziale` (il pannello delle azioni) | una credenziale | non cambia, per la stessa ragione |
| `core/tests/db/test_obblighi_e_secondo_fattore_db.py` | una credenziale, nel test | non cambia |

Il FE non chiama la funzione: la nomina in due commenti (`AccessiView.vue`, `amministrazione/constants.js`), che
restano veri. Prova: i moduli toccati e i test DB della lista (`test_permessi_riepilogo`, `test_operatori_views`,
`test_operatori_senza_utenti_tecnici`, `test_accessi_db`, `test_operatore_altre_vesti_db`), 57 verdi con
`ZEROERP_TEST_DB_E2E=1`. Il test della forma del riepilogo ora chiede la funzione per insieme e rifiuta quella per id.
Un riscontro su dbdev, il 2026-12-13: vecchio e nuovo filtro danno lo stesso insieme di credenziali (100, nessuna
differenza). Non è la prova: la partizione la provano i pgTAP del DB.

**R-FE-1, il percorso verificato.** Il rifiuto della cancellazione arriva al toast senza modifiche: i due drawer
cancellano dal drawer dei contatti (`ContattiSoggettoDrawer`, contesto `soggetto` o `ruolo`) col BB
`useSoggettoRuoloCollection`, che chiama `useApiHandler`; questo legge `error.targets` e mette nel toast il gesto di
`azioniDaBersagli`. La destinazione `SOGGETTO` (`core/bersagli.js`, il deep-link `?open=<uuid>` della lista Soggetti)
c'è dal 2026-12-09. Il trasporto è provato per strada: `anagrafiche/tests/db/test_spegnimento_soggetto_db.py`, casi 1
(`delete_contatto`) e 5 (`delete_contatto_ruolo`), chiedono il bersaglio `SOGGETTO` col soggetto nell'envelope; 5/5
verdi con `ZEROERP_TEST_DB_E2E=1`.

**D-RS-4.** ✅ Decisa da Tid il 2026-12-13: (a), come proposto; costruita lo stesso giorno (sotto). Il drawer dei contatti (`ContattiSoggettoDrawer`) si apre da quattro punti, e il
gesto non vale lo stesso:

- dal **ruolo** (`SottoDrawerRuolo`, e i badge di anteprima su un ruolo): i contatti del soggetto si vedono soltanto,
  per aggiungerne uno bisogna aprire il soggetto, e il gesto porta lì. Serve;
- dai **badge di anteprima senza ruolo** (nei drawer di cliente, fornitore, specializzazione): il soggetto non è aperto,
  e il gesto lo apre. Serve meno, perché i contatti del soggetto si correggono nello stesso drawer, ma non è sbagliato;
- dalla **scheda del soggetto** (`SoggettoDrawer`, `SoggettiView`): il gesto riapre il soggetto che è già aperto.

Proposta: il chiamante di `useApiHandler.execute` dichiara il bersaglio che ha già davanti, e il gesto su quel
bersaglio non compare (il messaggio e la soluzione sì). Lo dichiarano solo i due punti della scheda del soggetto, con
una prop del drawer dei contatti. È un'opzione nuova di un building block FE: si registra nel catalogo nello stesso
giro. L'alternativa è lasciare il gesto anche lì: ridondante, non sbagliato.

⚠️ «I due punti della scheda» era sbagliato: `SoggettiView` apre i contatti dal **kebab della lista**, dove il
soggetto non è aperto e il gesto lo apre. Il soggetto è aperto sotto il drawer dei contatti solo da `SoggettoDrawer`,
che è il solo a dichiararlo.

**La costruzione (2026-12-13):**

- `useApiHandler.execute(fn, { bersaglioAperto: { tipo, id } })`: il gesto verso quel bersaglio non si offre; gli altri
  bersagli, il messaggio e la soluzione sì, e `bersagli` resta intero. Stesso tipo e stesso id, confrontato come
  stringa. Lo dichiara il chiamante, non si deduce dalla rotta;
- `useSoggettoRuoloCollection`: il getter facoltativo `bersaglioAperto`, passato a tutte le sue `execute`;
- `ContattiSoggettoDrawer`: la prop `soggettoAperto`, che col contesto `soggetto` dà il bersaglio `SOGGETTO`;
  `SoggettoDrawer` la mette;
- catalogo FE (righe di `useApiHandler`, `useSoggettoRuoloCollection`, `ContattiSoggettoDrawer`), indice rigenerato;
  `frontend-standards` §«Il bersaglio dell'errore», la regola «mai verso ciò che è già aperto».

Prova: `useApiHandler.spec.js` (tre casi nuovi: il bersaglio aperto non si offre e `bersagli` resta intero; l'id
confrontato come stringa e solo sullo stesso tipo; senza l'opzione si offrono tutti), `useSoggettoRuoloCollection.spec.js`
(il caso 4: il getter arriva a `execute`; i casi 1 e 3 nominano l'opzione), con `SoggettoDrawer.permessi.spec.js` e
`bersagli.spec.js`: 44 verdi; eslint pulito. Il gesto a video, dalla scheda e dal ruolo, va al collaudo: nessun
copione lo ha, e si aggiunge alla prova a video dei contatti quando Tid lo ritiene.

**La nascita, una nota per il team DB.** Il bersaglio della nascita senza contatto (`trgfn_soggetti_guard_soggetto_contatti`)
nomina un soggetto che, dopo il rifiuto, non esiste: la transazione che lo scriveva è annullata. Il gesto porterebbe a
un deep-link vuoto. Dal BE il caso non si raggiunge, perché i verbi di nascita scrivono il contatto da sé (guida
`gestione-dei-contatti`); il gesto resta un'offerta che, su quella strada, non porta a niente.


### 4.8 La chiusura (2026-12-14)

Tid fa il collaudo a video del gesto (dalla scheda del soggetto nessun «Apri soggetto»; dal kebab della lista e dal
ruolo il gesto c'è) e la verifica del giro BE/FE, il 2026-12-14. Le suite intere, una volta, prima di archiviare:

- **vitest**: 1860 verdi;
- **Django** con `ZEROERP_TEST_DB_E2E=1`: 8019 test, 3 rossi. Uno era di questo brief:
  `core/tests/test_error_policies_divergenza_db` trovava la nota di `E_SOGGETTO_NO_CONTATTI` cambiata a catalogo
  (`codici_errore.csv`, committato col giro DB del 2026-12-13) e non nel file generato. Il CSV di git e il DB
  coincidono, quindi `error_policies_generated.py` è rigenerato (`manage.py genera_error_policies`): il diff è la sola
  nota, e il test è verde sul DB reale. Gli altri due (`core/tests/db/test_lista_proiezione_campo_sorgente`,
  `core/tests/test_ricerca_full_seed`) nominano le sette liste `pratiche.*` dell'editor dei workflow, seminate a DB il
  2026-12-13 dal Gruppo C di `work-in-progress/piano-migrazione-primevue-5.md`: aspettano R-C1 del team BE/FE, e non
  riguardano questo brief.

Archiviato in `work-done/2026/` il 2026-12-14: i link riscritti (il brief madre, `analisi-modello-area-clienti`, la
mappa concentrica), la voce del registro ridotta a D-M6 e al collaudo dell'area clienti col pezzo chiuso
nell'archivio del registro, la riga di `PROJECT_CONTEXT`.
