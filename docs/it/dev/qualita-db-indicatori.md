# Qualità del database — indicatori e lezioni

> **Ultimo aggiornamento**: 10 dicembre 2026 — rilettura completa: gli indicatori di §2 e la
> scorecard di §3 coi numeri del 10-12 (salgono Debito e Trigger a 8).
> Il repo è letto al commit `7ac236777`. La precedente: 29-11.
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
> * La **lettura zero**: [migliorie generali DB](work-in-progress/migliorie-generali-da-test-valutazione.md)
>   (08-09-2026 →, ancora aperta), con i difetti trovati e come si chiudono.

---

## Come si legge

Questo documento non serve a dare un voto al database: serve a **non dimenticare le lezioni**
e a tenere d'occhio, nel tempo, i parametri che dicono se il lavoro sta peggiorando in silenzio.

Ha tre parti:

1. **le lezioni** (§1), che non scadono;
2. **gli indicatori** (§2): che cosa si legge, in che verso deve andare, chi lo presidia. I
   valori li stampa `scripts/indicatori-qualita-db.sh`, e il comando **è** la definizione
   dell'indicatore;
3. **la scorecard pesata** (§3), riscritta a ogni rilettura.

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

La colonna «10-12» è la lettura di quel giorno (la precedente, del 29-11, è fra parentesi dove il valore si è mosso). Si **sovrascrive** a ogni rilettura: la storia
sta in git.

⚠️ Il **catalogo** di dbdev è stato letto la notte dell'11-12, dopo l'apply del giro 4 di `magazzino`
(`20261210-34 … -54`, alle 00:32): lo comprende. Il suo peso noto è di 26 trigger, tutti con la fase
nel nome; il repo invece è quello del 10-12, senza quel giro.

### Suite pgTAP

| Indicatore | Verso | Chi lo presidia | 10-12 |
| --- | --- | --- | --- |
| file pgTAP | colore | la suite in `ci-validate` | 1.243 (1.182) |
| rossi noti in CI (`baseline-rossi-ci.tsv`) | ↓ | cancello in CI; scende **solo** con `pgtap-baseline-ci-rientrati.sh` sul log della corsa, il giorno stesso | 14 (3 `ERRORE_FIXTURE`, 11 `ASSERZIONE`) (17); la corsa `48533048877` del 10-12 ne vede 14 su 1.238, gli stessi del registro: nessuna regressione, nessun rientrato |
| ultimo commit del registro della CI | non più vecchio dell'ultima corsa CI | ⚠️ nessun presidio | 09-12 (29-11). La suite è verde nella corsa `48533048877` (10-12 mattina, `b16b53f75`). ⚠️ Dalle 15:30 dello stesso giorno le sei corse di `Tito-dev` sono rosse **prima** della suite: installazione del driver, pre-commit, cancello B-7 dei codici errore. Su quei commit i pgTAP in CI non sono girati |
| rossi noti sullo scratch (`baseline-rossi-scratch.tsv`) | ↓ | `scripts/ci-local.sh` su `zeroerp_ruoli` | 12 (1 `ERRORE_FIXTURE` / 11 `ASSERZIONE`) (14) |
| rossi noti in sviluppo (`baseline-rossi.tsv`) | ↓ fino a 0 | la corsa su dbdev | 2 (1 / 1) |
| soglia dei `throws_ok` senza discriminante | ↓, a cricchetto | `guardrail_pgtap_preambolo.py` | 93: ferma |
| file con `pgtap-runner: owner` | si **legge**: ogni motivo dev'essere ancora vero | il motivo scritto nel file | 261 (244): il 21,0% della suite (20,6%). Dei 67 file nuovi 20 sono `owner`, il 30%: al 29-11 erano la metà |
| file con uno `skip()` | si **legge**: su un DB vuoto contano verdi | — | 128 (126) |
| file con l'utente `'1'` fisso | = 0 | — ⚠️ nessun presidio | 0 |
| schemi senza nessun file pgTAP | colore: dice dove il comportamento non è ancora scritto | — | nessuno; `acquisti` resta a un file solo |

### Registri e rubinetti

| Indicatore | Verso | Chi lo presidia | 10-12 |
| --- | --- | --- | --- |
| `rls_perimetro_debito` (righe del seed) | ↓ | `test-rls-perimetro-scoperto` + `vw_rls_perimetro_scoperto` | 6 → **5** dall'11-12 (`20261210-59`: esce la riga 93, `config.token_monouso`) |
| `SECURITY DEFINER` senza `pg_temp` / con `public` prima di `pg_catalog` | = 0, divieto dal 2026-11-03 (D6-bis) | `test-security-definer-search-path-v1` (test 4 e 5) | 0 / 0 |

### Codici errore

