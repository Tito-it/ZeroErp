# Brief DB — I guard che confrontano la riga vedono cambiare le colonne generate

## ⏭️ Chi riparte — aggiornato al 2026-12-04

**Riparte: nessuno. Chiuso e archiviato il 2026-12-04.** Il test 12 è verde col runner su dbdev (Tid, 2026-12-04);
la suite intera del 2026-12-03 vale per la chiusura (Q-5 **a**). Residui: i tre `COMMENT` lunghi di Q-2 (§4-bis), parte
dello sviluppo di chi riapre quelle funzioni; nessun debito. Il giro `-53` … `-67` è applicato su dbdev, committato e **mergiato in `Tito-dev`**
(PR #336, 2026-12-02). Riverificato sul catalogo di dbdev e dello scratch il 2026-12-04 (§5.8): i quattordici lettori
del BB sono intatti dopo i giri dei due giorni seguenti, e nessun guard nuovo confronta la riga intera. `/verifica-db` fatta (2026-12-02, §5.6): un guard sfuggito al censimento,
`config.trgfn_email_allegato_guard_solo_bozza`; ✅ **Q-3 a** (Tid, 2026-12-02): scritto `-67`, provato sullo scratch
(§5.7). Q-1 e Q-2 decise (§4-bis).
La regola è decisa (F-2 **a**, Tid, 2026-12-01): nel confronto fra la riga di prima e quella nuova le
colonne generate restano fuori, come le colonne tecniche. Nasce da F-2 di
[brief-db-storico-continuo-versioni-e-tabelle](brief-db-storico-continuo-versioni-e-tabelle.md) (§8.1), portato
qui perché quel brief possa chiudersi.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid | ✅ Il via al giro e il range: dal `20261201-53` (2026-12-02) | §4 | — |
| 2 | team DB | ✅ Censimento, BB, ritiro delle copie, pgTAP, guide e pagine `manual/`, prova sullo scratch (2026-12-02) | §3-bis, §5 | 1 |
| 2-bis | Tid | ✅ Q-1 **a** (il diff dell'audit, `-66`) e Q-2 come proposta (2026-12-02) | §4-bis | 2 |
| 3 | team DB | ✅ `/verifica-db` (2026-12-02): un guard in più (Q-3), il presidio 11 allargato | §5.6 | 2 |
| 3-bis | Tid | ✅ Q-3 **a** (2026-12-02): il guard sfuggito entra nel giro | §5.6 | 3 |
| 3-ter | team DB | ✅ Il changeSet di Q-3 (`-67`), test 10 a tredici funzioni, prova sullo scratch (2026-12-02) | §5.7 | 3-bis |
| 3-quater | Tid | ✅ Apply del `-67`, pgTAP col runner verdi, doc rigenerata (2026-12-02) | §5.7 | 3-ter |
| 4 | Tid | ✅ Apply, pgTAP col runner verdi, doc rigenerata; ✅ commit (sessione DB, 2026-12-02); ✅ push e PR #336, mergiata in `Tito-dev` (2026-12-02) | §5.5 | 3-quater |
| 4-bis | team DB | ✅ Analisi critica e riverifica sul catalogo (2026-12-04): nessuna regressione; Q-4 e Q-5 a Tid | §5.8 | 4 |
| 4-ter | Tid | ✅ Q-4 **a** (il test 12) e Q-5 **a** (la suite del 2026-12-03 basta) (2026-12-04) | §5.8 | 4-bis |
| 4-quater | team DB | ✅ Il test 12 nel pgTAP del giro, la guida dei trigger, prova sullo scratch (2026-12-04) | §5.9 | 4-ter |
| 4-quinquies | Tid | ✅ Il test 12 verde col runner su dbdev (2026-12-04) | §5.9 | 4-quater |
| 5 | team DB | ✅ Archiviazione in `work-done/2026/` (2026-12-04) | — | 4-quinquies |

**Decisioni aperte di Tid:** nessuna. ✅ Q-4 **a**, Q-5 **a** (2026-12-04). ✅ Q-3 **a** (2026-12-02). ✅ Q-1 **a**, Q-2 (2026-12-02). ✅ F-2 **a** (Tid, 2026-12-01).
**Da committare:** il test 12 (`db/pgtap/script/test-colonne-fuori-confronto-v1.sql`), `linee-guida-trigger`, l'archiviazione di questo brief (con i rimandi) e `PROJECT_CONTEXT.md` (2026-12-04).

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-01. **A chi:** Tid e team DB.
>
> **Brief vicini verificati** (2026-12-01, ricerca su «colonna generata», `attgenerated`, `GENERATED ALWAYS` in
> `work-in-progress/`):
> * [brief-db-storico-continuo-versioni-e-tabelle](brief-db-storico-continuo-versioni-e-tabelle.md): l'origine.
>   Ha estratto il BB delle colonne tecniche (`script.fn_colonne_tecniche`, blocco A1) che i guard usano, e ha portato
>   lo storico ad `AFTER` (giro C), che risolve lo stesso difetto per lo storico. Per i guard la strada non vale: devono
>   fermare la modifica prima che sia scritta. Si chiude prima di questo, che parte dal corpo vivo che lascia.
> * `brief-db-reseller`, `brief-db-revisione-anagrafiche`, `analisi-db-magazzino-carico-e-scarico`: nominano colonne
>   generate (`validita`, `id_fiscale_univoco_cf_piva`, una stringa leggibile), per altri temi. Nessuno tocca il
>   confronto della riga nei guard.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sul BB e su sette guard del censimento, 2026-12-01):
> `storicizzazione-tabelle`, nota `dbzero/storico/_tabelle-storico` (il BB); `emittenti-fiscali`,
> `generazione-cliente`, `gestione-delle-istanze-utility`, nota `anagrafiche/_emittente-del-billing-account`
> (`trgfn_prevent_modification_generic`); `gestione-contratti` (`trgfn_doc_testata_lock_fuori_bozza`). Esiti
> **preliminari**: si danno al giro, sul censimento completo. **Orfani**: `script.fn_colonne_audit`,
> `script.fn_doc_lock_regola`, `script.trgfn_righe_guard_esclusione_immutabile`, i guard dei listini e
> `catalogo.trgfn_uom_guard_storia`. Si guarda al giro se sono concetti del dominio o dettagli interni.

## 0. Il piano da percorrere

**Le decisioni**
- [x] F-2 **a**: le colonne generate fuori dal confronto della riga, come le tecniche (Tid, 2026-12-01)

**Il giro**
- [x] Il via e il range (Tid, 2026-12-02: dal `20261201-53`)
- [x] Censimento sul corpo vivo: quali guard confrontano la riga intera (o una sua parte che contiene colonne
  generate), su quali tabelle, e in che direzione sbagliano (§3-bis, 2026-12-02)
- [x] pgTAP rossi: un salvataggio identico, e un cambio vero, su una tabella con colonne generate: i due guard
  generici sul comportamento, gli altri dieci sulla forma (§5.2, 2026-12-02)
- [x] Il BB: l'elenco delle colonne fuori dal confronto per una tabella; le copie si ritirano nello stesso giro, la
  sezione `BEFORE` dello storico compresa (§5.1: `-53` … `-65`, 2026-12-02)
- [x] Guide, note, pagine `manual/`; prova sullo scratch e regressione (§5.3, §5.4, 2026-12-02)
- [x] Q-1 **a** e Q-2 (Tid, 2026-12-02, §4-bis); Q-1 nel giro col `-66`
- [x] `/verifica-db` (2026-12-02, §5.6)
- [x] Q-3 **a** (Tid, 2026-12-02)
- [x] Il changeSet di Q-3 (`-67`) su `config.trgfn_email_allegato_guard_solo_bozza`, il test 10 a tredici funzioni, la prova (2026-12-02, §5.7)
- [x] Apply del `-67`, pgTAP col runner verdi, doc rigenerata (Tid, 2026-12-02)
- [x] Apply, pgTAP col runner verdi, doc rigenerata (Tid, 2026-12-02)
- [x] Commit (sessione DB, 2026-12-02)
- [x] Push e PR (Tid, PR #336 mergiata in `Tito-dev`, 2026-12-02)
- [x] Analisi critica e riverifica sul catalogo (2026-12-04, §5.8)
- [x] Q-4 **a** e Q-5 **a** (Tid, 2026-12-04)
- [x] Il test 12, la guida dei trigger, prova sullo scratch (2026-12-04, §5.9)
- [x] Il test 12 verde col runner su dbdev (Tid, 2026-12-04)
- [x] Archiviazione (2026-12-04)

## 1. Il problema, sul modello

Una colonna **generata** la calcola il database dalle altre colonne della riga. PostgreSQL la calcola **dopo** i
trigger `BEFORE`: in un `BEFORE UPDATE`, la riga nuova (`NEW`) la porta vuota, la riga di prima (`OLD`) col valore
salvato. Un guard `BEFORE` che si chiede «la modifica cambia qualcosa?» confrontando le due righe intere vede quindi
cambiare la colonna generata **sempre**, anche quando l'utente salva la riga identica.

Il guard che sbaglia di più è quello di immutabilità: «questa riga non si tocca più» (un contratto fuori bozza, una
versione di listino pubblicata). Un salvataggio identico, che deve passare, viene rifiutato.

Il fatto è provato per lo storico (il civico, `indirizzo_normalizzato`, §8.1 del brief d'origine). Per lo storico la
cura è stata l'`AFTER`. Un guard deve fermare la modifica prima che sia scritta, quindi resta `BEFORE`, e la cura è
nel confronto.

## 2. La decisione

✅ **F-2 a** (Tid, 2026-12-01): una colonna generata è funzione delle altre colonne della riga. Se nessuna di quelle
cambia, non cambia nemmeno lei, quindi lasciarla fuori dal confronto non nasconde nessun cambio vero. È lo stesso
argomento delle colonne tecniche. Strada scartata: (b) un limite dichiarato, perché il rifiuto sbagliato arriva
all'utente.

## 3. Fatti di struttura (catalogo dello scratch, 2026-12-01)

Ricerca larga, da restringere al giro: le funzioni trigger PL/pgSQL il cui corpo contiene `to_jsonb(OLD)` e
`to_jsonb(NEW)`, montate `BEFORE` su una tabella con colonne generate. Sono 12 funzioni, su 22 coppie funzione-tabella:

| Funzione | Tabelle (colonne generate) |
| --- | --- |
| `vendite.trgfn_doc_testata_lock_fuori_bozza`, `trgfn_doc_guard_annullo_con_legami`, `trgfn_doc_guard_chiusura_sorgente` | `vendite.contratti` (`validita`, `partecipa_overlap_snapshot`) |
| `vendite.trgfn_listini_versioni_guard_per_stato`, `trgfn_listini_righe_comp_guard_immutabilita_v5` | `vendite.listini_versioni`, `listini_righe_componenti` (`validita`) |
| `script.trgfn_prevent_modification_generic` | `anagrafiche.billing_account`, `documenti.template_asset` (`validita`) |
| `script.trgfn_doc_stato_solo_dal_verbo`, `script.trgfn_guard_emittente_scope` | `vendite.contratti`, `listini_versioni` |
| `dbops.trgfn_prevent_deactivate_if_children` | `anagrafiche.soggetti`, `indirizzi_dettaglio`, `soggetti_titoli_iva`, … |
| `catalogo.trgfn_uom_guard_storia`, `script.trgfn_righe_guard_articolo_ammesso`, `script.trgfn_seed_primo_impianto` | `catalogo.articoli_uom_operativa`, `vendite.promo_articoli`, `config.utilities_tipi_ruolo` |

⚠️ **Non è ancora un elenco di difetti**: la ricerca dice che il corpo serializza le due righe, non che le confronti
intere. Alcuni guard confrontano solo certe chiavi, o serializzano per scrivere un contesto d'errore. Il censimento
del giro legge il corpo di ognuno e dà l'esito: sbaglia (pgTAP rosso), non sbaglia (perché). L'elenco è una
fotografia datata, e il numero non decide niente: la regola vale anche se sbaglia un guard solo, anche su una tabella
che oggi non ha colonne generate.

## 3-bis. Il censimento sul corpo vivo (catalogo dello scratch `zeroerp_ruoli`, 2026-12-02)

Letti i corpi (`pg_get_functiondef`) di ogni funzione che confronta `OLD` e `NEW` serializzati, legge
`script.fn_colonne_tecniche` o `attgenerated`, montata `BEFORE`. La ricerca del §3 guardava solo le tabelle che
**oggi** hanno colonne generate; la regola vale per il guard, non per la tabella (regola zero), quindi qui entrano anche
i guard montati su tabelle che oggi non ne hanno: la prima colonna generata aggiunta li rompe.

**A — Sbagliano appena la tabella ha una colonna generata.** Confrontano la riga intera togliendo le sole tecniche:
una generata, vuota in `NEW`, risulta cambiata, e un salvataggio identico (o una modifica ammessa) è rifiutato.

| Funzione | Come confronta |
| --- | --- |
| `script.trgfn_righe_guard_esclusione_immutabile` | `jsonb_each(to_jsonb(NEW) - tecniche)` contro `OLD` |
| `script.trgfn_righe_guard_pending` | `to_jsonb(OLD) - ammesse` contro `NEW` (ammesse = tre colonne + tecniche) |
| `vendite.trgfn_doc_righe_lock_fuori_bozza` | `v_cambiate` da `jsonb_each`; nel ramo «eccezione fuori bozza» ferma ogni cambiata non ammessa e non tecnica |
| `vendite.trgfn_listini_righe_guard_stato` | la porta della rettifica: `to_jsonb(NEW) - (prezzo, meta, tecniche)` |
| `anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update` | la prima colonna cambiata fuori dalle tecniche |
| `pagamenti.trgfn_sistemazioni_guard_transizione` | il varco: `to_jsonb(NEW) - ammesse` |
| `pratiche.trgfn_template_flussi_guard_immutabile` | `to_jsonb(NEW) - descrizione - tecniche` |

**B — Hanno già la copia, scritta per nome.** Funzionano oggi perché `validita` è scritta a mano fra le colonne
libere: una seconda generata, o una rinomina, li rompe.
`vendite.trgfn_listini_versioni_guard_per_stato`, `vendite.trgfn_listini_righe_comp_guard_immutabilita_v5`.

**C — Hanno già la copia, letta dal catalogo.** `script.trgfn_storico_generic` (la sezione per il montaggio
`BEFORE`, `20261130-01`) e `script.trgfn_seed_primo_impianto` (le colonne dell'installazione «per riga»:
`attgenerated = ''`). Sono le due occorrenze che fanno scattare la regola del 2.

**D — Confronta tutto, decide su colonne nominate.** `vendite.trgfn_doc_testata_lock_fuori_bozza`: `v_cambiate`
contiene anche le generate (su `vendite.contratti`, `validita` e `partecipa_overlap_snapshot`), ma la decisione
della testata guarda solo le colonne del montaggio, e nessun montaggio ne nomina una. Oggi non sbaglia; legge il BB
perché l'elenco delle colonne cambiate abbia una regola sola in tutta la famiglia.

**E — Non sbagliano.** Confrontano una colonna con nome, o serializzano la riga per leggerne un valore o scrivere il
contesto dell'errore: `script.trgfn_doc_stato_solo_dal_verbo` (la sola colonna di stato),
`script.trgfn_guard_emittente_scope`, `vendite.trgfn_doc_guard_annullo_con_legami`,
`vendite.trgfn_doc_guard_chiusura_sorgente`, `dbops.trgfn_prevent_deactivate_if_children`,
`catalogo.trgfn_uom_guard_storia` (`attivo`, `valido_al`), `script.trgfn_prevent_modification_generic`,
`script.trgfn_lock_columns` (le colonne del registro), `script.trgfn_default_emittente_fiscale`,
`script.trgfn_guard_utility_tipo_ruolo_by_cols`, `vendite.trgfn_attivita_fatturabili_guard_commessa`,
`script.trgfn_righe_guard_articolo_ammesso`, `vendite.trgfn_doc_snapshot_da_stato`,
`script.trgfn_doc_stato_iniziale`, `script.trgfn_guard_sorgente`.

**F — Sfuggito al censimento** (`/verifica-db`, 2026-12-02; Q-3, §5.6).
`config.trgfn_email_allegato_guard_solo_bozza`, `BEFORE` su `config.email_allegato`: la porta dell'aggancio al log
confronta la riga intera, `(to_jsonb(NEW) - 'email_log_id') = (to_jsonb(OLD) - 'email_log_id')`. È della classe A:
la prima colonna generata della tabella chiude la porta, e l'aggancio di una mail già inviata viene rifiutato. Il
filtro del censimento (chi legge già le tecniche o `attgenerated`) non lo vedeva, perché non toglie nemmeno le tecniche.

**Fuori dal perimetro, col perché.**
* `vendite.fn_doc_porta_ritiro_ammette`: riceve l'elenco delle cambiate dal chiamante
  (`trgfn_doc_righe_lock_fuori_bozza`, che dopo il giro lo passa già senza generate); non confronta righe.
* `config.fn_pannello_colonne_scrivibili`: esclude già le generate, per un'altra domanda («che cosa si può
  scrivere»), non «che cosa è cambiato».
* ⚠️ Superato da Q-1 **a** (§4-bis): `script.fn_audit_summary` entra nel giro (`-66`). Il testo di prima:
  confronta due **versioni dello storico**, non `OLD` e `NEW` di un trigger. Dal giro C le versioni si scrivono
  `AFTER`, con le generate calcolate; quelle scritte prima (storico `BEFORE`) le portano vuote, e il diff fra una
  versione vecchia e una nuova le conta come cambiate.

## 4. Il giro, a grandi linee

* **Il BB.** Oggi `script.fn_colonne_tecniche()` dà le colonne che il database riscrive a ogni salvataggio. Al
  confronto di una riga servono quelle **più** le colonne generate di **quella** tabella: è una domanda sulla tabella,
  non una costante. La sezione `BEFORE` di `script.trgfn_storico_generic` la calcola già sul posto (`pg_attribute.attgenerated`,
  `20261130-01`): con i guard diventa la seconda occorrenza, e per la regola del 2 si estrae in un BB in `script` che
  prende la tabella (`TG_RELID`), letto dallo storico e dai guard. La forma e il nome li propone il giro.
* **Il ritiro delle copie**, nello stesso giro: i guard che confrontano la riga leggono il BB al posto della loro
  esclusione.
* **pgTAP**, rossi prima dei changeSet: il salvataggio identico passa; un cambio vero di una colonna da cui la
  generata deriva è ancora visto (il guard non diventa cieco).

## 4-bis. Le domande aperte del giro (2026-12-02)

* ✅ **Q-1 — Il diff dell'audit fra versioni vecchie e nuove.** Deciso **a** (Tid, 2026-12-02): `-66` (§5.1). `script.fn_audit_summary` confronta due versioni dello
  storico togliendo le sole tecniche. Le versioni scritte prima del giro C (storico `BEFORE`) portano le generate
  vuote, quelle nuove calcolate: il diff fra le due conta le generate come cambiate. Non è un guard e non rifiuta
  niente; è un riepilogo di lettura che esagera. Proposta: (a) il diff toglie anche le generate della tabella di
  origine, con lo stesso BB (una regola sola, F-2 a vale anche qui); (b) lo si lascia, e il debito si scrive nella
  pagina `manual/` della funzione.
* ✅ **Q-2 — Tre `COMMENT` lunghi incompleti.** Decisa la proposta (Tid, 2026-12-02): si riscrivono quando un
  cantiere riapre quelle funzioni. È un residuo «parte dello sviluppo» di chi le riapre, non un brief nuovo. I commenti di `vendite.trgfn_doc_righe_lock_fuori_bozza`,
  `pagamenti.trgfn_sistemazioni_guard_transizione` e `script.trgfn_seed_primo_impianto` dicono «tolte le colonne
  tecniche»: dopo il giro tolgono anche le generate. Non sono falsi, sono incompleti; ma riscriverli vuol dire
  toglierne tutta la cronaca (`rev …`, nomi di brief), che il cancello `guardrail_comment_al_presente` non lascia
  passare in un `COMMENT` nuovo. Proposta: si riscrivono al presente quando un cantiere riapre quelle funzioni, come
  il resto del debito dei `COMMENT` (linee-guida-sql §5d). I tre corti, che il giro rendeva falsi
  (esclusione, riga in attesa, versione di listino), sono riscritti in `-56`, `-61`, `-62`.

## 5. Il giro scritto (2026-12-02)

### 5.1 I changeSet

| changeSet | Oggetto | Che cosa |
| --- | --- | --- |
| `20261201-53` | `script.fn_colonne_fuori_confronto(oid)` | Il BB: le tecniche più le generate della tabella. `pg_class.oid%TYPE`, `BEGIN ATOMIC` (pg_depend sulle tecniche), STABLE, PARALLEL SAFE, INVOKER, non solleva |
| `-54` | `script.trgfn_storico_generic` | La sezione `BEFORE` legge il BB al posto di `attgenerated`; `AFTER` resta sulle tecniche |
| `-55` | `script.trgfn_seed_primo_impianto` | Le cambiate si contano fuori dal BB in tutte le forme (prima: le generate tolte solo «per riga») |
| `-56` | `vendite.trgfn_listini_versioni_guard_per_stato` | Libere = BB + stato; `validita` scritta a mano esce; `COMMENT` corretto |
| `-57` | `vendite.trgfn_listini_righe_comp_guard_immutabilita_v5` | Porta della chiusura: fuori `valido_al` e il BB; `validita` scritta a mano esce |
| `-58` | `vendite.trgfn_listini_righe_guard_stato` | Porta della rettifica: fuori prezzo, meta e il BB |
| `-59` | `vendite.trgfn_doc_testata_lock_fuori_bozza` | Cambiate fuori dal BB; il log prende `NULL::uuid` (era il `tx_id` della riga) |
| `-60` | `vendite.trgfn_doc_righe_lock_fuori_bozza` | Cambiate fuori dal BB; il log prende `NULL::uuid` (era il `tx_id` della riga) |
| `-61` | `script.trgfn_righe_guard_pending` | Allowlist con il BB; `COMMENT` corretto |
| `-62` | `script.trgfn_righe_guard_esclusione_immutabile` | Ammesse = il BB; `COMMENT` corretto (diceva «le sole tecniche») |
| `-63` | `anagrafiche.trgfn_istanze_dati_precontrattuali_protect_update` | La prima cambiata si cerca fuori dal BB |
| `-64` | `pagamenti.trgfn_sistemazioni_guard_transizione` | Il varco: ammesse con il BB |
| `-65` | `pratiche.trgfn_template_flussi_guard_immutabile` | Il confronto toglie descrizione e il BB |
| `-66` | `script.fn_audit_summary` | Q-1 a: il diff toglie il BB della madre (schema da `origine_schema`, `NOT NULL` in tutte le 170 shadow; nome dalla shadow); una madre che non c'è più dà le sole tecniche. Firma ri-ancorata, `COMMENT` corretto |
| `-67` | `config.trgfn_email_allegato_guard_solo_bozza` | Q-3 a (§5.6): la porta dell'aggancio al log toglie `email_log_id` e il BB. `COMMENT` invariato (resta vero; Q-2) |

Ogni changeSet di ritiro parte dal corpo vivo (`pg_get_functiondef` sullo scratch, 2026-12-02) con sostituzioni
esatte, e il rollback è il corpo vivo (più il `COMMENT` vivo dove cambia).

### 5.2 I pgTAP

* Nuovo `script/test-colonne-fuori-confronto-v1` (11 test): il BB (forma, pg_depend, tabella con e senza generate,
  oid qualunque); i due guard generici montati su una tabella temporanea con una generata: il salvataggio identico
  passa, il cambio della colonna da cui deriva la generata è rifiutato; due presidi sulla forma (le tredici funzioni
  leggono il BB, `-67` compreso; nessun corpo cerca le generate da sé). Gli altri undici guard sono scritti per la loro
  tabella: li copre il presidio sulla forma, dichiarato tale.
* Adeguato `script/test-colonne-tecniche-e-audit-v1`, test 6: nove delle copie ritirate allora (otto guard e il
  diff dell'audit) ora leggono il BB nuovo, che legge le tecniche.
* Nuovo `storico/test-audit-summary-colonne-generate-v1` (5 test, runner owner come il fratello delle tecniche):
  la generata vuota e poi calcolata non è un cambio; il cambio di `valido_dal` sì, da solo; una madre che non
  esiste rimette la generata nel diff. Rosso senza `-66`, verde con.

### 5.3 La prova sullo scratch (`zeroerp_ruoli`, 2026-12-02)

* Rosso prima del ritiro, col solo BB (`-53`): 6 e 8 rossi (il salvataggio identico rifiutato dai guard di oggi),
  10 e 11 rossi (la forma). Il difetto è provato.
* Con `-66`: i tre pgTAP del diff dell'audit e i due vicini (`audit_sources`) invariati o verdi; i due del giro
  ripassati verdi.
* Con tutto il giro: 11/11; anche col `search_path` del runner (`PGOPTIONS`).
* Regressione: 110 pgTAP vicini (quelli che nominano le funzioni ricreate, i loro codici d'errore, lo storico, il
  seed, e tutti i `pagamenti/`), senza e con l'estratto: conteggi identici in 108; gli altri due sono i test del
  giro, rossi senza e verdi con.
* `guardrail_forme_changeset` (13 file), `guardrail_comment_al_presente`, `guardrail_pgtap_testo_catalogo`,
  `guardrail_pgtap_preambolo`: puliti.

### 5.4 Guide e note

`scripts/guide_coinvolte.py` sui tredici changeSet (36 guide e note: i corpi interi nominano molti oggetti). Lette
quelle che descrivono un confronto della riga:
* `linee-guida-trigger` **indietro**: non diceva che un `BEFORE` vede le generate vuote. Aggiunta la regola in «`BEFORE`
  e `AFTER`: che cosa vede il trigger» e la voce in checklist;
* `storicizzazione-tabelle` **indietro** sul montaggio `BEFORE`: ora rimanda al BB, e il BB è nel «Vedi anche».
  Il resto (montaggio `AFTER`, generate nel confronto) **coerente**;
* nota `dbzero/storico/_tabelle-storico` e `automazione-db` (storico `AFTER`, seed) **coerenti**;
* `modello-documento-di-vendita`, `gestione-contratti`, `gestione-listini`, `gestione-preventivi`, `gestione-ddt`
  **coerenti**: dicono che cosa si blocca e in che stato, non come si confronta la riga;
* le altre (permessi, messaggi d'errore, configurazione…) arrivano dagli oggetti citati nei corpi, che il giro non
  tocca: **coerenti**.
Pagine `manual/` corrette: `script/manual/trgfn_storico_generic`, `pratiche/manual/trgfn_template_flussi_guard_immutabile`.
Il BB nuovo non è orfano: lo citano la guida dello storico e le linee guida dei trigger.

### 5.5 L'apply (dbdev, 2026-12-02)

Apply, pgTAP col runner verdi e doc rigenerata: Tid. Verificati sul catalogo di dbdev dalla sessione DB: i
quattordici changeSet `-53` … `-66` eseguiti (17:14); il BB `script.fn_colonne_fuori_confronto` presente; le dodici
funzioni trigger chiamano `script.fn_colonne_fuori_confronto(TG_RELID)`, e `script.fn_audit_summary` legge il BB; la
pagina auto-generata del BB c'è (`dbzero/script/funzioni/fn_colonne_fuori_confronto`), e quelle delle tredici funzioni
ricreate sono rigenerate.

### 5.6 La verifica (`/verifica-db`, 2026-12-02)

Il giro è applicato su dbdev e sullo scratch e non è pushato: una correzione ai `-53` … `-66` vuole un changeSet nuovo.

* **Meccanica.** Numeri senza doppi, nome, `id` e `logicalFilePath` allineati, un changeSet per file; proprietà fuori
  dal corpo invariate (§13.7); rollback al corpo e al `COMMENT` di prima; `COMMENT` riscritti al presente (§5d).
* **Censimento.** Riletto sul catalogo di dbdev con un filtro più largo del §3-bis: ogni corpo che serializza `OLD`
  e `NEW`, che confronta `OLD IS [NOT] DISTINCT FROM NEW`, o che passa la riga a `row_to_json`/`hstore`. Diciassette
  funzioni in più: sedici leggono colonne con nome o non confrontano (`ui.trgfn_preset_riga_tocca_preset`, che
  confronta la riga intera, è montato `AFTER`); una sbaglia, `config.trgfn_email_allegato_guard_solo_bozza` (§3-bis F).
* **Capability (§12).** `script.fn_doc_lock_colonna_bloccata` è letta dai guard del lock e dalle capability
  `script.fn_doc_colonna_modificabile`/`fn_doc_riga_modificabile`: i guard le passano le cambiate già senza generate,
  le capability la colonna chiesta. Stessa check, nessuna divergenza raggiungibile.
* **`script.fn_audit_summary`.** `origine_schema` è `NOT NULL` per costruzione (`dbops.fn_ensure_storico_table`), e la
  shadow ha il nome della madre per modello (guida dello storico): `format('%I.%I', …)` non incontra un `NULL`.
* **pgTAP.** Il presidio 11 di `script/test-colonne-fuori-confronto-v1` riconosceva una grafia sola della copia
  (`attgenerated <> ''`): ora anche `!=`, `= 's'`, `IN (…)` e `is_generated = 'ALWAYS'`; l'esclusione
  (`attgenerated = ''`, le colonne scrivibili) resta fuori. Sullo scratch 11/11.
* **Guide.** `guide_coinvolte.py` dà il BB fra gli orfani perché salta le guide del perimetro, e
  `storicizzazione-tabelle` lo è: la guida lo cita, il BB non è orfano.

**Q-3 — Il guard sfuggito.** (a) Un changeSet nuovo nel giro (`20261201-67` o il primo libero) porta la porta
dell'aggancio a `to_jsonb(NEW) - 'email_log_id' - script.fn_colonne_fuori_confronto(TG_RELID)`, e la porta toglie
anche le tecniche, che oggi confronta. Il guard è scritto per `config.email_allegato`: entra nell'elenco del presidio
sulla forma (test 10 di `script/test-colonne-fuori-confronto-v1`, che diventa di tredici funzioni), come gli altri
dieci; (b) un giro dopo, col debito scritto qui. Proposta: (a), perché la regola F-2 a vale per il guard e il giro esiste per ritirare le copie.
✅ **Deciso (a)** (Tid, 2026-12-02).

### 5.7 Q-3: il `-67` (2026-12-02)

* Il corpo parte da quello vivo (`pg_get_functiondef`, identico su scratch e dbdev), con una sostituzione sola: la porta
  dell'aggancio; il rollback è il corpo vivo. `COMMENT` invariato: «un UPDATE che cambia solo `email_log_id`» resta
  vero, e il commento lungo con la sua storia si riscrive quando un cantiere lo riapre (Q-2).
* `config.email_allegato` oggi non ha né tecniche né generate: il BB non toglie niente, e il comportamento non cambia.
  Il guard è scritto per la tabella (`%ROWTYPE`): lo copre il presidio sulla forma (test 10), come gli altri undici.
* Guide (`guide_coinvolte.py --oggetti` sul guard e sulla tabella): `gestione-mail` e la pagina
  `config/manual/email_allegato` dicono che cosa si blocca e che l'aggancio passa, non come si confronta la riga:
  **coerenti**. Il guard non lo cita nessuna guida: è un dettaglio interno della regola «solo in bozza», che la pagina
  della tabella descrive.
* Prova sullo scratch: `script/test-colonne-fuori-confronto-v1` da 10/11 (il test 10 rosso) a 11/11;
  `config/test-email-guard-solo-bozza` 13/13 senza e con (l'aggancio passa, il resto fuori bozza no);
  `rls/test-rls-email-ambito-reparto-operatore` 7 ok / 15 not ok senza e con (rossi da owner, per costruzione).

### 5.8 Analisi critica alla ripresa (catalogo di dbdev e dello scratch, 2026-12-04)

Fra il merge (PR #336, 2026-12-02) e oggi altri giri hanno ricreato funzioni trigger: la bonifica del `tx_id` dei
guard (`vendite`, `script`, `pratiche`, `anagrafiche`), il guard generato della chiave verso un padre (`a09`,
`script.trgfn_padri_esistenti`), i guard d'immutabilità di `documenti` in `a05`. Un `CREATE OR REPLACE` ripartito da
un corpo vecchio avrebbe fatto regredire il ritiro in silenzio. Riletto il catalogo.

* **Il ritiro tiene.** Le quattordici funzioni (`-54` … `-67`) chiamano ancora `script.fn_colonne_fuori_confronto`, su
  dbdev e sullo scratch.
* **Nessun guard nuovo confronta la riga intera.** Filtro largo come al §5.6, sulle funzioni montate `BEFORE UPDATE`
  che non leggono il BB: ventidue nomi che il §3-bis non elencava, tutti della classe E. Leggono una colonna con nome
  (`to_jsonb(NEW) ->> v_col_fk`, la colonna di stato), passano la riga a un BB (`script.trgfn_padri_esistenti`,
  `script.trgfn_doc_righe_guard_data_consegna`), confrontano un elenco dichiarato
  (`catalogo.trgfn_articoli_guard_struttura_se_usato`: le colonne di `catalogo.fn_articolo_colonne_struttura()`,
  nessuna generata, e se un giorno lo fosse sarebbe un errore della dichiarazione, non del confronto), oppure
  bloccano ogni modifica senza confrontare (`vendite.trgfn_fattura_satellite_guard_congelamento`,
  `pratiche.trgfn_template_flussi_figli_guard_immutabile`).
* **Nessuna copia nuova del BB.** Oltre a `config.fn_pannello_colonne_scrivibili` legge `attgenerated`
  `dbops.fn_codice_maiuscolo_perimetro`, con `attgenerated = ''`: esclude le generate da ciò che si scrive, è l'altra
  domanda che il presidio 11 lascia fuori di proposito.
* **Le tecniche lette da sole.** Fuori dal BB le leggono tre funzioni, nessuna montata come trigger:
  `script.fn_colonne_audit`, `vendite.fn_doc_porta_ritiro_ammette` (fuori perimetro, §3-bis) e
  `script.fn_doc_lock_regola`, che le mette nella regola del lock (`colonne_tecniche`) per
  `script.fn_doc_lock_colonna_bloccata`. Già esaminato al §5.6 (capability): stesso esito, nessuna divergenza
  raggiungibile.

**Il punto debole: il presidio guarda indietro.** Il test 10 è un elenco chiuso di tredici funzioni; il test 11
ferma chi cerca le generate da sé. Un guard **nuovo** scritto sul modello di prima del giro,
`to_jsonb(NEW) - script.fn_colonne_tecniche()` (classe A), non lo ferma nessuno: lo dice solo la regola scritta in
`linee-guida-trigger`. È la strada più probabile del difetto, perché il modello vecchio sta ancora in decine di YAML.
La regola F-2 a vale per il guard (regola zero), quindi il suo presidio deve valere anche per i guard di domani.

**Q-4 — Il presidio della classe A.** (a) Un test 12 nel pgTAP del giro: nessuna funzione **montata come trigger**
legge `script.fn_colonne_tecniche` senza leggere anche il BB. Oggi zero eccezioni (le tre lettrici non sono trigger),
quindi il test nasce senza elenco di deroghe; (b) nessun presidio, la regola resta affidata alla guida. La classe F
(la riga intera meno una chiave con nome, senza nemmeno le tecniche) resta senza presidio in tutte e due le strade:
la sua forma (`to_jsonb(NEW) - 'col'`) è anche quella di chi scrive il contesto dell'errore
(`vendite.trgfn_tipi_indirizzi_only_allowed`), e un test che li separa per grafia sarebbe rumore. Proposta: (a).

**Q-5 — La suite intera prima di archiviare.** Tid l'ha lanciata su dbdev il 2026-12-03 (Q-PI-2 di
`brief-db-padre-inesistente-prima-della-fk`), dopo l'apply del `-53` … `-67` (2026-12-02), ed era verde: comprende i
due pgTAP del giro. Da allora le funzioni del giro non sono cambiate (sopra). Proposta: (a) vale per l'archiviazione;
se Q-4 è (a), basta il nuovo test 12 lanciato col runner; (b) si rilancia.
✅ **Decise Q-4 (a) e Q-5 (a)** (Tid, 2026-12-04).

### 5.9 Il test 12 (2026-12-04)

* `script/test-colonne-fuori-confronto-v1` passa a `plan(12)`. Il test 12: nessuna funzione montata con un trigger
  `BEFORE` (non interno) ha nel corpo `fn_colonne_tecniche` senza `fn_colonne_fuori_confronto`. Una funzione montata
  solo `AFTER` resta fuori: vede le generate calcolate. Legge `prosrc`, come il 10 e l'11: non dipende dal
  `search_path`. La testata del test dichiara che cosa non vede: la riga intera senza nemmeno le tecniche (classe F),
  e chi legge le tecniche attraverso un'altra funzione.
* Prova sullo scratch (`scripts/prova_changeset.py`): così com'è, 12/12. Con un changeSet costruito nello scratchpad
  (una tabella, un guard montato `BEFORE UPDATE` che confronta `to_jsonb(NEW) - script.fn_colonne_tecniche()` con
  `OLD`, la forma di prima del giro): 11 ok, rosso il solo 12. Catalogo identico prima e dopo.
* `guardrail_pgtap_preambolo`, `guardrail_pgtap_testo_catalogo`: puliti.
* Guide (`guide_coinvolte.py` sul test): `storicizzazione-tabelle`, `pgtap-come-si-scrive-un-test`, nota
  `dbzero/storico/_tabelle-storico` **coerenti** (il test non cambia comportamento). `linee-guida-trigger` **indietro**:
  diceva «lo presidia» senza dire che cosa il presidio ferma; ora lo dice, e dice che la classe F resta a chi scrive.
  Gli orfani (`config.trgfn_email_allegato_guard_solo_bozza`, i due `script.trgfn_righe_guard_*`) sono dettagli interni,
  già dati così al §5.7.

## Registro

| Data | Chi | Che cosa |
| --- | --- | --- |
| 2026-12-01 | Tid | F-2 **a**, da `brief-db-storico-continuo-versioni-e-tabelle` §8.1: le colonne generate fuori dal confronto della riga nei guard. Brief aperto, non iniziato, perché il brief d'origine possa chiudersi |
| 2026-12-02 | Tid | Il via al giro, dal `20261201-53`; «usa %type»: il parametro del BB è ancorato a `pg_class.oid%TYPE` |
| 2026-12-02 | DB | Censimento sul corpo vivo (§3-bis): sette guard sbagliano appena la tabella ha una generata, due hanno la copia per nome, due la copia dal catalogo. Il giro (§5): BB `-53`, ritiro `-54` … `-65`, pgTAP nuovo e adeguato, guide e pagine `manual/`; prova sullo scratch verde, 110 vicini invariati. Q-1 e Q-2 a Tid (§4-bis) |
| 2026-12-02 | Tid, DB | Q-1 **a**: il diff dell'audit toglie anche le generate (`-66`, pgTAP `storico/test-audit-summary-colonne-generate-v1`); Q-2 come proposta: i tre `COMMENT` lunghi si riscrivono quando un cantiere riapre le funzioni |
| 2026-12-02 | Tid | Apply su dbdev, pgTAP col runner verdi, doc rigenerata; verificato sul catalogo dalla sessione DB (§5.5). Restano commit e PR; `/verifica-db` non risulta fatta |
| 2026-12-02 | DB (`/verifica-db`) | Meccanica, capability e guide coerenti; presidio 11 allargato a ogni grafia della copia; un guard sfuggito al censimento, `config.trgfn_email_allegato_guard_solo_bozza`: Q-3 a Tid (§5.6) |
| 2026-12-02 | Tid | Q-3 **a**: il guard dell'allegato email entra nel giro con un changeSet nuovo, in una sessione DB nuova |
| 2026-12-02 | DB | Q-3: `-67` su `config.trgfn_email_allegato_guard_solo_bozza`, test 10 a tredici funzioni; prova sullo scratch verde, vicini invariati (§5.7). Restano apply, pgTAP col runner e doc rigenerata (Tid) |
| 2026-12-02 | Tid, DB | Apply del `-67`, pgTAP col runner verdi, doc rigenerata (Tid); il giro `-53` … `-67` committato dalla sessione DB. Restano push e PR, poi l'archiviazione |
| 2026-12-04 | DB | Ripresa: PR #336 già mergiata in `Tito-dev` (2026-12-02), testata allineata. Analisi critica sul catalogo (§5.8): i quattordici lettori del BB intatti dopo la bonifica del `tx_id`, `a09` e `a05`; nessun guard nuovo confronta la riga intera; nessuna copia nuova. Il presidio guarda solo indietro: Q-4 (test 12, classe A) e Q-5 (la suite del 2026-12-03) a Tid |
| 2026-12-04 | Tid, DB | Q-4 **a** e Q-5 **a**. Il test 12 scritto e provato sullo scratch (12/12; rosso il solo 12 col guard della vecchia forma costruito), la regola della guida dei trigger dice che cosa il presidio ferma (§5.9). Restano il runner su dbdev e il commit, poi l'archiviazione |
| 2026-12-04 | Tid, DB | Il test 12 verde col runner su dbdev (Tid). Chiusura: brief archiviato in `work-done/2026/`, rimandi e PROJECT_CONTEXT aggiornati. Residuo: i tre `COMMENT` di Q-2, parte dello sviluppo di chi riapre le funzioni; la classe F senza presidio è un limite dichiarato nella guida dei trigger, non un debito |
