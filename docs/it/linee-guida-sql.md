**Best Practice e Convenzioni**

> **Ultimo aggiornamento**: 2 gennaio 2027
>
> 👀 **Vedi anche:**   
> Per come applicare queste best practice nelle migrazioni, consulta il documento  
> 
> * [Liquibase Setup & Workflow](liquibase-setup-workflow.md)   
> * [Linee guida Trigger](linee-guida-trigger.md) — trigger e funzioni trigger: nomi, ordine, eventi
> * [Un database che resta veloce](/guide/database-che-resta-veloce) — il racconto e il metodo delle prestazioni; le regole sono al §13
> * [Storicizzazione Tabelle](/guide/storicizzazione-tabelle)   
> * [Transaction ID](/guide/tx_id_implementation_guide) 
> * [Configurazione e Gestione Parametri](/guide/configurazione-e-gestione-parametri)   
> * [Messaggi di errore e Gestione Log](/guide/Messaggi-di-Errore-e-Generazione-Log) 
>
> Approfondimento estensioni:   
>
> * [pgAgent](/postgresql/pgAgent)
> * [dblink](/postgresql/dblink)
> * [pgcrypto](/postgresql/pgcrypto)
---

## Come si legge questo documento

Il documento non si legge intero a ogni lavoro: si legge l'**elenco dei titoli**,
poi le sezioni che il lavoro tocca.

```bash
grep -n '^## \|^### ' docs/it/linee-guida-sql.md      # titoli col numero di riga
sed -n '<da>,<a>p' docs/it/linee-guida-sql.md          # la sezione che serve
```

L'elenco dei titoli si legge **sempre e per intero**: un titolo che somiglia a
ciò che si sta per scrivere si apre, anche se la tabella qui sotto non lo nomina.
La tabella dà il minimo per tipo di lavoro, non il massimo.

| Si sta per scrivere | Sezioni da aprire |
| --- | --- |
| Un changeSet qualunque | §11.1, §11.3, §11.13, §11.14 e i titoli di §11: ogni divieto che il lavoro sfiora si apre |
| Una tabella o una colonna | §2, §3, §7, §7d, §7e, §7f, §8.7, §11.10, §11.14; §10 se la tabella ha un perimetro |
| Una funzione | §5, §5b, §5c, §5d, §5e, §5g, §13; §5f se ne cambia la firma |
| Un trigger o una funzione trigger | §5, §9 e [linee-guida-trigger.md](linee-guida-trigger.md) per intero |
| Una vista | §6, §6b, §6c, §6d, §13 |
| Un riferimento a un catalogo, `codice` o `codice_interno` | §6b, §6c, §6d |
| La provenienza di un documento o di una riga | §6e |
| Una validità temporale o un ciclo di stato | §7b, §7c |
| Un indice | §8 (per una ricerca testuale §8.3; sotto policy §8.5-bis) |
| Una policy, una funzione di scope, un privilegio | §10, §8.5-bis, §11.6, §11.8, §11.9, §13.1, §13.3 |
| Un seed o un CSV | §11.2, §11.4, §11.7 |
| Una capability, un'azione di riga, un picker, un flag col suo motivo | §12 |
| Un lavoro sulle prestazioni | §13 e [Un database che resta veloce](/guide/database-che-resta-veloce) |

Chi aggiunge una sezione aggiorna la riga della tabella che la riguarda.

---

## 1. Schemi Principali

{% include-markdown "it/schemidb.md" %}

---

## 2. Convenzioni di Naming

Uniformità e chiarezza nel codice DDL:

| Oggetto           | Convenzione                        | Esempio                               |
| ----------------- | ---------------------------------- | ------------------------------------- |
| **Schema**        | minuscolo, plurale                 | `anagrafiche`, `config`, `dbops`      |
| **Tabella**       | nome plurale, snake_case           | `soggetti`, `soggetti_ruoli_conti_bancari` |
| **Colonna PK**    | `id`                               | `id UUID`, `id SERIAL`                |
| **Colonna FK**    | `<cosa>_id` se porta un id (§2)    | `articolo_id`, `magazzino_da_id`      |
| **Sequenza**      | `<table>_id_seq`                   | `storico.comuni_id_seq`               |
| **Indice**        | `ix_<table>_<column>`              | `ix_contatti_soggetto`                |
| **Vista**         | prefisso `vw_`                     | `vw_clienti_attivi`                   |
| **Funzione**      | prefisso `fn_`                     | `fn_calcolo_fattura()`                |
| **Trigger Func.** | prefisso `trgfn_`                  | `trgfn_contatti_set_default()`        |
| **Trigger**       | prefisso `trg_`, `<table>_<event>` | `trg_contatti_insert_update`          |
| **Constraint PK** | `pk_<table>`                       | `pk_soggetti_ruoli`                   |
| **Constraint FK** | `fk_<base_table>_<ref_table>`      | `fk_contatti_soggetti`                |
| **Constraint UQ** | `uq_<table>_<columns>`             | `uq_contatti_default`                 |

💡 **Nota**  
Quando una colonna ha un significato comune e ricorrente (ad esempio `descrizione`, `nome`, `codice`), **non deve essere nominata con il suffisso del nome tabella** (`descrizione_cliente`, `nome_articolo`, ecc.), ma mantenere solo il nome semplice.  

👉 Questo garantisce coerenza nello schema e semplifica query, join e documentazione.  

Esempi:

- ✅ `descrizione`  
- ❌ `descrizione_iva`, `descrizione_cliente`

In caso di più varianti sullo stesso concetto, usare un suffisso chiaro e funzionale:

- `descrizione` / `descrizione_breve`  
- `nome` / `nome_esteso`

> ℹ️ Le convenzioni sono tratte dalla struttura condivisa in Zero ERP

**Rinominare una tabella non rinomina i suoi oggetti.** Restano col nome vecchio la chiave
primaria, la sequenza dell'identity, i vincoli `NOT NULL` e i trigger scritti a mano: il changeSet
della rinomina li rinomina tutti (`RENAME CONSTRAINT`, `ALTER SEQUENCE … RENAME`,
`ALTER TRIGGER … RENAME`), con i limiti di §11.5 per quelli generati. Per gli indici delle FK vale
§8.7 («Mai a mano»).

**Un `DROP COLUMN` è trattenuto dai trigger che nominano la colonna in `UPDATE OF`, non dai corpi
`plpgsql`.** Il trigger si ricrea senza la colonna in un changeSet con numero inferiore a quello
del `DROP`, e i corpi che la nominano si riscrivono prima: un riferimento morto in un corpo non
ferma il `DROP`, e fallisce alla prima chiamata.

### ⛔ La colonna FK dice che cosa porta: `_id` se e solo se porta un id

**Regola (decisione di Tid del 2026-11-21): il nome di una colonna FK finisce in `_id` se e solo se
la colonna del padre a cui punta porta un id** (`id`, o una colonna che a sua volta finisce in
`_id`). Vale nei due versi:

* una FK verso un id si chiama `<cosa>_id`, col suffisso **in fondo**. Il nome dice che cosa è il padre,
  al singolare o col suo ruolo: `articolo_id`, `magazzino_da_id`, `emittente_soggetto_ruolo_id`.
  ❌ `id_lingua`, `magazzino_id_from`, `categoria_cliente_id_snapshot`: il suffisso va in fondo, e la
  variante sta prima (`categoria_cliente_snapshot_id`);
* una FK verso un codice (`codice_interno`, `codice`, una chiave naturale) **non** finisce in `_id`:
  si chiama come la cosa che porta (`esito`, `causale_magazzino`, `regime_fiscale_rf`). ❌ `lingua_id`
  verso `config.lingue.codice_iso`: il suffisso direbbe un id, e la colonna porta un codice.

Il criterio è la colonna **referenziata**, non la PK del padre: `emittente_soggetto_ruolo_id` punta
alla UNIQUE `anagrafiche.emittenti_fiscali.soggetto_ruolo_id`, che non è la PK ma porta un id, e il
nome dice il vero.

Il motivo sta nel modello: il nome di una colonna è il suo contratto per chi legge. Un `_id` che porta un
codice, o un id nascosto in mezzo al nome, fa sbagliare il join e il tipo a chi legge, e fa sbagliare gli
strumenti che leggono i nomi.

**I nomi storici restano** (decisione di Tid del 2026-11-21): la regola vale per le FK nuove, e le FK di
oggi fuori regola non si rinominano, perché il rinomino costa al backend e al frontend. Le FK storiche
stanno in un elenco congelato, ciascuna col suo motivo; una FK nuova fuori regola non ci entra.
Il presidio è `db/pgtap/dbops/test-fk-nome-dice-cosa-porta-v1.sql`: confronta ogni FK a una colonna
con l'elenco congelato, nei due versi, e chiede che ogni voce dell'elenco esista e sia ancora fuori
regola. Una FK nuova fuori regola lo fa diventare rosso; una FK storica rinominata esce dall'elenco
nello stesso giro. Guarda le FK proprie: una FK che una partizione eredita dalla radice ha il nome
della radice.

### L'emittente si nomina col suo ruolo: `emittente_soggetto_ruolo_id`

L'azienda che emette un documento oggi ha **due** nomi nel modello:
`emittente_fiscale_id` (FK a `anagrafiche.emittenti_fiscali`) su preventivi,
ordini, DDT, resi, contratti, offerte e altre tabelle, ed
`emittente_soggetto_ruolo_id` (FK a `anagrafiche.soggetti_ruoli`) su fatture,
registri, lotti, commesse, listini e pagamenti. Le due chiavi sono 1:1, quindi
nessuna delle due è sbagliata, ma ogni passaggio da un documento all'altro
traduce, e la coerenza registro ↔ emittente sta in trigger invece che in una
FK.

**Regola (decisione di Tid del 2026-10-04): una tabella nuova che nomina
l'emittente usa `emittente_soggetto_ruolo_id`.** Il motivo sta nel modello:

* nel party model l'emittente è un **ruolo** del soggetto, come il cliente e il
  fornitore, che il modello ancora già al ruolo. `emittenti_fiscali` è il
  satellite 1:1 dei dati fiscali di quel ruolo, non la sua identità;
* il cuore fiscale (fatture, registri di numerazione) è già sul ruolo: un
  documento nuovo che ci arriva non deve tradurre.

Le policy leggono tutte e due le forme con lo stesso confronto,
`fn_scope_ef_perimetro`: col perimetro `fn_get_emittenti_scope_pk_ids` e
l'azienda in colonna, o trovata dal risolutore `fn_resolve_emittente_fiscale_id`
quando la colonna è il ruolo; oppure, nella famiglia del billing account, col
perimetro in ruoli `fn_get_emittenti_scope_sr_ids` (§10.3). Le tabelle che portano `emittente_fiscale_id` convergono quando un
cantiere ne tocca il modello. `acquisti`, che l'emittente ancora non ce l'ha,
lo riceverà in questa forma (D8 del documento di valutazione).

---

## 3. Gestione delle Chiavi Primarie

1. **UUID** per entità master (anagrafiche.soggetti):

   ```sql
   id UUID PRIMARY KEY
     DEFAULT uuidv7()
   ```
2. **Serial/Identity** per tabelle tecniche e di relazione:

   ```sql
   id SERIAL PRIMARY KEY
   -- o
   id INTEGER GENERATED BY DEFAULT AS IDENTITY
   ```
3. **Sequenze** esplicite quando serve:

   * Creazione: `CREATE SEQUENCE schema.table_id_seq START 1;`
   * Colonna: `defaultValueComputed: "nextval('schema.table_id_seq'::regclass)"`
   * Oppure `autoIncrement: true` per delegare a Liquibase/DB

---

## 4. Eccezioni e Alternative

* **UUID vs SERIAL**: usare UUID quando serve unicità globale o sharding; SERIAL su tabelle di log e storicizzazione.
* **Foreign Key con composti**: preferire surrogate key (`id`) a chiavi composte. Il nome della colonna FK non è
  una preferenza: è la regola di §2, «La colonna FK dice che cosa porta».
* **Campi tecnici**: evitare prefissi in `dbops`; usare solo `vw_...` e `fn_...` per uniformità

---

## 5. Trigger e Funzioni

**Trigger e funzioni trigger** — nomi, fasi e ordine di esecuzione, `UPDATE OF` contro `WHEN`, che
cosa vede un `BEFORE ROW`, trigger differiti, rapporto coi trigger generati — hanno una sede sola:
[Linee guida Trigger](linee-guida-trigger.md). Qui restano le regole che valgono per **tutte** le
funzioni, trigger compresi.

**Utilizzo di check o guard**

* A. Usa check per funzioni “pure” che verificano

  Funzioni che:
  prendono input restituiscono boolean (o un codice)
  non fanno RAISE EXCEPTION da sole

  Esempi:
  fn_check_codice_fiscale(formato text) RETURNS boolean
  fn_check_piva(formato text, stato text) RETURNS boolean

  Queste le usi dentro altre funzioni/trigger per decidere cosa fare.

* B. Usa guard per funzioni che bloccano (fail-fast)

Funzioni che:
  chiamano eventualmente fn_log_and_raise_error(...)
  fanno da “sentinella”: se la condizione non è rispettata → alzano errore
  normalmente restituiscono void o al massimo un boolean che quasi non guardi mai

  Esempi:

  fn_guard_codice_fiscale(formato text)
  fn_guard_piva(formato text, stato text)

**Cosa non fare:**

Mescolare i nomi a caso:

  una volta fn_check_* che fa RAISE
  una volta fn_guard_* che torna boolean

  Diventa impossibile capire dal nome se la funzione lancia o verifica soltanto.

**Parametri ID numerici:** guard di validazione esplicita, errore se `NULL` o
`<= 0`. Non si normalizza in silenzio (un `COALESCE` o un `GREATEST` che
trasforma un id rotto in un valore plausibile nasconde il chiamante sbagliato).

**Logica estratta da una funzione che non solleva.** Quando si estrae logica da una funzione che
per contratto **non solleva** (la chiama un gestore d'eccezione), le due funzioni hanno contratti
opposti. L'estratta resta fail-loud sui parametri: la chiama anche il backend, e una risposta vuota
sarebbe indistinguibile da «nessun risultato». La madre tiene il **proprio** guard prima della
chiamata, così non arriva mai a farla sollevare. Il pgTAP asserisce i due versi.

**Un guard sui parametri protegge anche ciò che viene dopo.** Non difende solo la scrittura: difende
ogni espressione che usa quei valori (`daterange`, divisioni, cast, `generate_series`). Prima di
ritirarlo come copia di un guard di tabella si cerca ogni uso dei parametri fra il controllo e la
scrittura; l'espressione che può sollevare si riscrive in modo che non dipenda dal valore invalido,
e la controprova è un pgTAP che, tolto il ramo, non esce con la frase tecnica.

**Il `CHECK` di tabella e l'elenco dentro la funzione che ci scrive sono due sedi.** Allargare il
vincolo passa pulito, e fallisce la prima scrittura che attraversa la funzione. Chi cambia un
`CHECK` su una colonna scritta da una funzione ne cerca il guard nel corpo vivo; la funzione tiene
l'elenco in una costante sola, letta dal guard e dal messaggio; il presidio è un pgTAP che rilegge
`pg_get_constraintdef` e lo confronta con l'elenco.

**Il significato di una colonna si legge da chi la scrive.** Prima di aggiungere un `CHECK` o un
guard di dominio su una colonna esistente si cerca chi la scrive, anche in `frontend/src` e
`backend/apps` (in sola lettura): `COMMENT`, fixture e dati di sviluppo possono discendere dallo
stesso equivoco e non sono conferme indipendenti. Se commento e scrittore dissentono, la domanda
riguarda il significato della colonna, non la forma del valore.

**Il `search_path` di una `SECURITY DEFINER` vale anche per le funzioni che chiama.** Una funzione
senza un `search_path` proprio eredita quello, stretto, della DEFINER che la chiama, e non trova
più ciò che sta fuori. Una funzione che usa un'estensione (`unaccent`, `dblink`, `plpgsql_check`, i
tipi PostGIS) e può essere chiamata da una DEFINER dichiara quindi il proprio `SET search_path`
nella definizione, con dentro lo schema delle estensioni (`public`). Non si allarga il path della
DEFINER, e non si usa `ALTER FUNCTION … SET`: il `CREATE OR REPLACE` successivo lo perde (§13.7).

**Una GUC di manutenzione alzata si riabbassa prima di uscire.** Una funzione che alza un flag per
attraversare un guard (`set_config('zeroerp.maintenance_…', 'on', true)`) lo riporta giù prima del
ritorno, con un blocco `EXCEPTION` perché torni giù anche in errore. Il terzo argomento `true` lega
il valore alla **transazione**, non alla chiamata: chi chiama dentro una transazione più lunga
resterebbe col guard spento.

**Un controllo «la colonna esiste?» che decide un `DROP` legge `pg_attribute`.**
`information_schema.columns` e `dbops.fn_col_exists` mostrano solo ciò su cui il ruolo ha
privilegi: per un ruolo ristretto una colonna viva risulta assente, e il `DROP` che ne dipende
parte a torto. Si legge `pg_catalog.pg_attribute` per nome (`attnum > 0 AND NOT attisdropped`).

**Che cosa passare a `fn_log_and_raise_error`** — tre canali, tre destinatari
diversi, e confonderli è il difetto più facile da non vedere:

