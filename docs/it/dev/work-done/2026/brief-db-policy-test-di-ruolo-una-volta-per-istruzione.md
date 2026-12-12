# Brief DB — Il test di ruolo delle policy, calcolato una volta per istruzione

> Aperto il 2026-12-09 (Tid: «sì, apri il brief»). Ultima revisione: 2026-12-10.

## ⏭️ Chi riparte — aggiornato al 2026-12-10

**Nessuno: il brief è chiuso e archiviato il 2026-12-10 (Tid).** Le policy e le quattro viste del cruscotto sono
applicate, coi pgTAP verdi, la doc rigenerata e la misura come app dopo l'apply (§8). Nessun debito residuo.


| #   | Chi            | Che cosa                                                                                                                   | Dove         | Aspetta |
| --- | -------------- | -------------------------------------------------------------------------------------------------------------------------- | ------------ | ------- |
| 1   | sessione DB    | ✅ 2026-12-09 Analisi: la causa, la cura provata in transazione annullata, i censimenti                                     | §2, §3, §4   | —       |
| 2   | Tid            | ✅ 2026-12-09 Q-TR-1 … Q-TR-4, tutte come proposto                                                                          | §5           | 1       |
| 3   | sessione DB    | ✅ 2026-12-09 La costruzione: i changeSet delle policy, il generatore dello storico, il presidio, le linee guida e le guide | §6, §6-ter   | 2       |
| 4   | sessione nuova | ✅ 2026-12-09 `/verifica-db` del giro                                                                                       | §6-quater    | 3       |
| 5   | Tid            | ✅ 2026-12-09 Apply, pgTAP verdi, doc rigenerata; il commit                                                                 | §6-quinquies | 4       |
| 6   | team BE/FE     | ✅ 2026-12-10 L'`EXPLAIN` del cruscotto come app rifatto, con lo stesso script del 2026-12-09                               | §6-sexies    | 5       |
| 7   | sessione DB    | ✅ 2026-12-10 R-L-1 costruita, con R-L-4 e R-L-5 trovate verificandola; R-L-2 e R-L-3 chiuse con «va bene così»             | §8           | 6       |
| 8   | sessione nuova | Saltata (Tid, 2026-12-10): `/verifica-db` del giro delle viste                                                             | §8           | 7       |
| 9   | Tid            | ✅ 2026-12-10 L'apply di `20261209-35` e `-36`, i pgTAP verdi, la doc rigenerata, il commit                           | §8           | 7       |
| 10  | sessione DB    | ✅ 2026-12-10 La misura come app dopo l'apply (Tid: si fa da qui, senza aspettare il BE)                                    | §8           | 9       |

**Decisioni aperte di Tid:** nessuna. **Da committare:** niente.

> **Brief vicini verificati:** in `work-in-progress/` nessun brief tratta la forma delle policy. La misura che ha
> fatto nascere il lavoro sta in
> [brief-db-accessi-area-clienti](../../work-in-progress/brief-db-accessi-area-clienti.md) (§«Il nucleo INVOKER, la costruzione»,
> «Prestazioni»), che ne resta fuori: la policy non è del suo perimetro. Il precedente della stessa famiglia, chiuso,
> è [brief-db-plancache-funzioni-con-query-incorporate](brief-db-plancache-funzioni-con-query-incorporate.md)
> (D-3b-2, 2026-10-18): il perimetro dell'operatore calcolato una volta per istruzione. Questo brief completa quella
> decisione sull'altro termine della policy e non ne revoca nessuna.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle funzioni di scope, il risolutore, il
> generatore dello storico, `fn_utente_di_sessione`, il 2026-12-09):
>
> * [linee-guida-sql](../../../linee-guida-sql.md) §10.3 (gli esempi della policy, tre forme) e §10.4 —
>   **indietro dopo il giro**: mostrano il test di ruolo nudo. Si aggiornano nel giro;
> * [contratto-guc-app](../../../guide/contratto-guc-app.md), «Area tecnica — esempi» (la policy completa) —
>   **indietro dopo il giro**, si aggiorna; §5 «Fail-closed» resta **coerente**: senza la GUC la sottoquery vale
>   falso e la lettura dà zero righe, come oggi;
> * [Un database che resta veloce](../../../guide/database-che-resta-veloce.md) §4 — **indietro**: manca il sintomo
>   «ogni tabella sotto policy stimata a una manciata di righe». Si aggiunge nel giro;
> * [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md),
>   [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md),
>   [emittenti-fiscali](../../../guide/emittenti-fiscali.md),
>   [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md),
>   [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md),
>   [storicizzazione-tabelle](../../../guide/storicizzazione-tabelle.md), la nota
>   `dbzero/anagrafiche/_emittente-del-billing-account` — **coerenti**: descrivono il cancello della veste, non
>   la forma in cui la policy lo scrive;
> * le pagine manuali `dbzero/script/manual/fn_scope_ef_whitelist*` (quattro) mostrano la policy nella forma di
>   prima della D-3b-2: già indietro, da allineare nel giro (§6).
>
> **Guide verificate alla costruzione** (`scripts/guide_coinvolte.py` sui 13 file del giro, il 2026-12-09: 45 guide e
> 10 note di dominio, perché le policy stanno su 186 tabelle): nessuna guida né nota scrive il test di ruolo, in
> SQL o in prosa (cercato `current_setting('app.ruolo` e `ruolo_applicativo' … =` in tutte); descrivono il cancello
> della veste, non la sua grafia: **coerenti**. Aggiornate nel giro `contratto-guc-app` e
> `database-che-resta-veloce`. I 38 nomi senza guida sono tabelle e funzioni che esistevano già, toccate solo
> nella policy: nessun orfano nuovo.

