# Migliorie generali da test valutazione

## ⏭️ Chi riparte — aggiornato al 2026-12-11

**Riparte: Tid** con l'apply di `20261210-55` e dei due CSV (riga 1): il cancello B-7 è deciso e corretto, e torna verde
quando questo lavoro è su `Tito-dev`. Fino ad allora la suite pgTAP in CI non gira. Poi il **team BE** (riga 1-bis) e il
**team DB** sui rossi noti. **Tid** ha anche le decisioni che tengono ferme D7 e D31. L'ultima corsa intera,
`48533048877` (10-12, `b16b53f75`, merge della PR #417), dà 14 rossi su 1.238, tutti noti: le 2 regressioni dell'08-12
sono chiuse. La scorecard di §5 è del 10-12.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | Tid, poi team DB | Il cancello B-7, deciso da Tid l'11-12. `E_MAG_CHIAMATA_NON_VALIDA` resta solo guard di parametro: il movimento che non è un'uscita, in `magazzino.fn_consuma_blocchi`, prende `E_MAG_USCITA_NON_VALIDA` (`TECNICO`). `E_MAG_STORNO_INCOERENTE` prende la classe `PARAMETRO` in baseline: la causale di storno senza originale è G1-f della revisione di `magazzino`, stesso significato. Tolti i 4 rientrati. Scritto e provato sullo scratch. Restano l'apply, la doc rigenerata e la conferma della CI | `20261210-55`, `db/baseline-codici-errore-famiglie.tsv` | — |
| 1-bis | team BE | Rigenerare `error_policies_generated.py` (`./manage-env.sh genera_error_policies`): entra `E_MAG_USCITA_NON_VALIDA`, e con lui i codici del giro 4 di `magazzino`, che mancano ancora. Aggiungere la frase di `E_MAG_USCITA_NON_VALIDA` in `error_messages_fallback.py` | `backend/apps/core/services/` | l'apply della riga 1 |
| 2 | team DB | L'indice ridondante `ix_vendite_preventivi_righe_preventivo_id`: lo copre `uq_preventivi_righe_riga_nr`, nato con `20261208-08` | `dbops.vw_indici_ridondanti_prefisso` | — |
| 3 | team DB | D7: i rossi noti della CI (14: 11 `ASSERZIONE`, 3 `ERRORE_FIXTURE`), uno per uno | §3 D7 | — |
| 4 | Tid | D7: i test legati a dati di macchina; il ramo «ultimo SUPER_ADMIN» | §3 D7 | — |
| 5 | Tid | D31: le sorgenti di orario e consumo (le domande le prepara il team DB) | §3 D31 | le sorgenti |

Decisioni aperte di Tid: righe 4 e 5. Lavoro da committare: la riga 1.

> **Ultima revisione: 2026-12-11** (testata e righe B-7; il 10-12 testata, §3 D7, checklist e scorecard di §5; il corpo di D8, D9, D11 e D31 è del 2026-11-14). Valutazione dello strato DB, aperta
> il 2026-09-08. Qui sta
> **solo ciò che è vivo**: chi riparte, i difetti aperti (§3), cosa non è un difetto (§4), la
> scorecard (§5) e la checklist delle voci aperte (§6). La valutazione di febbraio (§1), ciò che è
> nato in sette mesi (§2), la valutazione del design del 04-10 (§2-bis), le voci chiuse (§7) e i
> riallineamenti della testata sono nell'**archivio**,
> [migliorie-generali-da-test-valutazione-storia.md](../work-done/2026/migliorie-generali-da-test-valutazione-storia.md), con la stessa numerazione: un
> rimando «§D13» o «§7 D7» da un changeSet o da un brief si legge lì.
>
> **Numeri del 2026-12-10** (repo a `7ac236777`; la CI dalla corsa `48533048877`): in CI **14 rossi su 1.238**, nessuna
> regressione; `baseline-rossi-ci.tsv` a **14** (3 `ERRORE_FIXTURE`, 11 `ASSERZIONE`); `baseline-rossi-scratch.tsv` a
> **12** (1 / 11); `baseline-rossi.tsv` a **2**; `SOGLIA_THROWS_SENZA_DISCRIMINANTE` a **93**; 1.243 file pgTAP, 128 con
> `skip()`, **261** con `pgtap-runner: owner`; `acquisti` ha un file pgTAP. Catalogo di dbdev (letto la notte dell'11-12,
> giro 4 di `magazzino` compreso): 513 FK da decidere, 1 indice ridondante, 187 tabelle con RLS, fase al 76% dei trigger.
> Gli indicatori vivono in [qualita-db-indicatori.md](../qualita-db-indicatori.md).
>
> ⛔ **Di una vista di presidio si conta il registro, mai la misura** (correzione del 2026-10-27,
> nell'archivio): `vw_codici_errore_da_dichiarare` è la misura del terzo lato, il debito è
> `dbops.codici_errore_senza_policy`, a zero dal 2026-08-07.

---

## 0. Come si legge, e perché il metodo conta più del voto

⛔ **Un voto medio su undici aree è lo strumento sbagliato**, ed è il primo
difetto della valutazione di febbraio. La media tratta «naming conventions» e
«la catena che impedisce a una regressione di entrare» come due addendi dello
stesso peso. Non lo sono: la prima è cosmesi, la seconda decide se tutto il
resto è vero. Un 9,0 di media che contiene un anello rotto **non descrive un
sistema al 90%**: descrive un sistema di cui non si sa quanto sia vero.

Questa valutazione perciò:

* separa ciò che è **stato costruito** (§2) da ciò che **non tiene** (§3);
* ordina i difetti per **conseguenza**, non per area;
* dichiara esplicitamente ciò che febbraio chiamava difetto **e non lo era** (§4);
* dà una scorecard **pesata**, non una media (§5).

⚠️ Tutte le misure qui dentro sono **letture di struttura** — quali policy
esistono, quali GRANT, quale `search_path`, cosa contiene un file di CI o un
registro nel repo — e sono **fatti datati**: 2026-09-08 dove non è scritto
altrimenti.

### Perimetro

Solo **strato DB**: schema, funzioni, trigger, viste, policy, GRANT, seed,
changelog Liquibase, pgTAP e i cancelli di CI che li riguardano. Backend e
frontend compaiono **solo** dove sono il destinatario di un contratto scritto nel
database (la classe di un codice errore, il GUC di identità, la lettura di una
vista). Non sono valutati.

---

## 3. I difetti **aperti**, in ordine di conseguenza

> Solo il lavoro che resta. Le voci chiuse — per intero D1-D6 (con D6-bis), D10, D12-D30,
> D32-D36, D26-2; in parte D7 e D11 — sono nell'archivio, §7, con data e brief. D17 (Q-2, chiusa il
> 2026-11-27) e D18 (chiusa il 2026-12-01) ci sono state spostate il 2026-12-09. Quando una voce ha
> ancora una parte aperta, il numero compare in tutti e due i posti.

---

### 🟠 D7 — La copertura dei test non è bassa: è concentrata

600 file, ~6.183 asserzioni (2026-09-08; 714 file al 26-09, e `magazzino` da 1
a 17 coi suoi lotti — D8). Il numero non dice niente; la distribuzione sì.

|              | mai nominato in un pgTAP | totale    |
| ------------ | ------------------------ | --------- |
| **Funzioni** | **315**                  | 829 (38%) |
| **Tabelle**  | **83**                   | 372 (22%) |

*(«mai nominato» è la soglia più generosa possibile: essere nominato non
significa essere collaudato. È un limite inferiore.)*

Per schema, i file di test: `vendite` 253, `script` 69, `anagrafiche` 66,
`pratiche` 43, `config` 33, `dbops` 32, `rls` 22, `pagamenti` 17, `catalogo` 15,
`ui` 13, `documenti` 11, `maintenance` 5, **`magazzino` 1**, **`shop` 1**,
**`acquisti` 0**, **`storico` 0**.

*(2026-10-23, 887 file: `vendite` 352, `anagrafiche` 95, `script` 94, `dbops` 79, `config` 61,
`rls` 43, `pratiche` 43, `magazzino` 25, `pagamenti` 23, `catalogo` 22, `documenti` 18, `ui` 17,
`maintenance` 13, `storico` 1, `shop` 1, **`acquisti` 0**. La forma della distribuzione non è
cambiata: `vendite` da sola è il 40%.)*

⚠️ E la copertura dichiarata è più alta di quella reale per due motivi già
scritti nella guida sui presidi: **110 file** contengono uno `skip()`
condizionato (2026-09-08: su un DB ricostruito da zero si saltano, e un test
saltato conta verde), e il debito `throws_ok` senza discriminante è a **117**
(2026-09-26; 131 quando questa valutazione è stata scritta) — un
`throws_ok(sql, NULL, NULL)` accetta *qualunque* errore, compreso quello
sbagliato. Due volte, sanandone uno, è venuto fuori un test **verde per l'errore
sbagliato** (§7 D11, §7 D7).

### 🔴 Il numero che conta davvero: la suite fuori dalla macchina di sviluppo

Su un database **ricostruito da zero** la CI dava 407 rossi su 601 il 09-09, 227 su 714 il 26-09, 23
su 936 il 01-11 (registro certificato, 358 → 23) e 16 su 1.182 il 29-11. La storia delle misure, delle
regressioni dell'11-11 e del 29-11 (tutte e due chiuse) e della corsa che non valeva come misura è
nell'archivio, §7 D7.

✅ **Al 2026-12-10** (corsa `48533048877`, `b16b53f75`): **14 rossi su 1.238**, tutti noti, nessun rientrato. Le due
regressioni qui sotto sono chiuse. ⚠️ Dal pomeriggio dello stesso giorno le corse di `Tito-dev` si fermano prima della
suite (testata, riga 1).

**Al 2026-12-08** (corsa `48179366771` su `Tito-dev`, `09158514b`, merge della PR #397, letta il
09-12 con `pgtap-baseline-ci-rientrati.sh --dry-run`): **16 rossi su 1.231**, verde al 98,7%.

* 🔴 **2 regressioni**, fuori da ogni registro, tutte e due `ASSERZIONE`:
  `rls/test-rls-viste-security-invoker` e `vendite/test-fn-resi-da-accreditare-chiusura-v1`. ✅ Chiuse il
  09-12: la causa sta nei brief dell'area clienti (la prima) e delle righe del documento (la seconda).
* ✅ **3 rientrati**, tolti dal registro il 09-12 con `pgtap-baseline-ci-rientrati.sh 48179366771` (17 → 14): `anagrafiche/test-fn-sync-auth-user-is-active-or`,
  `anagrafiche/test-identita-digitali-unique-multi-veste`, `vendite/test-offerta-righe-espanse`.
* ⚠️ Nella stessa corsa sono rossi anche i **test Django**: un rosso Django fa saltare il segnale della
  suite allo stesso modo, ma non è lavoro di questo documento.

⛔ La lezione dell'11-11 vale ancora: un cancello che è rosso **per giorni** smette di essere letto. Il
registro certificato vale finché ogni regressione si chiude il giorno in cui la CI la nomina.

⚠️ E il difetto vero non è la percentuale: è che quei file **passano sul DB di
sviluppo**. Cioè la suite verifica in larga parte *lo stato di una macchina*,
non che le migrazioni sappiano ricostruirla — e la seconda è la proprietà che
serve al secondo cliente. Un rosso `ERRORE_FIXTURE` non esegue **nessuna**
asserzione: sono aree che *sembrano* coperte.

#### Che cosa resta

La ricetta è stabilita e i builder ci sono (§7 D7: la riga di contesto che
costruisce se il DB è vuoto, il BB di composizione
`dbops.fn_pgtap_crea_mondo_cliente()`, i builder di fattura, filiale, gestore,
operatore umano, PDP e listino, e dal 2026-10-07 quelli di **ordine, preventivo,
commessa e attività di commessa**). Resta applicarla, e ciò che il giro 2 ha
lasciato
([brief-db-fixture-che-costruiscono-giro-2.md](../work-done/2026/brief-db-fixture-che-costruiscono-giro-2.md)
§5, §7, §9, §11):

* 🔴 **prima di tutto, le 2 regressioni dell'08-12** (sopra): finché ci sono, la CI non dice niente
  dei rossi nuovi;
* ⏳ **i rossi noti della CI**, uno per uno: **14** a registro dal 09-12 (3 `ERRORE_FIXTURE`:
  `test-processi-jobname-wrapper`, `test-search-soggetti-universale`,
  `test-snapshot-indirizzi-fattura-v1`; 14 `ASSERZIONE`, fra cui i file su identità digitali e
  `auth_user`, il caso dei «due mondi» di `django` in CI, e la famiglia 5 del lotto 4 in `vendite`),
  tolti i 3 rientrati dell'08-12;
* 🟡 **lotto 4** — `vendite`: ⏳ resta la **famiglia 5** (le famiglie 1-4 e il lotto 3 di `pratiche`
  sono chiusi il 2026-10-27, nell'archivio §7 D7): i rossi `ASSERZIONE` di `vendite` (5 nel registro
  della CI al 09-12, tolto il rientrato `test-offerta-righe-espanse`), uno per uno. Con loro gli altri rossi della CI fuori da `vendite` (`anagrafiche`, `script`,
  `config`, `dbops`, `ui`): errori di sintassi in SQL dinamico, test stantii sullo schema, dati di
  macchina (decisione di Tid sotto), pesche. ⚠️ Lo scratch da solo non prova un file che pesca ancora:
  ogni famiglia si chiude con la corsa di Tid su dev.
  Da guardare: in `vw-af-merce-per-riga` le asserzioni filtrano per id di riga sintetici (9000xx) senza il
  documento del test; il test 3 di `trgfn-preventivi-default-emittente` non distingue «non sovrascrive»
  (serve un secondo emittente nel perimetro dell'operatore);
* ⏳ **le copie a mano dei documenti di vendita** (2026-10-07): un ordine scritto
  a mano in 54 pgTAP, un preventivo in 40, una commessa in 36, un'attività di
  commessa in 32. Al 2026-10-27, contando i soli `INSERT INTO vendite.<tabella> (` letterali
  fuori dai commenti (metodo diverso da quello del 07-10, quindi non confrontabile), i file sono
  18 per l'ordine, 46 per il preventivo, 16 per la commessa e 21 per l'attività. I builder ci sono (`dbops.fn_pgtap_crea_ordine`, `_preventivo`,
  `_commessa`, `_commessa_attivita`): si migrano con il lotto 4, per famiglia
  ([brief-db-fixture-rls-documenti-costruiti.md](../work-done/2026/brief-db-fixture-rls-documenti-costruiti.md)
  §6);
* ⏳ la **baseline di sviluppo** (`baseline-rossi.tsv`): **2** file al 09-12, tutti e due in
  `anagrafiche` (`test-istanze-dati-precontrattuali`, `ERRORE_FIXTURE`;
  `test-sync-auth-user-is-active-multi-role`, `ASSERZIONE`);
* ⏳ i file con `pgtap-runner: owner`: **259** al 09-12 (244 al 29-11, 183 al 14-11, 109 al 22-09).
  Crescono più in fretta della suite: quanti di quei motivi siano ancora veri dopo la rev
  `20260912-38` non è misurato, e ogni file in più è un test che non prova la postura dell'app;
* ⏳ i file con uno `skip()` condizionato: **128** al 09-12 (124 al 14-11, 110 all'08-09);
* 🔵 **decisione (Tid)**: i file legati a dati di **questa** macchina (gestore,
  CF, PIVA, PDP GAS) — si riscrivono o si dichiarano test di macchina;
* 🔵 **decisione (Tid)**: il ramo «ultimo SUPER_ADMIN» sull'identità è
  raggiungibile o è codice morto? Oggi a rifiutare è sempre il guard generico
  delle figlie, che scatta prima (brief giro 2, §7 punto 7).

#### 🔵 Due cancelli da disegnare (Tid)

1. **Il verso del registro** (brief giro 2, §6): un pgTAP che pesca in
   `anagrafiche.*` o `vendite.*` con `LIMIT 1` senza passare da un builder è
   rosso, con una soglia che può solo calare, come quella dei `throws_ok`.
   Deciso il 22-09: **dopo** il primo lotto, che è chiuso.
2. **La finestra differita dopo la riga di contesto.** La regola è scritta
   (template §3, guida pgTAP, `COMMENT` di `fn_pgtap_set_contesto_operatore`):
   *dopo la riga di contesto non si conta sulla finestra differita di default;
   chi la vuole la riapre con `SET CONSTRAINTS ALL DEFERRED`*. Un cancello in
   `guardrail_pgtap_preambolo.py` la renderebbe leggibile da uno script, ma il
   censimento del 21-09 dà 9 candidati e 7 falsi positivi, e il criterio
   «`IMMEDIATE` dopo una scrittura» è cieco sui file che **non hanno** un
   `IMMEDIATE` (i `pgtap-differiti: escluso`: nove caduti il 23-09).

⛔ Per tutti e due vale la lezione del 21-09: un criterio testuale conta le
scritture che **vede**, e una scrittura che passa per una funzione
(`fn_crea_*`, `fn_pgtap_crea_*`) è invisibile. Il cancello o guarda anche
quelle, o **dichiara di non vederle** — nel messaggio, non in un commento.

> ⭐ **Incrocio con D11, e decide l'ordine dei due lavori** (2026-09-20). Dei
> `throws_ok` senza discriminante, **102** stavano in file a registro qui, e
> **94** di quei 102 in file `ERRORE_FIXTURE` — che su un database ricostruito
> non eseguono nessuna asserzione. Discriminarli lì è severità che si vede solo
> su dbdev: prima la fixture, poi il discriminante.

---

### 🟠 D8 — `acquisti` e `magazzino`: modellati, non scritti

✅ **Deciso l'11-09-2026 (Tid): sono il PROSSIMO CANTIERE**, non congelati —
scritto in `.codex/PROJECT_CONTEXT.md`, con la conseguenza che questa voce
cercava: *ogni decisione presa su `vendite` è presa anche per `acquisti`*, e
un'asimmetria fra i due si chiude subito, non in una «fase due». ⚠️ `storico`
**non** è coperto dalla decisione come dominio (sul lato RLS l'ha chiuso D3).

✅ **Al 2026-09-26 i due schemi non sono più allo stesso punto.** `magazzino` ha
il comportamento dei lotti 1 e 2 — il terreno vuoto
(`work-done/2026/brief-db-magazzino-lotto-1-terreno-vuoto.md`, chiuso il 17-09), il
motore (`work-done/2026/brief-db-magazzino-lotto-2-motore.md`, lato DB chiuso il
18-09) e i verbi con permesso
(`work-done/2026/brief-db-magazzino-verbi-con-permesso.md`, 25-09) — e **17** file
pgTAP; resta aperto come cantiere (collaudo a video). ⛔ `acquisti` è ancora
dove lo descrive la tabella: **zero** test, comportamento da scrivere. La
tabella qui sotto è la fotografia dell'8-09 e per `acquisti` resta vera.

✅ **Al 2026-10-23** `magazzino` ha anche il lotto 3 (scarico da DDT) e il 3-bis (carico da reso),
chiusi il 14-10 (`work-done/2026/brief-db-magazzino-lotto-3-*.md`), e **25** file pgTAP; restano aperti
`work-done/2026/brief-db-magazzino-tutte-le-scritture-dal-verbo.md` e i collaudi a video. ⛔ `acquisti` non si è
mosso: zero test, nessun changeSet di comportamento (gli ultimi del 09-10 sono adeguamenti di
regole generali), e `analisi-simmetria-acquisti-vendite.md` è ferma al 14-09. Intanto `vendite`
ha preso altre decisioni — grammatica unica dei documenti, modelli di documento standard,
emissione dell'offerta — che **valgono anche qui** e qui non sono scritte: il debito di
`acquisti` cresce senza che nessuno lo tocchi, come la voce prevedeva.

⏸️ **Al 2026-11-14** (catalogo di dbdev): `magazzino` a **28** file pgTAP. ⛔ `acquisti` resta lo
schema senza nessun pgTAP; 9 tabelle, **nessuna** con la RLS, nessuna colonna emittente (Q-5
sotto, invariata). Lo hanno toccato solo tre changeSet di regole generali, nessuno di comportamento:
la sorgente polimorfa (`20261105-03`, `20261106-06`, `brief-db-sorgente-documento-e-riga`) e la vista
delle note (`20261112-33`, `brief-db-revisione-catalogo`). Una funzione e una vista. Le decisioni di
`vendite` da riportare intanto sono cresciute: gli stati del documento dal vocabolario e la
provenienza del prezzo che segue il prezzo (tutti e due in corso, 13/14-11).

| Schema                | Tabelle | FK  | CHECK | Funzioni | Viste | Test  |
| --------------------- | ------- | --- | ----- | -------- | ----- | ----- |
| `magazzino`           | 26      | 57  | 71    | **2**    | 4     | **1** |
| `acquisti`            | 9       | 42  | 25    | **2**    | 0     | **0** |
| `vendite` (confronto) | 88      | 359 | 194   | 292      | 60    | 253   |

⭐ Il modello c'è, ed è curato: 71 CHECK su `magazzino` non sono di un abbozzo.
Manca lo **strato di comportamento**. In un progetto DB-first questo è un tipo
preciso di debito: le regole che *non* sono esprimibili come vincolo non hanno
ancora un posto dove stare, e quando arriveranno la pressione sarà di scriverle
nel backend — cioè fuori dal modello architetturale dichiarato.

⚠️ Che il comportamento arrivi dopo il modello è l'ordine scelto (§4), non il
difetto. Il difetto possibile è un altro, e sta sul modello: `acquisti`
specchia il ciclo vendite, quindi ogni decisione presa di là (numerazione, serie,
perimetro emittente, righe senza prezzo, lineage) **è una decisione presa anche
di qua, che qui non è ancora scritta**. Più cresce `vendite`, più cresce il debito
di `acquisti` senza che nessuno lo tocchi.

🔴 **Il primo caso, verificato il 2026-10-04 (Q-5 di §2-bis):** `acquisti.ordini`
e `acquisti.ddt` non hanno né emittente né registro; l'unicità
`(anno, serie, numero)` è **globale**, mentre il DDT di un fornitore porta il
numero **del fornitore** (unicità per fornitore, come vuole
`acquisti/manual/ddt.md`), e senza `NULLS NOT DISTINCT` non vincola le righe con
`serie` NULL; nessuna tabella dello schema ha la RLS. È la decisione di `vendite`
(multi-emittente, RLS per emittente) non riportata su `acquisti`: si chiude nel
modello, prima del comportamento. L'emittente si nomina
`emittente_soggetto_ruolo_id` (Q-6, linee-guida-sql §2).

---

### 🟡 D9 — Il guard generico non scala per figlia, e il progetto sa già come si fa

`catalogo.articoli` ha **46 trigger**. La rilettura è importante: non sono 46
scelte diverse, sono **due pattern istanziati una volta per figlia** —
`trgfn_prevent_deactivate_if_children` ×29 (BEFORE ROW) e
`trgfn_child_requires_active_parent` ×8 (AFTER ROW), più i 3 di
audit/`tx_id`/storico, 2 `lock_columns` e 4 guard specifici di dominio.

⇒ **Ogni `UPDATE` su una riga di `catalogo.articoli` esegue 29 query `EXISTS`
sequenziali**, una per tabella figlia. In tutto il DB: 2.035 trigger, di cui
**758** sono queste due funzioni.

⭐ **Il progetto ha già la forma alternativa e l'ha già usata**: la primitiva
unica che ricava le figlie da `pg_constraint` invece di essere montata una per
figlia (è il pattern del cleanup). Non è un'invenzione da valutare: è
un'**incoerenza interna** fra due parti dello stesso framework.

⚠️ Effetto collaterale del numero: i nomi arrivano al limite di 63 caratteri e
vengono troncati con un hash (`…_articoli_descrizioni_aggiuntive_block_d_315e77`).
Un nome troncato non dice più cosa fa il trigger — e **l'ordine di scatto è
governato dal nome**.

Che porta al secondo pezzo: la **fase** (`_a10_` / `_z90_`) è presente su
**1.335 trigger su 2.035** — il **66%**. Per un terzo dei trigger l'ordine
relativo è quindi accidentale, deciso dall'alfabeto di una descrizione. Su un
sistema dove due guard `BEFORE ROW` parlano in ordine alfabetico, non è cosmesi.

**Aderenza naming, per completezza** (2026-09-08): prefisso `trg_` 2.030/2.035
(99,8%); suffisso evento 1.745/2.035 (85,8%); `fk_` 822/857 (95,9%); `chk_`
563/599 (94,0%); `uq_` 336/339 (99,1%); `pk_` 316/374 (84,5%); `ix_` 558/612
(91,2%). Il 94% dichiarato a febbraio regge — **tranne la fase**, che era la voce
con più conseguenze e non era misurata.

⏸️ **Al 2026-10-23 (catalogo di dbdev)**: `catalogo.articoli` ha **50** trigger; le due funzioni
per-figlia ne montano **816** su 2.358; la fase nel nome (`_aNN_`/`_zNN_`) è su **1.603**, il
**68%**. Nessun lavoro sulla voce: il pattern cresce con le figlie, come diceva la diagnosi. I
trigger nuovi nascono con la fase, i vecchi senza restano senza.

⏸️ **Al 2026-11-14 (catalogo di dbdev)**: `catalogo.articoli` a **54** trigger; le due funzioni
per-figlia ne montano **862** su 2.676; la fase nel nome su **1.909**, il **71%**. Stesso verso,
stessa causa: nessun lavoro sulla voce.

---

### 🟡 D11 — I registri di debito non calano

Un registro di debito è una buona invenzione **a condizione che scenda**. Stato
al 2026-09-08, salvo dove è scritta un'altra data:

| Registro | Oggi (2026-11-14: repo, catalogo di dbdev, ultima corsa CI con la suite) |
| --- | --- |
| `dbops.codici_errore_senza_policy` | ✅ **0** dal 2026-08-07 — ⛔ *non* il conteggio di `vw_codici_errore_da_dichiarare` (824 al 14-11, 702 al 23-10), che è la misura: vedi sotto |
| `db/pgtap/baseline-rossi-ci.tsv` | **22** file (5 `ERRORE_FIXTURE`, 17 `ASSERZIONE`), toccato l'11-11 (−`test-indirizzi-fallback`); alla corsa `43577800656` (14-11) **un rientrato da togliere e una regressione** fuori registro, rossa dall'11-11 (D7) — 23 certificati il 01-11 dalla `41326840441`, era 358; nato il 09-09 con 407 |
| `db/pgtap/baseline-rossi-scratch.tsv` | **20** file (4 `ERRORE_FIXTURE`, 16 `ASSERZIONE`) al 13-11 — 22 al 01-11, 24 su 916 al 27-10, 147 su 887 al 20-10 |
| `db/baseline-codici-errore-famiglie.tsv` (B-7) | **209** codici all'11-12: fuori 4 rientrati, dentro `E_MAG_USCITA_NON_VALIDA` (212 al 10-12, 220 al 07-11, 219 al 01-11, 212 al 13-10) |
| `SOGLIA_THROWS_SENZA_DISCRIMINANTE` | **109** al 14-11 (110 al 27-10, 115 al 13-10, 117 al 26-09, 129 all'08-09) |
| `dbops.vw_fk_da_decidere` | **498** al 14-11. ⚠️ Non confrontabile col 57 di prima: il 2026-11-10 (`20261110-49`, `-50`, `brief-db-revisione-dbops` N6-N7) la vista vecchia, `vw_fk_con_indice_missing_policy`, è ritirata perché contava anche FK già coperte; la nuova conta le FK scoperte senza decisione, o decise e non applicate. È il primo numero vero, non una crescita |
| `db/pgtap/baseline-rossi.tsv` | **3** file (2 `ERRORE_FIXTURE`, 1 `ASSERZIONE`), fermo dal 01-11 — 4 al 27-10, 6 al 23-10, 7 al 13-10, 12 al 24-09, erano 19 |
| `dbops.rls_perimetro_debito` | **5** righe nel seed dall'11-12 (`20261210-59`: esce la riga 93, `config.token_monouso`; 6 fino ad allora, 7 al 20-09, era 10 → D2) |
| `backend/scripts/tests/baseline-smoke.tsv` | ✅ **0** dal 28-10 (2 su 52 script al 23-10, 7 al 13-10) |
| Header di licenza mancanti | 2.042 file (misura 2026-08-26, non rifatta) |
| `dbops.vw_indici_ridondanti_prefisso` | ✅ **0** su dbdev e sullo scratch dal 2026-11-14 (era 4 su dbdev e 21 sullo scratch la mattina; 1 al 23-10). (1) Tre in `ui` (`lista_colonna`, `lista_preset`, `dashboard_preset`), solo su dbdev: indici FK coperti dalla UNIQUE `(…_id, codice)`, con la riga della politica a `CON_INDICE` dal CSV unico del 10-11, visibili da quando la vista confronta il nome per uguaglianza (D23 di `brief-db-revisione-dbops`): le righe sono passate a `SENZA_INDICE` col motivo, e li ha tolti `apply_fk_index_policy()`. (2) **21 storici `MANUALE` su un database da zero**: venti nati nella prima generazione congelata coi nomi di allora (`ix_ordrig_testata`…), più `dbops.ix_processi_bersagli_processo_id` (`20260904-08`). Su dbdev li aveva tolti `20260116-09`, che droppava lo storico solo accanto al gemello canonico, e da zero il gemello non nasce più: dev ≠ installazione nuova. Tolti da `20261114-21`, applicato su dbdev e sullo scratch. ⚠️ Nessun pgTAP tiene la vista a zero: il presidio è una coda di lavoro |
| Codici vivi senza messaggio | 6 (tutti `W_`, §2.3) — gli stessi sei |
| `dbops.vw_processi_che_bypassano` | ✅ **0** dal 2026-10-15 (era 1, dichiarato con la data di ritiro: ritirato nei tempi) |
| `SECURITY DEFINER` senza `pg_temp` / con `public` prima di `pg_catalog` | ✅ **0 / 0** dal 2026-11-03: divieti, non più rubinetti (D6-bis, nell'archivio). 152 DEFINER su dbdev al 14-11 |

⭐ La riga di `vw_processi_che_bypassano` è la meglio fatta: **una** voce, con il motivo e il momento in
cui sparisce — ✅ ed è sparita quando diceva. ✅ Il 01-11 i rossi della CI sono scesi da 358 a 23:
il verso c'era (`pgtap-baseline-ci-rientrati.sh`), mancava la corsa che lo facesse girare. ⚠️ Dal
11-11 il verso c'è ancora ma la corsa verde no (D7): il registro non scende perché la CI non arriva
in fondo pulita. Le due liste lunghe che restano (la soglia `throws_ok`, che cala di uno al mese; le
FK da decidere, 498 al primo conteggio vero del 14-11) non hanno un verso, e la guida sui presidi dice
esattamente perché è un problema: *«il registro nasce piccolo. Se parte con
trenta righe, nessuno lo leggerà»*. `rls_perimetro_debito` è nato nella forma
giusta — ogni riga con la sua ragione — ed è calato di due terzi nel cantiere
che l'ha aperto.

⛔ **Corretto il 2026-10-27 — i codici non sono un registro che cresce.** Qui stava scritto che
508 → 545 → 702 era «un presidio senza un verso». Era la lettura sbagliata: 702 è il numero di
righe della **misura** `vw_codici_errore_da_dichiarare` (ogni codice che il DB può nominare), non
del debito. Il registro è `dbops.codici_errore_senza_policy`, **a zero dal 2026-08-07**, e il verso
ce l'ha: il cancello `test_error_codes_db_policy_guardrail` è rosso su un codice nuovo senza policy
(verso 1), su una voce del registro che l'ha ottenuta (verso 2) e su una che nessuno nomina più
(verso 3). È, con `vw_processi_che_bypassano`, il secondo registro portato a zero nei tempi.
⛔ **Per non ricadere: di una vista di presidio si conta il registro, mai la misura.** La natura
sta in `dbops.presidi` (questa vista è `CANCELLO`) e nel `COMMENT` della vista.

⚠️ Le due baseline pgTAP meritano una riga a parte: i file `ERRORE_FIXTURE`
(5 in CI e 2 in sviluppo al 14-11; 6 e 2 al 01-11; 292 e 6 al 13-10) non eseguono **nessuna**
asserzione. La loro copertura vale zero, non «parziale» — e sono aree che
*sembrano* coperte.

---

### 🟠 D31 — Le righe di contratto CANONE, ORARIO e CONSUMO non hanno la loro generazione

Trovato il 2026-10-13 dalla segnalazione BE del push batch CONTRATTO (un contratto senza scadenza
cadeva sul NOT NULL di `competenza_al`). Il lister dei contratti mandava ogni riga una volta sola, con
la competenza di tutto il contratto: un canone diventava un addebito unico. D-2 (a) di Tid: dal
`20261013-24` il push manda solo le UNA_TANTUM; la generazione per periodo del canone e le quantità di
orario e consumo dalle loro fonti si progettano nel brief
[brief-db-contratto-righe-periodiche-in-commessa.md](../work-done/2026/brief-db-contratto-righe-periodiche-in-commessa.md).
✅ **Al 2026-11-01 il canone è fatto**: decisioni G-0 … G-11 (28-10), lotti L1 … L9 e il giro del §7 lato
DB, il passaggio BE/FE (§7.6, §7.11, §7.13.4). Brief archiviato il 2026-11-01: il collaudo a video
(il form della riga a canone, la colonna «Periodicità» della lista 37) è fra i residui di
PROJECT_CONTEXT. ⏳ Orario e consumo aspettano le loro sorgenti: la voce resta aperta per loro.
⏸️ Al 2026-11-14: invariata.

## 4. Cosa NON è un difetto

* ⛔ **`contabilita` vuoto.** Fuori perimetro per decisione: se servirà, sarà un
  aggancio a una contabilità esterna, con la forma dettata dal sistema di
  destinazione. Zero test su zero oggetti non è un gap.
* ⛔ **Un dominio modellato che aspetta il suo turno** (`acquisti`, e
  `magazzino` prima dei suoi lotti). Il progetto è nato DB-first per scelta
  (Tid, chiarita il 2026-10-04): un anno sul solo DB per fissare nomi,
  trigger e regole, e poi BE e FE. Proprio l'assenza di consumatori ha reso
  economici i refactor pesanti — rinomine di colonne, la ripartenza in
  `migrations_v2` — che con BE e FE già scritti molti non si sarebbero fatti.
  L'ordine di costruzione non si vota (§5); il difetto, se c'è, è una decisione
  di `vendite` non riportata su `acquisti` (D8).
* ⛔ **Il numero di trigger per tabella, di per sé.** È la conseguenza del numero
  di figlie. Il difetto è la *forma* del pattern (D9), non il conteggio.
* ⚠️ **Il mix `VARCHAR + CHECK` vs tabella-lookup.** Febbraio chiedeva una guida:
  il criterio è oggi scritto in `linee-guida-sql.md` §«esiste già una chiave
  stabile per-design?» e in memoria (JSONB vs tabella-vocabolario). Voce chiusa.
* ⚠️ **`relforcerowsecurity = false` ovunque.** È corretto: l'owner deve poter
  fare manutenzione. Il pgTAP che deve esercitare le policy accende `FORCE` da
  sé. Non confondere questo con D4, che è tutt'altro.
* ⚠️ **Il `makefile` locale usa `--contexts="!test AND !provision"`** e quindi
  carica anche `dati_macchina`, mentre la CI usa
  `--contexts="!provision and !dati_macchina"`. È **voluto**: sul DB di sviluppo i
  dati di macchina servono.

---

## 5. Scorecard — pesata, non mediata (2026-09-08; voti rivisti il 2026-10-23, il 2026-10-27, il 2026-11-01, il 2026-11-14, il 2026-11-29 e il 2026-12-10)

Il peso è **la conseguenza di un difetto in quell'area**, non la sua estensione. La colonna
«prima» è il voto del 2026-11-29 (la «Simmetria del dominio» non è votata dal 04-10). Il 10-12 salgono la
Gestione del debito (D18 e il `tx_id` chiusi, i registri dei rossi in discesa) e i Trigger (l'ordine dei guard è una
regola). I numeri sono quelli della testata.

| Area | Peso | Prima | Voto al 10-12 | Perché |
| --- | --- | --- | --- | --- |
| **Catena di verifica (CI)** | 🔴 alto | 8 | **8/10** | Ferma, con due fatti opposti. La condizione scritta il 29-11 per tornare a 8,5 si è avverata: regressione chiusa, registro allineato alla corsa (14 su 14, `48533048877`), e le due regressioni dell'08-12 chiuse il giorno dopo. Ma dal pomeriggio del 10-12 sei corse di fila su `Tito-dev` sono rosse prima della suite, e si è continuato a fondere: l'ultima è ferma al cancello B-7 (`E_MAG_CHIAMATA_NON_VALIDA`, `E_MAG_STORNO_INCOERENTE`). Torna a 8,5 quando quel cancello è verde e la suite gira sul commit di testa |
| **Perimetro dei dati (RLS)** | 🔴 alto | 8,5 | **8,5/10** | D18 è chiusa (01-12): la catena delle istanze si ricalcola intera. Il test di ruolo delle policy si calcola una volta per istruzione, con un presidio (10-12). La tiene `acquisti`, senza RLS su nessuna delle 8 tabelle (D8): era uno dei due motivi del 29-11, ed è quello che resta |
| **Copertura test** | 🔴 alto | 6,5 | **6,5/10** | Meglio di poco: rossi noti della CI a 14, scratch a 12, e i file nuovi `owner` scendono dalla metà al 30%. Non sale perché la quota sull'intera suite non cala (21%), i motivi dei 261 non sono riletti, i 3 `ERRORE_FIXTURE` restano e `acquisti` ha sempre un file solo, sulla forma (D7, D8) |
| **Postura di sicurezza degli oggetti** | 🟠 medio | 9 | **9/10** | La regressione del 29-11 è letta e chiusa: due prove spostate in un file che gira come proprietario, non un privilegio mancante a un ruolo. DEFINER a zero difetti di `search_path`; i token monouso si scrivono dai verbi. Resta da togliere all'app la scrittura diretta su `config.token_monouso` (giro 2 dell'area clienti) |
| **Simmetria del dominio** | 🟠 medio | — | **non votata** | L'ordine di costruzione non si vota (§4). Resta vero, ed è in D8, il punto **sul modello**: le decisioni di `vendite` valgono anche per `acquisti`, che ha ricevuto solo le regole generali (sorgente polimorfa, vista delle note) e, dal 21-11, il termine di pagamento dell'ordine, con un pgTAP che lo confronta col gemello di vendita |
| **Osservabilità dei presidi** | 🟠 medio | 7,5 | **7,5/10** | Il catalogo dei presidi è a 61 voci. Nessun fatto nuovo su ciò che la tiene: il rumore dei processi ritirati nella vista dei job |
| **Gestione del debito** | 🟠 medio | 7,5 | **8/10** | Sale: D18, ferma da otto settimane, è chiusa; le 151 funzioni che passavano al log il `tx_id` della riga sono a zero, col cancello; registro della CI 17 → 14, scratch 14 → 12. Non di più: le FK da decidere salgono a 513 senza un verso, `throws_ok` è fermo a 93, i runner `owner` non sono riletti, e un indice ridondante è tornato |
| **Pattern trigger e automazioni** | 🟡 basso | 7,5 | **8/10** | Sale: l'ordine dei guard è una regola scritta, fase per fase (lucchetti, immutabilità, padre, valore), e il padre inesistente ha un'automazione sola. La fase è al 76%. Restano i residui a registro (prefisso accorciato su otto tabelle) e il per-figlia (927, D9) |
| **Error handling / codici errore** | 🟡 basso | 9 | **9/10** | Codici senza policy a zero, 995 nominabili tutti dichiarati. Due codici di `magazzino` hanno allargato il loro significato e il cancello B-7 li ha fermati: il presidio morde; deciso l'11-12 (testata, riga 1). Sei `W_` senza messaggio (D11-bis) |
| **Disciplina Liquibase** | 🟡 basso | 9 | **9/10** | 589 changeSet in undici giorni, nessuno nuovo senza `logicalFilePath` (36 file, fermi, e ancora senza presidio) |
| **Documentazione** | 🟡 basso | 8,5 | **8,5/10** | Ferma: la copertura regge il passo dello sviluppo. Su 1.700 funzioni, 73 (4,3%) non sono nominate in nessuna pagina scritta a mano, nota di dominio o guida; erano 60 su 1.562 (3,8%). Tre guide nuove (righe del documento, distinta dei kit, unità di misura) coprono le regole; manca quella di `magazzino` |
| **Naming** | 🟡 basso | 8 | **8/10** | Fase dei trigger al 76%. I vincoli (94-99%) non sono riletti |

### Il giudizio, in una frase

⭐ **Il metodo di ingegneria di questo progetto è sopra la media del settore** —
la guida sui presidi, il contratto a tre lati dei codici errore, il framework
delle automazioni per pattern e il passaggio dei pgTAP al ruolo applicativo sono
cose che in un ERP non si vedono quasi mai. Dal 13-10 vi si è aggiunto il modello dei
ruoli di sistema: il database si installa e si fa girare con i ruoli che avrà in produzione; dal
23-11 il confronto di ogni sviluppo con le guide del dominio.

✅ **La catena che deve rendere vero tutto questo tiene come meccanismo, e dal 20-11 è di nuovo
ascoltata**: la suite pgTAP ferma un merge verso `main` su un rosso nuovo (D1), fuori dalla macchina
di sviluppo è rossa per l'1,1% (14 su 1.238, 10-12) contro due terzi il 09-09, e il registro è
riallineato il giorno della lettura. ⚠️ Le regressioni
del 29-11 e dell'08-12 si sono chiuse subito. Il 10-12 però sei corse di fila si sono fermate prima della suite, e si è
continuato a fondere: un cancello a monte rosso spegne quelli a valle (D7).

⚠️ **Il rischio di oggi resta di attenzione, ma si è ristretto.** Q-2 è
chiusa il 27-11 e D18 l'01-12. Resta la crescita dei runner `owner` (più lenta: il 30% dei file nuovi), che non
peggiora nessun numero rosso e proprio per questo nessuno la ferma: ogni test che gira come
proprietario è un test che non vede le policy.

⚠️ **«Production-ready»**: all'8 settembre non era la parola giusta, e non per
la qualità del design — per D1, D2 e D3: righe di cinque famiglie di documento
su sei e tutto lo storico leggibili da chiunque. Chiusi tutti e tre fra il 9 e
l'11 settembre, la frase torna difendibile sul perimetro dei dati — e il 13
settembre è caduto anche D13, che su un'installazione a due emittenti avrebbe
impedito al secondo di aprire clienti; il 03-11 D6-bis, il 27-11 Q-2. Quello che resta sono le
policy inerti di `acquisti` (D4 → D8, a registro con la ragione) e i
14 rossi noti.

---

## 6. Checklist, in ordine di ritorno

> Solo le voci aperte: `[ ]` = **da fare**, `[~]` = **in parte fatta** — sono le voci di §3. Le
> voci `[x]` e il dettaglio di ciò che è fatto stanno nell'archivio (§6 e §7), con data e brief.

### 🔴 La catena

* [ ] **D7, la CI di `Tito-dev`** — la regressione del 29-11 (`dbops/test-storico-scope-policy-v1`)
      è chiusa dalla correzione del 01-12 (`11de105b3`, nell'archivio §7 D7). Anche le 2 dell'08-12
      (`rls/test-rls-viste-security-invoker`, `vendite/test-fn-resi-da-accreditare-chiusura-v1`) sono chiuse (09-12).
      ⏳ Il cancello B-7, che ferma la corsa prima della suite, è corretto l'11-12 e aspetta la CI (testata, riga 1); i 3 rientrati sono tolti
      dal registro il 09-12 (17 → 14).

### 🟠 La sostanza

* [ ] **D8** — `acquisti`: il comportamento. Deciso l'11-09-2026 (Tid) che è il prossimo
      cantiere; `magazzino` ha i lotti 1, 2, 3 e 3-bis (14-10). ⛔ `acquisti` è ancora a zero
      pgTAP, senza RLS e senza emittente, e le decisioni prese su `vendite` (grammatica unica,
      modelli standard, emissione dell'offerta, stati dal vocabolario, provenienza del prezzo) lì
      non sono scritte (§3 D8).
* [~] **D7** — far calare il registro della CI e portare a zero la baseline
      di sviluppo nella *fixture*. ✅ Fatto (§7 D7): il perimetro (12-09), il
      triage delle cause e la riga di contesto che costruisce (20/21-09), il BB
      di composizione e i lotti 1 e 2 (22-24/09), il lotto 3 (`pratiche`) e le famiglie 1-4 del
      lotto 4 (`vendite`, 27-10), la corsa CI che certifica i rientrati (01-11, registro 358 → 23) e
      `test-indirizzi-fallback` (11-11, 23 → 22), il registro a 17 (29-11).
      ⏳ Resta (§3 D7): la CI rossa (sopra), poi i 14 rossi noti (la famiglia 5 del lotto 4 e i
      residui fuori da `vendite`), la baseline di sviluppo (2 file, 1 `ERRORE_FIXTURE`), la
      rilettura dei 259 runner `owner`, due decisioni per Tid e due cancelli da disegnare.
* [~] **D11** — dare a ciascun registro lungo un **verso** (chi lo abbassa, di
      quanto, entro quando), o dichiararlo congelato con il motivo.
      ✅ La soglia `throws_ok` è scesa **129 → 117** fra il 20 e il 24-09, poi a 115 (13-10), 110
      (27-10) e **109** (14-11) — più volte con un test verde per l'errore sbagliato (§7 D11, §7 D7).
      ✅ La soglia `throws_ok` a **93** il 29-11. ✅ I rossi della CI sono scesi da 358 a 23 il
      01-11 e a 17 il 29-11, col loro verso; ⚠️ l'08-12 la corsa ha 2 regressioni (D7).
      ⛔ Restano senza verso la soglia `throws_ok` e le FK da decidere (**513** al 10-12, erano 498 al 14-11, il primo
      conteggio vero: la vista di prima, a 57, è ritirata il 10-11). ⚠️ Al 10-12 gli indici ridondanti per
      prefisso sono 1 (testata, riga 2); erano a 0 su dbdev e sullo scratch (14-11): tre in `ui` con le righe del CSV a
      `SENZA_INDICE`, 21 storici `MANUALE` con `20261114-21`, applicati.
      I codici da dichiarare (824 al 14-11) non sono un registro ma la misura: il registro, i
      codici senza policy, è a zero (correzione del 27-10, in testa).
      ✅ Il bypass dichiarato è sparito alla data promessa (0 dal 15-10).
* [ ] **D11-bis** — scrivere il messaggio dei sei `W_` che non ce l'hanno
      (append al CSV dei messaggi, mai un loader nuovo), oppure dichiarare che
      quei codici non raggiungono mai un operatore — e scriverlo nel `note`.
      Al 2026-11-14 sono ancora sei.

### 🟡 Struttura

* [ ] **D9** — valutare la primitiva unica «figlie da `pg_constraint`» al posto
      dei guard per-figlia, partendo da `catalogo.articoli` (56 trigger al 10-12).
* [ ] **D9-bis** — portare la fase (`_a10_`/`_z90_`) sul 24% di trigger che non
      ce l'ha (10-12; era il 34% all'08-09), o dichiarare che per quelli l'ordine è indifferente.
* [~] **D31** — canone, orario e consumo del contratto in commessa: brief
      `brief-db-contratto-righe-periodiche-in-commessa` (aperto il 2026-10-13, archiviato in
      `work-done/` il 2026-11-01). ✅ Il canone è fatto lato DB e BE; il collaudo a video è fra i
      residui di PROJECT_CONTEXT.
      ⏳ Orario e consumo aspettano le loro sorgenti.

---