| Indicatore | Verso | Chi lo presidia | 10-12 |
| --- | --- | --- | --- |
| codici a catalogo / con `obsoleto_dal` | colore | — | 1.376 / 141 (1.311 / 136) |
| codici senza messaggio `it` | = 0 | ⚠️ nessun presidio lato DB (il BE ha il ripiego) | 6 (tutti `W_`) |

I messaggi per lingua li legge il gemello BE/FE: un numero, una sede.

### Liquibase e guardrail

| Indicatore | Verso | Chi lo presidia | 10-12 |
| --- | --- | --- | --- |
| changeSet in `migrations_v2` | colore | — | 8.284 (7.695) |
| file di changeSet senza `logicalFilePath` | = 0 | ⚠️ nessun presidio (la regola è in [AGENTS.md](../../../.codex/AGENTS.md)) | 36 |
| guardrail scritti / chiamati in `ci-validate` | uguali, salvo l'hook locale `guardrail_no_db_migrate` | revisione | 12 / 11 |

### Documentazione

| Indicatore | Verso | Chi lo presidia | 10-12 |
| --- | --- | --- | --- |
| pagine `manual/` / pagine auto-generate | colore: si legge con lo spessore del dominio | — | 2.075 / 2.498 (2.051 / 2.294): +204 pagine auto-generate, +24 scritte. ⚠️ La differenza **non** è doc mancante: le 72 tabelle di `storico` senza pagina ripetono la madre, e delle 330 funzioni senza una pagina **propria** 257 sono nominate nella pagina di un altro oggetto, in una nota di dominio o in una guida. Mai nominate: 73 su 1.700 (60 su 1.562), 19 delle quali sono i `fn_scope_ef_*`. Conteggio fatto a mano, non dallo script; «nominata» non prova che la spiegazione basti |

### Catalogo (`--catalogo`, dbdev)

| Indicatore | Verso | Chi lo presidia | 10-12 |
| --- | --- | --- | --- |
| codici nominabili dal DB (`vw_codici_errore_da_dichiarare`) — ⛔ **misura, non debito** | colore: cresce col dominio | — (il debito è `codici_errore_senza_policy`, a **0**, presidiato da `test_error_codes_db_policy_guardrail`) | 995 (913) |
| FK da decidere, o decise e non applicate | ↓ | `vw_fk_da_decidere` (dal 9-11: la vista di prima, `vw_fk_con_indice_missing_policy`, contava le FK già coperte ed è ritirata) | 513 (499): **sale**, e ancora senza un verso |
| indici ridondanti per prefisso | = 0 | `vw_indici_ridondanti_prefisso` (⚠️ coda di lavoro, nessun pgTAP la tiene a zero) | **1** (0): `ix_vendite_preventivi_righe_preventivo_id`, coperto da `uq_preventivi_righe_riga_nr` nato con `20261208-08` |
| processi che bypassano la RLS | = 0 | `vw_processi_che_bypassano` | 0 |
| tabelle con RLS / con `FORCE` | `FORCE` = 0 (invariante dell'owner, Q-3) | presidio di postura (D17) | 187 / 0 (179 / 0); `acquisti` resta a 0 tabelle su 8 |
| trigger / con la fase nel nome / dai due guard per-figlia | la fase ↑; il per-figlia è colore (D9) | — | 3.454 / 2.627 / 927 (2.849 / 2.089 / 924): la fase al 76% (73%). Dei 605 in più, 276 sono dell'automazione `PADRI_ESISTENTI`; il per-figlia è quasi fermo |
| trigger su `catalogo.articoli` | colore: la tabella con più figlie (D9) | — | 56 (54) |

### Che cosa non si misura, e perché

| Cosa | Perché no |
| --- | --- |
| Copertura vera della suite | Non c'è un comando: «funzione nominata in un pgTAP» (62% all'08-09) è un limite superiore, essere nominata non è essere collaudata |
| I rossi della CI di oggi | Stanno nel log della corsa, che scade: si leggono con `pgtap-baseline-ci-rientrati.sh` il giorno stesso, non da qui |
| Prestazioni dei piani | Si misurano nel brief che le tocca, dopo le statistiche (D15), e portano la macchina e la data: un millisecondo non è un indicatore di struttura |
| Rilievi dei guardrail | Sono già un cancello a zero: se ce n'è uno, la CI è rossa |
| Header di licenza mancanti | L'hook guarda solo i file **aggiunti**, per scelta; non c'è un comando sull'intero repo |

---

## 3. La scorecard pesata — rilettura del 2026-12-10

Il **peso** è la conseguenza di un difetto nell'area. Un voto che si muove dice il suo perché;
uno fermo dice che cosa lo tiene fermo. «Era» è il voto della rilettura precedente (29-11). Il
dettaglio di ogni voto sta nella lettura zero, §5.

