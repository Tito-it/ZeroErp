# Qualità del database — indicatori e lezioni

> **Ultimo aggiornamento**: 29 dicembre 2026 — la lettura zero è archiviata e «che cosa non è un
> difetto» passa qui (§4); i numeri restano quelli del 26-12. Quella rilettura è completa: gli indicatori di §2 e la
> scorecard di §3 coi numeri del 26-12 (salgono Postura di sicurezza a 9,5 e Documentazione a 9).
> Il repo è letto al commit `de01a6d45`. La precedente: 10-12.
>
> **Destinatari**: chi sviluppa sullo strato database (schema, funzioni, trigger, policy,
> changeSet, pgTAP), e chi ogni tanto si chiede *«il database sta diventando più vero o
> solo più grande?»* e vuole una risposta che non sia un'impressione.
>
> **Vedi anche**:
>
> * [Presidi e registri del debito](../guide/presidi-e-registri-del-debito.md) — la forma
>   comune: la misura, il registro, il verso.
> * [Linee guida SQL](../linee-guida-sql.md) §11 — i divieti nati da un incidente e il loro
>   guardrail; [pgTAP, come si scrive un test](../guide/pgtap-come-si-scrive-un-test.md) — il
>   preambolo, le baseline, la CI.
> * [Trappole: cosa non fare](trappole.md) e [Ricette: dove intervenire](ricette-dove-intervenire.md)
>   — il lato **costruire**: qui si legge se il lavoro sta peggiorando, lì come non sbagliarlo.
> * Il gemello applicativo: [Qualità BE/FE — indicatori e lezioni](qualita-be-fe-indicatori.md).
> * La **lettura zero**: [migliorie generali DB](work-done/2026/migliorie-generali-da-test-valutazione.md)
>   (08-09 → 29-12-2026, archiviata), con i difetti trovati e come si sono chiusi. Quelli aperti
>   sono nel [registro dei residui](work-in-progress/registro-residui-aperti.md).

---

## Come si legge

Questo documento non serve a dare un voto al database: serve a **non dimenticare le lezioni**
e a tenere d'occhio, nel tempo, i parametri che dicono se il lavoro sta peggiorando in silenzio.

Ha quattro parti:

1. **le lezioni** (§1), che non scadono;
2. **gli indicatori** (§2): che cosa si legge, in che verso deve andare, chi lo presidia. I
   valori li stampa `scripts/indicatori-qualita-db.sh`, e il comando **è** la definizione
   dell'indicatore;
3. **la scorecard pesata** (§3), riscritta a ogni rilettura;
4. **che cosa non è un difetto** (§4): le scelte che da fuori sembrano un errore.

⛔ **Regola zero** ([AGENTS.md](../../../.codex/AGENTS.md)): questi numeri **trovano gli errori,
non disegnano il progetto**. Un indicatore che peggiora è una domanda («perché?»), mai il motivo
di una scelta di modello. Sono letture di **struttura** — registri, soglie, vincoli, il catalogo
di PostgreSQL — e portano la loro data. Un `count(*)` sulle righe di lavoro non è un indicatore.

---

## 1. Le lezioni

Vengono dalla valutazione del 2026-09/10: ognuna ha un caso vero dietro, nella lettura zero.

* **Si pesa, non si fa la media.** La valutazione di febbraio dava 8,9 su undici aree con lo
  stesso peso: «naming» e «che cosa impedisce a una regressione di entrare» erano due addendi
  uguali. Il peso di un'area è la **conseguenza** di un difetto lì, non la sua estensione.
* **Un conteggio non disegna una priorità.** «`contabilita`: 0 test, gap critico» era vero e
  non voleva dire niente: lo schema era vuoto. Prima di leggere uno zero si chiede al modello
  che cosa avrebbe dovuto esserci.
* **Un cancello che passa senza aver misurato è peggio di un cancello assente** (D1). La suite
  pgTAP girava con `continue-on-error` contro una baseline mai committata: 600 file buttati via
  a ogni corsa, con la spia verde.
* **«I test passano» non è «le migrazioni sanno ricostruire un sistema che passa i test».** Sul
  database di sviluppo la suite era verde; ricostruita da zero era rossa su 407 file su 601
  (D7). Una fixture che **cerca** il mondo verifica una macchina; una che lo **costruisce**
  verifica il modello.