---

## 1. Il problema

Il cruscotto di competenza (`vendite.vw_dash_competenza_gruppi`) rilegge `vendite.attivita_fatturabili` per intero
una volta per ogni gruppo, e la policy di quella tabella risolve l'emittente per ognuna delle sue righe. L'indice
che servirebbe c'è (`uq_attivita_fatturabili_commessa_attivita`), e la condizione di join è leakproof
(linee-guida §8.5-bis): il pianificatore non lo usa perché crede che le commesse del mese siano **una**.

Il difetto non è del cruscotto: è della forma di ogni policy.

## 2. La causa

La forma standard della policy (linee-guida §10.3) scrive il cancello della veste come confronto nudo:

```sql
USING ((current_setting('app.ruolo_applicativo', true) = 'OPERATORE')
       AND script.fn_scope_ef_perimetro((SELECT …perimetro…), <emittente della riga>))
```

Sotto la policy il pianificatore non tratta `current_setting(…) = 'OPERATORE'` come una costante: lo stima come
un'uguaglianza qualunque, lo 0,5% delle righe (la selettività di default di `=`), e ci moltiplica il terzo di
default della funzione di scope. Ogni tabella sotto policy risulta stimata a circa lo **0,2%** delle sue righe,
qualunque cosa contenga e qualunque operatore guardi. Fuori dalla policy lo stesso confronto è riconosciuto come
costante e non pesa sulla stima: per questo da owner il piano è un altro (§13.1).

Su un'unione di più tabelle sotto policy l'errore si moltiplica: il pianificatore sceglie cicli annidati con la
tabella interna letta per intero a ogni giro, convinto che il giro sia uno. Il costo cresce col prodotto delle
righe, non con la loro somma.

Il perimetro dell'utente ha già la forma che non sbaglia: una sottoquery scalare non correlata, che PostgreSQL
calcola una volta (InitPlan, §10.3, D-3b-2 del 2026-10-18). Il cancello della veste è rimasto nudo.

## 3. La cura, provata

### 3.1 La forma

Il test di ruolo nella stessa forma del perimetro:

```sql
USING ((SELECT current_setting('app.ruolo_applicativo', true) = 'OPERATORE')
       AND script.fn_scope_ef_perimetro((SELECT …perimetro…), <emittente della riga>))
```

La semantica non cambia: la GUC ha lo stesso valore per tutta l'istruzione, e una sessione senza GUC dà ancora
falso (zero righe, il fail-closed del contratto delle GUC). Il valore diventa un parametro calcolato una volta, e
la stima perde il fattore dello 0,5%. Restano il mezzo di default di un parametro booleano e il terzo della funzione
di scope, cioè un sesto delle righe, che è sopportabile (§3.2: 100 su 599). ⚠️ Fino al 2026-12-09 qui c'era «Resta
il terzo»: il mezzo del parametro mancava (§6-bis, V-1).

### 3.2 Le prove (fatti datati: dbdev, 2026-12-09, sessione DB)

⚠️ (2026-12-10) Non è vero: dal server DB `zeroerp_app` si raggiunge, con l'accesso dei pgTAP. Il §8 è misurato così.
La sessione DB non ha le credenziali di `zeroerp_app`. L'app si è emulata da owner con `FORCE ROW LEVEL SECURITY`
sulle nove tabelle sotto policy che la vista legge, in transazioni annullate. Con il `FORCE` anche i risolutori
`SECURITY DEFINER` subiscono la policy, quindi i tempi assoluti sono gonfiati: valgono i rapporti e la forma dei
piani. I gruppi coincidono con quelli misurati dal BE come app (426 per tid a novembre, 49 per terenzi a giugno).

* **Le stime, tabella per tabella** (forma di oggi): `vendite.commesse` 1 contro 599, `vendite.commesse_attivita`
  3 contro 1672, `vendite.attivita_fatturabili` 1 contro 65.
* **Una tabella temporanea**, due policy che differiscono solo nel test di ruolo: la stima passa da 1 a 100 righe
  su 599.
* **Il cruscotto**, con le 12 policy delle nove tabelle riscritte nella forma nuova: `attivita_fatturabili` si
  legge per indice, a chiave, una volta per gruppo; tid da ~4,1 s a ~0,64 s.
* **L'equivalenza**: le righe della vista prima e dopo sono identiche (`EXCEPT ALL` nei due versi a zero, 1240 e 88
  righe). È un controesempio cercato, non la prova della regola: quella è la semantica della §3.1.

### 3.3 La misura del BE (dbdev, 2026-12-09, come app)

Tutta la vista circa 760 ms per tid (426 gruppi) e circa 125 ms per terenzi (49). Di questi, circa 220 ms sono la
rilettura di `attivita_fatturabili` per gruppo. Dopo l'apply il team BE/FE rifà la misura con lo stesso script
(passo 6), che conviene tenere in `scripts/`.

