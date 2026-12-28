# Brief DB — Revisione dello schema `documenti`: la documentazione, i difetti di codice, i metadati

## ⏭️ Chi riparte — aggiornato al 2026-11-17 (✅ chiuso e archiviato)

**Riparte: nessuno.** Il brief è chiuso il 2026-11-17: i sei giri sono applicati e committati, le ricadute BE
chiuse (BE20-BE23 al §16.7), il brief in `work-done/`. Resta da committare il lavoro BE del §16.7. Il giro 6 (§16: il numero della versione dal database, l'azienda della risorsa ferma,
`20261116-23 … -25`) è applicato il 2026-11-17 con `ci_apply` e i pgTAP verdi (§16.5), e committato con la doc
auto-generata in `5172bacdf`. Il resto è fatto e committato: le ricadute BE del giro 5 e BE8 in `52eac53667`
(§15.10), la doc auto-generata del giro 5 in `9a6db84d2b`, lo script di Q11 lanciato su dbdev. Il giro 5 («pulizia e metadati»: Q16-Q19;
`20261116-10 … -16`) è verificato da `/verifica-db`, applicato il 2026-11-17 con i pgTAP verdi e committato (§15);
l'arrivo è verificato dalla sessione BE il 2026-11-17 (§15.9: nessuna rottura). Il giro 4 («risoluzione, scarto,
asset»: D5, D9, D19, Q13; `20261116-05 … -09`) è applicato il 2026-11-16 con i pgTAP verdi e committato in
`90eb95a09a`, con la doc auto-generata rigenerata. I giri 1, 2 e 3 sono applicati e committati (§11, §12, §13; il giro
3 in `3367e5146e`). Le ricadute BE/FE dei giri 1-4 sono fatte e committate (§11.6, §12.7, §14.8; giri 3 e 4 in
`36fca6d3a`). Delle due richieste del BE al team DB (§14.8), R2 è chiusa dal giro 5 e R1 è aperta (§15.9). Q13-Q15 e
la segnalazione di §9 sono decise (2026-11-16).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Giro 0: le 36 pagine `manual/` allo standard (31 riscritte, 5 nuove), la guida `documenti-e-stampe` riallineata | §8 | — |
| 2 | ✅ sessione DB | Censimento in sola lettura: difetti, metadati, pgTAP, ricadute BE | §3-§6 | — |
| 3 | ✅ Tid | Le decisioni Q1-Q12 | §7 | 2 |
| 4 | ✅ Tid | Doc auto-generata rigenerata: le 5 pagine nuove sono nelle schede, l'indice ha le descrizioni nuove (verificato il 2026-11-14) | §8.3 | 1 |
| 5 | ✅ Tid | Lo script di Q11 lanciato a mano su dbdev il 2026-11-17 (riscritto in SQL puro per pgAdmin, sulle tre tabelle che dopo Q14 hanno ancora `storicizza`): 10 modelli, 40 versioni, 1 asset, nessuna riga rimasta a `false` | [sql-una-tantum-storicizza-documenti-dbdev.sql](../../../../../scripts/sql/una-tantum/2026/sql-una-tantum-storicizza-documenti-dbdev.sql) | 3 |
| 6 | ✅ team BE | BE1, subito: il testo dell'overlap delle versioni è stantio — riscritto il 2026-11-15 | §6 | — |
| 7 | ✅ Tid | Il via al giro 1 (2026-11-15), numeri dal primo libero | §2 | 3 |
| 8 | ✅ sessione DB | Giro 1 scritto: nove changeSet, quattro CSV, un pgTAP nuovo, nove riscritti, pagine `manual/` e guida | §11 | 7 |
| 9 | ✅ Tid | Giro 1 applicato, pgTAP verdi (2026-11-16); doc auto-generata rigenerata | §11.5 | 8 |
| 10 | ✅ Tid | Q13 (nel giro 4), Q14, Q15, §9 (brief a parte, dopo) — 2026-11-16 | §7, §9 | — |
| 11 | ✅ team BE | BE3, BE7, BE9, BE10 del giro 1 — fatte il 2026-11-16 (BE3: nessun blocco nel form; il DB ferma lo spegnimento solo con versioni attive, «figli prima») | §6, §11.6, §12.7 | 9 ✅ |
| 12 | ✅ sessione DB | Giro 2 scritto: otto changeSet, undici CSV, un pgTAP nuovo, sei riscritti, pagine `manual/` e guida | §12 | 10 |
| 14 | ✅ Tid | Giro 2 applicato col `-99` (2026-11-16): `ci_apply` passato, pgTAP verdi, doc auto-generata rigenerata | §12.5, §12.5-bis | 12 |
| 17 | ✅ Tid | Il commit del giro 2 (`2fc00ffd1e`); il passaggio al team BE/FE | §12.1, §12.6 | 14 ✅ |
| 15 | ✅ team BE/FE | BE5, BE11-BE14 e FE1 — fatte il 2026-11-16 | §12.6, §12.7 | 14 ✅ |
| 16 | ✅ sessione DB | Giro 3 scritto: quattro changeSet, quattro codici errore, un pgTAP nuovo, otto riscritti, pagine `manual/` e guida | §13 | 14 |
| 18 | ✅ Tid | Giro 3 applicato (2026-11-16): pgTAP verdi, doc auto-generata rigenerata | §13.5 | 16 |
| 21 | ✅ Tid | Il commit del giro 3 (`3367e5146e`) | §13.1 | 18 ✅ |
| 19 | ✅ team BE | BE15, BE16 del giro 3 — fatte e committate (`36fca6d3a`), BE4 verificata | §13.6, §14.8 | 18 ✅ |
| 22 | ✅ sessione DB | Giro 4 scritto: cinque changeSet, le note di sette codici, un pgTAP nuovo, quattro riscritti, pagine `manual/` e guida | §14 | 21 ✅ |
| 23 | ✅ Tid | Giro 4 verificato (§14.7), applicato (2026-11-16), pgTAP verdi, doc auto-generata, commit `90eb95a09a` | §14.5 | 22 |
| 24 | ✅ team BE/FE | BE6, BE6-bis, BE17 del giro 4 — fatte e committate (`36fca6d3a`); due richieste al team DB, R1 e R2 | §14.6, §14.8 | 23 ✅ |
| 20 | ✅ sessione DB | Giro 5 scritto: sette changeSet, quattro CSV, il presidio dei COMMENT unico (la copia di `catalogo` tolta), dieci pgTAP riscritti, linee guida §5d e pagine `manual/` | §15 | 23 ✅ |
| 25 | ✅ Tid | Le scelte Q16-Q19 del giro 5 (2026-11-17) | §15.3 | — |
| 26 | ✅ Tid | Giro 5: `/verifica-db` (le policy nel presidio, §15.5), apply e pgTAP verdi (2026-11-17), commit | §15.7 | 20 |
| 29 | ✅ Tid | La doc auto-generata del giro 5 (le schede delle 15 tabelle, delle viste, delle funzioni riscritte, dei trigger di `dbops`, le due policy): rigenerata in `9a6db84d2b` | §15.7 | 26 ✅ |
| 27 | ✅ team BE | BE2, BE18, BE19 del giro 5 — fatte e committate il 2026-11-17 (`52eac53667`) | §15.8, §15.10 | 26 ✅ |
| 30 | ✅ sessione DB | R1 del BE (Tid, 2026-11-17: nel DB) — giro 6 scritto: il numero lo assegna un trigger, in fila per modello; `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` ritirato (scelta di Tid nel giro) | §16 | — |
| 13 | ✅ team BE | Le altre ricadute di §6 — fatte; BE8 il 2026-11-17 (§15.10) | §6, §15.10 | 26 ✅ |
| 31 | ✅ sessione DB | `emittente_fiscale_id` della risorsa (Tid, 2026-11-17: fermo) — giro 6 scritto: lucchetto di colonna con `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE`, testi del `-12` riallineati | §16 | — |
| 32 | ✅ Tid | Giro 6 applicato (2026-11-17): `ci_apply` (i due lucchetti generati, verificato su dbdev), pgTAP verdi | §16.5 | 30, 31 |
| 34 | ✅ Tid | Giro 6: la doc auto-generata e il commit (`5172bacdf`) | §16.5 | 32 ✅ |
| 33 | ✅ sessione BE | BE20-BE23 del giro 6 — fatte il 2026-11-17: `next_versione_num` ritirato, policy e ripiego, doc dell'API, fixture riallineate; test verdi | §16.7 | 32 ✅ |
| 28 | ✅ sessione BE | Archiviazione in `work-done/` (2026-11-17). Tolta dal registro dei residui e da PROJECT_CONTEXT la voce «la numerazione della versione nuova» | §10, §16.7 | 32, 33 ✅ |

**Decisioni aperte di Tid:** nessuna. **Da committare:** il lavoro
BE del §16.7, questo brief archiviato, il registro dei residui, `PROJECT_CONTEXT.md` e le
due mappe.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-14. **A chi:** Tid e team DB.
> **Origine:** revisione della documentazione dello schema `documenti` chiesta da Tid: allinearla allo standard e
> alle funzionalità, togliere le parti stantie, elencare ciò che non è fatto. Metodo dei brief di revisione di
> `catalogo` e `dbops`.
> **Brief vicini verificati:** nessun brief aperto ha per tema gli oggetti di `documenti`.
> [brief-db-stati-documento-dal-vocabolario](brief-db-stati-documento-dal-vocabolario.md) ha toccato le versioni dei
> template il 2026-11-14 (stampabilità dalla validità, obsolete immutabili): è applicato, e le pagine descrivono lo
> stato dopo quel giro. Nel [registro dei residui](../../work-in-progress/registro-residui-aperti.md) stanno già quattro voci dello schema,
> che qui non si ricopiano (§3.5).

⚠️ Il DDL e il corpo di ogni oggetto si prendono dalla doc auto-generata (`docs/it/dbzero/documenti/…`), fresca al
2026-11-14: rigenerata dopo l'ultimo changeSet dello schema (`20261114-04`). Prima di scrivere un giro si riverifica:
un changeSet successivo sull'oggetto la rende stantia.

## 1. Il perimetro

Lo schema `documenti`: 13 tabelle (sette vocabolari, i modelli con versioni e asset, le stampe con file ed eventi),
3 viste, 20 funzioni (7 funzioni e 13 trigger function). Si contano anche i trigger generici montati sulle tabelle
dello schema (regola ATTIVO, lock, storico) e i difetti di altri schemi trovati leggendo i chiamanti.

Ogni difetto si regge sul modello: che cosa ammettono colonne, vincoli e corpi. Nessun conteggio di righe entra come
motivo; dove compare un numero, è un fatto datato al 2026-11-14.

## 2. Il piano: i giri, nell'ordine in cui si fanno

✅ **Ordine deciso da Tid il 2026-11-14 (Q12).** Per gravità; i lavori sugli stessi oggetti vanno insieme, così ogni
tabella si apre una volta sola. Ogni giro comprende changeSet, pgTAP del presidio (che costruisce i propri soggetti),
COMMENT e pagine `manual/` riallineati; poi l'apply di Tid e il via al giro dopo.

| Giro | Classe | Contenuto | Ricadute BE/FE | Perché insieme |
| --- | --- | --- | --- | --- |
| 1 ✅ applicato il 2026-11-16 (§11) | A + B + C | **Le stampe sono storia.** D1 + D8 (eccezioni ATTIVO), D2 (coerenza solo alla nascita), D10 + D20 (PDF obbligatorio e non cancellabile), D12 (`id` nello snapshot), D7 + D11 (ritiro di stati ed evento senza scrittore), D18 (il BB «rifiuta sempre» in `script`, con il ritiro di tutte le copie, anche fuori schema) | BE3, BE7 | Le tre tabelle della stampa, la regola ATTIVO verso di esse, i «rifiuta sempre»: il trigger del file (D20) nasce già sul BB |
| 2 ✅ applicato il 2026-11-16 (§12) | B + C | **I vocabolari.** Sola lettura per l'app (Q10), i formati di file nel DB e `ALTRO` ritirato (D15), una forma sola (D16) | BE5 | Le sette tabelle di lookup |
| 3 ✅ applicato il 2026-11-16 (§13) | B | **La pubblicazione.** Fuori bozza solo da «Pubblica» (D3), niente pubblicazione di una bozza spenta (D4), i controlli della copia (D13) | BE4 | `fn_pubblica_template_documento_versione`, `protect_pubblicata`, `fn_crea_bozza_da_versione` |
| 4 ✅ applicato il 2026-11-16 (§14) | B + C | **Risoluzione, scarto, asset.** Lo stato `STANDARD_NON_STAMPA` (D5), il «?» nel messaggio (D9), «asset utilizzabile oggi» nel DB (D19), la stampabilità alla nascita della stampa (Q13) | BE6, BE6-bis | Le viste della risoluzione e dello scarto, `template_asset` |
| 5 ✅ applicato il 2026-11-17 (§15) | C | **Pulizia.** I metadati di §4 e i codici errore di §3.4, i pgTAP deboli di §5 | BE2, BE18, BE19 | Quello che nessun giro precedente ha già aperto |
| 6 ✅ applicato il 2026-11-17 (§16) | B | **Il numero della versione e l'azienda della risorsa.** R1 del BE: una sede sola del numero, nel DB; l'azienda della risorsa ferma (§15.5) | BE20-BE23 | Due decisioni di Tid nate dopo il giro 5 |

Fuori dai giri: lo script di Q11 (§3.6), a mano su dbdev. Chiusi senza modifiche: D6, D14, D17 (§3.3).

## 3. I difetti di codice

Forma compatta: **fatto** · **correzione decisa** · **presidio**. Le classi sono quelle del brief `dbops`:

* **A**: contraddice un contratto deciso, oppure è sbagliato ogni volta che il ramo si percorre;
* **B**: un caso che il modello ammette e che non è gestito;
* **C**: pulizia, doppie sedi.

| Classe | Difetti aperti | Chiusi senza modifiche |
| --- | --- | --- |
| **A** | D1 | — |
| **B** | D2, D3, D4, D5, D7, D8, D9, D10, D20 | D6 |
| **C** | D11, D12, D13, D15, D16, D18, D19 | D14, D17 |

⚠️ **Dal 2026-11-15 D1, D2, D7, D8, D10, D11, D12, D18, D20 sono scritti nel giro 1** (§11), applicati il
2026-11-16; D15 e D16 nel giro 2 (§12), applicati il 2026-11-16; D3, D4 e D13 nel giro 3 (§13), applicati il 2026-11-16;
D5, D9, D19 e Q13 nel giro 4 (§14), applicati il 2026-11-16.
Le sezioni qui sotto restano come censimento; la correzione effettiva, con quello che è cambiato rispetto a qui
(il BB di D18 esisteva già), sta in §11.2.

### 3.1 Classe A

**D1 — Una stampa tiene acceso per sempre ciò che cita** · giro 1 · Q1. Trovato da tutte e tre le aree, da tre lati.

* **Fatto.** `documenti_generati` e `documenti_generati_file` non hanno `attivo`, e
  `dbops.trgfn_prevent_deactivate_if_children` conta ogni riga di una figlia senza `attivo`. Nessuna FK delle due
  tabelle è in `dbops.automazione_attivo_eccezioni`, e una stampa non si cancella. Quindi un modello, una versione, un
  tipo di documento, una sorgente o un'azienda con una sola stampa non si spengono più; lo stesso vale per un tipo di
  file con un solo file. Il rifiuto `E_ATTIVO_BLOCK_CHILDREN_EXIST` indica un rimedio impossibile, mentre la
  risoluzione tratta «modello spento» come uno stato normale (`MODELLO_SPENTO`) e la guida dice «spegnere tutti i
  propri modelli di un tipo riporta allo standard». I controlli dal lato della stampa scattano solo alla nascita: la
  stampa non ha bisogno che il padre resti acceso.
* **Correzione decisa.** Le FK della stampa (`template_documento_id`, `template_versione_id`,
  `tipo_documento_output_id`, `sorgente_tipo_id`, `emittente_fiscale_id`) e `documenti_generati_file.file_tipo_id` in
  `automazione_attivo_eccezioni`, con il motivo «una stampa è storia, non un figlio vivo». È la forma di
  `vendite.fatture_stampa_coda.tipo_documento_output_id`, già lì, e della Q31 di `catalogo`.
* **Presidio.** pgTAP che costruisce un modello d'azienda, una stampa e il suo file, poi spegne modello, versione, tipo,
  tipo di file e azienda (`lives_ok`), e verifica che la risoluzione ripieghi sullo standard.

### 3.2 Classe B

**D2 — `check_coerenza` rilegge il modello di oggi anche sull'UPDATE della stampa** · giro 1 · Q2.
Il trigger è `INSERT OR UPDATE` e rilegge sorgente, tipo e azienda del modello come sono adesso; del modello è
bloccata solo `standard`. Se una di queste cambia dopo la stampa, ogni UPDATE della stampa vecchia (anche di `meta`)
dà `E_DOCUMENTI_GENERATO_COERENZA`. · Il trigger solo all'INSERT: sull'UPDATE quei campi li tiene fermi
`protect_snapshot`. Nessun lock sul modello. · pgTAP: modello cambiato dopo la stampa, poi UPDATE di `meta`.

**D3 — Si pubblica senza passare dalla pubblicazione** · giro 3 · Q3.
`protect_pubblicata` guarda solo `OLD.stato`. Un UPDATE BOZZA → PUBBLICATA/OBSOLETA, o un INSERT che nasce fuori
bozza, salta il controllo della forma dei dati e la chiusura della precedente (resta il vincolo di non
sovrapposizione). In più `chk_template_documenti_versioni_valido_dal_pubblicata` pretende `valido_dal` solo dalla
PUBBLICATA: una OBSOLETA inserita senza inizio vale da `-infinity`. · Uno stato fuori bozza si scrive solo da
`fn_pubblica_template_documento_versione` (la porta che la funzione apre già per la chiusura vale anche per la
pubblicazione); il seed dello standard, scritto dall'owner, passa. Il CHECK diventa su `stato <> 'BOZZA'`. · pgTAP come
app: UPDATE di una bozza a PUBBLICATA e INSERT di una PUBBLICATA rifiutati; OBSOLETA senza `valido_dal` rifiutata.

**D4 — Pubblicare una bozza spenta lascia il modello senza stampa** · giro 3.
`fn_pubblica_template_documento_versione` non guarda `attivo` della bozza: pubblica una versione che non stampa e
chiude quella attiva. Da `p_valido_dal` il modello non stampa più. · Rifiuto con un codice nuovo. · pgTAP: bozza
spenta e pubblicata attiva; rifiuto, la pubblicata intatta.