* **Il verde per sottrazione.** Un test che itera su ciò che c'è, o che salta con uno `skip()`
  quando non trova niente, su un database vuoto passa senza aver provato nulla. Si dichiara con
  uno `skip()` motivato, o si riscrive perché il caso se lo fabbrichi.
* **Un'asserzione senza discriminante accetta anche l'errore sbagliato.** Due volte, sanando un
  `throws_ok(sql, NULL, NULL)`, è venuto fuori un test verde per un errore che non era quello
  della regola (D11).
* **Un registro di debito vale se scende**, e scende solo se ogni riga ha causa, rimedio e data.
  `vw_processi_che_bypassano` aveva una riga con la data di ritiro, ed è andato a zero quel
  giorno; anche il registro dei codici senza policy è a zero dal 07-08. ⛔ **Di una vista di presidio si
  conta il registro, mai la misura**: `vw_codici_errore_da_dichiarare` cresce col catalogo perché
  conta ogni codice che il DB può nominare, e contarla come debito è un errore già fatto tre
  volte (correzione del 27-10).
* **Un registro che non si aggiorna dalla misura del giorno mente a favore.** Il registro dei
  rossi della CI fermo a 361 mentre la CI ne vedeva 227: circa 130 file già verdi tollerati
  come rossi, la cui regressione non ferma un merge.
* **Un difetto che non dà errore è il peggiore**, e i più costosi della valutazione erano di
  questa specie: un `search_path` «prudente» che accecava `dblink` (D6), una GUC che spegne un
  blocco (Q-2), «utente NULL = vede tutto» in una funzione di policy (Q-1), un `UPDATE OF` che
  non vede la colonna cambiata da un altro trigger (D17, D18). Come non cascarci sta nelle
  [Trappole](trappole.md), sezione «Database e migrazioni»: qui resta la lezione, cioè che
  questi difetti li trova solo un presidio a criterio o una prova costruita, mai il rosso.
* **Una policy che esiste non è una policy accesa.** `EXISTS (SELECT 1 FROM pg_policies …)` legge
  verde anche con la RLS spenta (D4): l'invariante si presidia per criterio, non per nome.
* **Un presidio nasce sempre in ritardo** (D5): le prime due proprietà di forma hanno morso prima
  di essere presidiate. Per questo i presidi si scrivono quando un cantiere ci passa.
* **Un rosso che arriva da solo non è una regressione finché non lo si è letto** (D16): un
  test con una data scritta a mano è morto tre settimane dopo, senza che nessuno avesse toccato
  niente. La regola per non scriverli è nelle [Trappole](trappole.md), sezione «Test pgTAP».
* **Un numero scritto in due posti ne ha sempre uno vecchio**, e quello senza presidio è il
  documento. La rilettura del 23-10 ha trovato nella lettura zero un conteggio dei pgTAP che
  escludeva per errore i file col nome «template»: per questo qui i valori li stampa lo script.
* **Un lavoro fermo su una decisione costa zero e resta fermo lo stesso**, finché nessuno fa la
  domanda. Al 23-10 D18 era ferma dal 05-10 e Q-2 dal 04-10.
* **Una misura che non si è potuta prendere si scrive.** Lo script lo fa da sé: senza
  `--catalogo`, o se la connessione cade, stampa che il catalogo non è stato letto.

---

## 2. Gli indicatori

Si stampano con:

```bash
scripts/indicatori-qualita-db.sh                  # il repo, tabella leggibile
scripts/indicatori-qualita-db.sh --tsv            # per confrontare due letture con diff
set -a; . db/internal.env; set +a
scripts/indicatori-qualita-db.sh --catalogo       # il repo più il catalogo di dbdev
```

Senza opzioni lo script legge **solo** il repo (niente database, niente rete, un paio di
secondi). Con `--catalogo` legge anche le viste di presidio di `dbops` e `pg_catalog` sul
database delle variabili `PG*`, in una transazione di sola lettura. ⚠️ Il catalogo è quello di
**una** macchina: dbdev non è la CI, e un valore letto lì vale per dbdev. La suite e i guardrail
hanno già un cancello in CI: qui si legge ciò che quei cancelli lasciano nei registri, non si
rilanciano.

