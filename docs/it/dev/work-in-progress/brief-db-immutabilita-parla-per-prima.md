# Brief DB — L'immutabilità parla per prima: i guard d'immutabilità in `a05`

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Riparte: Tid**, col via al giro e il range dei changeSet. L'analisi critica (§5) e l'analisi (§6) sono fatte il
2026-12-04; tutte le decisioni sono prese (D-IM-1 … D-IM-4, con D-IM-1-bis e D-IM-2-bis che correggono D-IM-1 e
D-IM-2). Nessuno sviluppo.
Nasce da Q-PI-6 (b) di
[brief-db-padre-inesistente-prima-della-fk](../work-done/2026/brief-db-padre-inesistente-prima-della-fk.md) (§5.9,
Tid 2026-12-03: «il cantiere generale si apre come brief nuovo»), archiviato il 2026-12-04.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 0 | sessione DB | ✅ 2026-12-04 Analisi critica del brief; D-IM-1, D-IM-2 decise (Tid) | §5 | — |
| 1 | Tid | ✅ 2026-12-04 D-IM-3; il via all'analisi | §5.3 | 0 |
| 2 | sessione DB | ✅ 2026-12-04 L'analisi sul catalogo; guide con esito | §6 | 1 |
| 3 | Tid | ✅ 2026-12-04 D-IM-1-bis, D-IM-2-bis, D-IM-4 | §6.7 | 2 |
| 3-bis | Tid | Il via al giro e il range; l'orfano di §6.6 | §6.6 | 3 |
| 4 | sessione DB | Il giro (§6.8): changeSet, CSV, pgTAP, guide; prova sullo scratch | §6.8 | 3-bis |
| 5 | Tid | Apply, pgTAP, doc rigenerata, commit | — | 4 |
| 6 | team BE/FE | Il censimento dei lettori del **nome** del lucchetto e della **frase** che cambia (§5.4) | — | 5 |
| 7 | sessione DB | Archiviazione in `work-done/` | — | 5, 6 |

**Decisioni aperte di Tid:** il via al giro e il range; l'orfano `script.trgfn_righe_guard_esclusione_immutabile` (§6.6).
**Da committare:** questo brief, nato il 2026-12-04, con i §5 e §6.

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
| E1 | `emittenti_fiscali.guard_codice_forma` normalizza e giudica | diviso: la normalizzazione in `a01`, il giudizio in `a10`. ⚠️ L'`a01` non assegna una sigla che in maiuscolo supera la colonna (`ß` → `SS`, `22001` senza frase): la lascia com'è e la giudica il guard `a10` |
| E2 | Testate dei documenti: «immutabile sempre» in due sedi | D-IM-2 |
| E3 | Righe ESCLUSIONE (`contratti_righe`, `offerte_commerciali_eccezioni`): il COMMENT vuole il guard «dopo il rifiuto fuori bozza» | dipende da D-IM-3 |
| E4 | `dbops.domini_task`, lucchetto montato da migrazione | changeSet che lo rimonta per funzione, coi nomi storici |
| E5 | Le quattro tabelle col prefisso accorciato | si rinominano tutti i loro trigger scritti a mano, non solo l'immutabilità |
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