**D5 — La copia sparisce dallo scarto quando lo standard d'origine non stampa** · giro 4 · Q4.
In `vw_template_personalizzati_scarto` lo standard di riferimento entra con un join interno su
`vw_template_versioni_stampabili`. Uno standard d'origine spento o senza versione valida toglie la copia dalla vista, e
la lista la mostra senza stato. Lo stesso per una copia senza origine, se la coppia non ha uno standard predefinito che
stampa. · Lo stato esplicito `STANDARD_NON_STAMPA`; la copia resta in vista. Scartato il ripiego sul predefinito: può
essere uno standard diverso da quello copiato. · pgTAP: lo standard d'origine spento, la riga attesa con lo stato
nuovo.

**D7 — Lo stato della stampa non ha un verbo né una regola dei passaggi** · giro 1 · Q6.
Il CHECK ammette `GENERATO`, `ARCHIVIATO`, `ANNULLATO`; nessuna funzione DB e nessun servizio scrivono gli ultimi due,
e un UPDATE diretto riporta una stampa `ANNULLATO` a `GENERATO`. Lo stato lo legge solo il badge del FE. · Ritiro di
`ARCHIVIATO` e `ANNULLATO`: la colonna resta col solo `GENERATO`. L'annullo di una stampa, quando un processo lo
chiederà, nasce col suo verbo. · pgTAP: uno stato ritirato rifiutato.

**D8 — Una versione standard da cui deriva una copia non si spegne** · giro 1 · Q1.
La regola ATTIVO su `derivata_da_versione_id` (BLOCK e REQUIRE) tratta l'origine come figlio vivo: una versione
standard vecchia non si ritira finché una copia ne deriva. Riguarda solo l'owner. · `derivata_da_versione_id` in
`automazione_attivo_eccezioni`, con D1. · pgTAP: lo spegnimento dell'origine riesce.

**D9 — Il messaggio di «nessun modello» dice «?» come documento** · giro 4.
`fn_risolvi_template_applicabile`, con il tipo omesso su una sorgente senza modelli stampabili, solleva
`E_DOCUMENTI_TEMPLATE_NON_RISOLTO` col nome del documento a «?». · La descrizione della sorgente quando il tipo non
c'è. · pgTAP sul messaggio.

**D10 — Una stampa senza file principale** · giro 1 · Q7.
Il DB non chiede che una stampa abbia il suo file principale: lo garantisce il servizio, scrivendoli nella stessa
transazione. «Al più uno» c'è già (`uq_documenti_generati_file_principale`, parziale); «almeno uno» no. · Un
constraint trigger differito: a fine transazione ogni stampa ha il suo principale. Col `DELETE` del file bloccato
(D20) basta il controllo alla nascita della stampa. · pgTAP: una stampa senza file rifiutata al commit.

**D20 — Il file di una stampa si cancella** · giro 1 · Q7. Trovato il 2026-11-14, durante le domande.
`documenti_generati_file` non ha un trigger sul `DELETE`, a differenza della stampa e degli eventi; `zeroerp_app` ha il
privilegio e la policy RLS è `ALL`. Cancellando la riga del PDF principale la stampa perde il suo file: download e
ristampa non lo ritrovano, e l'hash conservato non verifica più niente. `protect_file` copre solo l'UPDATE. Nessun
servizio oggi cancella un file. · Un trigger sul `DELETE` che rifiuta sempre, montato sul BB di D18. · pgTAP come app:
DELETE di un file rifiutato.

### 3.3 Chiusi senza modifiche

| # | Che cosa | Perché si chiude |
| --- | --- | --- |
| D6 | Un logo nuovo è un asset nuovo con un codice nuovo, e una versione nuova di ogni modello che lo cita | Q5: è la regola voluta. Conferma la decisione del 2026-10-01 (`work-done/2026/brief-be-documenti-risorse-esterne-render-pdf.md` §4.6): lo stesso `codice_interno` indica sempre gli stessi byte, ed è ciò su cui si regge la ristampa fedele. La pagina `template_asset` e la guida §2.4 la scrivono come regola |
| D14 | I motori di render stanno nel vocabolario e in `_ENGINE_WHITELIST` del servizio di render | Q8a: è il progetto (`work-done/2026/sviluppo-documenti.md` §5.5, 2026-04-29): un motore è codice, e una riga non installa un programma. Il buco vero (l'app aggiunge una riga che il codice non sa usare) lo chiude la Q10, nel giro 2 |
| D17 | `protect_snapshot` e `protect_file` sembrano copie di `automation_lock_columns` | Q9a: non lo sono. `script.trgfn_lock_columns` ha la porta `zeroerp.allow_lock_columns_override`, che ogni sessione può aprire; la prova d'audit di una stampa è «mai». Significato diverso. Resta D12 |

### 3.4 Classe C — pulizia, doppie sedi, codici

| # | Giro | Dove | Fatto | Correzione decisa |
| --- | --- | --- | --- | --- |
| D11 | 1 | `documenti_generati_eventi` | `STORAGE_ORPHAN` è nel CHECK, ma il file orfano nasce proprio quando la stampa non esiste, e `documento_generato_id` è NOT NULL: nessuno lo può scrivere (il BE lo sa e lo mette nel log) | Ritiro dal CHECK (Q6) |
| D12 | 1 | `trgfn_documenti_generati_protect_snapshot` | Non confronta `id`: su una stampa senza figli il cambio passa | `id` nel confronto; il trigger resta proprio (Q9a) |
| D13 | 3 | `fn_crea_bozza_da_versione` | Senza origine dichiarata non verifica che origine e destinazione abbiano lo stesso tipo e la stessa sorgente (lo garantisce il servizio); il numero `max+1` concorrente arriva come 23505 grezzo | Il controllo nel verbo; il conflitto con un codice suo |
| D15 | 2 | `tipi_asset_documento` | I formati ammessi per tipo stanno solo nel servizio degli asset; `ALTRO` è attivo nel seed, ma ogni caricamento è rifiutato. `meta` dei quattro lookup storici non ha lettori | Q8b: ogni tipo dichiara i suoi formati nel vocabolario, il DB controlla il `mime_type` dichiarato alla scrittura dell'asset, il BE legge la lista da lì e continua a controllare i byte; `ALTRO` ritirato; `meta` dei lookup che restano senza lettori ritirato |
| D16 | 2 | sette vocabolari | Due forme: i quattro lookup storici senza `etichetta_key` né `ordine`, i tre della versione senza `attivo` né il CHECK sulla descrizione; «fattura vendita» minuscola | Una forma sola |
| D18 | 1 | i quattro «rifiuta sempre» di `documenti` (`block_delete` di stampa e asset; `block_delete` e `block_update` degli eventi) | La stessa funzione con codice e contesto diversi. `script.trgfn_delete_block_by_guc` ha un bypass da GUC: semantica diversa. `trgfn_template_documenti_versioni_block_delete` è condizionato: non è una copia | Q9b: BB «rifiuta sempre» in `script`, che riceve il codice. Nello stesso giro si ritirano le quattro copie e quelle fuori schema che, lette una per una, dicono la stessa cosa (candidati: `vendite.trgfn_event_log_append_only`, `anagrafiche.trgfn_stiva_movimenti_append_only`); ok cross-dominio di Tid. Il trigger del file (D20) nasce sul BB |
| D19 | 4 | asset | «Asset attivo e valido oggi» vive solo nel BE (`_ASSET_UTILIZZABILE_OGGI`), con due lettori (render e lista): una regola senza sede DB | Una vista o una funzione di `documenti`, letta dal BE |

**Codici errore** (giro 5, salvo dove un giro prima apre il codice). `E_DOCUMENTI_GENERATO_DELETE_BLOCKED` è in
inglese, accanto a `E_EVENTO_DOCUMENTO_*_VIETATA`: due prefissi e due lingue per la stessa famiglia.
`E_DOCUMENTI_VERSIONE_OVERLAP` lo emette solo il BE, traducendo il vincolo per nome.
`E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE` vale ora anche per l'OBSOLETA e per l'origine di una copia, e il testo
dice «pubblicata». Le classi sono tutte coerenti.

**Che cosa si ritira** (riepilogo): `STORAGE_ORPHAN` (D11), `ARCHIVIATO` e `ANNULLATO` (D7), `ALTRO` e i `meta` senza
lettori (D15), le quattro copie del «rifiuta sempre» (D18). Il secondo ramo di `block_delete` delle versioni ripete la
FK RESTRICT verso la stampa: è voluto (dà il codice parlante), e resta.

### 3.5 Già nel registro dei residui (non si ricopiano)

* **Residui di `brief-db-modelli-documento-standard`**: la numerazione della versione nuova in due sedi (servizio e
  `fn_crea_bozza_da_versione`).
* **Le variabili di una versione di template non si validano alla pubblicazione** (`context_schema` mai letto).
* **Le versioni pubblicate stampano coi margini delle colonne (15 mm)**.
* **`HTML_MARKDOWN_BLOCKS` si sceglie ma non fa niente**: confermato, il render non legge `formato_template`.

### 3.6 Un fatto di macchina, non un difetto di codice

Fatto datato (dbdev, 2026-11-14). Le sette tabelle di `documenti` registrate in `config.storico_set_storicizza`
(i quattro lookup storici, modelli, versioni, asset) hanno su dbdev righe con `storicizza = false`: nei lookup tutte
tranne `FATTURA_VENDITA`, contro il `true` dei CSV; in modelli, versioni e asset quelle nate prima del default.
`maintenance.fn_apply_storicizza_defaults` cambia il `DEFAULT` della colonna, non le righe esistenti. Su un'installazione
nuova il caso non c'è. ✅ Q11: correzione a mano su dbdev, nessun changeSet. Lo script è
[sql-una-tantum-storicizza-documenti-dbdev.sql](../../../../../scripts/sql/una-tantum/2026/sql-una-tantum-storicizza-documenti-dbdev.sql): una transazione,
conteggi prima e dopo, lo lancia Tid come owner. Tocca anche le date d'audit delle righe. Altri schemi non guardati.

## 4. I metadati

Nessuno cambia il comportamento; ognuno dice il falso o cronaca a chi legge. Si correggono nel giro che apre
l'oggetto, il resto nel giro 5. Il COMMENT si riscrive intero, secondo `linee-guida-sql.md` §5d.

### 4.1 Dicono il falso

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | COMMENT `documenti_generati_eventi` | «Eventi v1: GENERATO, SCARICATO, STORAGE_ORPHAN»: mancano `ALLEGATO_AGGIUNTO` e `RISTAMPA_FEDELE` (e `STORAGE_ORPHAN` esce col giro 1) |
| M2 | COMMENT `documenti_generati_file`, colonna `is_principale` | «In Fase A un solo PDF_FINALE»: esiste `ALLEGATO`, e gli allegati si aggiungono dopo |
| M3 | corpo di `trgfn_template_asset_block_delete` | «documenti generati che referenziano via template_asset_id»: nessuna colonna punta a `template_asset` |
| M4 | corpo di `trgfn_template_asset_protect_file` | «Campi modificabili: meta, validita»: sono liberi anche `descrizione`, `codice`, `attivo` |
| M5 | messaggio di `E_DOCUMENTI_ASSET_DELETE_BLOCKED` | «gli asset sono immutabili una volta creati»: è immutabile il file |
| M6 | descrizioni di `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE`, `_NON_RISOLTO`, `_SENZA_PREDEFINITO` | «versione PUBBLICATA»: stampa anche l'OBSOLETA nella sua validità |
| M7 | nota di `E_EVENTO_DOCUMENTO_DELETE_VIETATA` | Nomina `trgfn_documenti_generati_eventi_a10_*`, che non esiste |

### 4.2 Senza COMMENT

* Quasi tutte le colonne delle tabelle dello schema: `documenti_generati` (tranne le `sorgente_*` e il progressivo),
  `documenti_generati_eventi`, `documenti_generati_file` (tranne `is_principale`), `template_asset` (tranne
  `validita`), gran parte di `template_documenti` e `template_documenti_versioni`; tutte le colonne dei quattro lookup
  storici; `id`, `codice`, `descrizione` e l'audit dei tre vocabolari della versione.
* Tutte le colonne delle tre viste.
* CHECK, UNIQUE e FK, tranne una decina.
* I trigger propri dello schema, tranne `trg_documenti_generati_a10_guard_sorgente_ins_upd`.
* I COMMENT di tabella dei quattro lookup storici sono di una riga e generici.

### 4.3 Marcatori, nomi di brief, id

* **Funzioni:** `fn_guard_versione_contesto` («D-C4», brief), `fn_risolvi_template_applicabile`,
  `fn_template_esito_risoluzione`, `fn_template_motivo_non_coerente`, `fn_crea_bozza_da_versione`,
  `fn_personalizza_template_standard` («D-2, D-6, D-9»); le trigger function con «Guard A1 … A7-bis»
  (`block_delete` di stampa, asset e versioni, `protect_snapshot`, `protect_file`, `protect_pubblicata`),
  `check_coerenza` («Guard A6», «rev 2026-10-21», id di changeSet, brief), `guard_versione_contesto`,
  `guard_derivata_da`, `template_standard_guard_sola_lettura`.
* **Viste:** `vw_template_risoluzione_emittente`, `vw_template_personalizzati_scarto` («rev 2026-10-21», id, brief).
* **Tabelle, colonne, vincoli:** `formati_pagina`, `formati_template`, `orientamenti_pagina` (brief);
  `template_documenti.standard`; `template_documenti_versioni.formato_template`, `page_format`, `page_orientation`,
  `versione_contesto`, `derivata_da_versione_id`; `validita` di `template_asset` e delle versioni («rev 2026-05-14»);
  `documenti_generati_eventi.evento_tipo` (date di nascita dei valori);
  `chk_template_documenti_standard_senza_emittente`, `uq_template_documenti_id_tipo_sorgente`.
* **Cronaca nei corpi:** `check_coerenza`, `fn_guard_versione_contesto`, `protect_file` («per futuro Fase B»),
  `fn_risolvi_template_applicabile` («rev 20261021-09», «§10.3 K-2»), le due funzioni di personalizzazione. Si
  toccano solo se un giro riscrive comunque la funzione: non si apre un `CREATE OR REPLACE` per un commento.
* **`config.codici_errore`:** le descrizioni dei sei codici della risoluzione, `E_DOCUMENTI_GENERATO_DELETE_BLOCKED`
  (id di changeSet), `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA` e `_NON_VERIFICABILE` (brief). Finiscono nei commenti
  di `error_policies_generated.py`: si correggono nel CSV e il BE rigenera (BE2).
* **Fuori schema:** la nota di `dbops.automazione_overlap` sulle versioni («refactor-overlap-v2 fase2», id) e quella
  di `automation_lock_columns` su `template_documenti.standard` (brief, id).

## 5. I pgTAP

Si scrivono o si correggono nel giro che apre l'oggetto; il resto nel giro 5.

* **Iterano su ciò che c'è** (verdi per sottrazione su un DB da zero): `test-documenti-generati.sql` test 4 (un altro
  emittente attivo preso dai dati, `999999` in mancanza); `test-documenti-template-asset.sql` test 3 («skip soft se
  em2 assente»); `test-documenti-template-standard-app-v1.sql` test 3-6 (skip senza seed: lo standard va costruito
  come owner prima del `SET ROLE`); `test-documenti-seed-idempotenti.sql` test 1-8 e `test-documenti-lookup.sql`
  test 14 (conteggi «>= N» e duplicati su colonne già UNIQUE).
* **Casi non costruiti:**
  * coerenza della stampa: la versione di un altro modello, il motivo `SORGENTE`;
  * `protect_snapshot`: i passaggi NULL ↔ valore su `sorgente_riga` e `generato_da_user_id`, il motivo
    dell'`IS DISTINCT FROM`; `protect_file`: oltre a `storage_key` e `is_principale`, niente;
  * asset: `mime_type`, `file_name`, `file_size_bytes`, il cambio ammesso di `codice` e delle date, il lock di
    `codice_interno`;
  * pubblicazione: `E_DOCUMENTI_PUBBLICA_INPUT_INVALIDO`, `_VERSIONE_NOT_FOUND`, `_VERSIONE_PUBBLICA_STATO_INVALIDO`,
    lo stesso `valido_dal` di una pubblicata (23P01), la retrodatazione dentro un'OBSOLETA;
  * versioni: il DELETE di un'OBSOLETA e di una bozza usata da una stampa;
  * `fn_crea_bozza_da_versione`: i rami `E_PARAMETRO_INVALIDO`;
  * `fn_template_motivo_non_coerente`: i motivi `SORGENTE` e `TIPO` provati direttamente;
  * `vw_template_risoluzione_emittente`: l'esito `NON_RISOLTO` e la parità con la stampa su quell'esito;
  * i blocchi di spegnimento dei vocabolari.
* **Header con id di changeSet e nomi di brief:** `test-documenti-versione-contesto-v1.sql`,
  `test-sorgente-documenti-generati-v1.sql`.

## 6. Ricadute su BE e FE

Da girare al team quando il giro DB corrispondente è applicato, salvo BE1.

| # | Giro | Che cosa |
| --- | --- | --- |
| BE1 ✅ | subito | `template_versioni_admin_service.py:108-113`: il testo dell'overlap («un'altra versione PUBBLICATA attiva … Chiudi quella esistente prima») è stantio dal 2026-11-14: contano anche le OBSOLETA, e il rimedio è una data d'inizio dopo la più recente (la precedente si chiude da sola). Il vincolo ha ancora il nome `ex_template_documenti_versioni_no_overlap_pubblicata`, quindi la traduzione aggancia; il translator preferisce `ServiceError.message`: l'utente vede il testo vecchio |
| BE3 ✅ | 1 | Con D1 chiuso, spegnere un modello che ha stampato riesce: verificare che il form non lo pre-blocchi |
| BE7 ✅ | 1 | D7/D11: gli stati e l'evento ritirati escono dal servizio (`document_generation_service.py:89` ha anche un commento «seed Fase A»; i commenti su `STORAGE_ORPHAN` a `:25`, `:420`, `:825`, `:1463`, `storage/base.py:33`, `template_asset_admin_service.py:265` diventano «file orfano, solo nel log»); il badge di `DocumentiGeneratiSorgenteList.vue:104` resta col solo `GENERATO` |
| BE5 ✅ | 2 | D15: `_MIME_WHITELIST_PER_TIPO` (`template_asset_admin_service.py:53-75`) si ritira, la lista si legge dal vocabolario dei tipi di asset; il form può mostrare i formati ammessi; `ALTRO` esce dalla tendina. `_ENGINE_WHITELIST` (`render_service.py:54`) resta |
| BE4 ✅ | 3 | D3: l'applicazione non scrive più uno stato fuori bozza: verificare che nessun servizio lo faccia fuori da `fn_pubblica_template_documento_versione`. **Verificato dalla sessione DB il 2026-11-16** (§13.6): niente da fare |
| BE6 ✅ | 4 | D19: `_ASSET_UTILIZZABILE_OGGI` (`documenti_repository.py:404`) legge la sede DB. Percorso intero in §14.6 |
| BE6-bis ✅ | 4 | D5: lo stato nuovo `STANDARD_NON_STAMPA` della vista dello scarto, nella lista «Modelli documento» e nell'i18n. Percorso intero in §14.6 |
| BE17 ✅ | 4 | Note e fallback dei codici della risoluzione e della coerenza (§14.6) |
| BE2 ✅ | 5 | `error_policies_generated.py`: rigenerare dopo la pulizia delle descrizioni (§4.3); oggi i commenti portano brief, «Fase A», id e «PUBBLICATA, attiva e valida». Percorso intero in §15.8, con BE18 e BE19 |
| BE8 ✅ | — | `template_service.py:36`, `_STATI_VERSIONE_VALIDI`, ricopia gli stati della versione: da verificare se serve, o se si leggono dal DB |