`script.fn_sorgente_documento` (circa 145 ms) **non** è di questo brief: cerca il documento del gruppo con un
`EXECUTE` dinamico, una volta per gruppo, perché ogni gruppo ha la sua sorgente (guida `sorgente-polimorfa`). È un
costo lineare, senza un lavoro ripetuto.

## 4. I censimenti (dbdev, 2026-12-09)

* **Le policy**: 208 `USING` e 127 `WITH CHECK` con il test di ruolo nudo, su 209 policy di 186 tabelle (`OPERATORE`
  183, `CLIENTE` 23, `FORNITORE_PORTALE` 2). Nessun'altra forma del test di ruolo. Quattro policy non hanno il test.
  `anagrafiche.identita_digitali.rls_identita_digitali_non_cliente` confronta la **colonna** `ruolo_applicativo`, non
  la GUC: fuori.
* **Chi le scrive**: 110 changelog di `00_schema`, 8 di `20_code` (fra cui `20261107-54`, la coda dei lavori),
  e il generatore `dbops.fn_storico_arma_scope`, che crea le policy dello storico in `90_end` (`20260911-29`) e in
  `ci_apply` (`20260912-31`).
* **I pgTAP che leggono il testo delle policy**: 24 file nominano `pg_policies` (o `polqual`) e la veste. Il caso
  noto, `storico/test-storico-scope-congelato-v1`, cerca `'OPERATORE'` con un `LIKE` che resta vero. Gli altri si
  leggono uno per uno nella costruzione.
* **I presidi che derivano qualcosa dalle policy**: `script/test-policy-funzioni-cost-v1` (le funzioni chiamate
  dalle policy) e `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` (il perimetro dal piano). Il test di
  ruolo non chiama funzioni nuove: da rileggere, non da cambiare. ⚠️ Superato per il secondo dal §6-bis, V-2: è la
  sede del presidio della Q-TR-3.

## 5. Le decisioni di Tid

✅ **Decise il 2026-12-09, tutte come proposto** (Tid: «ok a tutte come proposto»).

* **Q-TR-1 — la forma.** ✅ Deciso: `(SELECT current_setting('app.ruolo_applicativo', true) = '<VESTE>')` in tutte le
  policy, `USING` e `WITH CHECK`, per uniformità anche dove si scrive una riga sola.
* **Q-TR-2 — come si riscrivono le policy.** ✅ Deciso: come la D-3b-2, `ALTER POLICY` esplicite generate dal testo
  vivo (`search_path = pg_catalog`) e confrontate fra dbdev e scratch, un changeSet per schema in `00_schema`, con
  una `preCondition` sul numero di policy nella forma vecchia. Il `rollback` rimette i testi di prima.
  Scartata l'alternativa, un solo changeSet che le riscrive dal catalogo con un'espressione regolare: è più corta
  ma non dice nel file che cosa cambia, e su un database diverso cambia cose diverse.
* **Q-TR-3 — il presidio.** ✅ Deciso: un pgTAP che non ammette in `pg_policies` il test di ruolo fuori da una
  sottoquery, senza elenco di eccezioni. Una policy nuova scritta nella forma vecchia lo fa diventare rosso.
* **Q-TR-4 — il generatore dello storico.** ✅ Deciso: `dbops.fn_storico_arma_scope` scrive la forma nuova (corpo
  dal catalogo, §13.7), e le policy dello storico già armate rientrano nella Q-TR-2.

## 6. La costruzione (dopo il via)

- [x] Le decisioni Q-TR-1 … Q-TR-4 (Tid) — 2026-12-09
- [x] I numeri: Tid, «parti da 20261209-01». Occupati subito `20261209-01 … -12` — 2026-12-09
  * `-01` `20_code/dbops`: il generatore dello storico;
  * `-02 … -11` `00_schema/<schema>`: le policy di acquisti, anagrafiche, config, dbops, documenti, magazzino,
    pagamenti, pratiche, shop, vendite;
  * `-12` `90_end`: le policy dello storico, che nascono in `90_end` (§11.14: un changeSet non tocca un oggetto di
    una fase successiva). ⚠️ La V-3 diceva `00_schema` come il precedente `20261123-35`: corretto alla costruzione.
- [x] `dbops.fn_storico_arma_scope` con la forma nuova (`20_code`): `20261209-01`, corpo dal vivo (uguale a
  `20261128-41`), una riga cambiata — 2026-12-09
- [x] Le `ALTER POLICY` per schema (`00_schema`), generate dal testo vivo, confrontate sullo scratch: `-02 … -11`,
  153 policy, testi uguali su dbdev e scratch; lo storico dal modello del generatore, `-12` in `90_end` (§6-ter) —
  2026-12-09
- [x] Il pgTAP della forma (Q-TR-3), e un caso che costruisce una tabella sotto policy e ne confronta la stima: nel
  presidio esistente, test 7 (testo), 4 (piano), 8 (stima) (§6-bis, V-1 e V-2) — 2026-12-09
- [x] I pgTAP che leggono `pg_policies`, letti: nessuno cerca la forma vecchia, nessuno conta le sottoquery di una
  policy; nessuno da correggere (§6-ter) — 2026-12-09