| Area | Peso | Voto | Era | Che cosa lo tiene dov'è |
| --- | --- | --- | --- | --- |
| Catena di verifica (CI) | 🔴 alto | **8** | 8 | Ferma, con due fatti opposti. La condizione scritta il 29-11 per tornare a 8,5 si è avverata: regressione chiusa, registro allineato alla corsa (14 su 14, `48533048877`), e le due regressioni dell'08-12 chiuse il giorno dopo. Ma dal pomeriggio del 10-12 sei corse di fila su `Tito-dev` sono rosse prima della suite, e si è continuato a fondere: l'ultima è ferma al cancello B-7 (`E_MAG_CHIAMATA_NON_VALIDA`, `E_MAG_STORNO_INCOERENTE`). Torna a 8,5 quando quel cancello è verde e la suite gira sul commit di testa |
| Perimetro dei dati (RLS) | 🔴 alto | **8,5** | 8,5 | D18 è chiusa (01-12): la catena delle istanze si ricalcola intera. Il test di ruolo delle policy si calcola una volta per istruzione, con un presidio (10-12). La tiene `acquisti`, senza RLS su nessuna delle 8 tabelle (D8): era uno dei due motivi del 29-11, ed è quello che resta |
| Copertura test | 🔴 alto | **6,5** | 6,5 | Meglio di poco: rossi noti della CI a 14, scratch a 12, e i file nuovi `owner` scendono dalla metà al 30%. Non sale perché la quota sull'intera suite non cala (21%), i motivi dei 261 non sono riletti, i 3 `ERRORE_FIXTURE` restano e `acquisti` ha sempre un file solo, sulla forma (D7, D8) |
| Postura di sicurezza degli oggetti | 🟠 medio | **9** | 9 | La regressione del 29-11 è letta e chiusa: due prove spostate in un file che gira come proprietario, non un privilegio mancante a un ruolo. DEFINER a zero difetti di `search_path`; i token monouso si scrivono dai verbi. Resta da togliere all'app la scrittura diretta su `config.token_monouso` (giro 2 dell'area clienti) |
| Simmetria del dominio | 🟠 medio | **non votata** | — | L'ordine di costruzione non si vota. Si presidia la regola: *ogni decisione su `vendite` vale per `acquisti`* (D8) |
| Osservabilità dei presidi | 🟠 medio | **7,5** | 7,5 | Il catalogo dei presidi è a 61 voci. Nessun fatto nuovo su ciò che la tiene: il rumore dei processi ritirati nella vista dei job |
| Gestione del debito | 🟠 medio | **8** | 7,5 | Sale: D18, ferma da otto settimane, è chiusa; le 151 funzioni che passavano al log il `tx_id` della riga sono a zero, col cancello; registro della CI 17 → 14, scratch 14 → 12. Non di più: le FK da decidere salgono a 513 senza un verso, `throws_ok` è fermo a 93, i runner `owner` non sono riletti, e un indice ridondante è tornato |
| Pattern trigger e automazioni | 🟡 basso | **8** | 7,5 | Sale: l'ordine dei guard è una regola scritta, fase per fase (lucchetti, immutabilità, padre, valore), e il padre inesistente ha un'automazione sola. La fase è al 76%. Restano i residui a registro (prefisso accorciato su otto tabelle) e il per-figlia (927, D9) |
| Error handling / codici errore | 🟡 basso | **9** | 9 | Codici senza policy a zero, 995 nominabili tutti dichiarati. Due codici di `magazzino` hanno allargato il loro significato e il cancello B-7 li ha fermati: il presidio morde, la decisione manca. Sei `W_` senza messaggio (D11-bis) |
| Disciplina Liquibase | 🟡 basso | **9** | 9 | 589 changeSet in undici giorni, nessuno nuovo senza `logicalFilePath` (36 file, fermi, e ancora senza presidio) |
| Documentazione | 🟡 basso | **8,5** | 8,5 | Ferma: la copertura regge il passo dello sviluppo. Su 1.700 funzioni, 73 (4,3%) non sono nominate in nessuna pagina scritta a mano, nota di dominio o guida; erano 60 su 1.562 (3,8%). Tre guide nuove (righe del documento, distinta dei kit, unità di misura) coprono le regole; manca quella di `magazzino` |
| Naming | 🟡 basso | **8** | 8 | Fase dei trigger al 76%. I vincoli (94-99%) non sono riletti |

---

## 4. Quando e come si rilegge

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
  tema, un brief», [AGENTS.md](../../../.codex/AGENTS.md)) o, finché è aperta, nella lettura
  zero. Qui pesa solo sul voto.

---

## 5. Il lato applicativo

Backend e frontend hanno il loro documento gemello,
[qualita-be-fe-indicatori.md](qualita-be-fe-indicatori.md), con lo stesso formato. Un indicatore
che sta sul confine (i messaggi d'errore per lingua, gli smoke) vive in **uno** dei due, e
l'altro lo rimanda. Il punto d'incontro è la [mappa concentrica](../mappa-concentrica.md) §«La
qualità si misura».
