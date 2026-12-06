# Brief DB — L'immutabilità parla per prima: i guard d'immutabilità in `a05`

## ⏭️ Chi riparte — aggiornato al 2026-12-06

**Riparte: Tid**, col commit del passo 6 (BE, §8.11) e il via al giro 2 della sessione DB (§7.7).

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
| 4-bis | sessione DB | Giri 2 … 4 (§7.7), ciascuno col suo via | §6.8, §7.7 | 5 |
| 5 | Tid | ✅ 2026-12-05 Apply, pgTAP verdi, doc rigenerata · commit da fare | §8.9 | 4-ter |
| 6 | team BE/FE | ✅ 2026-12-05 Il censimento della **frase** che cambia su una colonna bloccata; policy rigenerate · commit da fare | §8.8, §8.11 | 5 |
| 7 | sessione DB | Archiviazione in `work-done/` | — | 5, 6 |

**Decisioni aperte di Tid:** nessuna sul giro 1; l'orfano `script.trgfn_righe_guard_esclusione_immutabile` (§6.6).
**Da committare:** il passo 6 su `dev/backend-tid` (§8.11: due file BE e questo brief). Il giro 1 è nel merge #360.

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

✅ 2026-12-05 (Tid): migrazione applicata, pgTAP verdi, doc rigenerata. Resta il commit.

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