## 7. Le decisioni di Tid — tutte prese il 2026-11-14

| # | Domanda | Decisione | Scartato, e perché |
| --- | --- | --- | --- |
| Q1 ✅ | D1, D8: le stampe e l'origine di una copia bloccano lo spegnimento? | **(a) No: eccezioni ATTIVO.** La stampa è storia, non un figlio vivo (forma di `fatture_stampa_coda` e Q31 di `catalogo`) | (b) ritiro con `obsoleto_dal`: colonna nuova e risoluzione da riscrivere |
| Q2 ✅ | D2: il controllo di coerenza della stampa | **(a) Solo alla nascita.** Nessun lock su sorgente, tipo e azienda del modello | (b) lock del modello dopo la prima stampa: domanda di modello non necessaria, form BE da riallineare |
| Q3 ✅ | D3: chi porta una versione fuori bozza | **Solo «Pubblica»**; il seed dell'owner passa; `valido_dal` obbligatorio per ogni stato fuori bozza | Affidarsi al BE: il modello «una scrittura = un verbo» protegge da un backend che sbaglia |
| Q4 ✅ | D5: la copia il cui standard d'origine non stampa | **(a) Stato `STANDARD_NON_STAMPA`** | (b) ripiego sul predefinito: confronterebbe con uno standard diverso da quello copiato |
| Q5 ✅ | D6: il logo che cambia | **(a) Resta così**: conferma la decisione del 2026-10-01 (§4.6 del brief BE delle risorse del render) | (b) il logo che segue le date: revocava quella decisione e toccava chiave, render e ristampa |
| Q6 ✅ | D7, D11: stati e evento della stampa senza scrittore | **(a) Ritiro** di `ARCHIVIATO`, `ANNULLATO`, `STORAGE_ORPHAN`; l'annullo nascerà col suo verbo quando un processo lo chiederà | (b) verbo con la matrice adesso: nessun consumatore |
| Q7 ✅ | D10, D20: la stampa e il suo PDF | **Tutti e due**: il file non si cancella mai, e a fine transazione ogni stampa ha il suo principale | Uno solo dei due: lascia aperto l'altro buco |
| Q8 ✅ | D14, D15: sede di motori e formati | **8a: i motori restano nel codice** (progetto del 2026-04-29). **8b: i formati nel DB**, `ALTRO` ritirato; completa la decisione 67 (2026-04-29), che non ne diceva la sede | 8a nel DB: un motore è codice. 8b nel BE: è una regola di business |
| Q9 ✅ | D17, D18: le «copie» | **9a: le immutabilità della stampa restano trigger propri** (il registro ha una porta che ogni sessione apre). **9b: BB «rifiuta sempre» in `script`**, con il ritiro di tutte le copie anche fuori schema (ok cross-dominio) | 9b solo in `documenti`, o niente BB: violano la regola del 2 |
| Q10 ✅ | I sette vocabolari | **Sola lettura per l'app**, nella lista `v_tabelle_sola_lettura_app` (§11.8), come `config.aree_funzionali` (D-P9, 2026-09-28). Verificato: `lookup = true`, `pannello = false`, nessuno li scrive | Solo i tre della versione: lascia aperto il motore inesistente (Q8a) |
| Q11 ✅ | `storicizza` su dbdev | **A mano**, sulle sette tabelle registrate (esteso dalla sessione: anche modelli, versioni, asset) | Un changeSet: codice per un problema di dati |
| Q12 ✅ | L'ordine dei giri | **Come in §2**: le stampe e il BB nel giro 1 | Il BB in un giro a parte |
| Q13 ✅ (2026-11-16) | La nascita di una stampa da un padre spento (§11.4) | **(b) nel giro 4**: la coerenza alla nascita chiede anche la stampabilità, con la regola della risoluzione, non ricopiata | (a) resta così: solo il backend decide che cosa si stampa. (b) nel giro 2: tocca una funzione che il giro 4 riapre |
| Q14 ✅ (2026-11-16) | D16: la forma unica dei sette vocabolari | **La forma dei tre della versione** (`config.esposizioni_componente`): `codice_interno`, `codice`, `descrizione`, `etichetta_key`, `ordine`, audit, `tx_id`. I quattro storici perdono `attivo`, `meta`, `storicizza` e lo storico; un valore nasce o si ritira con un changeSet, insieme al codice che lo sa usare (ragionamento del 2026-10-04, `work-done/2026/brief-db-vocabolari-versione-template.md`) | `attivo` a tutti: contraddice il 2026-10-04 e fa nascere la regola ATTIVO sulle versioni. Il minimo comune: restano due forme |
| Q15 ✅ (2026-11-16) | D15: la sede dei formati di file | **Un vocabolario dei formati** (MIME ed estensione) e l'abbinamento ai tipi che li ammettono: i tipi di asset e i tipi di file della stampa. Le liste del backend sono tre (asset, allegati della stampa, allegati email) e le estensioni due: le due di `documenti` escono, quella delle email resta fuori perimetro | Una colonna lista sul tipo di asset: chiude una lista su tre, le estensioni restano nel backend |

## 8. Giro 0 — la documentazione, 2026-11-14 (fatto)

Scritto dalla sessione DB su richiesta di Tid, con tre agenti per area (stampe; modelli, versioni e asset;
risoluzione e vocabolari). Le pagine sono lette dai corpi (`pg_get_functiondef`, `pg_get_viewdef`), da
`pg_trigger`/`pg_constraint` di dbdev, dalle schede auto-generate e dai pgTAP. Descrivono il comportamento di oggi,
difetti compresi: ognuno sta al presente in una sezione «⚠️ Che cosa oggi non copre», e si toglie quando il giro che lo
corregge è applicato.

### 8.1 Che cosa è scritto

* **Le 36 pagine `docs/it/dbzero/documenti/manual/`.** Le 31 esistenti riscritte nella cornice; sette in formato
  vecchio (titolo `#`, DDL in un blocco `sql`) rifatte da capo. Cinque nuove: `formati_pagina`, `formati_template`,
  `orientamenti_pagina`, `trgfn_template_documenti_versioni_guard_derivata_da`,
  `trgfn_template_standard_guard_sola_lettura`.
* **Dopo le decisioni:** `template_asset` scrive D6 come regola voluta; `render_engine_documento` scrive la lista dei
  motori nel codice come voluta, e fra i limiti l'app che può aggiungere un motore; `documenti_generati_file` scrive
  fra i limiti il `DELETE` ammesso (D20).
* **Nessun blocco comune.** I vocabolari sono due famiglie con regole diverse: il testo comune sarebbe un paragrafo.
* **`guide/documenti-e-stampe.md`:** §3.1 (stampa anche l'obsoleta nella sua validità); header e §12 (mancavano gli
  eventi della stampa e i tre vocabolari della versione); §2.4 (l'asset: nessun puntatore dalla stampa, il codice
  senza validità, il file immutabile); §11, due garanzie riscritte (il file di un asset non cambia; una stampa e i
  suoi eventi non si cancellano: «lo stato cambia ad archiviato o annullato» era falso).
* Le pagine `storico/manual/` delle tabelle dello schema sono un rimando alla tabella d'origine: non cambiano.

### 8.2 Le parti stantie e false tolte

* **Comuni:** etichette in grassetto senza `>`, bullet `•`, link a `manual/`, a `.md` relativi e a
  `/dev/work-done/…`; primi paragrafi `(latest review …)` che finivano nell'indice; «Fase A/B», «v1», «Guard A1 …
  A7-bis», «Decisione N», «§10.3 K-n», id di changeSet e di messaggio; firme, parametri, DDL ed esempi ricopiati
  (cinque blocchi `sql` nella pagina della pubblicazione).
* **Di contenuto:**
  * gli eventi della stampa ne elencavano tre e dicevano gli altri «non ammessi»: sono cinque;
  * un solo tipo di file, `PDF_FINALE`: esiste `ALLEGATO`;
  * un solo tipo di documento, il preventivo: sono sei;
  * `E_DOCUMENTI_GENERATO_COERENZA` come 409 (è `DATO_ERRATO`), la coerenza attribuita alla pipeline;
  * `ordinamento` del file «modificabile in Fase B»: lo è oggi;
  * l'ordine dei guard sulla stampa senza `guard_sorgente`;
  * l'asset: «validità di asset diversi nel tempo per lo stesso emittente» (la chiave non ha la validità), lo stesso
    file con due ruoli (lo vieta `uq_template_asset_emittente_sha256`), `validita` «calcolata dal trigger» (è
    generata), `codice` taciuto fra i campi liberi;
  * «vincolo EXCLUDE USING gist» sulle versioni; il clone del BE «elenca i campi da sé» (chiama
    `fn_crea_bozza_da_versione` dal 2026-10-21);
  * `meta` del motore di render come «capability» (non ha lettori); i formati MIME «policy futura» (esistono, nel BE);
  * la vista della risoluzione taceva che porta anche le aziende spente (il filtro lo mette il BE);
  * un rimedio «disabilitare il trigger con una patch ad hoc».

### 8.3 Le verifiche

Su tutte le 36 pagine passano i sei controlli di `standard-guide.md` §«Verifica di una pagina `manual/`»; in più nessun
link morto (controllato file per file), nessun blocco di codice, data al 14 novembre 2026. La build della doc non è
lanciata. La doc auto-generata è rigenerata dopo il giro 0 (verificato il 2026-11-14): le schede delle cinque tabelle
e funzioni nuove includono la loro pagina, e `documenti/index.md` ha le descrizioni nuove, senza marcatori.

## 9. Fuori perimetro — segnalazione per Tid

✅ **Deciso da Tid il 2026-11-16:** un brief a parte (`dbops`/`script`), dopo i giri di `documenti`. Qui resta la
segnalazione.

> ⚠️ **Aggiornato il 2026-11-17 (Tid):** il brief a parte non c'è più. La porta si tratta in
> [brief-db-seed-primo-impianto-non-si-riscrive](brief-db-seed-primo-impianto-non-si-riscrive.md), §13,
> che costruiva un trigger nuovo con la stessa porta. Lì il tema è allargato a tutte le porte
> `zeroerp.allow_*_override` dei trigger d'automazione, non alla sola `trgfn_lock_columns`.

**La porta di `script.trgfn_lock_columns` la apre ogni sessione.** Trovato il 2026-11-14 verificando la Q9a.
`zeroerp.allow_lock_columns_override` è una variabile di sessione: chiunque la imposti a `on`, applicazione compresa,
salta ogni blocco di colonna registrato in `dbops.automation_lock_columns`, in tutti gli schemi. È nata come «uscita
dichiarata per correggere un refuso su un codice appena creato». Il modello dei permessi dichiara di proteggere da un
backend che sbaglia, non da uno manomesso: una porta aperta di proposito non è un errore del backend, ma un `SET` di
troppo in un servizio la attraversa senza rumore. Non è di `documenti`, e qui non si corregge: decide Tid se aprirne
un brief (`dbops`/`script`) o lasciarla com'è.

## 10. Alla chiusura

* Ogni pagina `manual/` toccata passa la verifica di `standard-guide.md`, con la data aggiornata, e perde la riga di
  «⚠️ Che cosa oggi non copre» del difetto chiuso.
* I pgTAP nuovi costruiscono i propri soggetti: nessuno itera su ciò che c'è.
* Il brief va in `work-done/` quando i giri sono applicati e le ricadute BE chiuse o passate a un brief BE.

## 11. Giro 1 — le stampe sono storia (scritto il 2026-11-15, applicato il 2026-11-16)

### 11.1 Che cosa è scritto

| ChangeSet | Che cosa | Difetti |
| --- | --- | --- |
| `20261115-82` (`20_code/script`) | `script.trgfn_prevent_modification_generic` riceve dal montaggio il codice (`TG_ARGV[0]`) e le colonne della riga per la frase (le `date` in GG/MM/AAAA); senza argomenti resta `E_TABELLA_OP_NON_CONSENTITA` | D18 |
| `-83` (`20_code/documenti`) | I quattro rifiuti di stampa, eventi e asset rimontati sul BB col loro codice; il `DELETE` del file rifiutato (`E_FILE_DOCUMENTO_DELETE_VIETATA`, nuovo); le quattro funzioni proprie ritirate | D18, D20 |
| `-84` (`20_code/anagrafiche`) | Il registro dei movimenti di plafond IVA sul BB (stesso codice, stessa frase); `anagrafiche.trgfn_stiva_movimenti_append_only` ritirata | D18 |
| `-85` (`00_schema/documenti`) | `chk_documenti_generati_stato` solo `GENERATO`; `STORAGE_ORPHAN` fuori dal CHECK degli eventi; COMMENT di stato, eventi e file al presente | D7, D11, M1, M2 |
| `-86` (`20_code/documenti`) | `check_coerenza` solo `BEFORE INSERT` (trigger `…_check_coerenza_ins`); COMMENT al presente | D2 |
| `-87` (`20_code/documenti`) | `protect_snapshot` confronta anche `id`; COMMENT al presente | D12 |
| `-88` (`20_code/documenti`) | `trgfn_documenti_generati_guard_file_principale`, constraint trigger differito `AFTER INSERT`, `SECURITY DEFINER`: a fine transazione la stampa ha il suo principale (`E_DOCUMENTI_GENERATO_SENZA_FILE_PRINCIPALE`, nuovo, `TECNICO`) | D10 |
| `-89` (`20_code/dbops`) | `dbops.fn_pgtap_stampa_con_pdf`: la fixture che registra una stampa col suo PDF (§11.3) | — |
| `-90` (`80_data/changelog`) | Via da `dbops.stati_check_dichiarazioni` le righe ANNULLATO e ARCHIVIATO della stampa (sarebbero `DEBITO_ESTINTO`) | D7 |

**CSV** (mirror `runOnChange` di `80_data`): `dbops/automazione_attivo_eccezioni.csv` +7 righe (le cinque FK della
stampa, `documenti_generati_file.file_tipo_id`, `template_documenti_versioni.derivata_da_versione_id`: D1, D8);
`config/codici_errore.csv` e `messaggi_errore.csv` (i due codici nuovi, id 1502-1503; le note e i testi che citavano
le funzioni ritirate, `STORAGE_ORPHAN` e gli stati ARCHIVIATO/ANNULLATO: M5, M7 e le soluzioni false);
`dbops/stati_check_dichiarazioni.csv` −2 righe.

**pgTAP**: nuovo `documenti/test-documenti-stampa-e-storia-v1.sql` (15 test, soggetti costruiti: un'azienda nuova,
il suo modello predefinito, una stampa). Riscritti perché il giro ne cambia il contratto: `test-documenti-generati`
(il 9 ora prova che ARCHIVIATO è rifiutato), `-generati-file`, `-generati-eventi` (il 4 ora prova che STORAGE_ORPHAN
è rifiutato), `-versione-contesto-v1`, `-template-standard-v1`, `test-sorgente-documenti-generati-v1` (il 12 su
`meta`), `rls/test-rls-documenti-satelliti`, `anagrafiche/test-stiva-movimenti-annullo-v1` (il test 0 cerca il
montaggio sul BB).

**Doc**: le pagine `manual/` di stampa, file, eventi, asset, modelli, versioni, tipi di output e di file,
`check_coerenza`, `protect_snapshot`, `protect_file` dell'asset, il BB in `script` (riscritta da capo: era in
formato vecchio, con SQL e un corpo falso), il registro delle eccezioni, le due pagine del plafond IVA; nuove
`trgfn_documenti_generati_guard_file_principale` e `dbops/manual/fn_pgtap_stampa_con_pdf`; **tolte** le cinque
delle funzioni ritirate. Guida `documenti-e-stampe` §11, le garanzie.

### 11.2 Che cosa è cambiato rispetto al censimento

* **Il BB «rifiuta sempre» c'era già.** `script.trgfn_prevent_modification_generic`, montato su
  `dbops.transaction_ids`, senza argomenti e con un codice solo. Il censimento di D18 proponeva un BB nuovo: si è
  esteso quello (un secondo accanto al primo sarebbe stata la terza versione della stessa regola). Il primo
  argomento del log passa da `'database'` allo schema della tabella; le chiavi del contesto diventano `tabella`,
  `operazione`, `id` (nessun lettore delle vecchie nel BE né nei pgTAP).
* **Fuori schema, una copia sola.** `anagrafiche.trgfn_stiva_movimenti_append_only` dice la stessa cosa e si
  ritira; la sua frase porta tipo e data del movimento, e per questo il BB riceve anche le colonne.
  `vendite.trgfn_event_log_append_only` resta: ha la porta di manutenzione e la retention, è un guard proprio.
  Cercati su dbdev il 2026-11-15 tutti i trigger function che sollevano senza condizioni: nessun'altra copia
  (`internal.trgfn_block_project_metadata` è fuori dagli schemi applicativi, con un `RAISE` nudo: non toccata).
* **Stampa e file in una CTE sola non funzionano da applicazione.** La policy del file risolve l'azienda dalla
  stampa (`script.fn_resolve_emittente_fiscale_id('documento_generato', …)`), che nella snapshot della CTE non c'è
  ancora: il file sarebbe negato. Le fixture passano da `dbops.fn_pgtap_stampa_con_pdf` (due istruzioni, come il
  servizio, nella finestra differita del solo guard nuovo). Vicolo cieco provato e scartato.
* **Il registro del presidio C1 portava ANNULLATO e ARCHIVIATO** come esenti: usciti dal CHECK sono debito
  estinto (`-90`). `STORAGE_ORPHAN` nel registro non c'era.

### 11.3 Fatti datati (dbdev, 2026-11-15)

* 135 stampe non hanno un file principale. Il guard giudica le nascite, non la popolazione: non le tocca, e
  la scheda della stampa lo dice fra i limiti. Nessuna stampa fuori GENERATO, nessun evento STORAGE_ORPHAN: i due
  CHECK nuovi passano.
* Il proprietario di stampa e file non ha `FORCE ROW LEVEL SECURITY`: la lettura `SECURITY DEFINER` del guard
  vede il file.

### 11.4 Q13 — la nascita da un padre spento (✅ decisa il 2026-11-16: (b), nel giro 4)