La colonna «26-12» è la lettura di quel giorno (la precedente, del 10-12, è fra parentesi dove il valore si è mosso). Si **sovrascrive** a ogni rilettura: la storia
sta in git.

⚠️ Il **catalogo** di dbdev è stato letto il pomeriggio del 27-12, come `zeroerp_app` e con le stesse query
dello script: comprende i changeSet applicati il 27 (il fornitore per azienda, fra gli altri, che accende la
RLS su `anagrafiche.fornitori`). Il repo invece è quello del 26-12, senza quei giri.

### Suite pgTAP

| Indicatore | Verso | Chi lo presidia | 26-12 |
| --- | --- | --- | --- |
| file pgTAP | colore | la suite in `ci-validate` | 1.345 (1.243) |
| rossi noti in CI (`baseline-rossi-ci.tsv`) | ↓ | cancello in CI; scende **solo** con `pgtap-baseline-ci-rientrati.sh` sul log della corsa, il giorno stesso | 14 a registro (3 `ERRORE_FIXTURE`, 11 `ASSERZIONE`). ⚠️ La corsa `52018192146` del 26-12 ne misura **12** su 1.345: nessuna regressione, due rientrati (`anagrafiche/test-identita-digitali-guard-coerenza`, `vendite/test-snapshot-indirizzi-fattura-v1`), tolti il 29-12: 12 a registro. Lo stesso giorno la corsa `52522021807` ne dichiara rientrati quattro: **8** a registro (2 `ERRORE_FIXTURE`, 6 `ASSERZIONE`) |
| ultimo commit del registro della CI | non più vecchio dell'ultima corsa CI | ⚠️ nessun presidio | 09-12: **più vecchio** dell'ultima corsa, che ha due rientrati. La suite è verde in ogni corsa in cui è girata dal 22-12. ⚠️ Nel periodo 11–26 dicembre le corse di `Tito-dev` sono 114 rosse su 139: 48 per i test Django, 31 per il pre-commit, 7 per il cancello B-7, 3 per la sola suite pgTAP, le altre per migrate, driver, mypy e forme |
| rossi noti sullo scratch (`baseline-rossi-scratch.tsv`) | ↓ | `scripts/ci-local.sh` su `zeroerp_ruoli` | 11 (1 `ERRORE_FIXTURE` / 10 `ASSERZIONE`) (12). Il 29-12: 7 (1 / 6) |
| rossi noti in sviluppo (`baseline-rossi.tsv`) | ↓ fino a 0 | la corsa su dbdev | 2 (1 / 1). Il 29-12: 1 (1 / 0) |
| soglia dei `throws_ok` senza discriminante | ↓, a cricchetto | `guardrail_pgtap_preambolo.py` | 93: ferma. Il 29-12 scende a 90, poi a 87 |
| file con `pgtap-runner: owner` | si **legge**: ogni motivo dev'essere ancora vero | il motivo scritto nel file | 276 (261): il 20,5% della suite (21,0%). Dei 108 file nuovi 13 sono `owner`, il 12%: al 10-12 erano il 30% |
| file con uno `skip()` | si **legge**: su un DB vuoto contano verdi | — | 129 (128). Il 29-12, lanciati sullo scratch senza dati, 37 saltavano 128 asserzioni perché i dati mancavano: riscritti tutti, **nessuno** |
| file con l'utente `'1'` fisso | = 0 | — ⚠️ nessun presidio | 0 |
| schemi senza nessun file pgTAP | colore: dice dove il comportamento non è ancora scritto | — | nessuno; `acquisti` resta a un file solo |

### Registri e rubinetti

| Indicatore | Verso | Chi lo presidia | 26-12 |
| --- | --- | --- | --- |
| `rls_perimetro_debito` (righe del seed) | ↓ | `test-rls-perimetro-scoperto` + `vw_rls_perimetro_scoperto` | 6 (6), ma non le stesse: escono `config.token_monouso` (11-12) e `anagrafiche.resellers_billing_account` (19-12), entrano due tabelle di `acquisti` che nominano un indirizzo, ora protetto (26-12). Quattro righe su sei sono di `acquisti` |
| `SECURITY DEFINER` senza `pg_temp` / con `public` prima di `pg_catalog` | = 0, divieto dal 2026-11-03 (D6-bis) | `test-security-definer-search-path-v1` (test 4 e 5) | 0 / 0 |

