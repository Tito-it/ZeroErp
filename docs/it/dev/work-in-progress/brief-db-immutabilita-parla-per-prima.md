# Brief DB — L'immutabilità parla per prima: i guard d'immutabilità in `a05`

## ⏭️ Chi riparte — aggiornato al 2026-12-07

**Riparte: il team BE/FE col passo del §10.17.5** (la chiave `riga_ferma`, ora mancante: `check_i18n_keys` rosso finché non c'è; l'utility che salta `RIGA_SPEDITA` e `RIGA_FERMA`; i file elencati), poi il giro 4, col suo via. Il giro di Q-IM-DC-1 (b), `20261207-08` … `-11`, col ritiro di `script.fn_doc_colonna_modificabile`, è scritto, provato, verificato, applicato, coi pgTAP verdi sul runner e la doc rigenerata il 2026-12-07, e committato da Tid lo stesso giorno, **prima** del passo BE/FE (§10.17.6). Q-IM-3B-1 (a) lato DB è committata (`63d8d0ac7`, #380), il passo BE/FE del §10.16 pure (`e0a82aebb`, #381), 2026-12-07. `20261207-01`, `-02` verificati, applicati, pgTAP verdi sul runner e doc rigenerata il 2026-12-07 (§10.15.3, §10.15.4). Q-IM-3B-1 (a) è scritta e provata sullo scratch il 2026-12-06 (§10.15), e corregge anche la check per riga, che dal `-52` chiedeva il lucchetto senza la sua riga. Il team BE/FE ha la richiesta del §10.14.1 e quella del §10.15.1. Il giro 3-bis è applicato, verde e committato il 2026-12-06 (`0ef8fd7ed`). Verificato lo stesso giorno (§10.14.3: nessun difetto nei changeSet, il presidio delle funzioni volatili allargato ai nomi senza schema). Il giro è scritto e provato sullo scratch il 2026-12-06: `20261206-49` … `-59` (range `-49` … `-62`, via di Tid lo stesso giorno; `-60` … `-62` per le correzioni). D-IM-11-a … -c decise il 2026-12-06 come proposto; la premessa di D-IM-11-b è smentita, la decisione no (§10.14). Il
passo BE/FE del giro 3 (§10.13: nessun cambio di comportamento, policy e commenti) è committato il 2026-12-06
(`63b4fbd48`, #374) e arrivato su `dev/db-tid` lo stesso giorno. Il giro 3 è chiuso sul DB il 2026-12-06: applicato, pgTAP verdi
sul runner, doc rigenerata (Tid), committato. Era scritto e provato sullo scratch lo stesso giorno, e verificato (`/verifica-db`, §10.11: un changeSet di correzione,
`-36`): range **`20261206-27` … `-40`**, usati `-27` … `-36`, `-37` … `-40` riservati alle correzioni. Le garanzie ritirate sono al §10.9. D-IM-10 confermata da Tid lo stesso giorno; il giro 3 è allargato al lettore del montaggio e al ritiro
delle copie (§10.3). L'analisi della ripartenza è il §10 (2026-12-06). Il passo 6-bis del team BE (§9.9, con D-IM-9 decisa (a) e costruita) è
committato il 2026-12-06 (`15a25ccd8`, #369) e arrivato su `dev/db-tid` lo stesso giorno. Il giro 2 (`20261206-01` … `-06`) è
chiuso sul DB il 2026-12-06: scritto, provato, verificato (§9.6, §9.8), applicato, pgTAP verdi sul runner, doc
rigenerata (Tid), committato. Restano poi il giro 3 (D-IM-2-bis, con la richiesta al BE/FE del §7.6) e il giro 4 (D-IM-4, col §7.4 scritto
prima), ciascuno col suo via, e l'archiviazione.

Il 2026-12-06 il giro 1 e il passo 6 risultano committati: il DB in `bdfe30b91` (merge #360), il BE in `aa7f860bb`,
arrivato su `dev/db-tid` col merge `ee3b9d525`. Lo stesso giorno, verificato che
`script.trgfn_righe_guard_esclusione_immutabile` è **in uso** e non si ritira; la guida `gestione-contratti` ora la
cita (§6.6).

Il 2026-12-06 sono corretti due pgTAP che chiedevano «il primo trigger» e non sapevano del montaggio `a01` del
maiuscolo (§8.11), verdi e committati.

Il passo 6 è chiuso dal team BE il 2026-12-05 (§8.11): censimento senza consumatori da adeguare, policy rigenerate.
Il giro 1 è chiuso sul DB il 2026-12-05: `/verifica-db` fatta (§8.10), migrazione applicata, pgTAP verdi, doc
rigenerata (Tid, §8.9).

Storia: il giro 1 è scritto e provato sullo scratch il 2026-12-05 (§8.3 … §8.8), col via e il range
(`20261205-01` … `-07`) dati da Tid lo stesso giorno. L'analisi critica (§5), l'analisi (§6) e la
seconda analisi critica (§7) sono fatte il 2026-12-04; tutte le decisioni sono prese: D-IM-1 … D-IM-5, con D-IM-1-bis,
D-IM-2-bis, E1-bis ed E5-bis che correggono D-IM-1, D-IM-2, E1 ed E5. Nessuno sviluppo.
Nasce da Q-PI-6 (b) di
[brief-db-padre-inesistente-prima-della-fk](../work-done/2026/brief-db-padre-inesistente-prima-della-fk.md) (§5.9,
Tid 2026-12-03: «il cantiere generale si apre come brief nuovo»), archiviato il 2026-12-04.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | sessione DB | ✅ 2026-12-04 Analisi critica del brief; D-IM-1, D-IM-2 decise (Tid) | §5 | — |
| 1 | Tid | ✅ 2026-12-04 D-IM-3; il via all'analisi | §5.3 | 0 |
| 2 | sessione DB | ✅ 2026-12-04 L'analisi sul catalogo; guide con esito | §6 | 1 |
| 3 | Tid | ✅ 2026-12-04 D-IM-1-bis, D-IM-2-bis, D-IM-4 | §6.7 | 2 |
| 3-ter | sessione DB | ✅ 2026-12-04 Seconda analisi critica: E1-bis, E5-bis, D-IM-5 | §7 | 3 |
| 3-quater | Tid | ✅ 2026-12-04 E1-bis, E5-bis, D-IM-5 | §7 | 3-ter |
| 3-bis | Tid | ✅ 2026-12-05 Il via al primo giro e il range | §8 | 3-quater |
| 4 | sessione DB | ✅ 2026-12-05 Giro 1 (§8): changeSet, CSV, pgTAP, guide; prova sullo scratch | §8 | 3-bis |
| 4-ter | sessione DB nuova | ✅ 2026-12-05 `/verifica-db` sul giro 1 | §8.10 | 4 |
| 4-bis | sessione DB | ✅ 2026-12-06 Giro 2 (§9): changeSet, CSV, pgTAP, norma, pagine; prova sullo scratch | §9 | 5 |
| 4-quater | sessione DB nuova | ✅ 2026-12-06 `/verifica-db` sul giro 2: nessun difetto | §9.8 | 4-bis |
| 4-quinquies | Tid | ✅ 2026-12-06 Apply del giro 2, pgTAP verdi sul runner, doc rigenerata; committato | §9.6, §9.8 | 4-quater |
| 6-bis | team BE | ✅ 2026-12-06 La richiesta del giro 2: policy rigenerate, censimento della frase; un caso (D-IM-9) | §9.7, §9.9 | 4-quinquies |
| 6-ter | Tid, team BE | ✅ 2026-12-06 D-IM-9 (a): sull'esclusione del contratto parla il lucchetto del DB; committata (`15a25ccd8`, #369) | §9.9 | 6-bis |
| 4-septies | sessione DB | ✅ 2026-12-06 Analisi della ripartenza: il lettore vero è `fn_doc_testata_in_stato`; il reso coerente | §10 | 6-ter |
| 4-octies | Tid | ✅ 2026-12-06 D-IM-10 confermata; il via al giro 3, range `20261206-27` … `-40` | §10.5, §10.8 | 4-septies |
| 4-sexies | sessione DB | Giro 3 ✅ 2026-12-06 scritto e provato (§10.10), ✅ 2026-12-06 verificato (§10.11), applicato, pgTAP verdi, doc rigenerata, committato; giro 4 col suo via, dopo il commit di L5 e L6 | §6.8, §7.7, §10 | 4-octies |
| 5 | Tid | ✅ 2026-12-05 Apply, pgTAP verdi, doc rigenerata; committato (`bdfe30b91`, #360) | §8.9 | 4-ter |
| 6 | team BE/FE | ✅ 2026-12-05 Il censimento della **frase** che cambia su una colonna bloccata; policy rigenerate; committato (`aa7f860bb`) | §8.8, §8.11 | 5 |
| 4-novies | Tid | ✅ 2026-12-06 D-IM-11: il building block del lucchetto, le regole condizionali nella capability; ✅ 2026-12-06 D-IM-11-a (a), D-IM-11-b STABLE, D-IM-11-c (a); restano il via e il range | §10.12 | 4-sexies |
| 4-undecies | team BE/FE | ✅ 2026-12-06 La richiesta del giro 3: nessun campo del form cambia stato, policy rigenerate, commenti allineati; committata (`63b4fbd48`, #374) | §10.6, §10.13 | 4-sexies |
| 4-decies | sessione DB | Giro 3-bis ✅ 2026-12-06 scritto e provato sullo scratch (`-49` … `-59`): il building block, le due funzioni della testata con la riga, i chiamanti | §10.12, §10.14 | 4-novies |
| 4-duodecies | sessione DB nuova | ✅ 2026-12-06 `/verifica-db` sul giro 3-bis | §10.14.3 | 4-decies |
| 4-terdecies | Tid | ✅ 2026-12-06 Apply del giro 3-bis, pgTAP verdi sul runner, doc rigenerata, commit (`0ef8fd7ed`) | §10.14.2 | 4-duodecies |
| 4-quindecies | sessione DB | Q-IM-3B-1 (a) ✅ 2026-12-06 scritta e provata sullo scratch (`20261207-01`, `-02`): il motivo suo per la promessa di consegna ferma dal lucchetto, e la riga passata dalla check per riga | §10.14.3, §10.15 | 4-terdecies |
| 4-sexdecies | team FE | ✅ 2026-12-07 La chiave `colonna_ferma` (§10.15.1, punto 1): aggiunta, `check_i18n_keys` verde; da committare | §10.15.1, §10.16 | 4-quindecies |
| 4-septdecies | sessione DB nuova, poi Tid | ✅ 2026-12-07 `/verifica-db` su `20261207-01`, `-02` (§10.15.3); apply, pgTAP verdi sul runner, doc rigenerata (§10.15.4); il commit | §10.15.2 | 4-quindecies |
| 4-duodevicies | team BE/FE | ✅ 2026-12-07 L'utility delle date in blocco salta anche `COLONNA_FERMA` e conta le saltate per motivo (§10.15.1, punto 2); da committare | §10.15.1, §10.16 | 4-septdecies |
| 4-quaterdecies | team BE/FE | ✅ 2026-12-07 La richiesta del giro 3-bis: nessun lettore da adeguare, nessuna chiamata con `p_record_id` NULL | §10.14.1, §10.16 | 4-terdecies |
| 4-septdecies-bis | Tid | ✅ 2026-12-07 Il commit di Q-IM-3B-1 (a) (`63d8d0ac7`, #380) e del passo BE/FE del §10.16 (`e0a82aebb`, #381) | §10.16 | 4-septdecies, 4-duodevicies |
| 4-undevicesimo-bis | sessione DB | ✅ 2026-12-07 Analisi del giro di Q-IM-DC-1 (b): la forma, Q-IM-DC-2, le guide, il piano | §10.17 | 4-septdecies-bis |
| 4-undevicesimo-ter | Tid | ✅ 2026-12-07 Q-IM-DC-2 (a); il via e il range `20261207-08` … `-12` | §10.17.1, §10.17.3 | 4-undevicesimo-bis |
| 4-undevicesimo | sessione DB | ✅ 2026-12-07 Q-IM-DC-1 (b) scritta e provata sullo scratch (`-08` … `-10`): l'origine del lucchetto, il montaggio da solo, `COLONNA_FERMA` col codice del trigger e `RIGA_FERMA`; pgTAP; guide e pagine | §10.17.3, §10.17.4 | 4-undevicesimo-ter |
| 4-undevicesimo-quater | sessione DB | ✅ 2026-12-07 `/verifica-db` sul giro; il ritiro di `script.fn_doc_colonna_modificabile` (`-09`, `-11`) | §10.17.4, §10.17.7 | 4-undevicesimo |
| 4-undevicesimo-quinquies | Tid | ✅ 2026-12-07 Apply di `-08` … `-11`, pgTAP verdi sul runner, doc rigenerata, commit del lato DB (la chiave FE non c'era ancora) | §10.17.6 | 4-undevicesimo-quater |
| 4-vicies | team BE/FE | La chiave `riga_ferma` (e quella del gruppo saltato del dialog); l'utility salta `RIGA_SPEDITA` e `RIGA_FERMA`, il lock vivo è il 409 del gesto; il codice nuovo di `COLONNA_FERMA`; i censimenti; test, dialog, pagine | §10.16.1, §10.17.5 | 4-undevicesimo-quinquies |
| 7 | sessione DB | Archiviazione in `work-done/` | — | 5, 6, 4-vicies |

**Decisioni aperte di Tid:** nessuna. Q-IM-DC-2 decisa (a) il 2026-12-07, col via e il range `20261207-08` … `-12` (§10.17.1). Q-IM-DC-1 decisa (b) il 2026-12-07 (§10.16). Q-IM-3B-1 decisa (a) il 2026-12-06 (§10.14.3). Il via e il range del giro 3-bis dati il 2026-12-06 (`20261206-49` … `-62`). D-IM-11-a (a), D-IM-11-b STABLE, D-IM-11-c (a) decise il 2026-12-06 (§10.12.4). D-IM-10 confermata il 2026-12-06 (§10.5). D-IM-9 decisa (a) il 2026-12-06 (§9.9); l'orfano `script.trgfn_righe_guard_esclusione_immutabile` è chiuso il 2026-12-06
(in uso, ora citato da `gestione-contratti`: §6.6).
**Da committare:** lato DB nulla di questo brief. Il giro di Q-IM-DC-1 (b) (`20261207-08` … `-11`, il pgTAP nuovo del lock vivo e i sei toccati, le pagine manual, la doc rigenerata, `automazione-db`, `modello-documento-di-vendita`, questo brief e `PROJECT_CONTEXT`) è committato da Tid il 2026-12-07, dopo l'apply e i pgTAP verdi; il passo BE/FE (§10.17.5) viene dopo, sul suo branch. L'analisi del §10.17 è committata il 2026-12-07 (`9e038fbfe`). Q-IM-3B-1 (a) è committata il 2026-12-07 (`63d8d0ac7`, #380), il passo BE/FE del §10.16 lo stesso giorno (`e0a82aebb`, #381). Il giro 3-bis è committato il 2026-12-06 (`0ef8fd7ed`). Il passo BE/FE del giro 3 (§10.13) è committato il
2026-12-06 (`63b4fbd48`, #374). Il giro 3 è committato il 2026-12-06 (§10.10, §10.11), con la doc rigenerata. Il giro 2 DB è
committato il 2026-12-06, insieme a `gestione-contratti`; il passo 6-bis del team BE lo stesso giorno (`15a25ccd8`, #369).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-04. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-04, ricerca su `a05`, `immutabil`, `lock_columns` in `work-in-progress/`):
> `analisi-simmetria-acquisti-vendite` nomina `trg_ordini_a10_lock_columns_upd` per ciò che blocca, non per la fase;
> `analisi-db-magazzino-carico-e-scarico`, `migliorie-generali-da-test-valutazione`, `brief-db-accessi-area-clienti`,
> `gestione-pratiche-come-procedere` nominano LOCK_COLUMNS per altri temi. Nessuno tratta l'ordine fra
> l'immutabilità e gli altri rifiuti.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti dbops.fn_run_automations_lock_columns
> script.trgfn_lock_columns dbops.fn_lock_columns_divergenze maintenance.proc_automations_lock_columns_job`,
> 2026-12-04): `automazione-db` (§4.1 LOCK_COLUMNS), `generazione-cliente`, `gestione-degli-indirizzi`; nessuna nota
> di dominio. Esiti **da dare all'analisi**, sul censimento intero (lo script va rilanciato sui `protect_*` e sui
> guard scritti a mano che l'analisi trova). La norma che il brief applica è
> [linee-guida-trigger](../../linee-guida-trigger.md), §«La fase: l'ordine di esecuzione».
> Orfano: `maintenance.proc_automations_lock_columns_job`, il giro notturno del runner: dettaglio interno, la guida
> nomina il job.

## 1. Il problema, sul modello

Le linee guida dei trigger dicono: fra due guard che possono rifiutare la stessa riga parla quello col nome minore,
e **prima l'immutabilità**, poi la validità del valore nuovo; la precedenza si governa con la fase, `a05` prima di
`a10`. Se una cosa non si può cambiare, dire che il valore nuovo era sbagliato manda l'operatore a correggere la cosa
sbagliata.

I guard d'immutabilità invece stanno quasi tutti in `a10`, accanto ai guard di valore, e l'ordine fra loro lo decide
l'alfabeto della descrizione. Il lucchetto generato da LOCK_COLUMNS (`script.trgfn_lock_columns`) nasce in `a10`
dal template della regola. Due conseguenze:

* un `UPDATE` che cambia una colonna bloccata **e** sbaglia un altro valore può ricevere la frase del valore invece
  di quella del lucchetto;
* dal 2026-12-03 la chiave verso un padre che non esiste la dice la fase `a09` (automazione PADRI_ESISTENTI): un
  `UPDATE` che cambia una **FK immutabile** verso un id inesistente riceve `E_PADRE_INESISTENTE`, non il rifiuto
  d'immutabilità. La `a09` non ha creato il difetto di fase: lo ha reso visibile.

## 2. Che cosa è già stato fatto

* `20261203-06` (brief d'origine, §5.9): i due guard di `documenti` che proteggono una FK, rimontati in `a05`
  (`trg_documenti_generati_a05_protect_snapshot_upd`, `trg_documenti_generati_file_a05_protect_file_upd`). I loro
  pgTAP (`test-documenti-generati` 8, `test-documenti-generati-file` 9) asseriscono la frase dell'immutabilità.
* `config/test-user-emittenti-fiscali-immutable`: la fixture costruisce un secondo emittente vero, perché con `-1`
  la `a09` parlava prima del lucchetto `a10_lock_emittente_upd`. Quando il lucchetto passerà in `a05`, parlerà
  prima lui anche su una chiave che non esiste.

## 3. I fatti di partenza (datati)

* Catalogo di dbdev, 2026-12-03: il censimento **per nome** trova 160 trigger d'immutabilità in `a10`
  (`lock_columns`, `protect_*`, `…immutabil…`, compresi i nomi storici). Il nome è il punto di partenza, non il
  criterio: l'analisi li riconosce dalla funzione e dal ramo che rifiuta.
* Il gemello `trg_template_asset_a10_protect_file_upd` protegge solo colonne del file, nessuna FK.
* ⚠️ Vicino, stessa materia: su quattro tabelle i trigger scritti a mano portano un **prefisso accorciato**
  (`trg_oce_comp_…` su `vendite.offerte_commerciali_eccezioni_componenti`, `trg_emittenti_fiscali_ba_…`,
  `trg_resi_accrediti_…`, `trg_resi_riconsegne_…`), e lì i loro `a10` vengono prima della `a09` (linee guida
  trigger, «Il prefisso rompe la fase»). È debito dichiarato del brief d'origine, presidiato da un elenco chiuso
  che può solo calare (`dbops/test-padri-esistenti-v1`, test 9; guida `automazione-db` §4.10): si chiude
  rinominandoli quando un cantiere riapre quelle tabelle. Un giro che rinomina i guard d'immutabilità di quelle
  tabelle è quel cantiere.

## 4. Le domande per l'analisi (dopo il via)

> ⚠️ Corrette dal §5 (2026-12-04). La domanda 1 è chiusa da D-IM-1 (§5.2): tutti i guard «non si tocca / non da
> qui», per ogni evento. La 2 si completa col CSV del template e con `dbops.domini_task` (§5.1). La 3 sceglie fra
> `ALTER TRIGGER … RENAME` e `DROP`/`CREATE` (§5.1). La 5 legge anche il nome, non solo la frase (§5.4).

1. Il perimetro: tutti i guard d'immutabilità, o solo quelli che possono incontrare un altro rifiuto sulla stessa
   riga (sul modello, quasi tutti: ogni tabella con un guard di valore o una FK nel perimetro della `a09`).
2. Il template di LOCK_COLUMNS: il nome del trigger generato passa in `a05`. È una famiglia generata: si cambia
   il template del registro e la convergenza rimonta i trigger (`RIGENERA`), non un DDL a mano (linee-guida-sql
   §11.5, `guardrail_ddl_su_trigger_automazione.py`). I lettori del nome (`dbops.vw_non_editable_fields`,
   `fn_lock_columns_divergenze`, i presidi dei nomi e delle fasi) si censiscono.
3. I guard scritti a mano (`protect_*`, nomi storici): rinominati in `a05`, coi COMMENT riscritti (DROP e CREATE
   li perdono).
4. I pgTAP che asseriscono la frase del valore dove l'immutabilità parlerebbe prima, e i presidi del numero e
   del nome dei trigger.
5. La ricaduta BE/FE: chi legge la frase o il codice del guard di valore su un `UPDATE` di una colonna bloccata.

## 5. L'analisi critica del brief (sessione DB, 2026-12-04)

Fatti letti sul catalogo di dbdev il 2026-12-04. I numeri sono datati e non decidono niente.

### 5.1 Che cosa il §1 e il §4 non vedevano

* **`a05` non è vuota.** Ci stanno già 78 trigger, di tre famiglie, tutte «non si tocca / non da qui»:
  immutabilità **assoluta** (`protect_snapshot`, `guard_numero_fiscale`, `guard_esclusione_immutabile`),
  immutabilità **di stato** (`lock_fuori_bozza`, `doc_bozza`), regole di **percorso** (`stato_solo_dal_verbo`,
  `guard_legame`, `guard_standard`, `solo_migrazione`). Spostare l'immutabilità in `a05` sposta la decisione fra
  i rifiuti dentro `a05`, dove torna a deciderla l'alfabeto.
* **Il controesempio: `trg_emittenti_fiscali_a05_guard_codice_forma_ins_upd` fa due mestieri.** Normalizza la sigla
  (`acme` → `ACME`) e ne giudica la forma (`E_EMITTENTE_CODICE_FORMA_NON_VALIDA`). Il COMMENT spiega perché sta in
  `a05`: «la forma canonica va scritta prima che gli altri guard leggano il valore». Sulla sigla `ACME`:

  | `UPDATE codice = …` | lucchetto in `a10` (oggi) | lucchetto in `a05` | lucchetto in `a03` |
  | --- | --- | --- | --- |
  | `'acme'` (nessun cambio) | passa | passa («g» < «l») | **rifiutato**: vede `acme ≠ ACME` |
  | `'AC-ME'` (cambio, scritto male) | «forma non valida» ❌ | «forma non valida» ❌ | «codice non modificabile» ✅ |

  Nessuna fase sistema tutte e due le righe finché lo stesso trigger normalizza e giudica. Le linee guida dei
  trigger dicono anche, alla riga della tabella delle fasi, che in `a05` sta la «forma di un codice»: la norma si
  contraddice («prima l'immutabilità, poi la validità del valore»), e va corretta nel giro.
* **Il template di LOCK_COLUMNS è un dato di seed**: regola id 8 in `80_data/sql/dbops/automation_rules_tbl.csv`,
  `trg_{table}_a10_lock_columns_upd`. Si cambia dal CSV, non con un `UPDATE` (linee-guida-sql §11.2).
  `dbops.fn_lock_columns_divergenze` confronta anche il nome, quindi la convergenza fa `RIGENERA` (verificato).
* **Un lucchetto la convergenza non lo raggiunge**: `trg_domini_task_a10_lock_columns_upd`, su `dbops.domini_task`,
  è fuori dall'ambito delle automazioni (è l'eccezione di `automazione-db` §4.1). Lo rimonta un changeSet, per
  funzione.
* **Il «160» del §3 mescola cose diverse**: 133 lucchetti LOCK_COLUMNS, una ventina di funzioni scritte a mano,
  guard del solo `DELETE`. Il filtro per nome tocca anche la famiglia ATTIVO (`…block_deact…`, 384 trigger), che
  non è immutabilità. `trgfn_prevent_modification_generic` è montata 3 volte in `a05` e 5 in `a10`.
* **Il prefisso accorciato**: il test 9 di `dbops/test-padri-esistenti-v1` esclude le quattro tabelle **intere**
  (`regclass`). Una tabella esce dall'elenco solo se tutti i suoi `BEFORE` di inserimento o modifica scritti a mano
  hanno il nome intero: la frase del §3 «un giro che rinomina i guard d'immutabilità di quelle tabelle è quel
  cantiere» vale solo se li rinomina tutti.
* **La rinomina**: `ALTER TRIGGER … RENAME`, in un blocco che trova il montaggio per `tgfoid`, tiene il COMMENT;
  `DROP` e `CREATE` lo perdono. L'analisi sceglie, e cerca i COMMENT che citano «a10».

### 5.2 La regola e le eccezioni (D-IM-1, D-IM-2: decise da Tid il 2026-12-04, come proposto)

**D-IM-1, la regola uniforme**, per ogni tabella e ogni evento (`UPDATE` e `DELETE`), sul tipo di guard e non sul
numero di scontri:

```text
a01  forma del valore       (normalizza, non solleva)
a05  «non si tocca / non da qui»: immutabilità assoluta, di stato, di percorso; LOCK_COLUMNS compreso
a09  chiave inesistente     (generato, PADRI_ESISTENTI)
a10  validità del valore nuovo
```

Nessuna fase nuova: `a03` non serve. Fra due immutabilità in `a05` l'ordine fa decidere D-IM-3: tutte e due le
frasi sono vere, e nessuna manda a correggere un valore.

**Le eccezioni, ciascuna trattata a sé:**

| # | Caso | Trattamento |
| --- | --- | --- |
| E1 | `emittenti_fiscali.guard_codice_forma` normalizza e giudica | ⚠️ superata da **E1-bis** (§7.1, 2026-12-04): l'`a01` è la regola generata CODICE_MAIUSCOLO, qui resta il solo giudizio in `a10`. Testo originale: diviso: la normalizzazione in `a01`, il giudizio in `a10`. ⚠️ L'`a01` non assegna una sigla che in maiuscolo supera la colonna (`ß` → `SS`, `22001` senza frase): la lascia com'è e la giudica il guard `a10` |
| E2 | Testate dei documenti: «immutabile sempre» in due sedi | D-IM-2 |
| E3 | Righe ESCLUSIONE (`contratti_righe`, `offerte_commerciali_eccezioni`): il COMMENT vuole il guard «dopo il rifiuto fuori bozza» | dipende da D-IM-3 |
| E4 | `dbops.domini_task`, lucchetto montato da migrazione | changeSet che lo rimonta per funzione, coi nomi storici |
| E5 | Le quattro tabelle col prefisso accorciato | si rinominano tutti i loro trigger scritti a mano, non solo l'immutabilità. ⚠️ Allargata da **E5-bis** (§7.2, 2026-12-04) |
| E6 | `prevent_modification_generic` in due fasi | tutti i montaggi in `a05` |

> ⚠️ **Superate (2026-12-04).** La direzione di D-IM-2 contraddice `automazione-db` §4.1, e i segnaposto dei messaggi
> non la reggono: vale D-IM-2-bis (§6.4), la sede unica in LOCK_COLUMNS. «`a03` non serve» lo corregge D-IM-1-bis
> (§6.3). Il resto di D-IM-1 (la regola per ogni evento, le eccezioni E1 … E6) resta valido.

**D-IM-2, una sede sola per «immutabile sempre» sulle testate dei documenti (b).** Oggi la stessa regola sta in due
posti: su `preventivi.utility_id` la dice `vendite.trgfn_doc_testata_lock_fuori_bozza` (stato `'-'`, «ferma sempre»),
su `ordini.billing_account_id` e sul `numero` la dice LOCK_COLUMNS. Le colonne «sempre» delle testate passano nel
montaggio della funzione dei documenti con `'-'`, e le loro righe di `dbops.automation_lock_columns` si spengono su
quelle tabelle (`enabled = false`). `codice_interno` resta implicito nel framework. La frase porta l'etichetta del
documento.

### 5.3 D-IM-3, aperta: fra due immutabilità parla prima quella che vale sempre?

Un ordine confermato, un `UPDATE` che cambia cliente (mai modificabile) e data (modificabile solo in bozza):

| Parla prima | L'operatore legge | Che cosa fa | Esito |
| --- | --- | --- | --- |
| la data | «documento fuori bozza» | riporta l'ordine in bozza e riprova | «cliente immutabile»: ha riaperto un ordine confermato per niente |
| il cliente | «cliente immutabile» | toglie il cambio del cliente; poi «fuori bozza» gli dice della data | nessun giro a vuoto |

Con D-IM-2 le due colonne stanno nella stessa funzione, e `script.fn_doc_lock_colonna_bloccata` segnala la **prima
colonna della lista** del montaggio che cambia: D-IM-3 vuol dire mettere in testa alla lista le colonne `'-'`. Sulle
righe ESCLUSIONE (E3) vuol dire invertire l'ordine deciso nei loro COMMENT: rinomina, pgTAP sulla frase, COMMENT
riscritti.
**Proposta: sì.** È l'unico ordine che non manda l'operatore su una strada che non porta a niente.
✅ **Deciso (Tid, 2026-12-04): sì, come proposto.**

### 5.4 La richiesta che andrà al team BE/FE (al passo 6)

> ⚠️ L'ultimo capoverso descrive D-IM-2, superata da D-IM-2-bis: i codici restano. Che cosa cambia davvero per il
> BE/FE (payload, segnaposto, capability): §7.6.

Il letterale `a10_lock_columns` compare, oltre che in 13 pgTAP, in due file del backend (ricerca per testo, file
non letti): `apps/amm_software/db/amm_software_repository.py` e `apps/core/services/error_policies_generated.py`
(generato: va cercato chi lo genera). La richiesta è «censisci chi legge il **nome** o la **fase** del lucchetto, e
chi legge la **frase** di un guard di valore su un `UPDATE` di una colonna bloccata», accanto ai due file già noti.
Con D-IM-2 cambiano anche i codici su alcune colonne delle testate (per esempio `E_ORD_CLIENTE_IMMUTABILE` →
il codice del montaggio dei documenti): l'analisi ne darà l'elenco chiuso.

### 5.5 Le guide (esiti provvisori, si chiudono all'analisi)

* `linee-guida-trigger`, tabella delle fasi («forma di un codice» in `a05`), §«I trigger generati»
  (`…_a10_lock_columns_upd`), checklist: **indietro**, si aggiornano nel giro.
* `automazione-db` §4.1 (il nome del lucchetto) e §4.10 (il prefisso accorciato): **indietro**.
* `generazione-cliente`, `gestione-degli-indirizzi`: da leggere all'analisi.

## 6. L'analisi (sessione DB, 2026-12-04)

Sul catalogo di dbdev, il 2026-12-04. I numeri sono fatti datati: il criterio è la funzione e il ramo che rifiuta,
non il nome né il conto.

### 6.1 Il censimento, per funzione

Fuori da `a05` stanno, oltre ai 134 lucchetti LOCK_COLUMNS (133 generati + `dbops.domini_task`), 59 funzioni
trigger che sollevano un codice «non si tocca», o che il nome candida. Lette una per una, si dividono così.

**Fuori dal cantiere**, perché non dicono «non si tocca»:
* le **transizioni di stato** (`…_guard_transizione` di ordini, DDT, resi, preventivi, contratti, commesse, pratiche,
  flussi, contabili, listini, fondi, offerte): giudicano il **valore nuovo** dello stato. Restano in `a10`, dopo
  `stato_solo_dal_verbo`;
* la famiglia ATTIVO (`prevent_deactivate_if_children`) e `anagrafiche.trgfn_resellers_guard_attivo`: «non si
  spegne perché ha figli», non immutabilità;
* `vendite.trgfn_contratti_guard_rinnovo_emittente_ritirato` (validità del rinnovo),
  `vendite.trgfn_contratti_freeze_listino_versione` (scrive `listino_versione_id`: è una derivazione),
  `internal.trgfn_block_project_metadata` (schema non applicativo).

**Dentro, intere**: circa 40 funzioni, elencate in §6.3 per famiglia.

**Miste: un ramo d'immutabilità e uno di valore nella stessa funzione** (8 funzioni, 10 montaggi):

| Funzione | Ramo «non si tocca» | Ramo di valore |
| --- | --- | --- |
| `anagrafiche.trgfn_clienti_guard_stato_date` | `E_CLIENTE_DATA_CHIUSURA_IMMUTABILE` | transizione, data senza stato |
| `anagrafiche.trgfn_conti_legami_guard_predefinito` (`a12`) | `E_CONTO_PREDEFINITO_BLOCCATO` | `E_CONTO_PREDEFINITO_SOVRAPPOSTO` |
| `catalogo.trgfn_articoli_componenti_block_modifica_struttura` | `E_BOM_MODIFICA_VIETATA`, `E_BOM_LEGAME_CHIUSO` | chiusura retroattiva, chiusura con prezzi |
| `documenti.trgfn_template_documenti_versioni_guard_derivata_da` | `E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE` | `E_DOCUMENTI_TEMPLATE_DERIVAZIONE_INVALIDA` (su una FK) |
| `magazzino.trgfn_documento_interno_guard_transizione` (×3) | `…_POSTED_SOLO_DA_OPERAZIONE`, `…_NON_ELIMINABILE` | `…_TRANSIZIONE_NON_AMMESSA` |
| `pagamenti.trgfn_sistemazioni_guard_transizione` (`a15`) | `E_SISTEMAZIONE_IMMUTABILE` | transizione, annullo |
| `pratiche.trgfn_workflow_definizioni_guard` | `E_DEFINIZIONE_PUBBLICATA_IMMUTABILE` | transizione |
| `vendite.trgfn_promo_articoli_guard_data_driven` | `E_PROMO_SCADUTA_IMMUTABILE`, `…_INIZIATA_CAMPI_RISTRETTI` | `E_PROMO_RETROATTIVA` |

Una mista spostata intera in `a05` fa parlare il suo ramo di valore prima della `a09` e dei guard `a10`: è il
difetto di oggi, rovesciato (`guard_derivata_da` direbbe «derivazione non valida» su una versione che non esiste).
Lasciata in `a10`, il suo ramo d'immutabilità parla dopo. → **D-IM-4**.

### 6.2 Chi legge una colonna gira dopo chi la risolve

Per ogni guard da spostare si sono cercati i `BEFORE` della stessa tabella e dello stesso evento che stanno fra la
posizione nuova e quella di oggi e assegnano `NEW.<colonna>`: 26 coppie. In 22 lo scrittore assegna una colonna che
il guard non legge (audit, `factor_to_base`, i default delle righe di contratto, le date dell'offerta…). Le quattro
sovrapposizioni vere, più quella già nota:

| Tabella | Guard | Scrittore scavalcato | Esito |
| --- | --- | --- | --- |
| nove tabelle con `codice`/`numero` generato | `…_lock_columns_upd` | `…_a10_gen_codice_ins_upd` (riempie il codice **vuoto**) | **neutro**: `codice`/`numero` sono `NOT NULL`. Chi svuota il codice oggi riceve il rifiuto dopo che un codice nuovo è stato generato; domani prima. Stessa frase |
| `anagrafiche.risorse_umane` | `…_lock_columns_upd` (`soggetto_ruolo_id`) | `…_a10_guard_ruolo_ins_upd` | **neutro**: `script.fn_guard_soggetto_ruolo` restituisce l'id che riceve |
| `vendite.resi` | `…_a10_v_protect_num_upd` | `…_a10_gen_numero_ins_upd` (numera all'emissione) | **neutro**: il guard tace finché `OLD.numero` è `NULL`; sul numero svuotato rifiuta prima di rinumerare |
| `pratiche.template_flussi` | `…_a10_guard_immutabile_iud` | `…_a10_default_definizione_ins` (sceglie `definizione_id` se manca) | ⛔ **si rompe**: all'`INSERT` il guard vedrebbe `definizione_id` `NULL` e lascerebbe entrare un flusso in una definizione congelata. → **E7** |
| `anagrafiche.emittenti_fiscali` | `…_lock_columns_upd` (`codice`) | `…_a05_guard_codice_forma_ins_upd` | E1 (§5.2) |

**E7**: `trg_template_flussi_a10_default_definizione_ins` è un default che propone un valore mancante, solo
all'`INSERT`: la sua sede è `a01` (linee-guida-trigger, §«`a01` è per la forma del valore»). Lì precede il guard.

Un caso che il giro **corregge**: `trg_stradario_generale_protect_update_upd` e `trg_toponomastica_protect_update_upd`
non hanno fase nel nome, quindi parlano dopo **tutti** gli `_a…_`, `a09` compresa. `stradario_generale` protegge la FK
`toponomastica_id`: oggi un cambio verso un id inesistente riceve `E_PADRE_INESISTENTE`, non il rifiuto
d'immutabilità. Rinominati in `a03`, parlano prima.

### 6.3 D-IM-3 fra trigger diversi chiede un numero sotto `a05`

D-IM-3 (prima la più assoluta) dentro una funzione sola si fa ordinando la lista. Fra due **trigger** lo decide il
nome, e in `a05` l'alfabeto dice il contrario: su `ordini_righe`, `contratti_righe`, `ddt_righe`, `preventivi_righe`
e `offerte_commerciali_eccezioni`, accanto al lucchetto di stato (`a05_doc_righe_lock_fuori_bozza`, `a05_doc_bozza`)
c'è un LOCK_COLUMNS: rinominato `a05_lock_columns`, verrebbe **dopo** («d» < «l»), e su una riga di un ordine
confermato la colonna che non cambia mai riceverebbe «documento fuori bozza». Lo stesso vale per le esclusioni
(E3), e per `fatture` (`a05_stato_solo_dal_verbo` contro il numero fiscale).

La proposta, **D-IM-1-bis**: dentro la zona dei rifiuti che parlano per primi, due numeri.

```text
a01  forma del valore e default proposti all'INSERT      (non solleva)
a03  non si tocca MAI: nessuno stato lo riapre             (LOCK_COLUMNS compreso)
a05  non si tocca IN QUESTO STATO, o non da questa strada  (fuori bozza, solo dal verbo, solo dal proprietario)
a09  chiave inesistente                                    (generato)
a10  validità del valore nuovo
```

Non è una fase nuova: è un numero libero nella zona `a0x` (linee-guida-trigger: «si sceglie la zona e un numero
libero dentro»). Il §5.2 diceva «`a03` non serve»: valeva contro il caso della sigla, che `a03` peggiorava
perché il lucchetto avrebbe letto la sigla non normalizzata. Con E1 ed E7 la normalizzazione e i default stanno in
`a01`, e `a03` non scavalca più nessuno: il controllo di §6.2, rifatto con `a03`, non trova altre coppie.

Il criterio per la famiglia: **c'è un verbo che riporta la riga in uno stato dove la colonna si cambia?** No → `a03`
(lucchetti di colonna, `protect_*`, numero assegnato, `guard_numero_fiscale`, `guard_data_numerata`, chiave e pin
immutabili, esclusioni, snapshot e file della stampa, struttura «se usato», titolo IVA utilizzato, definizioni
congelate, installazione ed etichette di prova, collegamento del BA che non si sposta). Sì, o è una regola di
strada → `a05` (fuori bozza, righe congelate dalla testata, solo dal verbo, solo dal proprietario, solo con la porta
di manutenzione, legami d'evasione). I casi di confine (una versione **pubblicata**, una fattura satellite congelata)
si decidono con la macchina a stati del loro dominio, uno per uno, nel giro.

### 6.4 ⚠️ D-IM-2 contraddice `automazione-db` §4.1

La proposta (b) del §5.2 sposta le colonne «sempre» delle testate **fuori** da LOCK_COLUMNS, dentro la funzione dei
documenti. La guida dice due cose che quella strada rompe:

1. «**Una colonna che è identità ha un codice suo.** Una FK di appartenenza che non può cambiare … si dichiara qui
   [nel registro LOCK_COLUMNS], non in un ramo del guard». `ordini.billing_account_id` e `soggetto_ruolo_id` sono
   esattamente questo.
2. «Il form legge il lock **vivo**: `dbops.vw_non_editable_fields` elenca le colonne che un trigger di lock blocca».
   La vista legge solo `script.trgfn_lock_columns`. Tolte dal registro, numero e cliente sparirebbero dalla vista,
   e il form li mostrerebbe modificabili. La capability dei documenti (`script.fn_doc_colonna_modificabile`) legge
   solo i montaggi dei documenti: oggi **non** vede le colonne di LOCK_COLUMNS.

E c'è un ostacolo di forma: i messaggi dei due lati hanno un segnaposto diverso. `E_CODICE_NON_MODIFICABILE` ed
`E_ORD_CLIENTE_IMMUTABILE` aspettano il **nome della colonna** («la colonna %s…»), la funzione dei documenti passa lo
**stato** («Il documento è in stato %s…»). Lo stesso codice non si sposta da un lato all'altro senza rompere la frase.

La proposta, **D-IM-2-bis**: una sede sola, ma **LOCK_COLUMNS**, al contrario del §5.2. Le colonne `'-'` dei montaggi
dei documenti (`utility_id` ed `emittente_fiscale_id` di preventivi, contratti, offerte) passano nel registro; il
montaggio dei documenti tiene solo le colonne che uno stato riapre. Perché regge:
* rispetta la guida (identità nel registro, form dalla vista), senza un cambio di modello;
* per una colonna che non cambia **mai** lo stato del documento non aggiunge niente alla frase: «nemmeno in bozza»
  è già detto da «non si cambia»;
* con D-IM-1-bis il lucchetto sta in `a03` e la funzione dei documenti in `a05`: D-IM-3 lo fa il nome, non la lista.

Che cosa costa: le frasi di `E_DOC_UTILITY_IMMUTABILE` ed `E_DOC_EMITTENTE_IMMUTABILE` si riscrivono col segnaposto
della colonna (i codici restano; il messaggio passa dal CSV); `script.fn_doc_colonna_modificabile` legge anche
`dbops.vw_non_editable_fields`, così la capability del documento e il trigger rispondono allo stesso modo su ogni
colonna. È la correzione di un buco di oggi: sul `numero` di un ordine la capability dei documenti dice
«modificabile», il trigger rifiuta.

Una differenza da dichiarare: LOCK_COLUMNS ha la porta di manutenzione (`zeroerp.allow_lock_columns_override`), la
funzione dei documenti no. Con D-IM-2-bis `utility_id` ed `emittente_fiscale_id` delle testate la **acquistano**.
Nessun changeSet né funzione apre quella porta sulle testate dei documenti (ricerca del 2026-12-04).

### 6.5 Il nome, i lettori, i test

* **Il rinomina**: `ALTER TRIGGER … RENAME TO`, in un blocco che trova ogni montaggio per `tgfoid` e tabella (nomi
  storici compresi: linee-guida-trigger, «un trigger si rimonta per funzione»). Tiene COMMENT, `WHEN`, colonne e
  argomenti. I COMMENT che citano la fase si riscrivono nello stesso changeSet. Per LOCK_COLUMNS basta il CSV:
  `dbops.fn_lock_columns_divergenze` confronta il nome, e la convergenza fa `RIGENERA` (toglie per funzione, rimonta
  col nome nuovo, `COMMENT` compreso se il runner lo scrive: da verificare nel giro).
* **`dbops.domini_task`** (E4): changeSet in `20_code`, stesso blocco per funzione.
* **I lettori DB del nome**: `dbops.vw_non_editable_fields` e `dbops.fn_lock_columns_divergenze` leggono per
  funzione, non per nome: non cambiano. Nessuna funzione cita il letterale `a10_lock_columns`.
* **I pgTAP**: 13 file citano `a10_lock_columns` per nome; 9 citano per nome un guard scritto a mano che si rinomina;
  `vendite/test-ordini-lock-cliente` e `vendite/offerte_commerciali/test-offerte-revisione-radice` asseriscono i
  codici delle testate. Si cercano per funzione e per frase, non per nome (linee-guida-trigger, «63 caratteri»).
  Il presidio della fase della `a09` (`test-padri-esistenti-v1` 9) ammette `a0[0-8]`: `a03` è già dentro.
* **Il backend** (ricerca per testo, file non letti): il letterale `a10_lock_columns` in
  `apps/amm_software/db/amm_software_repository.py` e `apps/core/services/error_policies_generated.py`;
  `vw_non_editable_fields` letta da `apps/core/services/non_editable_fields_helper.py`,
  `apps/core/db/lock_columns_repository.py` e quattro service. Entra nella richiesta del passo 6.

### 6.6 Le guide, con l'esito

| Guida | Esito |
| --- | --- |
| `linee-guida-trigger` (tabella delle fasi, «forma di un codice» in `a05`; §«I trigger generati»; checklist) | **indietro**: la tabella prende `a01`/`a03`/`a05` di §6.3, la forma esce da `a05` |
| `automazione-db` §4.1 | con D-IM-2 (b) **contraddetta** (§6.4); con D-IM-2-bis **indietro** sul solo nome del template |
| `automazione-db` §4.10 (prefisso accorciato) | **indietro** se E5 toglie tabelle dall'elenco |
| `modello-documento-di-vendita`, `gestione-contratti` | con D-IM-2-bis **indietro**: la colonna «ferma sempre» del montaggio passa al registro; la capability legge anche il lucchetto |
| `emittenti-fiscali` | **coerente** (dice la regola e i codici, non la fase); con E1 il «perché» della forma resta vero |
| `generazione-cliente`, `gestione-degli-indirizzi`, `gestione-delle-istanze-utility`, `tx_id_implementation_guide`, nota `_emittente-del-billing-account` | **coerenti**: nominano la funzione e il codice, non la fase |
| `presidi-e-registri-del-debito`, `analisi-tracciamento-processi-e-job`, `audit-e-tracciabilita`, `messaggi-audit`, `storicizzazione-tabelle` | **coerenti**: nominano il registro, non il template |

Orfano: `script.trgfn_righe_guard_esclusione_immutabile`, che nessuna guida cita. È un concetto del dominio (la riga
d'esclusione non si modifica): il suo posto è `gestione-contratti`, nel «Vedi anche». Decide Tid.

**Verifica del 2026-12-06: orfana di guida, non di uso. Non si ritira.** Chi la usa, sul repo e sulla doc generata
dal catalogo (l'accesso diretto a dbdev non c'era in questa sessione: la conferma sul vivo è
`SELECT tgrelid::regclass, tgname FROM pg_trigger WHERE tgfoid = 'script.trgfn_righe_guard_esclusione_immutabile()'::regprocedure`):

* due trigger vivi: `trg_contratti_righe_a05_guard_esclusione_immutabile_upd` (`20261004-48`) e
  `trg_offerte_commerciali_eccezioni_a05_guard_escl_immut_upd` (`20261004-49`), mai ritirati da un changeSet
  successivo (i `DROP TRIGGER` del `-48` precedono la ricreazione, quelli del `-49` sono il rollback);
* il codice `E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE` (`codici_errore.csv`, le policy BE, `api_contratti`);
* i pgTAP `vendite/test-contratto-esclusione-non-modificabile`, `vendite/test-righe-esclusione-solo-non-si-vende`,
  `script/test-colonne-fuori-confronto`, `script/test-colonne-tecniche-e-audit`;
* la doc manuale di `contratti_righe` e `offerte_commerciali_eccezioni`, e la sorella
  `trgfn_righe_guard_esclusione_senza_dati`.

I due trigger sono guard d'immutabilità scritti a mano già in `a05`, col nome intero della tabella: sono fuori dal
censimento del §6.1 (che conta ciò che sta fuori da `a05`) e il cantiere non li tocca.

✅ 2026-12-06: i due trigger confermati sul vivo da Tid. Il rimando, deciso da Tid lo stesso giorno, è scritto in
`gestione-contratti`: il «Vedi anche» delle funzioni, e la regola fra i guard del §2.2 col suo codice. L'orfano è
chiuso.

### 6.7 Le decisioni che l'analisi porta

* **D-IM-1-bis** (§6.3): `a03` per ciò che non si tocca mai, `a05` per lo stato e la strada, `a01` per forma e
  default. **Proposta: sì.** ✅ **Deciso (Tid, 2026-12-04): sì.**
* **D-IM-2-bis** (§6.4): la sede unica di «immutabile sempre» sulle testate è LOCK_COLUMNS, non la funzione dei
  documenti; la capability dei documenti legge anche il lucchetto. Sostituisce D-IM-2. **Proposta: sì.**
  ✅ **Deciso (Tid, 2026-12-04): sì.**
* **D-IM-4** (§6.1): le 8 funzioni miste si dividono: il ramo «non si tocca» in una funzione sua (`a03` o `a05`),
  il ramo di valore resta in `a10`. L'alternativa è lasciarle in `a10` come eccezione dichiarata, col pgTAP della
  frase. **Proposta: dividerle**: è la regola, senza eccezioni da ricordare. ✅ **Deciso (Tid, 2026-12-04):
  dividerle.**

### 6.8 Il giro, dalle decisioni (piano; parte col via e il range)

- [ ] **Norma prima del codice**: `linee-guida-trigger` (tabella delle fasi `a01`/`a03`/`a05`/`a10` con il criterio
      «un verbo la riapre?», «forma di un codice» fuori da `a05`, §«I trigger generati», checklist);
      `automazione-db` §4.1 (nome del template).
- [ ] **`a01`** (E1, E7): la normalizzazione della sigla di `emittenti_fiscali` in un `a01` che non solleva e non
      assegna una sigla più lunga della colonna; il giudizio della forma in `a10`. `trg_template_flussi_a10_default_definizione_ins`
      in `a01`.
- [ ] **LOCK_COLUMNS in `a03`**: il template della regola id 8 nel CSV `automation_rules_tbl.csv`
      (`trg_{table}_a03_lock_columns_upd`); `dbops.domini_task` rimontato da un changeSet, per funzione (E4).
- [ ] **D-IM-2-bis**: le colonne `'-'` dei montaggi delle testate (`utility_id`, `emittente_fiscale_id` di preventivi,
      contratti, offerte) nel CSV di `automation_lock_columns` coi loro codici; i montaggi dei documenti senza quelle
      colonne; le frasi di `E_DOC_UTILITY_IMMUTABILE` ed `E_DOC_EMITTENTE_IMMUTABILE` col segnaposto della colonna
      (CSV dei messaggi); `script.fn_doc_colonna_modificabile` legge anche `dbops.vw_non_editable_fields`.
- [ ] **D-IM-3 nelle liste**: nei montaggi dei documenti che restano, le colonne «ferma sempre» rimaste in testa
      (se ne resta una dopo D-IM-2-bis).
- [ ] **D-IM-4**: le 8 funzioni miste divise; il ramo «non si tocca» in una funzione sua, in `a03` o `a05` col
      criterio di §6.3.
- [ ] **I guard scritti a mano**: `ALTER TRIGGER … RENAME` per funzione e tabella, nomi storici compresi, in `a03` o
      `a05`; i guard «sempre» già in `a05` (esclusioni, snapshot, file, numero fiscale, installazione, etichette di
      prova, id fiscale, PDP con cliente, collegamento del BA) passano in `a03`; `prevent_modification_generic` tutta
      in una fase (E6); i casi di confine (versione pubblicata, fattura satellite congelata) decisi sulla loro
      macchina a stati, scritti qui.
- [ ] **E5**: le quattro tabelle col prefisso accorciato, tutti i trigger scritti a mano col nome intero;
      `test-padri-esistenti-v1` 9 senza di loro.
- [ ] **COMMENT**: quelli che citano la fase, riscritti nello stesso changeSet.
- [ ] **pgTAP**: i 13 che citano `a10_lock_columns`, i 9 che citano un guard rinominato, i 2 dei codici delle
      testate, cercati per funzione e frase; un presidio di forma per la regola (nessun guard «non si tocca» in
      `a10`, nessun guard di valore sotto `a09`), con l'elenco chiuso delle eccezioni.
- [ ] **Prova sullo scratch** (`scripts/prova_changeset.py`), guide con l'esito del giro, `/verifica-db`.
- [ ] **La richiesta al team BE/FE** (passo 6): §5.4 e §6.5, coi file già noti e la domanda aperta «censisci chi
      legge il nome o la fase del lucchetto, `vw_non_editable_fields` per le testate, e la frase che cambia».

> ⚠️ Il piano qui sopra va letto col §7 (decisioni di Tid del 2026-12-04): E1-bis cambia il punto **`a01`**, E5-bis il
> presidio dei **pgTAP** e il punto **E5**, D-IM-5 divide i punti in quattro giri (§7.7).

## 7. Seconda analisi critica, su §5 e §6 (sessione DB, 2026-12-04)

Fatti letti sul catalogo di dbdev il 2026-12-04, sui corpi delle funzioni e sui nomi dei trigger; niente eseguito. I
numeri sono datati e non decidono niente.

### 7.1 ⛔ La normalizzazione generata del codice gira dopo il lucchetto (cambia E1)

L'automazione **CODICE_MAIUSCOLO** (regola id 27, `trg_{table}_a15_codice_maiuscolo_ins_upd`,
`script.trgfn_codice_maiuscolo`) riscrive il codice con `script.fn_codice_normalizzato` (`upper(btrim(…))`) in
**`a15`**, cioè **dopo** il lucchetto. Su ogni tabella che ha tutte e due le cose (il `codice` in LOCK_COLUMNS e la
regola del maiuscolo: oggi `soggetti`, `fornitori`, `vettori`, `psp`, `resellers`, `billing_account`,
`istanze_utilities`, `emittenti_fiscali`, `articoli`, `magazzini`, `offerte_commerciali`) un `UPDATE … SET codice =
'acme'` su una riga `ACME`, o `'ACME '`, riceve «codice non modificabile»: il lucchetto confronta il valore **non
normalizzato**. Il commento della funzione dice il contrario («il lucchetto di colonna non deve scattare»), ma
protegge solo il caso `NEW = OLD`. È esattamente il caso che la norma assegna ad `a01` («così l'immutabilità non vede
un cambio dove non c'è»). Difetto di oggi, non introdotto dal giro: con `a03` resta identico.

Perché il §6.2 non l'ha visto: cercava gli scrittori **fra** la posizione nuova e quella di oggi (`a03` … `a10`); la
domanda giusta è «ogni scrittore di una colonna bloccata gira **prima** del lucchetto?».

Conseguenza su **E1**: `anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma` normalizza con la **stessa**
`script.fn_codice_normalizzato`, e su `emittenti_fiscali` c'è già il `a15_codice_maiuscolo` generato. Un `a01`
scritto a mano per la sigla sarebbe la **terza** copia della stessa normalizzazione sulla stessa tabella (regola del
2). La forma giusta è generale: la normalizzazione generata passa in `a01`, e su `emittenti_fiscali` resta solo il
giudizio della forma, in `a10`. Due vincoli da sciogliere:

* `a15` è stata scelta perché i generatori `a10_gen_codice` scrivono il codice: in `a01` la normalizzazione verrebbe
  prima di loro. O si verifica che ogni generatore scrive già un codice normalizzato (e lo presidia un pgTAP), o la
  regola monta due passaggi;
* il ramo `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO` solleva, e un `a01` non solleva: lo stesso trattamento che E1 dava alla
  sigla (`ß` → `SS`: si lascia com'è, giudica un guard `a10`).

→ **E1-bis** (corregge E1 di D-IM-1, decisa da Tid il 2026-12-04): CODICE_MAIUSCOLO in `a01` (template nel CSV, il
ramo che solleva spostato in un `a10`), E1 ridotto al solo giudizio. **Proposta: sì.** ✅ **Deciso (Tid, 2026-12-04):
sì.** Cambio di automazione: `automazione-db` (la regola del maiuscolo) va letta e riceve
l'esito.

### 7.2 ⛔ Il prefisso accorciato rompe anche `a03`, e nessun presidio lo vede (cambia E5 e il presidio)

E5 tratta le quattro tabelle dove il prefisso accorciato fa parlare un `a10` **prima** della `a09`. Il caso opposto
non è censito: dove il prefisso ordina **dopo** il nome della tabella, un guard rinominato in `a03` parla **dopo** la
`a09` e dopo il lucchetto generato (che porta il nome intero). Due casi d'immutabilità, oggi:

| Tabella | Guard | Ordine effettivo (`COLLATE "C"`) |
| --- | --- | --- |
| `anagrafiche.soggetti_titoli_iva_movimenti` | `trg_stiva_movimenti_a10_append_only_upd_dlt` | dopo `trg_soggetti_titoli_iva_movimenti_a09_…` («so» < «st») |
| `vendite.listini_righe_componenti` | `trg_listrighe_comp_a10_guard_immutabilita_v5_ins_upd_dlt` | dopo `trg_listini_righe_componenti_a09_…` («listi» < «listr») |

Rinominati `trg_stiva_movimenti_a03_…` e `trg_listrighe_comp_a03_…`, restano dopo. Il test 9 di
`dbops/test-padri-esistenti-v1` non lo vede: ammette `_a0[0-8]_` nel **nome** e controlla solo chi viene **prima**
della `a09`, non chi dovrebbe venirci e non ci viene. Lo stesso farebbe il presidio di §6.8 («nessun guard "non si
tocca" in `a10`»), che legge il token della fase.

Il prefisso accorciato sta, oggi, su una dozzina di tabelle oltre le quattro (`contrighe_comp`, `ddtrighe_comp`,
`ordrighe_comp`, `prevrighe_comp`, `listrighe_comp`, `offerte_eccezioni`, `stiva_movimenti`, `uom_conversioni`,
`tfap`, `tfhe`). → **E5-bis** (allarga E5 di D-IM-1, decisa da Tid il 2026-12-04): (a) il presidio della regola si scrive sull'**ordine effettivo**, non sul token: ogni
guard «non si tocca» ordina in `COLLATE "C"` prima della `a09` della sua tabella e prima di ogni guard di valore; (b)
E5 si allarga a ogni tabella col prefisso accorciato che ha un guard del cantiere. **Proposta: (a) e (b).**
✅ **Deciso (Tid, 2026-12-04): (a) e (b).**

### 7.3 E6 conta male, e due guard senza fase mancano al censimento

`script.trgfn_prevent_modification_generic` ha **10** montaggi, non 8: 3 in `a05`, 6 in `a10`, uno **senza fase**
(`trg_transaction_ids_upd_dlt_prevent_modification_generic`, che comincia con l'evento). Senza fase sta anche
`trg_event_log_append_only_ud` su `vendite.event_log`. Con D-IM-1 («per ogni tabella») entrano tutti e due: si
rinominano in `a03`. E6 e §6.1 si correggono nel giro.

### 7.4 D-IM-4 non è un taglio meccanico

Le funzioni miste usano i rami d'immutabilità anche come **precondizioni** di quelli di valore. Due esempi:

* `vendite.trgfn_promo_articoli_guard_data_driven`: su una promo scaduta, se le colonne protette non cambiano fa
  `RETURN NEW` e **salta** i controlli `E_PROMO_RETROATTIVA`. Divisa, la metà `a10` deve sapere da sola che la promo
  è scaduta: la condizione di stato finisce scritta in due funzioni;
* `magazzino.trgfn_documento_interno_guard_transizione`: `POSTED_SOLO_DA_OPERAZIONE` si controlla solo **dopo** che
  la transizione è ammessa. Divisa, l'ordine si rovescia, e una transizione non ammessa verso `POSTED` fuori dal verbo
  riceve la frase della strada, non quella della transizione. Può essere giusto, ma è una scelta, non un effetto.

Il giro scrive per ognuna delle 8, **prima del codice**: quali `RETURN` anticipati diventano condizioni duplicate, e
se la duplicazione è una regola del 2 da estrarre (una funzione di stato condivisa). Dove la divisione costa più di
quel che vale, l'alternativa scartata da D-IM-4 (eccezione dichiarata, pgTAP della frase) si ripropone a Tid con il
caso, non in blocco.

### 7.5 Manca la sezione «Garanzie ritirate»

D-IM-2-bis dà a `utility_id` ed `emittente_fiscale_id` di preventivi, contratti e offerte la porta di manutenzione
`zeroerp.allow_lock_columns_override`. Oggi la proprietà è «non cambia **nemmeno** dalla manutenzione»; domani «non
cambia, salvo la porta». Il §6.4 lo dichiara, ma la regola (AGENTS, «Una garanzia ritirata si censisce in tutti i
lettori») vuole la sezione col censimento dei lettori DB che contano su quella proprietà (i satelliti e le righe che
ricopiano l'emittente o la utility dalla testata), e la richiesta al BE nella forma «censisci chi conta su …».

### 7.6 La richiesta al BE/FE (§5.4) è indietro su D-IM-2-bis

> ⚠️ **Riscritta dal §10.6 (2026-12-06):** il lettore che il form usa è `script.fn_doc_testata_in_stato`, non
> `script.fn_doc_colonna_modificabile` (§10.2).

* L'ultimo capoverso del §5.4 («cambiano anche i codici … `E_ORD_CLIENTE_IMMUTABILE` → il codice del montaggio dei
  documenti») descrive D-IM-2, superata: con D-IM-2-bis i **codici restano**. Va marcato ⚠️.
* Ciò che cambia davvero per il BE/FE e la richiesta non nomina: (1) il **payload** dell'errore su `utility_id` ed
  `emittente_fiscale_id` delle testate (la funzione dei documenti passa lo stato, `script.trgfn_lock_columns` passa
  `campo`, `column`, `old_value`, `new_value`) e il **segnaposto** della frase; (2) la **capability**
  `script.fn_doc_colonna_modificabile`, che su `numero`, `codice` e cliente delle testate passa da «modificabile» a
  «bloccata»: chi la legge per abilitare un campo cambia comportamento.

### 7.7 Il giro è troppo grande per uno

§6.8 mette in un giro solo: la norma, il template di LOCK_COLUMNS (133 trigger rigenerati), circa 40 funzioni
rinominate, 8 divise, D-IM-2-bis (CSV, messaggi, capability), E1/E5/E7, una trentina di pgTAP, la richiesta al BE.
Un rosso a metà non si isola, e la `/verifica-db` non regge il diff. → **D-IM-5**, l'ordine in giri chiudibili uno
per uno:

1. norma, CODICE_MAIUSCOLO in `a01` (E1-bis), E7, LOCK_COLUMNS in `a03`, `dbops.domini_task`, presidio sull'ordine
   effettivo (E5-bis a) con l'elenco chiuso delle eccezioni ancora aperte;
2. i guard scritti a mano: rinomina, prefissi (E5-bis b), E6, COMMENT; l'elenco del presidio cala;
3. D-IM-2-bis, con la richiesta al BE/FE del §7.6;
4. D-IM-4, funzione per funzione, col §7.4 scritto prima.

**Proposta: sì.** ✅ **Deciso (Tid, 2026-12-04): sì.**

### 7.8 Minori

* La tabella delle fasi di D-IM-1-bis non porta `a00` (`trgfn_seed_primo_impianto`, già montata in `a00`): va
  nella norma.
* Dentro `a05` l'ordine fra un lucchetto di stato e una regola di strada (`doc_bozza`, `lock_fuori_bozza` contro
  `stato_solo_dal_verbo`) resta all'alfabeto. Va scritto che lo è per scelta (nessuna delle due frasi manda su una
  strada inutile), oppure deciso.
* Verificato e coerente: `stradario_generale` e `toponomastica` senza fase parlano dopo la `a09` (§6.2); il
  `normalize` senza fase di `stradario_generale`, che il rinomina in `a03` scavalca, scrive solo
  `indirizzo_normalizzato`, che il `protect_update` non legge; le colonne `'-'` delle testate sono `NOT NULL`, quindi
  LOCK_COLUMNS (che blocca anche `NULL` → valore) non cambia il comportamento.

## 8. Giro 1: la norma, la forma del codice, il lucchetto in `a03` (sessione DB, dal 2026-12-05)

Il via e il range (`20261205-01` …) da Tid, il 2026-12-05.

### 8.1 Il disegno, e due scostamenti dal §7

* **CODICE_MAIUSCOLO in due passaggi, con la stessa funzione.** `script.trgfn_codice_maiuscolo` riceve un argomento
  che dice il passaggio (`forma` o `giudizio`), senza valore di riserva. In `a01` (`forma`) normalizza il codice se
  ci sta nella colonna, e non solleva mai; in `a15` (`giudizio`) normalizza ciò che i generatori `a10_gen_codice`
  hanno scritto dopo l'`a01`, e solleva `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO` se il codice in maiuscolo non ci sta.
  La regola resta una (`script.fn_codice_normalizzato`), la funzione una, i montaggi due.
  ⚠️ **Scostamento da E1-bis**: il §7.1 diceva «il ramo che solleva spostato in un `a10`». Resta in `a15`, perché il
  secondo passaggio deve venire **dopo** i generatori `a10_gen_codice` (il prefisso di `config.sistema_codici` è un
  testo libero, il modello ammette un prefisso minuscolo) e in `a10` l'alfabeto lo metterebbe prima di loro. Rispetto
  all'immutabilità non cambia niente: il lucchetto è in `a03`. È un rifiuto di valore, e parla dopo i guard di valore.
* **Il template della regola 27 diventa un oggetto JSON** con le chiavi `forma` e `giudizio`, come ATTIVO
  (`block`, `require`). Il perimetro (`dbops.fn_codice_maiuscolo_perimetro`) confronta i trigger vivi col dovuto
  per **nome e argomento**: oggi riconosce solo «uno vivo», e un template cambiato non rinominerebbe niente.
  `dbops.fn_regola_automazione_valida` impara la forma del template nuovo.
* **E1-bis**: `anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma` solo giudica, e passa in `a10`.
* ⚠️ **Scostamento: E7 esce dal giro 1 e va al giro 2.** `pratiche.trgfn_template_flussi_default_definizione` chiama
  `pratiche.fn_risolvi_definizione`, che **solleva** (`E_DEFINIZIONE_NON_TROVATA`) e legge `tipo_prestazione_id`,
  una FK che la `a09` non ha ancora giudicato. In `a01` romperebbe due regole: un `a01` non solleva, e una chiave
  inesistente la dice la `a09`. Il problema di §6.2 nasce solo quando il guard `a10_guard_immutabile_iud` passa in
  `a03`, cioè nel giro 2: la forma la decide quel giro, col guard davanti.
* **LOCK_COLUMNS in `a03`**: il template della regola 8 nel CSV; `dbops.domini_task` rinominato da un changeSet, per
  funzione.
* **Il presidio sull'ordine effettivo (E5-bis a)**: un pgTAP nuovo. Ogni lucchetto di colonna vivo ordina, in
  `COLLATE "C"`, prima di ogni altro `BEFORE UPDATE` della sua tabella, tranne le fasi `a00` … `a02`; l'elenco chiuso
  delle eccezioni porta oggi la sola `anagrafiche.emittenti_fiscali_billing_account` (prefisso `_ba_`, giro 2).

### 8.2 Il piano

- [x] 2026-12-05 Norma: `linee-guida-trigger` (fasi, criterio, generati, checklist), `automazione-db` §4.1, §4.8, §5.4
- [x] 2026-12-05 `script.trgfn_codice_maiuscolo` coi due passaggi (`20261205-01`)
- [x] 2026-12-05 `dbops.fn_regola_automazione_valida`: il template di CODICE_MAIUSCOLO (`-02`; il CHECK rimesso in `90_end`, `-07`)
- [x] 2026-12-05 `dbops.fn_codice_maiuscolo_perimetro` e `dbops.fn_run_automations_codice_maiuscolo`: due montaggi, nome e argomento (`-03`, `-04`)
- [x] 2026-12-05 `anagrafiche.trgfn_emittenti_fiscali_guard_codice_forma`: solo giudizio, in `a10` (E1-bis, `-05`)
- [x] 2026-12-05 `dbops.domini_task`: il lucchetto in `a03` (`-06`)
- [x] 2026-12-05 CSV `automation_rules_tbl.csv`: regola 8 in `a03`, regola 27 col JSON; `automation_lock_columns.csv`: le note sull'ordine
- [x] 2026-12-05 pgTAP: il presidio nuovo; quelli che citano `a10_lock_columns`, `a15_codice_maiuscolo`, `a05_guard_codice_forma`
- [x] 2026-12-05 Prova sullo scratch, guide con l'esito
- [x] 2026-12-05 `/verifica-db`, in una sessione nuova (§8.10)
- [x] 2026-12-05 La richiesta al BE/FE (§8.8)

### 8.3 Che cosa è scritto

| File | Che cosa |
| --- | --- |
| `20_code/script/20261205-01` | `script.trgfn_codice_maiuscolo(passaggio)`: `forma` normalizza se ci sta e non solleva; `giudizio` normalizza e solleva `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO`; senza argomento vale `giudizio` (il montaggio di prima, fino alla convergenza); un argomento diverso solleva `E_TRIGGER_ARGOMENTI_INVALIDI` |
| `20_code/dbops/20261205-02` | `dbops.fn_regola_automazione_valida`: per CODICE_MAIUSCOLO un oggetto JSON con le sole chiavi `forma` e `giudizio`, due nomi diversi, `{table}` in tutti e due |
| `20_code/dbops/20261205-03` | `dbops.fn_codice_maiuscolo_perimetro`: RIGENERA quando i montaggi vivi non sono i due attesi, per nome e argomento |
| `20_code/dbops/20261205-04` | `dbops.fn_run_automations_codice_maiuscolo`: monta i due trigger, i nomi dal template JSON |
| `20_code/anagrafiche/20261205-05` | `trgfn_emittenti_fiscali_guard_codice_forma` giudica soltanto; il trigger rinominato per funzione in `…_a10_guard_codice_forma_ins_upd` |
| `20_code/dbops/20261205-06` | il lucchetto di `dbops.domini_task` rinominato per funzione in `…_a03_lock_columns_upd`; senza preCondition (§11.5, il guardrail la rifiuta) |
| `90_end/20261205-07` | `chk_automation_rules_tbl_regola_valida` rimesso dopo il CSV, così si rivaluta |
| `80_data/sql/dbops/automation_rules_tbl.csv` | regola 8: `trg_{table}_a03_lock_columns_upd`; regola 27: il JSON `forma`/`giudizio` |
| `80_data/sql/dbops/automation_lock_columns.csv` | 38 note: il nome del lucchetto, e le frasi sull'ordine che il giro cambia (listini, kit, fondi, risorse umane, esclusioni dell'offerta, magazzino) |
| `pgtap/dbops/test-immutabilita-parla-per-prima-v1` (nuovo) | il presidio E5-bis: lucchetti vivi più di zero; template in `a03`; ogni lucchetto col nome del template; nessun `BEFORE UPDATE` prima del lucchetto, tranne `a00` … `a02` e l'elenco chiuso; nessuna voce morta nell'elenco |
| `pgtap/dbops/test-codice-maiuscolo-v1` | due montaggi (7, 12, 19); 29 … 33: la forma prima del lucchetto, il lucchetto che parla prima della lunghezza, il montaggio senza argomento, l'argomento sbagliato |
| `pgtap/anagrafiche/test-emittenti-fiscali-codice-forma` | il guard in `a10`; 10: sigla cambiata e scritta male → parla il lucchetto; 11: la stessa sigla in minuscolo passa |
| altri 13 pgTAP | il nome `a03` del lucchetto (asserzioni e commenti); `test-esecutivi-ba-coppia-v1` 30 cambia l'ordine della stringa attesa |
| `scripts/guardrail_ddl_su_trigger_automazione.py` | il suffisso `_a01_codice_maiuscolo_ins_upd` fra i generati |
| `backend/…/amm_software_repository.py` | un commento: il nome del lucchetto (solo testo, regola delle correzioni di doc) |

### 8.4 La prova (scratch `zeroerp_ruoli`, 2026-12-05)

`scripts/prova_changeset.py` con `-01` … `-06`, la **simulazione** del mirror del CSV del registro (righe 8 e 27),
`-07`, e la **simulazione** del giro di `ci_apply` (le convergenze di CODICE_MAIUSCOLO e LOCK_COLUMNS), con 16 pgTAP:
tutti verdi tranne due rossi **già rossi senza l'estratto**, da owner per costruzione:
`documenti/test-documenti-lookup` 13 (vuole il `42501` dell'app) e `vendite/test-esecutivi-ba-coppia-v1` 39.
Catalogo identico prima e dopo.

* La prova ha trovato due errori miei, corretti: il test 31 del maiuscolo stava prima della riga che usa, e il
  30 di esecutivi-ba-coppia aspettava la stringa nell'ordine vecchio.
* **La prova del rosso**: un mutante che riporta `trg_articoli_a03_lock_columns_upd` in `a10` fa cadere il 3 e il 4
  del presidio nuovo, e il 4 nomina i 23 trigger che lo scavalcherebbero.
* ⚠️ Lo scratch **non ha dati di dominio**: la conferma vera è `testpgtap.sh` su dbdev, dopo l'apply e
  `db-ci-apply`.

### 8.5 Le guide, con l'esito

| Guida | Esito |
| --- | --- |
| `linee-guida-trigger` | **indietro → aggiornata**: tabella delle fasi (`a00`, `a01`, `a03`, `a05`, `a09`), criterio «un verbo la riapre?», la forma di un codice fuori da `a05`, il prefisso intero, §«I trigger generati», checklist |
| `automazione-db` §4.1, §4.8, §5.4 | **indietro → aggiornata**: il lucchetto in `a03` e perché; CODICE_MAIUSCOLO in due montaggi; il template JSON |
| `generazione-cliente` | **indietro → aggiornata**: lo schema dei trigger dell'istanza e del BA porta i due passaggi del maiuscolo |
| `emittenti-fiscali`, `gestione-degli-indirizzi`, `analisi-tracciamento-processi-e-job` e le altre di `guide_coinvolte.py` sul diff; note `_emittente-del-billing-account`, `_chiave-unica-cliente`, `_guard-di-ruolo`, `_dati-societari`, `_dominio-magazzino` | **coerenti**: nessuna nomina la fase del lucchetto o del maiuscolo, né l'ordine fra il lucchetto e un altro rifiuto |

I brief chiusi in `work-done/` che citano `a10_lock_columns` sono storia: non si toccano.

### 8.6 Che cosa cambia per chi scrive (comportamento)

* Su una colonna bloccata il lucchetto parla **prima** dei guard di stato (`a05`), della chiave inesistente (`a09`)
  e dei guard di valore (`a10`). Casi che cambiano frase: le colonne d'identità di `listini_righe` e `listini_kit`
  su una versione attiva o chiusa (prima `E_RIGA_LISTINO_PROPAGATA` / `E_RIGA_LISTINO_VERSIONE_CHIUSA`, ora
  `E_LISTINO_RIGA_IDENTITA_IMMUTABILE`); `risorse_umane.soggetto_ruolo_id` (prima i guard di ruolo); l'atto dei fondi
  fattura (prima `guard_importo`, `guard_transizione`); `offerte_commerciali_eccezioni.tipo_eccezione` (prima il
  fuori bozza); su ogni colonna bloccata, un id inesistente (prima `E_PADRE_INESISTENTE`).
* La stessa sigla o lo stesso codice riscritto in minuscolo o con gli spazi **passa** (prima
  `E_CODICE_NON_MODIFICABILE`).
* La sigla di un emittente cambiata e scritta male riceve `E_CODICE_NON_MODIFICABILE` (prima la frase della forma).
* Nessuna garanzia ritirata: il giro cambia solo chi parla, e toglie un falso rifiuto. Gli scrittori che il
  lucchetto ora precede sono neutri (§6.2).

### 8.7 Il debito che resta

* ⚠️ Chiuso dalla `/verifica-db` (§8.10, 2026-12-05): le due note sono corrette, resta al BE la rigenerazione.
  Testo originale: le note di `E_RIGA_NATURA_VENDITA_IMMUTABILE` ed `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` in `codici_errore.csv`
  citano `_a10_lock_columns_upd`. Il file è aperto da un'altra sessione: si correggono dopo il suo commit (due
  sostituzioni), poi il BE rigenera `error_policies_generated.py` (`manage.py genera_error_policies`).
* L'elenco chiuso del presidio (`anagrafiche.emittenti_fiscali_billing_account`, tre trigger `_ba_`) si chiude col
  rinomina di E5-bis, giro 2. E7 è nel giro 2 (§8.1).

### 8.8 La richiesta al team BE/FE (passo 6)

Il **nome** del lucchetto non lo legge nessun codice BE/FE: il solo letterale era un commento, corretto
(`amm_software_repository.py`); `error_policies_generated.py` lo porta da una `note` del catalogo (§8.7). Cambia la
**frase**: censire i test e i service che, su un `UPDATE` di una colonna di `dbops.vw_non_editable_fields`,
aspettano il codice di un altro guard, e portarli al codice del lucchetto. I casi noti sono quelli del §8.6. Le
ricerche del 2026-12-05 sui test dei listini (`test_prezzo_riga_commessa_db`, `test_listini_service`) non ne
trovano: cambiano il prezzo, non l'identità della riga. Il form non cambia: legge già la vista.

Dopo il commit DB (§8.10): rigenerare `backend/apps/core/services/error_policies_generated.py`
(`manage.py genera_error_policies`): le note di `E_RIGA_NATURA_VENDITA_IMMUTABILE` ed
`E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` nominano `_a03_lock_columns_upd`. Lo chiede comunque `apps.core.tests.test_error_policies_divergenza_db`.

### 8.9 Per Tid: l'ordine

1. Il migrate applica `-01` … `-06` (`20_code`), il mirror del CSV (`80_data`), `-07` e la convergenza di
   CODICE_MAIUSCOLO (`90_end` 20261104-08, che monta i due trigger e si ferma se resta un'azione).
2. `db-ci-apply` (o il job notturno delle 21:10): la convergenza di LOCK_COLUMNS rinomina i lucchetti in `a03`.
   Fra 1 e 2, su dbdev, il 3 e il 4 del presidio nuovo sono rossi: è la finestra di dev, in CI non esiste.
3. `testpgtap.sh`, la doc rigenerata, il commit.

✅ 2026-12-05 (Tid): migrazione applicata, pgTAP verdi, doc rigenerata. Committato in `bdfe30b91` (merge #360).

### 8.10 La verifica (`/verifica-db`, 2026-12-05)

Sessione nuova, insieme al lotto L3 dell'area clienti (`20261204-40` … `-47`), che tocca lo stesso albero.

* **I corpi** di `-01` … `-05` confrontati con `pg_get_functiondef` del vivo: nessuna revisione intermedia persa;
  le firme in `%TYPE` risolvono negli stessi tipi (`text`), nessun overload nuovo.
* **Un censimento saltato, corretto: le pagine `manual/`.** Il §8.5 aveva guardato guide e note di dominio, non le
  pagine `manual/`. Indietro, e corrette:
  * gli oggetti riscritti dal giro: `trgfn_codice_maiuscolo`, `fn_codice_maiuscolo_perimetro`,
    `fn_run_automations_codice_maiuscolo`, `fn_regola_automazione_valida`, `automation_rules_tbl` (un trigger in
    `a15`, il template a stringa) e `trgfn_emittenti_fiscali_guard_codice_forma` (normalizzava, in `a05`, prima del
    lock);
  * l'**ordine** detto al contrario: `trgfn_billing_account_gen_codice`, `trgfn_vettori_gen_codice`,
    `trgfn_fornitori_gen_codice`, `trgfn_offerte_commerciali_gen_codice` dicevano che il generatore gira prima del
    lock e che il codice svuotato ne riceve uno nuovo poi rifiutato; ora il lock (`a03`) rifiuta lo svuotamento
    e il generatore non arriva a scrivere. L'esito per chi scrive è lo stesso rifiuto;
  * `trgfn_doc_righe_lock_fuori_bozza` citava come precedente il guard della sigla in `a05`, che il giro sposta;
  * il solo nome `a10_lock_columns` in `pdp`, `tipi_contatti`, `iva_stati`, `domini_task`,
    `trgfn_righe_natura_vendita`, `trgfn_righe_guard_articolo_ammesso`, `ddt_righe`, `ordini`, nel tutorial
    `framework-automazione-db` e nelle pagine BE `api_ordini` e `api_contratti` (regola delle correzioni di doc).

  Resta com'è la voce datata 2026-11-08 di `fn_lock_columns_divergenze`: è storia.
* **Il §8.7 chiuso**: le note di `E_RIGA_NATURA_VENDITA_IMMUTABILE` ed `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` in
  `codici_errore.csv` nominano `_a03_lock_columns_upd`. Il file «aperto da un'altra sessione» era il lotto L3, sullo
  stesso albero e nello stesso perimetro. Al team BE: `manage.py genera_error_policies` (§8.8).
* **La norma applicata al lavoro accanto**: il guard del lotto L3 «il segno lo scrive solo il proprietario» era in
  `a10`; per D-IM-1-bis («solo dal verbo, solo dal proprietario» → `a05`) è passato in `a05`
  (`trg_soggetti_a05_guard_da_verificare_ins_upd`).
* **La prova congiunta** (scratch, i due lavori nell'ordine del migrate, mirror dei CSV e convergenze di
  CODICE_MAIUSCOLO e LOCK_COLUMNS simulati): estratto intero, catalogo identico prima e dopo;
  `dbops/test-immutabilita-parla-per-prima-v1` 5/5, `dbops/test-codice-maiuscolo-v1` 33/33,
  `anagrafiche/test-emittenti-fiscali-codice-forma` 11/11.
* **Guardato e coerente**: il perimetro senza regola accesa ora vuole `RIGENERA` dove prima taceva; la convergenza
  del migrate si ferma con la frase che chiede la regola accesa in `AUTO`, come già per `CREA`. Non è una garanzia
  ritirata: è lo stesso contratto «la regola è l'interruttore» (test 23-24 verdi).

### 8.11 Il passo 6 (team BE/FE, `dev/backend-tid`, 2026-12-05)

**Il censimento della frase.** Si sono incrociate le colonne di `dbops.vw_non_editable_fields` (lette sul vivo il
2026-12-05) con i test e i service BE/FE che aspettano i codici che il §8.6 dice cambiare: `E_PADRE_INESISTENTE`,
`E_RIGA_LISTINO_PROPAGATA`, `E_RIGA_LISTINO_VERSIONE_CHIUSA`, `E_EMITTENTE_CODICE_FORMA_NON_VALIDA`,
`E_CODICE_NON_MODIFICABILE`, più le scritture su `risorse_umane.soggetto_ruolo_id`, sull'atto dei fondi fattura e su
`tipo_eccezione`. **Nessun consumatore da adeguare.** Ciascuno, col perché:

| Lettore | Perché non dipende dall'ordine |
| --- | --- |
| I test di `E_PADRE_INESISTENTE` (ui preset e misure, regime fiscale, lotto job, periodicità del kit, responsabile di commessa, contesto delle versioni, aliquota degli articoli, profilo reparto) | la chiave inesistente sta su una colonna **non** bloccata: parla ancora la `a09` |
| `test_prezzo_riga_commessa_db`, `test_provenienza_prezzo_dal_gate_db`, `test_listini_service` | cambiano il prezzo o mockano il rifiuto, mai l'identità della riga di listino (conferma la ricerca del §8.8) |
| `contratti_service`, `offerte_service`, `test_scritture_dinamiche_vendite_db` | `tipo_eccezione` e `articolo_id` sono fuori dalla whitelist di `UPDATE`: il BE rifiuta la chiave prima del DB |
| `emittenti_fiscali_service`, `catalogo`, `magazzino`, `specializzazioni`, `config_crud_service` | trasportano il codice del DB, nessuno confronta né normalizza il codice per conto suo: lo stesso codice in minuscolo che ora passa passa anche dal BE |
| Atto dei fondi fattura, `risorse_umane.soggetto_ruolo_id` | nessuna scrittura BE su quelle colonne dopo la nascita |
| Il FE | nessun componente aspetta uno di questi codici; i drawer leggono il blocco dalla vista |

**Le policy.** `manage.py genera_error_policies`: le due note col nome `_a03_lock_columns_upd`, nessuna classe
cambiata. La rigenerazione porta anche i 6 codici del lotto L3 dell'iscrizione (`20261204-40` … `-47`, stesso merge
#360): `E_FATTURA_SOGGETTO_DA_VERIFICARE`, `E_RICEVUTA_SOGGETTO_DA_VERIFICARE`, `E_SOGGETTO_VERIFICA_FUORI_AZIENDA`,
`E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO`, `E_UTILITY_APERTA_ISCRIZIONE`, `E_UTILITY_PDP_NON_APRIBILE`. Il cancello
`test_error_policies_divergenza_db` li voleva anche nel ripiego: scritti in `error_messages_fallback.py`, senza
segnaposto, dalla frase del catalogo. `apps.core.tests.test_error_policies_divergenza_db` e
`apps.core.tests.services.test_error_policies_classi`, con `ZEROERP_TEST_DB_E2E=1`: 19/19 verdi.

**La prova sul DB migrato** (dbdev, 2026-12-05, `ZEROERP_TEST_DB_E2E=1`): i moduli del censimento, 157 test verdi; i
39 moduli che toccano emittenti fiscali, `non_editable_fields` o il lucchetto, 1015 test verdi. Nessun nome di trigger
(`a10_lock_columns`, `a15_codice_maiuscolo`, `a05_guard_codice_forma`) nel BE/FE né nella doc `backend/`; la colonna
`trigger_name` della vista la cita solo un commento di `lock_columns_repository.py`.

## 9. Giro 2: i guard scritti a mano, i prefissi, E6, E7 (sessione DB, dal 2026-12-06)

Il via e il range (`20261206-01` …) da Tid, il 2026-12-06. Il catalogo si legge sullo scratch `zeroerp_ruoli`, allineato al
giro 1 e al lotto L1 dell'iscrizione (`20261205-15`); i numeri sono fatti datati e non decidono niente.

### 9.1 Il censimento, per funzione e montaggio

Il §6.1 aveva contato le funzioni; qui si contano i **montaggi**, perché la fase è del trigger. Il criterio è quello di
D-IM-1-bis: «un verbo o uno stato riapre la colonna? No → `a03`. Sì, o la regola dice da quale strada → `a05`». Una porta
di **manutenzione** non conta come strada: ce l'ha anche LOCK_COLUMNS, che è `a03`.

**In `a03`** (nessuno stato la riapre):

| Funzione | Montaggi | Da |
| --- | --- | --- |
| `script.trgfn_prevent_modification_generic` (E6, «rifiuta sempre, senza porte») | 10: stampe, file ed eventi della stampa, asset, billing account, collegamento del BA (2), registro del plafond, `dbops.transaction_ids` | `a05`, `a10`, senza fase |
| `vendite.trgfn_event_log_append_only` | 1 | senza fase |
| `documenti.trgfn_documenti_generati_protect_snapshot`, `…_file_protect_file` | 2 | `a05` |
| `documenti.trgfn_template_asset_protect_file`, `…_template_documenti_versioni_block_delete` | 2 | `a10` |
| `script.trgfn_righe_guard_esclusione_immutabile` (E3) | 2 | `a05` |
| `vendite.trgfn_fatture_guard_numero_fiscale`, `…_guard_data_numerata`, `…_fattura_satellite_guard_congelamento` | 1 + 1 + 5 | `a05`, `a10` |
| `vendite.trgfn_v_ddt_protect_num`, `vendite.trgfn_v_resi_protect_num` | 2 | `a10` |
| `vendite.trgfn_commesse_attivita_guard_prezzo_rettifica` («in qualunque stato») | 1 | `a10` |
| `script.trgfn_canale_origine_immutable` | 3 | `a10` |
| `pratiche.trgfn_pratiche_guard_pin_immutabile`, `…_calcoli_tempo_guard_immutabili` | 2 | `a10` |
| `pratiche.trgfn_template_flussi_guard_immutabile`, `…_figli_guard_immutabile` (edizione emessa: non torna in bozza) | 1 + 6 | `a10` |
| `dbops.trgfn_installazione_guard_immutabile` | 2 | `a05` |

La fattura satellite era un caso di confine (§6.3): sulla macchina a stati (`config.stati_doc_fiscale_transizioni`) dagli
stati che congelano (`congela_fiscale`) non c'è transizione verso DRAFT o EMESSA. Quindi `a03`.

**In `a05`** (uno stato la riapre, o la regola dice la strada):

| Funzione | Perché `a05` | Da |
| --- | --- | --- |
| `config.trgfn_comuni_protect_update`, `…_stradario_generale_protect_update`, `…_toponomastica_protect_update` | «se in uso»: l'uso può sparire | `a10`, senza fase |
| `anagrafiche.trgfn_indirizzi_dettaglio_protect_update` | la via la sposta solo la fusione delle vie | `a10` |
| `anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update` | «nominata da un documento»: il documento in bozza si cancella | `a10` |
| `anagrafiche.trgfn_soggetti_titoli_iva_guard_utilizzato` | scrive solo l'accumulatore | `a10` |
| `catalogo.trgfn_articoli_guard_struttura_se_usato` | «se usato»: il documento in bozza si cancella | `a10` |
| `magazzino.trgfn_documento_interno_righe_guard_testata` (3) | righe congelate dalla testata, e solo dal verbo | `a10` |
| `pratiche.trgfn_flussi_guard_pratica_terminale` | righe congelate dalla testata | `a10` |
| `vendite.trgfn_guard_fatturazione_immediata_immutabile` (4) | finché il documento sta in una commessa aperta | `a10` |
| `vendite.trgfn_listini_versioni_guard_per_stato` (2), `…_listini_righe_comp_guard_immutabilita_v5` | per stato della versione, e solo dal verbo | `a10` |
| `vendite.trgfn_commesse_attivita_guard_quantita_immutabile`, `…_commesse_guard_chiave_immutabile` | il reset del lotto riporta la riga NON_EMESSA e la commessa vuota | `a10` |

**Restano in `a05`**, già lì, per lo stesso criterio (decisione di Tid del 2026-12-06, §9.3): l'id fiscale del soggetto
(eccezione del SUPER_ADMIN), le etichette di prova (si cancellano solo dentro la cascata), la PDP con cliente (i clienti
lasciano l'istanza), la versione di template pubblicata (lo stato cambia solo dal verbo), il modello standard (solo dal
proprietario), `stato_solo_dal_verbo`, `doc_bozza`, `lock_fuori_bozza`, `guard_legame`, `solo_migrazione`.

**Fuori dal giro**, ciascuno col perché:

* **D-IM-4 (giro 4), quattro miste in più** che il §6.1 non aveva: `catalogo.trgfn_articoli_guard_flags_struttura_bom_attiva`
  (il ramo «componente non diventa composito» è di valore), `catalogo.trgfn_uom_guard_storia` (×2, la chiusura retroattiva
  è di valore), `catalogo.trgfn_articoli_uom_operativa_guard_base` (all'`INSERT` giudica il valore), 
  `anagrafiche.trgfn_identita_digitali_guard_revoca` (la quaterna accesa è una coerenza). Restano in `a10` fino al giro 4.
* **Non sono immutabilità**: `vendite.trgfn_attivita_fatturabili_guard_quantita_immutabile` (la quantità deve essere quella
  della commessa: è un valore, nonostante il nome), `vendite.trgfn_dlt_block_ordrig_ddtrig` («non si cancella perché ha
  legami», come la famiglia ATTIVO), le transizioni e le chiusure (§6.1).
* **DELETE_BLOCK** (`script.trgfn_delete_block_by_guc`, 11 montaggi `a10`): famiglia **generata**, il template sta nel corpo di
  `dbops.fn_delete_block_divergenze` e `dbops.fn_run_automations_delete_block`. Resta in `a10` (§9.3).
* **Guard di valore sotto la `a09`**, trovati cercando: `anagrafiche.trgfn_dati_societari_guard_tipo_soggetto` (`a05`),
  `config.trgfn_parameters_guard_tipo_valore` e `…_parameter_overrides_guard_tipo_valore` (`a07`),
  `config.trgfn_parameter_overrides_guard_ammette_override` (`a05`), `vendite.trgfn_ddt_righe_prelievi_guard` (`a05`, misto).
  Sono il rovescio del cantiere (un valore giudicato prima della chiave), debito dichiarato per il giro 4.

### 9.2 Il controllo del §6.2 sull'elenco

Per ogni montaggio che cambia nome: i `BEFORE` della stessa tabella e dello stesso evento che oggi stanno prima e domani
dopo (o il contrario) e assegnano `NEW.<colonna>`. Esito: gli scavalcati scrivono colonne che il guard non legge (audit,
`tx_id`, `numero` e `codice` generati, `factor_to_base`, `listino_versione_id`, `stato_id` e `indirizzo_normalizzato` dei
normalize senza fase), oppure si rinominano anche loro e l'ordine fra i due resta. **Un caso vero, E7**:
`trg_template_flussi_a03_guard_immutabile_iud` verrebbe prima del default che sceglie `definizione_id` (§9.4).

### 9.3 Tre decisioni di Tid (2026-12-06)

* **D-IM-6, il prefisso solo dove l'ordine sbaglia** (corregge E5-bis b). Il nome intero supera i 63 caratteri in 35 trigger
  di 13 tabelle. Il prefisso accorciato fa danno dove ordina **prima** del nome intero: `emittenti_fiscali_billing_account`
  (`_ba_` < `_billing_`), `offerte_commerciali_eccezioni_componenti` (`oce` < `off`), `resi_righe_riconsegne` e
  `resi_righe_accrediti`. Lì **tutti** i trigger scritti a mano prendono il nome intero; dove sfora, si accorcia la
  descrizione e gli eventi diventano iniziali (`iud`, `iu`, `u`, come `…_guard_immutabile_iud`). Sulle altre nove
  (`offerte_eccezioni`, `prevrighe_comp`, `ordrighe_comp`, `ddtrighe_comp`, `contrighe_comp`, `uom_conversioni`, `tfhe`,
  `listrighe_comp`, `stiva_movimenti`) il prefisso ordina **dopo**: non cambia chi parla sull'immutabilità. Restano, debito
  dichiarato; prendono il nome intero solo i loro guard del cantiere (`stiva_movimenti` append-only,
  `listrighe_comp` immutabilità). Come proposto.
* **D-IM-7, DELETE_BLOCK resta in `a10`**, eccezione dichiarata: famiglia generata, solo `DELETE`, e su quelle tabelle nessun
  altro `BEFORE DELETE` gli contende la parola (ci sono i soli seed `a00`). Si sposta quando un cantiere riapre
  l'automazione. Come proposto.
* **D-IM-8, il criterio vince sull'elenco d'esempio del §6.3.** I casi che il criterio mette in `a05` ci vanno (§9.1), anche
  dove il §6.3 li nominava fra gli `a03`. Tid: «concordo come da criterio, in casi particolari avevamo deciso di poter
  gestire delle eccezioni».

### 9.4 E7: il default della definizione in due passaggi

`pratiche.trgfn_template_flussi_default_definizione` chiama `pratiche.fn_risolvi_definizione`, che **solleva**
(`E_DEFINIZIONE_NON_TROVATA`) e legge `tipo_prestazione_id`, una chiave che la `a09` non ha ancora giudicato. In `a01`
romperebbe due regole (un `a01` non solleva; la chiave inesistente la dice la `a09`). La forma, come CODICE_MAIUSCOLO
nel giro 1:

* **la ricerca senza errore** in una funzione sua, `pratiche.fn_definizione_pubblicata(tipo, emittente)`: l'edizione
  pubblicata dell'emittente, poi il preset pubblicato, altrimenti `NULL`. `pratiche.fn_risolvi_definizione` la chiama e
  solleva sul `NULL`: la regola resta una (regola del 2);
* **la stessa funzione trigger, due montaggi**: `forma` in `a01` propone la definizione se la trova e non solleva mai;
  `giudizio` in `a10`, dopo la `a09`, risolve ciò che è rimasto `NULL` e solleva come oggi. Il guard d'immutabilità (`a03`)
  vede la definizione proposta.

### 9.5 Il piano

- [x] 2026-12-06 Norma: `linee-guida-trigger` (il nome oltre i 63 caratteri; la porta di manutenzione non fa `a05`; il
      default in due passaggi; il presidio senza elenco chiuso), `automazione-db` §4.10 e §4.10 fase, il brief
- [x] 2026-12-06 E7: `pratiche.fn_definizione_pubblicata`, `pratiche.fn_risolvi_definizione` che la usa, il default in
      due passaggi (`20261206-01` … `-03`)
- [x] 2026-12-06 La rinomina: un elenco chiuso di 81 montaggi, per tabella, funzione e tipo; i COMMENT dei trigger che
      citano la fase (`20261206-04`)
- [x] 2026-12-06 I COMMENT delle funzioni che citano la fase o il nome vecchio: sei, non quattro (`20261206-05`)
- [x] 2026-12-06 Le note che citano i nomi: CSV (`automation_lock_columns`, `codici_errore`, `messaggi_errore`),
      `dbops.lock_columns_conditional` (`20261206-06`), pagine `manual/` e guide
- [x] 2026-12-06 pgTAP: il presidio della regola sull'ordine effettivo, gli elenchi chiusi per funzione, i test che
      nominano i trigger
- [x] 2026-12-06 Prova sullo scratch, guide con l'esito (§9.6)
- [x] 2026-12-06 `/verifica-db` in una sessione nuova (§9.8)
- [x] 2026-12-06 La richiesta al BE/FE (§9.7)

### 9.6 Fatto (sessione DB, 2026-12-06)

**ChangeSet** (range `20261206-xx`, da Tid):

| File | Che cosa |
| --- | --- |
| `20_code/pratiche/20261206-01-create-fn-definizione-pubblicata` | la ricerca senza errore; `LANGUAGE sql` `BEGIN ATOMIC`, `STABLE`, firma `%TYPE` |
| `20_code/pratiche/20261206-02-update-fn-risolvi-definizione-ricerca-unica` | il resolver la chiama e solleva sul `NULL`; stessi codici, motivi e argomenti; firma `%TYPE` |
| `20_code/pratiche/20261206-03-update-trgfn-template-flussi-default-definizione-due-passaggi` | `forma` in `a01`, `giudizio` in `a10`, argomento senza default; rimontaggio per funzione |
| `20_code/dbops/20261206-04-update-trigger-guard-immutabilita-fase-a03-a05` | 81 montaggi rinominati da un elenco chiuso (tabella, funzione, `tgtype`); i due trigger di vincolo dell'efba ricreati da `pg_get_triggerdef`, COMMENT compreso; 8 COMMENT riscritti |
| `20_code/dbops/20261206-05-update-comment-funzioni-trigger-rinominati` | sei COMMENT di funzione: le quattro del §9.1 più `vendite.trgfn_fatture_righe_guard_normalize` e `anagrafiche.trgfn_soggetti_titoli_iva_movimenti_accumulatore`, che nominavano un trigger rinominato |
| `80_data/changelog/20261206-06-update-lock-columns-conditional-articolo-usato-descrizione` | le otto descrizioni nominano la funzione del guard, non il trigger |

**Altri file:** i tre CSV (solo nomi e fase nelle note, campi contati prima e dopo); 21 pgTAP; `linee-guida-trigger`,
`automazione-db`, `generazione-cliente`, `gestione-pratiche`; 20 pagine `manual/` DB, una nuova
(`pratiche/manual/fn_definizione_pubblicata`); quattro pagine `backend/…/manual/api_*` e il commento di
`backend/apps/vendite/services/pipeline_service.py` (solo il nome del trigger).

**Prova sullo scratch** (`scripts/prova_changeset.py`, i cinque `20_code` insieme): estratto eseguito per intero,
catalogo identico dopo il `ROLLBACK`. Con l'estratto sono verdi `test-immutabilita-parla-per-prima-v1` (9/9),
`test-padri-esistenti-v1` (51/51) e tutti i pgTAP che nominano un trigger rinominato, tranne:

* `vendite/test-guard-congelamento-fusione-v1`, 3 rossi con e senza estratto: la fixture prende una fattura dai dati, e
  lo scratch non ne ha (`tmp_fus` vuota, l'id `NULL` rompe l'SQL composto). Va letto sul `dbdev`.
* `pratiche/test-workflow-definizioni-fase0`: lo strumento non lo lancia (un `DELETE` prima del `BEGIN`). Va lanciato
  dopo l'apply.

Il `-06` (80_data) e i CSV non sono nella prova: si vedono all'apply.

**Due test corretti sull'attesa, non sul codice:** `test-righe-esclusione-solo-non-si-vende-v1` (4) voleva il guard
dell'esclusione dopo il rifiuto «fuori bozza»: D-IM-3 lo vuole prima. `test-righe-gemelle-secondo-giro-v1` (10)
cercava il primo `BEFORE ROW`: ora esclude per funzione audit e `tx_id`, che non rifiutano mai.

**Guide** (`scripts/guide_coinvolte.py` sui sei changeSet, 2026-12-06): `generazione-cliente` e `gestione-pratiche`
erano **indietro** (un nome di trigger): aggiornate. `automazione-db` era **indietro** (§4.10, il debito dei
prefissi, e la fase dell'immutabilità): aggiornata. Le altre (`fatturazione`, `emittenti-fiscali`, `uso-di-obsoleto`,
`iva-risolutore-di-riga`, `gestione-commesse`, `gestione-degli-indirizzi`, `documenti-e-stampe`,
`gestione-delle-istanze-utility`, `riclassificazione-vie`, `audit-e-tracciabilita`, `gestione-contratti`,
`gestione-listini`, …) sono **coerenti**: dicono che cosa si rifiuta, non la fase né il nome del trigger.
Nessuna è **contraddetta**.

**Debito dichiarato:**

* Due corpi di funzione citano un nome vecchio in un commento `--`:
  `anagrafiche.trgfn_efba_guard_storia_emittente` (`trg_emittenti_fiscali_ba_a05_block_sposta_upd`) e
  `vendite.fn_imposta_data_documento_lotto` (`trg_fatture_a10_guard_data_numerata_upd`). Si riscrivono quando un
  lavoro riapre le funzioni.
* Audit e `tx_id` generati di `vendite.offerte_commerciali_eccezioni_componenti` (`trg_oce_comp_…`) restano col
  prefisso accorciato e ordinano **prima** del nome intero: famiglie generate (§11.5), non sollevano;
  `test-padri-esistenti-v1` li dichiara in un elenco chiuso.
* Su `vendite.listini_righe_componenti` (`trg_listrighe_comp_…`: audit, `tx_id`, `a10_guard_coerenza_bom`) e
  `anagrafiche.soggetti_titoli_iva_movimenti` (`trg_stiva_movimenti_…`: `a10_guard_annullo`, `z90_accumulatore`) il
  prefisso corto resta: ordina **dopo** il nome intero, quindi non rompe la fase (D-IM-6). Si sono rinominati solo i
  guard del cantiere.
* I brief in `work-done/` citano i nomi vecchi: sono storia, non si toccano.
* Il seed `20261013-51` (mergiato) ha nel ramo `ON CONFLICT … DO UPDATE` le colonne `data_update` e `user_update`, che
  `dbops.lock_columns_conditional` non ha: su un database nuovo il ramo non scatta e il difetto tace; scatterebbe solo
  rilanciando il seed su righe che ci sono. Il `-06` le aveva copiate ed è fallito all'apply (2026-12-06), corretto
  prima della registrazione. Il seed si corregge quando un lavoro lo riapre.

### 9.7 La richiesta al team BE (2026-12-06)

Dopo l'apply del giro 2, nessun codice da cambiare:

1. **Rigenerare `backend/apps/core/services/error_policies_generated.py`**: le note di `codici_errore.csv` citano i
   nomi nuovi (`E_BA_COLLEGAMENTO_NON_SI_TOGLIE`, `E_BA_COLLEGAMENTO_NON_SI_SPOSTA`, `E_BA_NON_SI_CANCELLA`,
   `E_DOCUMENTI_GENERATO_DELETE_BLOCKED`) e la fase `_a03_` (`E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE`,
   `E_FATTURA_NUMERATA_NON_CANCELLABILE`). Cambiano solo i commenti generati.
2. **La frase che cambia.** Dove due rifiuti cadevano sulla stessa riga, ora parla prima l'immutabilità:
   * una riga ESCLUSIONE di contratto o offerta, su un documento fuori bozza: `E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE`
     invece di `E_RIGA_DOC_NON_BOZZA`;
   * i guard passati in `a03` (numero e data della fattura numerata, congelamento dei satelliti della fattura, pin della
     pratica, edizione pubblicata dei template, canale d'origine) parlano prima dei guard di stato `a05` e dei guard di
     valore `a10`; quelli passati in `a05` (indirizzi, comuni, vie, titoli IVA, struttura dell'articolo usato, testata
     dei documenti interni, pratica terminale, fatturazione immediata, listini, commesse) prima dei guard di valore.
   Il BE censisce, come nel passo 6 (§8.11), i test e i messaggi che si aspettavano il codice di prima.
3. **Le pagine `api_*`** (`api_flussi_list`, `api_flusso_stato`, `api_contratti`, `api_fatturazione`) e il commento di
   `pipeline_service.py` sono già allineati dalla sessione DB: solo il nome del trigger.

### 9.8 La verifica (`/verifica-db`, 2026-12-06)

Sessione nuova, sul lavoro non committato (il giro 2 e il lotto L4 dell'iscrizione, che ha la sua verifica in
[brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.15.8). Il giro 2 risulta **già applicato**
(`databasechangelog` di dbdev e dello scratch, 12:33), e `liquibase validate` è pulito: i file sono quelli applicati.

**Verificato, nessun difetto:**

* numeri senza doppi; nessun changelog pushato modificato;
* **da zero**, il `-04` trova ogni montaggio: gli 81 trigger nascono nella baseline v1 o in `20_code` con numero minore,
  nessuno in `80_data` o `90_end` (§11.14), e li cerca per tabella, funzione e tipo, non per nome;
* `-01` … `-03`: la ricerca di `pratiche.fn_definizione_pubblicata` è quella del resolver di prima (edizione
  dell'emittente, poi il preset), con un ordine deterministico al posto del primo trovato; il passaggio di forma non
  solleva neanche su un tipo inesistente (lo dice la `a09`); il resolver resta `VOLATILE`;
* `-06` scrive `dbops.lock_columns_conditional` in SQL, come i dodici seed della tabella, che non ha CSV (§11.2);
* i tre CSV: campi contati, niente CRLF;
* le modifiche in `backend/` sono solo testo: il commento di `pipeline_service.py` e quattro pagine `api_*`;
* `pre-commit` sul perimetro: verdi i cancelli DB; rosso solo `check-i18n-keys`, per le chiavi di L3 e L4 dell'iscrizione.

**Corretto:** `test-immutabilita-parla-per-prima-v1`, l'elenco chiuso del test 6 ha anche
`anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile` (già in `a05`, riscritto dal lotto L4 nello stesso giro).
Sullo scratch 9/9.

**Lanciati sul runner (Tid, 2026-12-06), verdi:** i pgTAP del §9.6, più i due che la prova non ha coperto:
`vendite/test-guard-congelamento-fusione-v1` (la fixture vuole una fattura nei dati: su dbdev) e
`pratiche/test-workflow-definizioni-fase0` (lo strumento non lo lancia).

### 9.9 Il passo 6-bis (team BE, `dev/backend-tid`, 2026-12-06)

**Le policy.** `manage.py genera_error_policies`: le note del §9.7 coi nomi nuovi e la fase `_a03_`, nessuna classe
cambiata. Il rigenero porta anche gli 8 codici dei lotti L1 e L4 dell'iscrizione, nel CSV in git (il DB non è avanti):
`E_CF_INCOERENTE_{COGNOME, NOME, DATA_NASCITA, SESSO, LUOGO_NASCITA}`,
`E_SOGGETTO_ID_FISCALE_{DOCUMENTO_FISCALE, ALTRA_AZIENDA, GERARCHIA_CONTI}`. I loro ripieghi sono scritti in
`error_messages_fallback.py`, senza segnaposto, dalla frase del catalogo. Il ripiego di
`E_SOGGETTO_ID_FISCALE_IMMUTABILE` era rimasto alla frase di prima del lotto L4 («Solo un amministratore del software
può correggerlo», ora falsa: dentro la finestra corregge anche chi ha il livello TUTTO): allineato alla frase nuova del
catalogo il 2026-12-06 (revisione). `--check` pulito;
`test_error_policies_divergenza_db` e `test_error_policies_classi` con `ZEROERP_TEST_DB_E2E=1`: 19/19 verdi.

**Le chiavi i18n** (fuori da questo brief, sullo stesso push): `check-i18n-keys` era rosso per le quattro `reason_key`
di L3 e L4 dell'iscrizione (`anagrafiche.soggetti.verifica_reason.senza_conto_azienda`,
`…correzione_id_fiscale_reason.{documento_fiscale, altra_azienda, gerarchia_conti}`): scritte in `it.json` e `en.json`,
senza segnaposto (il `dettaglio` delle due check non porta nomi). Il controllo ora è tutto pulito.

**Il censimento della frase.** I codici dei montaggi spostati letti dal catalogo vivo (`pg_get_functiondef`, 33 funzioni;
`pratiche.trgfn_pratiche_calcoli_tempo_guard_immutabili` non esiste con quel nome), poi cercati nel BE/FE:

| Lettore | Esito |
| --- | --- |
| `commesse_service` (`E_COMMESSA_ATTIVITA_PREZZO_RETTIFICA_IMMUTABILE`), `listini_service` e `listini_repository` (`E_LISTINO_VERSIONE_*`), `template_versioni_admin_service` (`E_DOCUMENTI_VERSIONE_DELETE_BLOCKED`), `email_repository` (`E_DELETE_NOT_ALLOWED`), i service che trasportano `E_CODICE_NON_MODIFICABILE` | leggono il codice **del guard spostato**: la fase cambia chi parla prima, non il codice che loro aspettano |
| FE `DocumentoInternoDrawer`, `magazzino.js` (`E_MAG_DOCUMENTO_RIGHE_CONGELATE`) | idem: il codice resta, ora parla prima dei guard di valore |
| I test di pratiche (`E_TEMPLATE_DEFINIZIONE_CONGELATA`, `E_PRATICHE_TERMINALE_*`) | mockano il rifiuto del DB: non dipendono dall'ordine |
| `contratti_service.update_riga` su una riga ESCLUSIONE di un contratto **fuori bozza** | ⚠️ **dipende**: D-IM-9, sotto |
| `offerte_service` sulle eccezioni dell'offerta | non ha il pre-check della bozza (lo lascia al DB): sulla riga ESCLUSIONE parla già il lucchetto `a03` |

Nessun nome di trigger rinominato dal giro 2 resta nel BE/FE: tutti i `trg_*` citati sono stati confrontati con
`pg_trigger`. Quattro commenti dicevano ancora `_a05_` per il guard dell'esclusione (`contratti_service`,
`test_contratti_service`, `test_contratto_esclusione_non_modificabile_db` ×2): corretti in `_a03_`.

**La prova sul DB migrato** (dbdev, 2026-12-06, `ZEROERP_TEST_DB_E2E=1`): 54 moduli (i test DB che nominano le tabelle o i
codici del giro, più i service dei lettori sopra), 749 test; 746 verdi, 3 errori **non di questo giro**:
`anagrafiche.tests.db.test_creazioni_dalle_madri_db` chiama `dbops.fn_pgtap_cf_libero()` senza argomenti, ritirata dal
lotto L1 dell'iscrizione (`20261205-15`, brief-db-accessi-area-clienti §5.15).

✅ **Adeguati** (team BE, 2026-12-06, su richiesta di Tid): la stessa chiamata senza argomenti stava in altri sei moduli
fuori dal perimetro della prova (`test_dati_fiscali_societari_db`, `test_soggetti_sesso_policy_db`,
`test_cambio_natura_soggetto_db`, `test_soggetti_identificativo_doppio_db`, `test_soggetti_id_fiscale_immutabile_db`,
`amm_software…test_crea_operatore_db`). Ogni chiamata ora passa cognome, nome e, se c'è, sesso che il test scrive sul
soggetto, perché `script.fn_check_codice_fiscale_coerente` li confronta. Per la PG di `test_soggetti_id_fiscale_immutabile_db`
si passano la ragione sociale e nessun nome. I sette moduli: 58 test, tutti verdi sul DB migrato.

⭐ **Estratto il BB** (regola del 2, ok di Tid, 2026-12-06): `cf_libero(cognome, nome, sesso=None)` e `piva_libera()` in
`apps/core/tests/db_e2e.py`, iscritti nel catalogo BB backend (indice rigenerato). Hanno preso il posto delle quattro copie
di `_libero(builder)` e delle chiamate scritte a mano in altri cinque moduli, compreso `test_indirizzi_obbligatori_db`
per la P.IVA. Prova: gli otto moduli e `test_db_e2e_sonda`, 73 test verdi; mypy e ruff puliti.

#### D-IM-9 — il pre-check della bozza sull'esclusione del contratto (decisa (a) da Tid, 2026-12-06)

`contratti_service.update_riga` chiama `_riga_del_contratto_in_bozza` **prima** di leggere la riga: su un contratto fuori
bozza risponde `E_RIGA_DOC_NON_BOZZA` (il BB `richiedi_righe_in_bozza`, che equivale al lock `a05`) e non arriva al DB.
Dal giro 2, su una riga ESCLUSIONE il DB direbbe `E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE` (`a03`, D-IM-3). L'offerta,
che non ha il pre-check, risponde già col lucchetto: la stessa richiesta dà due codici sui due documenti. Il BB dice che
il pre-check «è un doppione con lo stesso codice, e toglierlo sarebbe neutro»: su questo caso non è più vero.

* **(a), proposta:** in `update_riga` la riga si legge e si lega al contratto dell'URL prima; se è un'ESCLUSIONE il
  pre-check della bozza non si fa, e parla il DB (`a03`). Solo `update_riga` del contratto: il `DELETE` di un'esclusione
  non ha lucchetto (si cancella, «Ripristina articolo») e resta sotto la bozza.
* **(b):** il pre-check resta com'è, e il brief dichiara l'eccezione (il BE parla prima del DB su quel caso).

Il caso arriva solo dall'API: il form non offre la modifica di un'esclusione.

**Fatto (team BE, 2026-12-06), (a).** `ContrattiService._riga_del_contratto_in_bozza` ha l'opzione `esclusione_al_db`,
che accende la sola `update_riga`: la riga si legge una volta; se è un'ESCLUSIONE si controlla che il contratto esista
e che la riga sia sua (404 altrimenti, anche fuori bozza), e il pre-check della bozza non si fa. Le altre righe e il
`DELETE` tengono l'ordine dei gemelli (testata → bozza → riga). Test:

* `test_contratto_esclusione_non_modificabile_db`, sul DB vero: 3b (contratto `ATTIVO`) e 6b (offerta `EMESSA`), entrambi
  `E_CONTRATTO_ESCLUSIONE_NON_MODIFICABILE`. Il 3b con la correzione spenta è **rosso** (`E_RIGA_DOC_NON_BOZZA`): il
  test distingue. 9/9 verdi;
* `test_contratti_service`: l'esclusione su contratto attivo arriva all'UPDATE; quella di un altro contratto resta 404.

`test_contratti_service`, `test_offerte_service` e il test DB: 225 verdi (`ZEROERP_TEST_DB_E2E=1`); mypy baseline e
ruff puliti.

**Guide verificate** (`scripts/guide_coinvolte.py backend/apps/vendite/services/contratti_service.py --oggetti
dbops.fn_pgtap_cf_libero script.fn_check_codice_fiscale_coerente`, 2026-12-06): `gestione-contratti` coerente,
**guida indietro** sullo stato (la regola dell'esclusione ora dice «in ogni stato», corretta nello stesso giro);
`pgtap-come-si-scrive-un-test` (§ builder liberi) e `soggetti-e-ruoli-anagrafici` (§ coerenza del CF) coerenti con
`cf_libero`.

## 10. Analisi della ripartenza: giri 3 e 4 (sessione DB, 2026-12-06)

Fatti letti il 2026-12-06 sul catalogo di dbdev (`zeroerp_owner`, transazione `READ ONLY`) e nel codice FE; niente
eseguito. I numeri sono datati e non decidono niente. Il §6.8 e il §7.6, per il giro 3, si leggono con questo
paragrafo.

### 10.1 Lo stato vivo del giro 3 (D-IM-2-bis)

* **Il montaggio dei documenti.** `trg_{preventivi, offerte_commerciali, contratti}_a05_lock_fuori_bozza_upd` portano
  `utility_id` (`E_DOC_UTILITY_IMMUTABILE`) ed `emittente_fiscale_id` (`E_DOC_EMITTENTE_IMMUTABILE`) con la terna `-`:
  sono le sole sei colonne che la usano. Su ordini, DDT e resi le stesse colonne si riaprono in bozza: fuori dal giro.
* **Il registro.** `dbops.automation_lock_columns` ha già la riga `vendite.preventivi.emittente_fiscale_id`, **spenta**
  il 2026-10-09 (brief-db-esecutivi-ba-coppia §9.9, decisione di Tid) perché il suo codice,
  `E_EMITTENTE_NON_MODIFICABILE`, parlava di operatori. Il giro la **riaccende sull'id** col codice
  `E_DOC_EMITTENTE_IMMUTABILE`, non ne aggiunge una seconda.
* **La storia.** Il `-` nasce il 2026-10-18 (B-4 ed E-3 di Tid, brief-db-indirizzi-documento-seguono-il-cliente §8.7);
  D-IM-2-bis (2026-12-04) è successiva e vince. Cambia la **sede** della regola, non la regola: le due colonne restano
  ferme sempre, bozza compresa.
* **Il segnaposto.** `script.trgfn_lock_columns` passa un solo argomento alla frase, il **nome della colonna**
  (contesto: `campo`, `column`, `old_value`, `new_value`). Le frasi dei due codici oggi aspettano lo **stato** («Il
  documento e' in stato %s: …»): si riscrivono col nome della colonna, o senza segnaposto se la frase regge da sola
  (da provare sul formattatore, prima del CSV).

### 10.2 ⛔ Chi legge davvero «colonna bloccata»: il buco del piano

Il §6.8 e il §7.6 portano la lettura del lucchetto in `script.fn_doc_colonna_modificabile`. Sul catalogo vivo quella
funzione ha **un** lettore, `script.fn_check_ordine_data_consegna_confermata`, e nessun drawer la usa.

I drawer di contratto, preventivo e offerta leggono `non_editable_fields` da `script.fn_available_actions_*`, che lo
costruisce con `script.fn_doc_testata_in_stato(tabella, stato, p_sempre)`: legge **solo il montaggio**, più una lista
`p_sempre` scritta a mano in ogni capability. Contratto e preventivo passano `p_sempre` vuota: tolte dal montaggio,
utility ed emittente **sparirebbero** da `non_editable_fields`, e il form le offrirebbe in bozza a un database che le
rifiuta. Il commento di `PreventiviDrawer.vue` (`handleSave`) conta proprio su questo.

Le liste `p_sempre` sono, in parte, **copie del registro** (regola del 2):

| Capability | `p_sempre` | Di LOCK_COLUMNS | Il resto |
| --- | --- | --- | --- |
| ordine | `billing_account_id`, `soggetto_ruolo_id` | tutte e due (righe accese, `E_ORD_CLIENTE_IMMUTABILE`) | — |
| offerta | `codice`, `uid`, `revisione_numero`, `revisione_padre_id`, `stato_doc_offerta_id`, quattro date | `codice`, `revisione_padre_id` | scritte dai verbi o dal database |
| DDT | `numero`, `sorgente_*`, `billing_account_id` se la bolla ha vincoli | nessuna (la riga di `numero` è spenta) | `numero`: lo protegge un altro guard; il cliente è condizionale |
| reso | `numero`, `sorgente_*`, `billing_account_id`, `emittente_fiscale_id` | nessuna (la riga di `numero` è spenta) | derivate: §10.4 |
| contratto, preventivo | vuota | — | — |

Fuori dalle liste resta un buco di oggi, già scritto al §6.4: il `numero` di contratto e preventivo è in LOCK_COLUMNS
e non arriva a `non_editable_fields`.

### 10.3 La forma: il lettore del montaggio legge anche il lucchetto (deciso da Tid, 2026-12-06)

* `script.fn_doc_testata_in_stato` aggiunge sempre a `non_modificabili` le colonne di `dbops.vw_non_editable_fields`
  della tabella (il lucchetto **vivo**, come vuole `automazione-db` §4.1), dopo `p_sempre` e senza doppioni.
  `script.fn_doc_colonna_modificabile` risponde `false` sulle stesse. Così form, capability e trigger leggono la stessa
  sede.
* Le voci di `p_sempre` che copiano una riga accesa del registro **si ritirano** nello stesso giro: tutta la lista
  dell'ordine, `codice` e `revisione_padre_id` dell'offerta. Restano a mano solo le colonne che il registro non
  conosce, ciascuna col suo perché nel COMMENT della capability.
* ✅ **Tid, 2026-12-06: il giro 3 si allarga a `fn_doc_testata_in_stato` e al ritiro delle copie.**

**Guide** (`scripts/guide_coinvolte.py --oggetti` sui due building block del lock, le due capability, la vista, le
capability di preventivo, contratto e offerta, 2026-12-06): `modello-documento-di-vendita` e `gestione-contratti`
**indietro** (la sede delle colonne ferme sempre); `automazione-db` §4.1 **coerente** (è la guida che il giro
applica); `gestione-preventivi`, `gestione-offerte-commerciali`, `generazione-cliente`, `gestione-degli-indirizzi`
**coerenti**; `gestione-ordini` (§«Capability», `non_editable_fields` con cliente e numero) e
`presidi-e-registri-del-debito` (il controllo (H), i codici vivi del registro) **coerenti**, aggiunte dalla
`/verifica-db` del 2026-12-06 (§10.11). Nessuna contraddetta. Orfano `script.fn_doc_testata_in_stato`: dopo il giro è il punto in cui il form
legge, entra nel «Vedi anche» di `modello-documento-di-vendita`.

Cambio di comportamento da dichiarare: `numero` di contratto e preventivo, `codice` e `revisione_radice_id`
dell'offerta, e ogni colonna in LOCK_COLUMNS di quelle testate, compaiono in `non_editable_fields` anche dove oggi
non ci sono.

### 10.4 La divergenza dell'emittente del reso: verificata, non c'è

La capability del reso dichiara `emittente_fiscale_id` e `billing_account_id` fermi anche in bozza; il montaggio
riapre l'emittente in bozza (`E_DOC_EMITTENTE_FUORI_BOZZA`). Sul catalogo (2026-12-06), il database li tiene fermi
lo stesso, con due guard di valore:

* `vendite.trgfn_resi_guard_cliente_ddt` (`z10`, ogni `INSERT` e ogni `UPDATE` che tocca cliente o sorgente, in
  qualunque stato): il billing account del reso è quello della bolla d'origine;
* `script.trgfn_doc_guard_emittente_ba` (`z10`): l'emittente è quello che il billing account risolve
  (`anagrafiche.fn_get_emittente_fiscale_pk`, dal collegamento del billing account, che non si sposta:
  `E_BA_COLLEGAMENTO_NON_SI_SPOSTA`).

Cliente fisso e emittente funzione del cliente: l'emittente del reso non cambia in nessuno stato, e la capability
dice il vero. In bozza un cambio riceve `E_DOC_EMITTENTE_BA_INCOERENTE` (una frase di valore), fuori bozza
`E_DOC_EMITTENTE_FUORI_BOZZA`. **Esito: coerente nel comportamento.** Le due voci della lista del reso non sono copie
del registro ma derivate da due regole: restano a mano, e il COMMENT della capability dice da quali guard vengono.

### 10.5 La grammatica `-`: che cosa comporta ritirarla

Dopo il giro nessun montaggio usa il `-`. Funzionalmente non cambia niente: è codice senza utenti. Ritirarla tocca:

* `script.fn_doc_lock_regola`: il ramo che valida il `-` (da solo, mai mescolato a degli stati) e la chiave
  `ferma_sempre`;
* `script.fn_doc_lock_colonna_bloccata`: la condizione `ferma_sempre`; la decisione torna «aperta in bozza o negli stati
  della terna»;
* i COMMENT di quelle due funzioni e di `vendite.trgfn_doc_testata_lock_fuori_bozza` (la rev 2026-10-18), la guida
  `modello-documento-di-vendita` («Alcune colonne della testata sono ferme sempre…»);
* i pgTAP: `script/test-doc-lock-montaggio-v1` (la grammatica) e `vendite/test-doc-emittente-utility-fermi-v1`, che
  passa a verificare il lucchetto; gli altri tre che citano i codici (`test-fornitura-documento-segue-cliente-v1`,
  `test-testata-dopo-emissione-v1`, `test-testata-dopo-emissione-rdb-v1`) si rileggono.

⛔ **La trappola.** Tolto il ramo e basta, un `-` rimasto in un montaggio (un ripristino, un changeSet scritto a mano)
si leggerebbe come uno **stato chiamato `-`**: la colonna sarebbe ferma fuori bozza e **aperta in bozza**. Una garanzia
che sparisce senza errore. Il ritiro deve far diventare il `-` un **montaggio sbagliato**
(`E_DOC_RIGHE_LOCK_MONTAGGIO`, come ogni argomento che la grammatica non conosce), e un pgTAP lo presidia.

→ **D-IM-10, il `-` si ritira nel giro 3**, come montaggio sbagliato, dopo che i tre montaggi l'hanno lasciato.
**Proposta: sì**: una forma senza utenti è una seconda strada per la stessa regola, e la sede ora è il registro.
Tid, 2026-12-06: «si può pensare a ritirarla». ✅ **Confermata da Tid, 2026-12-06.**

### 10.6 La richiesta al BE/FE del giro 3 (riscrive il §7.6)

* **`non_editable_fields`** delle capability di contratto, preventivo e offerta si allarga alle colonne del lucchetto
  (§10.3): il form le blocca da sé. Da censire chi la legge e se un campo che oggi si abilita smette di esserlo.
* **Il payload dell'errore** su `utility_id` ed `emittente_fiscale_id` delle tre testate: il contesto diventa quello di
  `script.trgfn_lock_columns` (`campo`, `column`, `old_value`, `new_value`), e l'argomento della frase è il nome della
  colonna, non lo stato. I codici restano.
* **Le policy degli errori**, rigenerate per le frasi nuove.
* **Il commento di `PreventiviDrawer.vue`** (`handleSave`): la fonte non è più il montaggio dei documenti.
* **La porta di manutenzione** (§7.5, §10.9): censisci chi conta su «non cambia nemmeno dalla manutenzione» per
  `utility_id` ed `emittente_fiscale_id` di preventivo, offerta e contratto (il lato DB è censito al §10.9).
* **`error_messages_fallback`**: le due frasi sono nuove e senza segnaposto (§10.10); il fallback del BE, se le
  ricopia, si riallinea.
* **`rifiuta_colonne_ferme`** (`services/_cliente_coppia_documento.py`): la frase la legge già da `ErrorPolicyRegistry`
  e non cambia forma; il catalogo BB citava il «ferma sempre» del montaggio ed è corretto dalla sessione DB
  (§10.10). Da verificare solo che il 400 sul campo resti identico con la frase nuova.

### 10.7 Il giro 4 (D-IM-4): stato

* Le funzioni miste sono **13**: le 8 del §6.1 e le 5 del §9.1. In più c'è il debito «guard di valore sotto la `a09`»
  (5 funzioni, una mista: `vendite.trgfn_ddt_righe_prelievi_guard`).
* Il §7.4 (per ogni funzione: quali `RETURN` anticipati diventano condizioni duplicate, e se ne esce un building block
  di stato) **non è scritto**: è il primo passo del giro, prima del codice. Dove dividere costa più di quel che vale,
  l'eccezione dichiarata si ripropone a Tid caso per caso.
* ⚠️ Fra le miste c'è `anagrafiche.trgfn_identita_digitali_guard_revoca`, e il lotto L6 di
  [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) tocca `identita_digitali` e non è ancora
  committato: il giro 4 parte dopo il commit di L5 e L6.

### 10.8 Il piano

- [x] 2026-12-06 L'analisi della ripartenza (§10.1 … §10.7); la divergenza del reso verificata (§10.4)
- [x] 2026-12-06 Il perimetro del giro 3 allargato a `fn_doc_testata_in_stato` e al ritiro delle copie (Tid)
- [x] 2026-12-06 D-IM-10 confermata (Tid); il range del giro 3: `20261206-27` … `-40`
- [x] 2026-12-06 La sezione «Garanzie ritirate» (§10.9): i lettori DB di utility ed emittente delle tre testate
- [x] 2026-12-06 Giro 3 scritto e provato sullo scratch (§10.10): il registro (la riga del preventivo riaccesa sulla
      sua chiave, le altre cinque nuove); i tre montaggi senza le colonne `-`; le frasi dei due codici;
      `fn_doc_testata_in_stato` e `fn_doc_colonna_modificabile` che leggono il lucchetto; le copie di `p_sempre`
      ritirate; il `-` ritirato (D-IM-10); i COMMENT; i pgTAP; le guide e le pagine manual; la richiesta al BE/FE
      (§10.6)
- [x] 2026-12-06 Giro 3: `/verifica-db` in una sessione nuova (§10.11): il `-36` per i COMMENT delle capability, due pagine manual, due guide coerenti in più
- [x] 2026-12-06 Giro 3: migrazione, runner, pgTAP sul runner, doc rigenerata (Tid), commit (§10.10)
- [x] 2026-12-06 D-IM-11 (Tid): il building block del lucchetto e le regole condizionali nella capability; l'analisi (§10.12)
- [x] 2026-12-06 D-IM-11-a (a), D-IM-11-b STABLE, D-IM-11-c (a), come proposto (Tid, §10.12.4)
- [x] 2026-12-06 Il via e il range del giro 3-bis (Tid): `20261206-49` … `-62`
- [x] 2026-12-06 Giro 3-bis scritto e provato sullo scratch (§10.14): `-49` … `-59`, il pgTAP nuovo, le guide e le pagine
- [x] 2026-12-06 Giro 3-bis: `/verifica-db` in una sessione nuova (§10.14.3)
- [x] 2026-12-06 Giro 3-bis: apply, pgTAP verdi sul runner, doc rigenerata (Tid)
- [x] 2026-12-06 Giro 3-bis: il commit, `0ef8fd7ed`
- [x] 2026-12-06 Q-IM-3B-1 (Tid): (a), il motivo suo per la colonna ferma dal lucchetto (§10.14.3)
- [x] 2026-12-06 Q-IM-3B-1 (a): scritta e provata sullo scratch, `20261207-01`, `-02`, col pgTAP (§10.15)
- [x] 2026-12-07 Q-IM-3B-1 (a): `/verifica-db` in una sessione nuova, nessun difetto (§10.15.3)
- [x] 2026-12-07 Q-IM-3B-1 (a): apply, pgTAP verdi sul runner, doc rigenerata (Tid, §10.15.4)
- [ ] Q-IM-3B-1 (a): il commit (Tid)
- [ ] Q-IM-3B-1 (a): la chiave al FE (`check_i18n_keys` rosso finché manca), l'utility al BE (§10.15.1)
- [ ] Giro 3-bis: la richiesta al BE/FE (§10.14.1)
- [x] 2026-12-06 Giro 3: la richiesta al BE/FE (§10.6), fatta dal team BE/FE (§10.13); committata (`63b4fbd48`, #374)
- [ ] Giro 4: prima il §7.4 per le 13 funzioni, poi il codice col suo via (dopo il commit di L5 e L6)
- [ ] L'archiviazione

### 10.9 Garanzie ritirate (2026-12-06)

Con D-IM-2-bis utility ed emittente di preventivo, offerta e contratto passano dal montaggio del lock di testata al
lucchetto di colonna. La regola per l'applicazione non cambia (non si cambiano, nemmeno in bozza), ma il lucchetto ha
una **porta di manutenzione** che il montaggio non aveva: `zeroerp.allow_lock_columns_override`, aperta solo dal
migratore con la GUC accesa, e registrata in `dbops.porte_manutenzione_passaggi`.

**La garanzia ritirata**: «utility ed emittente delle tre testate non cambiano mai, nemmeno dalla manutenzione».
Resta: «non cambiano per l'applicazione; dalla manutenzione cambiano solo dal migratore, e il passaggio resta scritto».

Il censimento dei lettori DB (`pg_depend`, corpi delle funzioni, pgTAP), con l'esito per ciascuno:

| Lettore | Conta sulla garanzia? | Perché |
| --- | --- | --- |
| Satelliti della utility (`contratti_utilities`, `offerte_commerciali_utilities`) | no | Il trigger `m50` `vendite.trgfn_doc_fornitura_segue_cliente` rifà la scheda a ogni cambio della coppia; fuori bozza il lock dei satelliti ferma il rifacimento (fail-closed) |
| `vendite.trgfn_doc_guard_listino_documento` | no | Rigiudica listino e documento a ogni cambio di utility o emittente |
| Lettori al momento (`fn_get_contratto_attivo`, `fn_contratto_sovrapposto`, gli addebiti maturati, le `list_*_da_pushare`, `fn_resolve_emittente_*`, `fn_riga_documento_emittente`) | no | Leggono il valore di oggi a ogni chiamata |
| Capability (`fn_available_actions_*`, `fn_doc_testata_in_stato`, `fn_doc_colonna_modificabile`) | no | Adeguate in questo giro: leggono il lucchetto vivo |
| Righe e componenti risolti con la utility al momento della scrittura (`fn_*_riga_componenti_init`, `fn_resolve_prezzo_listino_v2_esito`, `fn_check_riga_erogazione`) | **sì** | Una utility cambiata lascia le righe risolte con quella vecchia |
| Il numero già assegnato dal registro dell'emittente vecchio; `fn_ricalcola_riepilogo_iva_preventivo` | **sì** | Il numero resta del registro di prima; il riepilogo IVA non si ricalcola da sé |
| Documenti generati e revisioni che copiano i valori (`fn_push_offerta_a_contratto`, `fn_push_preventivo_a_ordine`, `fn_genera_pratica_da_preventivo`, `fn_genera_ordine_da_offerta`, `fn_crea_revisione_preventivo`, `fn_crea_revisione_offerta`) | **sì** | La copia resta col valore vecchio |

Fuori dal censimento, perché scrittori e non lettori: i costruttori dei pgTAP e `fn_provisiona_dati_di_sviluppo`.
Nessuna FK con `ON UPDATE CASCADE` porta le due colonne altrove.

**Esito**: chi conta sulla garanzia non si adegua; il limite si **dichiara sulla porta**: chi la apre su utility o
emittente di una delle tre testate corregge anche righe, numero, riepilogo IVA e documenti generati. Il changeSet
`20261206-35` lo segnala e rimanda qui. Il lato BE si censisce con la richiesta del §10.6.

⚠️ Debito minore, fuori dal giro: il COMMENT di `vendite.trgfn_doc_fornitura_segue_cliente` dice «la coppia si cambia
solo in bozza (lock di testata)». È ancora vero per `istanza_utility_id`; la utility non si cambia mai, e la ferma il
lucchetto. Si corregge al prossimo giro che ricrea la funzione.

### 10.10 Giro 3: fatto (2026-12-06, scritto e provato sullo scratch)

Range occupato `20261206-27` … `-40`; usati **`-27` … `-36`** (il `-36` dalla verifica, §10.11); `-37` … `-40`
restano riservati alle correzioni del giro.

| changeSet | Che cosa |
| --- | --- |
| `20_code/script/20261206-27` | `script.fn_doc_testata_in_stato` legge il lucchetto vivo: `non_modificabili` = `p_sempre`, poi il lucchetto per nome, poi il montaggio, senza doppioni. BEGIN ATOMIC |
| `20_code/script/20261206-28` | `script.fn_doc_colonna_modificabile` risponde false anche sulle colonne del lucchetto. BEGIN ATOMIC |
| `20_code/script/20261206-29` | `script.fn_available_actions_ordine` senza `c_non_edit_cliente` |
| `20_code/script/20261206-30` | `script.fn_available_actions_offerta`: `codice` e `revisione_padre_id` escono da `c_sempre_non_edit` |
| `20_code/vendite/20261206-31` | I tre trigger `a05` di preventivo, contratto e offerta rimontati senza le due terne `-` |
| `20_code/script/20261206-32` | `script.fn_doc_lock_regola`: il `-` fra gli stati è un montaggio sbagliato; via la chiave `ferma_sempre` |
| `20_code/script/20261206-33` | `script.fn_doc_lock_colonna_bloccata`: via il ramo «ferma sempre» |
| `20_code/vendite/20261206-34` | Il COMMENT di `vendite.trgfn_doc_testata_lock_fuori_bozza` |
| `90_end/20261206-35` | Il runner dei lock su `vendite`, con le preCondition sulle sei righe e sui due codici |

CSV: `dbops/automation_lock_columns.csv` (la riga `preventivi.emittente_fiscale_id` riaccesa sulla sua chiave col
codice dei documenti, cinque righe nuove); `config/codici_errore.csv` (le note dei due codici: li alza il lucchetto,
l'argomento è il nome della colonna); `config/messaggi_errore.csv` (le due frasi senza segnaposto).

⚠️ **Finestra dichiarata**: fra il `20_code` `-31` e il `90_end` `-35`, dentro la stessa migrazione, utility ed
emittente delle tre testate non sono ferme. Non c'è una scrittura applicativa in mezzo.

pgTAP: riscritto `vendite/test-doc-emittente-utility-fermi-v1` (21 test: la grammatica senza `-`, il lucchetto, le
capability senza copie, le frasi, il lucchetto che parla per primo anche col cambio di stato nello stesso UPDATE);
adeguati `script/test-doc-lock-montaggio-v1`, `vendite/test-testata-dopo-emissione-v1`,
`script/test-fn-available-actions-ordine-v1`, `vendite/test-esecutivi-ba-coppia-v1` (test 30 e 38), e il commento di
`vendite/test-fornitura-documento-segue-cliente-v1`.

**Prova** (`scripts/prova_changeset.py`, con la simulazione dei CSV): estratto eseguito per intero, catalogo identico
dopo il `ROLLBACK`. Verdi: fermi 21/21, testata-dopo-emissione 26/26, available-actions-ordine 10/10,
doc-lock-montaggio, esecutivi-ba-coppia 38/39 (il 39 è rosso per costruzione da owner, test di perimetro, rosso anche
prima); invariati verdi rdb, offerta, preventivo, fornitura, lock-columns-convergenza, immutabilita-parla-per-prima,
padri-esistenti, comment-al-presente, catalogo-messaggi, rls-viste, contratti-step23, ddt-causale, offerta-guard,
ordini-riepilogo, sorgente-testate, colonne-tecniche, riferimenti-morti. Cancelli puliti: comment_al_presente,
forme_changeset, sql_letterali, timestamp_senza_fuso, pgtap_testo_catalogo, ddl_su_trigger_automazione,
run_on_change, precondition_seed, v1_congelato.

Documentazione: guide `modello-documento-di-vendita` (ciò che non cambia mai non sta nel montaggio) e
`gestione-contratti` (§6.1); pagine manual di `fn_doc_lock_regola`, `fn_doc_lock_colonna_bloccata`,
`trgfn_doc_testata_lock_fuori_bozza`, `fn_doc_testata_in_stato`, `fn_doc_colonna_modificabile`,
`fn_available_actions_ordine`, `fn_available_actions_offerta`; una riga del catalogo BB backend
(`rifiuta_colonne_ferme`), indice rigenerato.

**L'ordine per Tid**: ~~`/verifica-db` in una sessione nuova~~ (fatta, §10.11) → ~~migrazione → runner dei lock (lo
fa già il `-35`) → pgTAP sul runner → doc rigenerata → commit~~ (fatti il 2026-12-06: i dieci changeSet `EXECUTED` su
dbdev, i tre `trg_*_a03_lock_columns_upd` bloccano le sei colonne) → la richiesta al BE/FE (§10.6).

### 10.11 La verifica del giro 3 (`/verifica-db`, sessione nuova, 2026-12-06)

Fatti letti sul catalogo di dbdev (`zeroerp_owner`, `READ ONLY`) e sullo scratch, 2026-12-06. `-27` … `-35` non
applicati su dbdev.

**Controllato e coerente**: i corpi di `-29`, `-30`, `-32`, `-33` confrontati con `pg_get_functiondef` vivo (cambiano
solo le righe dichiarate; volatilità, firma e sicurezza ripetute); i tre montaggi del `-31` confrontati con
`pg_get_triggerdef`: identici meno le sei terne `-`; numeri senza doppi; fra i file pushati cambiano solo i tre CSV
(caricatori `runOnChange`); i CSV con lo stesso numero di campi prima e dopo; nessuna colonna sta oggi sia nel
lucchetto sia in un montaggio delle sei testate (la frase di `modello-documento-di-vendita` regge); il pgTAP dei fermi
costruisce i suoi documenti e non itera sui dati.

**Corretto**:

* ⛔ **I COMMENT delle sei capability** (`fn_available_actions_{ordine, offerta, contratto, preventivo, reso, ddt}`)
  dicevano «`non_editable_fields` dal montaggio del lock di testata»: dal `-27` la lista viene anche dal lucchetto.
  Nuovo `20_code/script/20261206-36`, solo COMMENT, il resto del testo vivo invariato; quello del reso dice ora da quali
  guard vengono le due colonne passate a mano (§10.4 lo dava già per fatto), quello dell'ordine nomina il numero. Le
  testate di `-29` e `-30` («il COMMENT resta») rimandano al `-36`.
* **Le pagine manual** di `fn_available_actions_preventivo` (la fonte era «il montaggio», l'esempio in bozza senza
  `numero`) e `fn_available_actions_contratto` (in `DRAFT` `non_editable_fields` non è più vuoto), con la data.
* **Le note dei CSV** (`codici_errore`, `automation_lock_columns`): «D-IM-2-bis» scritto due volte nella stessa frase.
* Le guide `gestione-ordini` e `presidi-e-registri-del-debito`, trovate dallo script e assenti dal §10.3: coerenti.

**Prova** (`scripts/prova_changeset.py` `-27` … `-34`, `-36`, la SIMULAZIONE dei due CSV, `-35`): estratto eseguito per
intero, catalogo identico dopo il `ROLLBACK`. Verdi: fermi 21/21, testata-dopo-emissione 26/26, rdb 37/37,
available-actions-ordine v1 10/10 e v2 9/9, offerta 19/19, preventivo 8/8, pdf 5/5, doc-lock-montaggio 30/30,
ddt-read-side 17/17, sorgente-testate 20/20, contratti-step23 13/13, comment-al-presente 8/8, catalogo-messaggi 7/7,
lock-columns-convergenza 30/30, immutabilita-parla-per-prima 9/9; esecutivi-ba-coppia 38/39 (il 39 è rosso per
costruzione da owner). `pre-commit` sui file del perimetro: pulito.

**Debito dichiarato, fuori dal giro** (non si ricrea una capability per un commento):

* i commenti **nel corpo** di `fn_available_actions_{contratto, preventivo, reso, ddt}` dicono ancora «letta dal
  montaggio del lock di testata»; quello del preventivo «comprese quelle ferme sempre (rev 2026-10-18)». Si correggono
  al prossimo giro che ricrea ciascuna funzione, come il COMMENT di `vendite.trgfn_doc_fornitura_segue_cliente` (§10.9).

**Per Tid** (non corretto, aspetta una decisione):

* **Regola del 2.** «Le colonne del lucchetto vivo di una tabella» è scritto due volte nel giro, in due forme (`-27`
  con una CTE su `pg_class`/`pg_namespace`, `-28` con un join), e una terza in `dbops.fn_non_editable_fields`, per
  schema e nome. È un filtro su una vista, non una regola: proposta **lasciarlo**, salvo che Tid voglia un building
  block (`dbops.fn_lucchetto_colonne(regclass)`), che sarebbe un oggetto nuovo.
* **Le regole condizionali** (`dbops.lock_columns_conditional`, lette da `dbops.fn_non_editable_fields`) non arrivano
  a `fn_doc_testata_in_stato`, che non riceve l'id della riga: una regola condizionale su una testata di vendita
  resterebbe fuori da `non_editable_fields`. Oggi non ce ne sono su `vendite` (fatto datato, 2026-12-06, non un
  motivo); era così anche prima del giro. Chiuderlo cambia la firma: decide Tid se e quando.
  → **Decise da Tid lo stesso giorno, tutte e due: D-IM-11, §10.12.**

### 10.12 D-IM-11: il building block del lucchetto e le regole condizionali (analisi, 2026-12-06)

✅ **Tid, 2026-12-06**: «il filtro "colonne del lucchetto di una tabella": fare BB»; «le regole condizionali: chiudere
il buco; se serve un parametro in più nella firma si aggiunge sempre alla fine, come descritto nelle linee guida SQL»
(§5f). Analisi sul catalogo di dbdev (`READ ONLY`), nessuno sviluppo: aspetta il via e il range.

#### 10.12.1 Che cosa c'è (fatti letti il 2026-12-06)

| Oggetto | Fatto | Che cosa vuol dire |
| --- | --- | --- |
| `dbops.fn_non_editable_fields(text, text, text)` | plpgsql, **VOLATILE**; lucchetto vivo (`vw_non_editable_fields`) **più** le regole condizionali attive di `dbops.lock_columns_conditional` valutate sulla riga (`EXECUTE … USING p_record_id`); array ordinato senza doppioni | È già la regola intera, ma per schema e nome. La chiamano il BE (`core/db/lock_columns_repository.py`, `ui/db/ui_admin_repository.py` con `id::text`) e 7 pgTAP. **La firma non si tocca** |
| `lock_columns_conditional.condition_expr` | 15 regole, su `anagrafiche.soggetti` e `catalogo.articoli`; `$1` è l'`id` della riga come testo, il cast lo scrive l'espressione (`$1::uuid`) | Una regola su una testata di vendita scriverebbe `$1::bigint`: la chiave passa come testo, senza cambiare il registro |
| I predicati delle regole | tutti **STABLE** (`fn_articolo_usato`, `fn_soggetto_id_fiscale_bloccato`, …) | Il motore può essere STABLE: dentro una funzione non volatile PostgreSQL rifiuta da sé un `INSERT`/`UPDATE`/`DELETE` eseguito da un'espressione (presidio gratuito) |
| `script.fn_doc_testata_in_stato(regclass, text, jsonb DEFAULT '[]')` (dopo il `-27`) | BEGIN ATOMIC, STABLE; nessuna riga | 6 chiamanti, le capability `fn_available_actions_{ordine, offerta, contratto, preventivo, reso, ddt}`, plpgsql: tutte hanno l'id del documento |
| `script.fn_doc_colonna_modificabile(regclass, name, text)` (dopo il `-28`) | BEGIN ATOMIC, STABLE; nessuna riga | Un chiamante, `script.fn_check_ordine_data_consegna_confermata`, che chiede di **tutte** le righe di un ordine (una domanda sullo stato, senza una riga), e 5 pgTAP che chiedono la matrice per stato |
| `catalogo.trgfn_uom_guard_storia` | nomina `vw_non_editable_fields` in un commento, non la legge | Non è una copia |

#### 10.12.2 La forma proposta

* **Il building block**: `dbops.fn_lucchetto_colonne(p_tabella regclass, p_id text)` → `text[]` ordinato e senza
  doppioni: le colonne del lucchetto vivo della tabella, più quelle delle regole condizionali attive che valgono per la
  riga `p_id`. plpgsql (serve `EXECUTE`), **STABLE**, INVOKER. È il corpo di oggi di `dbops.fn_non_editable_fields`,
  con la tabella per `regclass` (il filtro per tabella scritto una volta).
* **`dbops.fn_non_editable_fields(text, text, text)`** resta con la sua firma (BE) e diventa l'adattatore:
  `to_regclass(format('%I.%I', p_schema, p_table))`; tabella che non esiste → array vuoto, come oggi. La copia del
  corpo si ritira nello stesso giro (regola del 2). Passa da VOLATILE a STABLE (D-IM-11-b).
* **`script.fn_doc_colonna_modificabile`** + `p_id text`, **in coda e senza DEFAULT** (§5f: il comportamento di prima,
  ignorare le regole condizionali, è il difetto). `DROP` + `CREATE`. Legge il building block. I chiamanti si adeguano
  tutti: `fn_check_ordine_data_consegna_confermata` passa `NULL` (domanda sullo stato), i 5 pgTAP pure.
* **`script.fn_doc_testata_in_stato`** + `p_id text` in coda. ⚠️ Qui il DEFAULT è **obbligato dalla sintassi**: dopo
  `p_sempre jsonb DEFAULT '[]'` PostgreSQL non accetta un parametro senza default. Si dichiara `DEFAULT NULL`, e le sei
  capability lo passano **sempre** (l'id del documento). `DROP` + `CREATE`.
* Le due funzioni della testata restano BEGIN ATOMIC e STABLE: chiamano un building block STABLE (`pg_depend` lo vede).

#### 10.12.3 Che cosa tocca (per il range)

Il building block; `dbops.fn_non_editable_fields`; le due funzioni della testata (`DROP` + `CREATE`);
`fn_check_ordine_data_consegna_confermata`; le **sei** capability (passano l'id). Ricreare contratto, preventivo, reso
e DDT chiude anche il debito dei commenti nel corpo (§10.11). Circa **11 changeSet**: più dei 4 liberi del range
(`-37` … `-40`).

pgTAP: un test nuovo che **costruisce** una regola condizionale su una testata di vendita (riga del registro nella
transazione, predicato su `$1::bigint`) e vede la colonna in `non_editable_fields` per il documento che la soddisfa e
non per l'altro; i 5 pgTAP che chiamano `fn_doc_colonna_modificabile` per posizione; i presidi di
`fn_non_editable_fields` (`dbops/test-fn-non-editable-fields-conditional`, `dbops/test-non-editable-fields-dal-lock-vivo-v1`)
restano invariati e diventano la prova dell'adattatore.

#### 10.12.4 Le decisioni prima del codice

✅ **Tid, 2026-12-06: D-IM-11-a (a), D-IM-11-b STABLE, D-IM-11-c (a), come proposto.**

* **D-IM-11-a, quando.** (a) Il giro 3 si applica com'è, verificato e verde, e il giro 3-bis segue con un range
  nuovo; (b) si rifà il giro 3 prima dell'apply: il building block deve nascere **prima** del `-27` e del `-28`
  (BEGIN ATOMIC), quindi i due file si rinumerano, e i numeri liberi non bastano. **Proposta: (a)**: non si
  riapre un lavoro verificato; il costo è ricreare una volta di più due funzioni piccole. ✅ **Decisa (a)**: il
  giro 3-bis parte dopo l'apply e il commit del giro 3, con un range suo.
* **D-IM-11-b, volatilità.** Il building block e l'adattatore **STABLE** (proposta: i predicati di oggi lo sono, e una
  scrittura dentro un'espressione la rifiuta PostgreSQL) oppure VOLATILE come oggi, e allora anche le due funzioni
  della testata e le capability diventano VOLATILE. **Proposta: STABLE**, con la regola nel COMMENT del registro
  («una `condition_expr` legge e non scrive»). ✅ **Decisa: STABLE**, il building block e l'adattatore; le due
  funzioni della testata e le capability restano STABLE.
* **D-IM-11-c, la domanda senza riga** (`p_id` NULL: il chiamante dell'ordine, le matrici dei pgTAP, e il DEFAULT
  forzato di `fn_doc_testata_in_stato`). Una regola condizionale senza riga non ha risposta. (a) **conta come
  bloccata** (il form spegne la colonna; il database potrebbe accettarla: l'errore va dalla parte sicura); (b) non
  conta (il comportamento di oggi, il difetto); (c) errore se la tabella ha regole condizionali attive su quella
  colonna. **Proposta: (a)**. Oggi su `vendite` non ci sono regole condizionali: niente cambia per i chiamanti
  attuali (fatto datato, non un motivo). ✅ **Decisa (a)**: senza riga, una regola condizionale attiva sulla colonna
  la conta come bloccata; un pgTAP lo costruisce (la regola nella transazione, `p_id` NULL).

#### 10.12.5 Per il team BE/FE (da consolidare dopo il giro)

Nessuna firma che il BE chiama cambia: `dbops.fn_non_editable_fields(text, text, text)` resta, e
`fn_doc_testata_in_stato` / `fn_doc_colonna_modificabile` non le chiama il BE (cercato in `backend/`, 2026-12-06). Da
dire: se D-IM-11-b passa a STABLE, la volatilità di `fn_non_editable_fields` cambia (nessun effetto sulle chiamate);
le capability dei documenti cominciano a rispettare le regole condizionali, quando ce ne saranno.

### 10.13 La richiesta del giro 3 (team BE/FE, `dev/backend-tid`, 2026-12-06)

Fatta sul giro 3 committato e applicato (`5ef77d3a7`), punto per punto del §10.6. Nessun cambio di comportamento
lato BE/FE: solo le policy rigenerate e i commenti che nominavano la sede vecchia.

| Punto del §10.6 | Esito |
| --- | --- |
| `non_editable_fields` più larghe | **Nessun campo del form cambia stato.** Le colonne che entrano nuove (`numero` di contratto e preventivo, `revisione_radice_id` dell'offerta; `codice` e `revisione_padre_id` c'erano già da `p_sempre`) non sono in nessun form: né in `CAMPI_FORM_TESTATA_{PREVENTIVO, CONTRATTO, OFFERTA}`, né nei `isLocked`/`testata.bloccato` dei tre drawer. Utility ed emittente c'erano già (prima dal `-` del montaggio). Lettori censiti: `useEntityCapabilities`, `useTestataDocumento` (`modificabile` conta solo i campi del form), `PreventiviDrawer` (`nonEditableFields`, il cambio di cliente su `billing_account_id`), `OffertaDrawer`, `ContrattoDrawer` (`isLocked`) |
| Il payload dell'errore | Nessun lettore: il BE non legge il contesto dei due codici (né `stato` né `colonna`). In modifica non arrivano mai al DB: li ferma prima `rifiuta_colonne_ferme` |
| Le policy | Rigenerate (`genera_error_policies`): cambiano solo le note dei due codici; le classi restano `CONFLITTO_STATO` |
| Il commento di `PreventiviDrawer.vue` | Corretto, insieme a quelli che dicevano «lock del DB "ferma sempre"»: `_cliente_coppia_documento.py`, `preventivi_service.py`, `offerte_service.py`, `OffertaDrawer.vue` (due), e l'intestazione di `useTestataDocumento.js` (la capability porta il lock di testata **e** il lucchetto) |
| La porta di manutenzione | **Nessun lettore BE/FE ne dipende**: nessuno apre `zeroerp.allow_lock_columns_override` né `porte_manutenzione_passaggi`; il BE legge utility ed emittente al momento e non li scrive mai in modifica |
| `error_messages_fallback` | Già allineato: le due frasi coincidono con `messaggi_errore.csv` |
| `rifiuta_colonne_ferme` | Il 400 sul campo resta identico con la frase nuova (`test_contratto_cliente_e_fornitura_db`, DB vero; `test_preventivi_service`). La riga del catalogo BB era già corretta (§10.10) |
| Le API (verifica del 2026-12-06) | Gli schemi OpenAPI delle tre PATCH si generano dalle whitelist del service (`schema_da_contratto`): già allineati, senza `utility_id`, `emittente_fiscale_id`, `numero`. **Indietro erano le pagine manual** e sono corrette: `api_offerte.md` dava ancora `utility_id` ed `emittente_fiscale_id` fra i campi **modificabili** della PATCH (falso dal 2026-10-19, R-BE-9) e ometteva i canoni; l'esempio di `non_editable_fields` era scritto a mano e non coincideva col DB (ora è quello che restituisce `fn_doc_testata_in_stato` in bozza, letto il 2026-12-06). `api_preventivi.md` diceva «`utility_id` sempre incluso», `api_contratti.md` attribuiva `non_editable_fields` al solo lock di testata e ometteva i canoni dalle chiavi della PATCH e della creazione; `offerte_service.md` non nominava il lucchetto. Con loro i commenti di `contratti_service.py`, `offerte_service.py`, `preventivi_service.py` (l'aggiorna testata) e `views_offerte.py` |

**Test** (sul blocco): `apps.vendite.tests.db.test_contratto_cliente_e_fornitura_db`, `services.test_preventivi_service`,
`test_offerte_service`, `test_contratti_service`: 371 verdi, 1 saltato. Vitest `useTestataDocumento.spec`,
`OffertaDrawer.spec`: 11 verdi. `PreventiviDrawer.spec` (nuovo, 2026-12-06, 4 verdi): i campi fermi della capability arrivano al form, la PATCH non porta utility, emittente né numero, capability vuota = form chiuso e Salva spento, il contesto pratica si somma ai campi del DB; ognuno provato rosso rompendo il drawer.

**Guide**: nessuna toccata; il comportamento applicativo non cambia, e le guide del §10.3 le ha già allineate la sessione
DB. Nessuna guida cita più il «ferma sempre».

**Da committare**: ⚠️ superato il 2026-12-06, il passo è committato (`63b4fbd48`, #374). Erano i file di `backend/` e `frontend/` (commenti e policy generate) e le quattro pagine manual di `docs/it/backend/vendite/manual/` (`api_offerte`, `api_preventivi`, `api_contratti`, `offerte_service`), e il nuovo `PreventiviDrawer.spec.js`, su `dev/backend-tid`.

### 10.14 Giro 3-bis: fatto (sessione DB, 2026-12-06, scritto e provato sullo scratch)

Via e range di Tid il 2026-12-06: **`20261206-49` … `-62`**. Usati **`-49` … `-59`**; `-60` … `-62` restano per le
correzioni del giro.

| changeSet | Che cosa |
| --- | --- |
| `20_code/dbops/20261206-49` | Nasce `dbops.fn_lucchetto_colonne(regclass, text)`: il corpo di `fn_non_editable_fields` con la tabella per `regclass`; senza riga una regola condizionale accesa conta come bloccata (D-IM-11-c (a)). plpgsql, STABLE, INVOKER, GRANT all'app. Riscrive i COMMENT del registro e di `condition_expr` (il lettore è cambiato) |
| `20_code/dbops/20261206-50` | `dbops.fn_non_editable_fields(text, text, text)` diventa l'adattatore: `to_regclass` + il building block. BEGIN ATOMIC, STABLE (era VOLATILE). La copia del corpo si ritira |
| `20_code/script/20261206-51` | `script.fn_doc_colonna_modificabile` + `p_id text` in coda, **senza default** (§5f). DROP + CREATE, COMMENT e GRANT ripetuti |
| `20_code/script/20261206-52` | `script.fn_check_ordine_data_consegna_confermata` passa `NULL`: la domanda è su tutte le righe dell'ordine |
| `20_code/script/20261206-53` | `script.fn_doc_testata_in_stato` + `p_id text DEFAULT NULL` in coda (il default lo obbliga la sintassi); la CTE `tabella` si ritira. DROP + CREATE |
| `20_code/script/20261206-54` … `-59` | Le sei capability (ordine, offerta, contratto, preventivo, reso, DDT) passano l'id del documento; il COMMENT dice da dove vengono le colonne ferme. Chiuso il debito dei commenti nel corpo del §10.11 (contratto, preventivo, reso, DDT) |

**Firme e `%TYPE`** (richiamo di Tid, 2026-12-06): ancorati `p_schema` e `p_table` dell'adattatore alle colonne del
registro (restano `text`: la firma del BE non cambia), l'elenco nel `DECLARE` del building block
(`column_name%TYPE[]`), le firme di `DROP`/`COMMENT`/`GRANT` di `fn_doc_colonna_modificabile`
(`pg_attribute.attname%TYPE`) e dei COMMENT delle capability (`<testata>.id%TYPE`). Nudi, col perché accanto: le
chiavi polimorfe (`p_id`, `p_record_id`), lo stato polimorfo, `p_sempre`, e il risultato `text[]`. **`%TYPE[]` non
si scrive in `RETURNS`** (errore di sintassi, provato sullo scratch il 2026-12-06), mentre nel `DECLARE` funziona.

**⚠️ Scostamento dal §10.12, sulla premessa di D-IM-11-b.** Il §10.12.1 diceva che dentro una funzione non volatile
«PostgreSQL rifiuta da sé un `INSERT`/`UPDATE`/`DELETE` eseguito da un'espressione». È **falso** per una funzione
VOLATILE chiamata dall'espressione: provato sullo scratch il 2026-12-06 (un motore STABLE che esegue
`SELECT (pgtap_prova.scrive($1))` scrive la riga). La decisione resta (STABLE: i predicati leggono e basta); cambia il
presidio. Al posto del «presidio gratuito» c'è un pgTAP sul registro: nessuna regola accesa chiama una funzione
VOLATILE, e il test costruisce la regola che lo fa scattare. I COMMENT e le pagine dicono la regola senza la premessa
falsa.

**Garanzie ritirate**: nessuna. Cambia un solo caso: `fn_non_editable_fields` con l'id `NULL` contava come bloccate
solo le regole vere con `$1` nullo, ora le conta tutte (D-IM-11-c (a)). Il BE non la chiama così (senza record legge
la vista statica, `list_non_editable`); nessun pgTAP la chiama così (censimento §5f, 2026-12-06).

**pgTAP**: nuovo `dbops/test-lucchetto-colonne-v1` (17 test: firme, volatilità, `pg_depend` dei tre lettori, la copia
del filtro ritirata, la riga che soddisfa la regola, l'altra, senza riga, la regola spenta, l'adattatore, una regola
condizionale costruita su `vendite.contratti.codice_cig` vista dalla testata e dalla capability per colonna, le sei
capability che passano l'id, il presidio delle funzioni volatili con la sua mutazione). Adeguati, per la firma nuova:
`vendite/test-testata-dopo-emissione-v1` (la prova col preventivo passa la sua riga), `script/test-doc-lock-montaggio-v1`,
`vendite/test-contratti-step23-v1`, `vendite/test-doc-emittente-utility-fermi-v1`.

**Prova** (`scripts/prova_changeset.py` `-49` … `-59`, scratch `zeroerp_ruoli`, 2026-12-06): estratto eseguito per
intero, catalogo identico dopo il `ROLLBACK`. Il test nuovo 17/17. Altri 31 verdi con l'estratto; i tre rossi
identici prima e dopo sono test di perimetro rossi da owner per costruzione (`articolo-usato-struttura` 17,
`ddt-reason-catch-all` 16, `esecutivi-ba-coppia` 39). Verdi, fra gli altri: fermi 21/21, testata-dopo-emissione
26/26, rdb 37/37, doc-lock-montaggio 30/30, contratti-step23 13/13, i due presidi di `fn_non_editable_fields`,
soggetti-id-fiscale, distinta e articolo, available-actions (ordine v1 e v2, offerta, preventivo, pdf, DDT,
requires-righe), comment-al-presente, corpo-funzione-senza-commenti, riferimenti-morti, rls-viste,
lock-columns-convergenza, immutabilita-parla-per-prima. `pre-commit` sui file del giro: pulito.

**Guide** (`scripts/guide_coinvolte.py` sui file del giro, 2026-12-06): `automazione-db` (§4.1: il lucchetto di una
riga in una sede sola) e `modello-documento-di-vendita` (le due funzioni della testata leggono il lucchetto del
documento, regole condizionali comprese): **guida indietro**, aggiornate in questo giro. Le altre guide trovate
(`gestione-*`, `fatturazione`, …) nominano `non_editable_fields` solo come chiave della capability, o gli oggetti che i
corpi toccano e il giro non cambia: **coerenti**. La nota `_identificativo-fiscale`: coerente (il form passa ancora da
`fn_non_editable_fields`).

**Pagine manual**: nuova `dbops/manual/fn_lucchetto_colonne` (la regola, da `fn_non_editable_fields`, che ora rimanda);
`lock_columns_conditional`, `vw_non_editable_fields`, `fn_doc_testata_in_stato`, `fn_doc_colonna_modificabile`,
`fn_check_ordine_data_consegna_confermata` e le sei `fn_available_actions_*`.

#### 10.14.1 La richiesta al team BE/FE (consolida il §10.12.5)

Nessuna firma che il BE chiama cambia; nessun cambio di comportamento atteso. Da fare:

1. **Censisci i lettori di `non_editable_fields` delle sei capability** (ordine, offerta, contratto, preventivo, reso,
   DDT) che contano su «l'elenco dipende solo dallo stato e dal tipo di documento». Da questo giro dipende anche dal
   documento: una regola condizionale di `dbops.lock_columns_conditional` su una testata di vendita la ferma solo
   sul documento per cui vale. Oggi su `vendite` non ce ne sono (fatto datato, 2026-12-06): l'elenco di oggi non
   cambia. Già noti dal §10.13: `useEntityCapabilities`, `useTestataDocumento`, i tre drawer.
2. **`dbops.fn_non_editable_fields`** passa da VOLATILE a STABLE e con `p_record_id` `NULL` conta come bloccate le
   colonne delle regole condizionali accese. Verifica che nessuna chiamata passi `NULL` (oggi
   `list_non_editable_for_record` passa sempre `str(record_id)`); se qualcuno ne dipende, lo dice.
3. Le pagine e le voci del catalogo BB che descrivono `fn_non_editable_fields` (`api_ui_admin_personalizzazioni`,
   `compute_non_editable_fields`) restano vere: se le tocchi, la sede della regola è `dbops.fn_lucchetto_colonne`.

#### 10.14.2 Per Tid: l'ordine

`/verifica-db` in una sessione nuova → migrazione → pgTAP sul runner (il test nuovo è `pgtap-runner: owner`) → doc
rigenerata → commit → la richiesta §10.14.1 al BE/FE.

✅ 2026-12-06 (Tid): verifica fatta (§10.14.3); `-49` … `-59` applicati su dbdev (`databasechangelog`), pgTAP verdi sul
runner, doc auto-generata rigenerata. Resta il commit.

#### 10.14.3 La verifica (`/verifica-db`, sessione nuova, 2026-12-06)

**Meccanica**: nessun numero doppio; nome, `id` e `logicalFilePath` allineati; nessun changelog pushato modificato;
nessuno dei `-49` … `-59` applicato su dbdev. I sei corpi delle capability sono il vivo di dbdev più la sola chiamata
e il suo commento; proprietà fuori dal corpo ripetute (`STABLE`, il `plan_cache_mode` del DDT); COMMENT cambiati in
una frase sola, al presente. I `rollback` del `-49` … `-53` sono identici al vivo (corpi e COMMENT). Nessun
dipendente in `pg_depend` delle tre firme che cambiano; i chiamanti nel database sono le sei capability e la check
della promessa di consegna; nel BE `fn_non_editable_fields` per schema e nome, invariata. Le condition_expr vive
chiamano solo funzioni STABLE, tutte con lo schema.

**Corretto**: il presidio delle funzioni volatili (test 16-17 di `dbops/test-lucchetto-colonne-v1`) cercava un nome
senza schema solo in `pg_catalog`: una regola `fn_x($1)` risolta dal `search_path` passava. Ora un nome senza schema
si cerca in ogni schema, e la mutazione del 17 prova i due casi. Il limite è dichiarato nel test e nelle pagine
`fn_lucchetto_colonne` e `lock_columns_conditional`: il presidio vede le chiamate dirette, non una STABLE che chiama
una VOLATILE.

**Prova** (`scripts/prova_changeset.py` `-49` … `-59`, scratch, 2026-12-06): estratto per intero, catalogo identico
dopo il `ROLLBACK`; `test-lucchetto-colonne-v1` 17/17 (dopo la correzione), `test-doc-lock-montaggio-v1` 30/30,
`test-contratti-step23-v1` 13/13, `test-doc-emittente-utility-fermi-v1` 21/21, `test-testata-dopo-emissione-v1`
26/26.

**Guide** (`scripts/guide_coinvolte.py` sui file del giro): esiti del §10.14 confermati. `automazione-db` e
`modello-documento-di-vendita` aggiornate con la data; `gestione-contratti`, `gestione-ordini`, `gestione-ddt`,
`architettura-permessi-e-autorizzazioni`, `gestione-degli-indirizzi` nominano il lucchetto o `non_editable_fields`
senza dire da dove venga: coerenti. Nota `_identificativo-fiscale`: coerente.

**Q-IM-3B-1 — il motivo della promessa di consegna quando la ferma il lucchetto.**
`script.fn_check_ordine_data_consegna_confermata` risponde «lo stato non lo ammette» (`STATO_NON_AMMETTE`,
`E_RIGA_DOC_NON_BOZZA`) ogni volta che `fn_doc_colonna_modificabile` dice no. Dal `20261206-28` il no può venire anche
dal lucchetto vivo di `vendite.ordini_righe`, e da questo giro anche da una regola condizionale accesa sulla colonna,
che con p_id `NULL` conta sempre come ferma: in quei due casi il motivo nomina lo stato, e lo stato non c'entra. Oggi
nessuno dei due rami ha righe (fatto datato, 2026-12-06); il modello li ammette. Proposta: (a) la check distingue il
lucchetto dal montaggio (chiede prima `dbops.fn_lucchetto_colonne` con `NULL`, poi il montaggio) e dà un motivo suo
alla colonna ferma sempre, con la `reason_key` nuova come richiesta al FE; (b) si lascia, dichiarandolo nel COMMENT.
Non è del giro 3-bis: un changeSet nuovo (dal range, `-60` … `-62`) se (a).

✅ **Decisa (a), Tid, 2026-12-06.** Si costruisce in una sessione DB nuova, dopo o insieme all'apply del giro 3-bis (il
`-52` che riscrive la check è nel giro: il changeSet nuovo parte dal suo corpo). Da fare in quella sessione: la frase
e il codice del motivo nel catalogo, la `reason_key` nuova come richiesta al FE col percorso intero, un pgTAP che
costruisce la regola condizionale accesa su `vendite.ordini_righe.data_consegna_confermata` e chiede il motivo.

### 10.15 Q-IM-3B-1 (a): fatto (sessione DB, 2026-12-06, scritto e provato sullo scratch)

Via di Tid il 2026-12-06: si parte da **`20261207-01`** (i numeri `-60` … `-62` del 06 li ha presi il lotto L8
dell'area clienti). Usati **`20261207-01`**, **`-02`**.

**Il secondo difetto, trovato costruendo.** La check per riga
(`script.fn_check_ordine_riga_data_consegna_confermata`) prende i motivi dello stato dalla check d'ordine, e il guard
`vendite.trgfn_ordini_righe_guard_data_consegna_spedita` ne solleva il primo. Dal `20261206-52` la check d'ordine
chiedeva il lucchetto **senza riga**, dove una regola condizionale accesa conta come ferma (D-IM-11-c (a)): una
regola accesa sulla data per **una** riga avrebbe fatto rifiutare la data su ogni riga di ogni ordine, bozza
compresa, col motivo dello stato. Oggi nessuna regola sta su `vendite.ordini_righe` (fatto datato, 2026-12-06); il
modello lo ammette. D-IM-11-c (a) resta giusta per le domande che non hanno una riga; il guard una riga ce l'ha, e
ora la passa. La correzione sta nello stesso giro di Q-IM-3B-1, perché tocca lo stesso punto.

| changeSet | Che cosa |
| --- | --- |
| `20_code/script/20261207-01` | `script.fn_check_ordine_data_consegna_confermata` + `p_ordine_riga_id` in coda, `DEFAULT NULL` (§5f: NULL è la domanda sull'ordine intero, quella della capability, che non cambia). Il lucchetto si chiede **prima** dello stato, con `dbops.fn_lucchetto_colonne` sulla riga se c'è: motivo `COLONNA_FERMA`, codice `E_COLONNA_NON_MODIFICABILE` (già a catalogo, `CONFLITTO_STATO`, frase «Colonna non modificabile: %s», valori il nome della colonna), `reason_key` nuova `vendite.ordini.data_consegna_confermata_reason.colonna_ferma`. Dopo, `fn_doc_colonna_modificabile` dice no solo per il montaggio: `STATO_NON_AMMETTE` torna vero. DROP + CREATE, COMMENT al presente, GRANT |
| `20_code/script/20261207-02` | `script.fn_check_ordine_riga_data_consegna_confermata` passa la sua riga alla check d'ordine. COMMENT della check e del guard riscritti al presente: il guard solleva anche `E_COLONNA_NON_MODIFICABILE`, ed è lì che una regola condizionale sulla data diventa un rifiuto |

**Nessun codice nuovo.** `E_COLONNA_NON_MODIFICABILE` è il codice generico della colonna congelata (lo sollevano
cinque guard e due lock di colonna); la sua nota in `codici_errore.csv` nomina solo i guard di anagrafiche, config e
pratiche: non è un elenco, e non si tocca.

**pgTAP**: `vendite/test-data-consegna-confermata-riga-spedita-v1`, sezione E (24-28), plan 23 → 28. Costruisce una
regola condizionale accesa sulla data che vale per la riga 1 di due ordini (uno CONFERMATO, uno in DRAFT): la check
della riga 1 dà `COLONNA_FERMA` e la riga 2 nessun motivo, la vista uguale (24); i valori quanti ne chiede la frase
(25); ⭐ il guard rifiuta la riga 1 col codice del lucchetto e lascia passare la 2 (26, la mutazione che morde: senza
la riga si fermano tutte e due); l'ordine intero e la capability dicono `COLONNA_FERMA`, non lo stato (27); in DRAFT
il lucchetto parla lo stesso (28). Il registro accetta l'`INSERT` dal ruolo applicativo, quindi il test resta da app.

**Prova** (`scripts/prova_changeset.py` `20261207-01`, `-02`, scratch, 2026-12-06): estratto per intero, catalogo
identico dopo il `ROLLBACK`. `test-data-consegna-confermata-riga-spedita-v1` 28/28 con l'estratto, 23 ok e 5 rossi
senza (i cinque nuovi: il caso morde). Verdi con l'estratto: `test-doc-lock-montaggio-v1` 30/30,
`test-ordine-onere-evasione-v1` 30/30, `test-rubinetto-primo-motivo-v1` 7/7, `test-lucchetto-colonne-v1` 17/17,
`test-fn-available-actions-ordine-v1` 10/10 e `-v2` 9/9, `test-vw-righe-dettaglio-sorgente-lista-v1` 9/9,
`test-vw-resi-righe-dettaglio-v1` 6/6, `test-comment-al-presente-v1` 8/8, `test-corpo-funzione-senza-commenti-v1`
15/15, `test-riferimenti-morti-v1` 12/12, `test-immutabilita-parla-per-prima-v1` 9/9. Guardrail delle forme, dei
COMMENT al presente e di `runOnChange`: puliti.

**Guide** (`scripts/guide_coinvolte.py` sui due changeSet): `gestione-ordini` nomina la data e la capability senza i
motivi: coerente. `automazione-db` (§4.1, il lucchetto in una sede sola e il rifiuto al guard della tabella) e
`modello-documento-di-vendita`: coerenti, la check legge la sede unica. `Messaggi-di-Errore-e-Generazione-Log` (il
primo motivo sollevato): coerente. Le altre (`fatturazione`, `gestione-commesse`, `gestione-preventivi`, …) toccano
solo oggetti che il giro non cambia: coerenti. Nota `_identificativo-fiscale`: coerente.

**Pagine manual**: `script/manual/fn_check_ordine_data_consegna_confermata` (riscritta: con la riga e senza, i due
motivi), `vendite/manual/vw_ordini_righe_dettaglio` (i motivi di `data_consegna_confermata_blocco`).

**Garanzie ritirate**: nessuna. Il guard rifiuta di più solo dove una regola condizionale vale per la riga.

**Da segnalare, non di questo giro.** Il COMMENT di `dbops.lock_columns_conditional` dice «si scrive solo da
migrazione», ma `zeroerp_app` ha `INSERT`, `UPDATE`, `DELETE` sul registro, senza trigger né RLS (dbdev, 2026-12-06):
un'applicazione può accendere o spegnere un lucchetto. Da decidere se la postura si stringe (§11.8, il loop dei
grant) o se il COMMENT dice il falso.

#### 10.15.1 La richiesta al team BE/FE

**Chi cambia per primo: il FE.** `scripts/check_i18n_keys.py` legge la doc auto-generata: dopo l'apply e la
rigenerazione la chiave nuova è emessa, e senza la traduzione il controllo è rosso. La chiave si aggiunge prima
dell'apply, o nello stesso giro.

1. **FE, la chiave nuova** in `frontend/src/locales/it.json` e `en.json`, sotto
   `vendite.ordini.data_consegna_confermata_reason`: `colonna_ferma`. Testo proposto: it «La data di consegna
   confermata è bloccata: non si cambia.», en «The confirmed delivery date is locked: it cannot be changed.». Nessun
   segnaposto. La leggono il tooltip di `can_edit_data_consegna_confermata` (dettaglio dell'ordine) e la colonna
   `data_consegna_confermata_blocco` delle righe.
2. **BE, l'utility delle date in blocco** (`backend/apps/vendite/db/ordini_repository.py`, `_righe_date_consegna`, e
   il mixin `RigheDocumentoRepositoryMixin.scrivi_data_consegna`): oggi salta le sole righe col motivo `RIGA_SPEDITA`.
   `COLONNA_FERMA` sulla riga è un motivo della riga come `RIGA_SPEDITA`: proposta, saltarla anche lei (il mixin
   accetta un insieme di motivi). Senza, la prima riga ferma fa fallire l'intera utility con
   `E_COLONNA_NON_MODIFICABILE`. Il caso del §8 BF-1 non torna: le righe saltate si contano e si dicono.
3. **Nessun'altra firma che il BE chiama cambia.** `E_COLONNA_NON_MODIFICABILE` è già nelle policy (`CONFLITTO_STATO`);
   il contesto porta `campo = data_consegna_confermata`.

#### 10.15.2 Per Tid: l'ordine

Il FE aggiunge la chiave (§10.15.1, punto 1) → ~~`/verifica-db` in una sessione nuova~~ (2026-12-07, §10.15.3) →
migrazione di `20261207-01`, `-02` → pgTAP sul runner → doc rigenerata → commit → il punto 2 al BE.

#### 10.15.3 La verifica (`/verifica-db`, sessione nuova, 2026-12-07)

Nessun difetto. I due changeSet non sono applicati su dbdev. Il rollback di `-01` e di `-02` rimette i corpi e i
`COMMENT` vivi di dbdev (confrontati); il corpo nuovo di `-01` parte dal vivo, con le sole modifiche dichiarate;
`dbops.fn_lucchetto_colonne` sulla riga valuta le regole condizionali con la riga, senza riga le conta ferme, e il
lock vivo di `vendite.ordini_righe` blocca oggi solo `natura_vendita_id` (fatto datato): la data non è nel lucchetto
incondizionato, e i test 1-23 restano veri. I `COMMENT` nuovi sono al presente. Prova
(`scripts/prova_changeset.py`, scratch, nella stessa lista del lotto L8 di
[brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) §5.15.14): `test-data-consegna-confermata-riga-spedita-v1`
28/28 con l'estratto, 23 ok e 5 rossi senza; `test-comment-al-presente-v1` e `test-corpo-funzione-senza-commenti-v1`
verdi. `scripts/guide_coinvolte.py` sui due file: gli esiti del §10.15 restano.

#### 10.15.4 L'apply (Tid, 2026-12-07)

Migrazione di `20261207-01`, `-02` applicata su dbdev, pgTAP verdi sul runner, doc auto-generata rigenerata (Tid,
2026-12-07). L'ordine del §10.15.2 non è stato rispettato su un punto: la chiave del FE non c'è ancora. Dopo la
rigenerazione `scripts/check_i18n_keys.py` dice «1 CHIAVI EMESSE DAL DB e assenti dai locales»: è
`vendite.ordini.data_consegna_confermata_reason.colonna_ferma` (sessione DB, 2026-12-07). Il rosso si chiude col
punto 1 del §10.15.1, sul branch del FE; il lato DB non cambia. Fino ad allora il tooltip e la colonna
`data_consegna_confermata_blocco` mostrano la chiave nuda solo se una regola ferma davvero la data.

### 10.16 Le richieste del giro 3-bis e di Q-IM-3B-1 (team BE/FE, `dev/backend-tid`, 2026-12-07)

Fatte sul DB applicato (`0ef8fd7ed`, `20261207-01`, `-02`), punto per punto del §10.14.1 e del §10.15.1.

| Punto | Esito |
| --- | --- |
| §10.15.1 p.1, la chiave `colonna_ferma` | Aggiunta in `it.json` e `en.json` col testo proposto. `check_i18n_keys`: verde (prima «1 CHIAVI EMESSE DAL DB e assenti dai locales») |
| §10.15.1 p.2, l'utility delle date in blocco | Il BB `RigheDocumentoRepositoryMixin.scrivi_data_consegna` salta un **insieme** di motivi della riga dichiarati dal repository: l'ordine dichiara `RIGA_SPEDITA` e `COLONNA_FERMA`. ⭐ Le saltate si **contano per motivo**: la risposta di `POST …/righe/date-consegna/` porta `saltate_per_motivo` (`{reason: righe}`) al posto di `saltate_spedite`, perché un numero solo chiamava «già partite con un DDT» anche le righe ferme dal lucchetto. Una riga con due motivi conta per il primo che la check restituisce. Il dialog (`DateConsegnaRigheDialog`) dice ogni gruppo col suo perché, nella conferma di «tutte» e nel toast; un motivo che non conosce lo dice con una frase generica. Sulla riga singola (`cambia_data_consegna_confermata`) non si salta nulla: la riga ferma è il 409 `E_COLONNA_NON_MODIFICABILE` del guard |
| §10.15.1 p.3 | Nessun'altra firma cambia; `E_COLONNA_NON_MODIFICABILE` è già nelle policy (`CONFLITTO_STATO`) |
| §10.14.1 p.1, i lettori di `non_editable_fields` delle sei capability | **Nessuno conta su «l'elenco dipende solo da stato e tipo»**. Il BE passa il blob della capability così com'è (i sei repository, `capabilities_o_vuoto`); il FE lo legge per documento (`fetchDetail(id)` degli store, `useEntityCapabilities`, `useTestataDocumento`, `OrdiniForm`, `PreventiviForm`, `DdtForm`, `ResoForm`, i drawer): nessuna cache per stato, nessun elenco riusato fra documenti. `rifiuta_colonne_ferme` non legge la capability: rifiuta utility, emittente e numero, fermi sempre, e una regola condizionale la ferma il guard del DB. L'aggiunta di `utility_id` in `OrdiniDrawer` segue `billing_account_id` del documento stesso |
| §10.14.1 p.2, `fn_non_editable_fields` con `p_record_id` NULL | **Nessuna chiamata lo passa.** `list_non_editable_for_record` passa sempre `str(record_id)` (e `compute_non_editable_fields` la chiama solo con `record_id` valorizzato); `_sql_campi_bloccati` di `ui_admin_repository` passa `id::text` della riga, una PK. Senza record il BE legge la vista statica. Il passaggio a STABLE non cambia le chiamate |
| §10.14.1 p.3, pagine e catalogo BB | `api_ui_admin_personalizzazioni` e la voce di `compute_non_editable_fields` nominano `fn_non_editable_fields`, che resta la porta del BE: vere, non toccate |

**Test** (sul blocco): `apps.vendite.tests.db.test_date_consegna_righe_db` (E2E, tre test nuovi che costruiscono la
regola condizionale accesa sulla data confermata nella transazione: la riga ferma saltata e contata a parte, spedita e
ferma contate ciascuna col suo motivo, la riga singola ferma è 409 `E_COLONNA_NON_MODIFICABILE`; provati rossi
togliendo `COLONNA_FERMA` dai motivi del salto), `services.test_date_consegna_righe`, `services.test_ordini_service`:
84 verdi. Vitest `DateConsegnaRigheDialog.spec` (la frase vera dei due motivi, e quella generica),
`ordini.spec`: 22 verdi. `pre-commit` sui file del passo: pulito.

**Guide** (`scripts/guide_coinvolte.py` sui file di codice): `gestione-ordini` §3.5 «Aggiornare le date in blocco»
diceva che si saltano le sole spedite: **guida indietro**, aggiornata. `automazione-db` §4.1 (il lucchetto in una sede
sola): coerente, il BE lo legge dalla check di riga. `gestione-preventivi` (la sola data richiesta, nessun salto):
coerente. Le altre trovate nominano oggetti che il passo non cambia: coerenti.

**Pagine**: `api_ordini.md` e `api_preventivi.md` (la risposta con `saltate_per_motivo`), la voce del catalogo BB
`scrivi_data_consegna` (L1175).

**Da committare**, su `dev/backend-tid`: `backend/apps/vendite/` (mixin, repository dell'ordine, service, schema, tre
moduli di test), `frontend/src/` (locales, dialog e spec, `dateConsegnaApi.js`, `ordini.spec.js`), le due pagine API,
il catalogo BB, `gestione-ordini`, questo brief.

**Verifica** (`/verifica`, 2026-12-07): nessun difetto nel codice del passo; test sul DB vero
(`ZEROERP_TEST_DB_E2E=1`) 10 verdi, servizi verdi, ruff pulito, `check_i18n_keys` verde. Due punti fuori
dal codice BE/FE:

* **Richiesta al team DB**: il `COMMENT` di `script.fn_check_ordine_riga_data_consegna_confermata` dice
  ancora che l'utility del backend «salta le righe col motivo RIGA_SPEDITA»; ora salta anche
  `COLONNA_FERMA`. Da allineare al prossimo changeSet sulla funzione: è il punto 2 del §10.16.1.
* ✅ **Q-IM-DC-1 — decisa da Tid il 2026-12-07: (b)**. `COLONNA_FERMA` della check copre anche il
  **lock vivo** (la data nel lucchetto di tutta la colonna, non di una riga). Oggi l'utility salta
  allora **tutte** le righe e risponde 200 «0 aggiornate, N con la data bloccata», dove prima il guard
  rifiutava il gesto col 409 `E_COLONNA_NON_MODIFICABILE`. Le opzioni erano: (a) tenerlo così, il
  messaggio dice il perché; (b) far fallire il gesto col 409, perché il lock vivo non è un motivo della
  riga ma della colonna, come lo stato (BF-1: si salta solo ciò che è della riga). Decisa (b): la
  richiesta è il §10.16.1. Fino al giro DB resta il comportamento (a), che non scrive niente di
  sbagliato.

**Doc API allineata alla verifica** (2026-12-07, prima del commit): `api_ordini.md`, la descrizione OpenAPI di
`saltate_per_motivo`, la voce `scrivi_data_consegna` del catalogo BB e `gestione-ordini` §3.5 dicevano
`COLONNA_FERMA` come la sola regola di riga; ora dicono che oggi copre anche il lock vivo (tutte le righe
saltate, 200 con `aggiornate: 0`) e rimandano a Q-IM-DC-1 (b). `api_ordini.md` dice anche, al verbo per riga,
il 409 `E_COLONNA_NON_MODIFICABILE` e il motivo `COLONNA_FERMA` che viene prima dello stato. Da riallineare
col passo BE/FE del §10.16.1.

#### 10.16.1 Richiesta al team DB: il lock vivo distinto dalla regola di riga (Q-IM-DC-1 b, 2026-12-07)

1. `script.fn_check_ordine_data_consegna_confermata` (e quindi la check di riga
   `script.fn_check_ordine_riga_data_consegna_confermata`, che ne passa i motivi così come sono)
   **distingue l'origine del lucchetto**: la data ferma dal **lock vivo** della colonna (tutte le righe)
   e la data ferma da una **regola condizionale accesa che vale per quella riga**. La forma la sceglie
   il team DB: due `reason` diversi (per esempio `COLONNA_FERMA` per il lock vivo e un motivo suo per la
   regola di riga), oppure lo stesso `reason` con l'origine nel `dettaglio`. Va detto nel brief quale,
   perché il BE dichiara i motivi da saltare per `reason`
   (`OrdiniRepository._righe_date_consegna`).
   * Il codice d'errore che il guard solleva resta `E_COLONNA_NON_MODIFICABILE` in tutti e due i casi
     (cambia il motivo, non il rifiuto).
   * Se nasce un `reason` nuovo con la sua `reason_key`, la chiave i18n va chiesta al team FE
     (`check_i18n_keys` diventa rosso finché manca, come al §10.15.4).
2. Il `COMMENT` della check di riga dice ancora che l'utility del backend «salta le righe col motivo
   RIGA_SPEDITA»: va allineato a ciò che l'utility salterà dopo questo giro (la spedita e la sola
   regola di riga).
3. pgTAP: i due casi costruiti nella transazione (lock vivo sulla colonna; regola condizionale accesa
   su una riga sola), ciascuno col suo motivo.

**Cosa fa poi il team BE/FE** (dopo l'apply, stesso branch `dev/backend-tid`):
* `OrdiniRepository._righe_date_consegna` dichiara da saltare `RIGA_SPEDITA` e il **solo** motivo della
  regola di riga; il lock vivo va all'UPDATE e il guard rifiuta il gesto intero col 409.
* `tests/db/test_date_consegna_righe_db.py`: un test nuovo col lock vivo (409, niente scritto, anche in
  anteprima); i tre test della riga ferma restano, col motivo nuovo se cambia il `reason`.
* `DateConsegnaRigheDialog`: la frase del gruppo saltato segue il motivo della regola di riga.
* `api_ordini.md`, la voce `scrivi_data_consegna` del catalogo BB, `gestione-ordini` §3.5: il lock
  vivo ferma il gesto, la regola di riga fa saltare la riga.

**Chi cambia per primo**: il DB. Il BE oggi salta `COLONNA_FERMA`; se il DB introduce un `reason` nuovo
per la regola di riga, fino all'adeguamento del BE quella riga andrebbe all'UPDATE e farebbe fallire il
gesto col 409 (rifiuto in più, nessuna scrittura sbagliata). Per non avere la finestra, i due passi si
committano insieme.

### 10.17 Il giro di Q-IM-DC-1 (b): analisi (sessione DB, 2026-12-07)

**Lo stato alla ripartenza.** Q-IM-3B-1 (a) lato DB è committata (`63d8d0ac7`, merge #380), il passo BE/FE del
§10.16 pure (`e0a82aebb`, merge #381); tutti e due sono su `dev/db-tid`. Resta questo giro, poi il giro 4.

**Il fatto che decide la forma.** `dbops.fn_lucchetto_colonne` restituisce un array: il lock vivo e le regole
condizionali escono **fusi**. La check non sa distinguere l'origine se non (i) rileggendo da sé
`dbops.vw_non_editable_fields`, cioè una seconda copia della parte 1 del building block, quella che D-IM-11 ha
messo in una sede sola; oppure (ii) chiedendo l'origine al building block. **Proposta: (ii).**

* Nasce `dbops.fn_lucchetto_colonne_origine(p_tabella regclass, p_id text) RETURNS TABLE (colonna text, origine
  text)`, con `origine` `LOCK` (il lock vivo) o `REGOLA` (una regola condizionale che vale per la riga; senza riga,
  accesa: D-IM-11-c (a) non cambia). Una colonna ferma in tutti e due i modi dà due righe.
* `dbops.fn_lucchetto_colonne` diventa la sua proiezione (l'array ordinato e senza doppi): un corpo solo. Firma
  invariata e `CREATE OR REPLACE`: i tre lettori `BEGIN ATOMIC` (`fn_non_editable_fields`,
  `fn_doc_colonna_modificabile`, `fn_doc_testata_in_stato`) dipendono dall'OID e non si toccano.

**I motivi** (la forma che il §10.16.1 lascia al team DB). Due `reason` diversi, perché il BE salta per `reason` e
perché all'utente servono due frasi:

| Ordine | `reason` | Quando | `reason_key` |
| --- | --- | --- | --- |
| 1 | `COLONNA_FERMA` | la data è nel **lock vivo**: ferma su tutte le righe | `…data_consegna_confermata_reason.colonna_ferma` (c'è; la frase «è bloccata: non si cambia» resta vera) |
| 2 | `RIGA_FERMA` (nuovo) | una **regola condizionale** accesa vale per quella riga | `…data_consegna_confermata_reason.riga_ferma` (nuova, al FE) |
| 3 | `STATO_NON_AMMETTE` | il montaggio del lock delle righe, come oggi | invariata |

Il codice resta `E_COLONNA_NON_MODIFICABILE` per 1 e 2, con `dettaglio` `{colonna, ordine_riga_id}` e `valori` il
nome della colonna. Scartata: lo stesso `reason` con l'origine nel `dettaglio` (il BE dovrebbe leggere dentro il
dettaglio per decidere il salto, e la frase sarebbe una). Scartata anche l'inversione (un `reason` nuovo al lock vivo,
`COLONNA_FERMA` alla regola): non avrebbe la finestra del §10.16.1, ma il nome direbbe il contrario della cosa. La
finestra si chiude committando insieme DB e BE/FE.

#### 10.17.1 Q-IM-DC-2, aperta: la domanda sull'ordine intero

La check senza riga (`p_ordine_riga_id` NULL) risponde a `can_edit_data_consegna_confermata`, cioè all'azione
«Aggiorna date di consegna», che si spegne col motivo (`gestione-ordini` §3.5). Oggi una regola condizionale accesa
sulla data, anche per una riga sola, la conta ferma (D-IM-11-c (a)) e **spegne l'azione su ogni ordine** (il test 27
del pgTAP lo asserisce). Con Q-IM-DC-1 (b) la regola di riga fa saltare la riga e non ferma il gesto: con l'azione
spenta, il salto non si raggiunge mai dall'interfaccia.

* **(a)** sull'ordine intero parlano solo il lock vivo e lo stato; la regola di riga è della riga, come
  `RIGA_SPEDITA` (che oggi non spegne l'azione neanche se tutte le righe sono partite). L'utility salta le righe e
  lo dice.
* **(b)** si tiene D-IM-11-c (a) anche qui: una regola accesa spegne l'azione, motivo `RIGA_FERMA`.
* **(c)** la check valuta le righe dell'ordine: spegne l'azione solo se la regola le ferma tutte.

✅ **Tid, 2026-12-07: Q-IM-DC-2 (a)**; il via al giro, range `20261207-08` … `-12`.

**Proposta: (a).** È la stessa lettura di Q-IM-DC-1 (b): si ferma il gesto solo per ciò che è della colonna o
dell'ordine. D-IM-11-c (a) resta vera per il building block e per il form; è la check d'ordine che, senza riga,
chiede la sola origine `LOCK`. Il test 27 cambia di conseguenza. (c) è più precisa ma ricalcola per ordine ciò che
l'utility già conta, e tratterebbe la regola diversamente dalla riga spedita.

#### 10.17.2 Le guide, con l'esito

* `automazione-db` §4.1 («senza una riga una regola accesa conta come ferma»): vera per il building block. Con
  Q-IM-DC-2 (a) la check dell'ordine intero ne è un'eccezione dichiarata: **guida indietro**, si aggiorna nel giro
  (l'origine del lucchetto, e chi chiede la sola origine `LOCK`).
* `modello-documento-di-vendita` (il lucchetto nelle capability): coerente; cita `fn_lucchetto_colonne`, che resta
  la porta.
* `gestione-ordini` §3.5: oggi dice «anche il lucchetto dell'intera colonna, e allora restano come sono tutte».
  **Guida indietro** dopo il giro: la aggiorna il team BE/FE col suo passo (è nell'elenco del §10.16.1).
* Nota `_identificativo-fiscale` (le tre regole condizionali su `anagrafiche`): coerente, il form legge l'array come
  prima.
* Orfani: le due check della data non le cita nessuna guida; sono un dettaglio interno della capability e del guard,
  non un concetto del dominio.

**Garanzie ritirate**: nessuna, con Q-IM-DC-2 (a) o (b). Con (a) la capability dell'ordine intero smette di dire
«ferma» per una regola di riga: il lettore è l'azione in blocco, che salta quella riga, e la riga singola resta
rifiutata dal guard.

#### 10.17.3 Il piano (via e range `20261207-08` … `-12` di Tid, 2026-12-07)

Numeri liberi alla scrittura di questa sezione: da `20261207-08` (si rilancia `scripts/prossimo_changeset.py` prima
di ogni file). Servono tre changeSet, più quelli di riserva per le correzioni.

- [x] 2026-12-07 `20_code/dbops/20261207-08` nasce `dbops.fn_lucchetto_colonne_origine`; `fn_lucchetto_colonne`
  riscritta come sua proiezione, firma invariata; `COMMENT`, `GRANT`
- [x] 2026-12-07 `20_code/script/20261207-09` (non era nel piano: §10.17.4) nasce
  `script.fn_doc_colonna_ferma_dal_montaggio`; `fn_doc_colonna_modificabile` la chiama
- [x] 2026-12-07 `20_code/script/20261207-10` `script.fn_check_ordine_data_consegna_confermata`: `COLONNA_FERMA`
  dal solo `LOCK`, col codice del trigger (§10.17.4), `RIGA_FERMA` dalla `REGOLA` sulla riga; senza riga la sola
  origine `LOCK` (Q-IM-DC-2 (a)); firma invariata, `COMMENT`
- [x] 2026-12-07 nello stesso `-10`, il `COMMENT` della check di riga: l'utility salta `RIGA_SPEDITA` e `RIGA_FERMA`
  (§10.16.1, punto 2). Quello del guard resta vero e non si tocca
- [x] 2026-12-07 pgTAP: il lock vivo in un file suo, da runner owner
  (`vendite/test-data-consegna-confermata-lock-vivo-v1`); la regola nella sezione E di
  `vendite/test-data-consegna-confermata-riga-spedita-v1`, che resta da applicazione; `dbops/test-lucchetto-colonne-v1`:
  l'origine, e la proiezione uguale a prima; `script/test-doc-lock-montaggio-v1`, test 30, la funzione nuova
- [x] 2026-12-07 pagine manual (`fn_lucchetto_colonne`, le due nuove, `fn_check_ordine_data_consegna_confermata`,
  `fn_doc_colonna_modificabile`, `lock_columns_conditional`, `vw_ordini_righe_dettaglio`); `automazione-db` §4.1,
  `modello-documento-di-vendita`
- [x] 2026-12-07 richiesta al team BE/FE (§10.17.5)
- [x] 2026-12-07 `/verifica-db` in una sessione nuova: nessun difetto nei changeSet né nei pgTAP (prova rifatta,
  verde); corretta la richiesta BE/FE del §10.17.5, punti 1 e 2 (la seconda chiave del dialog, l'elenco chiuso dei file)
- [x] 2026-12-07 il ritiro di `script.fn_doc_colonna_modificabile` (Tid, 2026-12-07, §10.17.7): nel `-09`, i
  `COMMENT` vivi nel `-11`, cinque pgTAP, le pagine; provato sullo scratch (fatto nella sessione di verifica, su
  richiesta di Tid)
- [x] 2026-12-07 apply di `-08` … `-11`, pgTAP verdi sul runner, doc rigenerata (Tid); commit del lato DB, prima del
  passo BE/FE (§10.17.6)
- [ ] il passo BE/FE del §10.17.5, la chiave `riga_ferma` per prima

#### 10.17.4 Fatto (sessione DB, 2026-12-07, scritto e provato sullo scratch)

Usati **`20261207-08`**, **`-09`**, **`-10`**, e **`-11`** per il ritiro (§10.17.7); `-12` resta per le correzioni.

| changeSet | Che cosa |
| --- | --- |
| `20_code/dbops/20261207-08` | Nasce `dbops.fn_lucchetto_colonne_origine(regclass, text)` `RETURNS TABLE (colonna, origine, codice_errore, trigger_nome)`: il corpo di `fn_lucchetto_colonne` (vivo uguale al `-49`) con le righe al posto dell'array. `LOCK` porta il codice e il nome del trigger, in ordine di trigger; `REGOLA` li lascia vuoti. `fn_lucchetto_colonne` diventa la proiezione, `LANGUAGE sql` `BEGIN ATOMIC` (la dipendenza sta in `pg_depend`), firma e risposta invariate. `COMMENT` del registro e di `condition_expr` riscritti: il lettore è la funzione nuova |
| `20_code/script/20261207-09` | Nasce `script.fn_doc_colonna_ferma_dal_montaggio(regclass, name, text)`: la metà del montaggio di `fn_doc_colonna_modificabile`, che ora la chiama (`CREATE OR REPLACE`, stessa risposta) |
| `20_code/script/20261207-10` | `script.fn_check_ordine_data_consegna_confermata`, `CREATE OR REPLACE`: il lucchetto per origine, `COLONNA_FERMA` → `RIGA_FERMA` → lo stato dal solo montaggio; `COMMENT` suo e della check di riga |

**Due cose che l'analisi non vedeva, trovate costruendo.**

* **Il montaggio va chiesto da solo.** Il passo dello stato chiamava `fn_doc_colonna_modificabile`, che chiede di
  nuovo il lucchetto: sull'ordine intero, con Q-IM-DC-2 (a), una regola accesa l'avrebbe fatta rispondere «no» e la
  check avrebbe detto `STATO_NON_AMMETTE`, falso. Ricopiare nella check l'espressione del montaggio era una seconda
  copia: si estrae (`-09`, regola del 2). ⚠️ Da qui `fn_doc_colonna_modificabile` non ha più consumatori fra le
  funzioni del database (la usava solo questa check): la interrogano i pgTAP. Se la chiama il BE lo dice il suo
  censimento (§10.17.5, punto 4); se nessuno la chiama, il ritiro è da decidere (Tid), non in questo giro.
* **Il lock vivo ha un codice suo.** Ogni trigger di lock solleva il codice del suo montaggio, con la colonna come
  valore (`script.trgfn_lock_columns`): sulle righe d'ordine, oggi, `natura_vendita_id` →
  `E_RIGA_NATURA_VENDITA_IMMUTABILE` (fatto datato, dbdev 2026-12-07). Il motivo `COLONNA_FERMA` scriveva a mano
  `E_COLONNA_NON_MODIFICABILE`, quindi la maschera e il rifiuto avrebbero dato due codici. Ora porta il codice del
  primo trigger che scatta, letto dall'origine; i valori restano la colonna, come quelli del trigger. Il §10.17
  diceva «il codice resta `E_COLONNA_NON_MODIFICABILE` per 1 e 2»: ⚠️ vale solo per `RIGA_FERMA`.

**Tipi** (`%TYPE`): `colonna`, `codice_errore`, `trigger_nome` ancorati al registro e alla vista; nudi con la ragione
`p_id text` (chiave polimorfa), `origine text` (discriminante), `p_stato text` (polimorfo), i booleani calcolati,
`RETURNS text[]` (`%TYPE[]` non si scrive in `RETURNS`).

**pgTAP**:

* `vendite/test-data-consegna-confermata-riga-spedita-v1`, sezione E, plan 28 → 29: 24 e 25 dicono `RIGA_FERMA`; 27 ⭐
  l'ordine intero con la sola regola risponde `[]` e la capability `true` (Q-IM-DC-2 (a)); 29 ⭐ l'utility nella forma
  del BE salta la riga ferma e scrive l'altra. L'helper dell'utility salta `RIGA_SPEDITA` e `RIGA_FERMA`, come il BE
  dopo il suo passo.
* `vendite/test-data-consegna-confermata-lock-vivo-v1`, nuovo, plan 7, runner owner (monta un trigger di lock sulla
  data, DDL): `COLONNA_FERMA` col codice del trigger (`E_CODICE_NON_MODIFICABILE`, un codice di lock vero diverso da
  quello della regola) su ogni riga e sull'ordine, la capability spenta, l'`UPDATE` rifiutato con lo stesso codice,
  l'utility rifiutata per intero senza scrivere, il lock vivo che parla prima della regola e dello stato.
* `dbops/test-lucchetto-colonne-v1`, plan 17 → 21: l'origine, la colonna ferma due volte, la proiezione uguale,
  `pg_depend` (l'elenco legge l'origine e non il registro; la capability per colonna legge il montaggio dal suo
  building block).
* `script/test-doc-lock-montaggio-v1`, test 30: la funzione nuova nel presidio degli stati scritti nel codice.

**Prova** (`scripts/prova_changeset.py` `-08`, `-09`, `-10`, scratch, 2026-12-07): estratto per intero, catalogo
identico dopo il `ROLLBACK`. Con l'estratto: `test-data-consegna-confermata-riga-spedita-v1` 29/29 (senza: rossi 24,
27, 29, i casi nuovi), `test-data-consegna-confermata-lock-vivo-v1` 7/7 (senza: rossi 1, 6, 7, il codice scritto a
mano; il 5 è verde anche senza, perché la mutazione che prova sta nel salto del BE), `test-lucchetto-colonne-v1` 21/21
(senza: il 2 rosso e il file interrotto al 18, la funzione non c'è). Verdi con l'estratto e senza:
`test-doc-lock-montaggio-v1` 30, `test-doc-emittente-utility-fermi-v1` 21, `test-testata-dopo-emissione-v1` 26,
`test-contratti-step23-v1` 13, `test-fn-available-actions-ordine-v1` 10 e `-v2` 9, `test-rubinetto-primo-motivo-v1` 7,
`test-ordine-onere-evasione-v1` 30, `test-vw-righe-dettaglio-sorgente-lista-v1` 9, `test-comment-al-presente-v1` 8,
`test-corpo-funzione-senza-commenti-v1` 15, `test-riferimenti-morti-v1` 12, `test-immutabilita-parla-per-prima-v1` 9.
Guardrail delle forme, dei `COMMENT` al presente, di `runOnChange`, del preambolo e del testo di catalogo dei pgTAP:
puliti.

**Guide** (`scripts/guide_coinvolte.py` sui tre changeSet): `automazione-db` §4.1 **indietro**, aggiornata (l'origine,
e la check dell'ordine intero che chiede il solo lock vivo); `modello-documento-di-vendita` **indietro**, aggiornata
(il montaggio da solo, nel «Vedi anche» e nel testo). `gestione-ordini` §3.5 indietro dopo l'apply: la aggiorna il
team BE/FE (§10.17.5). Le altre (`fatturazione`, `presidi-e-registri-del-debito`,
`Messaggi-di-Errore-e-Generazione-Log`, `generazione-cliente`, `gestione-degli-indirizzi`, …) nominano oggetti che il
giro non cambia: coerenti. Nota `_identificativo-fiscale`: coerente, il form legge l'elenco come prima. Orfani: le
check della data, il guard e la vista, dettagli interni della capability, come al §10.17.2.

**Garanzie ritirate**: una, voluta da Q-IM-DC-2 (a). `can_edit_data_consegna_confermata` non dice più «ferma» quando
una regola condizionale è accesa sulla data per qualche riga. Lettori lato DB: nessuna funzione legge quel flag; lato
BE/FE il lettore noto è l'azione «Aggiorna date di consegna», che con la regola resta accesa e salta la riga
(censimento al §10.17.5, punto 4).

#### 10.17.5 La richiesta al team BE/FE

**Chi cambia per primo: il FE**, con la chiave, prima dell'apply (`check_i18n_keys` legge la doc auto-generata). Il
resto dopo l'apply, e **DB e BE/FE si committano insieme**: finché il BE salta `COLONNA_FERMA`, la riga ferma da una
regola (ora `RIGA_FERMA`) andrebbe all'`UPDATE` e il guard rifiuterebbe il gesto col 409 (un rifiuto in più, nessuna
scrittura sbagliata).

1. **FE, la chiave nuova** in `frontend/src/locales/it.json` e `en.json`, sotto
   `vendite.ordini.data_consegna_confermata_reason`: `riga_ferma`. Testo proposto: it «La data di consegna confermata
   di questa riga è bloccata: non si cambia.», en «The confirmed delivery date of this line is locked: it cannot be
   changed.». Nessun segnaposto. La chiave `colonna_ferma` resta, e ora vuol dire il lock di tutta la colonna:
   valutare se il testo lo dice («La data di consegna confermata è bloccata su tutte le righe: non si cambia.»).
   ⚠️ (verifica 2026-12-07) **Una seconda chiave**, quella del gruppo saltato nel dialog: in
   `frontend/src/locales/it.json` e `en.json` (L2382) `vendite.date_consegna.saltate_motivo.colonna_ferma` («{n} con la
   data bloccata») diventa `riga_ferma` (it «{n} con la data bloccata su quella riga», en «{n} with the date locked on
   that line»): `COLONNA_FERMA` non è più un motivo di salto. Questa la legge solo il FE, e va col passo dopo l'apply.
2. **BE/FE, l'utility delle date in blocco**: i motivi da saltare diventano `RIGA_SPEDITA` e `RIGA_FERMA`;
   `COLONNA_FERMA` esce dall'insieme, e il lock vivo va all'`UPDATE`, dove lo rifiuta il trigger col 409 del gesto
   intero. Elenco chiuso dei file (cercati per `COLONNA_FERMA`, `colonna_ferma` e `_righe_date_consegna`, verifica
   2026-12-07):
   * `backend/apps/vendite/db/ordini_repository.py` L132-140: il commento e la tupla `("RIGA_SPEDITA", "COLONNA_FERMA")`
     → `("RIGA_SPEDITA", "RIGA_FERMA")`;
   * `backend/apps/vendite/api/_date_consegna_schema.py` L55: la descrizione OpenAPI di `saltate_per_motivo`
     (`COLONNA_FERMA` → `RIGA_FERMA`, la regola di riga; il lock vivo è il 409);
   * `backend/apps/vendite/tests/db/test_date_consegna_righe_db.py` (L16, L33, L317-359: il test della riga ferma si
     aspetta `{"COLONNA_FERMA": 1}`, dopo l'apply è `{"RIGA_FERMA": 1}`; più il test nuovo col lock vivo del §10.16.1);
   * `backend/apps/vendite/tests/services/test_date_consegna_righe.py` L49, L73 (`saltate_per_motivo` simulato);
   * `frontend/src/vendite/_shared/dateConsegna/DateConsegnaRigheDialog.vue` L75-76 (la mappa motivo → chiave:
     `RIGA_FERMA` → `…saltate_motivo.riga_ferma`, `COLONNA_FERMA` esce) e `DateConsegnaRigheDialog.spec.js`;
   * le pagine: `docs/it/backend/vendite/manual/api_ordini.md`, la voce `scrivi_data_consegna` di
     `docs/it/dev/backend/catalogo-building-block-backend.md` (e l'indice rigenerato), `docs/it/guide/gestione-ordini.md`
     §3.5.
3. ⚠️ **Il codice di `COLONNA_FERMA` cambia**: non è più `E_COLONNA_NON_MODIFICABILE`, è quello del trigger di lock della
   colonna (oggi nessun lock vivo sta sulla data, fatto datato). Censire i lettori che leggono il `codice` del motivo
   della data e contano su quel valore. `RIGA_FERMA` porta `E_COLONNA_NON_MODIFICABILE`, già nelle policy.
4. **Censimento**: (a) i lettori di `can_edit_data_consegna_confermata` che contano su «false quando una regola è
   accesa» (garanzia ritirata, §10.17.4); (b) ~~le chiamate del BE a `script.fn_doc_colonna_modificabile`~~: cercate in
   `backend/` e `frontend/src/` (verifica 2026-12-07), nessuna; la funzione si ritira nel `-09` (§10.17.7).
5. **Nessuna firma che il BE chiama cambia**: le check, la capability e la vista hanno la stessa firma e le stesse
   colonne.

#### 10.17.6 Per Tid: l'ordine

la chiave `riga_ferma` del FE (§10.17.5, punto 1) → migrazione di `20261207-08`, `-09`, `-10`, `-11` → pgTAP sul
runner (`test-data-consegna-confermata-lock-vivo-v1` è da owner) → doc rigenerata → il passo
BE/FE → commit insieme.

✅ **2026-12-07, com'è andata**: Tid ha applicato `-08` … `-11`, i pgTAP sono verdi sul runner, la doc è rigenerata,
e il lato DB si committa **da solo**, prima della chiave FE e del passo BE. Fino al passo BE/FE valgono le due
conseguenze dette al §10.17.5, senza scritture sbagliate:

* `check_i18n_keys` è rosso: la `reason_key` `vendite.ordini.data_consegna_confermata_reason.riga_ferma` è nella doc
  rigenerata e non in `frontend/src/locales/it.json` né `en.json`;
* l'utility delle date in blocco salta ancora `COLONNA_FERMA`: una riga ferma da una regola condizionale (ora
  `RIGA_FERMA`) va all'`UPDATE`, e il guard rifiuta il gesto intero col 409; il test BE
  `test_ordine_la_riga_ferma_dal_lucchetto_si_salta_a_parte` è rosso finché l'insieme non diventa `RIGA_SPEDITA`,
  `RIGA_FERMA`. Oggi nessuna regola condizionale sta sulla data (fatto datato), quindi nell'uso il rifiuto non si vede.

#### 10.17.7 Il ritiro di `script.fn_doc_colonna_modificabile` (Tid, 2026-12-07)

✅ **Tid, 2026-12-07**: dopo il `-10`, se non la usa più nessuno, `script.fn_doc_colonna_modificabile` si ritira.
Tid ha chiesto di farlo subito, nella sessione di verifica, nel `-09` come proposto.

**Censimento** (verifica 2026-12-07, cercato e non ricordato):

* **Funzioni e viste del database**: nessuna la chiama dopo il `-10` (corpi in `prosrc`, `pg_depend` per i `BEGIN
  ATOMIC`, viste: nessun dipendente su dbdev; l'unico chiamante, `fn_check_ordine_data_consegna_confermata`, la lascia
  col `-10`).
* **BE/FE**: nessuna chiamata in `backend/` né in `frontend/src/`. Nessuna richiesta al team.
* **`COMMENT` vivi che la nominano** (dbdev): `script.fn_doc_lock_montaggi`, `script.fn_doc_riga_modificabile`,
  `vendite.trgfn_doc_righe_lock_fuori_bozza`, `script.fn_doc_lock_colonna_bloccata`; più quelli che questo giro
  riscrive e la nominano ancora: `dbops.fn_lucchetto_colonne` e la tabella `dbops.lock_columns_conditional` (`-08`),
  `script.fn_doc_colonna_ferma_dal_montaggio` (`-09`).
* **pgTAP** (la usano come oracolo «la capability specchia il trigger»): `script/test-doc-lock-montaggio-v1` (L38,
  L276-286, L454), `vendite/test-contratti-step23-v1` (L215), `vendite/test-doc-emittente-utility-fermi-v1`
  (L327-330), `vendite/test-testata-dopo-emissione-v1` (L172, L338-339, L359), `dbops/test-lucchetto-colonne-v1`
  (L10, L69-93, L158-160, L280-286). ⚠️ Ogni chiamata va riletta: alcune chiedono il solo montaggio (lo stato),
  altre anche il lucchetto (`utility_id`, `emittente_fiscale_id` in DRAFT, `codice_cig` per riga). Le prime passano a
  `script.fn_doc_colonna_ferma_dal_montaggio`, le altre a `dbops.fn_lucchetto_colonne`; nessun test ricompone le
  due insieme, che sarebbe la copia del corpo ritirato.
* **Pagine**: `dbzero/script/manual/fn_doc_colonna_modificabile.md` (si ritira), e i rimandi in
  `fn_doc_colonna_ferma_dal_montaggio.md`, `fn_doc_riga_modificabile.md`, `fn_doc_lock_montaggi.md`,
  `dbops/manual/fn_lucchetto_colonne.md`, `dbops/manual/lock_columns_conditional.md`; la guida
  `modello-documento-di-vendita`.

**La forma** (fatta il 2026-12-07, sotto): il `-09` non è applicato, quindi il ritiro entra lì: invece di riscrivere
`fn_doc_colonna_modificabile` la si `DROP`pa (il rollback la ricrea col corpo del `20261206-51`), e i `COMMENT` del
`-08` e del `-09` non la nominano. I `COMMENT` delle quattro funzioni vive si riscrivono in un changeSet della riserva
(`-11`). Il nome del `-09` resta vero (nasce la funzione del montaggio). Da rifare dopo: la prova dei tre (quattro)
changeSet coi cinque pgTAP, e `/verifica-db`.

**Fatto** (sessione di verifica, 2026-12-07, scritto e provato sullo scratch):

| File | Che cosa |
| --- | --- |
| `20_code/script/20261207-09` | `DROP FUNCTION script.fn_doc_colonna_modificabile` al posto della riscrittura, senza `CASCADE`; il rollback la ricrea col corpo, il `COMMENT` e il `GRANT` del `20261206-51`. Il `COMMENT` di `fn_doc_colonna_ferma_dal_montaggio` non la nomina |
| `20_code/dbops/20261207-08` | i `COMMENT` di `fn_lucchetto_colonne` e di `lock_columns_conditional` senza la funzione ritirata |
| `20_code/script/20261207-11` (nuovo) | i `COMMENT` di `fn_doc_lock_montaggi`, `fn_doc_riga_modificabile`, `vendite.trgfn_doc_righe_lock_fuori_bozza` (riscritti al presente, §5d: portavano brief, date e «rev») e `fn_doc_lock_colonna_bloccata` (la sola frase dei chiamanti) |

⚠️ Fra il `-09` e il `-10` la check della promessa (plpgsql, nessuna dipendenza) chiama ancora la funzione
ritirata: la finestra è interna alla stessa migrazione, e un `-10` fallito la lascerebbe aperta fino alla
correzione.

**pgTAP**, ogni chiamata riletta per ciò che chiedeva:

* `script/test-doc-lock-montaggio-v1` 16, 17: domande di stato → `fn_doc_colonna_ferma_dal_montaggio` (attese
  invertite); 30 senza la funzione ritirata nell'elenco.
* `vendite/test-contratti-step23-v1` 2 e `vendite/test-testata-dopo-emissione-v1` 3, 20: la matrice del montaggio →
  `fn_doc_colonna_ferma_dal_montaggio`.
* `vendite/test-testata-dopo-emissione-v1` 21 ⭐ (capability e lock rispondono uguale): ora legge la capability vera
  della testata, `non_modificabili` di `script.fn_doc_testata_in_stato` col documento, cioè ciò che le
  `fn_available_actions_*` passano al form.
* `vendite/test-doc-emittente-utility-fermi-v1` 19 e `dbops/test-lucchetto-colonne-v1` 14: domande del lucchetto (in
  bozza il montaggio non ferma niente) → `dbops.fn_lucchetto_colonne`.
* `dbops/test-lucchetto-colonne-v1` 3, 4, 5, 21: i lettori del lucchetto sono due; 21 asserisce che la funzione non
  c'è più (`to_regprocedure`).

**Prova** (`-08` … `-11`, scratch, 2026-12-07): estratto per intero, catalogo identico dopo il `ROLLBACK`. Con
l'estratto: `test-lucchetto-colonne-v1` 21/21, `test-doc-lock-montaggio-v1` 30/30, `test-contratti-step23-v1` 13/13,
`test-doc-emittente-utility-fermi-v1` 21/21, `test-testata-dopo-emissione-v1` 26/26,
`test-data-consegna-confermata-riga-spedita-v1` 29/29, `test-data-consegna-confermata-lock-vivo-v1` 7/7; verdi con e
senza: `test-riferimenti-morti-v1` 12, `test-comment-al-presente-v1` 8, `test-corpo-funzione-senza-commenti-v1` 15,
`test-fn-available-actions-ordine-v1` 10 e `-v2` 9, `test-rubinetto-primo-motivo-v1` 7,
`test-ordine-onere-evasione-v1` 30. Cancello dei `COMMENT` al presente pulito.

**Pagine**: cancellata `dbzero/script/manual/fn_doc_colonna_modificabile.md` (la pagina auto-generata in `funzioni/`
e le voci degli indici le toglie la rigenerazione); rimandi tolti o girati a `fn_doc_colonna_ferma_dal_montaggio` in
`fn_doc_colonna_ferma_dal_montaggio`, `fn_doc_lock_montaggi`, `fn_doc_riga_modificabile`, `fn_lucchetto_colonne`,
`lock_columns_conditional` e nella guida `modello-documento-di-vendita`, con la data.