- [x] La prova: `prova_changeset.py` coi changeSet in testa, la suite `rls/` e i due presidi del §4 (63 file): nessun
  esito cambiato, salvo il presidio che diventa verde (§6-ter) — 2026-12-09. ⚠️ L'`EXPLAIN` del cruscotto emulato
  **non** è rifatto: su dbdev l'emulazione prende i lucchetti di 186 tabelle mentre il BE lavora, e sullo scratch non
  ci sono dati. Lo misura dopo l'apply il passo 6, come app
- [x] Linee guida §10.3 (la regola e i tre esempi) e §10.6-bis (l'esempio); `contratto-guc-app`;
  `database-che-resta-veloce` §4; le pagine manuali `fn_scope_ef_whitelist*`, con l'esempio riscritto sull'uso vero
  (una domanda su un emittente, non una policy) — 2026-12-09. La §10.4 non mostra il test: non cambia
- [x] `/verifica-db` in una sessione nuova (§6-quater) — 2026-12-09

## 7. Che cosa resta lento nel cruscotto (richieste al team DB, aperte il 2026-12-10)

Trovate rifacendo la misura del §6-sexies. I tempi sono fatti datati (dbdev, 2026-12-10, come `zeroerp_app`, tid con
426 gruppi e terenzi con 49) e dicono dove guardare, non che cosa costruire.

| # | Che cosa | tid | terenzi | Natura |
| --- | --- | --- | --- | --- |
| R-L-1 | `vendite.vw_dash_competenza_attivita`: il filtro sull'emittente, e `vendite.fatture` riletta a ogni giro | circa 85 ms | circa 15 ms | difetto di forma, cura provata |
| R-L-2 | `script.fn_sorgente_documento` | circa 140 ms | circa 19 ms | una chiamata per gruppo, lineare |
| R-L-3 | `vendite.fn_resolve_registro_documento` | circa 60 ms | circa 12 ms | una chiamata per attività, lineare |

- [x] (2026-12-10, §8) **R-L-1 — il filtro sull'emittente, calcolato una volta per istruzione.**
  * **La causa è la stessa del §2, in una vista invece che in una policy.** Il `CROSS JOIN LATERAL … escope` chiama
    `script.fn_get_emittenti_scope_sr_ids(script.fn_utente_di_sessione(…))` nuda, e il pianificatore la porta dentro
    il `Filter` di `vendite.commesse`: la ricalcola per ogni commessa, benché non dipenda dalla riga, e stima una
    commessa sola. Da lì sceglie di leggere `vendite.fatture` per intero a ogni giro (426 volte per tid).
  * **La cura provata** (il corpo delle due viste eseguito come query, transazione in sola lettura; mediane di 5
    giri): la chiamata in una sottoquery scalare, `(SELECT script.fn_get_emittenti_scope_sr_ids(…)) AS sr_ids`. Tid
    da 556 a 472 ms, terenzi da 122 a 106 ms; le commesse stimate passano da 1 a 98 e `fatture` si legge una volta
    sola. Le righe del cruscotto sono identiche per tutti e due. La semantica non cambia: l'utente è lo stesso per
    tutta l'istruzione.
  * **Il filtro non si toglie.** Senza, i tempi sono gli stessi della sottoquery (467 e 108 ms), quindi la velocità
    non è un motivo. La pagina manuale della vista lo dichiara voluto: è fail-closed anche per chi salta la RLS.
  * **Da fare lato DB**: la vista (conservando `security_invoker`), il censimento delle altre viste e funzioni con la
    stessa forma (nella doc la stessa funzione la nominano anche `vw_dash_commesse_respinte`,
    `vw_dash_competenza_errori` e `vw_dash_fatturazione_commesse`, non misurate), e la valutazione se il presidio del §6-bis, V-2, debba guardare anche le viste.
- [x] (2026-12-10, chiusa: «va bene così», §8) **R-L-2 — `script.fn_sorgente_documento`.** Risolve il documento di origine del gruppo: legge il catalogo
  (`config.fn_sorgente_livelli`) e poi il documento con un `EXECUTE` dinamico, circa 0,33 ms a chiamata. Non è un
  difetto di forma (§3.3): ogni gruppo ha la sua sorgente. La domanda per l'analisi: quanto pesa la lettura del
  catalogo, che si ripete uguale per ogni gruppo dello stesso tipo, rispetto alla lettura del documento. Le due parti
  non sono state misurate separatamente. Vincolo: la regola resta in una sede sola (guida `sorgente-polimorfa`).
- [x] (2026-12-10, chiusa: «va bene così», §8) **R-L-3 — `vendite.fn_resolve_registro_documento`.** Sceglie il sezionale: billing account, emittente, poi la
  gerarchia di `vendite.fn_lookup_registro_id`; circa 0,14 ms a chiamata per tid e 0,22 per terenzi. La domanda per
  l'analisi: la risposta dipende solo da billing account, tipo e natura del documento, quindi è la stessa per tutte
  le attività che li condividono. Si guarda se il pianificatore può riusarla (`Memoize`) e perché oggi non lo fa.
  Vincolo: è la stessa funzione che usa chi scrive la fattura, e non si ricopia nella vista.

**Ordine proposto**: R-L-1 per prima, che è un difetto con la cura pronta; R-L-2 e R-L-3 sono analisi, e possono
chiudersi con «va bene così». Dopo l'apply si rifà la misura (passo 10).

**Guide verificate** (`guide_coinvolte.py`, 2026-12-10): `sorgente-polimorfa`,
`architettura-permessi-e-autorizzazioni` e `soggetti-e-ruoli-anagrafici` nominano gli oggetti. R-L-1 non cambia il
perimetro che descrivono. Nessuna guida cita `vw_dash_competenza_attivita` né `fn_resolve_registro_documento`.

## 8. Il giro delle viste (sessione DB, 2026-12-10)

Decisioni di Tid, 2026-12-10 («ok a tutto come proposto, parti da 20261209-35»): R-L-1 su tutte le viste con la stessa
forma; nel giro anche R-L-4 e R-L-5; R-L-2 e R-L-3 chiuse.

### Che cosa si è costruito

- [x] **R-L-1 — il perimetro in sottoquery scalare** (`20261209-35`) — 2026-12-10. Censite sul catalogo le viste che
  lo calcolano nel corpo: il difetto è in `vw_dash_competenza_attivita`, `vw_dash_fatturazione_commesse` e
  `vw_dash_commesse_respinte`. `vw_dash_competenza_errori` **non** si tocca: la sua CTE è letta due volte, quindi si
  calcola già una volta. `anagrafiche.vw_accessi_altri` è già in sottoquery. Nelle funzioni il perimetro non è in un
  filtro di vista o di policy: fuori dal difetto.
- [x] **R-L-4 — `vw_dash_commesse_respinte`, il join alla commessa** (`20261209-35`) — 2026-12-10. Confrontava
  `c.id::text` col testo del log: la chiave primaria non serviva, e tutte le commesse si rileggevano a ogni respinta
  (linee-guida §13.3). Ora converte il testo, come fa già `vw_dash_competenza_errori`.
- [x] **R-L-5 — `vw_dash_competenza_gruppi`, il soggetto da verificare** (`20261209-36`) — 2026-12-10. La `LATERAL sv`
  veniva appiattita e la funzione ricopiata nelle tre colonne che la leggono: tre chiamate per gruppo. `OFFSET 0` la
  riporta a una.
- [x] **I presidi**, sul piano e non sul testo (la forma nuda si stampa già come `( SELECT`) — 2026-12-10:
  `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` test 9 (ogni vista, derivata dal catalogo),
  `vendite/test-vw-dash-commesse-respinte-v1` test 6 e 7, `…-gruppi-soggetto-da-verificare-v1` test 12.
- [x] Linee guida §13.2 e §13.3, la guida `database-che-resta-veloce` §4, le pagine manuali delle quattro viste (in
  `vw_dash_fatturazione_commesse` corretta anche la frase «le commesse non sono in RLS», superata) — 2026-12-10
- `/verifica-db` in una sessione nuova: **saltata** (Tid, 2026-12-10)
- [x] L'apply, i pgTAP verdi, la doc rigenerata (le quattro pagine in `dbzero/vendite/views/`) (Tid) — 2026-12-10
- [x] La misura come app dopo l'apply (sessione DB, sotto) — 2026-12-10
- [x] Il commit — 2026-12-10

### R-L-2 e R-L-3, perché si chiudono

* **R-L-2.** Risposta alla domanda: su circa 0,23 ms a chiamata (preventivi), il catalogo ne pesa 0,04. Il resto è
  quasi tutto la lettura del documento, che è un'istruzione a sé e quindi ricalcola il perimetro della RLS
  (linee-guida §13.2). Togliere la rilettura del catalogo non cambierebbe niente; guadagnerebbe solo una forma a
  insiemi, cioè una seconda sede della regola.
* **R-L-3.** ⚠️ Vicolo cieco: con `COST 5000` (il prezzo vero: chiama una funzione da 5000) il pianificatore
  **non** sceglie `Memoize` e i tempi non si muovono. Resterebbe da risolvere il sezionale nella vista sulle sole
  terne distinte: complica la vista, e la risposta è già in una sede sola.

### Le prove

* Estratto e `preCondition` sullo scratch (3 e 1, come atteso). Il ritorno rimette le quattro definizioni identiche;
  `COMMENT`, privilegi e `security_invoker` non cambiano.
* 36 pgTAP con e senza il lotto (tutti quelli che nominano le viste): i tre presidi nuovi passano da rossi a verdi,
  nessun altro esito cambia. `ui/test-lista-competenza-gruppi-colonna-emittente-v1` ha il test 7 rosso sullo scratch
  anche prima: lì le viste non hanno righe.
* Le righe, vecchia contro nuova, `EXCEPT ALL` nei due versi come `zeroerp_app` su dbdev: a zero su tutte e quattro
  le viste, per tid, terenzi, farina, dev.lettura e senza contesto (zero righe, fail-closed).
* I tempi (fatti datati: dbdev, 2026-12-10, `zeroerp_app`, mediane di 5 giri, transazione in sola lettura, il corpo dei
  changeSet eseguito come query):

| Vista | tid | terenzi |
| --- | --- | --- |
| `vw_dash_competenza_gruppi` | 533 → 362 ms | 123 → 99 ms |
| `vw_dash_competenza_attivita` | 555 → 207 ms | 123 → 103 ms |
| `vw_dash_fatturazione_commesse` | 18 → 11 ms | 20 → 3 ms |
| `vw_dash_commesse_respinte` | 121 → 11 ms | 121 → 11 ms |

### La misura come app dopo l'apply (sessione DB, dbdev, 2026-12-10)

Fatti datati. Connessione `zeroerp_app` dal server DB, contesto di un operatore vero, transazione in sola lettura,
mediane di 5 giri dopo quello che scalda la cache; `row_security_active` vero su ogni tabella con la RLS. Stessi
operatori e mesi del §6-sexies. Le viste applicate confermano le prove fatte sul corpo.

| Vista | tid | terenzi |
| --- | --- | --- |
| `vw_dash_competenza_gruppi` | 366 ms (era 539-554) | 94 ms (era 123-125) |
| `vw_dash_competenza_attivita` | 213 ms | 104 ms |
| `vw_dash_fatturazione_commesse` | 12 ms | 3 ms |
| `vw_dash_commesse_respinte` | 11 ms | 11 ms |

Le pagine lette dal cruscotto dei gruppi: tid da 127.662 a 79.132, terenzi da 46.323 a 27.699. In nessun piano il
perimetro sta in un `Filter`, né il cast su `commesse.id`.

### I file

* `db/changelog/migrations_v2/20_code/vendite/20261209-35-update-viste-dashboard-perimetro-una-volta-mctit.yaml`
* `db/changelog/migrations_v2/20_code/vendite/20261209-36-update-vw-dash-competenza-gruppi-soggetto-una-volta-mctit.yaml`
* i tre pgTAP, `linee-guida-sql.md`, la guida, le quattro pagine `dbzero/vendite/manual/vw_dash_*`, questo brief,
  `PROJECT_CONTEXT.md`

**Garanzie ritirate:** nessuna. **Guide verificate** (`guide_coinvolte.py`, 2026-12-10): `soggetti-e-ruoli-anagrafici`
e `architettura-permessi-e-autorizzazioni`, coerenti (il perimetro non cambia); `database-che-resta-veloce`, aggiornata.

## 6-sexies. La misura come app dopo l'apply (team BE/FE, dbdev, 2026-12-10)

Fatti datati. Connessione `zeroerp_app`, contesto di un operatore vero, transazione annullata, stesso script e stessi
mesi del 2026-12-09. Le policy con la veste sono 209, tutte in sottoquery.

| Operatore | Gruppi | 2026-12-09 | 2026-12-10 | Pagine lette (buffer), prima e dopo |
| --- | --- | --- | --- | --- |
| tid | 426 | 712 e 724 ms | 539-554 ms | 231.109 → 127.662 |
| terenzi | 49 | 122 ms | 123-125 ms | 45.593 → 46.323 |

* **La rilettura di `attivita_fatturabili` è sparita**: si legge per indice
  (`uq_attivita_fatturabili_commessa_attivita`), a chiave, una volta per riga, in meno di un millisecondo in tutto.
* **Le stime, come app**: `vendite.commesse` 100 (era 1), `commesse_attivita` 279 (era 3), `attivita_fatturabili` 11
  (era 1): il sesto del §3.1.
* **Per terenzi non cambia niente**: sui suoi 49 gruppi la rilettura non pesava.
* **Che cosa resta lento**: tre cose, al §7.
* **Lo script** sta in `scripts/misura_query_come_app.py`: operatore e query da variabili d'ambiente, il contesto da
  `set_jwt_gucs` del backend, transazione in sola lettura (`transazione_sola_lettura`); rifiuta un ruolo che salta
  la RLS, owner compreso (`row_security_active`, dalla `/verifica` del 2026-12-10: prima guardava solo superuser e
  `BYPASSRLS`).

## 6-quinquies. L'apply (Tid, dbdev, 2026-12-09)

* Tid: migrazione applicata, pgTAP verdi, doc rigenerata.
* Riletti dopo l'apply (fatti del 2026-12-09): i 12 `20261209-*` nel `databasechangelog`; in `pg_policy` 209 policy
  leggono la veste e **tutte** in sottoquery, storico compreso.
* La doc: rigenerata `dbzero/dbops/funzioni/fn_storico_arma_scope.md`, ora con la veste in sottoquery. Le pagine
  delle tabelle non riportano il testo delle policy: non hanno niente da cambiare. Nella doc (dbzero, guide, linee
  guida) non resta il test di ruolo nudo in una policy; le altre letture della GUC stanno nel corpo di funzioni,
  fuori dal perimetro.

## 6-quater. La verifica del giro (`/verifica-db`, sessione nuova, 2026-12-09)

* **I testi, confrontati a macchina col catalogo** (dbdev e scratch): le 153 `ALTER POLICY` di `-02 … -11` sono
  tutte e sole le policy fuori dallo storico che leggono la veste; il blocco di ritorno rimette il testo vivo
  (differenze di soli spazi a capo, che il deparse non conserva); il blocco in avanti è il testo vivo con il solo
  test di ruolo messo in sottoquery, `USING` e `WITH CHECK`, nessuna parte con la veste lasciata indietro.
* **Le `preCondition`** rilette su dbdev e sullo scratch: tutte al valore atteso. Nessun `20261209-*` nel
  `databasechangelog` di dbdev.
* **L'ordine su un database da zero**: fuori da `00_schema` e `20_code` l'unico changelog che scrive policy è
  `90_end/20260911-29` (il generatore), e l'unica funzione che le scrive è `dbops.fn_storico_arma_scope`: nessuna
  fase successiva rimette la forma vecchia su una policy di `-02 … -11`.
* **Il generatore** (`-01`): uguale a `20261128-41` salvo la riga della veste; il blocco di ritorno è il corpo del
  `20261128-41`. Crea la policy solo se manca: le shadow già armate le riscrive `-12`, che ricostruisce il nome di
  chi legge come il generatore (`format('storico.%I', …)`).
* **La prova** (`prova_changeset.py`, i 12 nell'ordine del migrate): il presidio da 6/2 a 8/0;
  `storico/test-storico-scope-congelato-v1` 23/23 e `script/test-policy-funzioni-cost-v1` 4/4, invariati.
  Pre-commit verde sui file del giro.
* **I pgTAP che leggono il testo delle policy con la veste** (`LIKE '%OPERATORE%'`, `~ 'ruolo_applicativo'`):
  restano veri nella forma nuova.
* **Corretto**: nelle quattro pagine `fn_scope_ef_whitelist*` «Su il / Su l' / Su la» → «Sul / Sull' / Sulla».

## 6-bis. La verifica critica prima della costruzione (sessione DB, 2026-12-09)

Riletti il piano e le decisioni contro il catalogo di dbdev, l'ordine del master e i precedenti. Le decisioni
reggono; quattro punti cambiano il **come** del §6, nessuno il **che cosa**.

* **V-1 — la stima che resta è un sesto, non un terzo** (§3.1, corretto). Il parametro booleano dell'InitPlan
  prende la selettività di default di un booleano (½), e la funzione di scope il suo terzo. Il pgTAP della stima
  confronta le due forme fra loro (la nuova almeno dieci volte la vecchia), non un numero di righe: senza `ANALYZE`
  una tabella temporanea non ha statistiche, e i default possono cambiare con la versione di PostgreSQL.
* **V-2 — il presidio della Q-TR-3 sta nel file che presidia già «una volta per istruzione»**,
  `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, non in un file nuovo: lo stesso tema, la stessa
  tabella `_pol`, la stessa tecnica del test 3 (ogni occorrenza seguita da `( SELECT`). Due test in più:
  * sul testo: in ogni policy le occorrenze di `current_setting('app.ruolo_applicativo'` sono tante quante quelle
    precedute da `( SELECT (`. Il deparse esatto della forma nuova si prova sullo scratch prima di scrivere la
    regex. Non c'è la trappola dello schema tolto (`current_setting` è di `pg_catalog`), ma la prova si fa anche
    col `search_path` del runner, come per ogni pgTAP che legge un testo ricostruito;
  * sul piano: il test 4 rifiuta anche `current_setting('app.ruolo_applicativo'` in una riga `Filter`. Vede
    l'effetto, non la grafia, ed è il presidio che resta vero se un giorno il deparse cambia.

  Il precedente della forma «nessuna eccezione» è il test 17 di `script/test-fn-utente-di-sessione-v1`
  (`app.current_user_id` mai letta da sé in una policy). Il caso che costruisce una tabella sotto policy e ne
  confronta la stima va nello stesso file.
* ⚠️ Superata dal §6-ter: lo storico non ha un elenco, e il changeSet sta in `90_end`.
  **V-3 — lo storico ha due stati legittimi, come nel `20261123-35`.** I changeSet di `00_schema` girano, su un
  database da zero, prima di `90_end`: lì le policy dello storico non esistono ancora (le crea
  `dbops.fn_storico_arma_scope` in `20260911-29` e in `ci_apply` `20260912-31`, già nella forma nuova dopo il
  changeSet del generatore). Il changeSet di `storico` ammette **0 oppure N** policy, ferma (`HALT`) solo lo stato
  parziale, e il blocco tace quando non ci sono. Una `preCondition` che contasse solo le policy nella forma vecchia
  sarebbe rossa in CI. Per gli altri schemi il problema non c'è: `changelog-autogen.yaml` mette `00_schema` e
  `20_code` in un ordine solo, per data, quindi ogni policy nata in `20_code` (fra cui `20261107-54`) esiste già
  quando arriva la sua `ALTER POLICY`. `prova_changeset.py` non esegue le `preCondition`: le due condizioni si
  provano a mano sullo scratch (lo stato «N») e si ragionano sul database da zero (lo stato «0»).
* **V-4 — le guide da rilanciare sulle tabelle.** `guide_coinvolte.py` è stato lanciato sulle funzioni, mentre le
  `ALTER POLICY` toccano 186 tabelle. Si rilancia sui file dei changeSet prima del commit (lo fa comunque il
  pre-commit): una guida non porta SQL nel corpo, quindi l'esito atteso è «coerente», ma va scritto. Nelle linee
  guida, oltre alla §10.3 e alla §10.4, il sintomo «ogni tabella sotto policy stimata a una manciata di righe» va
  accanto alla §8.5-bis o alla §13.8, che raccolgono ciò che il pianificatore non sa fare sotto policy.

**Confermato sul catalogo di dbdev (fatti del 2026-12-09, non motivi):** 214 policy su 189 tabelle; 209 col test di
ruolo, cioè 208 `USING` più `anagrafiche.billing_account.rls_billing_account_ef_whitelist_ins`, che ha solo il
`WITH CHECK`; 5 senza (le quattro del §4 più `rls_identita_digitali_non_cliente`). Nessun test di ruolo dentro un
`OR`, con `IN` o `<>`, e nessuna policy con due test. L'unica funzione che scrive policy è
`dbops.fn_storico_arma_scope`: `scripts/sql/provision_storico_scope.sql` chiama il generatore e non porta un testo
suo. Tutte le tabelle sotto policy sono di `zeroerp_owner`, quindi nessuna `ALTER POLICY` cade su una shadow
d'altri. Nessuna funzione ha la veste nel `proconfig`, e la cambiano a metà sessione solo gli aiutanti dei pgTAP
(`fn_pgtap_set_contesto_operatore`, `fn_pgtap_rimetti_contesto` e altri due). L'equivalenza del §3.1 regge perché
`current_setting` è `STABLE`: cambierebbe solo un'istruzione che imposta la veste e legge la tabella nello stesso
`SELECT`, e chi rilegge la suite `rls/` lo cerca. Dei 41 pgTAP che leggono le policy, i 17 che non nominano la veste
non confrontano il test di ruolo. Le pagine a mano da allineare sono quelle del §6: le altre due che nominano la GUC
(`fn_get_profili_accesso_applicabili`, `fn_get_user_profile`) la leggono nel corpo di una funzione, non in una
policy.

## 6-ter. La costruzione (sessione DB, 2026-12-09)

### Lo storico: il modello del generatore, non un elenco

Alla costruzione il confronto fra dbdev e scratch ha dato **153 policy uguali** fuori dallo storico, e **56 contro 42**
nello storico. Non è un difetto: le shadow le fa nascere l'automazione, su ogni macchina quando servono, e le arma
`dbops.fn_storico_arma_scope`. L'insieme delle policy dello storico è quindi **di ciascun database**, e un elenco
chiuso con «0 oppure N» (V-3) avrebbe fermato lo scratch e la CI con lo stato «parziale». Il testo invece è uno
solo: su tutte e due le macchine le policy dello storico sono **tutte** il modello del generatore con il nome
della shadow (56 su 56, 42 su 42), di `SELECT`, `PUBLIC`, permissive.

Così `90_end/20261209-12` non porta un elenco: porta i due modelli, il vecchio (`20261128-41`) e il nuovo
(`20261209-01`), e passa ogni policy dello storico che legge la veste. Uguale al modello vecchio la riscrive;
già nuova la lascia; un testo diverso lo ferma con il nome, perché non viene dal generatore. È idempotente,
quindi senza `preCondition` (§11.13), e sta in `90_end` perché lì nascono le policy dello storico (§11.14).
La Q-TR-2 resta rispettata nel suo motivo, «il file dice che cosa cambia»: il file porta il testo che scrive, non
un'espressione regolare sul catalogo. Cambia il **come** per il solo storico: lo vede Tid nel giro di verifica.

### Le prove (scratch `zeroerp_ruoli`, in `ROLLBACK`, 2026-12-09)

* Le `preCondition` lette su scratch e su dbdev: tutte al valore atteso (2, 12, 2, 1, 3, 24, 6, 10, 1, 92).
* Il presidio `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`: senza il lotto rossi il 4 (la veste
  nel `Filter` di 170 tabelle) e il 7 (195 policy con la veste nuda); con il lotto 8 su 8. L'8 è verde anche
  prima, e deve esserlo: prova il pianificatore, non il lotto (su 1000 righe, 500 in sottoquery contro 5 nuda).
* Il generatore: tolta una policy dello storico, `fn_storico_arma_scope` la rimette nella forma nuova.
* Il `-12` una seconda volta non cambia niente.
* I blocchi di ritorno, in ordine inverso dopo il lotto: ogni testo di policy torna **identico** a prima
  (confronto policy per policy su una foto presa prima del lotto).

### I file del giro

* `db/changelog/migrations_v2/20_code/dbops/20261209-01-fn-storico-arma-scope-test-di-ruolo-mctit.yaml`
* `db/changelog/migrations_v2/00_schema/<schema>/20261209-02 … -11-update-policy-<schema>-test-di-ruolo-mctit.yaml`
  (acquisti 2, anagrafiche 12, config 2, dbops 1, documenti 3, magazzino 24, pagamenti 6, pratiche 10, shop 1,
  vendite 92 policy)
* `db/changelog/migrations_v2/90_end/20261209-12-update-policy-storico-test-di-ruolo-mctit.yaml`
* `db/pgtap/script/test-scope-ef-perimetro-una-volta-per-istruzione-v1.sql` (plan 8: test 7 e 8 nuovi, il 4 esteso)
* `docs/it/linee-guida-sql.md` §10.3, §10.6-bis; `docs/it/guide/contratto-guc-app.md`;
  `docs/it/guide/database-che-resta-veloce.md` §4; `docs/it/dbzero/script/manual/fn_scope_ef_whitelist.md`,
  `_via_commessa.md`, `_via_efba.md`, `_via_fattura.md`

All'apply: doc auto-generata da rigenerare (`dbops/funzioni/fn_storico_arma_scope.md`, le pagine delle tabelle
coi testi delle policy). Il generatore dei file `-02 … -11` (lettura dal vivo con `search_path = pg_catalog`,
confronto con lo scratch, sostituzione del solo test di ruolo) non è nel repo: i file portano il testo che
scrivono, e il confronto dbdev/scratch del 2026-12-09 è scritto in testata di ognuno.