| Cosa | A chi parla | Regola |
| --- | --- | --- |
| `p_error_code` | il **backend** (status HTTP, `ui_action`) | registrato a catalogo, con la sua classe |
| `p_context ->> 'campo'` | il **frontend** (quale campo accendere) | il nome della colonna, mai il valore |
| `p_context -> 'bersaglio'` | il **frontend** (dove portare l'operatore) | ⭐ **dal 2026-08-23** — array di `{tipo, id}`, **sempre**, anche con un elemento solo |
| `VARIADIC p_valori` | **l'operatore** (la frase che legge) | ⛔ mai un nome di parametro o di colonna: la cosa che una persona riconosce |
| `p_tx_id` | **chi indaga** (il filo verso il giornale della stessa transazione) | ⛔ **`NULL::uuid`**, e il log prende la transazione in corso. Mai `NEW.tx_id`, `OLD.tx_id` o il `tx_id` letto da una riga: è la scrittura **precedente** di quella riga, perché un guard che scatta prima del trigger del `tx_id` vede ancora il valore vecchio. Un involucro (una funzione che riceve `p_tx_id` e lo passa al log) inoltra il suo `p_tx_id`, e chi lo chiama gli passa `NULL::uuid`, come al log |

⛔ **Il `tx_id` di un errore è la transazione in cui l'errore succede** (Tid, 2026-11-29). Vale anche per
`fn_log_error_only` e `fn_raise_primo_motivo_se_presente`, tutte e due col `tx_id` al quinto
argomento. Presidio: `scripts/guardrail_forme_changeset.py`, regole `log-tx-id-della-riga` (sui changeSet
dal `20261128-34`) e `involucro-tx-id-della-riga` (dal `20261204-12`). Dal 2026-12-04 nessuna funzione viva
passa più un `tx_id` di riga, né al log né a un involucro: la forma sbagliata può tornare solo con un
changeSet nuovo, e il cancello la ferma.

`fn_log_and_raise_error` registra **e solleva**: dopo il `PERFORM` non segue nessun `RAISE`, che
sarebbe codice irraggiungibile e una seconda frase per lo stesso errore.


### ⭐ Due funzioni per sollevare, e a scegliere non sei tu

Dal 2026-09-08 i punti che sollevano il **codice del primo motivo** di una
`script.fn_check_*` non compongono piu' la coda a mano: chiamano
`script.fn_raise_primo_motivo_se_presente`. La domanda che decide e' **una**, e
si vede nella riga che stai scrivendo:

> **Il codice che sollevo lo sto LEGGENDO da un array di motivi, o lo sto
> SCRIVENDO come letterale?**

| Quello che scrivi | Cosa chiami |
| --- | --- |
| `'E_QUALCOSA'` — un letterale | `script.fn_log_and_raise_error` |
| `v_motivi -> 0 ->> 'codice'` | `script.fn_raise_primo_motivo_se_presente` |

⭐ **Sbagliare funzione non compila**: i tipi non legano (`42883` in un verso,
`22P02` nell'altro). L'unico modo di sbagliare e' **non usarla** — ricopiare la
coda — e quello e' silenzioso: lo presidia `db/pgtap/script/test-rubinetto-primo-motivo-v1.sql`.

⛔ **L'array non lo costruisci tu.** Se stai scrivendo
`jsonb_build_array(jsonb_build_object('codice', 'E_X', ...))` per poter usare
l'helper, stai usando l'attrezzo sbagliato: quel motivo lo conosci gia', e il
`-> 0` non sceglie niente.

⚠️ **L'helper presuppone che la `fn_check_*` emetta i `valori`**: la frase la
compone da lì, e senza uscirebbero i `%s` grezzi a video. Ogni check letta da un
punto che solleva li emette, e il presidio (`test-rubinetto-primo-motivo-v1.sql`,
test 4) vuole **zero** punti che sollevano il primo motivo a mano, dentro e fuori
perimetro. Se la check che stai chiamando non emette `valori`, non si ricompone la
frase nel chiamante: si insegnano i `valori` alla check.
I siti che la componevano a mano erano tredici fino al 2026-09-09 e sei fino al
2026-12-22, quando le ultime check hanno imparato a emettere `valori`.

⭐ **La domanda che viene PRIMA**, quando scrivi un guard nuovo, non e' quale
funzione chiamare: e' **«questa regola deve anche accendere o spegnere un
pulsante nel frontend?»**. Se si', il predicato va in una `fn_check_*` e il
guard la CHIAMA (§12.5.2) — e allora ti ritrovi i motivi in mano. Se no,
valuti li' e sollevi il codice diretto.

Brief: `docs/it/dev/work-done/2026/brief-db-coda-primo-motivo-in-un-posto-solo.md`.

#### Il bersaglio — *«su quale cosa»*, e perché non va nella frase

Un errore che riguarda **una cosa identificabile** la nomina nel contesto, non
nel testo:

```sql
PERFORM script.fn_log_and_raise_error(
    'vendite', 'fn_numera_fattura_opz_emessa', 'E_FATTURA_RETTIFICATA_SENZA_NUMERO',
    jsonb_build_object('fattura_id', p_fattura_id,
                       -- il documento SU CUI l'errore e' successo, per primo,
                       -- poi le cose DA SISTEMARE per farlo passare
                       'bersaglio',  jsonb_build_array(
                           jsonb_build_object('tipo', 'FATTURA', 'id', p_fattura_id::text),
                           jsonb_build_object('tipo', 'FATTURA', 'id', v_padre_id::text))),
    NULL::uuid,
    -- ⭐ nella frase va il CONTEGGIO, non gli id: quelli viaggiano nel bersaglio
    v_n_bloccanti::text);
```

Da lì esce nel canale `DATATYPE` dell'eccezione — contratto **«`P0001` +
`DATATYPE` valorizzato = il bersaglio»**, gemello di quelli su `CONSTRAINT` e
`COLUMN` — e il frontend ci disegna **un gesto**: *«vai al documento»*.
L'operatore non legge nessun id e non ricopia niente.

| Regola | Perché |
| --- | --- |
| **Array sempre**, anche con un elemento | i casi a due bersagli esistono già, e cambiare la forma di una chiave in servizio costa più che nascere larghi |
| ⭐ **In testa la cosa su cui l'errore è successo**, poi quelle da sistemare | ⚠️ **l'ordine è portante, non estetico**: il canale compatto tiene i **primi cinque** elementi, quindi ciò che sta in testa è ciò che sopravvive al tetto. Dentro un'elaborazione massiva (un giro di lotto, un import) l'errore arriva su una riga fra molte, e quel primo elemento è l'unica cosa che dice **quale** — la frase non lo dice più, ed è tutto il punto |
| `tipo` è un **codice di `config.tipi_entita`** | è il vocabolario condiviso col giornale degli eventi e con le rotte del frontend: una mappa sola, non due |
| `id` è la **chiave dichiarata dal catalogo** (`key_selector`: `id` \| `uid`) | soggetti, preventivi e offerte non si citano col numero progressivo |
| ⛔ **mai il nome di una tabella** | il catalogo dei messaggi serve anche il portale cliente e lo shop: là i nomi delle tabelle sono ricognizione regalata |
| ⛔ **solo sugli errori rimediabili** | su un `TECNICO` (500) non c'è nessun gesto da offrire: l'entità resta nel contesto, per chi diagnostica |
| ⛔ **solo dove il lettore può arrivare** | un bersaglio verso una riga che l'operatore non vede è un pulsante in un vicolo cieco: meglio nessun pulsante |
| Al massimo **cinque** | oltre, non è più un gesto ma un elenco — e *quanti* sono lo dice già la frase |

⚠️ **Il vocabolario lo presidia la CI, non il runtime**:
`dbops.vw_bersagli_non_dichiarati` fa fallire la build su un tipo non a
catalogo. Un bersaglio malformato non fa mai fallire l'errore di dominio: si
perde, e lascia un `W_BERSAGLIO_MALFORMATO` nel log.

⚠️ **La chiave si chiama `bersaglio` e non `target`**: quest'ultima è già in uso
in 16 punti, dove porta il **nome di una tabella**.

Piano e decisioni:
[brief-db-bersaglio-errore.md](dev/work-done/2026/brief-db-bersaglio-errore.md).

⚠️ Il terzo è quello che sfugge, perché **non lo vede nessun cancello**: il codice
è registrato, la classe c'è, il campo viaggia — e il messaggio è illeggibile lo
stesso. Dettaglio e criterio in
[Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log).

---

### 5b. Atomicità delle operazioni multi-scrittura — funzione "madre"

**Il problema (trappola ricorrente).** Quando un'operazione di dominio compone **più scritture**
(INSERT/UPDATE/DELETE o `SELECT fn_...` di mutazione), farle in sequenza dal layer applicativo in
autocommit è una trappola: se la 2ª fallisce, la 1ª resta committata → **stato parziale / righe
orfane** impossibili da riconciliare.

**La regola DB-first.** Un'operazione di dominio che compone **solo** scritture/funzioni DB va
incapsulata in **un'unica funzione "madre"** (`fn_*`), invocata con **una sola `SELECT`**. Una
singola statement su connessione autocommit è **atomica per costruzione**: PostgreSQL la avvolge in
una transazione implicita e **qualsiasi eccezione non gestita annulla l'intero effetto** — non
serve scrivere `BEGIN/EXCEPTION` per l'all-or-nothing (i blocchi `EXCEPTION` servono solo a
*catturare/tradurre* un errore).

**Dove mettere la transazione — criterio di scelta:**

| L'operazione... | Meccanismo |
| --- | --- |
| compone **solo** scritture/fn DB | **funzione madre DB** (una `SELECT fn_()`) — preferito |
| richiede orchestrazione **Python** (advisory lock, dispatch a handler, control-flow applicativo) | `transaction.atomic()` nel service Django (esplicito, non `ATOMIC_REQUESTS`) |
| ha un **side-effect esterno** (email/SMTP) | pattern **outbox/saga**, mai dentro una transazione |

**Convenzioni della funzione madre:**

* **`SECURITY INVOKER`** (esplicito): gira come il ruolo chiamante → RLS e scope emittente restano
  applicati identici. Mai `SECURITY DEFINER` senza motivazione documentata.
* **Tipi ancorati con `%TYPE`** (parametri, DECLARE, RETURNS / RETURNS TABLE, COMMENT); gli
  array si ancorano solo nel `DECLARE` (`colonna%TYPE[]`): in una firma o in un `RETURNS` la
  stessa forma è un errore di sintassi, e lì il tipo resta `bigint[]`, col perché accanto.
* **Delega ai trigger** esistenti audit (`data_update`/`user_update`), `tx_id`, storico,
  `gen_codice`: la madre fa solo le scritture di dominio.
* **Riusa le figlie** invece di duplicare: una fn condivisa (es. `pratiche.fn_crea_pratica`) usata
  da più madri di dominio; un nuovo dominio = un madre sottile che compone le figlie condivise.
* **Una figlia estratta non cambia il contratto d'errore delle funzioni che la chiamano**: il
  messaggio di chiamata non valida nomina la **porta** che il chiamante ha usato, non la figlia.
  Il building block prende in coda il nome della porta e lo usa nella frase (come `p_lettore` di
  `script.fn_stato_per_colonna_id`); prima di estrarre si cercano nei pgTAP le asserzioni su quella
  frase.
* **Una colonna nuova su una tabella di righe passa da tutte le copie.** Le madri ricopiano le
  righe con un elenco esplicito di colonne: quella non nominata nasce `NULL` nella copia, senza
  errore. Chi aggiunge la colonna cerca ogni funzione con `INSERT INTO <tabella righe> (` nel corpo
  vivo (`pg_get_functiondef`, §5c) e la allinea nello stesso giro; una colonna lasciata fuori
  apposta si dichiara nel corpo, col motivo.
* **Delta parziale** via JSONB (`jsonb_exists()` per la presenza chiave, `jsonb_populate_record`
  per l'INSERT dinamico): aggiorna solo le chiavi presenti e rispetta i default/trigger DB.
* **Errori** con `script.fn_log_and_raise_error` e codici **registrati** (mai `E_GENERICO`).
  ⛔ **E il codice registrato non basta**: nel `VARIADIC` non entra mai il nome di
  un parametro PL/pgSQL o di una colonna — quei valori riempiono i `%s`, cioè
  **compongono la frase che l'operatore legge**. Un codice giusto con dentro
  `'p_centro_riscossione_id (obbligatorio, > 0)'` passa tutti i cancelli e produce
  un messaggio di qualità `E_GENERICO`. Regola, esempi e criterio «riuso o conio
  un codice?» in
  [Messaggi di Errore e Generazione Log](/guide/Messaggi-di-Errore-e-Generazione-Log).
* **Cosa NON spostare in DB**: le validazioni read-only di input restano pre-check del service —
  non attengono all'atomicità (la causa del problema).

> ⚠️ **Le sequence non fanno rollback.** Un numero/codice da `nextval` (es. via
> `script.fn_generate_codice`) consumato resta un **gap** anche se la transazione rolla: è normale e
> innocuo. La madre elimina la **riga orfana**, non il gap di numerazione (che c'era già).

**Una FK `ON DELETE SET NULL` non ripara l'ordine sbagliato delle scritture.** L'azione
referenziale scatta a fine istruzione: dopo il `DELETE` del padre il puntatore dei figli è già
`NULL`, e ogni `UPDATE` successivo che filtra su quel puntatore tocca zero righe senza errore. La
funzione riallinea i figli **prima** di cancellare il padre, e la FK resta `NO ACTION`: così un
figlio ancora agganciato fa fallire il `DELETE` invece di sganciarsi in silenzio. Non si rende la
FK `DEFERRABLE` per aggirare l'ordine. Il pgTAP asserisce l'effetto sui figli, non il conteggio
dei padri cancellati.

**Serializzare con un lock advisory.** Quando due chiamate concorrenti non devono leggere lo stesso
valore (un progressivo, un «trova o crea»), la madre prende un lock di transazione:

* **La chiave separa sempre lo spazio dei nomi dal perimetro**, in una di due forme:
  * **due argomenti**, quando la chiave la scrive una funzione sola:
    `pg_advisory_xact_lock(hashtext('<schema.funzione o risorsa>'), hashtext(<chiave>::text))`. Il primo è
    lo spazio dei nomi, il secondo il perimetro serializzato. `hashtext` va su **entrambi**: la firma è
    `(integer, integer)`, una chiave `bigint` passata nuda dà `42883` alla prima chiamata e un cast
    `::int` fallisce oltre il dominio;
  * **un argomento a 64 bit**, quando la stessa chiave serve a più funzioni o si prendono più lucchetti in
    ordine: una funzione `IMMUTABLE` che rende `hashtextextended('<schema.risorsa>:' || <chiave>::text, 0)`
    (per esempio `anagrafiche.fn_chiave_lucchetto_catena_pdp`). Il prefisso è lo spazio dei nomi, e ogni
    risorsa ha il suo. ⛔ La chiave non si ricopia nei corpi: due copie che divergono non si incontrano
    più, senza errore.

  ⛔ Vietato un argomento senza prefisso (un id nudo, `hashtext(<chiave>)`): tutte le funzionalità
  condividono quello spazio, e due senza relazione si bloccano a vicenda.
* **Chi serializza su una riga che esiste blocca la riga**, non una chiave: `FOR KEY SHARE` o
  `FOR NO KEY UPDATE` sul padre. Un `UPDATE` blocca la sua riga **prima** dei trigger `BEFORE`, e la FK
  blocca il padre a fine istruzione: un lucchetto consultivo preso in mezzo si incrocia con quello di
  riga (`40P01`). ⚠️ Un lucchetto di riga chiede il privilegio di `UPDATE` e passa dalle policy di
  modifica: su una tabella in RLS, dentro una funzione `INVOKER`, la riga che chi scrive non può
  modificare non si trova.
* ⛔ **Il blocco di una riga e la lettura del suo stato sono due istruzioni.** Prima `PERFORM 1 FROM <tabella> WHERE id = … FOR UPDATE`,
  col perimetro nel `WHERE`, e il controllo su `FOUND`; poi la `SELECT` con il join sulla tabella degli stati. In una frase sola
  (`… JOIN stati s ON s.id = d.stato_id … FOR UPDATE OF d`), se un'altra sessione cambia lo stato durante l'attesa, PostgreSQL
  rilegge la riga bloccata ma non quella in join: il join non la trova più e la funzione risponde «non esiste». Con un
  `LEFT JOIN` la colonna diventa `NULL`, e un `COALESCE(…, false)` apre il controllo. Un pgTAP non lo vede, perché gira in una
  sessione sola: lo presidia `dbops/test-presidio-blocco-e-stato-in-join-v1`, che legge i corpi.
* **Più lucchetti in un'istruzione si prendono tutti nello stesso ordine**, calcolato dalla chiave e non
  dall'id di chi li chiede.
* ⛔ **Ciò che il controllo legge sta tutto dentro la chiave del lock.** Un lock più stretto della
  lettura non serializza niente: due transazioni prendono lock diversi, leggono lo stesso valore e
  passano entrambe (una chiave per anno, con un controllo di monotonia che legge attraverso gli
  anni). Se la lettura è più larga, si allarga il lock.
* **Il lock si prende dopo le guard sui parametri** e i lookup di validazione, perché una chiamata
  invalida non serializzi le altre, purché due chiamate concorrenti convergano allo stesso esito.
  Se la guard decide una scrittura non idempotente, il lock va prima.
* Lock seguito da `SELECT max(…)`/`count(…)` è corretto solo in `READ COMMITTED`, dove la lettura
  prende uno snapshot nuovo: accanto ci va comunque un guard a valle (un `UNIQUE`) che fallisce
  invece di sovrascrivere.

**pgTAP obbligatorio.** Testare sia il caso felice sia il **rollback totale** su fallimento di uno
step (pattern: trigger temporaneo che fa fallire l'ultima scrittura → verificare che nessun effetto
delle scritture precedenti sopravviva).

> ⭐ **Dal 2026-08-07 il pgTAP gira come l'APPLICAZIONE**, non più come owner:
> `scripts/testpgtap.sh` si connette come `zeroerp_app` con il contesto operatore,
> e **le policy RLS vengono esercitate a ogni corsa**. La frase precedente («il
> pgTAP gira come owner: attenzione ai GRANT che nel percorso reale potrebbero
> mancare») era vera fino a quel giorno e ora direbbe il falso: i GRANT e la RLS
> non sono più un rischio da immaginare, sono la condizione in cui i test girano.
>
> **Cosa cambia per chi scrive un test.** Un rosso può essere un **permesso** o
> una **policy**, non solo una fixture. E una fixture che scrive dove
> l'applicazione non scrive **non passa più**: è un difetto, non un dettaglio.
>
> I pochi test il cui **soggetto** non è raggiungibile dall'applicazione (fanno
> DDL, o costruiscono dati che l'operatore non deve vedere) lo dichiarano nel
> file con `-- pgtap-runner: owner` **e la ragione scritta**. Il criterio, con
> l'elenco di cosa **esclude**, è nell'intestazione di `scripts/testpgtap.sh`.
>
> Guida operativa: [pgtap-come-si-scrive-un-test](/guide/pgtap-come-si-scrive-un-test) ·
> storia e misure: `docs/it/dev/work-done/2026/brief-db-pgtap-runner-rls-baseline.md`.

> Caso di studio completo, catalogo dei finding e criterio esteso (madre DB *vs* `transaction.atomic()`
> *vs* outbox): [analisi-fix-transazioni](/dev/work-done/2026/analisi-fix-transazioni).

---

### 5c. Funzioni SQL `BEGIN ATOMIC`: perché, come si cambiano, come si cercano

Una funzione `LANGUAGE sql` si scrive col corpo **`BEGIN ATOMIC … END`**, non come stringa,
quando legge tabelle che altri possono rinominare o mettere sotto RLS. Così le sue dipendenze
stanno in `pg_depend`: una rinomina a monte viene **rifiutata** (il presidio dei riferimenti morti
compila solo il plpgsql), e la catena vista → funzione → tabelle resta leggibile dal criterio di
`rls/test-rls-viste-security-invoker`. Nasce col `20260921-21` (`fn_partite_merce`,
[brief-db-partita-merce-per-documento](/dev/work-done/2026/brief-db-partita-merce-per-documento) §2-bis.3);
oggi la usano la partita e la situazione merce, la lineage, la diagnosi del push, i lettori delle
vesti.

**Una funzione `RETURNS SETOF <vista>` seleziona dalla vista che dichiara**, mai da un'altra con
`r.*`. Una funzione a stringa si valida solo al `CREATE`: quando la vista letta guadagna una
colonna, ogni chiamata fallisce con «troppe colonne» senza che nessuna migrazione se ne accorga.

**Restano `BEGIN ATOMIC` anche quando si cambiano.** Il prezzo della scelta sono tre regole:

* **Come si scrive il changeSet.** pgjdbc esegue un `BEGIN ATOMIC` solo se sta **da solo** nel suo
  `sql:`: il `COMMENT ON FUNCTION` e il `GRANT` vanno in un secondo `sql:` dello stesso changeSet
  (`20260921-21`, `20261011-92`). Le clausole `SET` (`plan_cache_mode`, `jit`) si ripetono, §13.7.
  Presidio: `scripts/guardrail_forme_changeset.py`, regola `begin-atomic-da-solo`.
* **⛔ Blocca `ALTER COLUMN … TYPE`, come una vista.** Una colonna letta da una `BEGIN ATOMIC` è una
  dipendenza, e `ALTER TYPE` la rifiuta. Per cambiare il tipo di quella colonna la funzione si
  **toglie** nel changeSet di `00_schema` (con le viste che la leggono) e si **ricrea**, sempre
  `BEGIN ATOMIC`, in un changeSet di `20_code` con numero più alto, nella stessa corsa. Il COMMENT
  va riscritto per intero: il `DROP` lo porta via. Caso: `fn_documento_lineage_archi`,
  `20261019-87` → `-89`. Chi dipende da cosa si legge da `pg_depend` (classid `pg_proc` e
  `pg_rewrite`), non dagli YAML. Per una modifica che non tocca il tipo di una colonna basta
  `CREATE OR REPLACE`, come per ogni funzione.
* **⛔ Il corpo NON sta in `prosrc`.** Per una `BEGIN ATOMIC` `pg_proc.prosrc` è vuoto: il corpo è
  in `prosqlbody`, un albero e non un testo. Un censimento di letterali o di colonne fatto su
  `prosrc` **non vede queste funzioni** e risponde «zero occorrenze». Si cerca nel testo di
  `pg_get_functiondef(oid)`, che le copre tutte. Successo al censimento del lotto 2a della
  grammatica unica: quattro funzioni mai viste
  ([brief-db-grammatica-unica-documenti](/dev/work-done/2026/brief-db-grammatica-unica-documenti)
  §12.3).
* **⛔ Un valore passato come argomento di trigger non sta in nessun corpo.** Quando la funzione
  trigger è generica (`script.trgfn_lock_columns`), codice d'errore e colonne stanno in
  `pg_trigger.tgargs`. Chi censisce i posti che nominano un codice, per ritirarlo o rinominarlo,
  interroga quindi **due** superfici: il testo delle funzioni (`pg_get_functiondef`) e gli
  argomenti dei trigger, letti con `dbops.fn_trigger_argomenti(tgargs)` e confrontati per
  **uguaglianza** (un `LIKE` aggancia anche i codici che lo contengono).

⚠️ `pg_get_functiondef` di una `BEGIN ATOMIC` stampa i nomi relativi al `search_path` della sessione
(`sorgenti`, non `config.sorgenti`). Per ricopiarne il corpo in un changeSet si prende l'ultimo YAML
che l'ha scritta e lo si **verifica uguale al vivo**, oppure si legge il vivo con
`SET search_path = pg_catalog`, che qualifica tutto. Vale anche per `pg_get_viewdef`: due database
si confrontano leggendo entrambi con `SET search_path = pg_catalog`.

⚠️ **Una `LANGUAGE sql` scritta come stringa può essere già rotta**, perché nessuno la ricompila
quando cambia ciò che legge. Prima di riscriverla dal corpo vivo la si esegue in una transazione
annullata. Se è rotta e senza chiamanti la risposta è il ritiro, presidiato da un `hasnt_function`,
non la riparazione.

### 5d. ⛔ Il `COMMENT` descrive l'oggetto, non la sua storia

Vale per ogni `COMMENT ON` (tabella, colonna, vista, funzione, trigger, vincolo, tipo). Il COMMENT
è il **primo paragrafo** della scheda auto-generata dell'oggetto: chi apre la pagina lo legge come
la definizione di ciò che ha davanti. La storia ha già le sue sedi: la testata del changeSet, git e
i documenti di lavoro.

**Che cosa ci va.** Che cos'è l'oggetto e come si comporta, **al presente**: che cosa restituisce o
custodisce, le regole che fa valere, i codici d'errore che solleva, i casi limite che chi lo usa
deve conoscere, gli oggetti con cui lavora.

**⛔ Che cosa non ci va.**

* **Nessun brief, mai**: né il percorso né il nome (`brief-db-…`), né le sigle di cantiere o di
  decisione (`D-13a di Tid`, `R-BE-13`, `§6.12`). Vale anche dove un catalogo CSV li ammette nelle
  sue note: il COMMENT non è una nota di lavoro.
* **Nessun marcatore di revisione**: `Rev 2026-10-21`, `⭐ rev …`, «nasce il…», «fino al … faceva…».
* **Nessun riferimento a changeSet o commit**: id come `20261021-67`, hash.
* **Nessuna misura usata come argomento**: «168 su 349», «12 righe OK», «su 102 dei 185 file».
  Sono vere il giorno in cui si scrivono e false dopo.

```sql
-- ⛔ cronaca
COMMENT ON FUNCTION script.fn_x() IS
  'Rev 2026-10-21 (20261021-67): ora risolve dal risolutore. D-4 di Tid, brief-db-y §8.';

-- ✅ descrizione
COMMENT ON FUNCTION script.fn_x() IS
  'L''emittente su cui l''operatore corrente può scrivere, con la regola di
   script.fn_resolve_emittente_for_user. Senza contesto solleva.';
```

Il nome di un **oggetto** (`script.fn_resolve_emittente_for_user`, `dbops.presidi`, il pgTAP che lo
prova) ci va: è un rimando a qualcosa che esiste, non alla sua storia. Gli apostrofi si raddoppiano
(§11.3).

**Una correzione riscrive anche la doc scritta a mano.** Quando una decisione cambia la condizione
o il significato di una vista o di una funzione, nello stesso giro si riscrivono il `COMMENT`
**e** ogni pagina scritta a mano che la racconta: si cerca il nome in `docs/` (pagine `manual/`,
guide), in `80_data` (testi dei presidi) e in `scripts/`. La doc del backend va come richiesta al
team.

**Quando si applica.** Ogni COMMENT nuovo o riscritto la rispetta da subito. I COMMENT esistenti
che non la rispettano sono debito: si riscrivono **per famiglia**, quando un lavoro riapre quegli
oggetti, e non con una riscrittura di massa.

**I presidi.** Due, sulle quattro marche che si riconoscono senza sbagliare: il nome di un brief,
un marcatore di revisione (`rev`), l'id di un changeSet, l'hash di un commit.

* `scripts/guardrail_comment_al_presente.py`, in CI: un `COMMENT ON … IS '…'` dei changeSet nuovi
  (dal `20261111-18`) non le porta, in nessuno schema. Ferma il debito **nuovo**; il pregresso non
  blocca. Un'eccezione vera si dichiara in testa al file: `# comment-al-presente: ammesso — <perché>`.
* `db/pgtap/dbops/test-comment-al-presente-v1.sql`, sul database vivo: nessun COMMENT degli schemi
  la cui famiglia è riscritta (l'elenco sta nel file: da `dbops` e `catalogo` fino a `script` e `shop`), degli oggetti fuori
  schema riscritti con loro, né di quelli che `dbops.fn_storico_arma_scope` scrive sulle shadow di
  `storico`, le porta. Uno schema entra nella lista del file quando la sua famiglia è riscritta: il
  presidio è uno, col perimetro in elenco, non un file per schema. ⚠️ Lo schema di un trigger e di una
  policy si legge dalla sua tabella: `pg_identify_object` dà `schema` NULL a tutti e due, e un filtro
  su quella colonna non li vede.

⛔ **Un COMMENT scritto in una fase tardiva vince, su un database nuovo.** `70_dati_sistema`,
`80_data`, `85_pgagent` e `90_end` girano dopo tutto `00_schema` e `20_code`: su un database
costruito da zero (la CI) un `COMMENT ON` scritto lì riscrive di nuovo il testo vecchio sopra la
riscrittura fatta in `00_schema` o `20_code`, e il presidio è rosso solo in CI. Su un database già
vivo no, perché il changeSet tardivo è girato prima. Prima di riscrivere un COMMENT si cerca se una
fase tardiva lo scrive; se sì, la riscrittura va in un changeSet di quella fase, che venga dopo.

Date, sigle di decisione e misure non entrano nei presidi: possono stare in una frase lecita, e un
presidio che sbaglia insegna a ignorarlo. Si leggono a mano quando si riscrive.

### 5e. ⛔ Trappole di PL/pgSQL che il `CREATE` non vede

Il `CREATE FUNCTION` controlla la sintassi, non i rami: queste forme compilano, e sbagliano solo
quando il ramo viene eseguito, oppure non sbagliano mai e danno un risultato diverso da quello
atteso.

* **Un `SELECT … INTO` senza righe mette le variabili a `NULL`.** In una catena di risoluzione a
  livelli (termini di pagamento, indirizzi, prezzi) un `SELECT COALESCE(v_x, t.col) INTO v_x`
  protegge dalla riga con `NULL`, non dall'assenza della riga: il livello a valle cancella ciò che
  il livello a monte aveva risolto. Ogni livello legge in variabili proprie e la fusione si fa
  dopo, in codice: `v_x := COALESCE(v_x, v_liv_x)`. Il sospetto è alto dove un livello di ripiego
  ha un `JOIN` interno.
* **Un `SELECT … INTO` su più righe prende la prima che capita.** Succede quando si ritira un
  valore che faceva da filtro: chi chiedeva il tipo vicino ora trova più righe ammesse dal modello.
  Ritirando un valore si cercano anche i lettori del valore che ne prende il posto; quelli che non
  filtrano la colonna di stato (`attivo`) vogliono una regola di scelta esplicita, in una funzione
  sola (come `script.fn_veste_di_riferimento`), non la prima riga.
* **Un confronto nudo vale `NULL` quando l'operando è `NULL`.** `v_flag := (v_x = 'S')` è `NULL`
  se `v_x` è `NULL`, e un `CASE WHEN v_flag … ELSE …` a valle lo fa cadere nell'`ELSE`: due campi
  dello stesso risultato, derivati dalla stessa variabile, dicono uno «non lo so» e l'altro «no».
  Chi deriva più campi da una variabile decide **una volta** che cosa valgono quando è `NULL`
  (`(v_x = 'S') IS TRUE`, oppure `NULL` su tutti), e il verso si legge dalla nullabilità della
  colonna di destinazione.
* **Un `CASE` nella condizione di un `IF` va tra parentesi.** Il parser chiude la condizione al
  primo `THEN`, che è quello interno al `CASE`: si scrive `IF (CASE … END) THEN`. Il `CASE` è la
  forma giusta quando serve garantire l'ordine di valutazione, che un `AND` non garantisce.
* **Un elemento si aggiunge a un array con `array_append(arr, 'x')`** (o `arr || 'x'::text`). Un
  letterale nudo accanto a un array è letto come **letterale di array**: il corpo compila e
  l'errore arriva solo sul ramo che lo esegue.
* **Una funzione nel `FROM` viene valutata sempre**, anche quando la `WHERE` esclude il ramo
  (`jsonb_array_elements_text(fn(…))`). «Non chiamare» si scrive con un `IF`, non con una
  condizione sulla query.
* **Un `FOR … IN EXECUTE` scrive in una lista di scalari** dichiarati con `%TYPE`, non in un
  `record`. Con SQL dinamico il presidio dei riferimenti morti non conosce le colonne del record e
  segnala la funzione come rotta anche se a runtime lavora. Un `record` riempito da una `SELECT`
  statica va bene. La forma si corregge nel codice, non nel registro delle esenzioni.

### 5f. ⛔ Cambiare la firma di una funzione

Una funzione è identificata da nome e tipi degli argomenti. Da qui quattro regole.

* **Un parametro nuovo si aggiunge in coda, con un `DEFAULT` che riproduce il comportamento di
  prima.** Un parametro esistente non si sposta, non si sostituisce e non si toglie (salvo il
  caso del punto sotto), e il `RETURNS TABLE` non perde colonne: backend e pgTAP chiamano **per
  posizione**, e uno spostamento rompe ogni punto di chiamata. Quando il comportamento di prima è il difetto (un valore
  inventato), il parametro in coda è obbligatorio, senza default, e il costo sui chiamanti si
  dichiara.
* **Un parametro che non decide niente si toglie, solo dalla coda e in tre passi.** Un parametro
  che finge di decidere, per esempio un utente che il trigger di audit riscrive comunque, è un
  contratto falso verso chi chiama, e quindi esce. Si toglie in quest'ordine:
  1. un changeSet gli dà `DEFAULT NULL`, e le chiamate di oggi restano valide;
  2. i chiamanti smettono di passarlo: il backend, le altre funzioni, i pgTAP;
  3. un changeSet lo toglie con `DROP` + `CREATE`, come sotto.

  Saltare il secondo passo rompe ogni chiamata per posizione. Un parametro che non sta in coda
  non si toglie così: si sposterebbero gli argomenti che lo seguono. Il caso: `p_user` delle
  revisioni di preventivo e offerta e dell'approvazione delle righe di commessa (2026-11/12).
* **Cambiare la firma è un `DROP` + `CREATE`, non un `CREATE OR REPLACE`.** Aggiungere o cambiare
  un parametro crea una **seconda** funzione accanto alla vecchia, e se i parametri nuovi hanno un
  `DEFAULT` ogni chiamata esistente diventa ambigua («la funzione non è unica»). Cambiare la lista
  di `RETURNS TABLE` o il tipo restituito è rifiutato. In entrambi i casi il changeSet apre con
  `DROP FUNCTION IF EXISTS nome(<firma vecchia esatta>)`, e la prova verifica che resti una sola
  firma per nome. Per le viste vale la regola gemella di §6.
* **Si censiscono tre popolazioni, con una ricerca sola sul nome**
  (`grep -rn '<nome>' db/pgtap backend/ db/changelog`): chi la chiama nel database, chi la chiama
  dal backend, chi la **verifica**. La terza non si rompe in modo visibile: un pgTAP sulla forma
  vecchia muore in errore e perde le asserzioni successive, un test Django che sonda la firma
  esatta (`richiedi_db_provvisto`) viene saltato. ⚠️ `SELECT fn(…)` su una `RETURNS TABLE` non
  fallisce: consegna la tupla in un campo solo; si scrive `SELECT … FROM fn(…)`. Vale identico per
  una vista a cui si aggiungono colonne (i `columns_are` dei pgTAP esistenti).

### 5g. Tipi ancorati: `%TYPE`

**Ogni tipo che riflette una colonna si ancora con `%TYPE`**, in tutte le sedi di una funzione:
parametri, `RETURNS` / `RETURNS TABLE`, `DECLARE` (anche nei blocchi `DO`) e le firme di
`COMMENT ON FUNCTION`, `DROP FUNCTION` e `GRANT EXECUTE`. Così la funzione dichiara di quale colonna
il valore è il riflesso, e nasce col tipo che la colonna ha in quel momento.

* **Dove non c'è una colonna di cui il valore sia il riflesso** (un conteggio, un interruttore del
  chiamante, una chiave polimorfa) si scrive il tipo esplicito, con la ragione accanto.
* **Un array si ancora nel `DECLARE`** (`colonna%TYPE[]`); in una firma la stessa forma è un errore
  di sintassi, e lì resta `bigint[]` con la ragione.
* **Il confine è «le funzioni sì, le tabelle no».** PostgreSQL accetta `%TYPE` ovunque si nomini
  la firma di una funzione (in `COMMENT ON FUNCTION` e `DROP FUNCTION` lo converte con un
  `NOTICE`) e lo rifiuta con un errore di sintassi nel DDL di tabella (`CREATE TABLE`,
  `ALTER TABLE … ADD COLUMN`): lì si scrive il tipo esplicito.
* **Le colonne dello schema `django` non si ancorano**: al `CREATE` quello schema può non
  esistere (§11.9).
* ⚠️ **`pg_get_functiondef` e la doc auto-generata mostrano i `%TYPE` già sciolti.** Il corpo si
  prende da lì, la testata si ri-ancora: anche quando la modifica non la tocca, e anche se la
  versione precedente era a tipi nudi. La prova: argomenti e risultato identici al vivo, e una
  sola funzione per nome.
* ⛔ **`%TYPE` in firma è una fotografia, non un legame.** Si risolve una volta, al `CREATE`: un
  `ALTER COLUMN … TYPE` successivo non aggiorna la funzione, e `RETURN QUERY` fallisce a runtime
  perché pretende la corrispondenza esatta dei tipi. Chi cambia il tipo di una colonna censisce le
  funzioni che la ancorano e le ricrea nella stessa corsa, con `DROP FUNCTION` della firma vecchia
  (§5f): un `CREATE OR REPLACE` con lo stesso `%TYPE` ora risolve al tipo nuovo, e nascerebbe una
  seconda firma accanto alla prima. Se il parametro non è più il riflesso della colonna, prende il
  tipo esplicito con la ragione. Il caso di `character(n)` è in §7e.
* Presidio: `scripts/guardrail_forme_changeset.py`, regola `type-perso`. Ferma un parametro o una colonna di `RETURNS TABLE` che nella
  revisione precedente della stessa funzione aveva `%TYPE` e torna a un tipo nudo, se non porta la
  ragione in un commento sulla stessa riga o su una riga di solo commento subito sopra. Con la
  regola `id-senza-type` ferma anche un parametro o una colonna `*_id` a tipo nudo e senza
  ragione: un id è quasi sempre il riflesso di una colonna. Gli altri tipi nudi restano alla
  revisione (Tid, 2026-11-12).

---

## 6. Viste (Views)

* **Applicative**: `vw_<descrittivo>` in schema `script`, es. `vw_clienti_attivi`
* **Tecniche**: in schema `dbops`, senza prefisso extra, es. `vw_function_list`

**`CREATE OR REPLACE VIEW` aggiunge colonne solo in coda.** Per toglierne o rinominarne una serve
`DROP VIEW` + `CREATE VIEW`, che porta via `COMMENT`, `GRANT` e `security_invoker`: si riscrivono
tutti (§13.7). Chi aggiunge colonne censisce chi verifica la vista, come per una firma (§5f).

**Un flag che risponde a due domande in `AND` si espone insieme alle sue componenti.** Da `false`
non si risale a quale termine è falso, e un filtro di default su quel flag rende irraggiungibili le
righe escluse dal secondo termine. La vista espone le componenti come colonne e deriva il flag
composto da loro; il nome del flag dice tutte e due le domande.

**Una vista sopra una funzione proietta le colonne per nome e ripete il cast di quelle con
precisione** (`col::numeric(18,6)`). `RETURNS TABLE` non conserva precisione e scala del tipo, e
`CREATE OR REPLACE VIEW` accetta di perderle ma poi rifiuta di riprenderle. Una colonna nuova nel
`RETURNS TABLE` vuole il `DROP` della funzione e di tutte le viste che la leggono (§5f).

**Sulle viste l'applicazione ha solo `SELECT`.** Una vista aggiornabile senza `security_invoker`
controlla i permessi sulla tabella sotto come il suo proprietario: con `INSERT`, `UPDATE` o `DELETE`
sulla vista, l'app scriverebbe anche una tabella che ha in sola lettura. Il loop dei grant tratta le
viste e le materializzate **per tipo** (`relkind` `'v'`, `'m'`), non per nome, nelle tre sedi di
§11.8; il provisioning chiude anche le viste di `public` delle estensioni. Una vista che deve
accettare scritture non si apre all'app: la scrittura passa da un verbo. Presidio, a criterio:
`db/pgtap/dbops/test-viste-app-solo-select-v1.sql`.

---

### 6b. Riferimenti esterni a tabelle di catalogo (chiave naturale stabile)

**Principio**. Qualunque parametro, seed, configurazione esterna o riferimento applicativo che punti a una tabella di catalogo DEVE referenziarla per **chiave naturale stabile**, non per id numerico. L'id e' dettaglio implementativo soggetto a reseed/cancellazione e ricreazione; la chiave naturale stabile e' il contratto cross-ambiente.

**Cos'e' una chiave naturale stabile** (ordine di preferenza):

1. **`codice_interno`** se la tabella la espone — e' la convenzione standard del progetto, immutabile via `script.trgfn_lock_columns` provisionato automaticamente da `dbops.fn_run_automations_lock_columns` (la sola presenza della colonna `codice_interno` provisiona il lock; nessuna riga in `dbops.automation_lock_columns` necessaria).
2. **Codici ISO** dove pertinente: `code_iso2`, `code_iso3` (stati), `currency_code` (valute), ecc. — chiavi naturali esterne all'ERP, definite da standard pubblici e quindi gia' stabili per costruzione.
3. **Altra colonna di catalogo immutabile per design** (es. `codice` quando documentato non riassegnabile e protetto da lock). Caso da motivare nella PR.

**Vietato** referenziare via id integer/bigint quando la tabella espone una di queste chiavi.

**Implementazione**.

* **Per parametri in `config.parameters` e `config.parameter_overrides`**: la regola si applica via il framework FK-surrogata (registry `config.parameter_fk_surrogate` + dispatcher `config.trgfn_parameters_fk_surrogate_dispatch` su `parameters` + dispatcher speculare su `parameter_overrides`). Aggiungere un nuovo pattern non richiede nuovo codice DB: una riga seed nel registry collega `code_pattern` (EXACT o LIKE) a `target_schema.target_table.target_column`. Il dispatcher esegue il check su `default_value` (parameters) e su `overridden_value` (overrides) tramite `script.fn_check_parameter_fk_surrogate`. Errori sollevati: `E_PARAMETER_DEFAULT_VALUE_INVALID` (id 422) sul default, `E_PARAMETER_OVERRIDE_VALUE_INVALID` (id 423) sull'override.
* **Per altri riferimenti esterni** (es. file di configurazione, payload API, JSONB): stesso principio applicato via guard ad-hoc o validazione in service-layer; documentare nel manuale del consumer.

**Esempi consolidati**:

| Referenza | Pattern code | Target |
| --- | --- | --- |
| `DEFAULT_TIPO_SOGGETTO_DETTAGLIO_<RUOLO>` (es. `_CL`, `_FO`) | LIKE `DEFAULT_TIPO_SOGGETTO_DETTAGLIO_%` | `config.tipi_soggetto_dettaglio.codice_interno` |
| `DEFAULT_UTILITY` | EXACT | `config.utilities.codice_interno` |
| `STATO_PROPOSTO_ISO2` (lo stato proposto; dal 18-10-2026 prende il posto di `state_code_iso3` e `soggetto_default_stato_iso2`) | EXACT | `config.stati.codice_iso2` — ⚠️ non univoco (righe storiche ISTAT): l'unicità la controlla il lettore `script.fn_stato_id_da_iso2` |
| `DEFAULT_IVA` | EXACT | `config.iva.codice_interno` |

**Tech debt riconosciuto**: parametri legacy che oggi stoccano id numerici a tabelle di catalogo che **non espongono ancora** una chiave naturale stabile. Restano fuori scope del framework finche' la tabella target non viene dotata della chiave (aggiungere `codice_interno` -> il lock automatico viene provisionato dal runner -> rinominare il parametro -> aggiungere riga al registry). Migrazione tracciata caso per caso, non bulk.

> ✅ **`DEFAULT_IVA_ID` era l'esempio di questo debito, ed e' SALDATO** (2026-08-31).
> I quattro passi sono stati percorsi tutti: `codice_interno` su `config.iva` +
> lock (`20260829-43`), rinomina del parametro a **`DEFAULT_IVA`** con valore
> `22` — il codice, non l'id — e riga nel registry. Il lettore BE
> (form-defaults dell'articolo) risolve ora con
> `resolve_config_id_by_codice_interno`.
>
> ⛔ **E la lezione che quel caso ha lasciato, perche' vale per i prossimi**: il
> `codice_interno` dell'aliquota ordinaria e' **`22`**, cioe' un numero. Un
> lettore rimasto indietro che facesse `int()` **non fallirebbe** — otterrebbe
> l'id 22, che oggi non esiste ma che il modello ammette eccome. ⇒ Dopo una
> rinomina di questo tipo il gemello negativo non e' opzionale: cercare il
> **nome vecchio** per nome nudo, e pretendere zero occorrenze.

**Override del principio**: ammessi solo in casi documentati (es. join interni cross-schema con vincoli di performance, FK fisica reale dove il reseed non e' possibile). Va motivato nella migration o nel manuale.

---

### 6c. Esposizione `codice` vs `codice_interno` (alias FEDELE alla sorgente)

Le tabelle di stato/catalogo (`config.stati_*`, ecc.) espongono spesso **due** colonne con ruoli **opposti**:

| Colonna | Natura | Uso |
| --- | --- | --- |
| **`codice_interno`** | **immutabile** (lock `script.trgfn_lock_columns`) | **riferimento interno di sistema**: confronti, filtri, state-machine, mapping, seed. La logica si basa SOLO su questo. |
| **`codice`** | **modificabile** dall'utente | **etichetta a video** (spesso si mostra invece la `descrizione`). Mai usato in logica. |

**Regola d'oro**: la logica (DB/BE/FE) usa **sempre** `codice_interno`; il `codice` e' solo display. I valori come `DRAFT`/`ATTIVO`/`CESSATO` sono `codice_interno`.

**Convenzione di naming (alias fedele 1:1)**: l'alias deve **rispecchiare la colonna sorgente**.

```sql
sd.codice_interno AS stato_codice_interno   -- ✅ logica (immutabile)
sd.codice          AS stato_codice           -- ✅ display (mutabile)
```

* **VIETATO** `codice_interno AS *_codice` (e il simmetrico `codice AS *_codice_interno`): il nome mentirebbe sulla sorgente. È un bug latente — il FE che fa `stato_codice === 'DRAFT'` funziona _per caso_ finché qualcuno non "corregge" la vista in `codice AS stato_codice` e l'utente rinomina il codice in `BOZZA`, rompendo la logica in silenzio.
* Se servono **entrambi** (logica + display), esporli **entrambi** con nome fedele (come fanno gia' `vw_preventivi_*`/`vw_ordini_*`).

**Guardrail CI** (uccide la classe di bug): un check che fallisce sul pattern mislabel —

```bash
grep -rEn "codice_interno[[:space:]]+AS[[:space:]]+[a-z_]*codice\b" db/ \
  | grep -vE "AS[[:space:]]+[a-z_]*codice_interno\b" && exit 1   # codice_interno AS *_codice
grep -rEn "[^_]codice[[:space:]]+AS[[:space:]]+[a-z_]*codice_interno\b" db/ && exit 1  # codice AS *_codice_interno
```

> **Bonifica completata (2026-06-28)**: i mislabel DB sono stati corretti (sweep
> `20260628-02..11`) e la regola è applicata da un guardrail CI bloccante
> (`scripts/sql/check_naming_stato_codice.sql`). Storia in [brief-naming-stato-codice-interno.md](dev/work-done/2026/brief-naming-stato-codice-interno.md).

⚠️ **Il guardrail legge le definizioni vive del database**: un alias infedele scritto in una query
del backend non lo vede. Quando una traduzione duplicata passa dal backend a una vista entra nella
sua portata, e l'alias prende il nome fedele (`*_codice_interno`) anche se a valle cambia un nome.
Un corpo rigenerato da `pg_get_viewdef` riporta l'alias com'è: rigenerare non bonifica.

---

### 6d. Antipattern: literale hardcoded contro `codice` + cosa fare se manca `codice_interno`

**Il dubbio da porsi SEMPRE** (a design time): ogni volta che scrivi un **literale di codice**
in un `WHERE`/`JOIN`/`CASE`/`IN` contro una tabella di catalogo o stato (es. `'PREVENTIVO'`,
`'SUPER_ADMIN'`, `'STANDARD'`, `'SISTEMA'`, `'EF'`), fermati e chiediti: **sto confrontando
contro `codice` (mutabile) o contro la chiave stabile?**

**Antipattern (BUG_DUAL)** — confronto logico contro la colonna mutabile:

```sql
WHERE s.codice          = 'PREVENTIVO'   -- ❌ BUG latente (colonna mutabile)
WHERE s.codice_interno  = 'PREVENTIVO'   -- ✅ chiave immutabile
```

È una classe **diversa** dal mislabel di alias (§6c): qui il valore _letto/filtrato_ è proprio
`codice`. Funziona _per caso_ finché nessuno rinomina il `codice`; al primo rename → lookup a
0 righe, state-machine che non risolve, documento che non si genera, **in silenzio**. ⚠️ Il
guardrail di §6c (sugli alias) **NON** intercetta questo pattern: serve un controllo a parte,
necessariamente euristico (`codice_fiscale`/`codice_iva`/`codice_articolo`/`codice_ba`/… sono
usi legittimi di `codice`). Caso di studio completo: [analisi-hardcoded-codice.md](dev/work-done/2026/analisi-hardcoded-codice.md)
(§3a 21 occorrenze BUG_DUAL bonificate).

**Se la tabella NON espone `codice_interno`** (CANDIDATE_ADD_CI) — decisione, in quest'ordine:

1. **Esiste già una chiave stabile per-design?** Enum di `tipo` (es. `config.tipo_profilo_accesso`
   valore `SUPER_ADMIN`), codici ISO (`code_iso2/3`, `currency_code`), altra colonna immutabile
   documentata → **usala**, niente nuova colonna. (Caso reale: i guard anti-lockout SUPER_ADMIN
   usano l'enum `tipo`, non un nuovo `codice_interno` — vedi analisi §10/#1.)
2. **Altrimenti aggiungi `codice_interno`**: immutabile (il lock si **auto-provisiona** dal
   runner per la sola presenza della colonna, §6b), backfill `= codice`, `UNIQUE` + `CHECK`
   nonvuoto; migra i consumer e aggiorna il **seed CSV** (`codice_interno = codice`).
3. **Tabella di infrastruttura / chiave-di-sistema non rinominabile** → **lock esplicito** del
   `codice` (riga in `dbops.automation_lock_columns`, `exec_mode=AUTO`), senza nuova colonna.

> **Regola pratica anti-duplicazione**: NON introdurre un terzo identificatore se ne esiste già
> uno stabile. Aggiungere `codice_interno` ha senso quando la tabella ha **solo** `codice`
> mutabile ed è referenziata da logica/seed.

---

### 6e. ⭐ «Nasce da»: la provenienza ha un modello solo

Una tabella che dice **da quale documento nasce** una riga non inventa le sue colonne: usa
quelle del modello comune, e il meccanismo intero sta nella guida
[Sorgente polimorfa](/guide/sorgente-polimorfa).

| Regola | Perché |
| --- | --- |
| Le colonne sono `sorgente_tipo_id` (il tipo, da `config.sorgenti`), **una** fra `sorgente_id` e `sorgente_uid` (la chiave del **documento**, secondo il `key_selector` del tipo), `sorgente_riga` e, dove serve, `sorgente_dettaglio` | una grammatica sola per tutte le tabelle: chi legge non deve sapere come l'ha scritta ognuna |
| ⛔ La riga non va al posto del documento | la chiave dice il documento, `sorgente_riga` la riga: confonderle è il difetto da cui il modello nasce |
| Un `CHECK` di forma per tabella, `chk_<tabella>_sorgente_forma`: tutto vuoto, o il tipo con una chiave | la forma la tiene la tabella, anche per chi scrive senza passare dal verbo |
| La coppia di colonne la scrive `script.fn_sorgente_chiave`, chiamato dal verbo | nessuno compone a mano quale chiave usa un tipo |
| La tabella monta il guard unico `script.trgfn_guard_sorgente`, col livello minimo e l'azione in cancellazione (`BLOCCA` / `CANCELLA`) | forma, esistenza, riga del documento: un controllo, in un posto |
| L'unicità solo dove il dominio ha una regola, sulla chiave giusta (`NULLS NOT DISTINCT`, parziale sul tipo) | un vincolo «una riga per sorgente» generico vieta casi che il modello ammette |
| ⛔ Il lato «in uscita» non si scrive a mano | lo monta la convergenza dal catalogo, su ogni tabella che `config.sorgenti` dichiara come documento, righe o dettaglio |
| Se il dominio ammette **un solo tipo** d'origine, lo dice: il `CHECK` di forma vuole la sola chiave di quel tipo, e un guard fa valere il tipo per codice (il reso nasce solo dalla bolla: `vendite.trgfn_resi_guard_cliente_ddt`) | un tipo che il dominio non ammette passerebbe per buono, e i controlli che confrontano col documento d'origine uscirebbero senza controllare |
| ⛔ Una riga che **aggrega** più origini non ha provenienza propria (la riga di fattura): l'origine si legge dai suoi dettagli | una colonna sola non può dire «vengo da tre documenti»; la copia sarebbe sempre vuota o ripetuta |

Il presidio è in CI (`dbops/test-sorgenti-struttura-v1`): una tabella con `sorgente_id` o
`sorgente_uid` che non monta il guard unico è rossa, salvo le esenzioni dichiarate col loro
motivo. Un id che arriva da un sistema esterno non usa queste colonne: va in una tabella di
collegamento propria.

## 7. Colonne di Audit e Log

Standardizzare i campi di auditing:

```sql
data_insert    TIMESTAMPTZ NOT NULL DEFAULT now()
user_insert    TEXT        NOT NULL DEFAULT CURRENT_USER
data_update    TIMESTAMPTZ NOT NULL DEFAULT now()
user_update    TEXT        NOT NULL DEFAULT CURRENT_USER
```

⛔ **`TIMESTAMPTZ`, mai `TIMESTAMP` nudo.** Fino al 2026-09-20 questo blocco
scriveva `TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP WITH TIME ZONE`, che
non è SQL valido e — letto per la parte che compila — dichiara `timestamp
without time zone`: l'orario **locale della sessione** che scrive, senza
memoria del fuso. È esattamente il DDL con cui sono nate le 22 colonne dello
schema `ui` (`data_insert TIMESTAMP NOT NULL DEFAULT now()`) sanate da
`20260920-02`. Regola e cancello in §11.10.

⚠️ **`data_`, non `date_`.** Fino al 2026-07-31 questo blocco scriveva
`date_insert` (e la riga sotto `date_update`), mentre la seconda colonna era
gia` `data_update`: incoerente al suo interno, e sbagliato rispetto al DB —
dove le colonne di audit sono **806 e si chiamano tutte `data_insert` /
`data_update`**, zero con `date_`. Il refuso e` gia` finito almeno una volta
nel codice (`_SOGGETTI_ORDER_COLS`), dove non da` errore: fa semplicemente
smettere di funzionare l'ordinamento per data di creazione.

I trigger o constraint di sistema possono aggiornare `data_update/user_update` su UPDATE manuale o con `trigger` dedicato.

⛔ **Eccezione: nello schema `dbops` le colonne seguono lo scrittore** (Tid,
2026-11-07). `dbops` sta fuori dall'ambito delle automazioni, salvo i registri
con una scadenza: una sua tabella che si scrive a runtime (una funzione, il
backend, un job) tiene `data_update`/`user_update` e `tx_id` e monta **a mano** i
due trigger del framework; una tabella che scrive solo la migrazione, dai CSV di
`80_data`, **non** li porta (né `data_update`/`user_update` una tabella che a
runtime riceve solo `INSERT` e `DELETE`: conta chi **aggiorna**, come `dbops.fk_index_policy`) — direbbero sempre «il migratore», e chi e quando lo
dicono già `databasechangelog` e git. `data_insert`/`user_insert` restano sempre.
Dettaglio e presidio: [automazione-db.md](guide/automazione-db.md) §1.1.

---

### 7b. Validita` temporale (`daterange` nativo)

Le tabelle con validita` temporale usano il pattern **colonne input + colonna range STORED generated**:

| Colonna | Tipo | Scopo |
| --- | --- | --- |
| `valido_dal` | `DATE NOT NULL` | Data inizio validita` (input utente/API) |
| `valido_al` | `DATE NULL` | Data fine validita` (input utente/API, NULL = aperto) |
| `validita` | `daterange GENERATED ALWAYS STORED NOT NULL` | Range calcolato automaticamente da valido_dal/valido_al |

**DDL standard** (PostgreSQL 18+):

```sql
valido_dal DATE NOT NULL,
valido_al  DATE,
validita   daterange GENERATED ALWAYS AS (
               daterange(COALESCE(valido_dal, '-infinity'::date),
                         COALESCE(valido_al,  'infinity'::date), '[]')
           ) STORED NOT NULL,
```

**Regole**:

* `validita` e` **STORED generated**: calcolata automaticamente da PG ad ogni INSERT/UPDATE su `valido_dal`/`valido_al` — mai scrivibile direttamente
* Non e` necessario nessun trigger per mantenerla aggiornata
* Nei **BEFORE trigger** `NEW.validita` e` **NULL** (la generazione avviene dopo tutti i BEFORE trigger). Per calcolare il range del nuovo valore usare **con COALESCE simmetrico** all'espressione STORED:

  ```sql
  daterange(
      COALESCE(NEW.valido_dal, '-infinity'::date),
      COALESCE(NEW.valido_al,  'infinity'::date),
      '[]'
  )
  ```

  **Motivazione**: `daterange(d, NULL, '[]')` produce `upper_inf=true` (testo: `[d,)`), mentre la STORED con COALESCE produce `upper_inf=false, upper='infinity'::date` (testo: `[d,infinity]`). L'operatore `@>` confronta le rappresentazioni interne: `[d,infinity] @> [d,)` restituisce **false** anche se semanticamente equivalenti. Applicare COALESCE garantisce rappresentazioni identiche e `@>` corretto.
* ⭐ **La regola del periodo (`valido_al` non precede `valido_dal`) ha una sede
  sola, e non si scrive a mano.** La monta l'automazione `DATE_VALIDITA` su ogni
  tabella che porta le due colonne, per la sola presenza delle colonne:
  [automazione DB §4.7](/guide/automazione-db). Serve perché la colonna generata
  si calcola **prima** dei `CHECK`: senza il guard, le date invertite le
  rifiuterebbe il costruttore del `daterange` con una frase tecnica (`22000`), e
  il `CHECK` sulle date non parlerebbe mai. ⛔ Un guard di tabella che ricontrolli
  l'ordine delle due date è una **copia**: si toglie.
* Per tabelle con colonne sorgente diverse (es. `data_inizio`/`data_fine`): colonna STORED con espressione adattata
* Per `TIMESTAMPTZ` usare `tstzrange` con bounds `[)` e colonna STORED adattata

**Naming**:

| Contesto | Nome colonna range |
| --- | --- |
| Colonne `valido_dal`/`valido_al` | `validita` |
| Colonne dominio-specifiche (es. `data_inizio`/`data_fine`) | Nome dominio (es. `periodo_sospensione`, `periodo_calcolo`) |

**Query**:

```sql
-- Containment (data nel range)
WHERE validita @> CURRENT_DATE

-- Overlap (due range si sovrappongono)
WHERE validita && other_range
```

**Vincoli anti-overlap** (due pathway, scegliere in base alla presenza di `WHERE`):

```sql
-- Pathway 1: senza WHERE → temporal UNIQUE PG 18 (preferito, SQL:2011 standard)
-- L'indice GiST generato dal constraint serve anche query WHERE validita @> data
ALTER TABLE schema.tabella
    ADD CONSTRAINT uq_tabella_no_overlap
    UNIQUE (key_col, validita WITHOUT OVERLAPS);

-- Pathway 2: con WHERE → EXCLUDE USING gist parziale (unico tipo che enforça
-- con predicato parziale; il temporal UNIQUE PG18 non supporta WHERE).
-- DEVE essere un ADD CONSTRAINT ... EXCLUDE, NON un CREATE INDEX:
-- un CREATE INDEX ... USING gist (key_col, validita) NON enforça nulla (e' solo
-- una struttura di supporto query). Richiede l'estensione btree_gist.
ALTER TABLE schema.tabella
    ADD CONSTRAINT ex_tabella_no_overlap
    EXCLUDE USING gist (key_col WITH =, validita WITH &&)
    WHERE (attivo IS TRUE);
```

> ⚠️ **Trappola storica (mag 2026).** Lo Step 2b di `piano-miglioramenti-db-pg18`
> ha ricreato 5 di questi vincoli come `CREATE INDEX` invece che `EXCLUDE`,
> perdendo silenziosamente l'enforcement (nome `ex_*` identico). Vedi
> `dev/work-done/2026/refactor-overlap.md`. Un `CREATE INDEX ... USING gist`
> **non enforça mai**: per un anti-overlap serve sempre un `ADD CONSTRAINT ...
> EXCLUDE`.
>
> 💡 **Delega al framework (dalla rev giu 2026).** Gli EXCLUDE parziali sono ora
> gestibili da `dbops.automazione_overlap` valorizzando la colonna
> `where_predicate` (es. `attivo IS TRUE`) — vedi `guide/automazione-db.md §4.3`.
> Lo scrivi a mano (come qui sotto) oppure lo deleghi al framework; in entrambi i
> casi l'oggetto finale è un `EXCLUDE` vero. Migrazione dei vincoli esistenti al
> framework: vedi `dev/work-done/2026/refactor-overlap-v2.md` (Fase 2).

**Entita' con stati annullabili (`UNIQUE WITHOUT OVERLAPS` + `is_abortito`):**

Quando una tabella usa **Pathway 1** e ha stati che transitano a `is_abortito = true`
(es. ANNULLATO), le righe abortite partecipano al constraint di overlap bloccando
nuovi record sulla stessa chiave.

**Nota PG18**: `'empty'::daterange` non e' ammesso come valore nel temporal part di
`UNIQUE WITHOUT OVERLAPS` — ne' in fase di `ADD CONSTRAINT` ne' su INSERT/UPDATE
successivi. Non e' possibile "escludere" righe con un range vuoto.

**Soluzione**: migrare da `UNIQUE WITHOUT OVERLAPS` (Pathway 1) a `EXCLUDE USING gist`
parziale (Pathway 2) con predicato `WHERE (NOT is_abortito_snapshot)`.

1. **Colonna denormalizzata** `is_abortito_snapshot BOOLEAN NOT NULL DEFAULT false`
   — snapshot di `<tabella_stati>.is_abortito` sulla stessa riga (necessaria perche'
   i constraint non possono referenziare altre tabelle).

2. **BEFORE trigger** (fase `_z90_`, evento `INSERT OR UPDATE OF <col_stato>`)
   — mantiene `is_abortito_snapshot` aggiornato. Deve essere BEFORE (non AFTER):
   nelle BEFORE trigger chain PG aggiorna NEW prima di scrivere la riga; un AFTER
   trigger non puo' influenzare il predicato WHERE valutato al momento dell'INSERT.

3. **Swap del constraint**: drop `UNIQUE WITHOUT OVERLAPS`, add `EXCLUDE USING gist`
   con `WHERE (NOT is_abortito_snapshot)`. Richiede `btree_gist` per le colonne
   di uguaglianza non-range. La colonna `validita` originale resta invariata.

```sql
-- Step 1: colonna snapshot + backfill
ALTER TABLE schema.tabella
    ADD COLUMN is_abortito_snapshot BOOLEAN NOT NULL DEFAULT false;
UPDATE schema.tabella t
   SET is_abortito_snapshot = s.is_abortito
  FROM config.stati_doc_<entita> s
 WHERE s.id = t.stato_doc_<entita>_id;

-- Step 2: BEFORE trigger (vedere naming convention trigger)

-- Step 3: swap constraint
ALTER TABLE schema.tabella
    DROP CONSTRAINT uq_tabella_no_overlap;
ALTER TABLE schema.tabella
    ADD CONSTRAINT ex_tabella_no_overlap
    EXCLUDE USING gist (
        key_col_1 WITH =,
        key_col_2 WITH =,
        validita  WITH &&
    )
    WHERE (NOT is_abortito_snapshot);
```

Righe abortite escluse dal predicato `WHERE`: non partecipano al check di overlap.
Il vincolo parziale lo genera il framework: la regola di `dbops.automazione_overlap` della
tabella porta il predicato in `where_predicate` (vedi la pagina della tabella).

> Prima applicazione: `vendite.contratti`, migration `20260521-01..03`.

**Temporal FK** (PG 18, solo se padre ha temporal UNIQUE):

```sql
-- Prerequisito: padre deve avere UNIQUE (id, validita WITHOUT OVERLAPS)
ALTER TABLE schema.figlio
    ADD CONSTRAINT fk_figlio_padre_temporal
    FOREIGN KEY (padre_id, PERIOD validita)
    REFERENCES schema.padre (id, PERIOD validita);
```

Per la gestione automatizzata degli EXCLUDE con WHERE: `dbops.automazione_overlap` e `dbops.fn_apply_automazione_overlap`.

> Riferimento: `docs/it/dev/work-done/2026/piano-miglioramenti-db-pg18.md` per verifica empirica (STORED generated, temporal UNIQUE/FK) e piano di migrazione.
>
> ⚠️ **Non usare quel piano come modello per i vincoli anti-overlap.** Il suo
> Step 2b ha ricreato gli `ex_*_no_overlap` parziali come `CREATE INDEX` (non
> enforçanti) — bug tracciato in `dev/work-done/2026/refactor-overlap.md`. Per
> un vincolo "niente sovrapposizioni" segui **questa** sezione (Pathway 1 senza
> `WHERE`, EXCLUDE parziale esplicito con `WHERE`), non le migration `20260514-*`.

---

### 7c. Ciclo stato + finestra di validita`

Quando una tabella ha **sia** una colonna `stato` (ciclo vita gestionale: es. `DRAFT` / `ATTIVO` / `CESSATO`) **sia** un intervallo `valido_dal`/`valido_al` (o `validita` daterange), valgono queste regole.

**Principio fail-safe: le date comandano, lo stato discrimina operativo da preparazione.**

1. **Applicabilita' operativa = date + whitelist stati operativi**. I lookup di business e i filtri di efficacia usano `attivo = TRUE AND stato IN (<lista_operativi>) AND validita @> data_riferimento`. La lista degli stati operativi e' dichiarata nella doc manuale della tabella. Questa regola vale per le tabelle che hanno stati di **preparazione** (es. `BOZZA`) che condividono volutamente date sovrapposte con stati operativi (es. workflow clone+publish per `listini_versioni`). Per tabelle senza stati di preparazione, lo stato e' solo gestionale e il filtro `stato` puo' essere omesso dai lookup operativi.

   **Whitelist vs blacklist**: preferire l'elenco degli stati operativi (`stato IN ('ATTIVO','CESSATO')`) a `stato != 'DRAFT'`; la whitelist esplicita non include automaticamente futuri stati intermedi.

2. **`stato` = workflow gestionale**. Transizioni governate dall'utente e vincolate da un guard trigger (`trgfn_<tabella>_guard_transizione_stato`, fase `_a10_`, `BEFORE UPDATE OF <col_stato>`). Lo stato serve a UI, audit, reportistica, dashboard — e per distinguere stati di preparazione da stati operativi (punto 1).
3. **Transizione verso lo stato terminale**: la regola del guard puo' includere una **precondizione temporale** (`valido_al IS NOT NULL AND valido_al < CURRENT_DATE`) per evitare incoerenze strutturali (stato "chiuso" con finestra ancora aperta). Stessa regola vale per l'utente (via API/service) e per il job di sync.
4. **Sync stato -> data**: il framework parametrico **`dbops.fn_apply_chiusura_scadenze()`** + job pgAgent unico **`chiusura_scadenze_daily`** (00:05) esegue l'UPDATE massivo `stato = terminale` per le righe scadute (`valido_al < CURRENT_DATE`) su tutte le tabelle configurate. L'UPDATE attraversa il guard trigger e lo soddisfa per costruzione. Vedi sotto "Framework dbops.automazione_chiusura_scadenze".
5. **Niente trigger di sync `valido_al` -> `stato`** e nessuna colonna generata: lo stato **non e'** derivato in tempo reale dalla data (es. l'utente puo' programmare `valido_al` futuro e lo stato resta ATTIVO finche' il job non scatta). La sincronizzazione e' asincrona e "cosmetica".
6. **INSERT**: non vincolare l'INSERT con la matrice transizioni (per permettere seed/import con stati diretti). Il guard scatta solo su UPDATE OF stato.
7. **Semantica `valido_al`**: ultimo giorno **incluso** (convenzione della colonna generata `validita`, §7b: bounds <code>[]</code> canonicalizzati a <code>[)</code>). Esempio: `valido_al = 2026-04-26` → la riga e' operativamente valida fino al 2026-04-26 23:59:59, scade dal 2026-04-27. Conseguenza: la query `valido_al < CURRENT_DATE` chiude **dal giorno successivo** a `valido_al` — schedule 00:05 cattura al primo momento utile dopo il cambio data.

⭐ **Uno stato terminale serve solo se dice qualcosa che la data non dice.** La versione di listino non ne
ha: gli stati sono due, bozza e attivata, e che sia futura, in vigore o finita si legge dalle date
(`vendite.fn_listino_versione_stato_visibile`). Non ha quindi niente da sincronizzare, e non entra nel
framework qui sotto.

⚠️ **`ordine` su un vocabolario di stati ordina la presentazione, non il ciclo di vita.** Non è
garantito monotono né valorizzato, e gli stati di annullo stanno spesso in alto. Uno stato «con un
significato» si legge da una colonna sì/no del vocabolario. Dove una soglia su `ordine` è davvero
la regola, un pgTAP asserisce l'assunzione sul seed e il confronto si rende totale (`COALESCE`),
con l'annullo escluso a parte.

#### Framework `dbops.automazione_chiusura_scadenze` (post 26-04-2026)

La logica di chiusura per scadenza e' centralizzata in un framework parametrico. Aggiungere una nuova tabella al pattern non richiede nuovo codice DB: basta una INSERT seed nella tabella di configurazione.

| Componente | Posizione | Ruolo |
| --- | --- | --- |
| Tabella config | `dbops.automazione_chiusura_scadenze` | Una riga per tabella target (schema, nome, colonna stato, codici attivo/chiuso, etc.) |
| Funzione motore | `dbops.fn_apply_chiusura_scadenze()` | SQL dinamico con pre-check + dispatch VARCHAR/FK + audit + JSONB risultato |
| Job unico | `chiusura_scadenze_daily` (`85_pgagent/`) | Schedule 00:05, esegue la fn |

**Tipologie supportate** (colonna `tipo_stato`):

* **VARCHAR**: `stato` e' colonna varchar diretta + CHECK constraint. Oggi nessuna testata configurata la usa.
* **FK**: `stato` e' FK a tabella catalogo, codici espressi come `codice_interno` (immutabile per `lock_columns`). Esempi `vendite.contratti.stato_doc_contratto_id` -> `config.stati_doc_contratti` e `vendite.preventivi.stato_doc_preventivo_id` -> `config.stati_doc_preventivi`.

**Esempio righe seed** (`80_data/sql/dbops/automazione_chiusura_scadenze.csv`):

```csv
schema_tabella,nome_tabella,col_stato,tipo_stato,stato_attivo_codice,stato_chiuso_codice,fk_lookup_schema,fk_lookup_table,verbo_chiusura
vendite,contratti,stato_doc_contratto_id,FK,ATTIVO,CESSATO,config,stati_doc_contratti,vendite.fn_cessa_contratti_scaduti
vendite,preventivi,stato_doc_preventivo_id,FK,EMESSO,SCADUTO,config,stati_doc_preventivi,vendite.fn_chiudi_preventivi_scaduti
```

#### Componenti tabella-specifici (NON generalizzati nel framework)

Restano sotto la responsabilita' del dominio:

* Trigger guard transizione (matrice transizioni ammesse, codici stato, messaggi errore tipati)
* Codice errore dedicato in `config.messaggi_errore` (es. `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA`, `E_CONTRATTO_STATO_TRANSIZIONE_INVALIDA`)
* Documentazione manuale della tabella

La generalizzazione del guard transizione e' rinviata: serviranno almeno tre casi reali con strutture transizione affini per giustificare l'astrazione (manifesto sviluppo concentrico §7).

**Casi gia' applicati**:

* `vendite.contratti` (FK, ciclo `DRAFT -> ATTIVO -> CESSATO`)
* `vendite.preventivi` (FK, `EMESSO -> SCADUTO` con `col_valido_al = validita_al`, dal 2026-10-31,
  brief-db-scadenza-preventivi): la colonna della data si chiama come la testata la chiama

⭐ **Una testata sotto la porta del modello del documento** (il contratto e la versione di listino) non si
chiude con l'`UPDATE` dinamico, che la porta rifiuterebbe: il framework chiama il **verbo di chiusura**
dichiarato nella colonna `verbo_chiusura` del registro, che scrive lo stato dalla scrittura comune. Una testata
sotto la porta senza verbo di chiusura e' una configurazione non valida
(`E_AUTOMAZIONE_CHIUSURA_CONFIG_INVALIDA`). La regola del modello sta nella
[guida del modello del documento](/guide/modello-documento-di-vendita), §5.

**Riferimento**: `docs/it/dev/work-done/2026/automazione-chiusure-scadenze.md`.

---

### 7d. ⛔ Una colonna `numeric` nasce col CHECK «finito»

Il tipo `numeric` ammette `'NaN'` (con o senza scala) e `'Infinity'`/`'-Infinity'`
(solo senza scala). Nessuno dei tre è una quantità, un prezzo o un importo, e il
`NaN` contagia: una somma che lo incontra vale `NaN`, e `NaN` è maggiore di ogni
numero, quindi passa i CHECK di segno (`>= 0`) e risponde «sì» a ogni confronto
con una soglia. Per questo **ogni** colonna `numeric` porta il suo CHECK, sempre
nella stessa forma:

```sql
ADD COLUMN importo numeric(18,6)
    CONSTRAINT chk_<tabella>_importo_finito
    CHECK (importo > '-Infinity'::numeric AND importo < 'Infinity'::numeric)
```

* Il predicato è falso su `NaN`, `Infinity` e `-Infinity`; il `NULL` passa, come in
  ogni CHECK. Il nome `chk_<tabella>_<colonna>_finito`, abbreviato con la sigla di
  casa della tabella quando supera i 63 caratteri (`chk_oce_comp_…`).
* È un CHECK e non un guard: chi scrive un `NaN` è un chiamante rotto, non una
  persona da un form.
* Lo presidia `db/pgtap/dbops/test-numerici-finiti-v1.sql`, che confronta la
  **forma esatta** su ogni colonna `numeric` (`storico` escluso): una colonna nuova
  senza CHECK lo rende rosso.

**Un importo che passa da una tabella a un'altra si calcola alla scala del destino.** Se la
colonna d'origine ha più decimali, l'`INSERT` arrotonda in silenzio, e una frazione può diventare
zero o superare l'origine. L'arrotondamento si scrive esplicito (`round`/`trunc` alla scala del
destino); una variabile `%TYPE` si ancora alla colonna di cui il calcolo deve avere la scala.

Brief: `brief-db-valore-numerico-non-finito-nei-documenti` (§5.2).

### 7e. ⛔ `character(n)` non si usa

`character(n)` è un testo a lunghezza **fissa**: un valore più corto viene
riempito di spazi fino a `n`, e chi lo legge riceve gli spazi. `PZ` in un
`character(10)` si legge `'PZ        '`, e il drawer dei comuni mostrava
«Potenza (PZ        )». Ogni lettore nuovo deve ricordarsi di toglierli, e
chi se ne dimentica li mostra all'utente o li scrive in un documento.

| Il valore | Il tipo |
| --- | --- |
| testo di lunghezza variabile (descrizioni, codici liberi) | `varchar(n)` o `text` |
| codice a lunghezza fissa (una sigla, un codice ISO) | `varchar(n)` **con un `CHECK` sulla forma**: è il vincolo, non il tipo, a dire quanti caratteri |
| firma o `RETURNS` di una funzione | mai `character`: senza lunghezza vale `character(1)`, e `RETURN QUERY` rifiuta un `varchar` dove la firma dice `bpchar` (a runtime, non al `CREATE`) |

* Un `%TYPE` in firma su una colonna `character(n)` porta `bpchar` nella firma.
  Quando la colonna si converte, le funzioni che la ancorano **vanno
  ricreate**: il `%TYPE` è risolto al `CREATE` e non si riaggancia.
* La conversione si fa sul posto: `ALTER COLUMN x TYPE varchar(n) USING
  btrim(x)` (stessa `n`, nessun valore si tronca), dopo aver droppato le viste
  che leggono la colonna; le ricrea un changeSet `20_code` nella stessa corsa.
* Lo presidia `db/pgtap/dbops/test-character-n-v1.sql`: una colonna o una
  funzione `bpchar` nuova lo rende rosso. Le colonne a lunghezza **esatta**
  ereditate (ISO 3166, ISO 4217, flag a un carattere) stanno in un **registro
  dichiarato** che può solo calare: lì il padding non nasce, ma la regola
  della firma vale lo stesso.

Brief: `brief-db-character-n-spazi-di-riempimento`.

### 7f. ⛔ `NOT NULL`, `CHECK` e `regclass`: tre regole sulle colonne

* **Un `NOT NULL` si mette dove il dato si può fornire, non dove il difetto si vede.** Se la
  colonna è scritta per copia da un'altra che ammette il `NULL`, il vincolo sposta la rottura su
  chi copia, con un `23502` che non è un rifiuto di dominio. Prima si chiude il `NULL` dal capo, a
  monte; nel frattempo il caso si rifiuta nella `fn_check_*` da cui il documento esce, e la
  finestra che resta (la bozza) si dichiara.
* **Un `CHECK` che vale `NULL` passa.** PostgreSQL rifiuta la riga solo se l'espressione è falsa:
  `jsonb_typeof(meta -> 'k') = 'boolean'` non rifiuta la chiave mancante, perché col dato assente
  il confronto è `NULL`. La presenza si scrive in una forma che dà `FALSE`
  (`jsonb_exists(meta, 'k') AND …`, `col IS NOT NULL AND …`, `(…) IS TRUE`), e il pgTAP del
  vincolo costruisce il caso della chiave mancante o della colonna a `NULL`.
* **`regclass` non si usa come tipo di colonna.** Memorizza l'OID: una rinomina non lo tocca, un
  `DROP TABLE` lascia la riga con un numero al posto del nome, e in un CSV di seed l'OID dipende
  dalla macchina. La colonna è `text` con un `CHECK` di forma `schema.tabella`; che il nome punti
  a una tabella viva lo asserisce un pgTAP (`to_regclass(col) IS NOT NULL`, come in
  `db/pgtap/script/test-giornale-registri-catalogo-v1.sql`).

---

## 8. Indici

Gli indici rappresentano uno strumento fondamentale per garantire performance, scalabilità e prevedibilità delle query in Zero ERP.
Devono essere progettati secondo regole uniformi, evitando proliferazioni inutili e mantenendo coerenza con i pattern applicativi.

---

### 8.1 Naming

**Convenzione generale:**

```
ix_<table>_<column>
```

Esempi:

* `ix_contatti_soggetto`
* `ix_soggetti_codice`

Per indici specializzati:

| Tipologia      | Naming                             |
| -------------- | ---------------------------------- |
| pg_trgm        | `ix_<table>_<column>_trgm`         |
| FTS (tsvector) | `ix_<table>_<column>_fts`          |
| Parziale       | `ix_<table>_<column>_<condizione>` |

Se l’indice è applicato a una colonna normalizzata, è consigliato esplicitarlo nel nome:

```
ix_soggetti_ragione_sociale_norm_trgm
```

---

### 8.2 Tipologie

| Tipo   | Uso consigliato                     |
| ------ | ----------------------------------- |
| B-Tree | Default per =, ORDER BY, range, FK  |
| GIN    | JSONB, FTS, pg_trgm                 |
| GiST   | Geometrie, casi particolari pg_trgm |
| BRIN   | Tabelle molto grandi e append-only  |

⚠️ Non sostituire mai il B-Tree con GIN/GiST: sono complementari, non alternativi.

**Un filtro a prefisso vuole un indice `text_pattern_ops`.** Il database ha collation
`it_IT.UTF-8`: un btree ordinario non serve `col LIKE 'x%'`. Un filtro a prefisso dichiarato vuole
un indice `text_pattern_ops` (o `varchar_pattern_ops`) sulla colonna, che serve `=` e `LIKE 'x%'`
ma mai `ILIKE`. ⛔ `_` e `%` sono jolly: su una colonna di nomi con underscore (`function_name`,
`codice_interno`) il prefisso fisso si ferma al primo `_` e la lettura torna a tutta la tabella.
Chi chiama **protegge** il prefisso con l'escape (`fn\_get\_lotto%`), che è anche l'unica forma
corretta. Il pgTAP di forma fissa la classe di operatori leggendola da `pg_index.indclass`. Sotto
una policy vale §8.5-bis: lì il `LIKE` non entra nell'indice nemmeno così.

---

### 8.3 Policy di Ricerca Testuale (pg_trgm e FTS)

Questa policy definisce quando e come usare indici per ricerca testuale e fuzzy in Zero ERP.

#### 8.3.1 Quando usare pg_trgm (GIN)

Utilizzare **GIN + gin_trgm_ops** per colonne che:

* sono ricercate con `ILIKE '%...%'`
* supportano ricerche parziali e refusi
* sono usate come campo principale di ricerca utente

Esempi tipici:

* `anagrafiche.soggetti.ragione_sociale_normalizzata`
* `config.stradario_generale.indirizzo_normalizzato`
* denominazioni, titoli brevi, riferimenti descrittivi

Indice standard:

```
CREATE INDEX ix_<table>_<column>_trgm
ON <schema>.<table>
USING gin (<column> gin_trgm_ops);
```

#### 8.3.2 Quando NON usare pg_trgm

Non usare pg_trgm su:

* identificativi strutturati: P.IVA, CF, POD/PDR
* codici documento
* campi tecnici o enumerativi

Per questi casi preferire:

* B-Tree
* UNIQUE

#### 8.3.3 Colonne normalizzate

Gli indici pg_trgm devono preferibilmente essere applicati su colonne **normalizzate**:

* lowercase
* spazi singoli
* punteggiatura rimossa

Esempio naming:

```
ragione_sociale_normalizzata
indirizzo_normalizzato
```

Questo garantisce:

* maggiore qualità dei risultati
* stabilità delle query
* maggiore riutilizzo dell’indice

---

#### 8.3.4 Full Text Search (FTS)

Utilizzare FTS solo per:

* testo libero
* descrizioni lunghe
* note, commenti, pratiche

Pattern consigliato:

* colonna `tsvector` dedicata
* indice GIN

```
descrizione_fts tsvector

CREATE INDEX ix_<table>_descrizione_fts
ON <schema>.<table>
USING gin (descrizione_fts);
```

⚠️ Non usare FTS per:

* codici
* filtri di business
* dati strutturati

---

#### 8.3.5 GIN vs GiST per pg_trgm

Scelta consigliata:

| Motivo                         | Scelta                        |
| ------------------------------ | ----------------------------- |
| Ricerca contains/fuzzy         | GIN                           |
| Massime performance in lettura | GIN                           |
| Minore spazio / meno write     | GiST (valutare con benchmark) |

👉 In Zero ERP la scelta predefinita è **GIN**.

---

#### 8.3.6 Parametri GIN

I parametri vanno impostati solo se motivati:

| Parametro              | Quando usarlo                  |
| ---------------------- | ------------------------------ |
| fastupdate             | Tabelle molto scritte          |
| gin_pending_list_limit | Bulk insert o flussi intensivi |

In assenza di esigenze specifiche, usare i default.

---

#### 8.3.7 Regole UI / Servizi

Per rendere efficaci gli indici pg_trgm:

* imporre minimo 3 caratteri per la ricerca fuzzy
* per query < 3 caratteri usare:

  * prefissi (B-tree)
  * suggerimenti

---

### 8.4 Indici Parziali

Usare indici parziali per:

* logica di default
* flag booleani
* **foreign key nullabili**

Esempio:

```
CREATE UNIQUE INDEX ix_contatti_default
ON contatti(soggetto_id)
WHERE is_default;
```

**Su una FK nullabile, `WHERE <colonna> IS NOT NULL` è preferibile all'indice totale.** Il controllo di integrità referenziale esegue `WHERE fkcol = $1` con `$1` mai nullo — una riga con FK nulla non ha padre da verificare — e la condizione `fkcol = $1` implica `fkcol IS NOT NULL`: il planner lo dimostra e usa l'indice parziale senza problemi. Che è più piccolo, perché non indicizza righe che nessuno cercherà mai.

`dbops.vw_fk_senza_indice` riconosce questo caso e considera la FK coperta. **Ogni altro predicato no**: un indice con, per dire, `WHERE stato = 'ATTIVO'` non copre la FK, perché il controllo referenziale deve poter trovare qualsiasi riga figlia, non solo quelle attive.

**Un `UNIQUE` che non porta `attivo` nel predicato conta anche le righe spente.** Spegnere una riga la toglie a chi legge, non libera la chiave. Prima di «disattivo e ricreo», in una bonifica o in una fixture, si legge il predicato dell'indice. Aggiungere `WHERE attivo` all'indice è una decisione di dominio (ammette più righe storiche per la stessa chiave), non una riparazione.

---

### 8.4-bis ⛔ Indici UNIQUE con colonne nullable

Per lo standard SQL un `NULL` non è uguale a un altro `NULL`, e un indice `UNIQUE` di default **non impedisce due righe con gli stessi campi a `NULL`**. Quando una colonna opzionale concorre all'**identità** della riga (un indirizzo fisico, l'ambito di un parametro, una chiave di raggruppamento), le righe che dovevano essere una convivono in silenzio, senza nessun errore.

**La domanda la decide il modello, non i dati**: se la colonna è nullable e fa parte dell'identità, il `NULL` è un valore della chiave, anche quando oggi non ce n'è nemmeno uno.

| Il campo… | Regola |
| --- | --- |
| è facoltativo e **non definisce l'identità** | resta fuori dall'indice `UNIQUE` |
| è facoltativo e **definisce l'identità** | entra nell'indice, e l'indice si dichiara `NULLS NOT DISTINCT` |
| è sempre valorizzato | si dichiara `NOT NULL` ed entra normalmente nell'indice |

**Le due forme.** ⭐ Un indice nuovo si scrive `NULLS NOT DISTINCT`: due `NULL` nella stessa colonna collidono, l'indice resta sulle colonne nude, lo usano le query normali e un `ON CONFLICT (col_a, col_b)`, e vale per qualsiasi tipo. Alcuni indici più vecchi usano la forma storica `COALESCE(col, '')` su espressione, che ha tre limiti: equipara il `NULL` alla sentinella (un `''` scritto davvero collide col `NULL`); la sentinella dipende dal tipo (`''` non vale per un `integer`, e una colonna lasciata fuori dal `COALESCE` resta scoperta); la query o l'`ON CONFLICT` devono ripetere la stessa espressione per servirsi dell'indice.

**Lo specchio nel lookup.** La stessa trappola ha un gemello opposto: nel `WHERE` di un «trova o crea» `col = param` **non combacia mai** quando entrambi sono `NULL`, e si crea un duplicato a ogni giro. Il confronto si scrive `col IS NOT DISTINCT FROM param`.

**I punti in cui la chiave è scritta**, e la regola va applicata a tutti:

* l'indice `UNIQUE`;
* il `WHERE` del lookup (e la ri-lettura dopo un `unique_violation`);
* l'eventuale `ON CONFLICT`;
* l'hash di un `pg_advisory_xact_lock`, se la chiave serializza le scritture.

⚠️ **Il lookup confronta i valori come sono SALVATI.** Se un trigger normalizza le colonne della chiave (maiuscolo, `BTRIM`, prefissi), il lookup deve confrontare con i parametri **passati per la stessa normalizzazione**, non con quelli grezzi. Altrimenti il lookup manca la riga esistente, l'`INSERT` normalizzato urta l'indice, e la ri-lettura dopo il `unique_violation` manca di nuovo: il «trova o crea» restituisce `NULL`.

⚠️ Quando un brief dice «l'unicità è sull'insieme», si legge la definizione dell'indice nella doc auto-generata (o `pg_index.indnullsnotdistinct`) prima di crederci, e il pgTAP che presidia il vincolo asserisce la **clausola** e il caso col `NULL`, non solo il nome dell'indice.

---

### 8.5 Case-Insensitive

Evitare indici su `upper()` o `lower()` se non motivati.
Preferire:

* colonne normalizzate
* predicati compatibili con la forma dell’indice

⭐ Per i **codici dell'operatore** la colonna normalizzata c'è già: ogni colonna `codice` dell'ambito
si salva in maiuscolo dall'automazione CODICE_MAIUSCOLO, tranne le eccezioni dichiarate
([Framework di automazione DB §4.8](/guide/automazione-db)). Un «trova per codice» confronta
quindi l'input passato per `script.fn_codice_normalizzato(…)`, non quello grezzo (§8.4-bis, «il
lookup confronta i valori come sono salvati»). ⛔ La formula non si ricopia: la sede è la funzione,
e la presidia `script/test-fn-codice-normalizzato-v1`.

⚠️ In maiuscolo un codice può allungarsi (`ß` → `SS`). Per questo:

* chi **cerca** mette la funzione nel `WHERE`, senza passare da una variabile
  `<colonna>%TYPE`: su `varchar(n)` l'assegnazione darebbe 22001 dove la risposta giusta è «non
  trovato»;
* chi **scrive** passa il codice com'è e lascia normalizzare il trigger, che rifiuta con
  `E_CODICE_TROPPO_LUNGO_IN_MAIUSCOLO` invece del 22001 della colonna.

Un indice su `upper(codice)` accanto a una colonna normalizzata è un doppione: l'ultimo,
`catalogo.ix_uom_tipi_codice_upper`, è ritirato il 2026-11-04 (`20261104-44`).

---

### 8.5-bis ⛔ Sotto una policy RLS entra nell'indice solo una clausola leakproof

Vale per **ogni** tabella con `ROW LEVEL SECURITY`, cioè per quasi tutto
`vendite` e `anagrafiche`. Il planner mette in un `Index Cond` solo le clausole
di cui si fida — quelle i cui operatori e funzioni sono dichiarati `leakproof`
in `pg_proc` — perché una clausola valutata **prima** della policy potrebbe far
trapelare, da un errore o da un tempo, righe che l'operatore non deve vedere.
Tutto il resto viene valutato **dopo** la policy, come `Filter`: la lettura è la
tabella intera, con la policy pagata riga per riga.

| Clausola | Sotto una policy |
| --- | --- |
| `col = x`, `col = ANY(arr)`, `col < x` (operatori del btree) | ✅ `Index Cond` |
| `col ~>=~ lo AND col ~<~ hi` (operatori del pattern, a byte) | ✅ `Index Cond` — con `lo`/`hi` **variabili già calcolate** |
| `col LIKE 'k%'` — anche a costante | ⛔ mai (`textlike` non è leakproof); senza policy il planner lo riscrive nel range e usa l'indice, quindi **la prova da owner mente** |
| `col ~<~ (k \|\| '$')` con `k` colonna di un'altra tabella | ⛔ la concatenazione è leaky: la clausola non sale |
| `OR` con dentro una funzione leaky | ⛔ spegne i percorsi indicizzati parametrizzati per intero |
| `f(col) = x` su un indice di espressione con `f` leaky (`split_part`, `lower`…) | ⛔ |

⭐ Il prefisso, quindi, si scrive **come lo scriverebbe il planner** —
`col ~>=~ 'k#' AND col ~<~ 'k$'` (`$` è il byte dopo `#`) — con i bordi in una
CTE `MATERIALIZED` (o sul parametro della funzione), e l'indice in
`text_pattern_ops` / `varchar_pattern_ops` (§8.3, la collation `it_IT` non
conosce `~>=~`). Precedente e prova come app: `vendite.fn_af_merce_per_riga` e
`script.fn_get_stato_push_segment` (2026-09-21, D14 giro 4).

⚠️ La prova va fatta **come applicazione** (`zeroerp_app`), non da owner — e si
può fare senza applicare nulla: una `TEMP TABLE` con `FORCE ROW LEVEL SECURITY`
e una policy che chiama una funzione plpgsql riproduce esattamente il criterio
del planner.

⛔ **Rev 2026-10-10 — il range da solo NON regge il piano generico.** Fino a oggi
questo paragrafo diceva che «nella forma reale la plancache tiene i piani
custom». Misurato: dentro una funzione plpgsql che chiama la forma con un
**parametro** (la capability del DDT → la diagnosi → `fn_partite_merce` →
`fn_af_merce_per_riga`), la plancache sceglie il **generico**, e lì il range con
bordi non noti è stimato al default (~11 % della tabella per chiave): la
scansione intera, con la policy su ogni riga, vince. Uguaglianza 3 ms in
`Index Cond`, range 31 ms in scansione (dbdev come app, 2 chiavi). E la stima
è proporzionale alla tabella: in bilico a qualunque volume.
⭐ **La forma che regge**: una colonna con la **base** della chiave (generata
`STORED`, indicizzata) e un'**uguaglianza** su di essa come condizione
d'ingresso, con il range tenuto come filtro residuo — `texteq` è leakproof e la
stima viene dalle statistiche della colonna. Un indice su espressione no:
`split_part`, `left`, `lower` non sono leakproof. Caso:
`vendite.commesse_attivita.segment_base` (`20261010-80…-82`,
`brief-db-segment-base-commesse-attivita`).

⚠️ Una funzione che riceve **un insieme di chiavi** lo normalizza prima di usarlo nel join (la
base della chiave, con `DISTINCT`): due chiavi che cadono sulla stessa base raddoppiano le righe,
e quindi le somme, senza errore.

---

### 8.6 Gestione Indici Ridondanti

Un indice di troppo non costa solo spazio: costa una scrittura in più a ogni `INSERT`, `UPDATE` e `DELETE` sulla tabella, e lavoro di manutenzione che non ripaga mai. Va tolto.

La ridondanza si presenta in **due forme**, e ciascuna ha la sua vista.

#### 1. Duplicati esatti — `dbops.vw_duplicate_indexes`

```sql
SELECT schema_name, table_name, indice_da_tenere, indici_da_droppare
FROM dbops.vw_duplicate_indexes;
```

Raggruppa per **firma normalizzata**: la definizione dell'indice privata del nome, dei parametri di storage e del tablespace. Resta tutto ciò che determina quali query l'indice sa servire — metodo, colonne ed espressioni, classe di operatori, collation, `ASC`/`DESC`, `NULLS FIRST`/`LAST`, `NULLS NOT DISTINCT`, `INCLUDE`, predicato. Due indici nello stesso gruppo sono intercambiabili per definizione.

Il flag `UNIQUE` **non** entra nella chiave di raggruppamento, ma nell'ordinamento: un btree non-unique identico a un UNIQUE è ridondante al 100%, e deve restare visibile. `indice_da_tenere` è sempre l'UNIQUE, se c'è.

#### 2. Ridondanti per prefisso — `dbops.vw_indici_ridondanti_prefisso`

```sql
SELECT indice_ridondante, coperto_da, origine, idx_scan, peso
FROM dbops.vw_indici_ridondanti_prefisso;
```

Un btree su `(a)` è inutile se ne esiste uno su `(a, b)`: PostgreSQL usa già il secondo per ogni ricerca su `a`, controllo referenziale delle FK compreso. Non è un _duplicato_ — le colonne differiscono — quindi `vw_duplicate_indexes` non lo vedrà mai, per quanto la si affini. Servono entrambe le viste.

Il confronto pretende identici opclass, collation, ordinamento **e predicato**; sono esclusi da candidato PK, UNIQUE, `REPLICA IDENTITY` e indici a supporto di un constraint, perché la vista suggerisce `DROP` e non si suggerisce mai di rimuovere ciò che impone integrità.

**La colonna che decide l'azione è `origine`:**

| `origine` | Come si rimuove |
| --- | --- |
| `AUTOMAZIONE_FK` | la riga di `dbops.fk_index_policy` che nomina quell'indice passa a `SENZA_INDICE` nel CSV della politica, e lo toglie `apply_fk_index_policy()`. Un `DROP` secco di un indice `CON_INDICE` verrebbe annullato al primo `migrate` |
| `MANUALE` | `DROP INDEX` in un changeSet dedicato |

> ⚠️ Due indici sulla stessa colonna **non** sono ridondanti se differiscono per metodo (un GIN `trgm` e un btree servono query diverse) o per predicato (due UNIQUE parziali disgiunte convivono legittimamente). Le due viste tengono conto di entrambi: se una coppia compare, è ridondante davvero.

#### Un `idx_scan` alto non è una controindicazione

Il planner sceglie l'indice più stretto quando ci sono entrambi, perché costa meno pagine: è proprio per questo che le letture stanno lì. Tolto il più stretto, le stesse query passano sul più largo. Prima di decidere, confrontare le dimensioni dei due:

```sql
SELECT v.indice_ridondante, v.idx_scan, v.peso AS peso_stretto,
       pg_size_pretty(pg_relation_size(
         (v.schema_name || '.' || quote_ident(v.coperto_da))::regclass)) AS peso_largo
FROM dbops.vw_indici_ridondanti_prefisso v
WHERE v.idx_scan > 50;
```

Se i due pesano uguale, il più stretto non porta alcun vantaggio di cache e si toglie senza pensarci. Se il coprente è molto più grande **e** la tabella è grande davvero, il caso va misurato: un indice stretto che sopravvive accanto a uno largo è legittimo, ma va motivato con numeri, non con il sospetto.

---

### 8.7 Automazione Indici FK

Gli indici sulle FK sono gestiti tramite una politica centralizzata, `dbops.fk_index_policy`: una riga per FK, con una **decisione**.

| `decisione` | Chi la scrive | Che cosa fa `apply_fk_index_policy()` |
| --- | --- | --- |
| `DA_DECIDERE` | la scoperta, `fn_populate_fk_index_policy()`; è il default | niente |
| `CON_INDICE` | solo il seed | crea l'indice, se la FK è ancora scoperta |
| `SENZA_INDICE` | solo il seed | toglie l'indice `indice_nome`, se non regge un vincolo |

La scoperta e l'apply girano a ogni migrate, con due changeSet `runAlways` in `90_end`, e nel job settimanale. Il perimetro è per **schema**: la politica governa le FK degli schemi che compaiono in `dbops.automation_scope`, qualunque sia il filtro per tabella (`dbops.fn_indici_schema_nell_ambito`).

Le viste di supporto:

```sql
-- Il fatto: le FK prive di copertura, con la loro decisione
SELECT * FROM dbops.vw_fk_senza_indice;

-- Il presidio: le FK da decidere, le CON_INDICE non applicate, le righe fuori ambito
SELECT * FROM dbops.vw_fk_da_decidere;
```

#### La decisione sta nel seed

La scoperta registra le FK nuove come `DA_DECIDERE`, e non decide niente: finché la riga resta così, l'automazione non crea e non toglie nessun indice, e la FK compare nel presidio. **La decisione la scrive solo il seed**: il CSV `80_data/sql/dbops/fk_index_policy.csv`, uno per tutta la tabella, letto da un solo mirror `loadUpdateData` (§11.2). Una decisione nuova o cambiata si scrive lì, col perché nella colonna `motivo`; mai come SQL inline, mai con un secondo CSV.

Una FK coperta dall'indice nato nel changeSet della sua tabella non ha bisogno di una riga: la politica governa gli indici che crea lei.

#### Quando una FK si considera coperta

Non serve un indice dedicato. La FK è coperta se le sue colonne coincidono, **come insieme**, con le prime N colonne chiave di un btree valido — cioè per **prefisso**: un indice su `(contratto_id, riga_nr)` copre la FK su `contratto_id`, perché il controllo referenziale cerca `WHERE fkcol = $1` e quel btree lo serve.

Il predicato dell'indice dev'essere assente, oppure una congiunzione di soli `<colonna della FK> IS NOT NULL` — vedi §8.4.

> Pretendere l'uguaglianza esatta dell'elenco di colonne porta a registrare come scoperte FK già servite da una UNIQUE più larga, e a piantarci sopra un indice gemello: è l'origine di buona parte degli indici ridondanti censiti.

#### Mai a mano

Gli indici governati dalla politica **non si creano e non si droppano con un `CREATE`/`DROP` scritto a mano**: si agisce sulla decisione e ci pensa `apply_fk_index_policy()`. Un `DROP` di un indice `CON_INDICE` verrebbe annullato al primo `migrate` successivo, perché la procedura gira `runAlways` in `90_end`.

**Un indice FK nato col `CREATE TABLE` tiene il suo nome, e non è della politica.** Dove il changeSet d'origine della tabella aveva già messo un indice sulla colonna FK, la politica non ne crea uno suo: su un database costruito da zero gli indici FK di una tabella possono quindi chiamarsi diversamente che altrove. Quando si rinomina una tabella (§2), l'elenco dei suoi indici si legge su un database ricostruito dai changelog. Un nome storico si toglie con `DROP INDEX IF EXISTS` (è un indice **non** governato: la politica ricopre la FK col suo nome nella stessa passata), non con una `RENAME` verso il nome di policy, che collide dove quel nome esiste già. Il pgTAP «nessun oggetto porta il nome vecchio» cerca anche l'abbreviazione storica.

#### Le due guardie di `apply_fk_index_policy()`

1. **Con `CON_INDICE` crea solo se la FK figura ancora in `vw_fk_senza_indice`.** Una FK già servita da una UNIQUE più larga, o da un parziale `IS NOT NULL`, non riceve un indice dedicato. Un `CON_INDICE` scritto per errore non può quindi rigenerare ridondanze già bonificate.
2. **Con `SENZA_INDICE` rifiuta il `DROP`**, con `RAISE WARNING`, se `indice_nome` è un UNIQUE, una PK, un indice a supporto di un constraint o la `REPLICA IDENTITY`. Una decisione non deve poter togliere un vincolo di integrità.

Warning e non eccezione: la procedura gira a ogni `migrate` e nel job settimanale, e un errore bloccherebbe la pipeline. A fine ciclo emette un `RAISE NOTICE` con creati / saltati / droppati / rifiutati / da decidere / fuori ambito.

#### Il `dll_command` deve nominare l'indice che esiste

Il nome dell'indice, `indice_nome`, è una colonna generata dal `dll_command`, con la stessa grammatica del CHECK di forma: la procedura e `vw_indici_ridondanti_prefisso` lo confrontano per uguaglianza. Una riga `SENZA_INDICE` deve quindi nominare il **nome reale** dell'indice da togliere, altrimenti il `DROP` non trova niente. E col nome canonico toglie anche l'indice con quel nome nato nel changeSet della tabella: la seconda guardia lo ferma solo se l'indice regge un vincolo.

Il `dll_command` si scrive su **ogni** riga, qualunque sia la decisione: il CHECK di forma rifiuta una cella vuota, e l'errore si vede solo al migrate, non scrivendo il CSV. Il CHECK descrive il comando **intero**, uno solo: `CREATE INDEX IF NOT EXISTS <nome> ON <schema>.<tabella>(<colonne>)[ WHERE <colonna> IS NOT NULL];`. Un'espressione, un altro predicato o un secondo comando non entrano, perché il proprietario lo esegue com'è.

---

## 9. Transaction ID Centralizzato

Per garantire **coerenza transazionale** fra tutte le tabelle che registrano modifiche, ogni entità deve avere la colonna `tx_id UUID` che accetta anche valori nulli:

* **Trigger (opzione DB)**: il trigger `trg_{table}_gen_tx_id_ins_upd` (nome di default del modulo `TX_ID`, montato da [dbops.fn_run_automations_tx_id](/dbzero/dbops/funzioni/fn_run_automations_tx_id) su ogni tabella con la colonna `tx_id`) esegue la function `dbops.trgfn_tx_id_managed()` per generare o recuperare il `tx_id` di sessione.
* **Function (opzione backend)**: invocare `dbops.fn_get_or_create_session_tx_id()` prima delle operazioni e passare il `tx_id` in tutti gli `INSERT/UPDATE`.

Per maggiori dettagli e implementazione, consulta la guida **(è fondamentale la consultazione)**:
**[Guida Tecnica – Implementazione di un Unico Transaction ID](/guide/tx_id_implementation_guide)**

---

## 10. Row Level Security (RLS)

> **Scheda tecnica PostgreSQL**: [row-level-security](/postgresql/row-level-security) — sintassi,
> troubleshooting, performance, interazione con viste e funzioni `SECURITY DEFINER`.

Le policy RLS sono il meccanismo nativo PostgreSQL per filtrare **quali righe** un utente vede
o puo' modificare. In ZeroErp sono lo strumento **di difesa in profondita'** sullo scope dati
multi-utente (operatori, clienti portale, fornitori portale, shop customer).

### 10.1 Quando usarla

Abilitare RLS **solo** su tabelle con scope multi-soggetto, ovvero tabelle le cui righe
appartengono a piu' entita' distinte che non devono vedersi tra loro:

* **Multi-tenant / multi-emittente**: tabelle con `emittente_soggetto_ruolo_id` o simili,
  dove un operatore e' limitato dalla whitelist `config.user_emittenti_fiscali`.
* **Multi-cliente**: tabelle operazionali (conti, fatture, scadenze, ordini) dove la
  veste `CLIENTE` vede solo i conti del suo cliente **con l'azienda della veste**: la
  veste del cliente è per azienda, e da quella su A non si vedono i conti su B.
  L'area clienti è una porta sola: il canale da cui è nato il dato (portale o shop)
  non cambia chi lo vede.
* **Multi-fornitore**: ordini ricevuti, DDT del fornitore (veste `FORNITORE_PORTALE`).

**Non** abilitare RLS su:

* Tabelle di configurazione lette da tutti (parametri, lookup, enum).
* Tabelle di sola scrittura tecnica (`dbops.*`, log). ⚠️ **Lo `storico` NON è più
  un'eccezione** (dall'11-09-2026): la shadow di una madre protetta porta
  l'emittente congelato alla scrittura (`scope_emittente_fiscale_id`) e una policy
  `FOR SELECT` generata da `dbops.fn_storico_arma_scope` secondo la mappa
  `dbops.storico_scope_policy` — *la storia di una riga protetta è la stessa
  informazione della riga*. Non si scrive a mano: la genera il framework. Guida
  [Storicizzazione delle tabelle](/guide/storicizzazione-tabelle), sezione *Di chi è
  una versione*.
* Tabelle che non hanno una relazione diretta e verificabile con l'utente corrente.

Se una tabella non ha uno scope evidente, probabilmente **non va messa in RLS**: aggiungere
policy "preventive" genera falsa sicurezza e costo di manutenzione.

### 10.2 Naming policy

```
rls_<tabella>_<nome_scope>
```

Esempi:

* `rls_fatture_ba_ownership` — cliente portale vede solo fatture dei propri billing account
* `rls_ordini_fornitore_ownership` — fornitore vede solo ordini a lui destinati
* `rls_fatture_ef_whitelist` — operatore vede solo emittenti della propria whitelist
* `rls_ordini_shop_self_ownership` — shop customer vede solo ordini propri

**Regole**:

* Una tabella puo' avere **piu'** policy concorrenti (una per scope). PostgreSQL le combina in
  OR per evento `SELECT/UPDATE/DELETE` (piu' permissivo vince).
* **Un predicato solo per leggere e scrivere**: una policy `FOR ALL`, con `USING` e
  `WITH CHECK` entrambi espliciti (§10.6). È il caso dello scope emittente degli
  operatori (`rls_<tabella>_ef_whitelist`). Con la RLS attiva, una veste che scrive su
  una tabella che ha solo policy `FOR SELECT` si vede rifiutare ogni `INSERT`/`UPDATE`.
* **Predicati diversi** fra lettura e scrittura: policy distinte, una per comando
  (`FOR SELECT`, `FOR INSERT`, `FOR UPDATE`, `FOR DELETE`). ⛔ Non si scrive una
  `FOR ALL` con il predicato della lettura, aspettandosi che la scrittura sia ristretta
  da un'altra parte.
* Il nome deve rendere leggibile la combinazione tabella + regola di scope.

### 10.3 Logica di scope in funzioni `script.fn_scope_*`

**Regola tassativa**: la condizione della policy deve invocare una funzione del pattern
`script.fn_scope_<nome_scope>(...)` che ritorna `boolean`. **Non** scrivere logica inline
nella policy.

Motivazioni:

* **Testabilita' pgTAP**: la funzione e' chiamabile singolarmente con dati sintetici,
  quindi copribile con test isolati senza ricorrere a `SET ROLE` di simulazione.
* **Riuso**: la stessa funzione puo' essere usata in viste di supporto, controlli applicativi
  e altre policy.
* **Leggibilita'**: la policy resta leggera e auto-documentante.

Firma consigliata, per una funzione di scope che **legge tabelle**:

```sql
CREATE FUNCTION script.fn_check_user_emittente_scope(
    p_auth_user_id          INTEGER,
    p_emittente_fiscale_id  BIGINT
) RETURNS BOOLEAN
LANGUAGE sql
STABLE
COST 5000
AS $$ ... $$;
```

⛔ **`COST 5000`, sempre, e ripetuto a ogni `CREATE OR REPLACE`.** Una
funzione di scope fa almeno una lettura per riga: costa 0,16-0,56 ms a riga
(misura dbdev come app del 2026-10-10, su 170 tabelle sotto RLS), cioè
~10-35 unità del pianificatore. Il default `COST 100` ne dichiara 0,25: il
pianificatore sottostima la policy di 50 volte, e allora valutarla su **tutta**
la tabella gli sembra più conveniente che cercare per chiave le poche righe che
servono — caso: `vendite.fn_partite_merce` su un DDT, ~33 ms su 47 in
`Seq Scan` sotto policy. `COST` non forza un piano: dà al pianificatore il
prezzo vero. Conta l'ordine di grandezza, non la cifra.
⚠️ È una proprietà **invisibile nel corpo**, come `ROWS` e `security_invoker`:
un `CREATE OR REPLACE` che non la ripete la riporta a 100, con risultati
identici. La presidia `script/test-policy-funzioni-cost-v1`, che deriva le
funzioni da `pg_policies` (`qual` e `with_check`): una policy nuova che chiama
una funzione senza `COST` lo rende rosso da sola. Origine: `20261010-77`.
⛔ **E vale per ciò che la funzione di scope CHIAMA, se è SQL.** Una funzione
`LANGUAGE sql` viene **incorporata**: nel piano non compare lei col suo
`COST`, compare il suo corpo. Così `script.fn_check_user_emittente_scope`,
chiamata dentro una funzione di scope SQL, restava nel `Filter` di 69 tabelle
al costo di default (`20261010-79`). Una funzione chiamata da una funzione di
scope che **legge tabelle** dichiara anch'essa `COST 5000`. Il presidio lo
ricava dai **piani** (test 4: `EXPLAIN` come app di ogni tabella sotto RLS),
con un elenco delle funzioni misurate economiche, ognuna con la sua misura.

Così è fatta, per esempio, `script.fn_check_user_emittente_scope`: la regola del
perimetro per **un** emittente, chiamata da chi chiede di una riga sola (un guard, un
verbo). Le policy non la chiamano: calcolano il perimetro una volta per istruzione,
nella forma qui sotto.

⭐ **Il perimetro dell'utente si calcola una volta per istruzione, non per riga**
(rev 2026-10-18, `20261018-16…-21`). Ciò che dipende solo da **chi** guarda
(super admin, veste, whitelist, emittente attivo) non va calcolato dentro la
funzione chiamata per riga: una funzione di scope che lo fa lo ricalcola a ogni
riga letta, perché una plpgsql è opaca e una SQL con una sottoquery nel corpo
non si incorpora. Si passa alla funzione di scope **già calcolato**, in una
sottoquery scalare **non correlata**: PostgreSQL la valuta una volta
(`InitPlan`). La forma per lo scope emittente:

```sql
USING ((SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = 'OPERATORE')
       AND script.fn_scope_ef_perimetro(
               (SELECT script.fn_get_emittenti_scope_pk_ids(
                   script.fn_utente_di_sessione('<schema>.<tabella>.<policy>'))),
               emittente_fiscale_id))
```

⛔ **Anche la veste sta in una sottoquery** (rev 2026-12-09, `20261209-01…-12`).
Il test di ruolo non dipende dalla riga come il perimetro, e si scrive nella stessa
forma: `(SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = '<VESTE>')`,
in `USING` e in `WITH CHECK`, in ogni policy (rev 2026-12-24, `20261224-22…-42`: la veste
dalla sua sede, §10.4; prima era `current_setting('app.ruolo_applicativo', true)` confrontata
come testo, e una veste scritta male nella policy chiudeva in silenzio). Scritto nudo costa poco per riga, ma il
difetto è un altro: sotto una policy il planner non lo tratta come una costante e lo
stima come un'uguaglianza qualunque, lo **0,5%** delle righe. Per il terzo di default
della funzione di scope, ogni tabella sotto policy risulta stimata a circa lo 0,2%
delle sue righe, qualunque cosa contenga; su un'unione di più tabelle sotto policy il
planner sceglie cicli annidati con la tabella interna letta per intero a ogni giro,
convinto che il giro sia uno. In sottoquery il test è un parametro calcolato una volta,
stimato come un booleano qualunque (½): la stima resta un sesto delle righe, che non
inganna il planner. La semantica non cambia: la GUC ha lo stesso valore per tutta
l'istruzione, e senza GUC il test vale falso (zero righe, il fail-closed del
[contratto delle GUC](/guide/contratto-guc-app)). Da owner il difetto non si vede:
fuori dalla policy lo stesso confronto è riconosciuto come costante (§13.1).
Lo guardano tre test del presidio qui sotto: il testo (ogni lettura della veste
preceduta da `( SELECT (`), il piano (la veste non sta in un `Filter`) e la stima, su
una tabella costruita. Le policy dello storico le scrive in questa forma
`dbops.fn_storico_arma_scope`.

Resta una `fn_scope_*` (questa sezione) e i GUC li passa la policy (§10.4). Per
riga resta la funzione di scope, pura (~1,5 µs).
⛔ **Una sottoquery per il perimetro, non due.** Spezzarlo in due argomenti per
far incorporare la funzione di scope (rev del mattino del 2026-10-18) lo
calcola due volte per istruzione: le letture di una riga, la maggior parte nei
verbi e nei trigger, pagano il doppio (0,24-0,27 contro 0,084-0,088 ms per una
lettura per chiave). Il guadagno dell'incorporazione si vede solo sopra le ~40
righe per istruzione (`20261018-24…-29`, D-3b-2c).
Presidio: `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` (dal
piano). Pagina: [`fn_scope_ef_perimetro`](/dbzero/script/manual/fn_scope_ef_perimetro).
Per le tabelle **senza** colonna emittente l'emittente della riga lo dà
`script.fn_resolve_emittente_fiscale_id('<modo>', chiave)`, `SECURITY DEFINER`:
una lettura per chiave, senza rieseguire la policy del padre (rev 2026-10-18,
`20261018-31…-33`):
`script.fn_scope_ef_perimetro((SELECT …perimetro…), script.fn_resolve_emittente_fiscale_id('ddt', ddt_id))`.
⛔ **Un modo nuovo è una riga del registro, mai un ramo scritto a mano** (rev 2026-11-07). I modi, e la
strada di ognuno fino all'emittente, stanno in `dbops.emittente_modi` (seed
`80_data/sql/dbops/emittente_modi.csv`); i due risolutori, fiscale e soggetto-ruolo, li genera il migrate
da lì, e un corpo toccato a mano torna quello del registro alla migrazione dopo. La via dichiarata di un
bersaglio dei processi è un modo dello stesso registro. Pagina:
[`dbops.emittente_modi`](/dbzero/dbops/manual/emittente_modi).
Il billing account ha un emittente che **non** è un fatto della riga
(`script.fn_get_ba_emittente_sr_id`: legame, altrimenti l'emittente dell'utente in
sessione, altrimenti il default): lì il perimetro va in convenzione soggetto_ruolo,
`fn_scope_ef_perimetro((SELECT script.fn_get_emittenti_scope_sr_ids(…)), script.fn_get_ba_emittente_sr_id(billing_account_id))`
(ondata 2, `20261018-48…-51`).
Una riga che nomina il BA con una **coppia** di colonne (istanza, utility) lo
trova con `script.fn_get_ba_id_da_coppia`, `SECURITY DEFINER` come il risolutore,
e poi segue la forma del BA (rev 2026-10-21, `20261021-24…-26`).
Una riga che può essere di **più** aziende (i figli del ruolo cliente: contatti, indirizzi, legami
col conto) confronta due elenchi: `fn_scope_ruolo_perimetro((SELECT script.fn_get_emittenti_scope_sr_ids(…)),
script.fn_get_ruolo_emittenti_sr_ids(soggetto_ruolo_id))` (rev 2026-12-26, `20261226-01…-19`). ⛔ Chi legge una
tabella così e poi **ripiega** su un altro livello chiede prima se il ruolo si vede
(`script.fn_guard_ruolo_in_perimetro`): sotto policy «nascosto» e «assente» sono la stessa risposta vuota, e il
ripiego darebbe un dato sbagliato senza un errore.
Il padre partizionato delle note, che non eredita le policy delle partizioni,
smista su `target_tipo` con una funzione di scope che riceve lo stesso perimetro
come primo argomento: [`fn_scope_note_ef_perimetro`](/dbzero/script/funzioni/fn_scope_note_ef_perimetro)
e [`fn_scope_note_magazzino_ef_perimetro`](/dbzero/script/manual/fn_scope_note_magazzino_ef_perimetro).
⚠️ La domanda su **una** chiave (verbi, guard, letture `SECURITY DEFINER`) si fa a
[`fn_scope_ef_via(utente, modo, valore)`](/dbzero/script/manual/fn_scope_ef_via), che compone
la regola del perimetro col risolutore: un nome solo per tutti i modi del registro, e mai
`NULL`, quindi senza `COALESCE` attorno (rev 2026-12-23, `20261223-77…-86`; ha preso il
posto degli adattatori `fn_scope_ef_whitelist_via_<documento>`). La composizione non si
riscrive sul posto. Non va nelle policy: il presidio (test 5) non la ammette, come non
ammette l'adattatore rimasto (`_via_efba`) né uno smistatore che lo chiami.

⭐ **La stessa forma per le vesti di controparte** (rev 2026-10-21, `20261021-29…-32`;
il cliente sui conti dal 2026-12-04, `20261203-28…-34`).

Per la veste **`CLIENTE`** il perimetro sono i **conti**: quelli del suo cliente con
l'azienda della veste, se la veste è utilizzabile oggi. Per riga, il conto della riga:

```sql
USING ((SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = 'CLIENTE')
       AND script.fn_scope_ba_perimetro(
               (SELECT script.fn_get_identita_ba_perimetro(
                   script.fn_identita_di_sessione('<schema>.<tabella>.<policy>'))),
               script.fn_resolve_controparte_ba_id('fattura', fattura_id)))
```

Il conto lo dà `script.fn_resolve_controparte_ba_id('<modo>', chiave)` (modi
`fattura`, `fattura_sdi`, `ordine`, `ordine_riga`), `SECURITY DEFINER` come il
risolutore dell'emittente; se la riga lo porta già (il conto, il cliente, l'ordine), si
passa la colonna. Il canale da cui è nata la riga non conta: un ordine dello shop è del
conto come un ordine del portale.

Il risolutore rende il conto **solo del documento che il cliente legge**: la fattura
inviata (`script.fn_scope_fattura_letta_dal_cliente`), l'ordine uscito dalla bozza
(`script.fn_scope_ordine_letto_dal_cliente`). Per gli altri rende `NULL`, e la riga non
passa. Una tabella figlia scritta in questa forma riceve la regola da sé. La **testata**,
che il conto lo porta in colonna, la chiede in `AND` nella sua policy: una policy del
cliente su una testata che passa la sola colonna del conto mostra anche ciò che il
cliente non deve ancora leggere.

Per la veste **`FORNITORE_PORTALE`** il perimetro è il soggetto dell'identità, e per riga
il soggetto della riga, che le tabelle del fornitore portano in colonna (qui il DDT
ricevuto, `acquisti.ddt`):

```sql
USING ((SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = 'FORNITORE_PORTALE')
       AND script.fn_scope_sr_perimetro(
               (SELECT script.fn_get_identita_sr_perimetro(
                   script.fn_identita_di_sessione('<schema>.<tabella>.<policy>'),
                   ARRAY['FORNITORE_PORTALE'::config.ruolo_applicativo])),
               mittente_soggetto_ruolo_id))
```

Una riga che porta il **soggetto** (uuid) e non il conto, come l'immagine del soggetto, ha per la veste `CLIENTE` la
coppia `script.fn_get_identita_soggetti_perimetro` (il suo soggetto e quello della sua azienda) e
`script.fn_scope_soggetto_perimetro`, nella stessa forma.

⚠️ In tutte il perimetro `NULL` (o vuoto) vuol dire **nessuno**, non tutti.
Pagine: [`fn_get_identita_ba_perimetro`](/dbzero/script/funzioni/fn_get_identita_ba_perimetro),
[`fn_scope_ba_perimetro`](/dbzero/script/funzioni/fn_scope_ba_perimetro),
[`fn_resolve_controparte_ba_id`](/dbzero/script/funzioni/fn_resolve_controparte_ba_id),
[`fn_get_identita_sr_perimetro`](/dbzero/script/manual/fn_get_identita_sr_perimetro).

⭐ **Quando chi guarda è più di un perimetro** (rev 2026-10-21, `20261021-41…-43`).
La regola delle email dipende dall'ambito della riga e chiede quattro cose di chi
guarda: super admin, reparto, identità di processo, perimetro emittenti. Si passano
in **quattro** sottoquery non correlate, una per domanda, a una funzione pura che
decide per riga
([`fn_scope_email_ambito_perimetro`](/dbzero/script/manual/fn_scope_email_ambito_perimetro)).
Non contraddice «una sottoquery, non due»: quella regola vieta di calcolare due volte
la **stessa** cosa.

⛔ Dal 2026-10-21 nessuna policy calcola per riga ciò che dipende solo da chi guarda.
Il presidio `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` non ammette
eccezioni: il suo elenco del debito (test 4 e 6) è vuoto, e chi ci aggiunge una voce
la scrive con la sua ragione.

### 10.4 Input: sempre dai GUC `app.*`

Le funzioni `fn_scope_*` non devono mai dedurre l'utente corrente da `session_user` o
`current_user` del DB. L'utente "applicativo" non coincide con il ruolo DB: il backend si
connette al DB con un ruolo tecnico (`zeroerp_app`) e propaga l'identita' applicativa
tramite GUC (vedi [parametri-personalizzati-GUC](/postgresql/parametri-personalizzati-(GUC))).

GUC di riferimento:

| GUC | Significato |
| --- | --- |
| `app.current_user_id` | `auth_user.id` Django dell'utente autenticato |
| `app.current_identita_id` | id del record attivo in `anagrafiche.identita_digitali` |
| `app.ruolo_applicativo` | ruolo applicativo corrente (OPERATORE, CLIENTE, FORNITORE_PORTALE, ...) |
| `app.soggetto_ruolo_id` | `soggetti_ruoli.id` dell'identita' corrente |

La policy chiama la funzione passando i GUC, **mai** leggendoli dentro la funzione — questo
mantiene la funzione pura e testabile con input espliciti.

⛔ **L'utente, la veste e l'identita' si leggono dalla loro sede, mai con `current_setting`**
(utente dal 2026-11-23; veste e identita' dal 2026-12-24, `20261224-22…-42`). Vale per una
funzione, una vista e una policy:

| Il valore | La GUC | La sede | Tipo |
| --- | --- | --- | --- |
| l'utente | `app.current_user_id` | [`script.fn_utente_di_sessione('<chi legge>')`](/dbzero/script/funzioni/fn_utente_di_sessione) | `integer` |
| la veste | `app.ruolo_applicativo` | [`script.fn_ruolo_applicativo_di_sessione('<chi legge>')`](/dbzero/script/funzioni/fn_ruolo_applicativo_di_sessione) | `config.ruolo_applicativo` |
| l'identita' | `app.current_identita_id` | [`script.fn_identita_di_sessione('<chi legge>')`](/dbzero/script/funzioni/fn_identita_di_sessione) | `bigint` |

GUC assente o vuota da' `NULL`; un valore fuori dal dominio (un id che non e' un numero, una
veste che non e' nell'enum) da' `E_SCRIPT_CHIAMATA_NON_VALIDA` col nome di chi legge. La
conversione a mano dava il 22P02 grezzo, e il confronto della veste come testo dava «falso» in
silenzio. Chi legge e' `<schema.funzione>` in una funzione, `<schema>.<tabella>.<policy>` in una
policy. Nella policy la sede sta in una sottoquery non correlata, `(SELECT ...)`, anche quando e'
un argomento diretto della funzione di perimetro: cosi' e' valutata una volta per istruzione, non
per riga (§10.3).

Le due domande ricorrenti sulla veste hanno la loro funzione, e non si riscrivono sul posto:
[`script.fn_sessione_di_altra_veste(<veste>, '<chi legge>')`](/dbzero/script/funzioni/fn_sessione_di_altra_veste)
(«la sessione e' di una veste diversa?»: senza veste, `false`) e
[`script.fn_operatore_nel_contesto(<utente>, '<chi legge>')`](/dbzero/script/funzioni/fn_operatore_nel_contesto)
(«qui l'utente ha un'identita' di operatore, ed e' super admin?»), la premessa delle catene dei
permessi. ⚠️ «Nessuna veste» non ha un significato solo: per i permessi e' una chiamata fuori da
una richiesta, per il gate di una policy e per `dbops.fn_accoda_lavoro` e' una sessione che non
e' da operatore. Chi scrive una lettura nuova sceglie, e lo scrive.

I presidi sono `script/test-fn-utente-di-sessione-v1` e
`script/test-sedi-veste-e-identita-di-sessione-v1`: una funzione, una vista o una policy nuova
che legge una di queste GUC da se' li fa diventare rossi. Per le altre GUC
`current_setting('app.xxx', true)` ritorna stringa vuota se il GUC non e' settato, e il
fallback si scrive con `NULLIF(..., '')::tipo`.

**Helper `script.fn_current_identita_context()`** — per leggere i tre GUC multi-face-auth
(`app.current_identita_id`, `app.ruolo_applicativo`, `app.soggetto_ruolo_id`) in un unico
`SELECT` tipato, usare il wrapper
[`script.fn_current_identita_context`](/dbzero/script/funzioni/fn_current_identita_context).
Utile dentro funzioni PL/pgSQL che necessitano piu' di un campo di contesto:

```sql
DECLARE
    v_ctx   record;
BEGIN
    SELECT * INTO v_ctx FROM script.fn_current_identita_context();
    IF v_ctx.current_identita_id IS NULL THEN
        RETURN false;  -- fail-closed: sessione senza identita
    END IF;
    -- ... usa v_ctx.current_identita_id, v_ctx.ruolo_applicativo, ecc.
END;
```

Dentro una policy RLS si chiede **solo** il valore effettivamente usato, alla sua sede
(es. `script.fn_identita_di_sessione`): il record intero non serve.

### 10.5 Bypass per ruoli DB di manutenzione

Alcuni ruoli DB devono poter bypassare le policy per eseguire migrazioni, analisi e
riparazioni dati. Due strategie complementari:

1. **`BYPASSRLS` sul ruolo** (preferito per ruoli tecnici dedicati):

   ```sql
   ALTER ROLE zeroerp_admin      BYPASSRLS;
   ALTER ROLE zeroerp_migration  BYPASSRLS;
   ```

   Il ruolo ignora tutte le policy. Superuser ha `BYPASSRLS` per default.

2. **Il proprietario delle tabelle** non subisce la RLS finché `FORCE ROW LEVEL SECURITY` è
   spento. È il meccanismo su cui il progetto **conta** (vedi l'invariante qui sotto).

3. **`zeroerp_app` NON deve avere `BYPASSRLS`**: e' il ruolo con cui il backend si
   connette, deve essere soggetto a tutte le policy.

**Un controllo sul ruolo chiede che cosa il ruolo può fare, non come si chiama.** I nomi dei ruoli
di sistema sono fissi, ma chi si collega può esserne un **membro** (un utente personale che lavora
come proprietario): un confronto sul nome dà rosso sull'installazione fatta bene. Un presidio o
una guardia in una funzione chiede quindi `pg_has_role(r, 'zeroerp_job', 'MEMBER')`, `rolsuper`,
la non appartenenza a `zeroerp_owner`.

**«Sono dentro una `SECURITY DEFINER`» si riconosce dal parametro `role`**:
`current_user <> coalesce(nullif(current_setting('role'), 'none'), session_user)`. Una DEFINER
cambia `current_user` ma non `role`. Il confronto nudo `current_user <> session_user` è vero anche
per un utente personale che lavora come proprietario con `ALTER ROLE … SET role`.

#### ⛔ L'invariante: tabelle del migratore, applicazione senza proprietà, `FORCE` spento

Le funzioni `SECURITY DEFINER` girano come il loro proprietario. Siccome il proprietario delle
tabelle non subisce la RLS, una DEFINER del migratore **legge oltre la RLS**: è così che i
risolutori di scope (`fn_resolve_*`, `fn_get_fattura_intestazione`, i verbi DEFINER che ricopiano il
filtro della policy nella `WHERE`) vedono i dati che servono per decidere. Questo regge su tre cose,
e tutte e tre devono restare vere:

* **le tabelle applicative sono del migratore**, un ruolo solo. Una tabella creata
  dall'applicazione avrebbe `zeroerp_app` come proprietario, e l'applicazione **non subirebbe la
  RLS** su quella tabella;
* **`zeroerp_app` non possiede niente** (lo schema `django` a parte, §11.9) e non ha `BYPASSRLS`;
* **`FORCE ROW LEVEL SECURITY` resta spento.** ⛔ Non si accende «per sicurezza»: le DEFINER
  smetterebbero di vedere oltre la RLS, e lo scope diventerebbe vuoto o sbagliato, senza un errore.
  Fino al 2026-10-04 questo paragrafo diceva di accendere `FORCE` sulle tabelle di `zeroerp_app`:
  rimediava a un caso che non deve esistere. Se un giorno servisse davvero, prima si rivede ogni
  DEFINER che legge quella tabella.

Le poche DEFINER di `postgres` (dblink, log fuori transazione, dichiarate in
`dbops.sec_functions_owner`) leggono oltre la RLS perché superuser.

⛔ **Un guard su una tabella senza perimetro che legge tabelle sotto policy non può essere
`SECURITY INVOKER`**: vedrebbe solo le righe dell'azienda di chi agisce, e fra aziende sarebbe
aperto. Il predicato sta in una funzione `SECURITY DEFINER` con `search_path` stretto, e il
messaggio non nomina righe che l'operatore può non vedere. Caso: gli articoli, catalogo unico, e
`catalogo.fn_articolo_usato`.

⭐ Lo presidia `db/pgtap/dbops/test-postura-proprietario-rls-v1.sql`, **a criterio** (il
proprietario si legge dal catalogo, le estensioni si escludono per appartenenza): un solo
proprietario per le tabelle con RLS, nessuna tabella di `zeroerp_app`, nessun `FORCE` sulle tabelle
persistenti, ogni DEFINER di chi non subisce la RLS. Un pgTAP che deve esercitare le policy da
proprietario può accendere `FORCE` **dentro la propria transazione** (come
`rls/test-rls-offerte-satelliti`), che il `ROLLBACK` spegne: lo stato che resta, ed è quello che il
presidio guarda, è senza `FORCE`. Un changeSet non lo accende mai.

### 10.6 `USING` vs `WITH CHECK`

Due clausole distinte, con semantica diversa:

| Clausola | Quando | Cosa verifica |
| --- | --- | --- |
| `USING` | SELECT, UPDATE, DELETE | Righe **esistenti** visibili al comando |
| `WITH CHECK` | INSERT, UPDATE | Righe **nuove / modificate** ammesse a scriversi |

**Regole pratiche**:

* Su `FOR SELECT` basta `USING`.
* Su `FOR INSERT` serve solo `WITH CHECK` (non si selezionano righe "esistenti").
* Su `FOR UPDATE` servono **entrambe**: `USING` controlla cosa l'utente puo' toccare,
  `WITH CHECK` impedisce di "spostare" una riga fuori dal proprio scope
  (es. un cliente che modifica `billing_account_id` per rubare una fattura).
* Se `WITH CHECK` e' omesso su UPDATE, PostgreSQL usa `USING` anche per la verifica post-update
  — spesso non e' quello che serve. **Esplicitare sempre** `WITH CHECK` per evitare ambiguita'.

### 10.6-bis ⛔ Una policy non copre un vincolo: il ramo «nullo» si scrive `num_nulls`

PostgreSQL valuta la `WITH CHECK` **prima** dei vincoli della tabella. Se la riga nuova viola sia
la policy sia un `NOT NULL`, risponde la policy: `42501` («non ti è consentito», un 403) al posto di
`23502` («manca un campo», un 400). Chi compila un form riceve la frase sbagliata. **Una policy non
deve rispondere a una domanda a cui un vincolo risponde meglio**: dove il predicato nomina una
colonna `NOT NULL`, la policy lascia passare il valore nullo, e lo rifiuta il vincolo.

⛔ **Il ramo non si scrive `col IS NULL OR …`.** Su una colonna `NOT NULL` PostgreSQL 19 riduce
`col IS NULL` a falso anche dentro la policy, e così anche `col IS NOT DISTINCT FROM NULL`: il ramo
sparisce e la policy torna a coprire il vincolo, senza che nessuno l'abbia toccata. Si scrive con
una funzione, che il planner non ragiona col `NOT NULL`:

```sql
WITH CHECK (
    (SELECT script.fn_ruolo_applicativo_di_sessione('<schema>.<tabella>.<policy>') = 'OPERATORE')
    AND (num_nulls(conto_id) = 1          -- tace: rifiuta il NOT NULL
         OR EXISTS (SELECT 1 FROM … WHERE … = conto_id AND <perimetro>))
)
```

Non è un buco: con la colonna `NOT NULL` una riga col valore nullo non può esistere, quindi in
lettura il ramo non seleziona niente, e in scrittura lascia parlare il vincolo. Il caso **«senza
valore»** si prova in un pgTAP, che si aspetta `23502` con la RLS attiva: è lui il presidio, se
una versione futura riducesse anche `num_nulls`.

### 10.7 Defense-in-depth, non sostituzione

Le policy RLS **si sommano** ai filtri applicativi esistenti (la condizione di
scope emittente dei repository, `add_emittente_scope_condition`, e
`ZeroERPPermission`), **non li rimpiazzano**.

| Livello | Cosa controlla | Dove |
| --- | --- | --- |
| Permission | Se l'utente puo' chiamare l'endpoint | Django DRF |
| Filtro queryset | Filtri di business (stato, periodo, tipo) | Repository/service |
| **RLS** | **Righe effettivamente visibili** | **PostgreSQL** |

Regola: **se un filtro applicativo si dimentica, la RLS salva. Se la RLS e' troppo
restrittiva, il bug e' evidente subito.** Mai il contrario.

### 10.8 Test pgTAP obbligatori

Per ogni policy RLS pushata in produzione devono esistere test pgTAP che coprono:

1. **Utente autorizzato vede le sue righe** (GUC settato su identita' proprietaria).
2. **Utente non autorizzato non vede righe altrui** (GUC settato su altra identita').
3. **Senza GUC** la policy deve fallire "chiusa" (nessuna riga) oppure esplicitamente aperta
   solo per ruoli bypass.
4. **Ruolo `BYPASSRLS` vede tutto** (regression).
5. **`WITH CHECK` blocca** update/insert fuori scope (se applicabile).

Naming file test: `db/pgtap/rls/<schema>_<tabella>_rls.sql`.

**Un'asserzione di perimetro si scrive dopo aver letto l'espressione della policy**
(`pg_get_expr(polqual, polrelid)`): una policy ha più congiunti, e il test chiude quello che
governa il caso. Accanto al caso «senza utente» va quello di un utente **vero** fuori perimetro,
che è ciò che l'applicazione può davvero produrre.

**Una policy su una tabella con la RLS spenta non difende niente.** PostgreSQL conserva le policy
di una tabella con la row level security disabilitata, e non le applica. Un presidio o un test che
misura «questa tabella è difesa?» chiede `relrowsecurity AND EXISTS (… pg_policy …)`, mai la sola
esistenza della policy; e distingue i due motivi, perché «manca la policy» è una decisione di
sicurezza e «la RLS è spenta» è una riga di `ALTER TABLE`.

### 10.9 Checklist migrazione

Prima di attivare RLS su una tabella esistente:

* Funzione `script.fn_scope_*` scritta e coperta da pgTAP, con `COST 5000` (§10.3)
* Backend popola tutti i GUC necessari in tutte le auth class
* La FK della colonna emittente ha una **decisione dichiarata** in
  `dbops.fk_index_policy` — `CON_INDICE` o `SENZA_INDICE` nel CSV della politica,
  **col perché** in `motivo` (§8.7). ⛔ **Il predicato RLS non rende la colonna indicizzabile**: fino al
  2026-10-18 la policy era una **chiamata di funzione per riga** (la canonica
  plpgsql); nella forma di §10.3 per riga resta un confronto
  (`fn_scope_ef_perimetro` col perimetro già calcolato), ma l'indice non si decide sulla
  policy. Un indice sull'emittente si decide sulla **query dell'applicazione che entra
  da quella colonna** (una lista per emittente + data, come
  `ix_fatture_emitt_data`), non sulla policy.
  ⛔ E **mai un `CREATE INDEX` a mano** su una FK governata: con la riga a
  `false` il loop di `90_end` lo rimuove al primo migrate. Successo su
  `20260601-34` (RLS, Fase 5): quattro indici su sei creati apposta per la
  RLS e cancellati dalla policy, senza che nessuno se ne accorgesse per tre
  mesi.
  ⚠️ Fino al 2026-09-11 queste due righe dicevano *«Benchmark `EXPLAIN`
  pre/post attivazione»* e *«indici funzionali se `EXPLAIN` lo richiede»*: un
  gate opzionale mai eseguito, appoggiato a una premessa falsa. Storia in
  `dev/work-done/2026/analisi-attivazione-rls-db.md` §12.
* Ruolo `zeroerp_migration` ha `BYPASSRLS`
* La tabella è del migratore e **senza** `FORCE` (invariante di §10.5, presidiato da `dbops/test-postura-proprietario-rls-v1`)
* Policy testata in staging con dati realistici prima del merge
* **Censito chi legge la tabella fuori dal percorso HTTP**: management command, job, worker,
  funzioni `SECURITY DEFINER`. Senza le GUC d'identità la policy risponde zero righe, e zero righe
  non è un errore: il processo gira verde e il lavoro non viene fatto. Il rimedio non è
  un'eccezione nella policy: il processo si presenta con la sua identità tecnica; se deve
  attraversare i perimetri, il lettore si dichiara.
* **Su una tabella figlia con policy «via padre», cercati gli statement che inseriscono padre e
  figlio nella stessa CTE**, nel codice e in `db/pgtap/`: con la RLS accesa falliscono con una
  violazione di policy sulla figlia, che non vede ancora il padre. Si ritaglia lo statement dal
  `WITH` al `;` e si guarda se nomina entrambe le tabelle; una ricerca per riga non li trova.

Quando si **cambia** una policy o una funzione di scope già in servizio:

* **Le policy si leggono dal database**, con `pg_get_expr(polqual, polrelid)` e `polwithcheck` su
  `pg_policy`: non stanno nella doc auto-generata delle tabelle, e una policy viene riscritta da
  changeSet successivi con lo stesso nome. Chi cambia il perimetro di una testata legge le policy
  di **tutte** le sue tabelle figlie e toglie nello stesso giro ogni ramo che nomina la colonna
  del vecchio perimetro, col suo `COMMENT`: un ramo irraggiungibile in un predicato di sicurezza
  non si lascia.
* **Chi cambia la semantica di una funzione di scope censisce i pgTAP che la attraversano, senza
  esentare quelli marcati owner**: un test che accende `FORCE ROW LEVEL SECURITY` nella sua
  transazione (§10.5) subisce la policy come l'applicazione.

---

## 11. Ciclo di vita di un changeSet — i divieti

Queste regole non riguardano l'SQL che scrivi, ma **quando viene eseguito**.
Nascono tutte da difetti reali che si vedevano solo in CI, mai su un database
di sviluppo, e che hanno richiesto una bonifica a mano prima di essere scritte
qui.

### 11.1 ⛔ `runOnChange: true` è vietato in `00_schema` e `20_code`

Presidiato da `scripts/guardrail_run_on_change.py` in CI: un changeSet di schema
o di codice che lo dichiara fa fallire la build.

**Il meccanismo.** Un changeSet `runOnChange: true` ri-esegue al migrate
**successivo** a un edit, cioè fuori dall'ordine di timeline: riscrive il proprio
corpo **sopra** le revisioni successive, che sono `runOnChange: false` e non
ri-eseguono. La CI lo rende visibile perché invoca Liquibase **due volte** sullo
stesso changelog — prima `--contexts="!provision"`, poi `--contexts=ci_apply` per
le automazioni — e un changeSet che nella seconda passata risulta «cambiato»
riparte lì, dopo tutto il resto. Su dev vince l'ultimo della timeline e il difetto
è invisibile.

> ⚠️ **Perché «risulta cambiato» senza che nessuno l'abbia toccato** (capito il
> 2026-09-17, letto nel jar): in Liquibase 5.0.4 un `runOnChange` con
> `validCheckSums: ANY` e un change `dbms: postgresql` viene ri-eseguito **una
> volta** all'update successivo alla prima esecuzione. Con `ANY` la validazione
> non calcola il checksum; il filtro che decide se ri-eseguire lo calcola
> **senza** il Database nello Scope (`ChangeLogIterator` lo mette solo attorno
> alla `visit`), e senza Database un change `dbms:` viene **escluso** dal
> checksum. Il checksum salvato alla prima esecuzione non torna: `RERAN`, e da lì
> resta salvato «il checksum di niente» — su dbdev 175 righe `RERAN` portano
> l'MD5 della stringa vuota — quindi un edit dell'SQL **non ri-esegue mai più**.
> È così che il 06-08 le 49 funzioni ripartivano a ogni build, ed è così che il
> 17-09 `20260831-03` è ripartito in `ci_apply` **dopo** il seed della sesta
> famiglia (`brief-db-distinta-numerata-sul-registro`, §9).

⛔ **Seconda regola, dove `runOnChange` è lecito: i change non portano `dbms:`.**
Stesso cancello (`guardrail_run_on_change.py`, dal 2026-09-17): un `runOnChange`
di `80_data`/`85_pgagent`/`90_end` con un change `dbms:` fa fallire la build. Il
database di ZeroErp è sempre PostgreSQL: quella riga non decide niente, e su un
`runOnChange` costa una ri-esecuzione spuria fuori ordine e un checksum cieco.
Bonificati i 28 che la portavano (`80_data`: 14, `90_end`: 14); il backfill
`20260415-01` era una tantum e si è **spento** (`runOnChange: false` +
`validCheckSums: ANY`): ri-eseguito, avrebbe riclassificato 221 articoli.

⚠️ **Corollario per chi scrive un `runOnChange` in `80_data`/`90_end`**: il corpo
deve reggere una ri-esecuzione **dopo** changeSet più recenti — idempotente, e
con precondizioni che chiedono ciò che serve **per nome** (`IN (…)`), mai «quante
righe ci sono oggi»: un `sqlCheck expectedResult: N` su un catalogo è una
fotografia che la riga dopo smentisce. Un backfill è una tantum, non
`runOnChange`.

> Il 2026-08-06 questo riportava indietro **49 funzioni** a ogni build — fra cui
> `dbops.trgfn_tx_id_managed`, le sei `vendite.vw_*_lista`, i cinque
> `vendite.fn_list_*_da_pushare`. Il rosso che l'ha fatto scoprire riguardava dei
> codici errore; le funzioni regredite in silenzio erano il danno vero.

⚠️ **Corollario da tenere a mente leggendo gli YAML**: un changeSet successivo
**non** supera automaticamente un `runOnChange: true` precedente. Vale solo fra
changeSet spenti. È il motivo per cui il corpo di una funzione si legge dalla doc
auto-gen (`docs/it/dbzero/`), mai dagli YAML.

**Dove resta lecito**: mirror CSV di `80_data` (`loadData`/`loadUpdateData`), job
`85_pgagent`, resync e grant di `90_end`. Lì la ri-esecuzione è voluta.

⚠️ **`validCheckSums`, al PLURALE.** `validCheckSum` singolare è una chiave che
Liquibase ignora: quell'`ANY` non vale niente. Finché `runOnChange` è `true` non
si nota (il checksum si ricalcola comunque); diventa un migrate fallito nel
momento esatto in cui lo spegni. Chi spegne un `runOnChange` corregge anche la
chiave, nello stesso commit.

### 11.2 ⛔ I dati di `80_data` si cambiano dal CSV, non con `UPDATE` diretti

La sede di una tabella di configurazione è il suo CSV in `80_data/sql/…`, letto da
un mirror `loadUpdateData`. Un `UPDATE`/`INSERT` SQL sulla stessa tabella crea una
**seconda sorgente di verità** — e le due divergono fra dev e CI, perché il mirror
è `runOnChange` e ri-legge a ogni migrate mentre l'SQL di solito no: su dev vince
il CSV, su un database ricostruito da zero vince l'SQL, che nella timeline sta
dopo il loader.

> `20260430-60` faceva `SET meta = '{...}'` sulla matrice dei preventivi. In CI
> cancellava `outlined` e l'icona dell'annullamento, `requires_righe` su
> DRAFT→EMESSO e il namespace i18n `vendite.preventivi.*`. Su dev tutto a posto.

| Cosa devi fare | Come |
| --- | --- |
| cambiare un valore | editi il CSV: il mirror riallinea |
| aggiungere una riga | append al CSV, mai un `INSERT` a parte |
| **aggiungere una colonna** | colonna in coda al CSV **principale** + `- column:` nell'elenco del mirror, anche se mergiato (`runOnChange` + `ANY`). ⛔ Mai un secondo CSV |
| cancellare una riga | `loadUpdateData` non cancella → `DELETE` SQL forward-only. **Unica eccezione** |
| spegnere una riga (`attivo` a `f`) | è un `UPDATE` che passa dal guard sull'`attivo` del padre: se la riga ha figlie collegate il mirror si ferma, e a fermarsi è il changeSet del mirror, non quello di oggi. Se la figlia non ha una colonna di stato riconosciuta contano **tutte** le sue righe: una colonna di stato con un altro nome si dichiara in `dbops.automation_overrides_cols` (`ATTIVO_COL`). Le figlie si sistemano **prima** che il mirror ripassi: un changeSet nuovo di `80_data` gira dopo di lui e non serve |
| scrivere un `NULL` | il token letterale `NULL`, maiuscolo. ⛔ **`nullValue:` sul caricatore non esiste**: Liquibase 5.0.4 lo ignora senza errore, e non entra nel checksum (misurato il 2026-11-12). Non si scrive: dal 2026-11-13 nessun caricatore lo dichiara. Il caricatore riconosce come NULL la parola `null` in qualunque grafia; la cella **vuota** è `''` su una colonna dichiarata `type: STRING` (il default, se la colonna ne dichiara uno) e NULL su ogni altra colonna. Su una colonna testo, quindi, la cella vuota si scrive solo se il valore voluto è la stringa vuota. Altrimenti, dove la colonna è nullable, l'assenza ha due forme, e un tipo non testuale dichiarato `STRING` o un `CHECK` la rifiutano (§11.7). Presidio: `scripts/guardrail_forme_changeset.py`, regole `nullvalue-ignorato` (un caricatore che dichiara `nullValue:`), `cella-vuota-string` (ogni caricatore) e `null-grafia` (`null` scritto in un'altra grafia). Se il valore giusto è il default della tabella, la colonna si toglie dal CSV e dall'elenco `columns:` del mirror |

⛔ **Una tabella, UN CSV** (Tid, 2026-09-18). Un secondo CSV «per sottoinsieme»
— chiavato sulla chiave naturale, con un `loadUpdateData` suo, «per non toccare
il mirror mergiato» — è **deprecato**: due CSV sulla stessa riga sono due
sorgenti di verità che nessun presidio confronta, e divergono in silenzio. La
giustificazione era falsa: un mirror `runOnChange` + `validCheckSums: ANY` **si
ritocca** dopo il merge, ed è fatto apposta (`20260830-14`, colonna
`presidia_data_documento` del 31-08: «è l'unico caso in cui si tocca un
changeSet già applicato»). Il 18-09 ne sono stati ritirati **sei**:
`lista_definizione_perimetro_emittente` (`20260902-02`) e i cinque di
`famiglie_documento` (`formato`, `colonna_serie`, `regole_fiscali`,
`anno_nel_numero`, la riga `DISTINTA`), tutti rientrati nel CSV principale.
Vale anche per le decisioni della politica degli indici delle FK: stanno tutte in
`80_data/sql/dbops/fk_index_policy.csv`, non in un CSV per cantiere (§8.7).
⚠️ Il laterale porta con sé anche una `preCondition` obbligata («le righe
esistono già, altrimenti INSERT monco») che il principale non ha bisogno di
avere. ⭐ E la chiave del mirror principale è la **chiave naturale**, non
l'`id` di una identity: una riga nata senza id (DISTINTA, 812 su dev) non è
raggiungibile per id da un CSV che vale ovunque.

⛔ **E un CSV, UN mirror che lo carica.** Se un `loadUpdateData` `runOnChange`
legge già il file, una riga nuova è un append e una colonna nuova si aggiunge al
suo elenco: un secondo loader sullo stesso file è una seconda sorgente
dell'elenco delle colonne, e finché ne restano due la riga nuova la scrive per
primo il più vecchio, che ne sa di meno. Quando un mirror si ri-ancora (qui
sotto), quello vecchio smette di caricare e resta come storia.

⚠️ Se un SQL storico sovrascrive un CSV e non si può cancellare perché mergiato,
**spegnerlo non basta**: su un database nuovo applica comunque una volta, e
comunque dopo il loader. Serve un mirror **ri-ancorato** più avanti nella
timeline — stesso CSV, stesse colonne, numerazione nuova. Esempi:
`20260806-13-riancora-mirror-transizioni-preventivi`,
`20260806-14-riancora-mirror-stati-doc-contratti`.

⛔ **Ritirare una riga che ha figlie (`attivo` da `t` a `f`) porta la bonifica nel
changelog.** Il mirror esegue un `UPDATE`, e su quella transizione
`dbops.trgfn_prevent_deactivate_if_children` rifiuta di spegnere una riga con figlie
collegate. Il changeSet che fallisce è quello del mirror, spesso vecchio di mesi, e il
rosso non somiglia alla riga cambiata. Il mirror gira al suo numero, prima di ogni file
datato oggi, quindi una bonifica scritta oggi arriva tardi. La forma è in due passi:

1. un changeSet di bonifica, idempotente, che ritira o stacca le figlie;
2. il mirror **ri-ancorato** dopo la bonifica, come qui sopra.

Le figlie vere di un'installazione, per esempio la configurazione dei profili, sono
dati che il ritiro deve gestire ovunque, non solo sul database di sviluppo. A mano si
toglie solo ciò che esiste sulla sola macchina di sviluppo. ⚠️ Il guard riconosce come
«figlia attiva» solo una colonna di nome `attivo`. Su una tabella dove lo stato ha un
altro nome (`abilitata`) conta tutte le righe, finché una riga di
`dbops.automation_overrides_cols` (`ATTIVO_COL`) non gli insegna la colonna giusta. Quella
riga ha effetto dal `ci_apply` successivo, non nella migrate in corso.

⛔ **E «appendere una riga» non è mai gratis: sveglia il mirror, che rilegge
TUTTO il file.** Il 2026-08-25 un append a `config/parameters.csv` ha fatto
fallire il migrate su `DEFAULT_UTILITY` — una riga di qualcun altro, con
`default_value = ''`, che un dispatcher entrato **dopo** non accetta più.

⚠️ **E il confronto CSV ↔ database non lo vede.** Le mine sono **due specie**:

| specie | il CSV… | come si trova |
| --- | --- | --- |
| **stantìa** | dice il falso rispetto al DB | confronto CSV ↔ DB |
| **irriscrivibile** | dice il **vero**, ma un guard entrato dopo lo rifiuta | **solo rieseguendo l'upsert** |

Nel confronto una cella vuota si legge come la carica il loader: `NULL` dove il
mirror non dichiara la colonna `STRING` (`NULLIF(cella, '')`). Confrontarla come
`''` inventa divergenze che non esistono.

⭐ **La verifica che le prende entrambe**, prima di toccare un CSV con mirror
`runOnChange`: caricarlo in una temp table e rifare l'upsert su **tutte** le
righe dentro una transazione che si annulla. Se una riga qualsiasi rifiuta, il
mirror non è risvegliabile.

⚠️ Con un **timeout**: nel percorso d'errore `script.fn_log_error_only` tenta un
`dblink` che può restare appeso **tenendo un lock sulla tabella**, e a quel punto
blocca anche il migrate. Se succede, `pg_terminate_backend`.

⚠️ Se il file è una mina, si **disinnesca** (la verifica qui sopra dice quale
riga rifiuta, e perché): fino al 18-09 questa riga offriva come via un «CSV
dedicato con un loader suo», ed è la porta da cui sono entrati i sei laterali
ritirati quel giorno. Non è più una via.

**Altre regole sullo stesso file**, ognuna col suo perché:

* **Un CSV ha un fine riga solo, `\n`.** `csv.writer` di Python scrive `\r\n` di
  default: una riga appesa così nasce col ritorno carrello, invisibile nel diff,
  e la verifica qui sopra (il `COPY` in una temp table) muore su «ritorno
  carrello non quotato», indicando la riga e non la causa. Si apre il writer con
  `lineterminator='\n'`. Presidio: `scripts/guardrail_forme_changeset.py`, regola `csv-fine-riga-misti`.
* **Il CSV si modifica per riga, non si riscrive.** Una libreria CSV rimette o
  toglie le virgolette su righe che non c'entrano, e su un mirror `runOnChange`
  quelle righe vengono riscritte sul database insieme alla propria. La verifica è
  `git diff --numstat`: tante righe cambiate quante se ne volevano toccare.
* **Una riga di catalogo esiste se sta nel CSV, non se la si legge sul database
  di sviluppo.** Quel database non si ricostruisce e conserva righe scritte a
  mano o da changeSet poi ritirati: da zero non ci sono. Prima di scrivere «è già
  a catalogo» si cerca la riga nel CSV. Una riga che entra nel CSV copiata dal
  database si legge **intera** (`attivo`, `meta`) e si decide che cosa il
  progetto vuole; poi la presidia un pgTAP che la nomina, perché la sua assenza
  si vede solo da zero.
* **Una tabella di configurazione scritta da una funzione è comunque un seed.**
  Finché la scrive del codice (una funzione che rileva dallo schema e fa
  `INSERT … ON CONFLICT DO NOTHING`, un job), una bonifica una tantum sistema
  solo le righe di quel momento: quelle nate dopo restano sbagliate, e il
  changeSet risulta applicato. Il rimedio è togliere lo scrittore: la
  configurazione diventa un mirror CSV, e la funzione che rilevava resta come
  **diagnosi**, che segnala e non scrive. Nella bonifica prima si corregge chi ha
  ancora un valore valido, poi si spegne ciò che resta; una riga non più valida
  si spegne nel CSV e non si toglie: la riga spenta dice che il caso è stato
  considerato.
* **Estendendo un mirror a una colonna nuova, i valori già scritti via SQL si
  riportano prima nel CSV.** Il mirror, risvegliandosi, li sovrascrive in
  silenzio con ciò che il file dice.
* **Una colonna con FK aggiunta a un CSV chiede: il bersaglio è seminato prima o
  dopo questo mirror?** In `80_data` l'ordine è quello dei nomi dei file: un
  mirror vecchio che riceve la colonna scrive, da zero, prima che il catalogo
  puntato esista, e la FK lo rifiuta. Se il bersaglio viene dopo, o la tabella
  puntata si carica come primo `loadUpdateData` dello stesso changeSet del
  mirror, o il mirror si ri-ancora dopo il seme del bersaglio con **tutte** le
  colonne. Togliere la riga `- column:` non basta, perché Liquibase mappa
  dall'intestazione del CSV: per non caricare una colonna serve `type: SKIP`. Il
  `NOT NULL` sulla colonna sta in `90_end`, dopo tutto `80_data`; se la figlia ha
  già righe, la FK nasce `NOT VALID` e si convalida in `90_end`.
* **Una colonna `text[]` non si semina da un CSV.** `loadData` e
  `loadUpdateData` legano il valore come stringa, e PostgreSQL lo rifiuta. La
  sede resta il CSV, quindi cambia la forma della colonna: un elenco va in
  `jsonb`, dichiarato `type: JSON` nel mirror (`dbops.automazione_overlap`,
  colonna `key_columns`). Prima di scegliere un elenco ci si chiede se serve: un
  elenco di valori **cattivi** tace sul valore nuovo di domani, uno scalare col
  valore **atteso**, confrontato con `IS DISTINCT FROM`, lo manda in allarme
  (`dbops.presidi.stato_atteso`).
* **Un `id` esplicito nel CSV non muove la sequenza.** `loadUpdateData` scrive
  l'`id` del file e l'identity resta dov'era: una `INSERT` senza id prenderebbe
  un numero già usato (`23505`). La riallinea a ogni migrate una passata
  `runAlways` di `90_end`, su ogni colonna identity del database e senza mai
  arretrare. Il nome della sequenza è costruito a runtime
  (`pg_get_serial_sequence`) e non compare in nessun file: chi vuole sapere se
  una sequenza è presidiata cerca il meccanismo (`setval`), non il nome.
  ⭐ Il presidio è questa passata (`90_end/20260818-72`): un append con `id`
  esplicito **non** porta un changeSet di resync suo. Il `setval` dentro il seed,
  subito dopo il `loadUpdateData`, serve solo quando nella **stessa** migrate,
  dopo quel seed, un changeSet inserisce nella tabella senza `id`: la passata di
  `90_end` arriverebbe tardi. ⚠️ La passata non copre una prova composta in
  `ROLLBACK`, che non arriva a `90_end`: lì l'SQL della passata va messo dopo
  l'upsert simulato.
* ⛔ **Dove il CSV scrive l'`id`, i numeri bassi sono del programma e quelli alti
  dell'installazione.** Senza questa divisione una riga creata dall'installazione
  prende il primo numero libero, lo stesso che il CSV userà per la sua prossima
  riga: al migrate successivo il mirror, chiavato sull'`id`, la riscrive con i
  valori del programma (o si ferma, dove il `codice_interno` ha il lucchetto). La
  soglia è **100.000**, **10.000** dove l'`id` è `smallint`: sotto stanno gli
  `id` dei CSV, da lì in su quelli che distribuisce la sequenza. Tre pezzi la
  tengono:
    * il registro `dbops.seed_tabelle_per_id`
      (`80_data/sql/dbops/seed_tabelle_per_id.csv`): una riga per tabella il cui
      CSV porta l'`id`. Il perimetro è la **causa** (il programma sceglie
      l'`id`), non un effetto (la tabella è nel pannello, l'applicazione ha
      `INSERT`): vale anche per la tabella che oggi nessuno scrive;
    * `dbops.fn_tabelle_id_riservato()`, che per ogni tabella iscritta rende la
      sequenza e la soglia, e una passata `runAlways` di `90_end` che porta le
      sequenze alla soglia a ogni migrate, senza mai arretrare;
    * `scripts/guardrail_forme_changeset.py`: la regola `seed-id-non-iscritto`
      rifiuta un caricamento con l'`id` su una tabella non iscritta, la regola
      `csv-id-sopra-soglia` un `id` del CSV dalla soglia in su.

  Chi aggiunge un seed con l'`id` su una tabella nuova **aggiunge la riga al
  registro** nello stesso giro. Una tabella nuova che non ha una ragione per
  portare l'`id` nel CSV non lo porta: la chiave consigliata resta quella
  naturale, e allora niente di tutto questo la riguarda. ⚠️ Anche una riga che la
  migrazione inserisce con un `INSERT` senza `id` nasce sopra la soglia: un
  changeSet che ha bisogno di un numero del programma lo scrive. ⚠️ Una tabella
  il cui `id` non ha un generatore (né identity né serial) non ha niente da
  riservare: lì nessuna riga nasce senza l'`id` scritto. Presidio:
  `db/pgtap/dbops/test-id-riservato-seed-per-id-v1.sql`.
* **Un `id` scritto a mano nel CSV è un numero condiviso.** Nei CSV chiavati
  sull'`id` (le liste di `ui`) due lavori aperti insieme che appendono righe
  prendono gli stessi numeri: il conflitto arriva in git, o come chiave duplicata
  al migrate. Prima di appendere si allinea il ramo e si rilegge il massimo; le
  righe nuove si appendono per ultime, subito prima di consegnare. Vale per quei
  file: la chiave consigliata di un mirror resta quella naturale.

---

### 11.3 ⛔ Un apostrofo singolo chiude il letterale

Presidiato da `scripts/guardrail_sql_letterali.py` in CI.

Nel testo italiano scritto senza accenti — `e'`, `gia'`, `piu'`, `perche'`,
`cioe'`, `puo'`, `la'`, `pero'`, `cosi'`, `attivita'`, `meta'` — ogni apostrofo
dentro una stringa SQL a quote singole va **RADDOPPIATO**. Basta che ne sfugga
uno e il letterale si chiude lì: Liquibase risponde *«Unterminated string
literal»* su un blocco di 1600 caratteri, dove l'occhio non la trova.

> Il 2026-08-25 il migrate è morto su `un max(data) letto la' sotto un perimetro
> ristretto`, dentro un `COMMENT ON COLUMN`.

⚠️ **Il difetto vive quasi sempre nei `COMMENT ON` e nei `GRANT`** — i pezzi che
«non sembrano codice». ⭐ Ed è il motivo per cui **una prova che riscrive a mano
l'SQL del changeSet non prova il changeSet**: si ricopia sempre la DDL e si
saltano proprio quelli. Si estraggono i blocchi `changes[].sql.sql` dallo YAML e
si eseguono **interi**, con `ON_ERROR_STOP=1`, dentro una transazione che si
annulla.

⚠️ Il cancello statico prende il letterale che **non si chiude mai**; uno chiuso
nel punto sbagliato lo vede solo il parser di PostgreSQL. I due controlli sono
complementari, non alternativi.

⚠️ E il cancello gestisce i commenti `/* … */` **annidati**, perché la prima
stesura non lo faceva: un `l'esistenza` dentro un commento apriva un letterale
fantasma e faceva accusare un `COMMENT` sano 120 righe più in basso. Un cancello
che sbaglia così viene spento dopo due segnalazioni, e un presidio spento è
peggio di uno assente.

---

### 11.4 ⛔ Una `preCondition` di `00_schema`/`20_code` non interroga il CONTENUTO di `80_data`

Presidiato da `scripts/guardrail_precondition_seed.py` in CI. Vale anche per
`70_dati_sistema` (dal 2026-10-09), che gira anch'essa prima di `80_data`: è la fase
dei dati di sistema che il codice legge (oggi il fuso dell'azienda), vedi
[liquibase-setup-workflow](liquibase-setup-workflow.md).

**Il meccanismo.** `changelog-master-v2.yaml` esegue in quest'ordine: vecchia
storia → `changelog-autogen.yaml` (`00_schema` e `20_code`, mescolati per
numero) → `70_dati_sistema` → `80_data` → `85_pgagent` → `90_end`. Quindi un `sqlCheck` che chiede
_«esiste già la riga `RESO_VENDITA` in `config.sorgenti`?»_ dentro `20_code`
viene valutato **quando `80_data` non è ancora passato**.

Su un database di sviluppo la riga c'è da settimane e il cancello passa. In CI
il database nasce vuoto a ogni build, e il migrate muore con:

```text
SQL Precondition failed.  Expected '1' got '0'
```

⚠️ **Non è un caso di bordo**: la corsa che _introduce_ quel seed è esattamente
quella in cui la preCondition non lo trova. È l'**unico** modo in cui una riga
nuova può arrivare in un database ricostruito da zero.

> Il 2026-09-02, ripartita la CI dopo giorni di fermo, il migrate si è fermato
> su `20260820-12-update-fn-available-actions-reso-accrediti`, che pretendeva
> `config.stati_doc_reso` con `codice_interno = 'ANNULLATO'`. Dietro c'erano
> altre **quindici** mine identiche già committate — codici errore, sorgenti,
> tipi entità, stati contabili — una build ciascuna per scoprirle a mano.

**Perché lo si scrive lo stesso, e sembra prudenza.** «Verifico che il codice
errore esista prima di creare la funzione che lo solleva» suona come rigore, ed
è invece un cancello che si chiude da solo. Non serve, e questo è il punto: un
codice errore, un tipo entità, una sorgente si nominano come **stringa** e si
risolvono solo **a runtime** — quando la funzione viene chiamata, cioè quando
`80_data` è passato da un pezzo. Lo stesso vale per un parametro letto dentro
una funzione, e per una vista che fa `JOIN` su una tabella di catalogo: il
`JOIN` avviene quando la vista è **interrogata**, non quando è creata.

⭐ **Il rischio che il cancello descriveva resta vero, ma il posto è un altro.**
«Se `codice_interno` cambiasse, il `CASE` smetterebbe di agganciarsi in
silenzio» è una preoccupazione legittima: si presidia in **pgTAP**, che gira a
`80_data` applicato, non con un `sqlCheck` di migrate.

✅ **Restano legittime**, e vanno tenute, le preCondition su ciò che viene
**prima**: `tableExists`, `columnExists`, `viewExists`,
`foreignKeyConstraintExists`, l'esistenza di una funzione o di un trigger via
`pg_proc`/`pg_trigger`/`pg_views`, l'arità di una funzione. Quelle guardano lo
**schema**, che a quel punto c'è.

✅ Restano legittimi anche due `sqlCheck` che _sembrano_ interrogare dati:

* `expectedResult: 0` — «nessuna riga cattiva». Un database vuoto lo soddisfa,
  e il senso del controllo è proprio quello;
* `onFail` diverso da `HALT` (`MARK_RAN`, `CONTINUE`, `WARN`) — è la forma dei
  **backfill del pregresso**: su un database nuovo non hanno niente da fare e si
  segnano da soli. Non fermano la build, quindi non sono una mina.

⚠️ **Il verso opposto è invece giusto e va tenuto**: un changeSet di `80_data`
**deve** precondizionare su `tableExists`. Lì la dipendenza corre nel senso
dell'esecuzione.

ℹ️ Un changeSet fermato da una preCondition **non lascia traccia** in
`databasechangelog` — le preCondition si valutano prima delle `changes`. Si
corregge il file e si rilancia, senza toccare la tabella di stato.

⚠️ **Limite del cancello, dichiarato**: riconosce le tabelle scritte
**qualificate** (`schema.tabella`) dopo `FROM`/`JOIN`. Un riferimento non
qualificato appoggiato al `search_path` gli sfugge — ed è comunque da non
scrivere.

---

### 11.5 ⛔ Niente DDL né `preCondition` su un trigger che nasce da `ci_apply`

Presidiato da `scripts/guardrail_ddl_su_trigger_automazione.py` in CI.

**Il meccanismo.** I trigger di **audit**, **`tx_id`** e **storico** non li
scrive nessun changeSet: li genera il framework delle automazioni, che gira con
`--contexts=ci_apply` — in CI la **seconda** invocazione di Liquibase, sul
migrate manuale il pgagent la sera. Quindi durante la prima passata una tabella
creata poche centinaia di changeSet prima **non li ha ancora**.

Un `ALTER TRIGGER … RENAME`, o un `DROP TRIGGER` senza `IF EXISTS`, su uno di
quei nomi passa su un database di sviluppo — dove esistono da settimane — e
uccide il migrate su un database ricostruito da zero:

```text
ERROR: trigger "trg_compensazioni_audit_data_user_upd" for table "sistemazioni" does not exist
```

> Il 2026-09-02 il migrate si è fermato su
> `20260822-25-rename-compensazioni-in-sistemazioni`. ⭐ Il fatto era **scritto
> nell'intestazione di quel changeSet**, due paragrafi sopra il difetto: *«una
> tabella nuova non ha i trigger di audit e `tx_id` finché non passa
> `ci_apply`»*. Sapere la regola non basta: mentre si scrive la rinomina si
> guarda il database che si ha davanti, e lì il trigger c'è.

⭐ **E quasi sempre, in quel mondo, l'operazione non serviva.** Le automazioni
lavorano **per pattern**, non per elenco: quando `ci_apply` passerà, la tabella
avrà già il nome nuovo e i trigger nasceranno battezzati bene. Il rischio dei
*due* trigger di audit — quello vecchio più quello nuovo, che scrivono due volte
senza dare errore — esiste **solo dove il nome vecchio c'è già**.
⇒ L'operazione è legittimamente **condizionale**: «rinomina se c'è».

**La forma giusta**: quella singola istruzione va in un **changeSet suo**, con

```yaml
preConditions:
  - onFail: MARK_RAN
  - sqlCheck:
      expectedResult: 1
      sql: SELECT count(*) FROM pg_trigger tg … WHERE tg.tgname = 'trg_<vecchio>_audit_data_user_upd';
```

⛔ **Non una `preCondition` sul changeSet intero.** Con `onFail: HALT` si sposta
solo il punto in cui la CI si ferma; con `MARK_RAN` si salterebbe **tutto** —
la rinomina della tabella compresa — e il database resterebbe sul nome vecchio
in silenzio. `MARK_RAN` è corretto **solo** su un changeSet che fa una cosa
sola, e saltarla è la risposta giusta.

⚠️ **E uno per trigger.** Sono oggetti indipendenti: un unico changeSet con
«esistono entrambi?» salterebbe in silenzio anche uno stato a metà, lasciando
addosso il nome vecchio all'altro.

⭐ **L'esito si presidia in pgTAP, non nel migrate.** L'invariante «nessun
vincolo, trigger o sequenza della tabella nomina ancora il nome vecchio» è il
test 3 di `db/pgtap/pagamenti/test-sistemazioni-registro.sql`, e gira a
`ci_apply` avvenuto — cioè quando la domanda ha una risposta vera. È la stessa
divisione del §11.4.

#### La seconda faccia: la `preCondition` che li conta

Lo stesso difetto si presenta anche **senza DDL**, ed è arrivato dopo:

> Il 2026-09-02 `20260831-71-update-fn-check-registro-disattivabile-sei-guard`
> pretendeva, in una `preCondition`, che i **sei** guard
> `prevent_deactivate_if_children` fossero montati su
> `vendite.registri_fatturazione`. Li genera `dbops.fn_run_automations_attivo`,
> cioè `ci_apply`: durante la prima passata non ce n'è **nemmeno uno**,
> `string_agg` su zero righe dà `NULL`, il confronto è falso e il migrate muore
> con `Expected '1' got '0'`.

⭐ **Ed era un doppione**: il **test 6** di
`db/pgtap/script/test-fn-check-registro-disattivabile-v1.sql` fa la *stessa
identica query* con la stessa stringa attesa — e gira a `ci_apply` avvenuto,
cioè quando la domanda ha una risposta vera. Il rimedio non è renderla
condizionale: è **toglierla**, perché il presidio c'è già dove va.

⚠️ È la stessa divisione del §11.4: *una `preCondition` guarda ciò che viene
prima; un invariante si asserisce in pgTAP.*

✅ Restano leciti: `DROP TRIGGER IF EXISTS`, l'SQL dentro un commento (il
2026-01-30 un changeSet ha lasciato apposta il blocco commentato), qualunque
istruzione in un changeSet il cui `onFail` non sia `HALT`, e una `preCondition`
con `expectedResult: 0` — un database senza automazioni applicate la soddisfa.

⚠️ **Limiti del cancello, dichiarati**: guarda `changes` e `preConditions`, non i
`rollback`; e riconosce i trigger da **due elenchi** — i suffissi dei nomi
generati (`_audit_data_user_upd`, `_gen_tx_id_ins_upd`, `_z90_storico_upd_dlt`,
`_block_deact_upd`) e le sei funzioni-trigger montate dalle automazioni. Sono gli
elenchi a fare da perimetro: un'automazione nuova va aggiunta.

⛔ **E non si è allargato a «qualunque changeSet che nomina una di quelle
funzioni»**: misurato il 2026-09-02, sarebbero oltre cento file, quasi tutti
legittimi — chi monta un trigger a mano su quelle funzioni, o chi le scrive. Un
cancello con quel tasso di falsi positivi si impara a disattivare, e *un presidio
spento è peggio di uno assente*.

---

### 11.6 ⛔ I privilegi dei ruoli batch stanno nel provisioning, mai in un changeSet

Presidiato da `scripts/guardrail_grant_ruolo_batch.py` in CI.

> ⭐ **Dal 2026-10-15 i ruoli batch non esistono più** (brief-db-ruoli-di-sistema,
> fase 4): `zeroerp_batch_fatturazione`, il suo provisioning, il suo controllo e il
> suo pgTAP di postura sono ritirati. Un processo automatico gira come
> `zeroerp_app` con un utente tecnico per azienda. Il cancello resta: un `GRANT`
> a un ruolo che non esiste ferma comunque il migrate, e un ruolo `BYPASSRLS`
> nuovo non si crea. Il resto della sezione racconta perché la regola è nata.

**Il meccanismo.** I ruoli batch headless (`zeroerp_batch_*`) hanno `BYPASSRLS`,
che richiede **superuser**: Liquibase gira come `zeroerp` e quindi non può
crearli. Li crea `scripts/sql/provision_db_role_batch_<job>.sql`, lanciato come
`postgres` — e il workflow lo lancia **dopo** le migrazioni standard, perché
quello script concede *sul perimetro* e le tabelle del perimetro devono
esistere.

⇒ Per tutta la durata del migrate quel ruolo **non esiste**, e un `GRANT` che lo
nomina ferma la pipeline:

```text
ERROR: role "zeroerp_batch_fatturazione" does not exist
```

Su un database di sviluppo il ruolo c'è da settimane e il `GRANT` passa.

⭐ **Ed è anche inutile.** Il provisioning fa `GRANT SELECT ON ALL TABLES` +
`GRANT EXECUTE ON ALL FUNCTIONS` sui 14 schemi applicativi, più
`ALTER DEFAULT PRIVILEGES`: l'oggetto è coperto su ogni ambiente **anche se
nasce dopo**. Misurato il 2026-09-02 — una funzione creata il 31 agosto, senza
nessun grant esplicito, risponde già `EXECUTE = true` per il ruolo batch.

> La regola era già scritta, parola per parola, nell'intestazione di
> `20260727-21-create-vw-indici-ridondanti-prefisso`, dopo lo **stesso identico
> guasto** del 2026-07-27: *«i privilegi dei ruoli batch stanno nel
> provisioning, mai in un changeSet»*. Nei trentasei giorni successivi sono
> stati scritti **39 `GRANT` in 20 changeSet** che la violano, bonificati il
> 2026-09-02. ⚠️ Una regola scritta in un commento la legge chi apre quel file;
> un cancello la legge per tutti.

⚠️ **E il difetto non è visibile mentre si scrive.** Chi aggiunge una funzione al
perimetro batch copia il `GRANT` accanto a quello per `zeroerp_app`, che invece
ci vuole: la riga giusta e la riga sbagliata sono **adiacenti e identiche tranne
il nome del ruolo**.

**Il rimedio è togliere la riga**, non sostituirla. ⛔ E se un ruolo batch ha
bisogno di un privilegio *in più* del perimetro ampio — una `INSERT`, una
`UPDATE` — la sede è il **provisioning**: si aggiunge lì, e si rilancia.

⚠️ **Il perimetro `_perimeter` è duplicato in tre file** — il provisioning che
concede, `check_db_role_batch_*.sql` che verifica, e il pgTAP di postura.
Toccarne uno solo non dà errore: dà falsi positivi altrove. Il 2026-09-02 la
terza lista era indietro di sei tabelle.

**Come si scrive uno script di provisioning.** Gira da superuser, ma le
primitive del framework agiscono solo dove il proprietario dell'oggetto è
`current_user`, e non riconoscono il superuser: dopo aver passato la proprietà
al migratore lo script fa `SET ROLE` al migratore prima di chiamarle, e
`RESET ROLE` dopo. Dentro un blocco `DO $$ … $$` psql non interpola le sue
variabili (`:'nome'`): il valore passa da `set_config(…)` fuori dal blocco e da
`current_setting(…)` dentro. Un passo che dipende da un changeSet è condizionale
(`to_regproc('…') IS NOT NULL`), perché il provisioning si lancia anche a
migrate non concluso. Stampo: `scripts/sql/provision_storico_scope.sql`.

⚠️ **Limiti del cancello, dichiarati**: guarda `migrations_v2` e non la vecchia
storia congelata; e riconosce i ruoli dal prefisso `zeroerp_batch_`.

---

### 11.7 ⛔ In `80_data` convivono tre specie di seed: catalogo, primo impianto e macchina

| Specie | Chi comanda | Il CSV | L'applicazione |
| --- | --- | --- | --- |
| **di catalogo** | il software | riscrive a ogni modifica del file | niente, o solo le colonne che il CSV non porta |
| **di primo impianto** | il software finché nessuno tocca la riga, poi l'installazione | crea le righe che mancano; aggiorna una riga solo finché l'installazione non l'ha modificata | modifica e spegne (`attivo = false`); non cancella le righe nate dal seed |
| **di macchina** | l'installazione | nessun seed | tutto, secondo i suoi guard |

Le prime due specie le descrive questa sezione; quella di primo impianto ha il suo
paragrafo in fondo, [«La specie di primo impianto»](#la-specie-di-primo-impianto).


**Il criterio, e sta sul modello.** Un seed è di **catalogo** se il suo contenuto
è parte del *contratto del software*: vale identico su qualunque installazione, e
il codice lo nomina per `codice_interno`/`codice`. È di **macchina** se descrive
*un'installazione*: anagrafiche, utenti, e tutto ciò che le punta.

⭐ **Il discriminante si deriva, non si elenca**: un seed è di macchina se
**valorizza una FK verso `anagrafiche.*`**. Quelle righe nascono dall'uso, non
dal software: nessun changeSet le crea, e su un database ricostruito da zero non
esistono.

⚠️ **La chiusura transitiva non serve e sarebbe fuorviante**: misurato il
2026-09-02, **181 tabelle** dipendono da `anagrafiche` per qualche cammino di FK.
Conta la citazione **diretta**.

> **Censimento del 2026-09-02** (fatto datato, non premessa). Su **205** mirror
> CSV: **204** di catalogo, **1** di macchina —
> `vendite.registri_fatturazione`, che nomina i `soggetti_ruoli` 72
> (`PGTAPEF202`, fixture pgTAP) e 159 (`EMITEST`, creato a mano).
> Su **74** changeSet in SQL puro: **65** non toccano anagrafiche, **9** sì — e
> quei nove sono di tre nature diverse:
>
> | natura | quanti | su un DB vuoto |
> |---|---|---|
> | **seed di macchina** (utente `tid`) | 2 | creano dati che non hanno senso |
> | **backfill del pregresso** | 5 | `UPDATE` su zero righe → **innocui** |
> | **intestazione registri** | 2 | si fermano: guard *fail-loud* sull'emittente |

⇒ Da marcare sono **cinque-sei file**, non venti. ⛔ **I backfill non si
marcano**: marcare ciò che non fa danno allarga il perimetro senza aggiungere
garanzia, e ogni marcatura è una riga che qualcuno dovrà rileggere.

#### Il meccanismo, e cosa la prova ha detto davvero

Il primo tentativo è stato: marcare `context: dati_macchina` e contare sul fatto
che la CI gira `--contexts="!provision"`.

> 🔴 **Provato il 2026-09-02: NON basta.** Il changeSet marcato è stato eseguito
> lo stesso. Un `--contexts="!provision"` esclude ciò che è `provision`, non ciò
> che ha un contesto qualsiasi.

⇒ Perché il contesto sia un **filtro** e non un'etichetta, va reso esplicito
nell'invocazione:

```text
--contexts="!provision and !dati_macchina"
```

| dove | invocazione | effetto |
|---|---|---|
| sviluppo | `liquibase update` (nessun `--contexts`) | **gira** — il DB di sviluppo resta com'è |
| CI (`ci.yaml`, passata principale) e `scripts/ci-local.sh` | `--contexts="!provision and !dati_macchina"` — ✅ **dal 2026-09-04** | filtrato |
| produzione | la stessa riga, da scrivere nel provisioning | filtrato solo se la riga c'è |
| qualunque invocazione | `--contexts="!provision"` | ⛔ **NON** filtrato |

⚠️ **Dove quella riga manca, `context: dati_macchina` è documentazione, non un
cancello** — e va detto, perché un'etichetta che sembra proteggere e non protegge
è peggio di nessuna etichetta. In CI la riga c'è dal 2026-09-04: fino ad allora
era `--contexts="!provision"`, ed è così che il 2026-09-02 il changeSet marcato è
passato. ⚠️ Fatto datato (2026-09-12): il cancello c'è, ma i seed **SQL** di
macchina censiti qui sopra non portano ancora il contesto — un DB nuovo li
esegue lo stesso.

⭐ **Per i mirror CSV c'è una via che non dipende dal contesto: svuotare il file.**
Un `loadUpdateData` su un CSV di sola intestazione carica zero righe, ovunque, e
non cancella niente su un database dove quelle righe esistono già. È ciò che si è
fatto il 2026-09-02 per `registri_fatturazione.csv` e per i due
`tipi_doc_fiscale_registri*`. Il contesto **serve** invece per i seed scritti in
SQL, che non si possono svuotare.

⚠️ **Un changeSet già applicato non si de-applica** dandogli un contesto: su
sviluppo resta applicato, su un database nuovo non parte. È ciò che si vuole, ma
è controintuitivo abbastanza da doverlo scrivere.

⭐ **E questo NON risolve il CSV stantìo, che è un problema suo.** Riallineare un
mirror al database — `scripts/export_csv.sh -s <schema> <tabella>` — lo rende
*vero*; dichiararlo `dati_macchina` lo rende *seminabile solo dove ha senso*. Le
due cose servono entrambe: un CSV di macchina stantìo resta una mina per chi lo
edita in sviluppo.

#### ⛔ Un CSV esportato deve portare il TOKEN `NULL`, non la cella vuota

`export_csv.sh` esportava con il default di `\COPY`, che scrive un `NULL` come
**cella vuota**. I mirror del progetto leggono invece il **token letterale**
`NULL` (convenzione già in AGENTS §80_data), e la differenza non è di stile:

* su una colonna **numerica** dichiarata `type: STRING` nel changeSet, Liquibase
  rende la cella vuota come `''` e il migrate muore con
  `sintassi di input non valida per il tipo integer: ""`;
* su una **varchar** passa, e scrive `''` dove il database aveva `NULL` — che è
  **peggio**, perché non lo dice.

> Successo il 2026-09-02 su `vendite.registri_fatturazione.utility_id`, subito
> dopo la prima riesportazione.

✅ Corretto nello script: `\COPY (SELECT * FROM t ORDER BY <pk>) TO STDOUT WITH
(FORMAT CSV, HEADER, NULL 'NULL')`. Il giro resta **fedele**: un `NULL` esce come
`NULL` nudo, una stringa davvero vuota come `""`, quindi le due cose restano
distinguibili. ⭐ E l'`ORDER BY` sulla chiave primaria toglie il rumore: senza,
l'export usciva in ordine **fisico** e il diff cambiava a ogni riesportazione
anche a dati fermi.

⚠️ **Audit fatto il 2026-09-02 sugli altri CSV**: 26 hanno una cella vuota su una
colonna non testuale, ma **nessuno è una mina** — in 19 la colonna non è
dichiarata `STRING` (Liquibase la rende `NULL`), e nei 7 restanti è un
`data_update` con `defaultValue: "NOW()"`, che la sostituisce prima di arrivare
al database. Il difetto era nello **strumento**, non nei dati.

#### La specie di primo impianto

**Il caso.** Un mirror `loadUpdateData` in `runOnChange` ricarica ogni colonna di
ogni riga del CSV appena il file cambia, anche per una ragione solo sintattica.
Su una tabella che l'installazione configura dall'interfaccia (un account di
posta, il testo di una mail) il ritocco del CSV cancella la configurazione del
cliente, password comprese.

**Il criterio d'ingresso, sul modello.** Una tabella è di primo impianto se il
CSV le dà il valore iniziale e poi la riga la configura l'installazione. Quattro forme:

* **per riga** (il default): la riga è tutta configurazione dell'installazione,
  tranne la chiave con cui il codice la cerca, che dev'essere già ferma per conto
  suo (`codice_interno` con il lucchetto di colonna). Una riga personalizzata non
  riceve più niente dal CSV, nemmeno una correzione del software;
* **per colonna**: la riga è mista. Ogni colonna è **del software** (la chiave di
  ricerca, le regole che il codice legge: il CSV la scrive sempre, e sulla riga
  nata dal seed l'installazione non la cambia) o **dell'installazione** (il CSV la
  scrive finché la riga è intatta). Una colonna che non sta in nessuno dei due
  elenchi è un difetto, e la regola non rigenera il trigger finché qualcuno non la
  classifica. Fra quelle dell'installazione, le **derivate** (`colonne_derivate`)
  sono le colonne che il database deriva da sé, da una tabella figlia
  (l'impronta della composizione di un preset): quando il software scrive una
  riga personalizzata non si rimettono com'erano, perché le ha cambiate il
  database e la riga deve dire il vero;
* **solo inserimento**: la forma per riga in cui il CSV crea la riga se manca e
  poi non la aggiorna più, toccata o no. Serve quando il CSV porta segnaposto che
  ogni installazione sostituisce (l'host SMTP di esempio);
* **figlia**: una tabella di composizione senza colonna `id`, che non ha una vita
  sua e segue il padre (la composizione di un preset). Il CSV ne scrive le righe
  solo sotto un padre che è una riga di seed intatta; l'installazione le scrive
  sempre, e se il padre se ne accorge (una sua colonna dell'installazione che la
  composizione sposta) il padre diventa personalizzato. Il padre è a sua volta di
  primo impianto, con la colonna `id`.

`meta`, le colonne d'audit e `tx_id` non contano per «personalizzata».

**Il meccanismo.** È una regola del framework delle automazioni
([Automazione DB §4.9](/guide/automazione-db)): una riga nel registro
`dbops.automazione_seed_primo_impianto`, dal suo CSV, e il trigger
`script.trgfn_seed_primo_impianto` lo monta il runner. Chi scrive si riconosce
dalla sessione: il **software** è la sessione del migratore
(`dbops.fn_sessione_del_migratore`), tutto il resto è l'installazione. Le righe
nate dal seed stanno nel registro `dbops.seed_righe`, che l'applicazione legge
soltanto.

⛔ **Una tabella entra in un rilascio precedente al primo ritocco del suo CSV.** Il
trigger nasce dopo `80_data`: un CSV ritoccato nello stesso rilascio in cui la
tabella si iscrive verrebbe ricaricato prima che il trigger esista.

⛔ **Su queste tabelle §11.2 vale a metà.** Il CSV non spegne una riga
personalizzata, e in solo inserimento non spegne nessuna riga di seed: `attivo` è
una colonna dell'installazione. Una riga di seed si ritira dal migratore, con la
porta di manutenzione `zeroerp.allow_seed_primo_impianto_override`, che lascia la
traccia in `dbops.porte_manutenzione_passaggi`.

⚠️ **Su queste tabelle `user_update` dice «l'ultimo che ci è passato sopra»**, anche
il migrate su una riga che non ha cambiato: chi l'ha personalizzata lo dice
`dbops.seed_righe`.

Prima di iscrivere una tabella si legge la struttura e il codice che la usa, e si
scrive se la riga è tutta dell'installazione o mista, con la classificazione delle
colonne; la decide Tid.

---

### 11.8 ⛔ Una postura più stretta per `zeroerp_app` si dichiara nel loop dei grant, non in un `REVOKE`

**Il meccanismo.** `90_end/ci_apply/20260205-41-apply-runtime-grants-ci` è
`runOnChange: true` in `ci_apply` — una *rete che converge*, legittima lì (§11.1)
— e a ogni passata rifà `GRANT SELECT, INSERT, UPDATE, DELETE` a `zeroerp_app` su
**tutte** le tabelle possedute dal migratore in 14 schemi, più `EXECUTE` su tutte
le funzioni. Quindi un `REVOKE` all'applicazione scritto in un changeSet normale
**non tiene**: su un database di sviluppo sopravvive fino al prossimo
`make db-ci-apply` — e sembra funzionare, a lungo — in CI viene annullato **nello
stesso build**, dalla passata `ci_apply` che segue quella che l'ha applicato.

> Trovato due volte. Il 2026-08-17 su una **colonna**
> (`ui.lista_definizione.multi_emittente`, brief perimetro-emittente-liste §11.5):
> lì il rimedio è un trigger, perché il privilegio di tabella copre ogni colonna
> e PostgreSQL non sa esprimere «UPDATE tranne una». Il 2026-09-11 su due
> **tabelle intere**, `dbops.audit_log` e `dbops.error_log`: il brief diceva *«è
> una riga di REVOKE»*, ed era una riga che il loop avrebbe cancellato.

⭐ **Il rimedio, per una tabella intera, è dichiararla nel loop.** In testa al
blocco ci sono gli elenchi: `v_registri_append_only` (tabelle a cui l'app riceve
solo `SELECT, INSERT`, e a cui `UPDATE, DELETE` vengono **revocati** a ogni
passata), `v_tabelle_sola_lettura_app` (solo `SELECT`: scrive una porta del
proprietario — una DEFINER, un seed, il migratore), `v_tabelle_nessun_accesso_app`
(nessun privilegio, nemmeno `SELECT`: la raggiungono solo i verbi DEFINER, e una
vista INVOKER che la legge si romperebbe), `v_schemi_sola_lettura_app`
(lo stesso, per uno schema intero e per i suoi privilegi di default: oggi `storico`,
che scrive solo il trigger dello storico come proprietario),
`v_dbops_scritte_dall_app` (il verso opposto: lo schema `dbops` è in sola lettura,
e l'elenco nomina le tabelle che l'app **scrive**; una tabella nuova di `dbops`
nasce chiusa, e si aggiunge all'elenco solo se la scrive il backend o una funzione
INVOKER), `v_tabelle_senza_delete`
(tutto tranne `DELETE`), e `v_fn_riservate` (funzioni a
cui l'`EXECUTE` è revocato **a PUBLIC e all'app**). Il presidio sta nell'unico
posto che avrebbe potuto annullarlo, e si dichiara come dato — non come un
secondo file che rincorre il primo. Prima degli elenchi c'è un ramo **per tipo**:
le viste e le materializzate ricevono solo `SELECT`, ovunque (§6). ⚠️ I
privilegi di default (`ON TABLES`) non distinguono una vista da una tabella: un
oggetto nuovo nasce col DML all'app fino alla passata `ci_apply` successiva.

⚠️ **Servono comunque TRE sedi, non due** — fino al 2026-09-18 questa riga
diceva «due file», e la terza era scritta solo nell'intestazione del loop
(riga «🔴») e in `provision_zeroerp.sql` (fase post) stesso:

| Sede | Perché |
| --- | --- |
| il changeSet `90_end` **forward** che revoca subito | su dev `ci_apply` non gira da solo: senza, la postura arriva solo quando qualcuno digita `db-ci-apply` |
| il **loop** `90_end/ci_apply/20260205-41`, negli elenchi in testa | a ogni passata `ci_apply` rifà i `GRANT`: senza l'eccezione dichiarata lì, il REVOKE muore nello stesso build |
| **`scripts/sql/provision_zeroerp.sql`, fase `post`** | 🔴 **è l'ULTIMA parola**: in `ci-validate.yaml` (passo «Ruoli di sistema - fase post») e in `ci-local.sh` gira **dopo** `--contexts=ci_apply` e fa `GRANT SELECT, INSERT, UPDATE, DELETE ON ALL TABLES IN SCHEMA …` all'app — riapre in silenzio ciò che il loop ha appena chiuso. Su dev non si vede: il provisioning non si rilancia dopo ogni migrate. Le eccezioni stanno nel blocco «POSTURA DICHIARATA» in coda allo script |

Trovato il 2026-09-11 da `test-registri-append-only-postura-v1.sql` — verde su
dev, rosso sul database ricostruito da zero — che è il presidio che tiene
allineate le tre sedi. ⭐ Ogni postura nuova (un registro in sola lettura, una
tabella senza `DELETE`) si porta dietro il **suo** pgTAP di postura con lo stesso
stampo: è l'unico modo in cui la terza sede non si dimentica.

⚠️ **Le funzioni hanno `=X`.** Per default PostgreSQL concede `EXECUTE` a
PUBLIC su ogni funzione nuova, e un `CREATE OR REPLACE` lo conserva. Revocare
al solo `zeroerp_app` non toglie niente: si revoca `FROM PUBLIC, zeroerp_app`
insieme. Il proprietario esegue sempre; i grant espliciti (ruoli batch, dal
provisioning) restano. ⚠️ Un `DROP` + `CREATE` riporterebbe `=X`: lo vede il
pgTAP di postura, non il migrate.

⛔ **Una `SECURITY DEFINER` non è di PUBLIC** (Tid, 2026-11-29). Gira come il
proprietario: aperta a PUBLIC la chiama ogni ruolo che si connette
(`zeroerp_job`, `zeroerp_log`, quello di domani), non solo l'app, che la riceve
per nome. Nei quindici schemi del loop la chiude il loop stesso, per specie, a
ogni passata `ci_apply`. Fuori dal loop (`maintenance`) il `REVOKE … FROM
PUBLIC` sta nel changeSet che la crea. Un ruolo di sistema che ne ha bisogno la
riceve per nome dal provisioning, fase `post`: oggi `zeroerp_job` su
`maintenance.fn_sveglia_accesa`, il cancello dei passi pgAgent. Le INVOKER
restano di PUBLIC: girano coi permessi di chi chiama. Le DEFINER di `postgres`
sono l'eccezione qui sotto. Il forward che ha chiuso quelle esistenti è
`90_end/20261128-32`; il presidio è `db/pgtap/dbops/test-definer-senza-public-v1.sql`.

⛔ **Una funzione trigger `SECURITY DEFINER` la monta solo il proprietario** (Tid,
2026-12-23). L'`EXECUTE` di una funzione trigger PostgreSQL lo controlla al
`CREATE TRIGGER`, non quando il trigger scatta: chi lo ha la monta su una tabella
sua e la fa lavorare come proprietario, sulle righe che sceglie lui. L'applicazione
una tabella sua la può avere: una temporanea (ha `TEMP` sul database) o una nello
schema `django` (§11.9). Per questo l'`EXECUTE` è tolto **a PUBLIC e all'app**, per
specie e non per nome: i privilegi di default lo danno all'app su ogni funzione
che nasce, e un elenco lascerebbe aperta quella di domani. Le tre sedi sono le
solite: il forward `90_end/20261223-76`, il ramo delle funzioni del loop (la
specie non riceve il `GRANT`), il blocco del provisioning dopo il `GRANT … ON ALL
FUNCTIONS`. Qui non vale l'eccezione delle funzioni di `postgres`: quelle restano
aperte perché qualcuno le chiama, e una funzione trigger non la chiama nessuno.
I trigger già montati continuano a scattare. Le funzioni trigger INVOKER restano
fuori: montate da un altro ruolo girano coi permessi di chi scrive. ⚠️ Su un
database di sviluppo una funzione trigger DEFINER nuova nasce aperta all'app e
si chiude alla passata `ci_apply` successiva: fino ad allora il presidio,
`db/pgtap/dbops/test-trigger-definer-non-montabili-v1.sql`, è rosso.

⛔ **Eccezione: una `SECURITY DEFINER` di `postgres` non si chiude con l'ACL.**
Un privilegio dato al migratore mentre la possiede in prestito non sopravvive
alla restituzione (`ALTER … OWNER` rimappa le voci del vecchio proprietario), e
in `v_fn_riservate` servirebbe anche un `GRANT` esplicito al migratore di CI. La
funzione si difende **nel corpo**: una guardia in testa che legge il chiamante
da **`session_user`** — dentro una DEFINER `current_user` è il proprietario, e
una guardia su di lui è sempre aperta — e solleva `42501` nudo. `EXECUTE` a
PUBLIC resta, e il pgTAP di postura lo **dichiara** `true`. Caso unico al
2026-09-26: `dbops.fn_sync_functions_owner` (brief
registro-owner-e-sync-riservati-al-migratore, presidio
`db/pgtap/dbops/test-sec-functions-owner-riservato-v1.sql`).

⭐ **La postura si asserisce con `has_table_privilege(ruolo, …)` e
`has_function_privilege(ruolo, …)`**, mai con `information_schema.role_table_grants`,
che mostra solo i grant del ruolo connesso ed è verde per sottrazione quando
interroga un altro ruolo. E accanto al catalogo va il **comportamento**: come
app, `UPDATE … WHERE false` deve rispondere `42501` — il permesso si controlla
prima di guardare le righe. ⚠️ Con una colonna che **esiste** su quella tabella
(`SET id = id`): il parser risolve i nomi prima del controllo dei permessi, e su
una colonna assente risponderebbe `42703`, rosso per il motivo sbagliato.

Per **enumerare** i privilegi di un ruolo (il verso «niente oltre l'atteso») si
legge `pg_class.relacl` con `aclexplode(…)` unito a `pg_roles`:
`has_*_privilege` risponde a una domanda per volta. Un `relacl` a `NULL` vuol
dire privilegi di default, e non produce righe.

Precedente: `db/pgtap/dbops/test-registri-append-only-postura-v1.sql`; guida:
[Audit Logging](/guide/messaggi-audit), sezione *Chi può scrivere*.

✅ **Restano leciti** i `GRANT` in più (una vista nuova a `zeroerp_app`, come i
`20260904-*`): il loop li rifà uguali, e un grant idempotente non ha niente da
perdere. È solo il verso **restrittivo** che il loop non sa rispettare finché
non è dichiarato.

---

### 11.9 ⛔ Lo schema `django` è dell'applicazione: i suoi privilegi stanno nel provisioning, e lo scratch non li copia

**Il meccanismo.** Le tabelle di `django` (`auth_user`, `django_session`, …) le
crea `manage.py migrate`, il **secondo** migratore, che gira **dopo** Liquibase.
Per questo lo schema era escluso da `scripts/sql/provision_db_roles.sql` (oggi la fase `post` di `provision_zeroerp.sql`) con la
dicitura *«gestito da Django»* — e Django gestisce il **DDL**, non i privilegi:
nessun changeSet, nessun passo di Django e nessuno script concedeva a
`zeroerp_app` un solo privilegio su `django.auth_user`. Eppure quello schema è
in **testa** al `search_path` del ruolo applicativo, e **sedici** funzioni
plpgsql `SECURITY INVOKER` lo attraversano — `anagrafiche.fn_crea_auth_user`,
`script.fn_crea_utente_tecnico`, `fn_sync_auth_user_is_active`: ogni creazione
di operatore, risorsa umana, utente tecnico, identità.

Sul database di sviluppo il privilegio c'era su tutti e 23 gli oggetti, dato
**a mano** (`zeroerp_app=arwd/titodb`). Su un database ricostruito da zero — la
CI — l'app non poteva nemmeno **leggere** la tabella:

```text
ERROR:  permission denied for table auth_user
```

**47 volte** nel log Postgres della corsa 34723456630 (2026-09-12), **23 file**
morti nel fixture — ogni pgTAP che crea un operatore come app, e ogni fixture
che cerca un `auth_user` con una `SELECT` — quasi tutti in
`baseline-rossi-ci.tsv` come `ERRORE_FIXTURE` con la causa mai letta. Il giorno
in cui due di loro sono stati riscritti e tre nuovi hanno costruito un operatore
sono usciti come «cinque regressioni». I file marcati `pgtap-runner: owner`
erano verdi: `zeroerp` possiede le tabelle che ha migrato.

⭐ **E lo scratch locale non lo vedeva, per costruzione.** `scripts/ci-local.sh`
non ha `manage.py migrate`: **copia** lo schema `django` da dev con
`pg_dump --schema-only`, che emette **anche le ACL** — 22 istruzioni di
privilegio, fra cui i GRANT dati a mano. Lo scratch aveva quindi un privilegio
che nessuno script concede e che la CI non ha: *un metro che copia la risposta
dalla macchina che sta misurando*. È la stessa forma del `GRANT USAGE` su
`maintenance` del 2026-09-09, con un aggravante: lì il privilegio a mano
restava su dev, qui viaggiava.

**Il rimedio, in tre sedi** (2026-09-13):

| Sede | Cosa |
| --- | --- |
| `scripts/sql/provision_zeroerp.sql`, fase `post` | `django` **entra nella whitelist** `_app_schemas`: `SELECT, INSERT, UPDATE, DELETE` su tutte le tabelle, `USAGE` sulle sequenze, e l'`ALTER DEFAULT PRIVILEGES` per chi migra — che copre le tabelle che una migration Django **futura** creerà. Anche `check_db_role_access.sql` smette di escluderlo |
| `ci-validate.yaml` | il passo del provisioning si sposta **dopo `manage.py migrate`**: un `GRANT … ON ALL TABLES` è una fotografia, e deve vedere le tabelle di **entrambi** i migratori |
| `scripts/ci-local.sh` | la copia di `django` diventa `--no-acl` e passa **prima** del provisioning: lo scratch riceve i privilegi dalla stessa sede della CI, non da dev |

⭐ **Il presidio**: `db/pgtap/dbops/test-app-postura-schema-django-v1.sql` —
postura con `has_*_privilege('zeroerp_app', …)`, il default di chi possiede
`auth_user` letto da `pg_default_acl`, e il **comportamento**: come app,
`anagrafiche.fn_crea_auth_user` deve scrivere. ⚠️ Il test del default è rosso su
una macchina il cui provisioning è girato **prima** che `django` fosse in
whitelist (dev, 13-09): il rimedio è rilanciare `provision_zeroerp.sql` (fase post), non
il test.

⛔ **La regola generale**, ed è la terza volta che si scrive (§11.6, il blocco
`maintenance` del provisioning, qui): *un privilegio che esiste su una sola
macchina non è una configurazione, è un ricordo*. Se un pgTAP come app tocca
un oggetto, il privilegio deve stare in una sede che una **installazione nuova**
attraversa — il provisioning, o un changeSet — e lo scratch deve **riceverlo da
lì**, mai copiarlo.

⚠️ **Quarta volta, 2026-09-19 — e stavolta a scoprirlo sono stati i test
Django, non i pgTAP.** Il backend legge `maintenance.job_run_log` direttamente
come ruolo applicativo in cinque punti (processi automatici e corse, riepilogo
giri e liveness, esiti delle corsie di fatturazione), ma il `SELECT` esisteva
solo su dev, dato a mano: nessun changeSet, e il provisioning lasciava
`maintenance` fuori whitelist con un commento che affermava il contrario del
contratto («l'app non ne legge né scrive le tabelle»). Nessuno lo vedeva per
tre motivi che si sommavano: i pgTAP che leggono il giornale come app stavano
in `baseline-rossi-ci.tsv` come `ERRORE_FIXTURE` con la causa mai letta
(`maintenance/test-job-run-registrazione.sql`); i test Django in CI si
connettevano come **owner**, che possiede la tabella; lo scratch riceve i
privilegi dal provisioning, che il `SELECT` non lo dava. Il giorno in cui i
test Django sono passati a `zeroerp_app` (`9c11a485b`, per esercitare la RLS)
sono morti in **sedici** su `permission denied for table job_run_log`. *I test
rossi sono il presidio che ha funzionato, non il difetto.*

⭐ **E la sede giusta NON era la whitelist.** `maintenance` resta fuori: la
whitelist concede SIUD pieno, e il giornale dei job **non si scrive**
dall'applicazione (la porta è `script.fn_job_run_start/end`, `SECURITY
DEFINER`; il canale fuori transazione è `zeroerp_log`). Il blocco `maintenance`
del provisioning concede `USAGE` + il **solo `SELECT`** sul giornale e sulla
sua vista di presidio; `90_end/20260919-08` porta lo stesso grant sui database
già provisionati. Presidio:
`db/pgtap/maintenance/test-app-postura-job-run-log-v1.sql`, che pinna il **no**
(INSERT/UPDATE/DELETE) quanto il sì. ⚠️ Corollario: un `ERRORE_FIXTURE` in
baseline con «permesso negato» va **letto**, non registrato — è quasi sempre
questa regola.

⛔ **Il codice può chiamare dentro `django`, non dipenderne.** Le tabelle di
`django` nascono dopo Liquibase: durante il migrate da zero non esistono. Conta
**quando il riferimento si risolve**: alla `CREATE` (una vista, una FK, una
colonna generata, una funzione `LANGUAGE sql`, un `%TYPE`) il migrate si ferma;
alla prima esecuzione (un corpo plpgsql) no. Da qui:

* una **funzione** che legge `django.*` è plpgsql, e non si converte in
  `LANGUAGE sql`; i tipi delle colonne di `django` si scrivono espliciti (§5g);
* una **vista** non nomina `django.*`: legge attraverso un accessore plpgsql in
  `JOIN LATERAL` (`script.fn_get_auth_user_stato`), che su un id assente
  restituisce zero righe e non solleva;
* una **FK** verso `django.*` sta in `90_end` con `tableExists` e
  `onFail: MARK_RAN`: su un database da zero quella FK non nasce. È un prezzo
  accettabile per una FK, non per un oggetto che qualcuno legge;
* un oggetto che **ricava una regola da quelle FK** (letta da `pg_constraint`)
  è quindi fail-closed quando mancano, con un codice suo. Il suo pgTAP non
  salta: asserisce il ramo del mondo in cui gira, e il mondo si riconosce da una
  FK con `confrelid` = `django.auth_user` fuori dallo schema `django`, non da
  `to_regclass('django.auth_user')`: in CI la tabella c'è e le FK no.
  Precedente: `db/pgtap/dbops/test-credenziale-di-prova-fk-v1.sql`;
* le tre forme che si risolvono alla `CREATE` in `00_schema`/`20_code` (`%TYPE`
  su una colonna di `django`, una funzione `LANGUAGE sql` o una vista che lo
  nomina, una FK fuori da `90_end`) le ferma `scripts/guardrail_forme_changeset.py`,
  regola `django-alla-create`;
* **il ruolo dei job (`zeroerp_job`) non ha `USAGE` su `django`, ed è voluto.**
  Una funzione `SECURITY INVOKER` che legge `django.*` e sta sul percorso di un
  trigger fa fallire con `42501` ogni job che scrive quelle righe. Se la lettura
  è **facoltativa** (una proposta, un livello di una cascata), la funzione
  chiede prima al catalogo, per OID, se la tabella esiste ed è leggibile
  (`has_schema_privilege(n.oid, 'USAGE') AND has_table_privilege(c.oid,
  'SELECT')`, con `IS TRUE`: tabella assente vuol dire zero righe, cioè `NULL`),
  e solo poi fa la `SELECT`. Niente blocco `EXCEPTION`: in un trigger costa una
  sottotransazione per riga. Precedente: `script.fn_get_parameter_di_sessione`.

---

### 11.10 ⛔ `TIMESTAMP` nudo è senza fuso: si scrive `timestamptz`, sempre

Presidiato da `scripts/guardrail_timestamp_senza_fuso.py` in CI (changeSet con
data ≥ `20260920`, sola sezione `changes`, istruzioni `DROP` esenti) e, sul
database vivo, da `db/pgtap/dbops/test-nessun-timestamp-senza-fuso-v1.sql`.

In PostgreSQL `TIMESTAMP` è `timestamp without time zone`: la colonna memorizza
l'orario **locale della sessione che scrive**, senza il fuso. E in questo
progetto le sessioni sono **due**: il backend Django connette con `SET TIME
ZONE 'UTC'` (`USE_TZ = True`, nessun `TIME_ZONE` nel `DATABASES`), psql,
Liquibase e pgAgent con `TimeZone = Europe/Rome`. Lo stesso `now()` scritto in
quella colonna da due sessioni vale **due istanti diversi**, e la riga non
ricorda quale — misurato il 2026-09-20 sulle shadow `storico`, dove la stessa
riga porta anche un `valid_from` `timestamptz`: le righe di `zeroerp_app` erano
avanti di +1h d'inverno e +2h d'estate, quelle di `titodb` coincidevano.

> Il 2026-09-20 la valutazione del modello di dominio (voce V-3) ha contato
> **671** `timestamptz` e **4** senza fuso nel dominio — ma **22** senza fuso e
> **zero** con nello schema `ui`, **8** shadow di `storico` nate prima del
> generatore, due funzioni `as_of` con `p_as_of timestamp` e un `RETURNS TABLE`
> senza fuso. Sanate da `20260920-02` … `-07`; una di esse (`fn_get_iva_override`)
> era anche **rotta** e senza chiamanti, ed è stata ritirata.

⚠️ **Il difetto nasce nel DDL** — `data_insert TIMESTAMP NOT NULL DEFAULT
now()` — e per mesi lo suggeriva questo stesso documento (§7, corretto). Un
`DEFAULT now()` non protegge: `now()` è `timestamptz` e viene **convertito**
alla scrittura. Vale per tutte e tre le sedi di un tipo: colonna, parametro di
funzione, colonna di `RETURNS TABLE`; e in un `DECLARE` la forma giusta è
`%TYPE` sulla colonna, che non può divergere.

⚠️ **Convertire una colonna esistente non è un cast**: `ALTER COLUMN … TYPE
timestamptz` senza `USING` legge i valori col fuso della sessione **che migra**,
cioè di chi lancia il comando. Si dichiara l'orologio con cui le righe sono
state scritte — `USING col AT TIME ZONE 'UTC'` dove scrive solo il backend,
`'Europe/Rome'` dove scrivono seed e sessioni DB, un `CASE` sul ruolo
(`user_insert = 'zeroerp_app'`) dove scrivono entrambi — come fanno
`20260920-02/-03/-04`.

⭐ Se il valore è un **giorno** e non un istante, il tipo è `date`, non un
`timestamp` «tanto il fuso non conta». Le esclusioni si **dichiarano** in testa
al changeSet (`# timestamp-senza-fuso: ammesso — <perché>`) e il cancello le
stampa come debito; non si spiegano solo in prosa.

⛔ **Il mese di un giorno è `script.fn_mese_di`, la fine del mese
`script.fn_fine_mese_di`; `date_trunc` non si scrive.** `date_trunc` non ha una
variante per `date`: PostgreSQL sceglie quella su `timestamptz`, e la data
diventa la mezzanotte nel fuso della sessione, si tronca lì e torna data. Il
risultato coincide, ma il calcolo di un giorno passa da un istante: è `STABLE`,
non entra in un CHECK né in un indice, e dove il giorno viene da
`fn_giorno_operativo` andava scritto `giorno::timestamp`, un timestamp nudo da
dichiarare. La dichiarazione poi si ricopiava da sola: una vista ricreata dalla
sua definizione viva ne riporta il cast (`vw_dash_competenza_attivita`, che
dipende da `vw_lotti_fase`). Le due funzioni fanno solo aritmetica di date, sono
`IMMUTABLE` e il planner le espande nel punto d'uso. Su un **istante**
`date_trunc` tronca nel fuso della sessione: il giorno aziendale è
`fn_giorno_operativo`, e da lì si passa al mese. La fine del mese è
`fn_fine_mese_di` **anche senza `date_trunc`**: `<primo del mese> + interval
'1 month - 1 day'` è la stessa regola quando il primo del mese arriva da una
variabile, e cercare `date_trunc` non la trova. **Sommare mesi** è
`script.fn_mesi_dopo(giorno, n)` (il giorno che non c'è nel mese d'arrivo
diventa l'ultimo), **i mesi di un tratto** sono `script.fn_mesi_del_tratto(dal,
al)`: non si scrivono `make_interval(months => n)` né un intervallo di mesi
(`interval '1 month'`). Una data più un intervallo è un `timestamp` nudo, e
`generate_series(<date>, <date>, interval '1 month')` usa la variante su
`timestamptz`, quindi ogni mese diventa un istante nel fuso della sessione.
Presidio: `scripts/guardrail_forme_changeset.py`, con tre regole:

* `date-trunc`, dai changeSet successivi ai due BB (`20261114-84`);
* `fine-mese-intervallo`, da `20261115-59`;
* `mesi-intervallo`, da `20261115-62`.

pgTAP: `db/pgtap/script/test-mese-di-un-giorno-v1.sql` e
`db/pgtap/script/test-mesi-dal-calendario-v1.sql`.

### 11.11 ⛔ La prima generazione dei changelog (v1) non si tocca

Presidiato da `scripts/guardrail_v1_congelato.py` in CI (decisione di Tid del
2026-10-04).

**Il meccanismo.** `changelog-master-v2.yaml` include `changelog-master.yaml`,
che fa `includeAll` di `baseline/` e `migrations/`: la prima generazione
**rigira a ogni migrate da zero** — in CI e a ogni installazione nuova.
Centinaia di quei file sono `runOnChange: true`, e il cancello del §11.1
guarda solo `migrations_v2/`. Un file v1 modificato ripartirebbe al migrate
successivo **fuori dall'ordine di timeline**, sopra le revisioni v2 più
recenti: è il difetto del §11.1, entrato dalla porta che quel cancello non
vede. Su un DB di sviluppo il file è già eseguito e non si nota niente.

**La regola.** In `baseline/`, `migrations/` e `changelog-master.yaml` non si
aggiunge, non si toglie e non si modifica nessun file. Un cambiamento a un
oggetto nato nel v1 si scrive come changeSet nuovo in `migrations_v2/`, con il
corpo preso dalla doc auto-generata.

**Il presidio.** Il manifesto `db/changelog/v1-congelato.json` porta lo sha256
di ogni file dell'albero v1; il cancello ricalcola e confronta. Un file in più,
in meno o diverso fa fallire la build.

⚠️ **L'eccezione esiste, e si vede.** È già capitato di dover ritoccare la
baseline per far girare la CI su un database nuovo (2026-09-02). Un caso così
si concorda con Tid e si rigenera il manifesto **nello stesso commit**
(`python scripts/guardrail_v1_congelato.py --rigenera`): il diff del manifesto
è la firma del cambio.

---

### 11.12 ⛔ Trappole di scrittura che si vedono solo all'apply

* **La `preCondition` di un ritiro esclude ciò che il changeSet stesso ritira.**
  Un changeSet che toglie più oggetti e pretende «nessuno nomina più la funzione
  ritirata» conta anche il chiamante che sta per togliere: la condizione non è
  mai vera e il changeSet non gira.
* **Niente commenti `--` in una `sqlCheck` scritta come blocco piegato**
  (`sql: >`). Le righe si uniscono in una sola e il commento porta via tutto ciò
  che segue.
* **DML e `ALTER TABLE` sulla stessa tabella, nello stesso changeSet, aprono con
  `SET CONSTRAINTS ALL IMMEDIATE`.** Liquibase gira coi vincoli differiti: un
  `UPDATE` che accoda trigger `DEFERRABLE INITIALLY DEFERRED` seguito da un
  `ALTER TABLE` è rifiutato con «eventi trigger in sospeso».

**Presidio**: `scripts/prova_changeset.py` esegue le `sqlCheck` e prova l'SQL
coi vincoli differiti, come Liquibase. Le `preConditions` valgono per il
database su cui si leggono: quella che conta è la risposta del database che
incontrerà il changeSet.

Due forme in più della stessa famiglia, che all'apply non danno nemmeno errore:

* **Un attributo che Liquibase non conosce non dà errore: sparisce.** `where:`
  esiste solo su `createIndex`: su `addUniqueConstraint` viene ignorato, e nasce
  un vincolo totale. Un `- sql:` scritto dentro la lista `columns:` di un
  `addColumn` non viene eseguito: la colonna nasce, il vincolo no. Un'unicità
  parziale si scrive in SQL esplicito (`CREATE UNIQUE INDEX … WHERE`, §8.4), e
  l'esito si legge nella doc auto-generata della tabella, alla sezione dei
  vincoli. Presidio: `scripts/guardrail_forme_changeset.py`, regola `unique-ignorato`.
* **L'operatore jsonb `?` si scrive `jsonb_exists()`.** In un `sql:` di
  Liquibase un `?` fuori da un corpo dollar-quoted è un segnaposto JDBC e va
  raddoppiato; dentro un corpo `$function$` il raddoppio resta letterale e la
  funzione fallisce alla prima chiamata; in un file pgTAP letto da `psql` il
  raddoppio è un errore di sintassi. `jsonb_exists(x, 'k')`, `jsonb_exists_any`
  e `jsonb_exists_all` valgono identici nei tre contesti, e il frammento si
  sposta dall'uno all'altro senza ripensarci. Presidio: `scripts/guardrail_forme_changeset.py`, regola `jsonb-punto-di-domanda`.:
  ferma le due forme che si rompono, il `?` singolo fuori da un corpo e il `??` dentro.

### 11.13 ⛔ `preCondition` e `MARK_RAN`: che cosa promettono

Una `preCondition` guarda ciò che viene prima (§11.4), e il suo `onFail` decide
che cosa succede quando non lo trova. Le regole che seguono valgono in ogni
fase.

* **Una `sqlCheck` risponde con un numero.** Liquibase legge un boolean come
  `t`/`f`, quindi un `expectedResult: "true"` non è mai soddisfatto. Si scrive
  `SELECT count(*) … WHERE <predicato>` con `expectedResult: "1"`, o `"0"` per
  «nessuna riga cattiva». Presidio: `scripts/guardrail_forme_changeset.py`, regola `sqlcheck-booleano`.
* **La firma di una funzione, in una `sqlCheck`, si chiede con l'arità.**
  `pg_get_function_identity_arguments()` rende nome **e** tipo di ogni
  parametro: confrontata con una lista di soli tipi non combacia mai, e il
  migrate si ferma con «Expected '1' got '0'». La domanda «il changeSet
  precedente è già passato?» si fa con `pronargs`, o con
  `proargtypes::regtype[]` quando l'arità non distingue.
* **`onFail: MARK_RAN` registra il changeSet come eseguito senza eseguirlo**, e
  con `runOnChange: false` non ci si torna più. È la risposta giusta solo dove
  «già fatto» è uno stato legittimo e saltare è corretto (§11.5), mai per
  evitare una scrittura. Su un DDL già idempotente (`DROP … IF EXISTS`,
  `CREATE OR REPLACE`) non si mette nessuna `preCondition`: l'idempotenza la dà
  il comando. Una dipendenza vera si esprime con `HALT`. Se un `MARK_RAN` è
  scattato a torto si corregge in avanti, con un changeSet nuovo, e si ripulisce
  anche il file vecchio, perché da zero deve essere giusto anche lui.
* **Una `preCondition` rossa solo da zero non si rilassa.** Se pretende uno
  stato che sul database di sviluppo esiste perché qualcuno lo ha prodotto a
  mano, a mancare è un passo del changelog: lo si aggiunge in un changeSet suo,
  idempotente (tocca zero righe dove il passo è già stato fatto), collocato
  prima di quello che lo presuppone. Portare il cancello a `MARK_RAN` lascerebbe
  in piedi per sempre lo stato che il cancello vietava.
* **Un oggetto che sul database di sviluppo c'è può non nascere mai da zero.**
  Se il changeSet che lo crea ha una `preCondition` con `MARK_RAN`, il suo
  esito (`exectype`) si legge nel `databasechangelog` dello scratch ricostruito
  dai changelog, non in quello di sviluppo. Prima di un `DROP CONSTRAINT`, un
  `RENAME CONSTRAINT` o un `ALTER SEQUENCE` per nome si censiscono lì tutti i
  nomi del lotto, in un giro solo. `IF EXISTS` si mette solo su ciò che un
  `MARK_RAN` a monte può non aver creato, col perché nell'intestazione.
* **Una famiglia sotto lo stesso `MARK_RAN` si spezza col membro nuovo.** Se più
  changeSet condividono la stessa `preCondition` con `MARK_RAN` (le FK verso una
  tabella che può non esistere ancora, §11.9), un membro aggiunto dopo trova la
  condizione vera dove i fratelli l'avevano trovata falsa, e nasce una famiglia
  a metà. Chi aggiunge un membro verifica lo stato della famiglia su ogni
  database che lo riceverà in modo incrementale, e il pgTAP della famiglia
  asserisce «tutte o nessuna» (`db/pgtap/config/test-fk-auth-user-ponte-django-v1.sql`).
* ⭐ **Le FK del ponte django nascono con `onFail: CONTINUE`, non `MARK_RAN`**
  (Tid, 2026-11-29). La tabella di Django arriva dopo Liquibase: «non c'è
  ancora» non è «già fatto». Con `CONTINUE` il changeSet si salta senza segnarsi
  e nasce al primo migrate dopo `manage.py migrate`. Le FK della famiglia nate
  prima, sotto `MARK_RAN`, le crea `90_end/20261128-31`, che ne porta l'elenco
  chiuso (nome, colonna, regola). Una FK nuova del ponte nasce nel **suo**
  changeSet con `CONTINUE`, e in quell'elenco non entra: non ne ha bisogno.
  Chi chiede «il ponte è nato?» usa
  `script.fn_check_ponte_django_presente()`, non una sua copia.
  Prima di creare una FK in ritardo si contano le righe orfane: con dati già
  in uso, una FK che non si può creare deve fermare il migrate con l'elenco,
  non a metà.

### 11.14 ⛔ Da zero l'ordine è per fase, poi per numero

Su un database ricostruito da zero le fasi girano nell'ordine di §11.4, e
dentro ogni fase i file girano per nome. **La data di un changeSet non dice
quando gira**: un `90_end` di mesi fa gira dopo un `00_schema` scritto oggi. Su
un database di sviluppo, dove ogni changeSet è arrivato nel giorno in cui è
stato scritto, niente di ciò che segue si vede.

* **Un changeSet nomina solo ciò che è nato prima di lui.** Una `preCondition`,
  un `%TYPE` e una DDL risolvono il nome all'apply: l'oggetto deve nascere in un
  changeSet con numero minore, e la cartella non conta, perché `00_schema` e
  `20_code` girano mescolati per numero. Un corpo plpgsql che chiama una
  funzione successiva compila lo stesso: si risolve alla prima esecuzione.
* **Un changeSet di `00_schema`/`20_code` non tocca un oggetto che nasce in
  `80_data` o `90_end`.** Un `COMMENT ON CONSTRAINT`, un `ALTER` o un `DROP`
  senza `IF EXISTS` su un vincolo, un indice, una vista o una colonna creati in
  una fase successiva passa sul database di sviluppo e da zero si ferma con
  «does not exist». L'istruzione va in un changeSet della fase in cui l'oggetto
  nasce, con un nome che viene dopo. Trovato un guasto di questo tipo, si
  censiscono tutti i changeSet scritti con lo stesso criterio, non solo quello
  che ha fermato la build.
* **Un `ADD COLUMN … DEFAULT fn()` chiama la funzione all'`ALTER`.** Per un
  default non volatile PostgreSQL valuta l'espressione una volta, quando la
  colonna nasce, anche su una tabella vuota. Se la funzione legge un dato di
  `70_dati_sistema` o di `80_data`, in `00_schema` quel dato non c'è ancora. La
  forma è: colonna nuda in `00_schema`, valore iniziale nella fase dei dati, poi
  `SET DEFAULT` e `SET NOT NULL` in un changeSet separato (un `SET DEFAULT` non
  chiama la funzione).
* **Un vincolo nuovo passa anche da chi scrive già la tabella.** Tutto
  `00_schema` gira prima di tutto `80_data`: un `CHECK` o un `NOT NULL` che una
  riga di seed soddisfa solo dopo il mirror del suo CSV viene violato
  dall'`INSERT` di un changeSet più vecchio, che quella colonna non la nomina
  (il `NOT NULL` si giudica sulla riga proposta, anche con `ON CONFLICT`). La
  colonna nasce in `00_schema` col suo default, il valore vero arriva dal CSV, e
  il `CHECK` (o il `DROP DEFAULT`) sta in `90_end`. Prima di stringere si
  censisce chi scrive la tabella, in quattro sedi: gli `INSERT INTO <tabella>` di
  `80_data`, le funzioni del database, le fixture dei pgTAP (che scrivono
  direttamente) e il backend. Una fixture che il vincolo rifiuta costruiva una
  riga che il modello non ammette: si corregge la fixture, non si allenta il
  vincolo.
* **Un oggetto si ritira nella fase dell'ultimo changeSet che lo pretende.** Se
  un changeSet di `80_data` o `90_end` pretende l'oggetto (una `preCondition`
  con `HALT`, una DDL senza `IF EXISTS`), un `DROP` scritto oggi in `00_schema`
  gira prima di lui e il migrate da zero si ferma. Prima di un
  `DROP TABLE/COLUMN/FUNCTION` si cercano nelle fasi successive i changeSet che
  nominano l'oggetto; se uno lo pretende, il `DROP` sta nella sua stessa fase,
  con un nome che viene dopo, e lo dichiara in intestazione. Le funzioni-trigger
  montate solo su quella tabella si tolgono nello stesso changeSet, dopo la
  tabella.
* **Prima di togliere una fonte si contano i suoi lettori, non solo si verifica
  il sostituto.** Vale per una tabella, per delle righe di catalogo, per una
  chiave di configurazione. Una `SELECT` da una tabella vuota non è un errore, e
  un `COALESCE` con una costante uguale al dato nasconde il lettore rimasto su
  tutti i casi tranne quello che se ne discosta: è quello da provare. Si cerca
  la **lettura** (`FROM <tabella>`, `params ->> 'chiave'`) nel corpo vivo delle
  funzioni (`pg_get_functiondef`, §5c), nei pgTAP e nei default di colonna, non
  la parola: commenti e sottostringhe danno falsi lettori. Ciò che il censimento
  trova diventa la `preCondition` del ritiro (§11.12).

---

## 12. Capability: le azioni che il database propone all'operatore

> ⭐ **Perché questa sezione sta QUI.** La regola che segue vive da sempre in
> [frontend-standards.md](dev/frontend/frontend-standards.md) e nei building
> block del frontend. Ma **chi la applica per primo è il database**: sono le
> `script.fn_available_actions_*` a decidere se un'azione è proposta, spenta o
> assente, e chi scrive SQL non legge il documento del frontend. Il 2026-08-20
> una decisione DB è stata presa ignorandola — «il bottone resta acceso, tanto
> il messaggio spiega» — e il BE ha dovuto citare la regola per farla
> correggere. La regola non era sbagliata: era **irraggiungibile** da dove
> serviva.
>
> ⚠️ **E il 2026-08-26 è successo di nuovo, in un altro modo.** Questa volta la
> regola era raggiungibile — era scritta qui — ma parlava solo delle azioni di
> **documento**, e il difetto stava su un'azione **per riga**. Trovato di nuovo
> in collaudo, di nuovo da Tid. Da lì il **§12.5**: *una regola che copre metà
> delle forme è una regola che il prossimo applica a metà.*

### 12.1 La regola

> **Permesso ⇒ nascondi. Stato ⇒ disabilita col motivo.**

* Il **permesso** non è qualcosa che l'operatore possa risolvere da solo: una
  voce grigia sarebbe una promessa che non si mantiene. Si nasconde.
* Lo **stato del record** può cambiare — si annulla l'accredito, si aggiunge una
  riga, si sblocca il lotto — quindi l'azione **resta a video, disabilitata, e
  dice perché**. `disabled` + tooltip spiega e resta.

⚠️ **La terza via è la peggiore**: lasciare l'azione **accesa** su qualcosa che
il guard rifiuterà. L'operatore clicca, prende un 409, e scopre il vincolo
sbagliando. Un'azione proposta è una promessa.

⚠️ **E la quarta pure**: togliere l'azione dall'elenco per uno *stato*. Sparisce
senza spiegazione, e chi la cercava non sa se è un permesso, un bug o una
versione vecchia.

### 12.2 Come si scrive, in pratica

Ogni voce di `available_actions` porta la terna:

| Campo | Cosa |
| --- | --- |
| `enabled` | `false` quando una precondizione di **stato** non è soddisfatta |
| `reason` | codice macchina (`DOCUMENTO_SENZA_RIGHE`, `RESO_CON_ACCREDITI`) |
| `reason_key` | chiave i18n del tooltip — **il testo non si scrive in SQL** |

```sql
'enabled',    NOT ( <precondizione_generica> OR <precondizione_specifica> ),
'reason',     CASE WHEN <specifica> THEN 'CODICE_SPECIFICO'
                   WHEN <generica>  THEN 'CODICE_GENERICO' END,
'reason_key', CASE WHEN <specifica> THEN 'dominio.entita.azione_reason.caso'
                   WHEN <generica>  THEN 'common.azione_reason.caso' END
```

Quattro cose da fare bene, tutte già costate:

1. **Il predicato è lo STESSO del guard** che rifiuterebbe. Se divergono,
   l'operatore vede un bottone grigio su un'azione che sarebbe passata — o
   acceso su una che verrà rifiutata. La capability *specchia* la regola, non ne
   scrive una seconda.
2. **`can_change_state` conta anche le azioni disabilitate.** La barra deve
   comparire proprio per mostrare il pulsante grigio: se la si contasse solo
   sulle abilitate, il motivo non arriverebbe mai a video.
3. **Precedenza dichiarata** quando i motivi possono essere più di uno: **lo
   specifico batte il generico**, e si scrive nel corpo. Un ordine non scritto è
   un ordine che il prossimo cambia senza accorgersene.
4. **L'aggancio è su `codice_interno`**, mai su `codice` (§6c/§6d): al primo
   rename fatto dall'utente un `CASE` su `codice` smette di agganciarsi **in
   silenzio**, e il bottone torna acceso.

**Un flag col suo motivo** (`can_genera_reso`, `can_push_commessa`): quando la
capability non dà un'azione ma un booleano, il primo motivo si appiattisce in
chiavi **sorelle** del flag, una per campo dell'oggetto motivo delle
`fn_check_*`:

| Chiave | Cosa |
| --- | --- |
| `<flag>` | `true` se la check non ha motivi |
| `<flag>_reason` | il `reason` del primo motivo; `null` col flag vero |
| `<flag>_reason_key` | la sua `reason_key` |
| `<flag>_reason_valori` | i suoi `valori`, i segnaposti della frase; `[]` col flag vero o con una frase che non ne ha |

⚠️ **I valori non si perdono per strada.** Se la check dà i `valori` e il flag
porta solo `reason` e `reason_key`, il tooltip mostra `{0}` o tace il dato che
spiega il motivo. `_reason_valori` si emette quando la sorgente del motivo ha
valori; un flag la cui sorgente non ne ha mai la aggiunge il giorno in cui la
sorgente li guadagna. Sulle **azioni** la forma resta la terna più `reasons`,
l'array intero.

### 12.3 ⚠️ La `reason_key` è un debito verso il frontend

Una `reason_key` emessa dal database e **assente dai locales** produce un
pulsante grigio col tooltip vuoto — cioè il difetto che la regola voleva
evitare, in una forma peggiore.

È presidiato: `scripts/check_i18n_keys.py` (controllo 4) cerca le `reason_key`
emesse dalle funzioni nella doc auto-gen e assenti da `it.json`/`en.json`, e
**fallisce**. Quindi ogni `reason_key` nuova va **chiesta al FE nello stesso
giro**, non dopo.

⚠️ **Il presidio sbaglia per difetto.** Riconosce una chiave in due modi. Il
primo: sta sulla stessa riga del nome della proprietà, subito dopo la virgola
(`'reason_key', '<chiave>'`; lo stesso per `label_key`, `nessuna_azione_key` e
`avviso_key`). Il secondo: è un letterale negli spazi di nomi `…_reason.` o
`…_avviso.`, ovunque stia, anche passato come argomento a una funzione che
compone il motivo. Una chiave fuori da quegli spazi di nomi, dentro un `CASE`, in
una tupla `VALUES` o sotto un'altra proprietà (`stato_info_key`), non la vede.
L'elenco di ciò che il frontend deve tradurre è
quindi il `COMMENT` della funzione, che dichiara tutte le chiavi emesse: il
rosso del presidio ne è un sottoinsieme.

Namespace: `common.azione_reason.*` per i motivi trasversali (documento senza
righe, indirizzi mancanti), `<area>.<entità>.<azione>_reason.*` per quelli di
dominio (`vendite.reso.annulla_reason.con_accrediti`,
`vendite.ddt.push_commessa_reason.gia_inviato`).

**Un elenco di motivi si deriva dal catalogo solo se il catalogo contiene tutto
ciò che serve a chi lo legge.** Se dà solo la parte macchina e a video serve
anche una frase tradotta, la derivazione emetterebbe una chiave che nessuno ha
tradotto. Lì l'elenco resta scritto a mano, ed è **tenuto da un presidio** che
lo confronta col catalogo e diventa rosso alla prima voce in più (l'elenco delle
figlie in `script.fn_check_registro_disattivabile`).

#### ⚠️ Un motivo che dipende da CHI GUARDA non è un motivo di stato

Quando la precondizione attraversa una tabella con la **RLS**, il conteggio che
la decide cambia con l'operatore: due persone vedono lo **stesso record** col
pulsante in **stati diversi**. È legittimo — la funzione è `SECURITY INVOKER` e
la madre rifiuterebbe comunque — ma il **testo** va scritto con una regola in
più.

⛔ **Il testo non dice all'operatore che esistono dati che non può vedere.** È
la convenzione no-leak di casa: un dettaglio fuori perimetro risponde **404,
identico a un id inesistente**, non «non hai i permessi». Un tooltip che dice
*«alcune righe non sono visibili con i tuoi permessi»* la scavalca — e per di
più manda a chiedere un permesso che quasi sempre non è la cura.

⚠️ **Ma nemmeno un generico «non disponibile»**: è il pulsante grigio e muto del
§12.3, in una forma peggiore perché deliberata.

**La forma giusta**: dire che l'azione non si può fare **da qui** e nominare un
gesto, senza quantificare ciò che è nascosto. Caso reale
(`vendite.resi.annullo_blocco.fuori_perimetro`, 2026-08-26): *«Questo accredito
non si può annullare da qui: non è stato possibile ricostruirlo per intero.
Segnala il reso.»*

⛔ **Dal 2026-12-26 la regola vale anche per il codice, il `reason`, il `dettaglio` e i
`valori`**, quando il motivo nasce da un dato di un'altra azienda: arrivano tutti al client, e un
nome come `…_ALTRI_EMITTENTI` dice già ciò che la frase tace. La check passa il motivo completo a
`script.fn_motivo_fuori_perimetro`, che lo rende intero al solo SUPER_ADMIN e ai processi, e generico
agli altri ([Permessi e autorizzazioni](/guide/architettura-permessi-e-autorizzazioni) §6.5). I motivi
nati prima sono allineati dal 2026-12-26.

⚠️ Vale la pena sapere **quando scatta davvero**: una policy che pretende
la veste `OPERATORE` rende **zero** ogni lettura senza `app.ruolo_applicativo`, quindi il motivo si accende su *tutte* le righe. Il caso più probabile non
è un permesso mancante: è un **contesto di lettura sbagliato**.

### 12.4 Dove vive, e chi non ci è ancora arrivato

Le capability stanno **solo sul DETTAGLIO**, mai per riga di lista: una lista che
chiamasse una `fn_available_actions_*` per riga farebbe N chiamate. Le liste
fanno il gate sui codici che hanno già in riga.

⛔ **E questa frase, da sola, ha lasciato passare un difetto per cinque giorni.**
Dice alla lista *cosa fare* con i codici che ha, e non dice a nessuno che quei
codici **devono esserci**. Un'azione per riga senza nessun codice in riga
rispetta il §12.4 alla lettera e viola il §12.1 per intero. Il seguito è il
**§12.5**, che è la metà mancante.

Le otto funzioni dei documenti, e come dicono il motivo di un'azione spenta:

| Funzione | `enabled` | `reason` + `reason_key` sull'azione | `reasons` (i motivi della check) |
| --- | --- | --- | --- |
| `fn_available_actions_contratto` | ✅ | ✅ | ✅ |
| `fn_available_actions_ddt` | ✅ | ✅ | ✅ |
| `fn_available_actions_offerta` | ✅ | ✅ | ✅ |
| `fn_available_actions_ordine` | ✅ | ✅ | ✅ |
| `fn_available_actions_preventivo` | ✅ | ✅ | ✅ |
| `fn_available_actions_reso` | ✅ | ✅ | ✅ |
| `fn_available_actions_commessa` | ✅ | ⛔ | ✅ |
| `fn_available_actions_lotto` | ✅ | ⛔ | ✅ |

⚠️ Le ultime due non sono mute: un'azione spenta porta in `reasons` i motivi
della sua check (`fn_check_commessa_*`, `fn_check_lotto_annullabile`,
`fn_check_lotto_riportabile_a_draft`, `fn_check_lotto_dichiarabile_inviato`), ognuno col suo `reason` e la sua
`reason_key`. Manca solo la coppia `reason` + `reason_key` sull'azione stessa,
che le altre sei portano accanto all'elenco: chi legge il primo motivo lo prende
dal primo elemento di `reasons`. Chi mette mano alle azioni di commessa o lotto
legga prima questa sezione.

### 12.5 ⭐ Le azioni PER RIGA — la stessa regola, un'altra forma

> **Origine**: collaudo in-app del 2026-08-26. Il pulsante «Annulla
> l'accredito» era **acceso** su un accredito le cui rettifiche erano già
> emesse: l'operatore apriva la dialog, scriveva il **motivo obbligatorio**,
> confermava, e solo lì prendeva il rifiuto. È la «terza via» del §12.1, cinque
> giorni dopo che il §12 era stato scritto per vietarla.

⛔ **Perché il §12 non l'ha fermata.** Parla di `fn_available_actions_*`, che
stanno sul **documento**. L'annullo dell'accredito è **per riga**, non passa
dalle capability, e la regola **non ha attraversato il confine fra i due
livelli**. La regola non era sbagliata né irraggiungibile: era scritta per una
sola delle due forme.

**La regola del §12.1 non cambia. Cambia da dove arriva la terna.**

#### 12.5.1 La forma

| | Azione di **documento** | Azione **per riga** |
| --- | --- | --- |
| chi decide | `script.fn_available_actions_<entità>` | `script.fn_check_<azione>(<id_riga>)` |
| cosa torna | `available_actions[]` con `enabled`/`reason`/`reason_key` | `jsonb` — `[]` se ammesso, altrimenti array **ordinato** di `{codice, reason, reason_key, dettaglio, valori}` |
| come arriva al FE | il detail porta il blob | **due colonne della vista di riga**, il `reason` e la `reason_key` del primo motivo (`NULL` = ammesso), iscritte nel registro (§12.5.7) |
| chi la legge | la barra azioni | il costruttore delle azioni di riga |

```sql
-- La funzione NOMINA i codici, non solleva: sollevare è mestiere della madre.
jsonb_build_object(
  'codice',     'E_ACCREDITO_ANNULLO_NON_AMMESSO',   -- già a catalogo
  'reason',     'RETTIFICA_EMESSA',
  'reason_key', 'vendite.resi.annullo_blocco.rettifica_emessa',
  'dettaglio',  jsonb_build_object('bloccate', v_n_bloccate, 'totali', v_n_rettifiche),
  'valori',     jsonb_build_array(...))               -- gli argomenti del messaggio
```

⛔ **Un `reason` NON porta il prefisso `E_`, che è riservato ai codici a
catalogo.** Il `codice` e il `reason` stanno nella stessa `jsonb` e si somigliano,
ma sono cose diverse: il primo è un errore registrato in `config.codici_errore`
con una policy e un messaggio, il secondo è un **motivo macchina** che il
frontend usa come chiave di lettura.

⚠️ **È una convenzione presidiata solo per caso, e va rispettata a mano.** Il
guardrail `apps/core/tests/test_error_codes_db_policy_guardrail.py` cerca i
letterali `E_*` nei corpi delle funzioni per trovare i codici che il database può
nominare: un `reason` col prefisso `E_` gli arriva come **codice senza policy**, e
il test diventa rosso. Non sa distinguerli, e **non gli si insegnerà** — sarebbe
un'euristica su un letterale dentro un corpo PL/pgSQL, cioè un cancello che
sbaglia in entrambe le direzioni; dopo due blocchi sbagliati qualcuno lo spegne, e
un presidio spento è peggio di uno assente.

⚠️ **Il caso reale, perché l'errore è comprensibile.** Il 2026-08-31
`script.fn_check_annullo_movimento_titolo_iva` emetteva `reason = 'E_UN_ANNULLO'`
— che non nasceva come *«E_ di errore»* ma come **«è un annullo»**, la frase
italiana abbreviata. Due grammatiche che si scrivono uguale. Rinominato in
`RIGA_DI_ANNULLO` (changeSet `20260831-35`).

⭐ **E quando il nome si sceglie, si guardano i vicini.** Nella stessa funzione
viveva già `GIA_ANNULLATO`, che dice il **contrario** — quella riga *è stata*
annullata, contro questa riga *è* l'annullo di un'altra. Due motivi che
differiscono per una parola, su un pulsante spento, si leggono male esattamente
quando conta: si preferisce dire **cosa è** la riga invece di ripetere l'avverbio.

⚠️ **Il `reason_key` invece è un INDIRIZZO, non un valore**: non si rinomina per
inseguire il `reason`. Il frontend rende il testo da lì, quindi cambiarlo costa
due file di `locales` e non compra niente.

**Nel corpo, ogni motivo sta accanto alla sua condizione**: un `SELECT … INTO`
seguito da `IF FOUND THEN RETURN <motivo>`, mai un `FOR … LOOP` col `RETURN`
dentro. Il presidio che associa ogni motivo alla sua condizione
(`db/pgtap/dbops/test-vw-codici-errore-motivo-nominato.sql`) legge il testo
vicino al motivo, e una query lunga fra i due lo rende cieco. I `valori` di un
motivo che non ne ha sono `jsonb_build_array()`.

#### 12.5.2 ⭐ La madre CHIAMA la check — e questo è il punto

Il §12.2 chiede che il predicato sia *«lo STESSO del guard»*. Per le azioni di
riga si può fare **meglio della disciplina**: la madre non riscrive il
predicato, lo **chiama**, e solleva il `codice` del **primo** motivo.

⭐ La differenza vale la riga: un test che chiamasse madre e check e ne
confrontasse l'esito proverebbe che **oggi** coincidono; così si prova che **non
possono divergere**, perché la regola sta scritta in un posto solo. Il presidio
da scrivere non è «gli esiti coincidono», è **«la madre non contiene più il
predicato»**.

⚠️ **L'ordine dell'array è il contratto.** La madre solleva il primo: se l'ordine
divergesse, il tooltip direbbe una cosa e l'errore un'altra — cioè il difetto di
partenza spostato di un passo.

⚠️ **Nessun codice errore nuovo.** La check *nomina* codici già a catalogo. Se
per scriverla servisse un codice nuovo, il difetto è a monte: la madre stava
rifiutando senza saper dire perché.

⛔ **Cambiare un ramo della check è cambiare anche la vista che ne specchia il
motivo.** Dove la vista di riga ricalcola il motivo invece di chiamare la check
non si rompe niente: la lista propone il verbo su una riga che la mutazione
rifiuta, o lo nasconde su una che accetterebbe. Nello stesso giro si cercano il
codice e il `reason` in `docs/it/dbzero/*/views/` e in `db/pgtap` (i test che
fissano quel motivo, non solo quelli del lavoro in corso), e un valore che la
vista non può più produrre si ritira dal vocabolario.

#### 12.5.3 ⛔ Il motivo deve arrivare sulla superficie dove il pulsante VIVE

È l'errore che è costato un changeSet in più, ed è facilissimo da rifare.

La prima consegna aveva messo la colonna sulla **coda accrediti** — la lista che
*sembra* la sede naturale. Ma una riga **esce dalla coda al verbo**: dopo un
accredito completo la riga non c'è più, e la colonna non ha niente da mostrare.
Il pulsante vive nel **drawer del reso**, che è l'unica sede da cui si può ancora
disfare — e quella superficie non aveva una vista affatto.

> **La domanda da farsi prima di scegliere la vista: da dove si preme quel
> pulsante?** Non «quale lista parla di questa cosa».

⭐ Ne è nata `vendite.vw_resi_righe_dettaglio`: le righe del reso erano l'**unico**
dettaglio documento servito da SQL scritto in Python, ed è esattamente il motivo
per cui il motivo di blocco poteva arrivare solo dove non serviva.

#### 12.5.4 ⛔ Non riusare la colonna di un altro verbo

Sulla stessa vista può già esserci un `blocco_codice` che risponde a **un'altra
domanda**. Nel caso reale, `blocco_codice` dice *«non posso accreditare»* e il
suo unico valore — `GIA_ACCREDITATO` — è **esattamente la condizione che
ABILITA l'annullo**. Nella stessa colonna vorrebbe dire *«bottone A spento»* e
*«bottone B acceso»* insieme.

**Un verbo, le sue colonne** (il motivo e la sua chiave, §12.5.7), con un nome che dice quale verbo
(`annullo_blocco_codice`); mai una colonna condivisa con un altro verbo.

#### 12.5.5 ⚠️ Sull'altro lato il campo si chiama `tooltip`

Il §12.3 vale identico: una `reason_key` senza voce nei locales è un pulsante
grigio col tooltip **vuoto**, e `check_i18n_keys.py` lo intercetta.

⛔ Ma c'è un secondo modo di perdere il motivo, e non lo intercetta nessuno: il
contratto delle azioni di riga del frontend ha il campo **`tooltip`**, non
`motivo`. Un `motivo:` sull'azione non lo legge nessuno — misurato il
2026-08-26: il motivo di un pulsante spento **non era mai stato reso**, né su
desktop né su touch, e la chiave i18n mancante non si era mai vista proprio
perché l'etichetta non veniva chiesta.

⭐ *Un campo dichiarato e non letto è peggio della sua assenza: sembra
presidiato.* Chi consegna una `reason_key` nuova **guardi a video** che arrivi:
è l'unico controllo che c'è.

#### 12.5.6 🟠 Il censimento che non esiste

Il §12.4 censisce le otto capability **di documento**. Per le azioni **di riga**
non c'è nessun elenco — ed è il motivo per cui questa è sfuggita.

Prima misura, 2026-08-26, e va letta per quello che è:

| | |
| --- | ---: |
| funzioni `script.fn_check_*` che emettono `reason_key` | **13** su 25 |
| viste che espongono una colonna di blocco per riga | **2** |
| componenti FE che costruiscono azioni di riga | **44** |
| …di cui disabilitano almeno un'azione | 27 |
| …e di questi, passano anche un `tooltip` | **21** |

⚠️ **Cosa questa misura NON prova.** È **per file**, non per azione: un file può
disabilitare un'azione col motivo e un'altra senza, e qui risulta a posto. I 17
file che non disabilitano niente possono essere del tutto legittimi — non tutte
le azioni dipendono da uno stato. *Anche la misura è un programma, e può avere il
suo difetto.*

⭐ **Il numero da guardare è la seconda riga: due.** Due viste in tutto il
progetto portano un motivo di blocco per riga, ed entrambe sono dei resi. Non
dimostra che le altre siano sbagliate; dice che **nessuno ha ancora guardato**.

Il censimento vero — azione per azione, con accanto la sua sede — è il lavoro che
chiude questa sezione, e va fatto **prima** del prossimo collaudo che lo trovi da
solo.

#### 12.5.7 ⭐ Il registro: [`config.azioni_riga`](/dbzero/config/tabelle/azioni_riga)

Dal 2026-10-27 (brief-modello-documento-vendita §15.10) il censimento ha una sede.
Un'azione di riga si **iscrive** nel registro con i suoi tre pezzi: la superficie
(la vista di riga), le due colonne del motivo (`reason` e `reason_key`), la
`fn_check` e il verbo che rifiuta. Il presidio
`db/pgtap/config/test-azioni-riga-registro-v1.sql` li verifica per **ogni** riga:
la vista esiste ed è `security_invoker`, ha le due colonne, **dipende** dalla
`fn_check` (`pg_depend` della regola), e il verbo la **chiama** (§12.5.2). Il
frontend legge dal registro quali colonne mostrare.

**Il verbo, quando l'azione è una scrittura diretta.** Se la tabella si scrive con `INSERT`,
`UPDATE` o `DELETE` e nessuna funzione esegue l'azione, il `verbo` del registro è il **guard**
che la rifiuta: chiama la `fn_check` e ne solleva il primo motivo, e il presidio lo verifica
identico (le righe di listino, `vendite.trgfn_listini_righe_guard_stato`, decisione di Tid del
2026-11-15).

⛔ **Il guard fa da verbo solo per un'azione che tocca sempre una riga** (un'aggiunta, la modifica
o l'eliminazione di una riga data). Un gesto su un insieme («varia i prezzi della versione», «togli
i componenti del kit») può non prendere nessuna riga, e allora il guard non scatta: il pulsante
dice «vietato», la scrittura risponde «fatto, zero righe», e una scrittura successiva (una
traccia nella testata) cade su un altro guard con un altro codice. La regola dipende dai dati. Un
gesto così ha un **verbo** che chiede la `fn_check` per il padre prima di toccare le righe, e
nell'anteprima come nel gesto vero (`vendite.fn_varia_prezzi_versione_listino`, richiesta del BE
del 2026-11-15).

⛔ **Una colonna di blocco composta dal backend non si iscrive**: il presidio non
può verificarla. Il motivo per riga sta in una **vista DB**, e il backend la legge
(decisione di Tid del 2026-10-27, Q-F5). La prima riga del registro è «togli dal
giro», su `vendite.vw_lotti_gruppi_azioni`: prima la colonna la componeva il
repository del backend.

⚠️ **Le azioni di riga che esistono già non sono ancora iscritte** (gli accrediti
dei resi del §12.5.3, le 13 `fn_check` della tabella sopra): l'iscrizione è il
lavoro di quando ciascun documento viene portato al modello.

### 12.6 ⭐ Un picker propone ciò che il guard accetta — leggendo la stessa check

Un **picker** (la tendina o la ricerca che propone i valori di un campo) è la
stessa domanda del guard che giudicherà quel campo, fatta **prima** della
scrittura. Se le regole le sceglie la maschera che apre il picker, ogni maschera
ne tiene una copia, e le copie divergono dal guard: il picker propone un valore
che poi viene rifiutato, o nasconde un valore che il database accetterebbe.

**La regola**: il picker di un campo giudicato da un guard è una **funzione di
lettura nel database** che chiama la **stessa** `fn_check_*` del guard. Il
chiamante passa il contesto (il documento, il tipo di riga), mai i filtri.

* Un valore escluso **resta** nell'elenco col suo motivo (il primo, quello che il
  guard solleverebbe), dopo gli ammessi: chi lo cerca sa perché non può usarlo.
  Come mostrarlo lo decide il frontend (§12.1: uno stato si disabilita col
  motivo).
* Il contesto è **quello che giudica il guard**: per una riga, la testata
  **salvata** (il suo id), non i valori del form. Valori del form solo quando la
  cosa giudicata non esiste ancora (la testata in creazione).
* ⚠️ **Molti candidati, un documento.** Il guard giudica una riga; il picker
  giudica tutti i candidati della ricerca. Se la check rilegge il documento per
  ogni candidato, il costo cresce col prodotto. Si divide la check in due metà —
  il **contesto** del documento (letto una volta) e i **motivi** di un candidato su
  quel contesto — e la firma di sempre le compone, per i guard. Le regole restano
  in un posto solo: si sposta la lettura, non il giudizio.

Precedenti: `vendite.fn_listini_selezionabili` (il listino della testata, sui
valori del form) e `catalogo.fn_articoli_ammessi` (gli articoli di una riga,
sull'id della testata, con la check divisa in `script.fn_articolo_riga_contesto`
e `script.fn_check_articolo_riga_su_contesto`; brief-db-articoli-ammessi-per-documento).

---

## 13. Prestazioni: la forma di funzioni e query

Le regole di questo capitolo valgono per **ogni** funzione e vista, non solo per
le funzioni di scope (§10.3) o per gli indici (§8). Il racconto, il metodo
d'indagine e la mappa di ciò che il database fa da solo stanno nella guida
[Un database che resta veloce](/guide/database-che-resta-veloce); le statistiche
in [Le statistiche del planner](/guide/statistiche-del-planner).

⛔ **La regola zero vale qui più che altrove.** Il lavoro sulle prestazioni è
fatto di misure, e la tentazione è lasciare che decidano. Una misura **trova** il
difetto e **conferma** la cura; la cura si scrive sulla **forma** — «si ricalcola
per riga», «la policy gira su tutta la tabella», «il piano tiene i rami di due
modi» — e regge a qualunque volume. ⛔ Mai «oggi sono 300 righe, basta così»; mai
una soglia di tempo come criterio di accettazione. Nei documenti e nei pgTAP un
tempo si scrive come **fatto datato**: data, macchina, ruolo.

### 13.1 ⛔ Si prova come applicazione, mai da owner

L'owner non passa dalle policy: il planner gli costruisce un altro piano, spesso
migliore — il `LIKE 'k%'` che da owner diventa un range sull'indice e sotto
policy no (§8.5-bis), il join che da owner è un hash e come app un nested loop
(§13.3). **La prova da owner mente.** Si misura col ruolo `zeroerp_app` e il
contesto GUC di un utente vero, in `BEGIN … ROLLBACK`.

⚠️ E si misura **il chiamante reale**, non solo la funzione: lo stesso corpo
chiamato con un letterale e chiamato con una colonna o un parametro produce piani
diversi (§13.4, §13.5). Il JIT della lineage (2026-10-11) si è visto dal pgTAP
lento, non dalla funzione misurata da sola.

⛔ **Il corpo di una funzione eseguito come query prova le righe, non il
piano.** Con i parametri sostituiti da letterali il planner pota rami e sceglie
accessi che dentro la funzione non sceglie, nei due versi: nasconde un difetto
vero e ne inventa uno che non c'è. Il banco serve a dimostrare che il risultato
non cambia: `EXCEPT ALL` nei due versi fra corpo vecchio e nuovo, **per seme** e
non solo nel modo «tutte», più una mutazione che il confronto deve vedere; due
conteggi uguali non lo dimostrano. Il piano si legge con `EXPLAIN (ANALYZE)`
sulla funzione applicata, guardando `loops` e il tempo del nodo di testa di ogni
CTE, non i buffer cumulati. Per una **vista** il banco vale anche per il piano:
è una macro, e la sua definizione eseguita come app ha lo stesso piano.

⚠️ **La durata si misura leggendo le colonne**, non con `count(*)`, e
confrontando corpo vecchio e nuovo: un pgTAP verde non dice niente sul tempo.
Vale prima di tutto per chi riscrive una funzione che gira su tutto il database.

### 13.2 ⛔ Ciò che non dipende dalla riga si calcola una volta

Il difetto più frequente, e il più caro, è un calcolo che **si ripete per ogni
riga** con la stessa risposta. Tre forme:

| Forma | Perché si ripete | Cura |
| --- | --- | --- |
| `LEFT JOIN` a una vista che calcola tutto (es. la lineage di tutti i documenti), filtrata per chiave | il filtro non scende dentro la ricorsione; sotto policy il planner stima poche righe e sceglie un nested loop | seminare la funzione con le chiavi che servono, oppure leggere la vista **una volta** in una CTE `MATERIALIZED` |
| `LEFT JOIN` a una tabella sotto policy, o a una funzione che restituisce righe, dentro una funzione SQL incorporata | sopra una CTE non ci sono statistiche; come app finisce lato interno di un nested loop e la policy si rivaluta per riga × righe | CTE `MATERIALIZED` letta una volta, e il join su quella |
| un valore che dipende solo da **chi** guarda (perimetro, veste, emittente) calcolato dentro la funzione chiamata per riga | una plpgsql è opaca; una SQL con una sottoquery nel corpo non si incorpora | sottoquery scalare **non correlata** (`InitPlan`), passata come argomento — la forma è in §10.3 |

Precedenti: `brief-db-liste-documento-lineage-lenta` (la prima),
`fn_ddt_push_diagnosi` → `fn_partite_merce` (la seconda),
`fn_scope_ef_perimetro` (la terza).

⛔ **La terza forma arriva anche per la strada della RLS.** Una `fn_check_*`
`SECURITY INVOKER` che legge tabelle sotto policy, chiamata in `LATERAL` su una
lista, ricalcola il perimetro **a ogni chiamata**: ogni sua istruzione interna è
un'istruzione a sé, con i suoi `InitPlan`. §10.3 resta rispettata alla lettera, e
il perimetro torna lo stesso a essere calcolato per riga. Nessun presidio sulle
policy lo vede. **Cura**: lettura e giudizio in due metà. La metà di giudizio
riceve ciò che la lista ha già letto (la riga della testata, `p_x schema.tabella`)
e non legge niente sotto perimetro. La firma per id legge sotto RLS, tiene il 404
no-leak e delega: la usano il guard e il dettaglio, mentre la lista chiama la
metà. Le regole restano in un posto solo. Precedente:
[`fn_check_riga_contabile_eliminabile_su_distinta`](/dbzero/script/manual/fn_check_riga_contabile_eliminabile_su_distinta)
(`20261021-62/-63`, nota del BE del 2026-10-21).

**Altre forme dello stesso difetto, e due cure che non lo sono**:

* ⛔ **Una colonna che si mostra soltanto non sta in una `LATERAL`.** Ciò che nasce
  in un `JOIN LATERAL`, o nello stesso aggregato di una colonna su cui si filtra,
  si calcola per ogni riga della lista, anche se la pagina ne mostra 50. Scritto
  come sottoquery scalare nella lista delle colonne, PostgreSQL lo rimanda a dopo
  `ORDER BY … LIMIT`, e torna a calcolarlo per tutte solo se la query filtra o
  ordina su di lui. Il presidio conta i **giri** del piano (`Actual Loops`) con una
  pagina più corta della lista, non i tempi. Caso: `anagrafiche.vw_accessi_altri`
  (`20261211-07`), `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1`.
* ⛔ **Un filtro su quella colonna scende sotto le condizioni della lista.** La
  sottoquery scalare dipende dalla sola chiave della tabella di partenza, e il
  planner porta il filtro sulla scansione di quella tabella, sotto i join e le
  esclusioni che fanno la lista: la funzione gira per ogni riga di partenza,
  anche per quelle che la lista non mostrerà. **Cura**: le condizioni della lista
  in una sottoquery nel `FROM` recintata da `OFFSET 0`, le colonne care sopra.
  ⛔ Non una CTE: una vista con una CTE non si fonde nella query che la legge, e
  le sottoquery scalari tornano a calcolarsi per ogni riga prima del `LIMIT`.
  Il prezzo, da dichiarare: un filtro su una colonna qualunque si applica alla
  lista già calcolata. Caso: `20261217-33`, stesso presidio, test 13 e 14.
* ⛔ **La terza forma nasce anche in una vista.** Una `LATERAL`, o una CTE letta
  una volta sola, che chiama la funzione nuda viene appiattita: la chiamata
  finisce nel `Filter` della tabella, per ogni riga, e la stima crolla come in
  §10.3. Una CTE letta due volte invece si calcola una volta. La sottoquery
  scalare si scrive **dentro** la `LATERAL`:
  `CROSS JOIN LATERAL (SELECT (SELECT fn_perimetro(…)) AS ids) p`. ⚠️ Nel testo
  la forma nuda comincia già con `( SELECT`: si riconosce solo dal piano.
  Presidio: `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, test 9.
* ⛔ **Una `LATERAL` senza `FROM` non calcola «una volta» ciò che espone.**
  `CROSS JOIN LATERAL (SELECT fn(x.id) AS v) c` viene appiattita, e la funzione
  si ricopia in **ogni colonna** che nomina `c.v`: tre colonne, tre chiamate per
  riga, con le stesse risposte. Se la funzione legge tabelle, si ferma
  l'appiattimento con `OFFSET 0` in fondo alla `LATERAL`. Per un'espressione di
  sole colonne (un `CASE`) non serve: ricopiarla non costa.
  Caso: `vendite.vw_dash_competenza_gruppi` (`20261209-36`).
* **Una funzione usata come filtro nel join fra due CTE** si rivaluta per ogni
  coppia di righe: sulle CTE il planner non ha statistiche. Il predicato
  calcolato dalla funzione diventa una colonna della CTE di base,
  `AS MATERIALIZED`, e i join confrontano il valore.
* **Una funzione `LANGUAGE sql` che restituisce molte colonne e contiene una CTE
  costosa**, chiamata per riga, viene incorporata e rifà la CTE per ogni colonna
  letta: si scrive in plpgsql.
* **Una vista che cerca testo nei corpi delle funzioni** estrae una volta, da
  ogni corpo, i nomi e i letterali che le servono, e poi fa un join per
  uguaglianza: un test testuale per coppia (tabelle × funzioni) è un prodotto
  cartesiano di regex. Per la stessa ragione un ciclo plpgsql carattere per
  carattere si riscrive a token.
* ⛔ **La CTE `MATERIALIZED` si semina con le chiavi in gioco**
  (`WHERE id = ANY (SELECT DISTINCT <chiavi>)`), non leggendo l'insieme intero:
  letta intera costa una volta sola, ma fa pagare l'anagrafica completa anche
  alla lettura di un documento.
* ⛔ **Togliere il recinto non è la cura**: senza `MATERIALIZED` il planner pota
  la catena per chi non la legge e la riesegue per riga per chi la legge. In una
  vista si recinta anche la `SELECT` finale, o resta lei la parte calcolata per
  riga.

### 13.3 ⛔ Un cast o una funzione nel join verso una tabella sotto policy

Sotto RLS una condizione di join entra nell'indice solo se è **leakproof**
(§8.5-bis vale anche per i join, non solo per i `WHERE`). Un join come `p.uid =
x.chiave_testo::uuid` non lo è: il cast resta un filtro sopra la policy, e la
tabella si legge tutta. La chiave si converte **prima**, in una CTE
`MATERIALIZED`, e il join confronta tipi uguali. È anche la ragione per cui la
provenienza ha colonne tipizzate (§6e): una chiave nel suo tipo non chiede cast.
Caso: `vendite.fn_documento_lineage_archi` (`20261011-92`), quando la provenienza
era ancora una chiave in testo. ⛔ Vale anche al contrario: `c.id::text = chiave`
mette il cast sulla **colonna** e la chiave primaria non serve più. Si converte il
testo, mai la colonna (`vendite.vw_dash_commesse_respinte`, `20261209-35`).

### 13.4 Il piano generico: `plan_cache_mode` sulla funzione

Una funzione plpgsql tiene in cache il piano di ogni istruzione. In modo `auto`,
dopo cinque esecuzioni, confronta il costo **stimato** del piano generico (che
non conosce il valore del parametro) con quello dei piani su misura, e se il
generico le sembra più caro **ripianifica a ogni chiamata**. Con una query grande
— tipicamente una plpgsql che chiama con un parametro una funzione SQL
`BEGIN ATOMIC` che si incorpora — la sola pianificazione costa decine di
millisecondi, e il piano su misura spesso non è nemmeno più veloce.

**Cura**: `ALTER FUNCTION … SET plan_cache_mode = force_generic_plan` sulla
funzione **chiamante**. Su una funzione `LANGUAGE sql` la clausola `SET` la rende
**non incorporabile**: si pianifica dentro di sé, una volta per sessione.

⛔ Il piano generico non conosce i valori: una forma che regge solo coi valori
noti (un range con bordi calcolati) lì crolla — §8.5-bis, rev 2026-10-10, e la
forma che regge (uguaglianza su una colonna di base).

⛔ **Non si mette «per igiene».** La clausola è la cura di una forma precisa
(query grande, chiamata con un parametro, generico stabile), verificata come app
confrontando `auto` e `force_generic_plan` di sessione su un ciclo di chiamate.
Dove le due modalità costano uguale, il difetto non c'è e la clausola non serve.

### 13.5 Il JIT: `jit = off` dove il piano tiene i rami di più modi

Sopra `jit_above_cost` PostgreSQL compila le espressioni del piano in codice
macchina. Ripaga su una query lunga; su una chiamata breve la **compilazione
costa più della query**, e la paga a ogni esecuzione. Il caso tipico è una
funzione SQL con più modi in `UNION ALL` (per seme / tutti): con un seme
letterale il planner pota i rami dell'altro modo, con un seme **non costante**
(una colonna esterna, un parametro) li tiene tutti, il costo stimato supera la
soglia e la compilazione costa secondi — **anche a database vuoto**, perché
dipende dalla stima, non dalle righe.

Due cure, secondo l'oggetto:

* **sulla funzione**: `SET jit = off` (con `plan_cache_mode`, §13.4) —
  `fn_documento_lineage_nodi`/`_archi`, `20261011-67`;
* **sulla stima**: se il costo stimato è gonfiato da una cardinalità sbagliata
  (§13.6), si corregge quella, e la vista torna sotto soglia da sola —
  `dbops.vw_funzioni_check_codici`, `20261010-43`. Il presidio asserisce il
  costo stimato sotto la soglia di default, non il testo del filtro.

### 13.6 Dichiarare costo e cardinalità: `COST` e `ROWS`

Il planner non guarda dentro una funzione: per il suo costo usa `COST` (default
100) e per le righe che restituisce `ROWS` (default 1.000 per una funzione che
restituisce un insieme). `ANALYZE` non li tocca mai.

* **`COST`**: una funzione che legge tabelle ed è chiamata per riga dichiara il
  suo prezzo vero — le funzioni di scope e quelle che chiamano, §10.3.
* **`ROWS`**: una funzione che restituisce righe dichiara l'ordine di grandezza
  vero. Le funzioni di sistema sbagliano anche loro (`regexp_matches` dichiara
  10, `regexp_split_to_table` 1.000): dentro una vista che le moltiplica la stima
  esplode. Cura: un wrapper che dichiara la cardinalità vera —
  `dbops.fn_regexp_occorrenze` (`ROWS 1`).

Conta l'ordine di grandezza, non la cifra: `COST` e `ROWS` non forzano un piano,
danno al planner il prezzo vero.

⚠️ **Una vista che legge il catalogo (`pg_proc`) non ha una stima che dipende
solo dalla sua struttura**: dipende dalle statistiche del catalogo, che
l'autoanalyze aggiorna coi suoi tempi. Un presidio sul costo stimato che diventa
rosso dopo un apply si giudica togliendo il lavoro in una transazione annullata
e rimisurando: se la stima non si muove è la statistica, e la cura resta
dichiarare la cardinalità vera. Il wrapper che dichiara `ROWS` è **plpgsql**:
una `LANGUAGE sql` viene incorporata e il suo `ROWS` ignorato. Per dividere un
testo si usa `unnest(regexp_split_to_array(…))` al posto di
`regexp_split_to_table`. ⚠️ Abbassare una stima può cambiare il piano in peggio
(una `LATERAL` rieseguita per coppia): l'estrazione va in una CTE
`MATERIALIZED`, e la tenuta si prova forzando il prefiltro a stimare di più.

### 13.7 ⛔ Le proprietà invisibili nel corpo si ripetono a ogni `CREATE OR REPLACE`

`COST`, `ROWS` e le clausole `SET` (`plan_cache_mode`, `jit`, `search_path`)
non stanno nel corpo della funzione. Un `CREATE OR REPLACE FUNCTION` che non le
ripete le **riporta al default**, con risultati identici: nessun test di
comportamento se ne accorge, se ne accorge solo il tempo. Per questo:

* il changeSet nuovo di una funzione le prende dalla **doc auto-generata**
  insieme al corpo (AGENTS.md: mai da uno YAML), e le ripete tutte;
* ognuna ha il suo **presidio pgTAP**, che la pretende per nome:
  `script/test-plan-cache-mode-piano-generico-v1` (`plan_cache_mode` e `jit`),
  `script/test-policy-funzioni-cost-v1` (`COST` delle funzioni di policy),
  `dbops/test-vw-funzioni-check-codici-sotto-jit-v1` (la stima sotto il JIT),
  `vendite/test-srf-una-riga-rows-v1` e `script/test-rows-una-riga-token-e-totp-v1`
  (`ROWS 1` delle funzioni che rendono una riga).
  Una funzione che riceve la clausola si aggiunge al suo presidio nello stesso
  giro.

Lo stesso vale per `security_invoker` sulle viste: un `CREATE OR REPLACE VIEW`
che non lo ripete lo perde, e la vista esce dal perimetro RLS. Presidio:
`rls/test-rls-viste-security-invoker`.

⛔ **Prima di un `CREATE OR REPLACE` si confrontano gli attributi vivi, non solo
il corpo.** Oltre a `COST`, `ROWS` e `SET` (`procost`, `prorows`, `proconfig`)
contano `SECURITY DEFINER` (`prosecdef`), volatilità (`provolatile`), `PARALLEL`
(`proparallel`), proprietario e privilegi (`proacl`): si leggono da `pg_proc`
prima e dopo l'estratto, in transazione annullata, e devono cambiare solo quelli
che il changeSet dichiara di cambiare. Se un altro lavoro ha toccato la stessa
funzione dopo l'ultima rigenerazione della doc, fa fede il vivo. Il segnale che
un corpo è stato ricostruito da uno YAML: `changes` e `rollback` portano la
stessa generazione del corpo. Il changeSet che ha disfatto qualcosa non si
corregge: se ne scrive uno nuovo, il cui `rollback` torna allo stato che ha
trovato, non più indietro.

### 13.8 ⛔ Tre forme di filtro e di firma che il planner non piega

* **Un `OR` fra due chiavi vale contro una tabella, non contro una vista
  `UNION ALL`.** Contro una tabella la provenienza (§6e) si incontra con
  `sorgente_tipo_id = t AND (sorgente_id = x OR sorgente_uid = y)`: il planner
  combina i due indici parziali. Contro una vista `UNION ALL`
  (`script.vw_stato_sorgente`) lo stesso `OR` su due colonne diverse non scende
  nei rami, e ogni tabella-documento si legge per intero. Lì si scrive **un ramo
  per chiave**, ognuno con la sua uguaglianza (`UNION ALL` nella `LATERAL`, o
  due `RETURN QUERY` in plpgsql). Si verifica sul piano, non sul tempo.
* **«Nullo = tutti» non si scrive `p IS NULL OR col = ANY (p)`.** Con un
  parametro non costante (una colonna in `LATERAL`, un parametro plpgsql in
  piano generico) il ramo `IS NULL` non si semplifica e l'`OR` diventa un
  filtro: scansione intera per riga. O il parametro è obbligatorio e «tutti» lo
  costruisce il chiamante, o i due modi stanno in `UNION ALL`: il ramo
  `WHERE p IS NULL` non nomina colonne, diventa un filtro valutato una volta e
  non scandisce quando è falso. `STRICT` non dà lo stesso risultato. Si prova
  con `EXPLAIN` nella forma di chiamata reale (§13.1).
* **Una funzione che compone un valore riceve i valori, non l'id della riga.**
  La «sede unica» di un numero di documento o di un'etichetta scritta come
  `fn(p_numero, p_serie)` è `IMMUTABLE` e `LANGUAGE sql`: il planner la
  incorpora nella vista, e si prova senza costruire niente. `fn(p_id)` rilegge
  la tabella a ogni riga. ⛔ `STRICT` non si mette per igiene: annulla il
  risultato appena un parametro è `NULL`, e se quel `NULL` è un caso normale (la
  fattura senza serie) spegne metà della regola. Dove conta, un pgTAP asserisce
  `pg_proc.proisstrict`. Precedente: `vendite.fn_numero_documento_fattura`.

---

*Documento riassuntivo delle best practice SQL per lo sviluppo e la manutenzione di Zero ERP.*

---


---
{% include-markdown "signature-core.md" %}
