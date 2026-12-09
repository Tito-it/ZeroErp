# Brief DB — Le righe del documento: posizione, descrizione e note che viaggiano fino alla fattura

## ⏭️ Chi riparte — aggiornato al 2026-12-09

**Riparte: la sessione DB col lotto D del giro 2 (§11.3), dopo il range di Tid; il team BE/FE col §7, righe 5 e 5-ter.** Il lotto C e V-C-1 (`20261208-33 … -47`, `-53 … -56`) sono applicati su dbdev il 2026-12-09, pgTAP verdi, doc rigenerata, la query di controllo dei pezzi del kit a zero righe, committati. V-C-1 è andata all'apply senza il `/verifica-db` in una sessione nuova (scelta di Tid). ⚠️ Fino al 2026-12-09 qui c'era «Riparte: `/verifica-db` in una sessione nuova di V-C-1 (`20261208-53 … -56`), poi l'apply di Tid e i pgTAP». V-C-1-a, -b, -c decise da Tid il 2026-12-09 come proposto. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid su V-C-1-a, -b, -c …, poi la sessione DB con due changeSet nuovi, la riparazione dei dati e un kit nel test della catena». Il lotto C (`20261208-33 … -47`) è applicato su dbdev il 2026-12-09, pgTAP verdi, doc rigenerata, da committare. `/verifica-db` fatta lo stesso giorno: un difetto corretto in `-33` prima dell'apply, V-C-1 aperta. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid su V-C-1 …, poi la sessione DB corregge `-33`, `-36`, `-37` …, poi l'apply del lotto C». ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid, applicare il lotto C del giro 2 (`20261208-33 … -47`) e lanciare i pgTAP; prima, `/verifica-db` in una sessione nuova» (§11.3, §11.5). Scritto e provato sullo scratch il 2026-12-09: l'estratto passa per intero, attributi e firme delle funzioni riscritte uguali al vivo, il test nuovo `vendite/test-righe-catena-descrizione-note-v1` verde, `vendite/test-righe-posizione-in-coda-v1` adeguato e verde, 233 pgTAP vicini invariati (due non dicono niente per cause loro: §11.5). I segnaposto avanzati (`-48 … -50`) sono tolti. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: la sessione DB col lotto C del giro 2, range `20261208-33 … -50` (Tid, 2026-12-08: «parti dal primo numero disponibile e blocca i progressivi che ti servono»), occupato coi segnaposto». ⚠️ Fino al 2026-12-08 qui c'era «Riparte: la sessione DB col lotto C del giro 2, dopo il range di Tid». I lotti A e B (`20261208-19 … -32`, tre CSV di codici) sono applicati su scratch e dbdev il 2026-12-08, pgTAP verdi col runner, doc rigenerata, committati. ⚠️ Fino al 2026-12-08 qui c'era «Riparte: Tid, applicare i lotti A e B del giro 2». Scritti e provati sullo scratch il 2026-12-08, verificati con `/verifica-db` lo stesso giorno (corretti il tipo nudo di `testata_id` in `-29` e il test 3 di `vendite/test-righe-posizione-v1`, che come app perdeva `script.`; gli esiti delle guide del lotto A al §11.4); **poi la sessione DB col lotto C** (§11.3; i segnaposto `-33 … -58` sono tolti il 2026-12-08 su richiesta di Tid: il lotto C chiede il suo range). ⚠️ Il K-4 cambia il §7, riga 5: le note di riga sulla fattura le copia il database, non la pipeline. Fino al 2026-12-08 qui c'era «Riparte: la sessione DB col giro 2 (fase 3), in corso dal 2026-12-08 col via di Tid e il range `20261208-19 … -58`, occupato coi segnaposto»; e il team BE con la riga 1-bis del §7, che non aspetta il giro 2. Il giro 1 è applicato su scratch e dbdev il 2026-12-08, pgTAP verdi, doc rigenerata, committato (§6). ⚠️ Fino al 2026-12-08 qui c'era «Riparte: Tid, applicare il giro 1». Il giro 1 è scritto e provato sullo scratch il 2026-12-08 (via di Tid lo stesso giorno, range `20261208-08 … -40`): i pgTAP che rompeva sono adeguati nello stesso giro, e due sono nuovi o allargati (§6). Una deviazione dal piano: la descrizione su `commesse_attivita` e `attivita_fatturabili` (D-RD-3) passa al giro 2, coi suoi scrittori (§6). Tid, 2026-12-08, §9.3: una descrizione di reso oltre i 200 caratteri si **tronca con un segno** (`…`). ⚠️ Il resto di questo paragrafo è di prima del via. **Tutte le decisioni sono prese**: D-RD-22 … D-RD-28 (§10.5) e Q-RD-1 … Q-RD-3 (§10.6) il 2026-12-07, come proposto; le fasi 2 e 3 del piano le portano già (§0). La seconda analisi (§10, 2026-12-07) ha trovato che la D-RD-14 non si può costruire com'è scritta (C1), che la nota interna la legge anche il cliente (C2) e che il guard delle righe in attesa di approvazione ferma la rinumerazione (C3). ⚠️ Il resto di questo paragrafo è di prima della seconda analisi: «tutte le decisioni sono prese» valeva per D-RD-1 … D-RD-21 (2026-12-07). Le decisioni dell'analisi critica sono prese il 2026-12-07 come proposto (D-RD-13 … D-RD-20, D-RD-21 punti 3-4; §8.4), e la D-RD-21 punti 1-2 da Tid (un solo flag `in_stampa`, su tutte le famiglie di note; §8.5): contratti ed eccezioni d'offerta escono dal perimetro della posizione e della descrizione (D-RD-13, supera la D-RD-6). Il censimento DB delle garanzie ritirate è fatto (§9) e il trigger che riempie `riga_nr` e la descrizione passa al giro 1 (Tid, 2026-12-07, §9.5). Verifiche V-1 … V-6 fatte (§3.6, §8.2). **Gli acquisti sono fuori perimetro dal 2026-12-07**: passati ad [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) §9-quater (Tid: «lo faremo dopo»). Lo sviluppo non parte senza il via. Il brief nasce il 2026-12-07 da una
richiesta di Tid (§1), che ha dato il via al tema trasversale sui documenti lo stesso giorno. Il
censimento sul catalogo è fatto (§3). Nessuno sviluppo, nessun changeSet, nessun range.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | sessione DB | ✅ 2026-12-07 Censimento: colonne, catena della descrizione, note, guide con esito | §3, §4 | — |
| 1 | Tid | ✅ 2026-12-07 Decisioni D-RD-2 … D-RD-9, come proposto | §5 | 0 |
| 1-bis | sessione DB | ✅ 2026-12-07 Verifiche V-1 … V-4 | §3.6 | 1 |
| 1-ter | Tid | ✅ 2026-12-07 D-RD-10 … D-RD-12, come proposto; gli acquisti passano all'analisi degli acquisti | §5, §3.6 | 1-bis |
| 1-quater | sessione DB | ✅ 2026-12-07 Analisi critica | §8 | 1-ter |
| 2 | Tid | ✅ 2026-12-07 D-RD-13 … D-RD-20 e D-RD-21 punti 3-4, come proposto | §8.4 | 1-quater |
| 2-quater | Tid | ✅ 2026-12-07 D-RD-21 punti 1-2: un solo flag `in_stampa`, su tutte le famiglie di note | §8.5 | 2 |
| 2-bis | sessione DB | ✅ 2026-12-07 Verifiche V-5, V-6 sul catalogo | §8.2 | 1-quater |
| 2-ter | sessione DB | ✅ 2026-12-07 La sezione «Garanzie ritirate» completata col censimento DB | §9 | 1-quater |
| 2-quinquies | sessione DB | ✅ 2026-12-07 Seconda analisi critica | §10 | 2-quater |
| 2-sexies | Tid | ✅ 2026-12-07 D-RD-22 … D-RD-28, come proposto | §10.5 | 2-quinquies |
| 2-septies | sessione DB | ✅ 2026-12-07 Gli esiti delle guide che mancavano al §4 (C9) | §4 | 2-sexies |
| 2-octies | Tid | ✅ 2026-12-07 Q-RD-1 … Q-RD-3, come proposto | §10.6 | 2-sexies |
| 2-nonies | sessione DB | ✅ 2026-12-07 I riflessi delle decisioni nelle fasi 2 e 3 | §0 | 2-octies |
| 3 | Tid | ✅ 2026-12-08 Il via al giro 1 e il range dei changeSet (`20261208-08 … -40`) | §6 | 2-nonies, 2-ter |
| 4 | sessione DB | ✅ 2026-12-08 Giro 1: la struttura, scritto e provato (`20261208-08 … -17`) | §6, fase 2 | 3 |
| 4-bis | Tid | ✅ 2026-12-08 Applicare il giro 1 e lanciare i pgTAP: migrazione su scratch (da zero) e dbdev, test verdi | §6 | 4 |
| 5 | sessione DB | Giro 2: i verbi e la catena | §6, fase 3 | 4-bis |
| 5-bis | team BE/FE | ✅ 2026-12-08 Allineamento al giro 1 (CI rossa dopo la #396): §7 righe 8-ter e 9, e `chk_resi_note_anchor` mappato | §7 | 4-bis |
| 5-ter | team BE/FE | ✅ 2026-12-09 Ciò che il giro 1 sblocca senza aspettare il giro 2: §7 righe 1, 1-bis, 8, 8-bis | §7 | 4-bis |
| 6 | team BE/FE | Il passo applicativo, in un passaggio solo | §7 | 5 |
| 7 | sessione DB | Guide nello stesso giro, poi l'archiviazione | §4, §6 fase 5 | 6 |

Decisioni aperte di Tid: la guida delle righe del documento (§4, fase 5). Lavoro da committare: il passo BE/FE delle righe 5-bis e 5-ter, su `dev/backend-tid` (2026-12-09). ⚠️ Fino al 2026-12-09 qui c'era «niente (il giro 1 è nel commit del 2026-12-08)».
| 4-ter | Tid | ✅ 2026-12-08 Il via al giro 2 e il range (`20261208-19 … -58`) | §6 | 4-bis |
| 5 | sessione DB | Giro 2: i verbi e la catena (in corso: lotti A e B ✅ 2026-12-08 scritti, provati, applicati e committati; C ✅ 2026-12-09 scritto e provato sullo scratch, `20261208-33 … -47`; D da fare) | §6, fase 3, §11.3 | 4-ter |
| 5-ter | Tid | ✅ 2026-12-09 Applicare il lotto C (`20261208-33 … -47`) e lanciare i pgTAP: dbdev, verdi, doc rigenerata, committato | §11.3, §11.5 | 5 |
| 5-quater | Tid, poi sessione DB | ✅ 2026-12-09 `/verifica-db` del lotto C (corretto `-33` prima dell'apply). ✅ 2026-12-09 V-C-1-a, -b, -c (a) decise; ✅ 2026-12-09 costruita e provata (`20261208-53 … -56`) | §11.5, «La verifica», «V-C-1, la costruzione» | 5-ter |
| 5-quinquies | Tid | ✅ 2026-12-09 Applicare V-C-1 (`20261208-53 … -56`): dbdev, pgTAP verdi, doc rigenerata, la query dei pezzi a zero righe, committata col lotto C (il `/verifica-db` in una sessione nuova saltato, scelta di Tid) | §11.5, «V-C-1, la costruzione» | 5-quater |
| 5-bis | Tid | ✅ 2026-12-08 Applicare i lotti A e B (`20261208-19 … -32` e i codici) e lanciare i pgTAP: scratch e dbdev, verdi col runner, doc rigenerata, committati | §11.3 | 5 |
| 6 | team BE/FE | Il passo applicativo, in un passaggio solo | §7 | 5 |
| 7 | sessione DB | Guide nello stesso giro, poi l'archiviazione | §4, §6 fase 5 | 6 |

Decisioni aperte di Tid: la guida delle righe del documento (§4, fase 5). Lavoro da committare: nessuno. Il lotto C e V-C-1 (`20261208-33 … -47`, `-53 … -56`, i pgTAP, le guide `fatturazione`, `gestione-commesse` e `gestione-listini`, la doc rigenerata, questo brief) sono nel commit del 2026-12-09; il giro 1 e i lotti A e B del giro 2 sono nei commit del 2026-12-08.
⚠️ Fino al 2026-12-08 qui c'era anche il via al giro 1, dato, e la seconda analisi da committare; poi il giro 1 da committare.

**Brief vicini verificati** (2026-12-07):

* [brief-db-immutabilita-parla-per-prima](../work-done/2026/brief-db-immutabilita-parla-per-prima.md) (chiuso e archiviato il 2026-12-08): **vicino, non
  sovrapposto**. Lavora sui lucchetti `a05` delle righe (`trgfn_doc_righe_lock_fuori_bozza`), e lo
  spostamento di una riga ci passa sotto (D-RD-7). Il suo giro 4 è ancora da fare: il verbo di
  spostamento si scrive dopo e rilegge quel lucchetto dal catalogo, non dal brief.
* [brief-db-revisione-magazzino](brief-db-revisione-magazzino.md) S-A10: «una nota di riga può stare
  sotto la testata di un altro documento», sulle note del **magazzino**. È lo stesso difetto sulle
  note di vendita (§3.4): il controllo si scrive una volta sola, come building block (regola del 2).
* [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md): il documento unico
  degli acquisti. Dal 2026-12-07 ha il §9-quater, dove sono passate le regole di questo brief per
  gli acquisti (Tid: «lo faremo dopo»). Questo brief tocca solo le vendite.

**Guide verificate** (`scripts/guide_coinvolte.py`, 2026-12-07): sono al §4, ciascuna col suo esito.

---

## 0. Il piano da percorrere

**Fase 0 — Censimento**
- [x] 2026-12-07 Colonne di posizione e descrizione su tutte le righe (§3.1, §3.2)
- [x] 2026-12-07 La catena della descrizione, tratta per tratta (§3.3)
- [x] 2026-12-07 Le note: tabelle, scrittori, flag (§3.4)
- [x] 2026-12-07 Chi assegna e chi legge `riga_nr` (§3.5)
- [x] 2026-12-07 Guide con esito (§4)

**Fase 1 — Decisioni**
- [x] 2026-12-07 D-RD-1: `riga_nr` è la posizione (Tid)
- [x] 2026-12-07 D-RD-2 … D-RD-9, come proposto (Tid) (§5)
- [x] 2026-12-07 Le verifiche V-1 … V-4 (§3.6)
- [x] 2026-12-07 D-RD-10 … D-RD-12, come proposto (Tid) (§5)
- [x] 2026-12-07 Acquisti fuori perimetro: passati ad analisi-simmetria-acquisti-vendite §9-quater
- [x] 2026-12-07 Analisi critica (§8)
- [x] 2026-12-07 D-RD-13 … D-RD-20 e D-RD-21 punti 3-4, come proposto (Tid) (§8.4)
- [x] 2026-12-07 D-RD-21 punti 1-2: un solo flag `in_stampa`, su tutte le famiglie di note (Tid) (§8.5)
- [x] 2026-12-07 Verifiche V-5, V-6 (§8.2): A5 smentita, B4 confermato
- [x] 2026-12-07 «Garanzie ritirate»: censimento dei lettori DB (§9); il default della descrizione e l'assegnazione di `riga_nr` passano al giro 1 (§9.5)
- [x] 2026-12-07 Seconda analisi critica (§10)
- [x] 2026-12-07 D-RD-22 … D-RD-28, come proposto (Tid) (§10.5)
- [x] 2026-12-07 Gli esiti delle guide che mancavano al §4 (C9)
- [x] 2026-12-07 Q-RD-1 … Q-RD-3, come proposto (Tid) (§10.6)
- [x] 2026-12-07 I riflessi delle decisioni nelle fasi 2 e 3

**Fase 2 — Giro DB 1: la struttura** (dopo il via e il range)
- [x] 2026-12-08 `riga_nr` sui preventivi, al posto di `ordine` (`20261208-08`; le quattro funzioni che leggevano `ordine`: `-09 … -12`). Contratti ed eccezioni d'offerta tengono `ordine` (D-RD-13). Le righe che esistono si numerano da 1 per preventivo, nell'ordine di oggi (`ordine NULLS LAST, id`), coi trigger della tabella spenti per quella sola istruzione (Q-RD-3)
- [x] 2026-12-08 `descrizione` alla lunghezza di D-RD-2, `NOT NULL` (`20261208-08`; il reso oltre 200 caratteri si tronca col segno `…`, Tid §9.3), sulle righe di vendita del perimetro (preventivi, ordini, DDT, fatture, resi; anche `fatture_righe.kit_descrizione_padre`, D-RD-21; gli acquisti: §9-quater dell'analisi)
- [ ] ⏭️ Passata al giro 2 il 2026-12-08: `descrizione` sulle tratte che non la hanno: `commesse_attivita`, `attivita_fatturabili` (D-RD-3). Il `NOT NULL` arriva insieme ai suoi scrittori (`fn_upsert_commessa_attivita`, D-RD-23, e `fn_emit_attivita_fatturabili_da_commessa`), che sono del giro 2: è la regola del §9.5, il `NOT NULL` non arriva senza chi lo riempie
- [x] 2026-12-08 (`20261208-14`) Il flag di stampa delle note su **tutte** le famiglie (vendite, acquisti, magazzino, catalogo): `visibile` diventa `in_stampa` con `COMMENT`, `solo_stampa` si ritira; le 6 viste `vw_note` ricreate (D-RD-5, D-RD-21, §8.5); `in_stampa = visibile` sulle righe che esistono (§10.3)
- [x] 2026-12-08 (`20261208-15`) Il cliente legge solo le note con `in_stampa = true`: il predicato nelle policy `rls_note_cliente`, `rls_note_ordini_cliente_ownership`, `rls_note_fatture_ba_ownership` (D-RD-24)
- [x] 2026-12-08 (`20261208-16`, `-17`) La partizione delle note del reso (D-RD-8), completa (C6): partizione (la riga `RESO_VENDITA` di `tipi_entita.csv` c'era già, dal 2026-10-19), policy del solo operatore (Q-RD-1), ramo in `script.fn_scope_note_ef_perimetro`, presidio `rls/test-rls-note-padre`
- [x] 2026-12-08 (`20261208-13`) Building block: `riga_nr` assegnato **sempre** dal DB, in coda, anche se il chiamante ne passa uno (D-RD-26), e la descrizione presa dall'articolo quando la riga nasce senza: trigger `BEFORE INSERT` sotto il lucchetto della testata, nello stesso giro del `NOT NULL` (Tid, 2026-12-07, §9.5)
- [x] 2026-12-08 (`20261208-08`: 18 viste e `fn_resi_da_accreditare`; `-14`: le 6 viste delle note) Le viste e le funzioni che bloccano `DROP COLUMN` e cambio di tipo, ricreate nello stesso changeSet (§9.2, §9.3), con le viste che poggiano su di loro (C7), `GRANT` e `COMMENT`

**Fase 3 — Giro DB 2: i verbi e la catena**
- [x] 2026-12-08 (`20261208-20`, `-21`, `-23`) Building block: spostare una riga (rinumera il documento sotto il lucchetto della testata); è l'unica strada per cambiare `riga_nr` (D-RD-26). Il guard `a05` sulle cinque righe, il building block INVOKER `script.fn_righe_posizioni_applica`, il verbo `vendite.fn_documento_riga_sposta` (preventivo, ordine, DDT, reso; non fattura e contratto, D-RD-12, D-RD-13)
- [x] 2026-12-08 (`20261208-19`) `riga_nr` fra le colonne ammesse da `script.trgfn_righe_guard_pending` (D-RD-25)
- [x] 2026-12-08 (`20261208-29`, `-30`) Building block: la nota di riga appartiene alla testata; il magazzino lo aggancia (D-RD-20, S-A10). C'era già (`script.trgfn_note_validate_generic`, §11.1): ora legge la riga fuori dalla row security con `script.fn_note_riga_testata`, che prende tabella e colonna dal montaggio (K-3)
- [x] 2026-12-08 (`20261208-22`) Building block: alla cancellazione di una riga il DB rinumera le successive, sotto il lucchetto della testata; l'inserimento è sempre in coda (D-RD-18). Trigger `AFTER DELETE` per istruzione, una passata per testata
- [x] 2026-12-08 (`20261208-24 … -28`) Il lucchetto delle note fuori bozza: solo le note da stampare, testata compresa; una nota interna non passa a «si stampa» (D-RD-16). È un montaggio di `trgfn_doc_righe_lock_fuori_bozza`, con un argomento in più nella grammatica per la condizione sulla riga (D-RD-27); sulla fattura il guard di congelamento. Codici `E_NOTA_DOC_NON_BOZZA`, `E_FATTURA_NOTA_CONGELATA`; la condizione la legge `script.fn_doc_lock_condizione_vale`, una per i due lucchetti
- [x] 2026-12-08 (`20261208-31`, `-32`) Le note di riga della fattura generata non si scrivono a mano: le scrive solo la generazione (D-RD-19). La copia la fa il database quando l'attività si lega alla riga (K-4), un guard `a05` su `note_fatture` chiude le altre strade (porte: la copia, il reset del lotto). Codice `E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`
- [x] 2026-12-09 (`20261208-33`, `-34`) `descrizione` su `commesse_attivita` e `attivita_fatturabili` (D-RD-3), `NOT NULL` dopo il riempimento delle righe che esistono; il default dall'articolo dal building block del giro 1, montato senza argomento (le due tabelle non hanno `riga_nr`)
- [x] 2026-12-09 (`20261208-35 … -43`) Le funzioni che generano un documento dall'altro copiano le note di riga (§3.3), revisione del preventivo compresa (B2), col building block `script.fn_note_righe_copia`. Verso la fattura: `fn_upsert_commessa_attivita` legge la descrizione dalla riga sorgente (D-RD-23); `fn_emit_attivita_fatturabili_da_commessa` copia le note della riga sorgente in `note_attivita_fatturabili` (D-RD-22, corregge la D-RD-14). La descrizione le generazioni la copiavano già (§3.3)
- [x] 2026-12-09 (`20261208-41 … -47`) Il numero di riga scritto a mano esce dalle tre funzioni di generazione e dai quattro builder pgTAP del debito residuo del giro 1 (§6)
- [ ] I sei template standard in una versione nuova che stampa le note di riga con `in_stampa = true` (Q-RD-2); il template del reso è fuori da questo brief
- [x] 2026-12-09 pgTAP costruiti per ogni tratta, non confronti sui dati presenti (`vendite/test-righe-catena-descrizione-note-v1`, §11.5)
- [x] 2026-12-09 `/verifica-db` del lotto C: corretto `-33` (la tabella delle righe da `config.fn_sorgente_livelli`)
- [x] 2026-12-09 Lotto C applicato su dbdev, pgTAP verdi, doc rigenerata (Tid)
- [x] 2026-12-09 V-C-1-a, -b, -c (Tid): (a), (a), (a), come proposto (§11.5, «La verifica»)
- [x] 2026-12-09 V-C-1, la correzione (`20261208-53 … -56`): il building block, upsert ed emissione, la riparazione dei dati dei pezzi, un kit nel test della catena, le guide `gestione-commesse`, `fatturazione` e `gestione-listini`; la riga 5-ter del §7 al BE
- [x] 2026-12-09 V-C-1: apply, pgTAP verdi, doc rigenerata, la query dei pezzi del kit a zero righe, commit (Tid; il `/verifica-db` in una sessione nuova saltato)

**Fase 4 — Passo BE/FE** (§7)
- [ ] Un passaggio solo, con l'elenco chiuso del §7

**Fase 5 — Chiusura**
- [ ] Guide aggiornate nello stesso giro (§4); in fatturazione, la nota di testata scritta a mano su una fattura in bozza si perde alla rigenerazione del lotto (D-RD-28)
- [ ] Suite intera, archiviazione

---

## 1. Da dove nasce

Tid, 2026-12-07, dopo aver visto un altro ERP. Ci sono tre funzioni sulle righe di preventivi,
ordini, offerte e degli altri documenti:

1. **L'operatore decide l'ordine delle righe**, spostandole su e giù a video, e la stampa le
   mette nello stesso ordine.
2. **Una nota di riga**, scritta dall'operatore e mostrata sotto la riga scelta.
3. **Una descrizione propria del documento**: si modifica sulla riga, va in stampa e non
   cambia l'articolo.

Le decisioni di Tid nella stessa conversazione:

* `riga_nr` **è la posizione** (D-RD-1). Se una riga si sposta, il suo numero cambia. L'identità
  della riga resta il suo `id`, che è anche ciò a cui puntano i legami fra documenti
  (`preventivo_riga_id`, `sorgente_riga`, fulfillment).
* Le descrizioni si **uniformano** (la lunghezza è la D-RD-2).
* La descrizione modificata **arriva fino alla fattura**.
* Le note di riga si scrivono a video, l'operatore **sceglie se stamparle**, e **arrivano fino
  alla fattura** anche loro.

## 2. Che cosa esiste già

| Oggetto | Che cosa dà oggi | Che cosa manca |
| --- | --- | --- |
| `riga_nr` (ordini, DDT, fatture, resi di vendita; ordini e DDT d'acquisto) | `NOT NULL`, univoco per documento (`uq_*_riga_nr`); la stampa e le viste ordinano già per `riga_nr, id` | non è spostabile: nessun verbo, e l'indice univoco non è differibile |
| `ordine smallint` (preventivi, contratti, eccezioni d'offerta) | una chiave di ordinamento, `DEFAULT 0`, nullable, non univoca | non è una posizione: con tutte le righe a 0 l'ordine è quello dell'`id`. La sua differenza da `riga_nr` è scritta in `script.fn_check_preventivo_emettibile` (2026-08-29) |
| `descrizione` sulla riga | una copia per documento, separata dall'articolo: modificarla non tocca `catalogo.articoli` | lunghezze diverse; la catena si interrompe prima della fattura (§3.3) |
| Note partizionate `vendite.note` (preventivo, offerta, contratto, ordine, DDT, fattura, attività) e `acquisti.note_ordini`, `acquisti.note_ddt` | ancora `RIGA` con `target_riga_id`, `posizione` `BEFORE`/`AFTER`, `seq`, `visibile`, `solo_stampa` | nessuna funzione le porta da un documento al successivo; il significato dei due flag non è scritto (§3.4) |
| BE: `PartitionedNoteRepository` + view generata | elenco, creazione, modifica e cancellazione delle note, già cablati su ordini, DDT e offerte | da verificare su preventivi, contratti e fatture (V-3) |

## 3. Censimento (2026-12-07, sul catalogo e sulla doc auto-generata)

### 3.1 La posizione

| Righe | Colonna | Univoca |
| --- | --- | --- |
| `vendite.ordini_righe`, `ddt_righe`, `fatture_righe`, `resi_righe` | `riga_nr integer NOT NULL` | sì |
| `acquisti.ordini_righe`, `ddt_righe` | `riga_nr integer NOT NULL` | sì |
| `vendite.preventivi_righe`, `contratti_righe` | `ordine smallint DEFAULT 0`, nullable | no |
| `vendite.offerte_commerciali_eccezioni` | `ordine smallint`, nullable | no |

Le tabelle `*_righe_componenti` hanno anch'esse un `ordine`, ma lì l'ordine è quello della distinta
e l'operatore non lo sceglie: sono **fuori perimetro**.

### 3.2 La descrizione

| Righe | Oggi |
| --- | --- |
| `vendite.preventivi_righe` | `varchar(200)`, **nullable** |
| `vendite.ordini_righe`, `ddt_righe`, `fatture_righe` | `varchar(150) NOT NULL` |
| `vendite.resi_righe` | `varchar(255) NOT NULL` |
| `acquisti.ordini_righe`, `ddt_righe` | `varchar(150) NOT NULL` |
| `vendite.contratti_righe`, `offerte_commerciali_eccezioni` | **nessuna colonna** |
| `catalogo.articoli` (la sorgente di default) | `varchar(150) NOT NULL` |

⚠️ **Controesempio di struttura, non di dati**: `fn_push_preventivo_a_ordine` copia la descrizione
del preventivo (fino a 200 caratteri) sulla riga d'ordine (fino a 150). Una descrizione di
preventivo oltre i 150 caratteri fa fallire lo smistamento con un errore di lunghezza, non con un
messaggio di dominio. Il modello lo ammette oggi, a prescindere da quante righe lo producano.

### 3.3 La catena della descrizione, tratta per tratta

| Tratta | Chi la fa | La descrizione |
| --- | --- | --- |
| preventivo → ordine | `vendite.fn_push_preventivo_a_ordine` | ✅ copiata; se manca, quella dell'articolo |
| preventivo → revisione | `vendite.fn_crea_revisione_preventivo` | ✅ copiata |
| offerta → ordine | `vendite.fn_genera_ordine_da_offerta` | ✅ dall'espansione (`fn_offerta_righe_espanse`) |
| offerta → contratto | `vendite.fn_push_offerta_a_contratto` | ⛔ il contratto non ha la colonna |
| ordine → DDT | `vendite.fn_genera_ddt_da_ordine` | ✅ copiata |
| reso → DDT di riconsegna | `vendite.fn_genera_ddt_riconsegna` | ✅ copiata |
| DDT → reso | `vendite.fn_conferma_reso` e verbi del reso | da confermare (V-1) |
| documento → attività di commessa | `vendite.fn_upsert_commessa_attivita`, dalle liste `fn_list_{preventivi,ordini,ddt,contratti,consumi}_da_pushare` | ⛔ **si perde**: `commesse_attivita` non ha la colonna |
| commessa → attività fatturabile | `vendite.fn_emit_attivita_fatturabili_da_commessa` | ⛔ `attivita_fatturabili` non ha la colonna |
| attività → riga di fattura | BE, `pipeline_repository.list_attivita_da_fatturare` | ⛔ **dall'anagrafica**: `JOIN catalogo.articoli art … art.descrizione` |
| fattura → nota di credito | `fn_popola_fatture_rettifiche` e la pipeline | da confermare (V-1) |
| ordine d'acquisto → DDT d'acquisto | nessuna funzione DB la scrive | da censire lato BE (V-2) |

**Esito**: oggi la descrizione modificata arriva fino al DDT. In fattura arriva quella
dell'anagrafica, perché la catena passa dalla commessa e lì la colonna non c'è. «Arriva fino alla
fattura» è quindi un **pezzo da costruire**, non una cosa che c'è già.

Le attività portano già la provenienza (`sorgente_tipo_id`, `sorgente_id`, `sorgente_riga`):
quindi la riga di partenza si ritrova. La D-RD-3 sceglie se la descrizione si **copia** lungo la
catena o si **rilegge** dalla provenienza.

### 3.4 Le note di riga

* Ci sono già tutte le colonne che servono. Il `CHECK` combinato di ogni partizione tiene insieme
  `anchor_tipo = 'RIGA'`, `target_riga_id` e `posizione IN ('BEFORE','AFTER')`, e la FK
  `target_riga_id → <documento>_righe(id)` tiene la riga.
* ⚠️ **La FK sulla riga non garantisce che la riga sia di quel documento.** Una nota con
  `target_id = 1` e `target_riga_id` di una riga del documento 2 supera il `CHECK` e la FK. Il BE lo
  controlla (`riga_belongs_to_parent`), il DB no. È il difetto S-A10 del magazzino, anche sulle
  vendite.
* **Nessuna funzione DB copia una nota** da un documento al successivo (le funzioni del §3.3 non
  toccano `vendite.note`). Fra le partizioni c'è `note_attivita_fatturabili`: è un ponte possibile
  verso la fattura, ma oggi nessuno lo usa.
* **Il reso non ha la sua partizione di note** (D-RD-8).
* `visibile` e `solo_stampa` sono senza `COMMENT`. Due booleani danno quattro combinazioni, e cosa
  vuol dire «non visibile ma solo in stampa» non è scritto da nessuna parte. Tid chiede una sola
  scelta: la nota si stampa o no (D-RD-5).
* Nella pagina [vendite/note](/dbzero/vendite/manual/note) è segnato da tempo un aperto:
  «se le note devono essere immutabili dopo l'emissione, valuta un trigger». Oggi una nota di una
  fattura emessa si può ancora modificare. Se la nota va in stampa, la stampa di una fattura emessa
  cambia (D-RD-9).

### 3.5 `riga_nr`: chi lo assegna, chi lo legge

**Chi lo assegna** su una riga inserita a mano: il backend, con
`SELECT COALESCE(MAX(riga_nr), 0) + 1`. È la stessa regola copiata in quattro repository
(`ordini_repository`, `ddt_repository`, `resi_repository`, `pipeline_repository`), e senza lucchetto
sulla testata: due inserimenti concorrenti sullo stesso documento si scontrano sull'indice univoco.
Le funzioni DB che generano un documento lo numerano da sé (`v_riga_nr + 1`, `row_number()`,
`ordinality`). Con la regola del 2, è un building block DB da estrarre, e le copie BE si ritirano
nello stesso giro (fase 3, §7).

**Chi lo legge** (50 oggetti fra funzioni e viste, 2026-12-07). Lo usano per due cose:

* **ordinare** (viste di dettaglio, `vw_fattura_righe_esposte`, generazione dei documenti a
  valle): vogliono proprio la posizione, e restano coerenti;
* **dire «la riga N»** nei messaggi (`fn_check_*_emettibile`, guard di transizione): leggono la
  posizione **nel momento del messaggio**, ed è ciò che l'operatore vede a video. Restano coerenti.

Nessun lettore usa `riga_nr` come **chiave** di un legame fra documenti: i legami passano dall'`id`
(`preventivo_riga_id`, `ordine_riga_id`, `sorgente_riga`). Quindi D-RD-1 non rompe nessun legame.

### 3.6 Verifiche (fatte il 2026-12-07)

* **V-1 Reso e nota di credito.** Il backend crea la riga del reso come **copia** della riga del DDT,
  descrizione compresa (`resi_repository`, «snapshot dalla riga DDT»): la tratta DDT → reso è a
  posto. Le note del DDT non passano: si aggiunge la copia, nel BE (§7). La nota di credito di un
  reso nasce da `fn_accredita_riga_reso`, che scrive un'**attività di commessa** con
  `fattura_riga_rettificata_id`: passa dalla commessa, quindi la D-RD-3 la copre già. La sua
  descrizione è quella della riga di fattura rettificata.
* **V-2 Acquisti.** Oggi nessuno scrive righe d'acquisto: né una funzione DB né il backend
  (`backend/apps/acquisti` è solo l'ossatura). Le tabelle (`acquisti.ordini_righe`, `ddt_righe`,
  `note_ordini`, `note_ddt`) **escono dal perimetro** (Tid, 2026-12-07: «per acquisti metti tutto
  nel documento acquisti, lo faremo dopo»): struttura e regole sono passate ad
  [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) §9-quater, e si fanno
  coi lotti di quell'analisi. I building block di questo brief nascono generici, così gli acquisti
  li agganciano senza riscriverli.
* **V-3 Note nel BE.** `note_repositories.py` ha un repository per preventivo, contratto, offerta,
  ordine, DDT e fattura, ma solo ordini, DDT e offerte hanno le rotte cablate (`urls_*`). Preventivi,
  contratti e fatture vanno cablati (§7). Il reso non ha la partizione (D-RD-8).
* **V-4 Una riga di fattura raggruppa più attività.** `FattureRigheService._aggrega` fonde le
  attività con la stessa chiave (fattura, articolo, prezzo, unità di misura, competenza, kit,
  rettifica) in **una** riga, e la descrizione è quella della **prima attività** del gruppo
  (oggi tutte uguali, perché sono dell'anagrafica). Le righe sono poi ordinate per **codice
  articolo** (`_chiave_ordinamento`, decisione di Tid del 2026-08-31: prima era l'UUID,
  «deterministico e illeggibile»). Con la descrizione e le note che arrivano dai documenti nascono
  tre domande, D-RD-10 … D-RD-12. ⚠️ La riga 5 del §7, scritta prima di questa verifica, diceva
  «l'ordine segue la sorgente»: era una **revoca** della decisione del 2026-08-31 non dichiarata.
  È ritirata, e la scelta torna a Tid (D-RD-12).

## 4. Guide verificate (2026-12-07)

| Guida o nota di dominio | Esito |
| --- | --- |
| [gestione-preventivi](../../../guide/gestione-preventivi.md) | **guida indietro**: dice cosa viaggia con la riga verso l'ordine (la data, §«La data di consegna richiesta»), non dice niente di posizione, descrizione e note. Si aggiorna nel giro |
| [gestione-ordini](../../../guide/gestione-ordini.md) §3.2, §3.4 | **guida indietro**: nomina `descrizione` e le note partizionate, ma non la posizione né che cosa passa al DDT |
| [gestione-ddt](../../../guide/gestione-ddt.md) §3.5 | **guida indietro**: stessa cosa |
| [fatturazione](../../../guide/fatturazione.md) | **guida indietro**: da dove nasce la descrizione della riga di fattura non è scritto. Non c'è una decisione da revocare: l'anagrafica è un default implicito della pipeline |
| [gestione-contratti](../../../guide/gestione-contratti.md) | **guida indietro** se D-RD-6 aggiunge descrizione e posizione al contratto; altrimenti coerente. ⚠️ Corretto dal §8 (A1): con la D-RD-6 com'è scritta, **lo sviluppo la contraddice** (§2.2: la riga è un modificatore del listino). ✅ Con la D-RD-13 (a), 2026-12-07: **coerente**, il contratto non cambia |
| [gestione-listini](../../../guide/gestione-listini.md) | **coerente**: cita `contratti_righe` per i prezzi, che il brief non tocca. ⚠️ Corretto dal §8 (A1): il brief tocca `contratti_righe` (posizione e descrizione); l'esito dipende dalla D-RD-13. ✅ Con la D-RD-13 (a), 2026-12-07: **coerente** |
| [statistiche-del-planner](../../../guide/statistiche-del-planner.md) | **coerente**: legge le quantità del DDT |
| [acquisti/_dominio-acquisti](../../../dbzero/acquisti/_dominio-acquisti.md) | **fuori perimetro** dal 2026-12-07: si aggiorna col cantiere degli acquisti (§9-quater dell'analisi) |
| [gestione-commesse](../../../guide/gestione-commesse.md) §2 | ✅ aggiunta il 2026-12-07 (§10, C9). **guida indietro**: descrive `fn_upsert_commessa_attivita` e ciò che l'attività porta con sé; non nomina la descrizione, che con la D-RD-3 e la D-RD-23 la funzione legge dalla riga sorgente. Si aggiorna nel giro 2 |
| [uso-di-obsoleto](../../../guide/uso-di-obsoleto.md) | ✅ aggiunta il 2026-12-07. **coerente**: cita `commesse_attivita` per l'articolo delle righe `ONERE`, che il brief non tocca |
| `catalogo/_note-partizioni`, `magazzino/_note-partizioni`, `magazzino/_dominio-magazzino` | ✅ aggiunte il 2026-12-07. **coerenti**: descrivono le partizioni e non nominano i due flag. Esito dato sulla ricerca dei nomi (`visibile`, `solo_stampa`, stampa), non su una lettura intera |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §«vesti», [automazione-db](../../../guide/automazione-db.md) §FK delle partizioni, [cruscotti-fatturazione](../../../guide/cruscotti-fatturazione.md) | ✅ aggiunte dalla verifica del giro 1, 2026-12-08. **coerenti**: la prima elenca `rls_note_cliente` fra le policy della veste e non dice che cosa filtra; la seconda: il legame dell'attivo di `note_resi` lo dà la regola delle partizioni (lo monta `ci_apply`); la terza legge le viste del cruscotto, ricreate con gli stessi corpi |
| Passo BE/FE delle righe 5-bis e 5-ter (verifica del 2026-12-09) | **coerenti** [fatturazione](../../../guide/fatturazione.md), [gestione-preventivi](../../../guide/gestione-preventivi.md), [modello-documento-di-vendita](../../../guide/modello-documento-di-vendita.md) e le due `_note-partizioni`: nessuna dice chi assegna `riga_nr`, come la pipeline lega l'attività alla riga, né i flag delle note dell'API. Era **indietro** la pagina tecnica `backend/catalogo/manual/api_catalogo.md` (body delle note d'articolo con `visibile`/`solo_stampa`), corretta nello stesso giro |
| [modello-documento-di-vendita](../../../guide/modello-documento-di-vendita.md), regola 7 | ✅ aggiunta il 2026-12-07. **guida indietro**: «fuori dalla bozza il documento è fermo» non dice delle note; con la D-RD-16 la nota che si stampa è contenuto del documento e si ferma, la nota interna no. Si aggiorna nel giro 2 |

**Orfani**: `vendite.note_ddt`, `note_fatture`, `note_preventivo` e `resi_righe` non li cita
nessuna guida. Le note hanno solo la pagina `dbzero/vendite/manual/note.md`, che è tecnica.
Le note di riga sono un concetto che l'operatore usa, quindi manca **una guida delle righe del
documento** (posizione, descrizione, note, cosa viaggia lungo la catena). Proposta: scriverla come
esito di questo brief, al posto di ripetere lo stesso paragrafo in cinque guide. Decide Tid (D-RD-9-bis,
nella fase 5).

## 5. Decisioni

| # | Domanda | Proposta | Stato |
| --- | --- | --- | --- |
| D-RD-1 | Che cos'è `riga_nr` | La posizione nel documento, spostabile; l'identità è l'`id` | ✅ Tid 2026-12-07 |
| D-RD-2 | Lunghezza unica della descrizione: 150 o 200 | **200**, `NOT NULL` ovunque. Con 150 il preventivo perderebbe 50 caratteri che oggi ammette, e la descrizione di riga deve poter essere **più lunga** di quella dell'articolo (150): è il motivo per cui la si modifica. Il reso scende da 255 a 200: la riceve dal DDT, quindi non gli serve di più. Il preventivo diventa `NOT NULL`: una riga senza descrizione prende quella dell'articolo quando nasce, come fa già lo smistamento | ✅ Tid 2026-12-07, come proposto |
| D-RD-3 | Come arriva la descrizione in fattura | **(a) si copia**: colonna `descrizione` su `commesse_attivita` e `attivita_fatturabili`, scritta da `fn_upsert_commessa_attivita` con la descrizione della riga sorgente (dell'articolo per consumi e oneri), e letta dalla pipeline al posto di `art.descrizione`. È lo stesso schema del prezzo (`prezzo_snapshot`): la fattura dice ciò che il documento ha venduto. (b) si rilegge dalla provenienza in fattura: niente colonne nuove, ma la pipeline deve conoscere ogni tipo di sorgente, e consumi e oneri non hanno una riga sorgente con la descrizione | ✅ Tid 2026-12-07, come proposto |
| D-RD-4 | Quali note di riga viaggiano, e come | **Tutte le note di riga** della riga sorgente si copiano sulla riga nuova, col loro flag di stampa: la scelta di stamparle l'ha già fatta l'operatore. Fra documenti (preventivo → ordine → DDT, offerta → ordine/contratto, reso → DDT) le copiano le funzioni DB del §3.3. Verso la fattura le legge la pipeline dalla **provenienza** dell'attività e le scrive in `note_fatture`: le note non passano dalla commessa. Le note di **testata** non viaggiano: sono del documento | ✅ Tid 2026-12-07, come proposto. ⚠️ Messa in discussione dal §8 (A2, D-RD-14; B2: manca la revisione del preventivo). ✅ **Corretta dalla D-RD-14 (b)**, 2026-12-07: verso la fattura le note si copiano sull'attività quando nasce, non le rilegge la pipeline; la revisione del preventivo copia le note |
| D-RD-5 | Il flag «si stampa» | **Un solo significato**: `visibile` = la nota si stampa (a video si vede sempre, con un'icona se non si stampa). `solo_stampa` si ritira, dopo aver censito i lettori (V-3). In alternativa, si scrive il `COMMENT` delle due colonne e restano tutte e due | ✅ Tid 2026-12-07, come proposto. ⚠️ **Riaperta** dalla D-RD-21 punti 1-2 (§8.5): oggi le due colonne hanno significati diversi. ✅ **Confermata e precisata dalla D-RD-21 punti 1-2**, Tid 2026-12-07: un solo flag, che si chiama `in_stampa` (non `visibile`); la nota si vede sempre a video; vale per **tutte** le famiglie di note, non solo le vendite |
| D-RD-6 | Contratti ed eccezioni d'offerta | **Sì a posizione e descrizione** anche lì: un'offerta e un contratto si stampano come gli altri documenti, e l'offerta passa la descrizione all'ordine e al contratto | ⚠️ **Riaperta** dal §8 (A1, D-RD-13): la premessa contraddice gestione-contratti §2.2. ⛔ **Superata dalla D-RD-13 (a)**, 2026-12-07: contratti ed eccezioni d'offerta restano come oggi |
| D-RD-7 | Quando si può spostare una riga | **Solo quando le righe sono modificabili**, cioè sotto il lucchetto `a05` di oggi (bozza). Un documento emesso ha la sua stampa, e non si rinumera | ✅ Tid 2026-12-07, come proposto |
| D-RD-8 | Le note del reso | Una partizione `note_resi`, come gli altri documenti (un tipo di nota è una riga di `tipi_entita.csv` più la sua partizione) | ✅ Tid 2026-12-07, come proposto |
| D-RD-9 | Note di un documento emesso | Seguono il lucchetto delle righe: fuori bozza non si scrivono e non si cancellano. Chiude l'aperto di `manual/note.md` | ✅ Tid 2026-12-07, come proposto. ⚠️ Messa in discussione dal §8 (A4, D-RD-16). ✅ **Corretta dalla D-RD-16 (b)**, 2026-12-07: il lucchetto vale per le note da stampare, testata compresa |

| D-RD-10 | Due attività dello stesso gruppo con descrizioni **diverse** | **La descrizione entra nella chiave di raggruppamento**: con descrizioni uguali le attività si fondono come oggi, con descrizioni diverse diventano due righe. L'alternativa, una descrizione scelta fra le altre, ne perde una senza dirlo | ✅ Tid 2026-12-07, come proposto |
| D-RD-11 | Le note di riga su una riga di fattura che raggruppa più attività | **Tutte le note delle righe sorgente** vanno sulla riga di fattura, nell'ordine delle attività e poi del loro `seq`; due note con lo stesso testo e la stessa posizione si scrivono una volta sola | ✅ Tid 2026-12-07, come proposto. ⚠️ Con la D-RD-10, messa in discussione dal §8 (A3, D-RD-15). ✅ **Completata dalla D-RD-15 (a)**, 2026-12-07: le note entrano nella chiave di raggruppamento, quindi su una riga fusa le note sono le stesse |
| D-RD-12 | L'ordine delle righe in fattura | **Resta quello del 2026-08-31 (codice articolo)**: una fattura raccoglie più documenti, e ordinarla per sorgente spezzerebbe lo stesso articolo in punti diversi. Sulla fattura generata lo spostamento a mano **non c'è**: la rigenerazione di un lotto in bozza ricalcola `riga_nr` e cancellerebbe l'ordine scelto. La posizione scelta dall'operatore vale sui documenti che compone lui (preventivo, offerta, contratto, ordine, DDT, reso) | ✅ Tid 2026-12-07, come proposto |

Fuori perimetro, da dire in chiaro: nella **fattura elettronica** la nota di riga non ha un campo
suo. Se deve entrare nell'XML (riga descrittiva, `AltriDatiGestionali`) è una decisione a parte,
del tracciato. Qui la nota va nella stampa.

## 6. Giri

Via di Tid e range il 2026-12-08: `20261208-08 … -40`; il giro 1 ha usato `-08 … -17`, i segnaposto `-18 … -40` sono tolti a fine giro (il giro 2 chiede il suo range). ⚠️ Fino al 2026-12-08 qui c'era «nessun range ancora».

Via di Tid al giro 2 e range il 2026-12-08: `20261208-19 … -58` («parti dal primo numero disponibile e blocca il range che ti serve»), occupato subito coi segnaposto in `20_code/vendite/`. I lotti A e B hanno usato `-19 … -32`; i segnaposto `-33 … -58` sono tolti il 2026-12-08 su richiesta di Tid, e il lotto C chiede il suo range.

**Giro 1, scritto, provato e applicato il 2026-12-08** (scratch da zero e dbdev; pgTAP verdi):

| changeSet | Che cosa |
| --- | --- |
| `00_schema/vendite/20261208-08` | `preventivi_righe`: `riga_nr` al posto di `ordine` (righe esistenti numerate `ordine NULLS LAST, id`, trigger spenti per quella sola istruzione), indice univoco; `descrizione varchar(200) NOT NULL` sulle cinque righe di vendita e su `kit_descrizione_padre`; le 18 viste che poggiano sulle colonne e `fn_resi_da_accreditare` ricreate |
| `20_code/script/20261208-09`, `-12`; `20_code/vendite/20261208-10`, `-11` | Le quattro funzioni che leggevano `ordine`: emettibilità del preventivo, revisione, push all'ordine (non scrive più il numero: il suo `row_number` è ritirato), prezzi autorizzati |
| `20_code/script/20261208-13` | Il building block della riga in coda: `script.trgfn_righe_default_posizione_descrizione` (`BEFORE INSERT`, `a01`) e la lettura `script.fn_riga_posizione_in_coda` (DEFINER, lucchetto della testata), sulle cinque righe di vendita. Sotto `FORCE ROW LEVEL SECURITY` la coda tace e parla la policy |
| `00_schema/vendite/20261208-14` | Note di vendite, acquisti, magazzino, catalogo: `visibile` → `in_stampa`, `solo_stampa` ritirata, i `NOT NULL` rinominati, le 6 viste ricreate |
| `00_schema/vendite/20261208-15` | Le tre policy del cliente sulle note: `in_stampa IS TRUE` |
| `00_schema/vendite/20261208-16`; `20_code/script/20261208-17` | `vendite.note_resi`, e il suo ramo nello smistatore del padre |

**Il primo migrate su dbdev si è fermato sul `-14`** (2026-12-08): le partizioni agganciate dopo
portano un nome proprio del `NOT NULL` (`note_attivita_fatturabili_visibile_not_null`), e PostgreSQL
rinomina un vincolo ereditato solo se il nome è uguale su tutto l'albero; sullo scratch i nomi erano
uguali e il difetto non si vedeva. Il `-14` (non pushato) rifà il `NOT NULL` dal padre col nome nuovo
(`DROP NOT NULL`, `ADD CONSTRAINT note_in_stampa_not_null`): lo ereditano tutte le partizioni. Lo
scratch rifatto da zero, dbdev ripartito dal `-14`.

⚠️ **Dopo il migrate, `db-ci-apply`** (su dbdev; in CI lo fa la pipeline): le 24 viste ricreate
nascono coi privilegi di default dello schema, che danno all'app anche `INSERT`, `UPDATE`,
`DELETE`, e la passata `ci_apply` (`20260205-41`, il ramo per tipo) li toglie; le automazioni
montano su `vendite.note_resi` audit, `tx_id` e il legame dell'attivo verso `resi_righe`. Prima
della passata sono rossi `dbops/test-viste-app-solo-select-v1` (1) e
`dbops/test-automazione-attivo-senza-filtro-nome-v1` (1): è la finestra di dev, non un difetto.
Provato sullo scratch con i quattro `90_end/ci_apply` in coda: verdi.

pgTAP nuovi o allargati: `vendite/test-righe-posizione-in-coda-v1` (il building block),
`rls/test-rls-ordini-satelliti` test 10 (il cliente e le note interne), `rls/test-rls-resi-satelliti`
test 1, 2 e 11 (`note_resi`), `rls/test-rls-note-padre` test 3 (le partizioni contate dal catalogo).
Verifica del 2026-12-08: `rls/test-rls-fatture-residuo` test 13 (il cliente e le note interne della
fattura, dalla partizione: la policy `rls_note_fatture_ba_ownership` non aveva un caso costruito).
⛔ La pipeline di fatturazione lega le attività alla riga per `riga_nr`, che dal `-13` decide il DB:
richiesta BE al §7 riga 1-bis, da fare col giro 1 e non dopo il giro 2.
Adeguati gli altri che scrivevano `ordine`, i due flag o un `riga_nr` a mano poi cercato per numero.

**Deviazione dal piano, 2026-12-08**: la descrizione su `commesse_attivita` e
`attivita_fatturabili` (D-RD-3) passa al giro 2. Il suo `NOT NULL` ha bisogno degli scrittori
(`fn_upsert_commessa_attivita`, `fn_emit_attivita_fatturabili_da_commessa`), che il giro 2 riscrive
comunque per D-RD-22 e D-RD-23: scriverli due volte non serve, e la colonna senza chi la riempie
violerebbe il §9.5.

**Debito residuo del giro 1** (elenco chiuso, censito su dbdev il 2026-12-08 dai corpi che
nominano `riga_nr` nell'`INSERT` delle cinque righe): `vendite.fn_genera_ddt_da_ordine`,
`vendite.fn_genera_ddt_riconsegna`, `vendite.fn_genera_ordine_da_offerta`, e i builder pgTAP
`dbops.fn_pgtap_crea_ddt_senza_ordine`, `fn_pgtap_crea_ordine_con_righe`, `fn_pgtap_crea_reso`,
`fn_pgtap_fattura_attivita`. Scrivono ancora un numero di riga: non sbagliano, perché il building
block lo sostituisce, ma sono copie della regola che il giro 1 ha messo nel DB. Le tre funzioni si
ritirano nel giro 2, quando si riscrivono per copiare descrizione e note; i builder con loro. Il
push (`fn_push_preventivo_a_ordine`) è già ritirato nel `-11`.

* **Giro 1, struttura**: le colonne di D-RD-2, D-RD-3, il flag `in_stampa` su tutte le famiglie di note (D-RD-5, D-RD-21) e la partizione di D-RD-8,
  e il building block che riempie `riga_nr` e la descrizione quando la riga nasce senza (trigger
  `BEFORE INSERT`, Tid 2026-12-07, §9.5): il `NOT NULL` non arriva mai senza chi lo riempie. Le
  quattro copie BE di `MAX(riga_nr) + 1` (§3.5) si ritirano nel passo BE/FE (§7, riga 1); fino ad
  allora il numero che scrivono lo sostituisce il trigger (D-RD-26). ⚠️ Fino al 2026-12-07 qui
  c'era «il trigger non le tocca»: corretto dalla D-RD-26.
  La conversione `ordine → riga_nr`, solo sui preventivi (D-RD-13), riempie le righe esistenti con `row_number()` sull'ordinamento di
  oggi (`ordine NULLS LAST, id`) e poi aggiunge `NOT NULL` e l'indice univoco. Il DDL di partenza
  si prende dalla doc auto-generata o dal catalogo, non dagli YAML.
* **Giro 2, verbi e catena**: i building block (spostamento, rinumerazione alla cancellazione,
  appartenenza della nota alla testata), il lucchetto delle note (D-RD-16), le note di riga della
  fattura scritte solo dalla generazione (D-RD-19) e le funzioni del §3.3 con le note
  sull'attività (D-RD-14). Lo storico scrive due righe per riga spostata: accettato (D-RD-17). Lo spostamento rinumera in due
  passate (prima in negativo, poi la posizione finale) sotto `FOR UPDATE` della testata, così
  l'indice univoco resta com'è e non serve renderlo differibile.

## 7. Passo BE/FE (elenco chiuso, dopo il giro 2)

1. **Ritirare le quattro copie** di `MAX(riga_nr) + 1` (`ordini_repository`, `ddt_repository`,
   `resi_repository`, `pipeline_repository`): `riga_nr` lo assegna il DB.
   ✅ **Fatto il 2026-12-09** (team BE/FE): ritirate `next_riga_nr` di ordini, DDT e resi,
   `get_next_fattura_riga_nr` e `get_max_riga_nrs` della pipeline; le `INSERT` non nominano più
   `riga_nr` (anche la parte di plafond, `insert_parte_plafond`, quinta copia non censita qui).
   Il reso creato con le righe le inserisce una per volta nell'ordine del payload: la coda le
   numera in quell'ordine. Verificato su dbdev che nessuna delle cinque tabelle righe è `FORCE
   ROW LEVEL SECURITY`, il solo caso in cui la coda tace.
1-bis. ⛔ **Dal giro 1, non dopo il giro 2: la pipeline non correla più per `riga_nr`** (verifica
   del 2026-12-08). `backend/apps/vendite/db/pipeline_repository.py`,
   `batch_insert_righe_and_mark`: le righe di fattura entrano con un `riga_nr` calcolato in
   Python (`fatture_righe_service`, `riga_nr_counters` da `get_max_riga_nrs`), e le attività si
   legano alla riga con `JOIN att_input a ON a.fattura_id = i.fattura_id AND a.riga_nr = i.riga_nr`
   sul `RETURNING`. Dal `20261208-13` il numero lo sostituisce la coda del DB: oggi coincide perché
   `MAX` e ordine di arrivo coincidono, ma se divergono (un inserimento concorrente sulla stessa
   fattura, un piano che non segue l'ordine dell'`unnest`) l'attività finisce **in silenzio sulla
   riga sbagliata**, dove prima l'indice univoco rifiutava. Si correla con una chiave che il DB
   non riscrive (l'ordinale dell'input riportato nel `RETURNING`, per esempio via `meta` o una
   `WITH ORDINALITY` con un `INSERT` per riga), e poi si ritira la copia della riga 1. Elenco
   chiuso: `pipeline_repository.batch_insert_righe_and_mark`, `get_max_riga_nrs`,
   `fatture_righe_service` (il ciclo che riempie `righe_nrs` e `att_riga_nrs`).
   ✅ **Fatto il 2026-12-09** (team BE/FE), con una terza strada rispetto alle due proposte:
   l'`id` della riga si **preassegna** nel CTE dalla sequenza della tabella
   (`nextval(pg_get_serial_sequence('vendite.fatture_righe', 'id'))`, CTE `MATERIALIZED`;
   `id` è identity `BY DEFAULT`), e le attività portano l'**ordinale** della riga nell'input
   (`WITH ORDINALITY`) al posto di `riga_nr`. La correlazione è ordinale → id preassegnato, con
   un JOIN su `inserted` perché si leghino solo righe scritte davvero: nessuna chiave tecnica in
   `meta`, e un solo round-trip come prima. L'`INSERT` esce in `ORDER BY ord`, che è l'ordine in
   cui la coda numera le righe: resta l'ordinamento deterministico dei gruppi. Presidio:
   `vendite/tests/db/test_fatture_righe_scrittura_db` test 3 (attività passate in ordine
   incrociato, una riga già presente sulla fattura: ognuna sulla sua riga, `riga_nr` 2 e 3).
2. **Spostare una riga**: un endpoint per documento che chiama il verbo, e a video le frecce su/giù
   (o il trascinamento) nella griglia delle righe, attive solo quando le righe sono modificabili.
   Il verbo (giro 2, `20261208-23`): `vendite.fn_documento_riga_sposta(documento, riga_id,
   posizione)`, con `documento` uno fra `PREVENTIVO`, `ORDINE_VENDITA`, `DDT_VENDITA`,
   `RESO_VENDITA`; restituisce la posizione finale. Chiede il livello `TUTTO` sull'oggetto del
   documento. Errori: `E_RIGA_POSIZIONE_FUORI_DOCUMENTO` (posizione fuori da 1 … numero di righe),
   `E_<DOC>_RIGA_NON_TROVATA` (anche la riga fuori perimetro), `E_RIGA_DOC_NON_BOZZA` (righe non
   modificabili), `E_VALIDAZIONE` (documento fuori elenco), `E_PERMESSO_NEGATO`. Un `UPDATE` di
   `riga_nr` dall'app riceve `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`; una cancellazione di righe
   rinumera da sola le successive.
2-bis. **Codici d'errore nuovi** (giro 2): `E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE` (riga 5),
   `E_RIGA_POSIZIONE_SOLO_DAL_DATABASE`,
   `E_RIGA_POSIZIONE_FUORI_DOCUMENTO`, `E_RESO_RIGA_NON_TROVATA`, `E_NOTA_DOC_NON_BOZZA` (fuori
   bozza una nota da stampare non si aggiunge, non si cambia, non si toglie, e una interna non
   diventa da stampare), `E_FATTURA_NOTA_CONGELATA` (lo stesso sulla fattura congelata). Il file dei codici del BE che la
   CI confronta col catalogo si rigenera.
3. **Note di riga a video**: sotto la riga a cui sono ancorate (`BEFORE` sopra, `AFTER` sotto),
   con creazione e modifica dal menu di riga, e il flag `in_stampa` (D-RD-5, D-RD-21): la nota si
   vede sempre a video, con un'icona quando non si stampa. Le note sono esposte su tutti i documenti del perimetro (V-3). Fuori bozza si
   modificano solo le note che non si stampano (D-RD-16); sulle righe della fattura generata le
   note di riga non si scrivono a mano (D-RD-19).
4. **Descrizione modificabile** nel form di riga, a 200 caratteri, sui documenti del perimetro
   (non contratti ed eccezioni d'offerta, D-RD-13).
5. **Pipeline di fatturazione**: la descrizione dall'attività (D-RD-3) e nella chiave di
   raggruppamento (D-RD-10); le note di riga dell'attività (`note_attivita_fatturabili`, D-RD-14)
   nella chiave di raggruppamento (D-RD-15). ⭐ **Le note sulla riga di fattura le copia il
   database** (K-4, giro 2, `20261208-32`): quando la pipeline scrive `fattura_riga_id`
   sull'attività, le note dell'attività finiscono sulla riga, una volta sola. La pipeline **non**
   le scrive, e se ci prova il database la ferma (`E_FATTURA_NOTA_RIGA_SOLO_DALLA_GENERAZIONE`):
   una copia delle note di riga in `note_fatture` scritta dal BE, se c'è, si ritira. ⭐ Dal lotto C
   (`20261208-33`, `-37`) l'attività ha la sua `descrizione` (`NOT NULL`, dalla riga di commessa,
   che la prende dalla riga di documento) e le sue note di riga, scritte dall'emissione. Elenco
   chiuso del lato BE: `fatture_righe_service.py`, la riga che oggi scrive
   `descrizione=attivita.articolo_descrizione` (la riga di fattura deve prendere
   `attivita_fatturabili.descrizione`), e la lettura dell'attività che porta quel campo
   (`pipeline_repository`). Nessuno scrittore BE di `commesse_attivita` o `attivita_fatturabili`
   fuori dalle madri (grep del 2026-12-09). L'ordine delle righe secondo D-RD-12, poi
   la descrizione, poi l'ordine di arrivo (D-RD-21). ⭐ **I pezzi di un kit** (V-C-1, `20261208-53 …
   -56`): la loro attività ha la descrizione del suo articolo e nessuna nota di riga; il nome del kit
   resta nella riga di testa (`kit_descrizione_padre`), come oggi. ⚠️ Fino al 2026-12-07 qui c'era «la copia
   delle note di riga dalla provenienza (D-RD-4, D-RD-11)»: superata dalla D-RD-14. ⚠️ Fino alla V-4 qui c'era «segue la sorgente»: ritirato
   (§3.6).
5-ter. **Le note di riga del kit in fattura** (V-C-1-c (a), Tid, 2026-12-09): le note scritte sulla
   riga del kit nel documento non scendono sui pezzi, e oggi non arrivano in fattura. La riga di
   testa del kit la compone la pipeline (`kit_descrizione_padre`, `kit_key`): proporre al team DB
   la forma con cui le prende (la riga di testa non è una riga di `fatture_righe` a cui ancorare una
   nota). Elenco chiuso del lato BE: il servizio che compone la testa del kit
   (`fatture_righe_service`, `BoMComponentExpander`); nessuna scrittura di note dal BE (riga 5).
5-bis. **Reso**: la copia delle note di riga del DDT sulla riga del reso, come già fa con la
   descrizione (V-1). **Note**: le rotte per preventivi, contratti e fatture (V-3).
6. **Stampe**: portare le note di riga nei dati della stampa (per riga, con `posizione`, `seq` e
   `in_stampa`). I template standard che le stampano li pubblica la sessione DB nel giro 2
   (Q-RD-2); il template del reso è fuori da questo brief. ⚠️ Fino al 2026-12-07 la riga affidava
   al BE/FE le stampe per intero (C8).
7. **Guide**: le sezioni applicative indicate al §4.

8. **Garanzie ritirate** (§9): censisci i lettori di `riga_nr` che contano sulla sua **stabilità**
   (ristampa fedele, storico, selezione a video, export), quelli della colonna `ordine` dei
   preventivi (contratti ed eccezioni d'offerta la tengono, D-RD-13), e chi scrive
   `preventivi_righe.descrizione` a NULL. Si fa all'arrivo del giro (`/arrivi-db`), prima di
   cominciare.
   ✅ **Censito il 2026-12-09** (team BE/FE). Stabilità di `riga_nr`: l'unico lettore che ci
   contava era la pipeline (riga 1-bis, corretta). Gli altri lo leggono al momento per
   **ordinare** (liste righe, smistamento, situazione merce, prelievi e rientri, legami
   dell'annullo) o per **mostrarlo** («riga 3» in dialog e voci di prelievo/rientro): non
   ne dipendono, perché non lo conservano. La ristampa fedele legge la fotografia salvata
   (`documenti_generati.context_json`), non rilegge la riga. Nessun export né storico applicativo
   correla per numero. Colonna `ordine` dei preventivi: riga 8-ter. Descrizione a NULL: in
   creazione la riempie il trigger; in modifica il FE manda `null` e il DB la rifiuta col 23502,
   che il traduttore porta al form col campo `descrizione` (nessun 500).
8-bis. **Area clienti** (D-RD-24): censisci se e dove il cliente legge le note di ordini e fatture;
   dal giro 1 il DB gli restituisce solo quelle con `in_stampa = true`.
   ✅ **Censito il 2026-12-09** (team BE/FE): il cliente non legge note da nessuna parte.
   `portale` e `shop` (BE e FE) non nominano note né le loro viste; le rotte delle note sono
   tutte del lato operatore (`make_note_views`, permesso di modello). Non ne dipende nessuno.
8-ter. **Colonne delle viste che cambiano nome dal giro 1** (elenco chiuso, letto su dbdev il
   2026-12-08): `vendite.vw_preventivi_righe_dettaglio.ordine`,
   `vw_preventivi_righe_smistabili_commessa.ordine`, `vw_preventivi_righe_smistabili_ordine.ordine`
   → `riga_nr`; `vw_preventivi_smistamento_righe.riga_ordine` → `riga_nr`; `nota_visibile` e
   `nota_solo_stampa` → `nota_in_stampa` in `vendite`, `acquisti`, `magazzino`, `catalogo.vw_note`,
   `catalogo.vw_articoli_note`, `catalogo.vw_articoli_componenti_note`. Nessuna lista
   dell'interfaccia (`ui.lista_colonna`) le nomina. Il numero di riga che il BE passa in un
   `INSERT` è sostituito dalla coda; una descrizione vuota prende quella dell'articolo.
   ✅ **Fatto il 2026-12-08** (team BE/FE, CI rossa dopo la #396): lista righe e smistamento
   del preventivo su `riga_nr`; `ordine` tolto dal contratto della riga (creazione e
   modifica) e dal form `PreventiviRigaForm`: la posizione si cambierà col verbo del giro 2
   (riga 2). Restano su `ordine` contratti ed eccezioni d'offerta (D-RD-13).
   ⚠️ **Un lettore mancava** (2026-12-09, trovato da `smoke-test-preventivi.sh` passo 11,
   dopo il commit della #398): `PreventiviRepository.list_righe_smistamento` leggeva ancora
   `vw_preventivi_smistamento_righe.riga_ordine`, e il pannello smistamento rispondeva 400
   `E_DATABASE`. Corretto su `riga_nr` (chiave d'uscita compresa: il FE non la legge). I test
   del service mockano il repository e non potevano vederlo: presidio nuovo sul DB vero,
   `vendite/tests/db/test_preventivo_smistamento_db` (anche `list_righe_smistabili_ordine`),
   rosso sul codice di prima.
9. **`visibile` → `in_stampa`, `solo_stampa` ritirata** (D-RD-21, §8.5), in tutte le famiglie di note
   (vendite, acquisti, magazzino, catalogo): censisci chi le legge e le scrive (service, repository,
   serializer, griglie, stampe, note d'articolo che finiscono sui documenti) e adegua: le stampe
   escono le note con `in_stampa = true`, a video si vedono tutte.
   ✅ **Fatto il 2026-12-08** (team BE/FE): censiti i lettori e gli scrittori, che passano tutti
   dal BB delle note partizionate (`partitioned_note_repository`, `_service`, `_views`) e dal
   form `NotaForm`, un toggle solo «Si stampa». Il filtro di lista `include_invisible` (nessun
   chiamante di produzione) diventa `solo_in_stampa`, default falso. Le stampe oggi non leggono
   le note: le porta la riga 6. La partizione `note_resi` ha il suo `chk_resi_note_anchor` nella
   mappa degli errori del service; le rotte delle note del reso non ci sono ancora.

## 8. Analisi critica (2026-12-07)

Fatta sulla doc auto-generata e sulle guide; i due punti che chiedevano il catalogo (V-5, V-6)
sono verificati su dbdev e sullo scratch, stesso giorno (§8.2). Le decisioni le prende Tid: le proposte sono
scritte accanto, nessuna è presa.

### 8.1 Errori di modello

**A1 — La D-RD-6 parte da una premessa che la guida dei contratti smentisce.**
[gestione-contratti](../../../guide/gestione-contratti.md) §2.2: una riga di `contratti_righe`
«non è un "articolo da ordinare" come in un preventivo, ma un **modificatore** che sovrascrive o
integra il listino» (OVERRIDE, ESCLUSIONE, ADESIONE, AGGIUNTA). Vale lo stesso per
`offerte_commerciali_eccezioni`. Quindi «posizione e descrizione come gli altri documenti» non
regge sulla struttura:

* le righe dell'offerta che vengono dal listino **senza eccezione** non hanno una riga propria:
  niente posizione, niente descrizione, niente nota (la FK `fk_offnote_riga` punta
  all'eccezione);
* una ESCLUSIONE con `riga_nr` e `descrizione NOT NULL` è un articolo che in stampa non compare;
* `vendite.fn_offerta_righe_espanse` non ordina per `ordine`: una posizione sulle eccezioni
  non decide l'ordine dell'offerta espansa.

L'esito del §4 su gestione-contratti era «guida indietro»: con la D-RD-6 com'è scritta è
**lo sviluppo la contraddice**, cioè un cambio di modello. Anche gestione-listini «coerente perché
il brief non tocca `contratti_righe`» non era vero (§4, corretto).

**D-RD-13** ✅ (§8.4) — Dove sta la posizione (e la descrizione) di una riga dell'offerta espansa e del
contratto, se l'operatore la deve scegliere. Strade: (a) fuori perimetro, contratto e offerta
restano come oggi e la descrizione all'ordine viene dall'articolo o dall'eccezione; (b) la
posizione e la descrizione solo sulle eccezioni che diventano righe stampate (OVERRIDE,
ADESIONE, AGGIUNTA), non sulla ESCLUSIONE, e l'ordine dell'espansione le usa; (c) una struttura
di righe dell'offerta distinta dalle eccezioni. Proposta della sessione: nessuna finché non è
chiaro se l'offerta si stampa come elenco scelto dall'operatore o come listino filtrato.

**A2 — Le note verso la fattura usano la strada che la D-RD-3 ha scartato per la descrizione.**
La D-RD-3 rifiuta la (b) perché «la pipeline deve conoscere ogni tipo di sorgente»; la D-RD-4 fa
esattamente questo per le note (la pipeline BE le rilegge dalla provenienza). La stessa regola
(«arriva fino alla fattura») ha due meccanismi, uno nel DB e uno nel BE. La partizione
`note_attivita_fatturabili` (solo ancoraggio RIGA) esiste già ed è il ponte simmetrico al
prezzo e alla descrizione: scartata senza un argomento.

**D-RD-14** ✅ (§8.4) — Le note verso la fattura: (a) come la D-RD-4, la pipeline le legge dalla
provenienza; (b) si copiano sull'attività quando nasce (`note_attivita_fatturabili`) e la pipeline
le porta dall'attività alla riga di fattura. Proposta: (b), per coerenza con la D-RD-3.

**A3 — D-RD-10 e D-RD-11 non sono coerenti fra loro.** Due attività con descrizioni diverse
diventano due righe; due attività con la stessa descrizione e note **diverse** («lotto A»,
«lotto B») si fondono, e le note si accodano sulla riga unica: il legame fra nota e quantità
si perde.

**D-RD-15** ✅ (§8.4) — (a) le note di riga entrano nella chiave di raggruppamento, come la descrizione;
(b) la fusione resta e la perdita del legame è accettata, scritta nella guida. Proposta: (a).

**A4 — La D-RD-9 blocca anche le note che non si stampano.** Il motivo dichiarato è «la stampa di
un documento emesso non cambia»; con la D-RD-5 una nota non stampata non cambia la stampa.
Bloccarla vieta le annotazioni interne su un documento emesso. La D-RD-9 non dice nemmeno se il
lucchetto vale per le note di **testata**.

**D-RD-16** ✅ (§8.4) — Fuori bozza: (a) tutte le note bloccate (D-RD-9 com'è); (b) bloccate solo le note da
stampare, e il passaggio del flag verso «si stampa»; le interne restano libere. E le note di
testata: stesso trattamento delle note di riga, sì o no. Proposta: (b), testata compresa.

**A5 — Lo spostamento può fallire per un articolo spento.** ⚠️ **Smentita dalla V-5** (§8.2): i
trigger sono `UPDATE OF attivo, articolo_id`, e la doc auto-generata non mostra la lista delle
colonne. Il testo originale resta come vicolo cieco: la doc auto-generata non basta per dire su
quali UPDATE scatta un trigger. Testo originale: i trigger
`trg_*_righe_a10_articoli_require_attivo_ins_upd` scattano su **ogni** UPDATE (nella doc
auto-generata non hanno `WHEN`), e il corpo di `dbops.trgfn_child_requires_active_parent` non
salta quando la FK non cambia. Controesempio di struttura: ordine in bozza con una riga di un
articolo spento dopo l'inserimento; spostare una riga sopra di essa la rinumera, e la
rinumerazione risponde `E_ATTIVO_PADRE_NON_ATTIVO`. La rinumerazione in due passate raddoppia
anche gli UPDATE che attraversano audit, storico e gli altri trigger di riga.

**A5-bis — Lo stesso rischio, su un altro trigger: l'erogazione di contratti e offerte** (dalla
V-5). Su `contratti_righe` e `offerte_commerciali_eccezioni`,
`trgfn_righe_guard_erogazione_perimetro` scatta su **ogni** UPDATE e non guarda `OLD`: richiama
`script.fn_check_riga_erogazione`, che rilegge lo stato **di oggi** (l'utility del documento,
`config.listini_tipologie_utilities`, `vendite.fn_articolo_erogazioni` dell'articolo).
Controesempio di struttura: contratto in bozza, poi cambia la configurazione delle erogazioni
dell'articolo o le tipologie ammesse per l'utility; una riga scritta prima, mai toccata, non
supera più il controllo, e spostare una riga sopra di essa la rinumera e fallisce con
`E_RIGA_EROGAZIONE_FUORI_PERIMETRO`. Conta solo se la D-RD-13 dà la posizione a contratti e
offerte. Sulle altre righe (preventivi, ordini, DDT, resi) i trigger che scattano senza lista di
colonne o confrontano `OLD` (lucchetto, provenienza, pending, componenti, data di consegna con
`OLD`, padri esistenti con `OLD`) o controllano solo la riga stessa
(`trgfn_righe_guard_quantita_per_fonte`, `trgfn_ordini_righe_guard_onere_senza_data_consegna`).
Da sapere anche: su ordini e DDT `trgfn_storico_generic` scrive una riga di storico per ogni
UPDATE, quindi la rinumerazione in due passate ne scrive due per riga spostata.

**D-RD-17** ✅ (§8.4) — (riscritta dopo la V-5) Se la D-RD-13 dà la posizione a contratti e offerte:
(a) `trgfn_righe_guard_erogazione_perimetro` scatta solo sulle colonne che controlla
(`UPDATE OF articolo_id, tipo_eccezione, tipo_erogazione, fonte_quantita_attesa`), come i
trigger `a10` degli articoli; (b) resta com'è e lo spostamento fallisce finché la riga non viene
corretta. Proposta: (a), è il significato della regola («non si **scrive** una riga fuori
perimetro»). Indipendente dalla D-RD-13: lo storico della rinumerazione, (a) due righe per
spostamento accettate, (b) una passata sola con l'indice differibile. Proposta: (a).

### 8.2 Pezzi che mancano

**B1 — Manca la sezione «Garanzie ritirate»** (AGENTS.md §«Una garanzia ritirata si censisce»).
Aperta al §9, col censimento DB fatto il 2026-12-07 (passo 2-ter) e la richiesta al BE/FE al §7, riga 8.

**B2 — La D-RD-4 non nomina la revisione del preventivo.** `fn_crea_revisione_preventivo` copia
la descrizione (§3.3), ma non è nell'elenco delle tratte che copiano le note. Va nella decisione
insieme alla D-RD-14.

**B3 — Il ciclo di vita della posizione è scritto a metà.**

* La cancellazione di una riga lascia un buco (1, 2, 4): si compatta o no? Il messaggio
  «la riga N» lo rende visibile all'operatore.
* L'inserimento **in mezzo** non c'è: solo in coda più lo spostamento. Va detto.
* Il building block dell'assegnazione non dice il meccanismo (trigger `BEFORE INSERT`, verbo)
  né il lucchetto sulla testata: senza `FOR UPDATE` della testata ripete la collisione sull'indice
  univoco del §3.5.

**D-RD-18** ✅ (§8.4) — Buchi alla cancellazione: (a) restano; (b) il DB compatta sotto il lucchetto della
testata. Inserimento in mezzo: (a) no, coda + spostamento; (b) sì, con la posizione nel verbo.
Proposta: compattare (b) e inserimento in coda (a).

**B4 — Le note scritte a mano su una fattura in bozza.** ✅ Confermato dalla V-6: tutte le FK
`target_riga_id` delle partizioni di `vendite.note` sono `ON DELETE CASCADE`, anche
`fk_fatture_note_riga`. La rigenerazione di un lotto in bozza cancella in silenzio le note aggiunte a mano alla
fattura: la pipeline ricopia solo quelle delle sorgenti. La D-RD-12 tratta solo l'ordine.

**D-RD-19** ✅ (§8.4) — Sulla fattura generata le note di riga a mano: (a) non si scrivono, come lo
spostamento; (b) si scrivono e la rigenerazione le perde, dichiarato; (c) si scrivono sulle
sorgenti o sull'attività, non sulla fattura. Proposta: (a) o (c), da scegliere con la D-RD-14.

**B5 — S-A10 del magazzino: chi scrive il building block.** I due brief dicono «una volta sola»
ma nessuno dice chi lo costruisce: il magazzino lo rimanda a «quando nasce il verbo delle
note». **D-RD-20** ✅ (§8.4) — Lo costruisce questo brief (giro 2) e il magazzino lo aggancia, oppure il
contrario. Proposta: questo brief, che il verbo delle note lo usa per primo.

**Verifiche sul catalogo** (passo 2-bis):

* **V-5** ✅ 2026-12-07, dbdev e scratch uguali. I trigger `a10` degli articoli non hanno
  `WHEN`, ma sono tutti `UPDATE OF`: `attivo, articolo_id` su preventivi, contratti, ordini,
  DDT e resi; `articolo_id` e `kit_articolo_padre_id` sulle fatture. Un UPDATE del solo
  `riga_nr` non li fa scattare: **A5 smentita**. Il corpo vivo di
  `trgfn_child_requires_active_parent` non confronta `OLD`, ma con la lista delle colonne non
  serve. Allargata ai trigger di riga che scattano su ogni UPDATE: ne nasce l'A5-bis.
* **V-6** ✅ 2026-12-07, dbdev e scratch uguali. Le sette FK `target_riga_id` (preventivo,
  contratto, offerta → eccezioni, ordini, DDT, fatture, attività fatturabili) sono tutte
  `ON DELETE CASCADE` (`confdeltype = 'c'`): **B4 confermato**, e cancellare una riga cancella
  le sue note anche sugli altri documenti.

### 8.3 Punti minori

**D-RD-21** — punti 3-4 ✅ (§8.4), punti 1-2 aperti (§8.5) — raccoglie le scelte piccole, una riga ciascuna:

* **Il nome `visibile`.** Con la D-RD-5 vuol dire «si stampa»: il nome inganna chi legge.
  Proposta: rinominarlo (per esempio `in_stampa`); le rotture BE sono ammesse.
* **I lettori di `solo_stampa`.** La D-RD-5 dice «dopo aver censito i lettori (V-3)», ma la V-3 ha
  censito le rotte delle note, non i lettori della colonna: il censimento è da fare (DB nel
  giro 1, BE come richiesta al §7). Nella riga decisa è rimasta l'«alternativa»: da togliere
  quando Tid conferma.
* **D-RD-12, ordinamento.** Con la D-RD-10 due righe dello stesso articolo con descrizioni diverse
  hanno lo stesso codice: serve un secondo criterio deterministico (proposta: la descrizione, poi
  la prima attività del gruppo).
* **D-RD-2, `fatture_righe.kit_descrizione_padre`** è `varchar(150)`: si allinea a 200 o resta
  fuori, con il motivo.

Difetti di forma del brief (si correggono senza decisione, al prossimo giro sul brief):

* al §5 una riga vuota prima di D-RD-10 spezza la tabella: D-RD-10 … D-RD-12 non sono resi come
  tabella;
* la «D-RD-9-bis» del §4 non esiste al §5 (la guida delle righe del documento);
* il §6 dice «il via e i numeri li dà Tid (fase 1)»: è il passo 3;
* ✅ 2026-12-07 la riga «Riparte» ripeteva due volte «lo sviluppo non parte senza il via»: riscritta;
* «Lavoro da committare: questo brief» era stantio (il brief era nel commit `1fc53f804`);
  aggiornato con questa analisi.

### 8.4 Decisioni di Tid (2026-12-07)

Tid, 2026-12-07: «come raccomandato». Le domande sono ai paragrafi del §8.1 e §8.2.

| # | Decisione |
| --- | --- |
| D-RD-13 | **(a)** Contratti ed eccezioni d'offerta restano come oggi: niente posizione né descrizione propria, tengono `ordine`. All'ordine la descrizione arriva dall'articolo o dall'espansione. **Supera la D-RD-6.** Come si stampa un'offerta (elenco scelto o listino filtrato) resta un tema a parte, non aperto |
| D-RD-14 | **(b)** Le note di riga si copiano sull'attività quando nasce (`note_attivita_fatturabili`, da `fn_upsert_commessa_attivita`), e la pipeline le porta dall'attività alla riga di fattura. **Corregge la D-RD-4**; la revisione del preventivo copia le note (B2) |
| D-RD-15 | **(a)** Le note di riga entrano nella chiave di raggruppamento della fattura: note diverse, righe diverse. **Completa la D-RD-10 e la D-RD-11** |
| D-RD-16 | **(b)** Fuori bozza sono bloccate le note **da stampare**, di riga e di testata; una nota interna resta modificabile ma non passa a «si stampa». **Corregge la D-RD-9** |
| D-RD-17 | Non serve per l'erogazione (con la D-RD-13 contratti e offerte non si spostano). Lo storico con due righe per riga spostata è **accettato** |
| D-RD-18 | Alla cancellazione il DB **rinumera** le righe successive, sotto il lucchetto della testata; una riga nuova va **sempre in coda**, e si sposta dopo |
| D-RD-19 | **(a)+(c)** Sulla fattura generata le note di riga non si scrivono a mano: si scrivono sul documento di partenza e arrivano con la catena. Le note di **testata** della fattura restano libere |
| D-RD-20 | **(a)** Il building block «la nota di riga appartiene alla testata» lo costruisce questo brief (giro 2); il magazzino lo aggancia (S-A10) |
| D-RD-21 punto 3 | In fattura, a parità di codice articolo, l'ordine è per **descrizione**, poi per ordine di arrivo |
| D-RD-21 punto 4 | `fatture_righe.kit_descrizione_padre` passa a **200** come le altre |
| D-RD-21 punti 1-2 | Tid, 2026-12-07, dopo il §8.5: **un solo flag**, la nota si stampa sì/no; a video si vede sempre («se la nota viene inserita è implicito che si veda a video»). Si chiama **`in_stampa`** (`visibile` si rinomina), `solo_stampa` si ritira. **Su tutte le famiglie di note** (vendite, acquisti, magazzino, catalogo), nello stesso giro |

### 8.5 `visibile` e `solo_stampa`: che cosa vogliono dire oggi (2026-12-07)

Verificato su dbdev in sola lettura e nella documentazione. Riapre la D-RD-5, che partiva da
«il significato dei due flag non è scritto da nessuna parte» (§3.4): **è scritto, ma solo nella
documentazione del backend**, e dice che le due colonne hanno significati **diversi**.

**Che cosa c'è nel DB.**

* Le due colonne ci sono, `NOT NULL`, con `visibile DEFAULT true` e `solo_stampa DEFAULT false`, in
  **tutte** le famiglie di note: `vendite.note` (tutte le partizioni), `acquisti.note`,
  `magazzino.note` (movimenti, inventari, rettifiche, trasferimenti, asset), `catalogo.note`
  (articoli e componenti).
* **Nessun `COMMENT`** su nessuna delle due, in nessuna famiglia.
* **Nessuna funzione le legge.** Le sei viste `vw_note` (e le due delle note d'articolo) le
  espongono senza filtrare; le pagine `manual/` del catalogo dicono «quali mostrare lo sceglie chi
  legge».
* Sono nate con le tabelle delle note (settembre 2025), senza una decisione scritta. Il piano dei
  preventivi archiviato le cita come «visibilità / solo stampa».

**Che cosa dice il backend** (`docs/it/backend/core/manual/api_note_documento.md` §3):

* `visibile`: `false` = la nota **non esce in stampa**;
* `solo_stampa`: «il complementare: solo per il documento stampato», cioè **non si vede a video**.

Sono due domande diverse: «si stampa?» e «si vede a video?». Le combinazioni:

| `visibile` | `solo_stampa` | Vuol dire |
| --- | --- | --- |
| sì | no | a video e in stampa (il default) |
| sì | sì | **solo in stampa**, nascosta a video (per esempio un testo fisso che l'operatore non ha bisogno di vedere) |
| no | no | **solo a video**: la nota interna |
| no | sì | da nessuna parte: non ha senso, e il modello oggi la ammette |

**Che cosa cambierebbe la D-RD-5 com'è decisa** («`visibile` = si stampa, a video si vede
sempre, `solo_stampa` si ritira»): il significato di `visibile` coincide già con quello del
backend; si perde la nota **solo in stampa**, nascosta a video. E si farebbe solo sulle vendite,
mentre la coppia di colonne è la stessa in acquisti, magazzino e catalogo: le famiglie di note
diventerebbero diverse fra loro.

✅ **Decisa da Tid il 2026-12-07** (§8.4): un solo flag `in_stampa`, su tutte le famiglie. La nota
si vede sempre a video, quindi il caso «solo in stampa» cade, e con lui la combinazione «da
nessuna parte»: il `CHECK` della strada (a) non serve. Le strade che seguono restano come
storia della decisione; la proposta (a) della sessione non è stata scelta.

**D-RD-21 punti 1-2, riformulati.** Le strade:

* **(a)** Restano le due colonne col significato di oggi. Si scrive il `COMMENT` su tutte le
  famiglie e un `CHECK` che vieta la combinazione «da nessuna parte» (`visibile = false AND
  solo_stampa = true`). Nessun nome cambia. Tre stati chiari, uguali ovunque.
* **(b)** La D-RD-5 com'è: un solo flag, a video sempre. Sulle sole vendite (le famiglie
  divergono) oppure su tutte (un tema che tocca tutte le famiglie di note: serve l'ok di Tid).
* **(c)** Le due colonne diventano una sola, con tre valori (a video e in stampa, solo in stampa,
  solo a video), su tutte le famiglie. È la forma più chiara, ed è il lavoro più grande: tutte le
  famiglie, le viste, il backend.

**Proposta: (a).** Il caso «solo in stampa» il modello lo sa già fare, e non c'è un motivo per
toglierlo. Il difetto vero è che il significato non sta nel DB e che una combinazione senza senso
passa: `COMMENT` e `CHECK` chiudono tutti e due, uguali in tutte le famiglie, senza rinominare
niente. Con la (a) il lucchetto della D-RD-16 vale per le note con `visibile = true`.

**Al backend** (§7, riga 9): il censimento dei lettori e degli scrittori delle due colonne, e
l'adeguamento. Il documento del backend (`api_note_documento.md` §3) va riscritto col flag nuovo.

## 9. Garanzie ritirate (censimento DB fatto il 2026-12-07)

Censimento in tre sedi, su dbdev in sola lettura: `pg_depend` (viste, funzioni `BEGIN ATOMIC`),
i corpi PL/pgSQL (`pg_proc.prosrc`, che `pg_depend` non vede) e le liste di `INSERT` dei pgTAP.
Le funzioni `dbops.fn_pgtap_*` sono fixture: contano coi pgTAP. I numeri di file sono **fatti
datati** (2026-12-07), servono a dire dove lavorare, non a decidere.

| Oggetto | La proprietà che i lettori davano per scontata | Esito DB | Lettori BE/FE |
| --- | --- | --- | --- |
| `riga_nr` (ordini, DDT, fatture, resi) | assegnato all'inserimento, **non cambia più** | nessun lettore ne dipende (§9.1) | richiesta al §7, riga 8 |
| `ordine` (preventivi; con la D-RD-13 contratti ed eccezioni la tengono) | la colonna esiste, ed è la chiave di ordinamento | **da adeguare nel giro 1**, sui soli preventivi: 4 viste, 4 funzioni PL/pgSQL, 13 pgTAP (§9.2) | richiesta al §7, riga 8 |
| `visibile`, `solo_stampa` (tutte le famiglie di note) | le colonne esistono; `solo_stampa` nasconde la nota a video | **da adeguare nel giro 1**: nessuna funzione le legge; le 6 viste `vw_note` (acquisti, catalogo ×3, magazzino, vendite) le espongono e vanno ricreate; `solo_stampa` compare in un pgTAP (`test-attivita-fatturabili`), `visibile` in 14 file di pgTAP da ripassare (fatti datati) | richiesta al §7, riga 9 |
| `resi_righe.descrizione` | ammette fino a 255 caratteri | **un lettore la tronca già oggi**; 2 viste e 1 funzione `BEGIN ATOMIC` bloccano il cambio di tipo (§9.3) | richiesta al §7, riga 8 |
| `preventivi_righe.descrizione` | ammette NULL (e allora vale quella dell'articolo) | 2 lettori leggono il NULL; 48 pgTAP scrivono righe senza descrizione (§9.4) | richiesta al §7, riga 8 |

### 9.1 `riga_nr` non è più stabile

Lettori: le 7 viste di `pg_depend` (`vw_{ordini,ddt}_righe_{dettaglio,iva_base}`,
`vw_fattura_righe_{esposte,lista}`, `vw_resi_righe_dettaglio`), `vendite.fn_situazione_merce_ordine`
e 29 funzioni PL/pgSQL (altre tre la nominano solo nei commenti: `fn_check_preventivo_emettibile`,
`trgfn_preventivi_guard_transizione`, `trgfn_ordini_guard_transizione`). Letti uno per uno, fanno quattro cose:

* **ordinano** (`ORDER BY riga_nr, id`): i `fn_check_*`, `fn_posta_ddt`, `fn_posta_reso`,
  `fn_genera_ddt_*`, `fn_chiudi/riapri_riconsegna_reso`, il plafond
  (`anagrafiche.fn_consuma_plafond_titolo_iva_righe`, `fn_restituisci_plafond_nota_credito`, sulle
  fatture, che non si spostano: D-RD-12). Vogliono la posizione di adesso: **non ne dipendono**;
* **dicono «la riga N»** in un messaggio (`fn_check_ddt_emittibile`, `fn_check_ddt_merce`,
  `fn_check_reso_merce`, `fn_check_fattura_emettibile`, `fn_check_ordine_confermabile`,
  `fn_check_ordine_riga_data_consegna_confermata`, `fn_check_ddt_riga_correggi_qta_evasa`, `fn_ddt_merce_da_movimentare`,
  `fn_reso_merce_da_rientrare` e sette trigger di guardia): leggono il numero nel momento del messaggio. **Non ne dipendono**;
* **numerano** un documento nuovo (`fn_genera_ddt_da_ordine`, `fn_genera_ddt_riconsegna`,
  `fn_genera_ordine_da_offerta`, `fn_push_preventivo_a_ordine`): scrivono, non leggono. Sono le
  copie che il building block di assegnazione assorbe (fase 3);
* **mostrano il numero di una riga di un altro documento**: `vendite.fn_documento_legami` (la
  riga dell'ordine, del preventivo, del reso da cui viene la riga). È l'unico lettore che
  incrocia due documenti. **Non ne dipende** per la D-RD-7: si sposta solo una riga in bozza, e
  il numero mostrato è quello di adesso anche se cambia.

Nessuna tabella conserva il `riga_nr` di un'altra (colonne `*riga_nr*` solo sulle righe stesse),
e i parametri `jsonb` dei verbi di generazione indicano le righe per `id`, non per numero.

### 9.2 La colonna `ordine` sparisce

⚠️ **Ristretto dalla D-RD-13 (a), 2026-12-07**: la colonna sparisce solo da `preventivi_righe`.
Restano da adeguare le 4 viste dei preventivi, `script.fn_check_preventivo_emettibile`,
`vendite.fn_crea_revisione_preventivo`, `vendite.fn_push_preventivo_a_ordine`, il ramo dei
preventivi di `script.fn_check_prezzi_autorizzati` e i 13 pgTAP sui preventivi. Escono:
`script.fn_check_offerta_kit_con_componenti`, `vendite.fn_crea_revisione_offerta`,
`vendite.fn_push_offerta_a_contratto`, il ramo delle eccezioni di `fn_check_prezzi_autorizzati`
(che resta col difetto del numero di riga ripetuto: debito fuori da questo brief) e il pgTAP
del contratto. `fn_documento_righe_eccezione` e `fn_documento_righe_preview` espongono
l'`ordine` delle eccezioni: non cambiano. Il censimento sotto resta com'era.

Solo sulle tre tabelle del perimetro (`*_righe_componenti` restano fuori, §3.1).

* **Viste** (`pg_depend`, bloccano il `DROP COLUMN`): `vw_preventivi_righe_dettaglio`,
  `vw_preventivi_righe_smistabili_commessa`, `vw_preventivi_righe_smistabili_ordine`,
  `vw_preventivi_smistamento_righe`. Si ricreano nello stesso changeSet, con `riga_nr`.
* **Funzione `BEGIN ATOMIC`** (`pg_depend`, blocca il `DROP COLUMN`):
  `script.fn_check_offerta_kit_con_componenti` (`ORDER BY e.ordine, e.id`). Esito con la D-RD-13.
* **Funzioni PL/pgSQL**:
  * ordinano: `script.fn_check_preventivo_emettibile` (`ORDER BY pr.ordine NULLS LAST, pr.id`),
    `vendite.fn_crea_revisione_preventivo` (`ORDER BY pr.ordine, pr.id`),
    `vendite.fn_push_preventivo_a_ordine` (`row_number() OVER (ORDER BY v.ordine NULLS LAST, v.id)`):
    passano a `riga_nr`;
  * **usano `ordine` come numero di riga nei messaggi**: `script.fn_check_prezzi_autorizzati`
    (`r.ordine::integer AS k_riga`, e `e.ordine` sulle eccezioni). Con righe allo stesso `ordine`
    (il `DEFAULT` è 0, e la colonna ammette NULL) il messaggio dice lo stesso numero per righe diverse: è un difetto del modello di
    oggi, e `riga_nr` lo chiude;
  * copiano: `vendite.fn_crea_revisione_preventivo` (scrive `ordine` sulla revisione),
    `vendite.fn_crea_revisione_offerta` e `vendite.fn_push_offerta_a_contratto` (eccezione →
    eccezione, eccezione → riga di contratto). Esito con la D-RD-13;
  * **espongono** `ordine smallint` nel `RETURNS TABLE`: `vendite.fn_documento_righe_eccezione` e
    `vendite.fn_documento_righe_preview`. Cambia la firma del risultato: `DROP` + `CREATE`, e il BE
    che legge il campo è nella richiesta del §7, riga 8;
  * falsi positivi della ricerca, controllati: `fn_available_actions_*` e
    `trgfn_righe_default_erogazione_da_articolo` leggono l'`ordine` di altre tabelle (azioni,
    erogazioni); `fn_resolve_emittente_*` hanno un modo `'ordine'`; i `.ordine` di
    `fn_documento_righe_preview` e `fn_crea_revisione_preventivo` su `crc`, `occ`, `prc` sono dei
    componenti.
* **pgTAP**: 13 file scrivono `ordine` su `preventivi_righe`, uno su `contratti_righe`
  (`test-contratto-righe-lista-uom-riga-v1`), nessuno sulle eccezioni. Due lo usano anche per
  riconoscere le righe nelle asserzioni (`test-data-consegna-vs-data-documento-v1`,
  `test-fn-crea-revisione-preventivo-riga-completa-v1`): passano a `riga_nr`.

### 9.3 `resi_righe.descrizione` scende da 255 a 200

* ⚠️ **Controesempio di struttura, già oggi**: `vendite.fn_genera_ddt_riconsegna` copia la
  descrizione del reso (fino a 255) sulla riga del DDT di riconsegna (fino a 150). Una
  descrizione di reso oltre i 150 caratteri fa fallire la riconsegna con un errore di lunghezza,
  come il preventivo → ordine del §3.2. La D-RD-2 (tutte a 200) chiude anche questo.
* Bloccano il cambio di tipo (`pg_depend`): le viste `vw_resi_righe_dettaglio`,
  `vw_resi_da_riconsegnare` e la funzione `BEGIN ATOMIC` `vendite.fn_resi_da_accreditare`. Si
  ricreano nel changeSet; il comportamento di PG sulla funzione si prova con
  `scripts/prova_changeset.py`.
* La conversione deve dire che cosa fa di un valore oltre i 200 caratteri, che il modello oggi
  ammette (decisione del giro 1: troncare con un segno, o rifiutare la migrazione).
* Altri lettori: `vendite.fn_annulla_accredito_riga_reso` (non scrive descrizioni di riga),
  `dbops.fn_pgtap_crea_reso` (fixture). Nessun pgTAP scrive `resi_righe` direttamente.
* Lo stesso cambio di tipo (150 → 200) su ordini, DDT e fatture trova una vista ciascuno:
  `vw_ordini_righe_dettaglio`, `vw_ddt_righe_dettaglio`, `vw_fattura_righe_esposte`.

### 9.4 `preventivi_righe.descrizione` diventa `NOT NULL`

* Leggono il NULL: `vendite.fn_push_preventivo_a_ordine` (`COALESCE(v_riga.descrizione,
  articolo)`), che con la colonna `NOT NULL` perde il ramo e si semplifica, e
  `script.fn_check_preventivo_emettibile` (`COALESCE(v_riga_des, 'senza descrizione')` nel
  messaggio). `vendite.fn_crea_revisione_preventivo` copia il valore, NULL compreso.
* Le 4 viste di `pg_depend` la espongono: `NOT NULL` non le blocca.
* **Scrivono righe senza descrizione**: 48 pgTAP su 49 che inseriscono in `preventivi_righe`
  (fatto datato). Con `NOT NULL` e basta si rompono tutti.

### 9.5 Che cosa cambia per i giri (dal censimento)

* **Ordine dei giri.** La fase 2 mette `NOT NULL` su `riga_nr` (preventivi; i contratti escono con la D-RD-13) e su
  `descrizione` (preventivi) nel giro 1, e il building block che li riempie quando la riga nasce
  senza nel giro 2. Fra i due giri ogni `INSERT` che non li scrive fallisce: pgTAP (§9.2, §9.4) e
  BE. Il default della descrizione (dall'articolo, come dice la D-RD-2) e l'assegnazione di
  `riga_nr` vanno **nello stesso giro** del `NOT NULL`, cioè nel giro 1, e come trigger `BEFORE
  INSERT` nel DB, non nel BE. ✅ Tid, 2026-12-07: il trigger passa al giro 1 (§6, fase 2).
* **I changeSet del giro 1 ricreano viste e funzioni**: 4 viste e una funzione `BEGIN ATOMIC` per
  `ordine`, 2 viste e una funzione per la descrizione del reso, 3 viste per ordini, DDT e fatture.
  Il DDL si prende dalla doc auto-generata o dal catalogo.
* **Regressione**: i pgTAP che nominano `preventivi_righe`, `contratti_righe`,
  `offerte_commerciali_eccezioni`, `resi_righe` e le funzioni del §9.2, con
  `scripts/prova_changeset.py --pgtap`.

## 10. Seconda analisi critica (2026-12-07)

Fatta sul catalogo dello scratch `zeroerp_ruoli` in sola lettura (trigger, FK, policy, corpi delle
funzioni), sulla doc auto-generata e sulle guide. Guarda ciò che il §8 non ha aperto: la strada
verso la fattura dopo la D-RD-14, chi legge le note oltre all'operatore, i guard delle righe che
il §8 ha dato per innocui. Le decisioni le prende Tid: le proposte sono scritte accanto, nessuna è
presa. I conteggi sono fatti datati.

### 10.1 Errori di modello

**C1 — La D-RD-14 com'è scritta non si può costruire: fra la commessa e l'attività fatturabile le
note non hanno una casa.** La D-RD-14 dice «le note si copiano sull'attività quando nasce
(`note_attivita_fatturabili`, da `fn_upsert_commessa_attivita`)». Sul catalogo:

* `fn_upsert_commessa_attivita` scrive `vendite.commesse_attivita` (è il suo unico scrittore);
* `note_attivita_fatturabili` ha le due FK, `target_id` e `target_riga_id`, verso
  `vendite.attivita_fatturabili`;
* `attivita_fatturabili` la scrive solo `fn_emit_attivita_fatturabili_da_commessa`, più tardi,
  una per attività di commessa (`uq_attivita_fatturabili_commessa_attivita`).

Quando `fn_upsert_commessa_attivita` gira, la riga a cui la nota dovrebbe puntare non esiste
ancora. Il §8 (A2) ha proposto il ponte guardando solo il nome della partizione.

**D-RD-22** — Dove stanno le note fra lo smistamento e l'emissione dell'attività:

* (a) una partizione nuova sulle attività di commessa, riempita da `fn_upsert_commessa_attivita`,
  e una seconda copia verso `note_attivita_fatturabili` all'emissione. Due copie, una partizione
  in più con la sua RLS (C6), e la regola di che cosa succede alle note quando lo smistamento si
  ripete sulla stessa attività (l'upsert riscrive la riga finché non è emessa);
* (b) una copia sola, all'emissione: `fn_emit_attivita_fatturabili_da_commessa` legge le note
  della riga sorgente (`sorgente_tipo_id`, `sorgente_riga`, che l'attività di commessa porta già)
  e le scrive in `note_attivita_fatturabili`. La lettura dalla provenienza sta nel DB, dove la
  corrispondenza fra sorgente e partizione è già un dato (`target_tipo` è il `codice_interno`
  della sorgente), non nella pipeline: l'argomento della D-RD-3 contro la provenienza non vale qui.

Proposta: **(b)**. Va detto in chiaro che la descrizione si ferma allo smistamento e le note
all'emissione: una nota interna cambiata fra i due momenti arriva in fattura com'è all'emissione.

**D-RD-23** — Chi legge la descrizione della riga sorgente in `fn_upsert_commessa_attivita`: (a) la
funzione, dalla provenienza che riceve già; (b) un parametro nuovo, riempito da chi la chiama. La
(b) cambia la firma di una funzione che il BE chiama a ogni smistamento, quindi il giro DB 2 e il
passo BE/FE non sono più separabili, e una chiamata che dimentica il parametro manda in fattura la
descrizione dell'articolo senza errore. Proposta: **(a)**; consumi, oneri e righe di contratto
(che non hanno la colonna, D-RD-13) prendono quella dell'articolo. `fn_accredita_riga_reso` passa
dalla stessa funzione: va detto da dove prende la descrizione (V-1 dice «dalla riga di fattura
rettificata», che non è la sua provenienza).

**C2 — La nota interna la legge anche il cliente.** La D-RD-21 punti 1-2 dice «la nota si vede
sempre a video», e la D-RD-16 lascia libere dopo l'emissione le note che non si stampano, cioè le
annotazioni interne. Ma «a video» non è solo l'operatore: `vendite.note_ordini` e
`vendite.note_fatture` hanno una policy di lettura per il ruolo `CLIENTE`
(`rls_note_ordini_cliente_ownership`, `rls_note_fatture_ba_ownership`), e così il padre
`vendite.note` (`rls_note_cliente`). Nessuna delle tre guarda `visibile`. Con le decisioni di oggi
un'annotazione interna su un ordine o su una fattura è leggibile dal cliente nella sua area, sul
perimetro dei suoi conti. Il §8.5 ha cercato i lettori delle due colonne nelle funzioni e nelle
viste, non nelle policy.

**D-RD-24** — Che cosa legge il cliente: (a) solo le note con `in_stampa = true`, cioè ciò che gli
arriva comunque sulla carta, con il predicato nelle tre policy del cliente; (b) tutte, e allora
«nota interna» non esiste e la D-RD-16 perde il motivo. Proposta: **(a)**, nel giro 1 col cambio
del flag. Al BE/FE: censire se l'area clienti espone le note, e come.

**C3 — Il guard delle righe in attesa di approvazione ferma la posizione; il §8 l'ha dato per
innocuo.** L'A5-bis mette `pending` fra i trigger che «confrontano `OLD`» e quindi non danno
fastidio. `script.trgfn_righe_guard_pending` confronta `OLD` proprio per rifiutare **ogni**
colonna cambiata che non sta nella sua lista (`stato_approvazione_prezzo`,
`pratica_approvazione_prezzo_id`, `meta` e le tecniche): una colonna nuova nasce chiusa.
Controesempio di struttura: preventivo in bozza, la riga 3 col prezzo in attesa di approvazione
(è lo stato normale, gestione-preventivi §«La regola»); l'operatore cancella la riga 1, la
rinumerazione della D-RD-18 tocca la riga 3 e la cancellazione fallisce con
`E_RIGA_PREZZO_PENDENTE`. Lo stesso spostando una riga qualunque sopra la 3.

**D-RD-25** — (a) `riga_nr` entra nella lista delle colonne ammesse: l'approvatore giudica il
prezzo della riga, non il punto in cui sta; (b) con una riga in attesa il documento non si
riordina e non perde righe sopra di lei. Proposta: **(a)**. La descrizione resta chiusa: fa parte
della riga su cui l'approvatore decide.

**C4 — «Sempre in coda» e «il trigger non tocca chi scrive il numero» non stanno insieme.** La
D-RD-18 dice che una riga nuova va sempre in coda; il §6 dice che il trigger riempie `riga_nr`
solo quando manca. L'app ha `INSERT` e `UPDATE` sulle righe: un inserimento col numero scritto,
o un `UPDATE` diretto di `riga_nr`, mettono la riga dove vogliono senza passare dal verbo. La
posizione resta una convenzione di chi scrive, e alla seconda copia BE diverge.

**D-RD-26** — (a) il numero lo decide solo il DB: il trigger assegna la coda **sempre**, anche se
il chiamante ne passa uno (le funzioni che generano un documento inseriscono in ordine, e
ottengono gli stessi numeri), e `riga_nr` si cambia solo dal verbo di spostamento; (b) `riga_nr`
resta scrivibile e il DB garantisce solo l'unicità. Proposta: **(a)**. Con la (a) i buchi che i
documenti di oggi possono avere (l'indice chiede l'unicità, non la continuità) restano dove sono:
la rinumerazione alla cancellazione scala di uno le righe successive e non ha bisogno della
continuità; un documento emesso non si rinumera (D-RD-7).

**C5 — Il lucchetto delle note (D-RD-16) non dice su che cosa poggia, e il pezzo comune c'è già.**
«Fuori bozza non si tocca» ha una sede: `vendite.trgfn_doc_righe_lock_fuori_bozza`, montato su 22
tabelle fra righe e satelliti (indirizzi, utilities, fulfillment), con la grammatica in
`script.fn_doc_lock_regola` e la capability che la legge da `script.fn_doc_lock_montaggi`. Le
note sono un satellite del documento. Ma la grammatica di oggi non sa dire le due cose che la
D-RD-16 chiede: «solo le righe con `in_stampa = true`» (una condizione sulla riga) e «il flag non
passa da no a sì» (una transizione). Sulla fattura il lucchetto è un altro
(`trgfn_fattura_satellite_guard_congelamento`).

**D-RD-27** — (a) la grammatica del montaggio prende un argomento in più, la condizione sulla
riga, e le note si montano come gli altri satelliti: la capability le vede senza una riga di
codice in più; (b) un trigger scritto apposta per le note: è una seconda sede di «fuori bozza»,
ciò che la D-IM-2-bis ha tolto. Proposta: **(a)**. Tocca le stesse funzioni del giro 4
dell'immutabilità: i due giri vanno messi in fila da Tid.

**C10 — Le note di testata scritte a mano su una fattura in bozza si perdono come quelle di
riga.** La D-RD-19 chiude il caso delle note di riga e dice «le note di testata della fattura
restano libere». `vendite.fn_cleanup_fatture_by_ids`, che la rigenerazione del lotto usa,
cancella le note di riga **e** quelle di testata (`target_tipo = 'FATTURA' AND target_id = ANY
(…)`): è il difetto B4, rimasto aperto sulla testata.

**D-RD-28** — (a) la perdita è dichiarata nella guida: la nota di testata si scrive quando il
lotto non si rigenera più; (b) sulla fattura generata in bozza le note di testata non si scrivono;
(c) la rigenerazione le conserva e le riaggancia, e serve una chiave per riconoscere la stessa
fattura dopo la rigenerazione. Proposta: **(a)**.

### 10.2 Pezzi che mancano (senza decisione: entrano nelle fasi)

**C6 — La D-RD-8 è più grande di «una riga di `tipi_entita.csv` più la partizione».** Una
partizione di note porta anche: il ramo in `script.fn_scope_note_ef_perimetro`, il cui `ELSE
false` rende **invisibili** dal padre le note di un tipo non gestito; quello in
`script.fn_scope_note_cliente_perimetro`, se il cliente legge le note del reso (D-RD-24); le
policy della partizione; il montaggio del lucchetto (D-RD-27); il presidio
`rls/test-rls-note-padre`. `script.fn_resolve_emittente_fiscale_id` il modo `reso` lo ha già.

**C7 — Il censimento delle viste del §9 si ferma al primo livello.** Per cambiare il tipo di una
colonna PostgreSQL chiede di togliere le viste che la usano, e con loro quelle che poggiano su di
esse. Fatti datati (2026-12-07, `pg_depend`): `vw_fattura_righe_esposte` regge
`vw_fattura_righe_lista`; `vw_resi_da_riconsegnare` regge `vw_dash_backlog_documenti` e
`vw_dash_backlog_riepilogo`; `vw_preventivi_smistamento_righe` regge `vw_preventivi_smistamento`
e sei viste `vw_dash_*`. Si ricreano tutte nello stesso changeSet, con `GRANT` e `COMMENT`.

**C8 — Le stampe non sono solo lavoro BE/FE.** Il §7, riga 6, le affida per intero al team BE/FE.
I template standard sono seed del DB (`80_data`, `20261020-13` … `-18`: preventivo, contratto,
offerta, ordine, DDT, fattura): stampano `riga_nr` e `descrizione`, non stampano nessuna nota di
riga, e il reso non ha un template. Il template che stampa le note è una versione nuova del seed,
lavoro DB; al BE resta portare le note nel contesto della stampa. Va diviso nel §7.

**C9 — «Guide verificate» è rimasta al perimetro di partenza.** `scripts/guide_coinvolte.py`,
rilanciato oggi sugli oggetti che il brief tocca dopo la D-RD-3 e la D-RD-21, restituisce guide e
note di dominio che il §4 non ha: [gestione-commesse](../../../guide/gestione-commesse.md)
(l'attività prende la descrizione e `fn_upsert_commessa_attivita` cambia),
[uso-di-obsoleto](../../../guide/uso-di-obsoleto.md), le note di dominio
`catalogo/_note-partizioni`, `magazzino/_note-partizioni` e `magazzino/_dominio-magazzino` (il
flag unico su tutte le famiglie). Nessuna ha un esito: è un censimento da fare prima del via.
Fuori dall'elenco dello script c'è la regola 7 di
[modello-documento-di-vendita](../../../guide/modello-documento-di-vendita.md), «fuori dalla
bozza il documento è fermo»: la D-RD-16 lascia scrivere le note interne su un documento emesso, e
la guida deve dire che la nota interna non è contenuto del documento. Orfani di oggi:
`acquisti.note`, `vendite.resi_righe`.

**C11 — La conversione dei preventivi passa sotto i guard.** Riempire `riga_nr` sulle righe
esistenti è un `UPDATE`, e sulle righe di un preventivo fuori bozza lo ferma il lucchetto `a05`,
su una riga in attesa il guard del C3. Il giro 1 deve dire come passa la migrazione; il §6 non lo
dice.

### 10.3 Punti minori e difetti di forma

* **«Note uguali» (D-RD-15) non è definito.** La chiave di raggruppamento confronta due insiemi di
  note: va scritto su che cosa (proposta: la sequenza ordinata di posizione, testo e flag di
  stampa).
* **La conversione dei due flag** in `in_stampa` non dice che cosa fa delle quattro combinazioni
  che il modello ammette (proposta: `in_stampa = visibile`).
* **La testata è stantia**: «Questo brief tocca solo le vendite» e «acquisti fuori perimetro» non
  sono più veri dopo la D-RD-21, che cambia `acquisti.note`, `magazzino.note` e `catalogo.note`.
  [brief-db-revisione-magazzino](brief-db-revisione-magazzino.md) sta riscrivendo le pagine del
  magazzino: è vicino anche per questo, non solo per S-A10.
* **`.codex/PROJECT_CONTEXT.md` non ha la riga di questo cantiere** fra quelli aperti.
* I difetti di forma elencati al §8.3 (la tabella spezzata prima di D-RD-10, la «D-RD-9-bis» che
  non esiste al §5, «fase 1» al §6) sono ancora lì.

### 10.4 Che cosa cambia nel piano

⚠️ Scritto prima delle decisioni: ora sono prese (§10.5), restano le tre scelte del §10.6.

Con le proposte accettate: la fase 2 prende il predicato del cliente (D-RD-24), il trigger che
assegna sempre la coda (D-RD-26), la partizione del reso completa (C6), le viste del secondo
livello (C7); la fase 3 prende `riga_nr` nella lista del guard `pending` (D-RD-25), il montaggio
del lucchetto con la condizione sulla riga (D-RD-27), la copia delle note all'emissione e non
allo smistamento (D-RD-22), la descrizione letta dalla funzione (D-RD-23), il template con le note
(C8). Prima del via: gli esiti delle guide del C9.

### 10.5 Decisioni di Tid (2026-12-07)

Tid, 2026-12-07: «decisioni da D-RD-22 a D-RD-28 ok proposte». Le domande sono al §10.1.

| # | Decisione |
| --- | --- |
| D-RD-22 | **(b)** Le note di riga si copiano una volta sola, all'emissione dell'attività: `fn_emit_attivita_fatturabili_da_commessa` le legge dalla riga sorgente e le scrive in `note_attivita_fatturabili`. **Corregge la D-RD-14** (non da `fn_upsert_commessa_attivita`). La descrizione si ferma allo smistamento, le note all'emissione |
| D-RD-23 | **(a)** La descrizione della riga sorgente la legge `fn_upsert_commessa_attivita` dalla provenienza: nessun parametro nuovo. Consumi, oneri e righe di contratto prendono quella dell'articolo |
| D-RD-24 | **(a)** Il cliente legge solo le note con `in_stampa = true`: il predicato entra nelle policy del cliente, nel giro 1 |
| D-RD-25 | **(a)** `riga_nr` entra fra le colonne ammesse da `script.trgfn_righe_guard_pending`; la descrizione resta chiusa |
| D-RD-26 | **(a)** `riga_nr` lo decide solo il DB: il trigger assegna sempre la coda, e il numero cambia solo dal verbo di spostamento. **Corregge il §6** («il trigger non tocca chi scrive il numero») |
| D-RD-27 | **(a)** Il lucchetto delle note è un montaggio di `trgfn_doc_righe_lock_fuori_bozza`, con un argomento in più per la condizione sulla riga. L'ordine col giro 4 dell'immutabilità lo dà Tid col via |
| D-RD-28 | **(a)** Le note di testata scritte a mano su una fattura in bozza si perdono alla rigenerazione del lotto: dichiarato nella guida |

### 10.6 Le tre scelte sui pezzi che mancano (2026-12-07)

✅ **Decise da Tid il 2026-12-07, come proposto**: Q-RD-1 (a), Q-RD-2 (a), Q-RD-3 (a). Sulla
Q-RD-3 Tid: «non abbiamo produzione […] facciamo la cosa più pratica». La cosa più pratica è
numerare le righe da 1 per preventivo nell'ordine di oggi: copiare `ordine` com'è non regge sul
modello, perché la colonna ammette lo stesso valore (0 di default, NULL) su più righe e l'indice
univoco non si creerebbe.

C7 (le viste del secondo livello) e C9 (gli esiti delle guide, fatti: §4) non chiedono una
decisione. Restano tre scelte.

**Q-RD-1 — Le note del reso le legge anche il cliente?** (C6) Oggi il cliente legge le note di
ordini e fatture, non quelle di preventivi, DDT, contratti e offerte. (a) No: la partizione del
reso nasce solo per l'operatore, come il DDT; (b) sì, con la regola della D-RD-24. Proposta:
**(a)**; si apre quando l'area clienti mostrerà i resi.

**Q-RD-2 — Chi fa stampare le note di riga, e il reso.** (C8) (a) La sessione DB pubblica una
versione nuova dei sei template standard con le note di riga, nel giro 2, e il BE porta le note
nei dati della stampa; il template del reso resta fuori da questo brief; (b) come la (a), più il
template del reso; (c) i template restano come sono e le note non si stampano finché non c'è un
cantiere delle stampe. Proposta: **(a)**.

**Q-RD-3 — Come passa la conversione dei preventivi.** (C11) Riempire `riga_nr` sulle righe che
esistono è una modifica, e i guard la fermano sui preventivi fuori bozza. (a) Il changeSet
spegne i trigger della tabella per quella sola istruzione e li riaccende, nella stessa
transazione; (b) i preventivi fuori bozza tengono il numero che hanno e si rinumerano solo quelli
in bozza: non regge, perché con `ordine` a 0 su più righe l'indice univoco non si crea. Proposta:
**(a)**, da provare contro la regola §11.5 delle linee guida SQL (DDL sui trigger generati).

## 11. Giro 2: come si costruisce (2026-12-08)

Via di Tid e range `20261208-19 … -58` il 2026-12-08. Il censimento è fatto sul catalogo dello
scratch (`zeroerp_ruoli`, giro 1 applicato); le scelte qui sotto sono di **costruzione**, dentro le
decisioni prese. Una sola tocca una riga del §7 (K-4), ed è scritta come tale.

### 11.1 Che cosa ha trovato il censimento

* ⚠️ **Il §3.4 sbagliava: il controllo «la nota di riga appartiene alla testata» c'è già.** È
  `script.trgfn_note_validate_generic`, montato su tutte le partizioni di vendita tranne
  `note_attivita_fatturabili` (argomenti: la tabella delle righe e la sua FK verso la testata) e
  su `acquisti.note_ordini`, `acquisti.note_ddt`. Rifiuta con `E_NOTE_RIGA_MISMATCH`. Il
  censimento del 2026-12-07 ha cercato il controllo nel backend (`riga_belongs_to_parent`) e non
  fra i trigger. La D-RD-20 non chiede quindi un building block nuovo, ma di portare quello che
  c'è alla regola delle letture correlate (linee-guida-trigger, «`BEFORE` e `AFTER`»): oggi legge la
  riga **sotto la row security di chi scrive**, e una riga che chi scrive non vede diventa una
  riga «di un'altra testata». Il magazzino (S-A10) lo aggancia così com'è.
* I verbi di vendita sul modello «una scrittura = un verbo» sono `SECURITY DEFINER`, chiedono il
  livello con `script.fn_guard_livello(utente, 'vendite', '<oggetto>', 'TUTTO')` e il perimetro con
  `script.fn_check_user_emittente_scope` (esempio: `vendite.fn_genera_ddt_riconsegna`). Gli oggetti
  `preventivo`, `ordine`, `ddt`, `reso` sono in `config.area_model_overrides`.
* Nessuna funzione DB e nessun pgTAP scrive `riga_nr` in un `UPDATE` (solo nei `WHERE`).
* Nessuna funzione DB scrive in `vendite.note`.
* `attivita_fatturabili.fattura_riga_id` è il legame dell'attività alla riga di fattura: lo scrive
  la pipeline (`batch_insert_righe_and_mark`).
* Nessuna tabella di righe ha `FORCE ROW LEVEL SECURITY`.

### 11.2 Le scelte di costruzione

* **K-1 — Il numero di riga si cambia solo dal database (D-RD-26).** Un guard `a05` sulle cinque
  righe rifiuta un `riga_nr` che cambia, salvo la porta (GUC con tabella e testata, e il
  proprietario della tabella: linee-guida-trigger, «Una porta nel guard»). Un building block
  `INVOKER` applica le posizioni nuove di un documento in due passate (prima in negativo), sotto
  il lucchetto della testata, e apre la porta lui: chiamato dall'app non è il proprietario, e il
  guard lo ferma. Lo chiamano due sole strade, tutte e due `SECURITY DEFINER`:
  * **lo spostamento** (D-RD-7, D-RD-26): un verbo solo,
    `vendite.fn_documento_riga_sposta(documento, riga, posizione)`, con l'elenco chiuso dei
    documenti (preventivo, ordine, DDT, reso; la fattura no, D-RD-12). Livello `TUTTO`
    sull'oggetto del documento, perimetro dell'emittente; «solo in bozza» lo dice il lucchetto
    `a05` delle righe, che l'`UPDATE` attraversa;
  * **la rinumerazione alla cancellazione** (D-RD-18): un trigger `AFTER DELETE` per istruzione,
    con la tabella di transizione. Ogni riga che resta scala di quante righe tolte la precedevano:
    i buchi che c'erano restano (D-RD-26), quelli della cancellazione si chiudono.
* **K-2 — Il lucchetto delle note (D-RD-16, D-RD-27).** La grammatica di
  `trgfn_doc_righe_lock_fuori_bozza` prende un ottavo argomento, la **colonna della condizione**:
  la regola vale se la colonna è vera nella riga di prima **o** in quella nuova. Così una nota da
  stampare non si scrive, non si cambia e non si toglie; una nota interna sì, ma non passa a «si
  stampa» (vera nella riga nuova). Montato sulle sei partizioni dei documenti col lucchetto
  (preventivo, contratto, offerta, ordine, DDT, reso), con un codice suo, che parla di note. Sulla
  fattura il guard di congelamento prende lo stesso argomento: la condizione si legge da una
  funzione sola, usata da tutti e due (regola del 2).
* **K-3 — `script.trgfn_note_validate_generic` legge con gli occhi del proprietario** (§11.1), con
  la tabella e la colonna lette dal montaggio, non passate per nome.
* **K-4 — ⚠️ La copia delle note verso la fattura la fa il database, non la pipeline.** La D-RD-19
  vuole che le note di riga della fattura le scriva solo la generazione: il database la può
  far rispettare solo se la copia è sua. La copia scatta quando l'attività si lega alla riga di
  fattura (`fattura_riga_id` da vuoto a valorizzato) e scrive sulla riga le note dell'attività che
  non ci sono già (D-RD-11: stesso testo, stessa posizione, una volta sola); un guard sulle note di
  riga di `note_fatture` rifiuta le altre strade. **Corregge il §7, riga 5**: la pipeline non
  copia le note, le legge per la chiave di raggruppamento (D-RD-15). Lo dico a Tid alla consegna.
* **K-5 — La catena.** Le note di riga si copiano da una riga all'altra con un building block
  solo (le chiamano sei funzioni): da `(tipo, righe sorgente)` a `(tipo, testata, righe nuove)`,
  col loro `in_stampa`, `posizione` e `seq`. Le funzioni di generazione smettono di scrivere
  `riga_nr` (debito del giro 1).

### 11.3 I lotti

| Lotto | Che cosa | Stato |
| --- | --- | --- |
| A | `riga_nr` nel guard `pending` (D-RD-25); K-1: guard, building block, verbo di spostamento, rinumerazione alla cancellazione | ✅ 2026-12-08 scritto e provato sullo scratch (`20261208-19 … -23`; tre codici d'errore nuovi; pgTAP `vendite/test-righe-posizione-v1`; il guard nella lista chiusa di `dbops/test-immutabilita-parla-per-prima-v1`; `zeroerp.righe_posizione` nel registro delle GUC). Sullo scratch, da owner: il test nuovo ha rossi il 5 e il 7 per costruzione (il proprietario è la porta) e l'8 e il 9 di conseguenza; 37 pgTAP vicini (cancellano righe, toccano `riga_nr` o il guard `pending`) invariati con e senza l'estratto; `vendite/test-documenti-numerazione-trasloco-v1` non si prova così (non comincia con `BEGIN`). ✅ 2026-12-08 applicato su scratch e dbdev, verde col runner, doc rigenerata, committato |
| B | K-2, K-3, K-4: il lucchetto delle note, la lettura del validatore, la fattura | ✅ 2026-12-08 scritti e provati sullo scratch: K-2 e K-3 (`20261208-24 … -30`; due codici nuovi; pgTAP `vendite/test-note-lock-in-stampa-v1`, `vendite/test-note-riga-testata-v1`; aggiornati gli elenchi chiusi della grammatica e dei montaggi in `script/test-doc-lock-montaggio-v1`, `vendite/test-testata-dopo-emissione-rdb-v1`, `vendite/test-trgfn-doc-righe-lock-fuori-bozza-v1`; 61 vicini del K-2 e 8 del K-3 invariati); K-4 (`20261208-31`, `-32`; un codice nuovo; pgTAP `vendite/test-note-riga-fattura-dalla-generazione-v1`, il 5 rosso da owner per costruzione; il guard nella lista chiusa di `dbops/test-immutabilita-parla-per-prima-v1`; `zeroerp.note_fattura_riga` nel registro delle GUC). ✅ 2026-12-08 applicato su scratch e dbdev, verde col runner, doc rigenerata, committato |
| C | K-5: descrizione su commesse e attività (D-RD-3, D-RD-23), le note all'emissione (D-RD-22), le sei funzioni di generazione, i builder pgTAP | ✅ 2026-12-09 scritto e provato sullo scratch (`20261208-33 … -47`; nessun codice nuovo; pgTAP nuovo `vendite/test-righe-catena-descrizione-note-v1`, adeguato `vendite/test-righe-posizione-in-coda-v1`; i segnaposto `-48 … -50` tolti). Da applicare (Tid). Costruzione ed esiti al §11.5. ⚠️ Fino al 2026-12-09 qui c'era «in corso: range `20261208-33 … -50` dal 2026-12-08, occupato coi segnaposto» |
| D | I sei template standard con le note di riga (Q-RD-2): aspetta la forma dei dati che il BE porta alla stampa (§7, riga 6), che va concordata | da fare |

### 11.4 Guide dei lotti A e B (2026-12-08)

`scripts/guide_coinvolte.py` sugli oggetti del lotto B:

| Guida o nota | Esito |
| --- | --- |
| `guide/modello-documento-di-vendita` | guida indietro, aggiornata nello stesso giro: le note col blocco fuori bozza solo se si stampano, il congelamento della fattura, le note di riga della fattura dalla generazione |
| `guide/fatturazione` | guida indietro, aggiornata nello stesso giro: le note di riga della fattura le copia il database dalle attività (K-4). La riga di D-RD-28 (la nota di testata persa alla rigenerazione del lotto) resta per la chiusura del giro |
| `guide/gestione-contratti` | coerente: cita il blocco delle righe, che non cambia |
| `guide/gestione-listini` | coerente: cita `attivita_fatturabili` per i prezzi |
| `dbzero/catalogo/_note-partizioni`, `dbzero/magazzino/_note-partizioni` | coerenti: parlano delle loro note, fuori dal lucchetto dei documenti di vendita |

Orfani: `script.trgfn_note_validate_generic`, `vendite.note_fatture`,
`vendite.trgfn_fattura_satellite_guard_congelamento` sono dettagli interni, descritti dalle
guide aggiornate qui sopra. ⚠️ Fino al 2026-12-08 qui c'era «gli esiti delle guide del lotto A si
danno alla chiusura del giro»: un esito rimandato è un censimento saltato. Dati da `/verifica-db` lo
stesso giorno, con `scripts/guide_coinvolte.py` sui `20261208-19 … -32`:

| Guida o nota (lotto A) | Esito |
| --- | --- |
| `guide/gestione-preventivi`, `gestione-ordini`, `gestione-ddt` | **guida indietro, già nel §4**: non dicono niente della posizione; si aggiornano col giro (o con la guida delle righe, D-RD-9-bis). Lo spostamento non ha ancora una strada a video (§7): la frase «una riga col prezzo in attesa di approvazione non si modifica» di gestione-preventivi resta vera per il contenuto della riga (D-RD-25 libera solo la posizione) |
| `guide/modello-documento-di-vendita` | **guida indietro**: non dice che la posizione delle righe la decide il database (coda all'inserimento, spostamento, rinumerazione alla cancellazione, D-RD-26). Va con la guida delle righe (D-RD-9-bis, fase 5), non ricopiata qui |
| `guide/architettura-permessi-e-autorizzazioni` §7.4-7.5, `contratto-guc-app` | **coerenti**: il verbo è «una scrittura = un verbo» (livello, perimetro in testa, DEFINER); le due GUC nuove sono porte «GUC + proprietario», e l'elenco delle porte sta in `postgresql/parametri-personalizzati-(GUC)`, aggiornato nello stesso giro |
| `guide/storicizzazione-tabelle` | **coerente**: lo spostamento scrive due righe di storico per riga spostata (le due passate, D-RD-17 accettato); la guida non promette una riga per gesto |
| `guide/gestione-offerte-commerciali`, `iva-risolutore-di-riga`, `automazione-db`, `Messaggi-di-Errore-e-Generazione-Log` | **coerenti**: le eccezioni d'offerta non hanno `riga_nr` (la voce del guard `pending` non toglie niente); l'emittente del perimetro; `dbops.fn_trigger_lettura_ammessa` riusato com'è; i codici nuovi seguono la tassonomia |

### 11.5 Il lotto C (2026-12-09)

**I changeSet.**

| ChangeSet | Che cosa |
| --- | --- |
| `20261208-33` (`00_schema`) | `descrizione varchar(200)` su `commesse_attivita` e `attivita_fatturabili`; le righe che esistono la prendono, in ordine, dalla riga di documento (`config.sorgenti.righe_table` che ha una `descrizione`), dalla riga di fattura rettificata, dall'articolo; l'attività fatturabile dalla riga di fattura, poi dalla riga di commessa, poi dall'articolo. Trigger delle due tabelle spenti per nome e riaccesi nel loro modo; poi `NOT NULL` |
| `-34` | `script.trgfn_righe_default_posizione_descrizione`: la grammatica la dice la tabella (con `riga_nr` un argomento, senza nessuno); montato `a01` sulle due tabelle, senza argomento: resta il solo default della descrizione |
| `-35` | Il building block `script.fn_note_righe_copia` (INVOKER): copia le note di riga da righe a righe, coppia per coppia, `seq` in coda; con `p_una_volta` non ripete una nota che la riga ha già |
| `-36`, `-37` | `vendite.fn_upsert_commessa_attivita` scrive la descrizione (D-RD-23); `vendite.fn_emit_attivita_fatturabili_da_commessa` la porta sull'attività e copia le note di riga della riga di documento (D-RD-22); la riemissione le toglie e le riscrive |
| `-38` | La copia K-4 sulla riga di fattura passa dal building block (`p_una_volta`): la copia in linea si ritira (regola del 2) |
| `-39 … -43` | Le cinque generazioni copiano le note di riga: preventivo → ordine, revisione del preventivo, offerta → ordine (dall'eccezione), ordine → bolla, reso → bolla di riconsegna (DEFINER). Le ultime tre smettono di scrivere `riga_nr` |
| `-44 … -47` | I quattro builder pgTAP smettono di scrivere `riga_nr` |

**Le scelte di costruzione.**

* La riga di documento da cui viene la descrizione si trova **dal catalogo**: la tabella delle righe del tipo di sorgente (`config.fn_sorgente_livelli`) ha una colonna `descrizione`. Così restano fuori da soli i contratti (D-RD-13) e i consumi, senza un elenco.
* Una rettifica (sorgente vuota) prende la descrizione della riga di fattura che corregge (V-1); senza nessuna delle due, il default del trigger dà quella dell'articolo.
* Le note dell'attività si **rinfrescano** alla riemissione (si tolgono e si ricopiano): la riga non è fatturata, lo garantisce il rifiuto di prima.
* Il `seq` delle note copiate si rinumera in coda a quelle che la riga di destinazione ha già, nella stessa posizione; l'ordine della riga d'origine resta.
* La copia K-4 è dentro il building block, con `p_una_volta`: una sola copia delle note di riga nel database.
* Offerta → contratto non copia note: i contratti «restano come oggi» (D-RD-13).
* Il building block prende la tabella delle note come `regclass`: gli acquisti lo agganceranno (§9-quater dell'analisi).
* I `DECLARE` riscritti sono ancorati (`%TYPE`, `%TYPE[]` per gli elenchi di righe); restano nudi, con la ragione accanto, i contatori, i booleani di stato e i frammenti jsonb.

**Le prove (scratch, 2026-12-09).** L'estratto dei quindici changeSet passa per intero in `ROLLBACK`; le funzioni riscritte hanno firma, risultato, `SECURITY`, `proconfig`, volatilità e costo uguali al vivo, una per nome. pgTAP: `vendite/test-righe-catena-descrizione-note-v1` (nuovo, 16, una asserzione per tratta) e `vendite/test-righe-posizione-in-coda-v1` (adeguato: il presidio dei montaggi conta i due nuovi, più due casi senza `riga_nr`; 16) verdi; 233 vicini invariati. Due non dicono niente, per cause loro: `vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1` si interrompe uguale anche senza l'estratto (sullo scratch manca `anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile`), `test-documenti-numerazione-trasloco-v1` non apre con `BEGIN` e lo script di prova non lo lancia.

**Le guide** (`scripts/guide_coinvolte.py` sui file del lotto):

| Guida o nota | Esito |
| --- | --- |
| `guide/gestione-commesse` §2, §6 | guida indietro, aggiornata nello stesso giro: da dove viene la descrizione della riga di commessa; descrizione e note sull'attività all'emissione, e la riemissione |
| `guide/fatturazione` | guida indietro, aggiornata nello stesso giro: chi scrive le note dell'attività e la strada della descrizione |
| `guide/gestione-preventivi`, `gestione-ordini`, `gestione-ddt`, `gestione-offerte-commerciali` | guida indietro, già nel §4: le note di riga che viaggiano con la riga vanno nella guida delle righe (D-RD-9-bis, decisione aperta di Tid), non ricopiate in quattro guide |
| `guide/modello-documento-di-vendita` | coerente: il lucchetto delle note fuori bozza non cambia; le destinazioni delle copie sono documenti in bozza |
| `dbzero/catalogo/_note-partizioni`, `dbzero/magazzino/_note-partizioni` | coerenti: le loro note non viaggiano |
| `guide/pgtap-come-si-scrive-un-test`, le guide dei permessi, degli emittenti e dei log | coerenti: toccate per oggetti di passaggio (builder, perimetro, log degli errori), che il lotto non cambia |

Orfano: `script.fn_note_righe_copia` è nuovo, ed è un dettaglio interno della regola «le note di riga viaggiano con la riga»: la sua sede è la guida delle righe (D-RD-9-bis).

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-09). Corpi riletti contro il vivo di dbdev
(`pg_get_functiondef`): le differenze sono solo quelle dichiarate qui sopra; attributi, firme e
`proconfig` uguali. Scrittori di `commesse_attivita` e `attivita_fatturabili` censiti sul catalogo:
inseriscono solo l'upsert e l'emissione, gli altri passano dall'upsert (`fn_accredita_riga_reso`,
`fn_aggiungi_onere_commessa`, `fn_batch_upsert_commessa_attivita`). Scrittori di `riga_nr` a mano
sulle righe di vendita: restano solo le sette funzioni del lotto. Le note `ATTIVITA` hanno
`target_id = target_riga_id`: la copia K-4 leggeva `target_id`, il building block legge
`target_riga_id`, ed è la stessa cosa per tutti gli scrittori (l'emissione, i pgTAP); nessun
validatore la impone sulla partizione.

* **Corretto: `-33` leggeva la tabella delle righe da `config.sorgenti.righe_table`**, con la ragione
  «su un database nuovo `config.fn_sorgente_livelli` nasce dopo». Non è vero: nasce in `20261106-10`,
  e da zero `00_schema` e `20_code` girano mescolati per numero (linee-guida-sql §11.14). Ora il
  backfill legge la tabella dalla stessa sede di `-36`, la funzione; prova rifatta, verde.
* ⛔ **V-C-1, aperta: le righe dei componenti di un kit prenderebbero la descrizione e le note del
  kit.** Un kit genera una riga di commessa per componente (`gestione-listini`, «Componenti vs riga
  padre»): `articolo_id` è il componente, `sorgente_riga` è la riga del kit sul documento, e
  `meta.componente_di` lo dice. `-36` (e il backfill di `-33`) danno a ogni componente la
  descrizione della riga del kit, e `-37` copia le note del kit su ogni attività di componente, e da
  lì su ogni riga di fattura del kit. Oggi la riga di fattura del componente ha la descrizione del
  componente, e il nome del kit sta in `fatture_righe.kit_descrizione_padre`. Su dbdev, il
  2026-12-09, le sole righe con un articolo diverso da quello della riga sorgente sono quelle dei
  componenti (fatto datato, non motivo). Il test della catena non costruisce un kit.
  ⚠️ (2026-12-09, dopo la verifica) **Il lotto C è applicato su dbdev** (00:30, col `-33` già
  corretto), pgTAP verdi, doc rigenerata. Quindi V-C-1 si corregge con **changeSet nuovi**, non
  toccando `-33`, `-36`, `-37`. Su dbdev, alle 00:35: 26 righe di commessa di componenti, 23 hanno
  ora la descrizione del kit (il backfill); 21 attività fatturabili di componenti, 18 già su una riga
  di fattura (hanno preso la descrizione di quella riga, che è giusta); nessuna nota copiata sui
  componenti. Fatti datati: dicono che cosa va riparato, non come.

  **V-C-1, detto semplice.** Un kit si vende su una riga sola («Kit ufficio», con le sue note). In
  commessa diventa tante righe quanti sono i pezzi (scrivania, sedia, lampada). Il lotto C dice
  «l'attività prende descrizione e note dalla riga del documento da cui nasce»: per i pezzi quella
  riga è il kit. Così oggi la scrivania si chiama «Kit ufficio», e le note del kit finirebbero
  ripetute su scrivania, sedia e lampada. Prima del lotto la scrivania si chiamava «scrivania», e il
  nome del kit la fattura lo porta a parte (`kit_descrizione_padre`, la riga di testa del kit).
  Le decisioni sono tre.

  * **V-C-1-a, il nome del pezzo.**
    (a) **il pezzo prende il nome del suo articolo**, come prima (proposta);
    (b) il pezzo prende il nome del kit (com'è adesso, dopo il lotto C).
    Con (b) una fattura col kit stampa tre righe «Kit ufficio» con prezzi diversi.
  * **V-C-1-b, come il database riconosce un pezzo di kit.**
    (a) **l'articolo dell'attività è diverso da quello della riga del documento** (proposta: è la
    struttura stessa, non dipende da chi scrive l'attività);
    (b) il segno `meta.componente_di` che il BE scrive (dipende da un campo libero del backend).
  * **V-C-1-c, dove vanno le note della riga del kit.**
    (a) **per ora da nessuna parte in fattura**: restano sul documento, e la riga di testa del kit in
    fattura (che compone il BE) le prenderà in un giro suo, come richiesta al BE nel §7 (proposta);
    (b) sul primo pezzo del kit;
    (c) su tutti i pezzi (com'è adesso: ripetute).

  ✅ **Decise da Tid il 2026-12-09 come proposto: V-C-1-a (a), V-C-1-b (a), V-C-1-c (a).**
  ✅ **Costruita lo stesso giorno** (sotto, «V-C-1, la costruzione»).

  **Che cosa si fa dopo le risposte** (con la proposta: a, a, a). Due changeSet nuovi:
  `vendite.fn_upsert_commessa_attivita` e `vendite.fn_emit_attivita_fatturabili_da_commessa` leggono
  descrizione e note dalla riga del documento solo se l'articolo è lo stesso; un changeSet di
  riparazione riporta al nome dell'articolo le righe di commessa dei pezzi e le loro attività non
  ancora su una fattura (quelle già in fattura restano: hanno il nome della riga di fattura). Il test
  della catena costruisce un kit. Le guide `gestione-commesse` (§2) e `gestione-listini` («Componenti
  vs riga padre») dicono la regola del pezzo.

Guide che `scripts/guide_coinvolte.py` trova sul lotto e che la tabella sopra non nominava:

| Guida | Esito |
| --- | --- |
| `guide/gestione-listini`, «Componenti vs riga padre» | **il lotto la contraddiceva** sui kit: V-C-1, decisa e costruita; la guida dice ora la regola del pezzo (2026-12-09) |
| `guide/sorgente-polimorfa` | coerente: `sorgente_riga` dice la riga del documento, ed è da lì che la descrizione si legge |
| `guide/iva-risolutore-di-riga` | coerente: l'accredito del reso passa dall'upsert, e la rettifica prende la descrizione della riga di fattura (test 16) |
| `guide/uso-di-obsoleto`, `gestione-pratiche`, `automazione-db`, `processi-pgagent-funzionali` | coerenti: toccate per oggetti di passaggio (il guard dell'onere, `config.sorgenti`, il log), che il lotto non cambia |

**V-C-1, la costruzione** (sessione DB, 2026-12-09; V-C-1-a, -b, -c (a)). Scritti e provati;
applicati su dbdev da Tid lo stesso giorno, pgTAP verdi, doc rigenerata, la query di controllo (nessun pezzo
con una descrizione diversa da quella del suo articolo) a zero righe, committati.

| ChangeSet | Che cosa |
| --- | --- |
| `20261208-53` (`20_code`) | Il building block `vendite.fn_riga_documento_dell_attivita(tipo, riga, articolo)`, INVOKER, STABLE: la riga di documento che l'attività **è** (la `sorgente_riga` con lo stesso articolo, nella tabella delle righe del tipo da `config.fn_sorgente_livelli`), con la sua descrizione (NULL se la tabella non ha la colonna, come le righe di contratto). Nessuna riga per il pezzo di un kit. Una regola, tre lettori (regola del 2) |
| `-54` | `vendite.fn_upsert_commessa_attivita` legge la descrizione dal building block: il pezzo resta senza e prende quella del suo articolo dal trigger `a01`. La lettura in linea di `-36` si ritira. Il resto del corpo da `-36`, uguale al vivo |
| `-55` | `vendite.fn_emit_attivita_fatturabili_da_commessa` copia le note di riga solo se l'attività è la riga (il building block). Le note del contratto, che la tabella delle righe senza descrizione portava, continuano a viaggiare: la regola guarda l'articolo, non la descrizione |
| `-56` (`00_schema`) | La riparazione: le righe di commessa che non sono la loro riga di documento prendono la descrizione che lo smistamento darebbe adesso (rettifica, poi articolo); le loro attività non ancora su una fattura la seguono. Trigger spenti per nome letto da `pg_trigger`, come in `-33`. Si ferma se la row security vale per chi migra. `COMMENT` di `commesse_attivita.descrizione` con la regola del pezzo |

**Le prove (2026-12-09).** Scratch: estratto per intero; `vendite/test-righe-catena-descrizione-note-v1`
(ora 18: 11-bis il pezzo tiene il nome del suo articolo, 11-ter non prende le note del kit) è
16/2 senza i changeSet, coi due rossi proprio sui casi del kit, e 18/18 con; vicini invariati
(`test-sorgente-commesse-attivita-v1` 22, `test-attivita-fatturabili` 36, `test-righe-posizione-in-coda-v1` 16,
`test-commesse-stati-commessa-v1` 20, `test-annullo-commessa-v1` 37, `test-note-riga-fattura-dalla-generazione-v1`
8 + il rosso da owner per costruzione). Dbdev, in `ROLLBACK` (lo scratch non ha dati): dopo la
riparazione nessun pezzo ha il nome del kit, nessuna riga che è la sua riga di documento cambia
descrizione, le attività dei pezzi non in fattura seguono la riga di commessa (3/3).
Nel test il pezzo ha una `segment_key` sua (`p_chiave_etichetta`): con la stessa chiave dell'ORD
l'upsert lo scriveva **sopra** la riga ORD, e il caso non si vedeva.

**Guide**: `gestione-commesse` (§2, §6, «Vedi anche» col building block), `fatturazione` (le note
dell'attività), `gestione-listini` («Componenti vs riga padre»): aggiornate. Al BE: la riga 5 e la
5-ter del §7.