### Codici errore

| Indicatore | Verso | Chi lo presidia | 26-12 |
| --- | --- | --- | --- |
| codici a catalogo / con `obsoleto_dal` | colore | — | 1.501 / 168 (1.376 / 141) |
| codici senza messaggio `it` | = 0 | ⚠️ nessun presidio lato DB (il BE ha il ripiego) | 7 (6), tutti `W_`: il nuovo è `W_FATTURA_CLIENTE_DA_RISOLVERE` |

I messaggi per lingua li legge il gemello BE/FE: un numero, una sede.

### Liquibase e guardrail

| Indicatore | Verso | Chi lo presidia | 26-12 |
| --- | --- | --- | --- |
| changeSet in `migrations_v2` | colore | — | 9.079 (8.284) |
| file di changeSet senza `logicalFilePath` | = 0 | ⚠️ nessun presidio (la regola è in [AGENTS.md](../../../.codex/AGENTS.md)) | 36 |
| guardrail scritti / chiamati in `ci-validate` | uguali, salvo l'hook locale `guardrail_no_db_migrate` | revisione | 12 / 11 |

### Documentazione

| Indicatore | Verso | Chi lo presidia | 26-12 |
| --- | --- | --- | --- |
| pagine `manual/` / pagine auto-generate | colore: si legge con lo spessore del dominio | — | 2.362 / 2.656 (2.075 / 2.498): +287 scritte, +158 auto-generate. ⚠️ La differenza **non** è doc mancante: le tabelle di `storico` senza pagina ripetono la madre, e delle 203 funzioni senza una pagina **propria** (330) 184 sono nominate nella pagina di un altro oggetto, in una nota di dominio o in una guida. Mai nominate: **19 su 1.849** (73 su 1.700). Conteggio fatto a parte, non dallo script; «nominata» non prova che la spiegazione basti |

### Catalogo (`--catalogo`, dbdev)

| Indicatore | Verso | Chi lo presidia | 26-12 |
| --- | --- | --- | --- |
| codici nominabili dal DB (`vw_codici_errore_da_dichiarare`) — ⛔ **misura, non debito** | colore: cresce col dominio | — (il debito è `codici_errore_senza_policy`, a **0**, presidiato da `test_error_codes_db_policy_guardrail`) | 1.104 (995) |
| FK da decidere, o decise e non applicate | ↓ | `vw_fk_da_decidere` (dal 9-11: la vista di prima, `vw_fk_con_indice_missing_policy`, contava le FK già coperte ed è ritirata) | 509 (513): scende di poco, ancora senza un verso |
| indici ridondanti per prefisso | = 0 | `vw_indici_ridondanti_prefisso` (⚠️ coda di lavoro, nessun pgTAP la tiene a zero) | 1 (1): lo stesso, `ix_vendite_preventivi_righe_preventivo_id`. Tolto da `20261228-12`, applicato il 29-12: 0 |
| processi che bypassano la RLS | = 0 | `vw_processi_che_bypassano` | 0 |
| tabelle con RLS / con `FORCE` | `FORCE` = 0 (invariante dell'owner, Q-3) | presidio di postura (D17) | 199 / 0 (187 / 0); `acquisti` resta a 0 tabelle su 9 |
| trigger / con la fase nel nome / dai due guard per-figlia | la fase ↑; il per-figlia è colore (D9) | — | 3.547 / 2.709 / 941 (3.454 / 2.627 / 927): la fase resta al 76% |
| trigger su `catalogo.articoli` | colore: la tabella con più figlie (D9) | — | 56 |

### Che cosa non si misura, e perché

| Cosa | Perché no |
| --- | --- |
| Copertura vera della suite | Non c'è un comando: «funzione nominata in un pgTAP» (62% all'08-09) è un limite superiore, essere nominata non è essere collaudata |
| I rossi della CI di oggi | Stanno nel log della corsa, che scade: si leggono con `pgtap-baseline-ci-rientrati.sh` il giorno stesso, non da qui |
| Prestazioni dei piani | Si misurano nel brief che le tocca, dopo le statistiche (D15), e portano la macchina e la data: un millisecondo non è un indicatore di struttura |
| Rilievi dei guardrail | Sono già un cancello a zero: se ce n'è uno, la CI è rossa |
| Header di licenza mancanti | L'hook guarda solo i file **aggiunti**, per scelta; non c'è un comando sull'intero repo |