**Fatto.** L'eccezione ATTIVO (Q1) toglie **sia** il block sul padre **sia** il require sul figlio: per quelle FK
il motore non genera nessuno dei due. Quindi, dopo il giro 1, il database non chiede più che modello, versione,
tipo di output, sorgente e azienda siano accesi **quando la stampa nasce**. Lo garantisce solo la risoluzione del
servizio prima del render (`fn_risolvi_template_applicabile`, che sceglie solo versioni stampabili). Il censimento
di D1 diceva «i controlli dal lato della stampa scattano solo alla nascita» come se restassero: non restano.

**Strade.**

* **(a) Resta così** (la forma di `fatture_stampa_coda`): «che cosa può stampare lo decide la risoluzione». Un
  `INSERT` diretto da un modello spento passa la coerenza. Già scritto nelle pagine fra i limiti.
* **(b) La coerenza alla nascita chiede anche la stampabilità**: `check_coerenza`, che dal giro 1 gira solo
  all'`INSERT`, verifica che la versione sia stampabile per l'azienda alla data (la stessa domanda della
  risoluzione, da un BB, non ricopiata). Costo: un changeSet nel giro 1 o nel 4 (che riapre la risoluzione), e la
  domanda su che cosa conta come «alla data» per una stampa.

**Raccomandazione della sessione:** (b), nel giro 4 insieme alla risoluzione. È la protezione da un backend che
sbaglia, e la regola esiste già in un posto solo.

### 11.5 Per l'apply (Tid)

✅ **Fatto il 2026-11-16:** Tid ha applicato il giro e lanciato i pgTAP, verdi; la doc auto-generata è rigenerata (le
schede delle cinque funzioni ritirate sono tolte, nascono quelle del guard e della fixture). Resta il commit. I passi,
per la storia:

1. `/verifica-db` in una sessione nuova, sul lavoro non committato.
2. L'apply. Dopo, sui database già vivi, i trigger ATTIVO delle sette FK si tolgono al giro successivo del motore
   (job serale); per averli subito: `SELECT dbops.fn_ritira_attivo_eccezioni();`. Fino ad allora i test 7-10 del
   pgTAP nuovo e il 9 di `test-automazione-attivo-eccezioni-v1` sono rossi.
3. I pgTAP come applicazione: i nove del giro (§11.1) più `dbops/test-stati-check-scrittori-v1`. Provati sullo
   scratch con l'estratto in `ROLLBACK`, da owner, tutti verdi tranne il 16 di `test-documenti-generati-eventi`
   (asserisce il `42501` della RLS: da owner è rosso per costruzione). Verdi anche i presidi trasversali
   (`comment-al-presente`, `riferimenti-morti`, `security-definer-search-path`, `catalogo-messaggi-errore`,
   `builder-pgtap-vincoli-immediate`, `codici-errore-identita`, `trigger-attivo-orfani`) e i cancelli statici della
   CI.
4. La doc auto-generata rigenerata: le schede delle cinque funzioni ritirate vanno via, e quella della funzione
   nuova nasce. ⚠️ Fino alla rigenerazione le cinque schede vecchie includono pagine `manual/` che non ci sono più:
   la build della doc si rompe lì.

### 11.6 Richieste al team BE (sbloccate dal 2026-11-16)

Oltre a BE3 e BE7 di §6:

| # | File | Che cosa |
| --- | --- | --- |
| BE7 (in più) | `frontend/src/documenti/components/DocumentiGeneratiSorgenteList.vue:105-106` | Il badge di ARCHIVIATO e ANNULLATO esce: lo stato è solo GENERATO |
| BE9 | `docs/it/dev/backend/catalogo-building-block-backend.md:1368-1369`, poi `python3 scripts/gen_indice_bb.py` | Le due righe di `E_EVENTO_DOCUMENTO_*_VIETATA` nominano funzioni ritirate: il trigger è ora sul BB `script.trgfn_prevent_modification_generic` |
| BE10 | `backend/apps/core/services/error_policies_generated.py` (rigenerato), `error_messages_fallback.py` | I codici nuovi `E_FILE_DOCUMENTO_DELETE_VIETATA` (`CONFLITTO_STATO`) e `E_DOCUMENTI_GENERATO_SENZA_FILE_PRINCIPALE` (`TECNICO`), e le note riscritte di cinque codici. Il fallback di `E_DOCUMENTI_GENERATO_DELETE_BLOCKED` (`:448`) dice «la tabella e' append-only per audit»: si allinea se il fallback ricopia il catalogo |

Il servizio di stampa non cambia: scrive già stampa e PDF nella stessa transazione, e non cancella file.

## 12. Giro 2 — i vocabolari (scritto e applicato il 2026-11-16)

Via di Tid il 2026-11-16 («procediamo con lo sviluppo»), con le decisioni Q13-Q15 (§7). Numeri dal primo libero.

### 12.1 Che cosa è scritto

| ChangeSet | Che cosa | Difetti |
| --- | --- | --- |
| `20261115-91` (`00_schema/documenti`) | I quattro vocabolari storici prendono la forma dei tre della versione: entrano `etichetta_key` (nullable fino al `-97`) e `ordine`; escono `attivo`, `meta`, `storicizza`, lo storico (trigger `z90` e `storico.<t>`) e i trigger ATTIVO verso e da loro, cercati per funzione e argomenti. I tre della versione: `descrizione` obbligatoria e non vuota, `codice` non vuoto. COMMENT di tabelle e colonne dei sette al presente | D16, M §4.2-§4.3 |
| `-92` (`00_schema/config`) | `config.formati_file`: un tipo MIME (unico, minuscolo) con la sua estensione, nella forma dei vocabolari | D15 |
| `-93` (`00_schema/documenti`) | `tipi_asset_documento_formati` e `tipi_file_documento_formati`: tipo × formato, una UNIQUE per coppia, l'indice sul formato | D15 |
| `-94` (`20_code/documenti`) | `documenti.trgfn_guard_formato_ammesso`, montata su `template_asset` e `documenti_generati_file` (`…_a10_tipo_ammette_formato_ins_upd`, dopo `protect_file`): il formato dichiarato è abbinato al tipo (`E_DOCUMENTI_FORMATO_NON_AMMESSO`, nuovo, `DATO_ERRATO`) | D15 |
| `-95` (`80_data/changelog`) | Mirror di `config.formati_file` e dei due abbinamenti: le liste del backend, né una di più né una di meno | D15 |
| `-96` (`80_data/changelog`) | Via `ALTRO`, le tre eccezioni ATTIVO verso tipi di documento e di file (coda di stampa delle fatture, stampa, file), le quattro righe dello storico in `storico_scope_policy` | D15, D16 |
| `-97` (`90_end`) | `etichetta_key` `NOT NULL` sui quattro, dopo il seed (linee-guida-sql §11.2) | D16 |
| `-98` (`90_end`) | Sola lettura per `zeroerp_app` sui sette vocabolari, i formati e i due abbinamenti; con le altre due sedi: la lista del loop `ci_apply/20260205-41` e il blocco «POSTURA DICHIARATA» di `scripts/sql/provision_zeroerp.sql` | Q10 |

**CSV**: i quattro storici riscritti nella forma nuova (l'intestazione cambia: tutte le righe), «Fattura vendita»
maiuscola, `ALTRO` tolto; nuovi `config/formati_file.csv`, `documenti/tipi_asset_documento_formati.csv`,
`documenti/tipi_file_documento_formati.csv`; il mirror `20260429-58` cambia le colonne; `config/codici_errore.csv` e
`messaggi_errore.csv` (id 1504); `dbops/automazione_attivo_eccezioni.csv` −3, `dbops/storico_scope_policy.csv` −4.
**Script**: `scripts/guardrail_pgtap_preambolo.py`, soglia 109 → 108 (il debito è calato).

**pgTAP**: nuovo `documenti/test-documenti-vocabolari-forma-v1.sql` (20 test: la forma, le etichette, nessuno
storico e nessun ATTIVO, gli abbinamenti, la postura nelle tre sedi, il controllo del formato su risorsa e allegato,
il cambio di tipo, `protect_file` che parla per primo). Riscritti: `test-documenti-lookup` (5-8 asseriscono la
UNIQUE invece di un `INSERT`, che come applicazione darebbe 42501; il 13 asserisce la sola lettura; `ALTRO` fuori),
`-seed-idempotenti`, `-storico-disabled` (il 10 ora vuole lo storico assente), `-tipo-ordine-vendita` (il 2 sulla
chiave di traduzione), `-stampa-e-storia-v1` (il 10: il tipo di file non ha `attivo`),
`rls/test-rls-documenti-satelliti` (il catalogo senza filtro su `attivo`).

**Doc**: le pagine `manual/` dei sette vocabolari, di `template_asset`, `documenti_generati_file`,
`documenti_generati` e del registro delle eccezioni; nuove `config/manual/formati_file`,
`documenti/manual/tipi_asset_documento_formati`, `tipi_file_documento_formati`, `trgfn_guard_formato_ammesso`;
**tolte** le quattro `storico/manual/` dei vocabolari. Guida `documenti-e-stampe` §2.1, §2.4, §11, §12.

### 12.2 Che cosa è cambiato rispetto al censimento

* **I formati in `config`, non in `documenti`.** Le liste del backend sono tre (risorse, allegati della stampa,
  allegati email) e le estensioni due (Q15): il formato è un vocabolario di dominio condiviso. Gli abbinamenti
  stanno accanto ai tipi che li ammettono. Gli allegati email restano fuori perimetro (§12.6).
* **Anche i file della stampa hanno i loro formati.** D15 nominava solo le risorse; la seconda lista del backend
  (`_MIME_WHITELIST_ALLEGATO`) è la stessa regola sul vocabolario `tipi_file_documento`, aperto in questo giro.
* **Il controllo viene dopo `protect_file`.** Il formato non cambia dopo la nascita (su entrambe le tabelle), il
  tipo di una risorsa sì: il trigger è anche `UPDATE OF`, e il nome lo ordina dopo l'immutabilità, che parla prima
  (linee-guida-trigger, «la fase»).
* **Le eccezioni ATTIVO del giro 1 verso tipi di documento e di file escono**: senza `attivo` sul padre la coppia
  non nasce. Con loro esce quella della coda di stampa delle fatture.
* **Le lunghezze non si uniformano.** `codice` e `codice_interno` sono `varchar(80)` nei quattro storici e
  `varchar(40)` nei tre della versione, `descrizione` `text` contro `varchar(255)`: allargare una colonna puntata da
  una FK e montata in un `UPDATE OF` costa più di quanto dice. La forma unica è delle colonne e delle regole.

### 12.3 Fatti datati (dbdev, 2026-11-16)

* Due risorse: un `LOGO` in `image/png`, un `PDF` in `application/pdf`; nessuna `ALTRO`. I file delle stampe sono
  tutti `application/pdf` (1666 principali, 3 allegati). Il controllo giudica le scritture, non le righe che ci
  sono.
* Nessuna vista dipende dai sette vocabolari; nessuna funzione legge `attivo`, `meta` o `storicizza` dei quattro.

### 12.4 Le prove (scratch, owner, estratto in `ROLLBACK`)

Con la simulazione dei CSV fra `-94` e `-96`. Il test nuovo 19 su 20; `test-documenti-lookup` 13 su 14. I due
rossi sono il 13 di entrambi: asseriscono il `42501` dell'applicazione, e da owner la scrittura passa (o risponde il
lucchetto del codice). Verdi: `-seed-idempotenti`, `-storico-disabled`, `-stampa-e-storia-v1`,
`-tipo-ordine-vendita`, `rls/test-rls-documenti-satelliti`, `-template-asset`, `-generati-file`,
`-vocabolari-versione-v1`; i presidi `comment-al-presente`, `riferimenti-morti`, `security-definer-search-path`,
`catalogo-messaggi-errore-completo`, `codici-errore-identita`, `trigger-attivo-orfani`, `storico-scope-policy`,
`rls-perimetro-scoperto`, `automazione-attivo-eccezioni`, `stati-check-scrittori`, `vw-codici-errore-motivo-nominato`,
`builder-pgtap-vincoli-immediate`. `registri-append-only-postura` ha 4 rossi sullo scratch prima e dopo
l'estratto, gli stessi. Cancelli statici della CI verdi; `prossimo_changeset --doppi` pulito.

⚠️ **`scripts/check_i18n_keys.py` è rosso, ed è atteso**: le 21 chiavi nuove (`etichetta_key` dei quattro e dei
formati) non sono nei locale. Le aggiunge il frontend nello stesso giro, prima del merge su `Tito-dev` (§12.6, FE1).

### 12.5 Per l'apply (Tid)

1. `/verifica-db` in una sessione nuova, sul lavoro non committato.
2. L'apply. Il `-91` toglie da sé i trigger ATTIVO e lo storico dei quattro: non serve il motore.
3. I pgTAP come applicazione: il nuovo, i sei riscritti (§12.1) e i presidi di §12.4.
4. La doc auto-generata rigenerata: nascono le schede delle tre tabelle nuove e della funzione, vanno via le
   quattro di `storico`. ⚠️ Fino alla rigenerazione le schede di `storico` includono pagine `manual/` che non ci
   sono più: la build della doc si rompe lì, come nel giro 1.
5. ⛔ **Il backend si rompe all'apply** sui due lettori di `attivo` (BE11 qui sotto): non è in produzione, le
   rotture BE sono ammesse, ma il passaggio al team va insieme all'apply.

### 12.5-bis ⛔ All'apply: `ci_apply` fermo su `apply_storicizza_weekly` (2026-11-16), corretto col `-99`

**Il fatto.** Il migrate è passato (29 changeSet); la passata `ci_apply` si è fermata al `20260926-10`:
`apply_storicizza_weekly` non ha lasciato una riga riuscita. Il `-91` ha tolto `storicizza` dai quattro vocabolari,
ma le loro righe derivate restavano in `config.storico_set_storicizza`: il sync potava solo il nome che non risolve,
non la tabella viva che ritira la colonna. L'apply falliva l'`ALTER … SET DEFAULT` su quattro tabelle, quattro scarti,
`ok = false`. Lo stesso su dbdev e sullo scratch (le quattro righe, lette il 2026-11-16).