---

## 3. La scorecard pesata — rilettura del 2026-12-26

Il **peso** è la conseguenza di un difetto nell'area. Un voto che si muove dice il suo perché;
uno fermo dice che cosa lo tiene fermo. «Era» è il voto della rilettura precedente (10-12). Le
sigle D1 … D36 sono i difetti della lettura zero.

| Area | Peso | Voto | Era | Che cosa lo tiene dov'è |
| --- | --- | --- | --- | --- |
| Catena di verifica (CI) | 🔴 alto | **8** | 8 | La condizione scritta il 10-12 si è avverata: il cancello B-7 è verde, la suite gira ed è verde dal 22-12, coi soli rossi noti (12 su 1.345). Non sale perché le corse rosse su `Tito-dev` sono 114 su 139, e si continua a fondere sul rosso: una spia quasi sempre accesa smette di avvisare. Il registro è indietro di due rientrati |
| Perimetro dei dati (RLS) | 🔴 alto | **8,5** | 8,5 | Contatti, indirizzi e conti seguono il ruolo cliente anche in RLS (26-12), e il perimetro su una chiave ha un nome solo. La tiene `acquisti`, senza RLS su nessuna delle 9 tabelle (D8): quattro delle sei righe di debito sono sue |
| Copertura test | 🔴 alto | **6,5** | 6,5 | Migliora: 12 rossi misurati in CI, scratch a 11, e fra i file nuovi gli `owner` sono il 12% (30%). Non sale perché la quota sull'intera suite resta al 20,5%, i motivi dei 276 non sono riletti e `acquisti` ha sempre un file solo, sulla forma (D7, D8) |
| Postura di sicurezza degli oggetti | 🟠 medio | **9,5** | 9 | Sale: ciò che la teneva è fatto, l'app non ha più privilegi su `config.token_monouso` (11-12). In più le funzioni trigger `SECURITY DEFINER` le monta solo il proprietario (23-12), l'app legge i registri di `dbops` e non li scrive (25-12), `pagamenti` si scrive solo dai verbi. DEFINER a zero difetti di `search_path` |
| Simmetria del dominio | 🟠 medio | **non votata** | — | L'ordine di costruzione non si vota. Si presidia la regola: *ogni decisione su `vendite` vale per `acquisti`* (D8) |
| Osservabilità dei presidi | 🟠 medio | **7,5** | 7,5 | Il catalogo dei presidi è fermo a 61 voci. Il registro degli errori conserva i valori e compone la frase in un posto solo. Ciò che la tiene non si è mosso: il rumore dei processi ritirati nella vista dei job |
| Gestione del debito | 🟠 medio | **8** | 8 | Ferma: scratch 12 → 11, FK da decidere 513 → 509, le revisioni di `magazzino`, `pagamenti` e `anagrafiche` chiuse. Ma `throws_ok` è fermo a 93, i runner `owner` non sono riletti, l'indice ridondante del 10-12 è ancora lì e il registro della CI non è stato aggiornato |
| Pattern trigger e automazioni | 🟡 basso | **8** | 8 | Ferma: la fase è al 76%, il per-figlia è a 941 (D9) |
| Error handling / codici errore | 🟡 basso | **9** | 9 | Codici senza policy a zero, 1.104 nominabili tutti dichiarati; quindici codici orfani e cinque doppioni ritirati (14-12); un rifiuto non racconta i dati di un'altra azienda. Sette `W_` senza messaggio (D11-bis) |
| Disciplina Liquibase | 🟡 basso | **9** | 9 | 795 changeSet in sedici giorni, nessuno nuovo senza `logicalFilePath` (36 file, fermi, e ancora senza presidio) |
| Documentazione | 🟡 basso | **9** | 8,5 | Sale: le funzioni mai nominate in una pagina scritta a mano, una nota o una guida scendono da 73 a 19 su 1.849, e `magazzino` ha la sua guida, che era ciò che mancava. Restano da scrivere le pagine dello SDI e le 19 |
| Naming | 🟡 basso | **8** | 8 | Fase dei trigger al 76%. I vincoli (94-99%) non sono riletti |

---

## 4. Che cosa non è un difetto

* ⛔ **`contabilita` vuoto.** Fuori perimetro per decisione: se servirà, sarà un
  aggancio a una contabilità esterna, con la forma dettata dal sistema di
  destinazione. Zero test su zero oggetti non è un gap.
* ⛔ **Un dominio modellato che aspetta il suo turno** (`acquisti`, e
  `magazzino` prima dei suoi lotti). Il progetto è nato DB-first per scelta
  (Tid, chiarita il 2026-10-04): un anno sul solo DB per fissare nomi,
  trigger e regole, e poi BE e FE. Proprio l'assenza di consumatori ha reso
  economici i refactor pesanti — rinomine di colonne, la ripartenza in
  `migrations_v2` — che con BE e FE già scritti molti non si sarebbero fatti.
  L'ordine di costruzione non si vota (§3); il difetto, se c'è, è una decisione
  di `vendite` non riportata su `acquisti` (D8).
* ⛔ **Il numero di trigger per tabella, di per sé.** È la conseguenza del numero
  di figlie. Il difetto è la *forma* del pattern (D9), non il conteggio.
* ⚠️ **Il mix `VARCHAR + CHECK` vs tabella-lookup.** Febbraio chiedeva una guida:
  il criterio è oggi scritto in `linee-guida-sql.md` §«esiste già una chiave
  stabile per-design?» e in memoria (JSONB vs tabella-vocabolario). Voce chiusa.
* ⚠️ **`relforcerowsecurity = false` ovunque.** È corretto: l'owner deve poter
  fare manutenzione. Il pgTAP che deve esercitare le policy accende `FORCE` da
  sé. Non confondere questo con le policy inerti (D4), che sono tutt'altro.
* ⚠️ **Il `makefile` locale usa `--contexts="!test AND !provision"`** e quindi
  carica anche `dati_macchina`, mentre la CI usa
  `--contexts="!provision and !dati_macchina"`. È **voluto**: sul DB di sviluppo i
  dati di macchina servono.

---

## 5. Quando e come si rilegge

* **Quando**: alla chiusura di un cantiere DB grosso, dopo una corsa CI che tocca `db/`, o
  quando un indicatore si muove senza che nessuno sappia perché. Non a calendario: una
  rilettura senza niente di nuovo è rumore.
* **Come**: si lancia lo script (con `--catalogo` su dbdev), si confronta con la colonna della
  rilettura precedente, e per ogni riga che si è mossa ci si chiede **perché**. Poi si
  riscrivono la colonna di §2, la data in testa e i voti di §3 che hanno un motivo per muoversi.
* ⛔ **Un indicatore nuovo** entra nello script **e** nella tabella di §2 nello stesso giro, col
  suo verso e il suo presidio (o col «nessun presidio» scritto). Uno solo dei due non basta.
* ⛔ **Un indicatore del catalogo** legge struttura o un registro di presidio, mai le righe di
  lavoro: «quante fatture ci sono» non è qualità.
* ⭐ Un difetto trovato rileggendo **non si scrive qui**: va nel brief del suo tema (regola «un
  tema, un brief», [AGENTS.md](../../../.codex/AGENTS.md)) o nel
  [registro dei residui](work-in-progress/registro-residui-aperti.md). Qui pesa solo sul voto.

---

## 6. Il lato applicativo

Backend e frontend hanno il loro documento gemello,
[qualita-be-fe-indicatori.md](qualita-be-fe-indicatori.md), con lo stesso formato. Un indicatore
che sta sul confine (i messaggi d'errore per lingua, gli smoke) vive in **uno** dei due, e
l'altro lo rimanda. Il punto d'incontro è la [mappa concentrica](../mappa-concentrica.md) §«La
qualità si misura».