**La correzione è nel modello, non nelle quattro righe.** Ritirare `storicizza` da una tabella viva è legittimo (il
precedente è il `20260501-08` sulla stampa): `20261115-99` (`20_code/maintenance`) fa potare al sync anche la riga
derivata la cui tabella non ha più la colonna. Restano fuori, come prima, la colonna senza `DEFAULT` (la ripara
l'apply) e le righe manuali (le segnala l'apply). `maintenance/test-storicizza-set-potatura.sql` riceve la quinta
causa: il test 1 (l'invariante, che ora guarda la colonna e non solo il nome) e il test 8, costruito. Sullo scratch:
senza 6 su 8, con l'estratto e la passata del sync 8 su 8.

**Esito (2026-11-16, Tid):** `-99` applicato, `ci_apply` passato (il sync, processo 100, ha potato le quattro righe
prima dell'apply, 110), pgTAP verdi.

### 12.6 Richieste al team BE/FE (dopo l'apply; FE1 prima del merge)

| # | File | Che cosa |
| --- | --- | --- |
| BE5 | `backend/apps/documenti/services/template_asset_admin_service.py:53-88` (`_MIME_WHITELIST_PER_TIPO`, `_MIME_EXT_FALLBACK`), `:370-400` | Le due mappe escono: formati ed estensioni si leggono da `documenti.tipi_asset_documento_formati` ⨝ `config.formati_file`. Il form può mostrare i formati ammessi. Il controllo dei byte resta; il rifiuto del formato dichiarato arriva dal DB (`E_DOCUMENTI_FORMATO_NON_AMMESSO`) |
| BE11 | `backend/apps/documenti/db/documenti_repository.py:1205-1221` (`get_tipo_asset`), `:1408-1420` (`get_tipo_file_documento_by_codice`); `template_asset_admin_service.py:352-365`; `document_generation_service.py:294-300`, `:1405` | ⛔ Leggono `attivo`, che non c'è più: la query fallisce. Il controllo «tipo non attivo» esce: un tipo c'è o non c'è |
| BE12 | `backend/apps/documenti/services/document_generation_service.py:109-123` (`_MIME_WHITELIST_ALLEGATO`, `_MIME_EXT_FALLBACK_ALLEGATO`), `:1373-1381` | Come BE5, da `documenti.tipi_file_documento_formati`; il messaggio «Ammessi: PDF, JPEG, PNG» si compone dalla lista |
| BE13 | `backend/apps/core/db/dbops_repository.py:160-185` (`_LOOKUP_SPECIALIZZATE`); `frontend/src/config/components/TemplateAssetSearchTable.vue:51`, `TemplateAssetDrawer.vue:277`, `TemplateDocumentoDrawer.vue:419`, `TemplateDocumentiSearchTable.vue:58`, `TemplateVersioneDrawer.vue:244`; `backend/apps/core/tests/db/test_lookup_codici_pagina_oltre.py` | I quattro storici entrano fra le lookup specializzate come i tre della versione (`extra_col: etichetta_key`, `has_attivo: False`): la lookup generica filtra su `attivo`. Le cinque tendine passano a `useLookupEtichettato`, come quelle della versione |
| BE14 | `error_policies_generated.py` (rigenerato), `error_messages_fallback.py` | Il codice nuovo `E_DOCUMENTI_FORMATO_NON_AMMESSO` (`DATO_ERRATO`) |
| FE1 | `frontend/src/locales/it.json`, `en.json` | ⛔ Le 21 chiavi: `config.formati_file.{png,jpeg,svg,webp,gif,pdf,css}`, `documenti.tipi_asset_documento.{logo,firma,immagine,pdf,css}`, `documenti.tipi_file_documento.{pdf_finale,allegato}`, `documenti.tipi_documento_output.{preventivo,contratto,offerta_commerciale,ordine_vendita,ddt_vendita,fattura_vendita}`, `documenti.render_engine_documento.weasyprint`. Senza, `check_i18n_keys` è rosso in CI |

**Fuori perimetro, segnalato**: `backend/apps/core/services/email_outbox_service.py:62` (`ALLOWED_MIME_TYPES`) è la
terza lista dei formati; può abbinarsi a `config.formati_file` quando un giro delle email lo apre.


### 12.7 Esito BE/FE (sessione BE, 2026-11-16)

* **BE11, BE5, BE12** — Nuovo BB `apps/core/db/formati_file.py`: `sql_formati_ammessi` (la join abbinamento ⨝
  `config.formati_file` come lista jsonb) ed `estensione_del_formato`. Lo usano `get_tipo_asset`,
  `get_tipo_file_documento_by_codice` e la lookup specializzata. Le quattro mappe Python sono ritirate. La risorsa
  non ha più un controllo del formato in Python: la rifiuta il DB, che arriva all'API come 400 col messaggio del
  catalogo (provato su dbdev). Gli allegati della stampa restano controllati **prima del render**, sulla lista letta
  dal DB, e il messaggio «Ammessi: …» si compone da quella lista.
* **BE13** — I quattro vocabolari entrano nelle lookup specializzate (`has_attivo: False`). Tipo di risorsa e tipo di
  file portano anche `formati`: lo handler accetta ora `altre_colonne`. Le cinque tendine passano a
  `useLookupEtichettato`, e il drawer della risorsa mostra i formati ammessi e li usa come `accept`.
* **BE10, BE14** — Policy rigenerate (DB allineato a git), messaggi di ripiego per i tre codici nuovi. Il ripiego di
  `E_DOCUMENTI_GENERATO_DELETE_BLOCKED` resta com'è: ricopia il catalogo, che dice ancora «append-only per audit».
* **BE7, BE9, FE1** — Fatte. ⚠️ Fatto datato (dbdev, 2026-11-16): le fixture `dbops.fn_pgtap_*` chiudono con
  `SET CONSTRAINTS ALL IMMEDIATE`, quindi il controllo del PDF principale (D20) scattava sull'INSERT della stampa
  nei quattro test BE che stampano dopo una fixture. In produzione nessun percorso rende i vincoli immediati
  (verificato su `pg_proc`). I test riportano quel vincolo a differito col BB di test
  `documenti/tests/db/_stampa.py`.
* **Rilettura (`/verifica`, 2026-11-16)** — Con l'ok di Tid:
  * il rifiuto del formato di una risorsa è provato sul DB vero fino alla traduzione dell'API (400
    `E_DOCUMENTI_FORMATO_NON_AMMESSO`, `test_scritture_dinamiche_db` 2-bis);
  * la query «un tipo di risorsa che ammette un formato», ricopiata in tre test DB, è ora
    `tipo_asset_che_ammette` in `documenti/tests/db/_stampa.py`;
  * le liste dei modelli e delle risorse e il pannello della risoluzione mostrano il tipo con la stessa etichetta
    delle tendine: il BE porta `tipo_documento_output_etichetta_key` e `asset_tipo_etichetta_key`, la
    `descrizione` resta per ordinamento ed export;
  * il drawer della risorsa dice di nuovo il limite di dimensione, letto dal parametro
    `documenti_asset_upload_max_mb`;
  * `useLookupEtichettato` con `campoCodice: 'id'` ripiegava sull'id (un numero a video) quando la chiave manca
    dai locales: ora ripiega sul `codice` della riga. Presidio delle cinque tendine:
    `config/components/TemplateTendineVocabolari.spec.js`.
## 13. Giro 3 — la pubblicazione (scritto e applicato il 2026-11-16)

Via di Tid il 2026-11-16 («ok procedi giro 3»). Decisione di riferimento: Q3 (§7). Numeri dal primo libero.

### 13.1 Che cosa è scritto

| ChangeSet | Che cosa | Difetti |
| --- | --- | --- |
| `20261116-01` (`00_schema/documenti`) | `chk_template_documenti_versioni_valido_dal_pubblicata` esce, entra `chk_template_documenti_versioni_valido_dal_fuori_bozza`: la data d'inizio è obbligatoria per ogni stato fuori bozza. Col suo COMMENT | D3 |
| `-02` (`20_code/documenti`) | `trgfn_template_documenti_versioni_protect_pubblicata` guarda anche la bozza: una versione nasce in BOZZA (`INSERT`), ne esce solo a porta del verbo aperta e nella forma della pubblicazione (le sole date cambiate), fuori bozza non si modifica come prima. Il proprietario della tabella (seed, changeSet, `script.fn_is_proprietario_tabella`) scrive lo stato senza porta. Codice nuovo `E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO` (`TECNICO`). Il trigger, tolto per funzione e ricreato, diventa `…_a05_protect_pubblicata_ins_upd`: monta l'`INSERT`, e in `a05` l'immutabilità parla prima del guard comune delle date | D3, M §4.3 |
| `-03` (`20_code/documenti`) | `fn_pubblica_template_documento_versione`: la porta vale per le due scritture del verbo e prende il suo nome, `zeroerp.allow_template_versione_pubblicazione_override` (prima `…_chiusura_override`), e si richiude anche in errore; una bozza spenta non si pubblica (`E_DOCUMENTI_VERSIONE_PUBBLICA_SPENTA`, `CONFLITTO_STATO`, la frase dice numero e template). COMMENT al presente | D3, D4, M §4.3 |
| `-04` (`20_code/documenti`) | `fn_crea_bozza_da_versione`: la destinazione è un modello dello stesso documento, con la regola di `fn_template_motivo_non_coerente` (`E_DOCUMENTI_COPIA_DOCUMENTO_DIVERSO`, `TECNICO`); il modello che non esiste è `E_PARAMETRO_INVALIDO` invece del 23503; il numero conteso è `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` (`CONFLITTO_STATO`) invece del 23505 grezzo. COMMENT e commento del corpo senza brief | D13, M §4.3 |

**CSV**: `config/codici_errore.csv` e `messaggi_errore.csv`, i quattro codici nuovi (id 1505-1508); la nota di
`E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE` riscritta al presente (aveva «Fase A», «Guard A1», un id di changeSet).

**pgTAP**: nuovo `documenti/test-documenti-pubblicazione-e-copia-v1.sql` (27 test: la forma, si nasce in bozza e se
ne esce solo pubblicando, la porta, la fase, la bozza spenta, i rifiuti della pubblicazione mai provati, la copia).
Riscritti, perché girando come applicazione facevano nascere una versione PUBBLICATA o la pubblicavano con un
UPDATE: le fixture di `test-documenti-generati`, `-generati-eventi`, `-generati-file`,
`test-sorgente-documenti-generati-v1`, `-vocabolari-forma-v1`, `-stampa-e-storia-v1` (bozza, poi il verbo);
`test-documenti-template-versioni` (le pubblicazioni dal verbo; il 3 prova la sovrapposizione con lo stesso inizio);
`test-fn-pubblica-template-documento-versione-v1` (il 17 arriva al vincolo da una pubblicazione dentro una
OBSOLETA, invece che da un INSERT di una OBSOLETA; 21 e 23 con la porta col nome nuovo).

**Doc**: le pagine `manual/` di `protect_pubblicata` (riscritta), `fn_pubblica_template_documento_versione`,
`fn_crea_bozza_da_versione`, `template_documenti_versioni`; guida `documenti-e-stampe` §2.3 e §11.

### 13.2 Che cosa è cambiato rispetto al censimento

* **Il proprietario passa senza porta.** Q3 diceva «il seed dello standard, scritto dall'owner, passa». Oggi tutti
  i seed pubblicano dal verbo; passa senza porta chi costruisce standard da owner, cioè tre pgTAP
  (`test-documenti-template-standard-v1`, `-personalizza-v1`, `-template-porta-unica-v1`, `pgtap-runner: owner`).
  Il riconoscimento è lo stesso del guard di sola lettura dello standard. L'immutabilità fuori bozza vale anche per
  il proprietario, come prima.
* **Una porta, col nome del verbo.** Q3 riusava la porta della chiusura; il nome diceva «chiusura» e avrebbe
  mentito sulla pubblicazione. Nessun lettore fuori dal DB e dai pgTAP.
* **La fase passa ad `a05`.** Trovato scrivendo: in `a10` il guard comune delle date (`a10_date_validita`) veniva
  prima, e su una PUBBLICATA con le date invertite la frase mandava a correggere una data che non si può cambiare
  (test 11 del file nuovo, rosso prima).
* **D13 e l'origine dichiarata.** Il controllo «stesso documento» vale per ogni copia, non solo senza origine; con
  l'origine dichiarata resta in più il guard della derivazione. Non si chiede che l'origine dichiarata sia la
  versione copiata: la copia di una copia può dichiarare lo standard da cui viene il contenuto.
* **La gara sul numero non si costruisce** in una sessione sola: il pgTAP fissa il patto fra il verbo e il nome del
  vincolo che riconosce. La seconda sede della numerazione (`next_versione_num` del servizio, per la versione nuova
  scritta da zero) resta il residuo già dichiarato (§3.5).
* **I casi di §5 sulla pubblicazione** (i tre rifiuti mai provati, lo stesso inizio, la retrodatazione dentro
  un'OBSOLETA) e i rami `E_PARAMETRO_INVALIDO` della copia sono ora costruiti.

### 13.3 Fatti datati (dbdev, 2026-11-16)

* Versioni: 5 bozze, 18 pubblicate, 46 obsolete, tutte accese; nessuna fuori bozza senza `valido_dal`: l'`ADD
  CONSTRAINT` del `-01` valida.
* Il trigger di `protect_pubblicata` ha un solo montaggio (`…_a10_protect_pubblicata_upd`).
* Dopo l'apply: i quattro changeSet sono nel `databasechangelog`, il montaggio è uno solo
  (`…_a05_protect_pubblicata_ins_upd`).

### 13.4 Le prove (scratch, owner, estratto in `ROLLBACK`)

⚠️ Lo scratch gira da owner, e l'owner non può assumere `zeroerp_app`: da owner il guard nuovo lascia passare per
costruzione. Per i test che girano come applicazione la prova ridefinisce, dentro la transazione ritirata,
`script.fn_is_proprietario_tabella` perché dica «no» sulla sola tabella delle versioni; i tre test da owner girano
così come sono. Con la simulazione dei quattro codici errore.

* Il test nuovo: senza l'estratto 8 su 27, con l'estratto 27 su 27 (i rossi senza, spiegati in testata).
* Invariati senza e con l'estratto: gli altri 21 pgTAP di `documenti`, `config/test-grammatica-etichetta-sorgenti-v1`,
  `rls/test-rls-documenti-satelliti`. `test-fn-pubblica-template-documento-versione-v1` 22 → 23 su 23 (il 21 vuole
  la porta col nome nuovo). Rossi uguali nelle due corse, da owner: `-generati-eventi` 1, `-lookup` 1,
  `-template-standard-app-v1` 4, `-vocabolari-forma-v1` 1 (perimetro e privilegi dell'applicazione).
* Presidi verdi senza e con: `builder-pgtap-vincoli-immediate`, `comment-al-presente`, `riferimenti-morti`,
  `security-definer-search-path`, `stati-check-scrittori`, `vw-codici-errore-motivo-nominato`,
  `vw-codici-errore-valore-atteso`, `codici-errore-identita`, `costanti-catalogo-citate-dal-codice`,
  `catalogo-messaggi-errore-completo`, `rubinetto-primo-motivo`, `vw-funzioni-check-codici-sotto-jit`.
* Cancelli statici della CI verdi; `prossimo_changeset --doppi` pulito. `check_i18n_keys` rosso con le stesse 21
  chiavi del giro 2 (FE1): il giro 3 non ne aggiunge.

### 13.5 Per l'apply (Tid)

1. `/verifica-db` in una sessione nuova, sul lavoro non committato.
2. L'apply; poi `ci_apply` come sempre.
3. I pgTAP come applicazione: il nuovo, gli otto riscritti (§13.1), i tre da owner e i presidi di §13.4.
4. La doc auto-generata rigenerata: le schede delle tre funzioni e della tabella (COMMENT e vincolo nuovi).
5. Il backend **non** si rompe: non scrive stati fuori bozza (BE4) e non legge il nome della porta.

✅ **Fatto da Tid il 2026-11-16**: l'apply e i pgTAP verdi. La doc auto-generata è rigenerata: le schede delle tre
funzioni portano la porta e il trigger nuovi, quella della tabella il vincolo `…_valido_dal_fuori_bozza`, la
scheda della copia `E_DOCUMENTI_COPIA_DOCUMENTO_DIVERSO` (verificato dalla sessione DB). Resta il commit.

### 13.6 Richieste al team BE (sbloccate il 2026-11-16)

| # | File | Che cosa |
| --- | --- | --- |
| BE4 ✅ | — | Verificata dalla sessione DB: `create_versione` fissa `BOZZA`, `VERSIONE_UPDATE_COLUMNS` non ha `stato`, la pubblicazione chiama il verbo; i test BE con versioni pubblicate sono mock. Niente da fare |
| BE15 | `backend/apps/documenti/services/template_versioni_admin_service.py:161-164` (`_CHECK_CONSTRAINTS`); `backend/apps/core/tests/services/test_payload_helpers.py:848-854`; `docs/it/backend/documenti/manual/api_documenti_templates.md:509` | Il vincolo si chiama `chk_template_documenti_versioni_valido_dal_fuori_bozza` e vale per ogni stato fuori bozza. Dal backend non si raggiunge più (l'`INSERT` fuori bozza lo ferma prima il guard, la pubblicazione chiede `valido_dal`): la voce si rinomina o esce |
| BE16 | `error_policies_generated.py` (rigenerato), `error_messages_fallback.py` | I quattro codici nuovi: `E_DOCUMENTI_VERSIONE_STATO_FUORI_VERBO` e `E_DOCUMENTI_COPIA_DOCUMENTO_DIVERSO` (`TECNICO`), `E_DOCUMENTI_VERSIONE_PUBBLICA_SPENTA` e `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` (`CONFLITTO_STATO`); la nota di `E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE` riscritta |

Facoltativo, non bloccante: il frontend può spegnere «Pubblica» su una bozza spenta, invece di aspettare il 409. Il
clone nello stesso modello (`clone_versione`) riceve ora il numero conteso come `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE`
e non più come `IntegrityError`; la mappa `_UNIQUE_CONSTRAINTS` resta per `create_versione`.

## 14. Giro 4 — risoluzione, scarto, asset (applicato il 2026-11-16)

Via di Tid il 2026-11-16 («riprendi le attività del documento», dopo il commit del giro 3). Decisioni di
riferimento: Q4 e Q13 (§7). Numeri dal primo libero.

### 14.1 Che cosa è scritto

| ChangeSet | Che cosa | Difetti |
| --- | --- | --- |
| `20261116-05` (`20_code/documenti`) | `documenti.fn_template_motivo_non_stampabile(modello, versione DEFAULT NULL)`, `BEGIN ATOMIC`: perché il modello oggi non stampa (`MODELLO_INESISTENTE`, `MODELLO_SPENTO`, `NESSUNA_VERSIONE_VALIDA`, `VERSIONE_NON_IN_USO`), letto da `vw_template_versioni_stampabili` e non ricopiato. Gemello di `fn_template_motivo_non_coerente`. Il COMMENT della vista delle stampabili elenca il lettore nuovo | Q13 (regola del 2) |
| `-06` (`20_code/documenti`) | `fn_risolvi_template_applicabile`: senza tipo, le frasi nominano il documento con la sorgente (descrizione, o codice) invece di «?»; il modello indicato chiede il motivo al BB; la frase di `NESSUNA_VERSIONE_VALIDA` dice «in vigore». Commento e COMMENT al presente; firma `%TYPE` come nel `20261021-09` | D9, M6, M §4.3 |
| `-07` (`20_code/documenti`) | `trgfn_documenti_generati_check_coerenza`: la terza domanda, il modello stampa oggi con la versione della stampa (il BB con la versione). Stesso codice, `E_DOCUMENTI_GENERATO_COERENZA`, col motivo nel contesto; la prima domanda prende anche lei un motivo, `VERSIONE_DI_ALTRO_MODELLO`. Commento e COMMENT al presente | Q13, M §4.3 |
| `-08` (`20_code/documenti`) | `vw_template_personalizzati_scarto`: lo standard di riferimento si sceglie come prima e si cerca fra quelli che stampano con un join esterno; lo stato `STANDARD_NON_STAMPA` viene per primo; `standard_template_documento_id` nomina lo standard anche quando non stampa. Stesse colonne; COMMENT al presente | D5, M §4.3 |
| `-09` (`20_code/documenti`) | `documenti.vw_template_asset_utilizzabili`, `security_invoker`: le risorse accese e valide alla data operativa, con id, azienda, tipo, codice interno | D19 |

**CSV**: `config/codici_errore.csv`, le note dei sei codici della risoluzione e di `E_DOCUMENTI_GENERATO_COERENZA`
riscritte al presente (via brief, «rev», sigle; M6: «in vigore» al posto di «PUBBLICATA»; i motivi nuovi);
`messaggi_errore.csv`, messaggio, causa e soluzione di `E_DOCUMENTI_GENERATO_COERENZA` (la frase dice anche
«oggi non stampano»). Nessun codice nuovo.

**pgTAP**: nuovo `documenti/test-documenti-risoluzione-scarto-asset-v1.sql` (26 test, soggetti costruiti: un'azienda
nuova, tre suoi modelli, tre risorse; anche i casi di §5 sulla risoluzione: `NON_RISOLTO` nella vista e nella stampa,
i motivi `SORGENTE` e `TIPO` chiesti direttamente, la versione di un altro modello). Riscritti: `test-documenti-versione-contesto-v1`
e `rls/test-rls-documenti-satelliti` (stampavano da una bozza: la versione si pubblica dal verbo prima delle stampe);
`test-documenti-template-porta-unica-v1` (l'8 sulla frase «in vigore», il 13 sulla frase nuova della coerenza);
`test-documenti-template-standard-v1` (il 25 sulla frase nuova della coerenza; 37-38 aggiunti dalla revisione,
§14.7: lo standard d'origine, o il predefinito della coppia, che non stampa più).

**Doc**: pagine `manual/` nuove `fn_template_motivo_non_stampabile`, `vw_template_asset_utilizzabili`; riscritte
`fn_risolvi_template_applicabile` (tolto il limite del «?»), `trgfn_documenti_generati_check_coerenza`,
`vw_template_personalizzati_scarto` (tolto il limite dello standard che non stampa), `vw_template_versioni_stampabili`,
`fn_template_motivo_non_coerente`, `template_asset` (tolto il limite «nessuna sede DB»), `documenti_generati` (tolto il
limite Q13). Guida `documenti-e-stampe` §2.4, §3.4, §4.3, §11, §12.

### 14.2 Che cosa è cambiato rispetto al censimento

* **Q13 ha estratto un BB.** La risoluzione componeva «perché il modello indicato non stampa» sul posto (vista +
  modello acceso); la coerenza della stampa è la seconda occorrenza. Il BB è gemello di
  `fn_template_motivo_non_coerente`, e la frase per l'operatore resta una sola, nella risoluzione: il trigger,
  come per le altre sue regole, mette solo il motivo nel contesto. Nessun codice nuovo.
* **«Alla data» (la domanda di §11.4)**: è la data operativa al momento dell'`INSERT`, la stessa che la
  risoluzione usa un istante prima. La versione deve essere proprio quella in uso, non una qualunque valida in
  passato: una stampa nuova da una versione superata è il caso che Q13 chiude. La ristampa fedele non scrive
  stampe (rilegge la vecchia), e non passa di qui.
* **Sorgente e azienda non si guardano.** La risoluzione non le guarda, e la stampa segue il suo documento, che
  esiste (lo verifica il guard della sorgente). Le eccezioni ATTIVO del giro 1 restano intere.
* **Il trigger resta `SECURITY INVOKER`.** Modelli e versioni non hanno sicurezza di riga (letto sullo scratch il
  2026-11-16, `relrowsecurity = false`; la stampa sì): non c'è una riga correlata che chi scrive non vede.
* **D19 è una vista, come la regola gemella delle versioni.** Il backend la legge con un join nel render e con
  `EXISTS`/`NOT EXISTS` nel filtro della lista (BE6). Fino a BE6 la regola ha due copie: lo dice la pagina della vista.
* **D5: niente ripiego**, come deciso (Q4). Senza standard di riferimento, `standard_template_documento_id` è NULL;
  con uno standard d'origine spento, lo nomina.
* **Due fixture stampavano da una bozza** («il patto della forma non guarda lo stato»): con Q13 la stampa nasce
  solo dalla versione in uso, e le fixture pubblicano dal verbo prima.

### 14.3 Fatti datati (scratch, 2026-11-16)

* `relrowsecurity`: `documenti_generati` sì; `template_documenti`, `template_documenti_versioni`, `template_asset` no.
* Gli standard di seed sono dei sei documenti di vendita, ciascuno col tipo della sua sorgente (changeSet di
  `80_data`): il pgTAP costruisce le coppie senza standard su (CONTRATTO, PREVENTIVO) e sulla sorgente
  `ORDINE_ACQUISTO`.

### 14.4 Le prove (scratch, owner, estratto in `ROLLBACK`)

Con la simulazione del messaggio riscritto di `E_DOCUMENTI_GENERATO_COERENZA` (un changeSet di prova fuori dal repo).

* Il test nuovo: senza l'estratto si interrompe al 4 (il BB non esiste), con l'estratto 26 su 26.
* I quattro riscritti, senza → con: `-template-porta-unica-v1` 15 → 17 su 17, `-template-standard-v1` 35 → 36 su 36
  (38 dopo la revisione, §14.7), `-versione-contesto-v1` 14 → 15 su 15 (i rossi senza sono le frasi nuove), `rls/test-rls-documenti-satelliti`
  13 su 13 in entrambe. Prima della riscrittura, con l'estratto, i due che stampavano da una bozza erano rossi
  (`-versione-contesto-v1` 11 su 15, `rls/…-satelliti` interrotto): il caso che Q13 chiude.
* Invariati senza e con: gli altri 19 pgTAP di `documenti`, `config/test-grammatica-etichetta-sorgenti-v1`,
  `config/test-fk-auth-user-ponte-django-v1`, `dbops/test-sorgenti-struttura-v1`,
  `script/test-trgfn-default-emittente-fiscale-v1`, `vendite/test-registri-per-emittente-v1` (anche loro scrivono
  stampe). Rossi uguali nelle due corse, da owner: `-generati-eventi` 1, `-lookup` 1, `-template-standard-app-v1` 5,
  `-vocabolari-forma-v1` 1, `-pubblicazione-e-copia-v1` 8 (senza la ridefinizione del proprietario usata nel giro 3).
* Presidi verdi senza e con: `comment-al-presente` (`dbops`, `catalogo`), `riferimenti-morti`,
  `security-definer-search-path`, `codici-errore-identita`, `costanti-catalogo-citate-dal-codice`,
  `builder-pgtap-vincoli-immediate`, `stati-check-scrittori`, `vw-codici-errore-motivo-nominato`,
  `vw-codici-errore-valore-atteso`, `rls-perimetro-scoperto`, `rls-viste-security-invoker`,
  `catalogo-messaggi-errore-completo`, `rubinetto-primo-motivo`.
* Cancelli statici della CI verdi (il `forme_changeset` ha fermato una prima stesura della risoluzione senza
  `%TYPE`: corretta); `prossimo_changeset --doppi` pulito. Catalogo identico prima e dopo ogni prova.

### 14.5 Per l'apply (Tid)

✅ **Fatto il 2026-11-16**: verifica (§14.7), apply, pgTAP verdi, doc auto-generata rigenerata, commit `90eb95a09a`.

1. `/verifica-db` in una sessione nuova, sul lavoro non committato.
2. L'apply; poi `ci_apply` come sempre. Nessun trigger nuovo, nessun montaggio cambiato.
3. I pgTAP: il nuovo, i quattro riscritti (§14.1) e i presidi di §14.4.
4. La doc auto-generata rigenerata: nascono le schede di `fn_template_motivo_non_stampabile` e di
   `vw_template_asset_utilizzabili`; cambiano quelle di risoluzione, coerenza, scarto e stampabili (COMMENT).
5. Il backend **non** si rompe: nessuna colonna tolta, nessun codice nuovo. Una stampa da una versione che non è
   quella in uso ora è rifiutata, ma il servizio la sceglie dalla risoluzione un istante prima.

### 14.6 Richieste al team BE/FE (sbloccate dal 2026-11-16)

| # | File | Che cosa |
| --- | --- | --- |
| BE6 | `backend/apps/documenti/db/documenti_repository.py:404` (`_ASSET_UTILIZZABILE_OGGI`), `:1086-1093` (filtro `utilizzabili` della lista), `:1142-1162` (`get_asset_per_render`); `backend/apps/documenti/tests/services/test_documenti_repository_asset.py:184-188` | La condizione esce: il render legge `documenti.vw_template_asset_utilizzabili` (join su `template_asset_id`), la lista con `EXISTS` / `NOT EXISTS` sulla vista. Il test che confronta la stringa si riscrive sulla vista |
| BE6-bis | `frontend/src/locales/it.json:5854-5862` e `en.json` (blocco `config.modelli_documenti.scarto`); `frontend/src/core/utils/severity.js:810-824` (`STATO_SCARTO_TEMPLATE_MAP`); `backend/apps/documenti/db/documenti_repository.py:450-453` (il commento elenca gli stati) | Lo stato nuovo `STANDARD_NON_STAMPA` della colonna «Allineamento allo standard»: le due chiavi (`STANDARD_NON_STAMPA`, `_hint`: «Lo standard con cui confrontarla manca, è spento o oggi non stampa») e il colore (proposta: `warn`) |
| BE17 | `backend/apps/core/services/error_policies_generated.py` (rigenerato), `error_messages_fallback.py:447`, `:460-461` | Le note riscritte dei sei codici della risoluzione e di `E_DOCUMENTI_GENERATO_COERENZA`. I fallback: `E_DOCUMENTI_GENERATO_COERENZA` dice anche che il modello oggi non stampa; `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE` dice «in vigore» invece di «pubblicata valida» |

Il servizio di stampa non cambia: sceglie modello e versione dalla risoluzione e li scrive un istante dopo.

### 14.7 Revisione del giro 4 (`/verifica`, 2026-11-16)

Letti i cinque changeSet contro la doc auto-generata (corpi di risoluzione, coerenza e scarto: cambiano solo le
righe dichiarate), i CSV, il pgTAP nuovo e i quattro riscritti, le pagine `manual/` e la guida; verificato che il
servizio di stampa scriva la versione restituita dalla risoluzione (`document_generation_service._resolve_template`)
e che vista e funzione nuove ricevano i privilegi dal loop di `ci_apply` (linee-guida-sql §11.8).

* **Corretto — il caso principale di D5 non aveva un test.** Il pgTAP nuovo prova solo la coppia senza standard
  (`standard_template_documento_id` NULL); lo standard d'origine che smette di stampare, e la colonna che lo nomina
  comunque, no. Aggiunti 37-38 a `test-documenti-template-standard-v1` (runner owner: spegne la v2 dello standard).
  Prova sullo scratch con la simulazione del messaggio: senza l'estratto 35 su 38, con l'estratto intero 38 su 38;
  con l'estratto senza `-08` 36 su 38, rossi proprio 37 e 38.
* Corrette due frasi: la testata del pgTAP nuovo contava l'11 fra i casi corretti dal giro (era già rifiutato); la
  pagina di `fn_template_motivo_non_stampabile` non nominava le versioni scadute fra i casi di `NESSUNA_VERSIONE_VALIDA`.

### 14.8 Esito BE/FE (sessione BE, 2026-11-17)

* **BE6** — `_ASSET_UTILIZZABILE_OGGI` è un `EXISTS` su `documenti.vw_template_asset_utilizzabili`, letto dal render
  (`get_asset_per_render`) e, con `NOT`, dal filtro `utilizzabili` della lista: la regola non ha più una copia BE.
  Il test della stringa vuole la vista e nessuna colonna `validita`.
* **BE6-bis** — `STANDARD_NON_STAMPA` nella colonna «Allineamento allo standard» e nel drawer: colore `warn`, le due
  chiavi i18n.
* **BE15, BE16, BE17** — Policy rigenerate; ripieghi senza `%s` per i quattro codici del giro 3, frasi nuove di
  `E_DOCUMENTI_GENERATO_COERENZA` e `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE`; la voce del vincolo
  `…_valido_dal_pubblicata` esce dalla mappa (dal backend non si raggiunge). Le due fixture DB che stampavano da una
  bozza pubblicano dal verbo (`pubblica_per_stampare`, `documenti/tests/db/_stampa.py`).
* **Rilettura (`/verifica`, 2026-11-17)** — 372 test sul DB vero (`documenti`, `vendite`) verdi. Corretti tre commenti
  stantii di `template_versioni_admin_service.py`. Due richieste al team DB:
  * **R1 — il numero della versione ha due sedi.** `create_versione` lo calcola nel backend
    (`next_versione_num`, `MAX + 1`) e, se due scritture lo prendono insieme, la UNIQUE arriva come 400
    `E_DOCUMENTI_VALIDATION` «race condition: riprovare»; la copia lo calcola nel DB (`fn_crea_bozza_da_versione`)
    e lo stesso fatto è 409 `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE`. Stesso caso, due regole e due codici. Si
    chiede la sede DB anche per la nascita di una bozza nuova (un verbo, o il numero assegnato dal DB), col codice
    della copia e la sua nota allargata a chi lo solleva; il backend ritira `next_versione_num` e la voce della
    UNIQUE in `_UNIQUE_CONSTRAINTS`.
  * **R2 — la causa di `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE` è stantia** (`messaggi_errore.csv`): dice ancora
    «una versione pubblicata, attiva e valida oggi» e «la sua versione pubblicata è spenta». Dal 2026-11-14 stampa
    anche una OBSOLETA ancora in vigore (M6: «in vigore»).

## 15. Giro 5 — pulizia e metadati: il censimento sul vivo, 2026-11-16

Via di Tid il 2026-11-16 («riparti per questa attività il giro 5»). §3.4, §4 e §5 sono del 2026-11-14: i giri 1-4
ne hanno chiuso una parte. Qui l'elenco riletto su dbdev (`obj_description`, `col_description`,
`pg_get_functiondef`, `config.codici_errore`, `config.messaggi_errore`, i pgTAP), dopo l'apply del giro 4.

### 15.1 Già chiuso dai giri precedenti

* **M1, M2, M5, M7** (giro 1), **M6** nelle note dei codici (giro 4). **M3** è senza oggetto: il `block_delete`
  dell'asset è ritirato, il rifiuto sta sul BB (giro 1).
* Le tabelle e le viste nate o riscritte nei giri 1-4 hanno COMMENT al presente: i sette vocabolari, i due
  abbinamenti, stampa-eventi-file, `vw_template_asset_utilizzabili`, `vw_template_personalizzati_scarto`,
  `vw_template_versioni_stampabili`; così i COMMENT delle funzioni riscritte (risoluzione, coerenza, copia,
  pubblicazione, `protect_pubblicata`, `protect_snapshot`, il BB dei motivi).
* §5: la versione di un altro modello, i motivi `SORGENTE` e `TIPO`, `NON_RISOLTO` nella vista e nella stampa (giro 4);
  i rifiuti della pubblicazione, lo stesso inizio, la retrodatazione, i rami `E_PARAMETRO_INVALIDO` della copia
  (giro 3). **I blocchi di spegnimento dei vocabolari** sono senza oggetto: nessun vocabolario ha più `attivo`
  (giro 2).
* `E_DOCUMENTI_VERSIONE_PUBBLICATA_IMMUTABILE`: la nota è al presente (giro 3) e il messaggio dice già «nemmeno
  quando è superata».

### 15.2 L'elenco chiuso del giro 5

**A. COMMENT che dicono il falso o cronaca** (§4.1, §4.3), riletti il 2026-11-16:

| Oggetto | Che cosa porta |
| --- | --- |
| funzioni `fn_personalizza_template_standard`, `fn_template_esito_risoluzione`, `fn_template_motivo_non_coerente` | data, brief, sigle (`§10.3 K-n`, `D-n`, `Q-2`) |
| funzioni `fn_guard_versione_contesto`, `trgfn_documenti_generati_guard_versione_contesto` | brief, `D-C4` |
| colonne `documenti_generati_eventi.user_id`, `.detail` | citano `STORAGE_ORPHAN`, ritirato nel giro 1 (trovate il 17-11, scrivendo) |
| trigger function `trgfn_documenti_generati_file_protect_file`, `trgfn_template_asset_protect_file`, `trgfn_template_documenti_versioni_block_delete` | «Guard A7-bis», «Guard A4», «Guard A2»; quella dell'asset tace `codice`, `descrizione`, `attivo` fra i campi liberi (M4) |
| trigger function `trgfn_template_documenti_versioni_guard_derivata_da`, `trgfn_template_standard_guard_sola_lettura` | data, brief, sigle |
| vista `vw_template_risoluzione_emittente` | data, brief, `§10.3 K-5` |
| colonne `template_asset.validita`, `template_documenti_versioni.validita` | «rev 2026-05-14» |
| colonne `template_documenti.standard`, `template_documenti_versioni.derivata_da_versione_id`, `.formato_template`, `.page_format`, `.page_orientation`, `.versione_contesto` | brief, sigle |
| vincoli `chk_template_documenti_standard_senza_emittente`, `uq_template_documenti_id_tipo_sorgente` | brief, sigle, data |
| trigger `trg_template_documenti_a10_default_emittente_ins` | brief |
| COMMENT di tabella `documenti_generati`, `template_asset`, `template_documenti`, `template_documenti_versioni` | veri ma di una riga, generici: si riscrivono interi, come i vocabolari del giro 2 |
| **corpo** di `trgfn_template_asset_protect_file` | «Campi modificabili: meta, validita»: è M4, dice il falso, e si riapre. La cronaca negli altri corpi («per futuro Fase B» in `protect_file` del file, le date nei commenti) resta: §4.3, non si apre un `CREATE OR REPLACE` per un commento |

**B. Senza COMMENT** (§4.2), contati sul vivo il 2026-11-16 (fatto datato): 162 colonne di tabella su 220 (le
sei di audit dei vocabolari, quasi tutte quelle di stampa, file, eventi, asset, modelli, versioni), 34 colonne
delle quattro viste, 61 CHECK su 67, 20 UNIQUE su 26, 24 FK su 25; 8 trigger scritti a mano sulle trigger function
dello schema (`protect_file` ×2, `protect_snapshot`, `guard_versione_contesto`, `block_delete_protected`,
`guard_derivata_da`, i due `guard_standard`). I trigger delle automazioni (audit, `tx_id`, storico, lock, ATTIVO,
`codice_maiuscolo`) non hanno COMMENT in nessuno schema.

**C. Codici errore** (§3.4, §4.3), riletti il 2026-11-16:

* **Note con cronaca**: `E_DOCUMENTI_GENERATO_DELETE_BLOCKED` (una storia del 2026-08-05 con un id di changeSet: non
  dice che cosa il codice è), `E_DOCUMENTI_VERSIONE_OVERLAP` (id di changeSet, date, «refactor»),
  `E_DOCUMENTI_PERSONALIZZA_NON_STANDARD`, `_TEMPLATE_DERIVAZIONE_INVALIDA`, `_TEMPLATE_STANDARD_SOLA_LETTURA`,
  `_VERSIONE_CONTESTO_DIVERSA`, `_VERSIONE_CONTESTO_NON_VERIFICABILE`, `_VALORE_NUMERICO_NON_FINITO` (brief, date,
  sigle). Finiscono nei commenti di `error_policies_generated.py` (BE2).
* **Messaggi che danno un rimedio impossibile o dicono il falso**:
  * `E_DOCUMENTI_VERSIONE_DELETE_BLOCKED`, soluzione: «per disattivare una versione usata, contrassegnarla come
    OBSOLETA». Dal giro 3 lo stato lo scrive solo la pubblicazione: il rimedio è spegnerla, o pubblicarne una nuova;
  * `E_DOCUMENTI_TEMPLATE_NON_RISOLTO`, `_NON_STAMPABILE`, `_SENZA_PREDEFINITO`, causa e soluzione: «versione
    pubblicata» (M6 sulle frasi: stampa anche la superata nella sua validità; il giro 4 ha corretto solo le note);
  * `E_DOCUMENTI_GENERATO_DELETE_BLOCKED`, `E_EVENTO_DOCUMENTO_DELETE_VIETATA`, `_UPDATE_VIETATA`: «append-only»,
    «timeline», una soluzione scritta in SQL (`INSERT … esito='KO'`);
  * `E_DOCUMENTI_ASSET_FILE_IMMUTABILE`: «i documenti riferiscono», «cambiar file»; nessun documento punta a una
    risorsa (§8.2), la ristampa la ritrova dal codice interno.
* **I nomi** (§3.4): `E_DOCUMENTI_GENERATO_DELETE_BLOCKED`, `E_DOCUMENTI_ASSET_DELETE_BLOCKED`,
  `E_DOCUMENTI_VERSIONE_DELETE_BLOCKED` in inglese accanto a `E_EVENTO_DOCUMENTO_*_VIETATA` e
  `E_FILE_DOCUMENTO_DELETE_VIETATA` (giro 1): due prefissi e due lingue per la stessa famiglia. Decisione Q16.
* **`E_DOCUMENTI_VERSIONE_OVERLAP` lo emette solo il backend**, traducendo il 23P01 per nome del vincolo
  (`template_versioni_admin_service.py:108`). Il vincolo lo raggiunge una sola strada scritta dall'applicazione,
  la pubblicazione (fuori bozza la versione non si modifica, giro 3). Decisione Q17.

**D. Fuori schema** (§4.3): la nota di `dbops.automazione_overlap` sulle versioni («refactor-overlap-v2 fase2»,
id, data) e quella di `dbops.automation_lock_columns` su `template_documenti.standard` (brief, data). Tutte e due
in un CSV con mirror `runOnChange`: si correggono lì (linee-guida-sql §11.2).

**E. pgTAP deboli** (§5), riletti il 2026-11-16:

* **Iterano su ciò che c'è:** `test-documenti-generati` 4 (l'altra azienda pescata, `999999` in mancanza);
  `test-documenti-template-asset` 3 («skip soft») e la fixture «primo emittente attivo»;
  `test-documenti-template-standard-app-v1` 3-6 (lo standard preso dal seed, skip senza);
  `test-documenti-seed-idempotenti` 1-10 (conteggi `>= N`, duplicati su colonne già UNIQUE).
* **`throws_ok` senza codice** (accettano qualunque errore: pgTAP guide, «Un errore si asserisce»), 14:
  `-generati` 142, 235, 246, 256; `-generati-eventi` 251, 264; `-generati-file` 198, 208; `-template-asset` 136,
  147, 157; `-template-versioni` 157, 168, 227 (il DELETE di una pubblicata). Non erano nel censimento del 14.
* **Casi non costruiti** rimasti: `protect_snapshot` sui passaggi NULL ↔ valore (`sorgente_riga`,
  `generato_da_user_id`); `protect_file` della stampa oltre `storage_key` e `is_principale`; la risorsa: `mime_type`,
  `file_name`, `file_size_bytes`, il cambio ammesso di `codice`, `descrizione` e date, il lock di `codice_interno`;
  le versioni: il DELETE di un'OBSOLETA e di una bozza usata da una stampa.
* **Header con id di changeSet**: `test-documenti-versione-contesto-v1` (sei id), `test-sorgente-documenti-generati-v1`
  (un intervallo). Il nome del brief in testata resta: è la forma di tutti i pgTAP.

**F. Il presidio dei COMMENT.** `documenti` entra nel presidio sul vivo (linee-guida-sql §5d: la famiglia è
riscritta). ⚠️ **Trovato censendo:** `pg_identify_object` dà `schema` NULL per i trigger, e i due presidi che ci
sono filtrano su `i.schema` (`dbops/test-comment-al-presente-v1`, `catalogo/test-comment-al-presente-catalogo-v1`):
**non vedono i COMMENT dei trigger**. Su dbdev, oggi, otto trigger di `dbops` portano il nome di un brief
(`trg_processi_accensione_a10_guard_ins_upd`, i due di `soggetti_di_prova`, i due di `credenziali_di_prova`, i due
di `installazione`, `trg_coda_lavori_a10_archiviazione_upd`; il censimento del 16-11 ne contava sette, corretto il
17-11). E il presidio di `catalogo` è già una copia di quello di `dbops`: un terzo file per
`documenti` sarebbe la terza (regola del 2). Decisione Q18.

**G. Ricadute BE** (quando il giro è applicato): BE2 (rigenerare `error_policies_generated.py` dopo le note), i
fallback dei messaggi riscritti; con Q17 (a), la traduzione del 23P01 esce dal servizio. BE8
(`template_service.py:36`) verificato il 2026-11-16: valida il filtro `stato` di una lista, una copia del CHECK
della versione nel BE. Resta del team BE: lo stato non è un vocabolario che si possa leggere.

### 15.3 Le scelte (Tid)

✅ **Tid, 2026-11-17: le quattro proposte** (Q16 restano, Q17 il verbo, Q18 un presidio solo, Q19 come `catalogo`
più i vincoli che dicono una regola).

| # | Domanda | Proposta | Alternativa |
| --- | --- | --- | --- |
| Q16 | I nomi della famiglia «non si cancella / non si modifica» | **Restano**; si riscrivono messaggi e note. Come la scelta 4 di `catalogo` (2026-11-11): un nome nuovo cambia il contratto col BE per una frase che resta vera | Una famiglia sola (`E_DOCUMENTI_<OGGETTO>_<OP>_VIETATA`), i vecchi ritirati con `obsoleto_dal`; BE e i pgTAP da riallineare |
| Q17 | `E_DOCUMENTI_VERSIONE_OVERLAP`, oggi solo nel BE | **Lo solleva il verbo**: `fn_pubblica_template_documento_versione` riconosce il 23P01 del suo vincolo, come la copia col numero conteso (D13, giro 3); la traduzione esce dal BE | Resta nel BE, la nota del codice lo dice |
| Q18 | Il presidio dei COMMENT | **Uno solo, col perimetro in elenco**: `dbops/test-comment-al-presente-v1` vede anche i trigger, prende `catalogo` (la copia si ritira) e `documenti`; gli otto COMMENT di `dbops` si riscrivono in questo giro | Un file per `documenti` che vede i trigger; i due esistenti e gli otto di `dbops` nel brief `dbops`/`script` di §9 |
| Q19 | Quanti COMMENT nuovi | **Come `catalogo`** (le colonne delle tabelle, le sole colonne calcolate delle viste, i trigger scritti a mano) **più i CHECK e le UNIQUE che dicono una regola** non scritta nel nome (non `_non_vuoto`, `_obj`, `_len`, le FK, le chiavi primarie) | Solo come `catalogo` |

### 15.4 Che cosa è scritto (2026-11-17)

| ChangeSet | Che cosa | Voci |
| --- | --- | --- |
| `20261116-10` (`00_schema/documenti`) | 175 COMMENT: ogni colonna delle 15 tabelle che non ne aveva uno (audit compreso), le otto con marche, `user_id` e `detail` degli eventi, i COMMENT di tabella di stampa, risorse, modelli e versioni, le due policy di file ed eventi delle stampe (§15.5) | A, B |
| `-11` (`00_schema/documenti`) | I COMMENT dei vincoli che dicono una regola (gli esiti degli eventi, gli stati della versione, l'ordine e il principale dei file, le tre unicità delle risorse, il numero della versione); due riscritti | A, B (Q19) |
| `-12` (`20_code/documenti`) | `trgfn_template_asset_protect_file`: il commento del corpo e il COMMENT dicono quali campi sono liberi; il confronto non cambia | M4 |
| `-13` (`20_code/documenti`) | `fn_pubblica_template_documento_versione`: il 23P01 del suo vincolo esce come `E_DOCUMENTI_VERSIONE_OVERLAP`, ogni altra esclusione si rilancia; COMMENT al presente. Rollback: il `20261116-03` | C (Q17) |
| `-14` (`20_code/documenti`) | 32 COMMENT: nove funzioni (le firme ancorate a `%TYPE`), la vista della risoluzione, le colonne calcolate delle tre viste, otto trigger scritti a mano e quello del default dell'emittente | A, B |
| `-15` (`20_code/dbops`) | Gli otto COMMENT di trigger di `dbops` senza il nome di un brief | F (Q18) |
| `-16` (`80_data/changelog`) | I COMMENT di `formato_template`, `page_format`, `page_orientation`, dopo il `20261004-22` che li scrive (§15.5) | A |

Il rollback dei changeSet di soli COMMENT è il testo di prima, letto dal catalogo di dbdev il 2026-11-17 da un
generatore (scratchpad della sessione): niente ricopiato a mano.

**CSV** (mirror `runOnChange` di `80_data`): `config/codici_errore.csv`, le note di otto codici al presente;
`config/messaggi_errore.csv`, nove righe (il rimedio impossibile della versione, «pubblicata» nelle cause della
risoluzione, «append-only» e le soluzioni in SQL degli eventi, la stampa e la risorsa, la causa della
sovrapposizione); `dbops/automazione_overlap.csv` e `dbops/automation_lock_columns.csv`, le due note fuori schema.
Nessun codice nuovo, nessun codice ritirato (Q16).

**pgTAP.** Il presidio unico `dbops/test-comment-al-presente-v1` (plan 8: lo schema di trigger e policy dalla loro
tabella, il perimetro in elenco, `catalogo` e `documenti` dentro, il 7 e l'8 tengono fermi trigger e policy); **tolto**
`catalogo/test-comment-al-presente-catalogo-v1`, che era la sua copia. Riscritti: `test-documenti-generati` (13:
l'azienda dal preventivo, i codici, lo snapshot da e verso NULL), `-generati-file` (15: i codici e i vincoli per
nome, le sei colonne ferme che mancavano, `ordinamento` libero), `-generati-eventi` (i due codici),
`-template-asset` (17: due aziende costruite, le tre unicità, le cinque colonne ferme, il codice interno, i campi
liberi), `-template-versioni` (12: i codici, la sovrapposizione dal verbo, il DELETE di un'OBSOLETA),
`-template-standard-app-v1` (8: il seed dello standard si asserisce, non si salta), `-seed-idempotenti` (gli
elenchi esatti del seed e le UNIQUE dichiarate), `-pubblicazione-e-copia-v1` (il 19) e
`test-fn-pubblica-template-documento-versione-v1` (il 17) sul codice del verbo, `-lookup` (via il 14, coperto dal
seed); testate senza id di changeSet in `-versione-contesto-v1` e `test-sorgente-documenti-generati-v1`.
**Script:** `guardrail_pgtap_preambolo.py`, soglia dei `throws_ok` senza discriminante 108 → 93;
`guardrail_comment_al_presente.py`, il commento che descrive il presidio sul vivo.

**Doc:** `linee-guida-sql.md` §5d (il presidio unico col perimetro in elenco, lo schema del trigger, la trappola
delle fasi tardive); pagine `manual/` di `fn_pubblica_template_documento_versione`, `template_documenti_versioni`,
`trgfn_template_asset_protect_file`, `dbops/fn_storico_arma_scope` (il test del presidio è il 6).

### 15.5 Che cosa è cambiato rispetto al censimento

* **La trappola delle fasi tardive, seconda volta.** I COMMENT di `formato_template`, `page_format` e
  `page_orientation` li scrive anche `80_data/20261004-22`. Su un database costruito da zero un `COMMENT ON` di
  `80_data` gira dopo `00_schema`: la riscrittura nel `-10` avrebbe perso, e il presidio sarebbe stato rosso solo in
  CI. È il caso del `20261114-98` di `catalogo`. Censite tutte le istruzioni `COMMENT ON` di `70_dati_sistema`,
  `80_data`, `85_pgagent`, `90_end` sugli oggetti del giro: l'unico caso. Le tre stanno nel `-16`, e la regola è ora
  in `linee-guida-sql` §5d.
* **Tre pgTAP scadevano il 31-12-2026.** `-generati`, `-generati-file`, `-generati-eventi` pubblicavano la versione
  fino al 2026-12-31: dal giro 4 una stampa nasce solo dalla versione in uso, e dal 1° gennaio i tre file sarebbero
  stati rossi senza che niente fosse cambiato. Ora la versione vale da trenta giorni prima della data operativa, senza
  fine.
* **Il presidio vede i trigger, e i trigger di `dbops` erano otto** (§15.2 F).
* **E le policy (`/verifica-db`, 2026-11-17).** `pg_identify_object` dà `schema` NULL anche a una policy, e il
  presidio, corretto per i trigger, non ne leggeva nessuna. Due policy di `documenti` portavano l'id di un changeSet
  («Slice 20260910-31..34»): `rls_documenti_generati_eventi_ef_whitelist`, `rls_documenti_generati_file_ef_whitelist`.
  Riscritte nel `-10` (nascono in `00_schema`, `20260910-32`; nessuna fase tardiva le riscrive); il presidio prende lo
  schema della policy dalla sua tabella, e l'8 lo tiene fermo. Senza l'estratto il 4 le vede, con l'estratto è verde.
* **I `throws_ok` senza discriminante erano 14** in `documenti`, non nel censimento del 14-11; il guardrail ne conta
  15 calati (93).
* **Due prove che passavano per coincidenza.** Il 14 nuovo di `-generati-file` cambiava l'impronta con il valore che
  la fixture del PDF già scrive (`repeat('f', 64)`), e passava senza che il guard parlasse: ora l'impronta nuova è
  derivata dalla vecchia. Il 7 del presidio, nella prima stesura, confrontava il perimetro con sé stesso: ora chiede
  che i trigger di `dbops` e `documenti` ci siano.
* **Non costruiti, dichiarati in testata:** il passaggio NULL → valore di `sorgente_riga` (parla prima
  `guard_sorgente`, che rifiuta una riga che non è del documento; lo snapshot la confronta con lo stesso
  `IS DISTINCT FROM` di `generato_da_user_id`, provato); il DELETE di una bozza usata da una stampa (dal giro 4 una
  stampa nasce solo dalla versione in uso: il ramo resta per le stampe di prima).
* **Fuori perimetro, segnalato:** `work-done/2026/migliorie-generali-da-test-valutazione.md` (§3 D7, riga 1 del
  suo «Chi riparte») nomina `catalogo/test-comment-al-presente-catalogo-v1` come la regressione che tiene rossa la
  CI dall'11-11, con la causa «non letta». La causa la scrive la testata del `20261114-98` (un COMMENT di `80_data`
  che vinceva da zero), e il file non c'è più: il suo perimetro è nel presidio di `dbops`. Il documento è
  aggiornato il 2026-11-17 (testata, §3 D7, la lista della catena); la riga si chiude alla prima corsa verde della
  CI dopo questo giro.
* **Segnalato da `/verifica-db` (2026-11-17), da decidere (Tid):** il COMMENT e il commento del corpo del `-12`
  elencano i campi liberi della risorsa e tacciono `emittente_fiscale_id` (nessun lock, nessun guard: un `UPDATE` sposta
  la risorsa in un'altra azienda, entro la RLS) e `storicizza`. O l'elenco li nomina, o lo spostamento va chiuso (un lock
  di colonna, lavoro nuovo). Il rollback del `-12` rimette il solo COMMENT, non il commento del corpo (il confronto è
  identico): dichiarato nella testata.
* **La cronaca nei corpi resta** (§4.3): «per futuro Fase B» in `protect_file` del file, le date nei commenti delle
  funzioni della risoluzione. Si toglie quando un giro riapre quei corpi.

### 15.6 Le prove (scratch, owner, estratto in `ROLLBACK`)

* Tutti i 24 pgTAP di `documenti`, `rls/test-rls-documenti-satelliti`, `config/test-grammatica-etichetta-sorgenti-v1`,
  `vendite/test-registri-per-emittente-v1`, `script/test-trgfn-default-emittente-fiscale-v1` e i presidi
  `riferimenti-morti`, `security-definer-search-path`, `catalogo-messaggi-errore-completo`, `codici-errore-identita`,
  `vw-codici-errore-motivo-nominato`, `vw-codici-errore-valore-atteso`, `stati-check-scrittori`,
  `costanti-catalogo-citate-dal-codice`, `builder-pgtap-vincoli-immediate`, `rls-perimetro-scoperto`,
  `rubinetto-primo-motivo`, `registri-append-only-postura`: uguali senza e con l'estratto, tranne quelli che il giro
  corregge. `-template-versioni` 11 → 12 su 12 (il 3), `test-fn-pubblica-…` 22 → 23 su 23 (il 17), il presidio dei
  COMMENT 5 → 8 su 8 (senza: il 2, brief nei trigger di `dbops` e nelle colonne; il 3, le due `validita`; il 4, le due
  policy). Riprovato da `/verifica-db` il 2026-11-17 coi quattordici pgTAP modificati: stessi esiti.
* Rossi uguali nelle due corse, da owner: `-generati-eventi` 1, `-lookup` 1, `-vocabolari-forma-v1` 1,
  `-template-standard-app-v1` 5, `-pubblicazione-e-copia-v1` 8, `registri-append-only-postura` 4 (gli stessi dei
  giri 2-4). Con `script.fn_is_proprietario_tabella` ridefinita sulle tabelle in esame, in una copia del test:
  `-pubblicazione-e-copia-v1` 26 → 27 su 27 (il 19), `-template-standard-app-v1` 8 su 8.
* Dopo l'estratto: nessuna colonna di tabella di `documenti` e nessun trigger scritto a mano senza COMMENT.
  Forward e rollback dei sei changeSet di COMMENT nella stessa transazione: l'impronta di `pg_description` cambia col
  forward e torna quella di partenza col rollback.
* Cancelli statici della CI verdi (anche `guardrail_comment_al_presente` sui sette file); `prossimo_changeset
  --doppi` pulito. Catalogo identico prima e dopo ogni prova.
* ⚠️ La prova non carica i CSV (`loadUpdateData`): note e messaggi nuovi si vedono solo dopo l'apply.

### 15.7 Per l'apply (Tid) — ✅ applicato il 2026-11-17, pgTAP verdi

1. `/verifica-db` in una sessione nuova, sul lavoro non committato.
2. L'apply; poi `ci_apply` come sempre. Nessun trigger nuovo, nessun montaggio cambiato.
3. I pgTAP: i riscritti di §15.4, il presidio `dbops/test-comment-al-presente-v1`, i presidi di §15.6.
   `catalogo/test-comment-al-presente-catalogo-v1` non c'è più: il suo perimetro è nel presidio di `dbops`.
4. La doc auto-generata rigenerata: cambiano le schede delle 15 tabelle, delle quattro viste, delle funzioni
   riscritte e dei trigger di `dbops` (i COMMENT).
5. Il backend **non** si rompe: la pubblicazione che si sovrappone riceve ora `E_DOCUMENTI_VERSIONE_OVERLAP` dal
   DB, lo stesso codice che il servizio dava traducendo il 23P01; nessun codice nuovo né ritirato.

### 15.8 Richieste al team BE (dopo l'apply, nessuna rottura)

| # | File | Che cosa |
| --- | --- | --- |
| BE2 | `backend/apps/core/services/error_policies_generated.py` (rigenerato) | Le note riscritte di otto codici (§15.4): `E_DOCUMENTI_GENERATO_DELETE_BLOCKED`, `_VERSIONE_OVERLAP`, `_VERSIONE_CONTESTO_DIVERSA`, `_VERSIONE_CONTESTO_NON_VERIFICABILE`, `_VALORE_NUMERICO_NON_FINITO`, `_TEMPLATE_STANDARD_SOLA_LETTURA`, `_TEMPLATE_DERIVAZIONE_INVALIDA`, `_PERSONALIZZA_NON_STANDARD` |
| BE18 | `backend/apps/documenti/services/template_versioni_admin_service.py:107-116` (la voce `ex_template_documenti_versioni_no_overlap_pubblicata` di `_UNIQUE_CONSTRAINTS`); `backend/apps/documenti/tests/services/test_template_versioni_admin_service.py:500-516`; `docs/it/backend/documenti/manual/api_documenti_templates.md:548-557`, `:652-660`, `:734` | La traduzione del 23P01 è irraggiungibile: la sovrapposizione arriva dal verbo come `E_DOCUMENTI_VERSIONE_OVERLAP`. La voce esce; il test che simula l'`IntegrityError` si riscrive sul codice che arriva dal DB; la doc dell'API dice che lo solleva la pubblicazione |
| BE19 | `backend/apps/core/services/error_messages_fallback.py:445`, `:450`, `:473`, `:548`, `:549` | Se il fallback ricopia il catalogo: i messaggi riscritti di `E_DOCUMENTI_ASSET_FILE_IMMUTABILE`, `_GENERATO_DELETE_BLOCKED`, `_VERSIONE_DELETE_BLOCKED` (non dice più «contrassegnarla come OBSOLETA») e dei due `E_EVENTO_DOCUMENTO_*_VIETATA` (senza «append-only») |

BE8, rimasta del team BE (§15.2 G), è fatta il 2026-11-17 (§15.10).

### 15.9 Arrivo del giro 5 sul BE (sessione BE, 2026-11-17)

Verificato su dbdev, non sugli YAML (la doc auto-generata del giro 5 non è ancora rigenerata, riga 29):

* **Applicato:** i sette changeSet `20261116-10 … -16` in `databasechangelog` (2026-11-17); il corpo di
  `fn_pubblica_template_documento_versione` riconosce il 23P01 e solleva `E_DOCUMENTI_VERSIONE_OVERLAP`.
* **Nessuna rottura:** il codice esisteva già, con policy `CONFLITTO_STATO` in `error_policies_generated.py` e un
  ripiego uguale al catalogo; nessuna funzione rinominata, nessuna colonna tolta, nessun codice nuovo. Il BE riceve
  dal verbo lo stesso codice e lo stesso stato HTTP che dava traducendo il 23P01.
* **BE19 serve davvero:** i ripieghi dei cinque codici ricopiano ancora i testi vecchi («append-only», «timeline»,
  «stato non BOZZA», «Crea un nuovo asset»). I numeri di riga di §15.8 sono quelli di oggi (scivolati da `36fca6d3a`).
* **BE2:** la policy si rigenera col DB allineato a git (il giro 5 è committato con i CSV).
* **BE18:** oltre alla voce della mappa e al test, la doc dell'API descrive l'overlap in tre punti (`:548-557`,
  `:652-660`, `:734`): tutti e tre dicono che è il vincolo, non il verbo.
* **R2 chiusa** dal giro 5: la causa di `E_DOCUMENTI_TEMPLATE_NON_STAMPABILE` su dbdev dice «una versione attiva in
  vigore oggi: pubblicata, oppure superata ma non ancora scaduta».
* **R1 aperta:** il giro 5 non la tocca, e §13.2 la lascia al residuo del registro (§3.5,
  `registro-residui-aperti.md`). La versione nuova scritta da zero prende ancora il numero da `next_versione_num`
  (`MAX + 1`, 400 `E_DOCUMENTI_VALIDATION` sulla gara) e la copia dal DB (409
  `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE`). Decisione di Tid: un giro DB, o il residuo resta.

### 15.10 Esito BE (sessione BE, 2026-11-17)

* **BE18** — La voce di `ex_template_documenti_versioni_no_overlap_pubblicata` esce da `_UNIQUE_CONSTRAINTS`, con
  la costante `E_VERSIONE_OVERLAP` che la usava sola; i commenti del servizio dicono che la sovrapposizione la
  rende il verbo. Il test che simulava l'`IntegrityError` è ritirato: al suo posto
  `documenti/tests/db/test_versione_contesto_db` 4, sul DB vero, pubblica due versioni dallo stesso giorno e vuole
  409 `E_DOCUMENTI_VERSIONE_OVERLAP` con la frase del catalogo, la seconda in BOZZA e la prima PUBBLICATA. Se il
  verbo smettesse di riconoscere il vincolo, arriverebbe il ripiego `E_DOCUMENTI_VALIDATION` e il test lo vede. La
  doc dell'API (`api_documenti_templates.md`, i tre punti) dice che il codice lo solleva il verbo.
* **BE19** — I ripieghi dei cinque codici sono i messaggi del catalogo letti su dbdev (nessuno ha `%s`).
* **BE2** — Policy rigenerate col catalogo uguale a git: cambiano i soli commenti degli otto codici di §15.8,
  nessuna classe.
* **Prove** — `apps.documenti` e `apps.core` con `ZEROERP_TEST_DB_E2E=1`: 2436 test verdi.
* **Rilettura (`/verifica`, 2026-11-17)** — `delete_versione` rifiutava una versione fuori bozza con una frase sua
  («Solo versioni in stato BOZZA possono essere eliminate.»), che vinceva sul catalogo e rendeva vano BE19 su quel
  ramo: ora solleva `E_DOCUMENTI_VERSIONE_DELETE_BLOCKED` con la frase del catalogo
  (`ErrorPolicyRegistry.resolve(…).user_message`), e il test 7 del servizio la vuole (rosso con la frase di prima).
  Con `ZEROERP_TEST_DB_E2E=1`, `apps.documenti` e `apps.core`: 2436 test, due rossi non di questo brief — dbdev ha
  il codice `E_CAMBIO_NATURA_INDIRIZZI_RUOLO_NON_AMMESSI` (brief-db-fornitore-privato-indirizzi) che il CSV in git
  non ha ancora: policy e guardrail si allineano quando quel giro è committato, non si rigenera col DB avanti.
  Il commento di `error_ui_overrides.py:285` parla ancora di «guard append-only»: vero, lasciato.
* **BE8** (2026-11-17) — Lo specchio serve: senza, un filtro `stato` ignoto finirebbe nel `WHERE` e la lista delle
  versioni risponderebbe `200 []`. Lo `stato` è un CHECK (`chk_template_documenti_versioni_stato`), non una tabella,
  quindi resta lo specchio, come vuole il catalogo BB: `STATI_VERSIONE` in `template_service.py`, controllo dal BB
  `validate_enum_param` (parametro nel `context`, mai `field`) al posto del controllo scritto a mano, e iscrizione
  nel registro `core/tests/db/test_specchi_dei_check_db.py`, che lo confronta col CHECK sul DB. La view legge il
  filtro con `qp_str_upper` (prima uno `stato` di soli spazi diventava `""` e un 400); lo schema OpenAPI dichiara
  l'`enum`. Test: specchio sul DB, `test_template_service` 6, `test_documenti_api` 5-ter; tutti e tre rossi col
  codice di prima. Se un giro DB facesse dello stato un vocabolario a tabella, lo specchio esce e il filtro passa a
  `richiedi_codice_a_vocabolario`.

## 16. Giro 6 — il numero della versione e l'azienda della risorsa (scritto e applicato il 2026-11-17)

Via di Tid il 2026-11-17 («procedi»), dopo le decisioni della stessa giornata: R1 (§14.8, §15.9) nel DB,
`emittente_fiscale_id` della risorsa fermo (§15.5). Scelta di Tid nel giro: il codice della gara sul numero
**si ritira** (le nascite si mettono in fila, la gara non c'è più).

### 16.1 Che cosa è scritto

| ChangeSet / file | Che cosa |
| --- | --- |
| `-23` (`20_code/documenti`) | `documenti.trgfn_template_documenti_versioni_assegna_numero`, nuova, montata `BEFORE INSERT` in fase `a04` (`trg_template_documenti_versioni_a04_assegna_numero_ins`): il numero di una versione nuova è il successivo all'ultimo del modello, sotto `pg_advisory_xact_lock` per modello (linee-guida-sql §5b) preso prima di leggere il massimo. Un numero passato da chi non è il proprietario si sostituisce (come la natura di vendita di una riga); il proprietario (seed degli standard) tiene il suo. COMMENT di funzione, trigger, colonna `versione` e vincolo `uq_template_documenti_versioni_template_versione` |
| `-24` (`20_code/documenti`) | `fn_crea_bozza_da_versione`: l'INSERT non nomina il numero; escono il `MAX + 1` e il blocco che traduceva il 23505 in `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE`. Corpo dal `20261116-04`, verificato uguale al vivo; il rollback rimette quel corpo |
| `-25` (`20_code/documenti`) | `trgfn_template_asset_protect_file`: commento del corpo e COMMENT nominano l'azienda fra i campi fermi (lucchetto) e `storicizza` fra i liberi; COMMENT di `template_asset` e di `emittente_fiscale_id` |
| `dbops/automation_lock_columns.csv` | Due righe: `template_documenti_versioni.versione` (`E_CODICE_NON_MODIFICABILE`), `template_asset.emittente_fiscale_id` (`E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE`). I lucchetti li genera `ci_apply` |
| `config/codici_errore.csv`, `messaggi_errore.csv` | `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` ritirato (`obsoleto_dal` 2026-11-17, il messaggio resta per `error_log`); nuovo `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` (`CONFLITTO_STATO`, messaggio 1510): un codice suo, come vuole linee-guida-trigger per una colonna d'appartenenza, perché la frase di `E_EMITTENTE_NON_MODIFICABILE` parla degli operatori |
| pgTAP | Nuovo `documenti/test-documenti-numero-versione-v1` (13). Riscritti: `-pubblicazione-e-copia-v1` (il 27: la copia non numera da sé), `-template-asset` (18: l'azienda ferma, 19: `storicizza` libero) |
| Doc | `manual/` nuova `trgfn_template_documenti_versioni_assegna_numero`; riscritte `fn_crea_bozza_da_versione`, `template_documenti_versioni`, `template_asset`, `trgfn_template_asset_protect_file`; guida `documenti-e-stampe` |

### 16.2 Le scelte del giro

* **Un trigger, non un verbo di nascita.** La regola vale per ogni strada che scrive la tabella; un verbo
  lascerebbe l'`INSERT` diretto con un numero suo. È la forma «colonna derivata» delle linee guida dei trigger:
  la derivazione alla nascita e il lucchetto di colonna per l'`UPDATE`.
* **Il numero dell'applicazione si sostituisce, non si rifiuta.** Precedente: `script.trgfn_righe_natura_vendita`.
  Così nessuna rottura per il backend che oggi lo manda.
* **Fase `a04`.** I rifiuti `a05` (guard dello stato, sola lettura dello standard) citano il numero nella frase:
  chi legge gira dopo chi risolve. `a04` è un numero libero nella zona `a`, non una fase nuova.
* **Il lock al posto della traduzione.** In `READ COMMITTED` la seconda nascita aspetta e legge il massimo
  dopo il commit della prima: nessuna gara, nessun «riprova». Il vincolo resta difesa a valle (in
  `REPEATABLE READ` rifiuta).

### 16.3 Fatti datati (2026-11-17)

* Censiti gli scrittori: la copia (e per lei `fn_personalizza_template_standard`), i seed degli standard in
  `80_data` (da proprietario, numeri espliciti che restano), il backend (`create_versione`), le fixture pgTAP
  (numeri da 1 in ordine: ricevono gli stessi numeri). Nessuno scrive `versione` in `UPDATE`
  (`VERSIONE_UPDATE_COLUMNS` non la contiene) né `template_asset.emittente_fiscale_id` dopo la nascita
  (`ASSET_UPDATE_COLUMNS` non la contiene).
* Nessun COMMENT di una fase tardiva riscrive gli oggetti del giro (§5d).

### 16.4 Le prove (scratch, owner, estratto in `ROLLBACK`)

* Estratto `-23 … -25` più un changeSet di sola prova (scratchpad) con le righe nuove dei registri e
  `dbops.fn_run_automations_lock_columns`, che all'apply gira in `ci_apply`.
* ⚠️ Sullo scratch la prova gira da proprietario, che il trigger esenta: nelle copie di `-numero-versione-v1`
  e `-pubblicazione-e-copia-v1` `script.fn_is_proprietario_tabella` è ridefinita per rispondere false sulle
  versioni (come al giro 3). L'esito come applicazione arriva dopo l'apply.
* `-numero-versione-v1`: senza l'estratto si ferma al 4 (il numero assente viola il NOT NULL); con, 13 su 13.
  Mutazione senza i registri: rossi l'11 (il lucchetto) e il 12 (il ritiro). `-pubblicazione-e-copia-v1`
  26 → 27 su 27 (il 27). `-template-asset` 18 → 19 su 19 (il 18).
* Tutti i 25 pgTAP di `documenti` e i presidi `riferimenti-morti`, `security-definer-search-path`,
  `catalogo-messaggi-errore-completo`, `codici-errore-identita`, `vw-codici-errore-motivo-nominato`,
  `vw-codici-errore-valore-atteso`, `stati-check-scrittori`, `costanti-catalogo-citate-dal-codice`,
  `builder-pgtap-vincoli-immediate`, `rls-perimetro-scoperto`, `rubinetto-primo-motivo`,
  `registri-append-only-postura`, `comment-al-presente`, `rls-documenti-satelliti`,
  `trgfn-default-emittente-fiscale`, `lock-columns-convergenza`, `non-editable-fields-dal-lock-vivo`,
  `fn-non-editable-fields-conditional`: uguali senza e con, tranne i tre corretti. Rossi uguali nelle due
  corse, da owner: gli stessi dei giri 2-5 (`-generati-eventi` 1, `-lookup` 1, `-vocabolari-forma-v1` 1,
  `-template-standard-app-v1` 5, `registri-append-only-postura` 4).
* Cancelli statici verdi (`guardrail_comment_al_presente`, `_forme_changeset`, `_sql_letterali`,
  `_run_on_change`, `_ddl_su_trigger_automazione`, `_pgtap_preambolo`); `prossimo_changeset --doppi`
  pulito; catalogo identico prima e dopo ogni prova.

### 16.5 Per l'apply (Tid) — ✅ applicato il 2026-11-17, pgTAP verdi

✅ **Fatto da Tid il 2026-11-17**: apply, `ci_apply` e pgTAP verdi. Verificato su dbdev dalla sessione DB: il
trigger `trg_template_documenti_versioni_a04_assegna_numero_ins` montato; i lucchetti generati,
`trg_template_documenti_versioni_a10_lock_columns_upd` su `versione` e
`trg_template_asset_a10_lock_columns_upd` su `codice_interno, emittente_fiscale_id`;
`E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` con `obsoleto_dal` 2026-11-17, `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE`
a catalogo. Restano la doc auto-generata (il punto 4) e il commit.


1. `/verifica-db` in una sessione nuova, sul lavoro non committato.
2. L'apply, poi `ci_apply`: genera i due lucchetti dalle righe nuove di `automation_lock_columns`.
3. I pgTAP: `-numero-versione-v1`, `-pubblicazione-e-copia-v1`, `-template-asset`, e lo schema `documenti`.
4. La doc auto-generata: schede di `template_documenti_versioni`, `template_asset`, delle due funzioni
   riscritte e della nuova (che entra nell'indice), dei trigger.
5. Il backend **non** si rompe: il numero che `create_versione` manda si sostituisce con lo stesso valore
   (MAX + 1), e nessuno scrive le due colonne bloccate.

### 16.6 Richieste al team BE (sbloccate dal 2026-11-17, nessuna rottura)

| # | File | Che cosa |
| --- | --- | --- |
| BE20 | `backend/apps/documenti/services/template_versioni_admin_service.py` (`create_versione` :198-230, `_UNIQUE_CONSTRAINTS` :102-106, il commento :350); `backend/apps/documenti/db/documenti_repository.py` (`next_versione_num` :856-868); i test `test_template_versioni_admin_service.py` (1, e l'`assert_not_called` :410) e `test_documenti_repository.py` (13) | Il numero lo assegna il DB: `create_versione` non lo calcola e non lo manda (l'INSERT senza `versione`, il numero si rilegge dalla riga creata); `next_versione_num` si ritira, con la voce di `uq_template_documenti_versioni_template_versione` in `_UNIQUE_CONSTRAINTS` (la gara non c'è più). I test sul calcolo si riscrivono sul numero che arriva dal DB |
| BE21 | `backend/apps/core/services/error_policies_generated.py` (rigenerato), `error_messages_fallback.py` :481 | `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` ritirato: esce dal fallback (e dalla policy, se il generatore salta i ritirati). Nuovo `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` (`CONFLITTO_STATO`): policy rigenerata e ripiego col messaggio del catalogo |
| BE22 | `docs/it/backend/documenti/manual/api_documenti_templates.md` :507, :740 | Il 409 della gara sul clone non esiste più; il numero di una versione nuova (creazione e clone) lo assegna il database |
| BE23 | `backend/apps/documenti/tests/db/test_scritture_dinamiche_db.py`, `test_ricerca_liste_db.py` | Da verificare: le fixture che inseriscono versioni con un numero esplicito ricevono il successivo del modello, non il numero scritto. Se un test conta su un numero fuori sequenza, va riscritto |

Il form: `versione` e `template_asset.emittente_fiscale_id` risultano non modificabili da
`dbops.vw_non_editable_fields` dopo `ci_apply`; nessuno dei due è oggi un campo del form.

### 16.7 Esito BE (sessione BE, 2026-11-17)

| # | Fatto | Dove |
| --- | --- | --- |
| BE20 | `create_versione` non calcola e non manda il numero: lo assegna il trigger, e arriva rileggendo la riga creata. `next_versione_num` ritirato; `versione` esce da `VERSIONE_CREATE_COLUMNS` (chi la passa ha un `RuntimeError`, nessuna SQL parte). Escono anche le voci `uq_template_documenti_versioni_template_versione` (la gara) e `chk_template_documenti_versioni_versione_pos` (l'applicazione non scrive più il numero, quindi non raggiunge il CHECK: è la regola del file, come `valido_dal_fuori_bozza`); un commento dice perché. Test riscritti: service 1 (`create_happy_path_numero_dal_db`: nessun numero nel dict, numero dalla rilettura), repository 13 (`create_versione_numero_fuori_whitelist`) e 14 (8 parametri), l'`assert_not_called` del clone tolto | `template_versioni_admin_service.py`, `documenti_repository.py`, i due test |
| BE21 | Policy rigenerate con `genera_error_policies` (`--check` pulito, nessuna classe cambiata): `E_DOCUMENTI_ASSET_EMITTENTE_IMMUTABILE` entra (`CONFLITTO_STATO`), `E_DOCUMENTI_VERSIONE_NUMERO_CONCORRENTE` resta e risolve, marcato ritirato. Ripiego: il ritirato esce, il nuovo entra con la frase del catalogo (che non ha `%s`) | `error_policies_generated.py`, `error_messages_fallback.py` |
| BE22 | Tolto il 409 della gara (clone e tabella dei codici); creazione, clone e il paragrafo «Numero versione» dicono che il numero lo assegna il database, in fila per template, e che dopo la nascita è fermo | `api_documenti_templates.md` |
| BE23 | Le due fixture di `test_scritture_dinamiche_db` passavano `"versione": 1` al repository, che ora lo rifiuta: tolto. L'`INSERT` diretto di `test_ricerca_liste_db` non scrive più il numero. Nessun test contava su un numero fuori sequenza: il clone si aspetta ancora 2 dopo l'1 | i due test DB |
| — | Allineati anche la voce `TemplateVersioniAdminService` del catalogo BB backend (via la riga di `next_versione_num`, il mapping descritto com'è oggi; indice rigenerato) e il commento di `createTemplateVersione` nel frontend | catalogo e indice BB, `templateDocumenti.js` |

**Test:** `apps.documenti` e i presidi degli errori, 366 verdi (13 saltati senza DB); con `ZEROERP_TEST_DB_E2E=1`
i 53 test DB di `documenti` e dei presidi, verdi su dbdev, più i 17 del ripiego. `ruff` non è nella venv locale:
lo passa il pre-commit.
