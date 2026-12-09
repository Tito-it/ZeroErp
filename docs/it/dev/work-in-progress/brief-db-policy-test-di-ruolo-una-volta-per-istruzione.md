# Brief DB — Il test di ruolo delle policy, calcolato una volta per istruzione

> Aperto il 2026-12-09 (Tid: «sì, apri il brief»). Ultima revisione: 2026-12-09.

## ⏭️ Chi riparte — aggiornato al 2026-12-09

**Riparte: la sessione DB, con la costruzione (§6). Q-TR-1 … Q-TR-4 decise da Tid il 2026-12-09, tutte come
proposto (§5).** ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid, con le decisioni Q-TR-1 … Q-TR-4 (§5) e il via al
giro».

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB | ✅ 2026-12-09 Analisi: la causa, la cura provata in transazione annullata, i censimenti | §2, §3, §4 | — |
| 2 | Tid | ✅ 2026-12-09 Q-TR-1 … Q-TR-4, tutte come proposto | §5 | 1 |
| 3 | sessione DB | La costruzione: i changeSet delle policy, il generatore dello storico, il presidio, le linee guida e le guide | §6 | 2 |
| 4 | sessione nuova | `/verifica-db` del giro | — | 3 |
| 5 | Tid | Apply, pgTAP (la suite `rls/` e i presidi del §6), doc rigenerata, commit | — | 4 |
| 6 | team BE/FE | L'`EXPLAIN` del cruscotto come app rifatto, con lo stesso script del 2026-12-09 | §3.3 | 5 |

**Decisioni aperte di Tid:** nessuna. **Da committare:** questo brief.

> **Brief vicini verificati:** in `work-in-progress/` nessun brief tratta la forma delle policy. La misura che ha
> fatto nascere il lavoro sta in
> [brief-db-accessi-area-clienti](brief-db-accessi-area-clienti.md) (§«Il nucleo INVOKER, la costruzione»,
> «Prestazioni»), che ne resta fuori: la policy non è del suo perimetro. Il precedente della stessa famiglia, chiuso,
> è [brief-db-plancache-funzioni-con-query-incorporate](../work-done/2026/brief-db-plancache-funzioni-con-query-incorporate.md)
> (D-3b-2, 2026-10-18): il perimetro dell'operatore calcolato una volta per istruzione. Questo brief completa quella
> decisione sull'altro termine della policy e non ne revoca nessuna.
>
> **Guide verificate** (`scripts/guide_coinvolte.py --oggetti` sulle funzioni di scope, il risolutore, il
> generatore dello storico, `fn_utente_di_sessione`, il 2026-12-09):
>
> * [linee-guida-sql](../../linee-guida-sql.md) §10.3 (gli esempi della policy, tre forme) e §10.4 —
>   **indietro dopo il giro**: mostrano il test di ruolo nudo. Si aggiornano nel giro;
> * [contratto-guc-app](../../guide/contratto-guc-app.md), «Area tecnica — esempi» (la policy completa) —
>   **indietro dopo il giro**, si aggiorna; §5 «Fail-closed» resta **coerente**: senza la GUC la sottoquery vale
>   falso e la lettura dà zero righe, come oggi;
> * [Un database che resta veloce](../../guide/database-che-resta-veloce.md) §4 — **indietro**: manca il sintomo
>   «ogni tabella sotto policy stimata a una manciata di righe». Si aggiunge nel giro;
> * [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md),
>   [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md),
>   [emittenti-fiscali](../../guide/emittenti-fiscali.md),
>   [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md),
>   [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md),
>   [storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md), la nota
>   `dbzero/anagrafiche/_emittente-del-billing-account` — **coerenti**: descrivono il cancello della veste, non
>   la forma in cui la policy lo scrive;
> * le pagine manuali `dbzero/script/manual/fn_scope_ef_whitelist*` (quattro) mostrano la policy nella forma di
>   prima della D-3b-2: già indietro, da allineare nel giro (§6).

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
la stima perde il fattore dello 0,5%. Resta il terzo della funzione di scope, che è sopportabile.

### 3.2 Le prove (fatti datati: dbdev, 2026-12-09, sessione DB)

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
  ruolo non chiama funzioni nuove: da rileggere, non da cambiare.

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
- [ ] I numeri da `scripts/prossimo_changeset.py`, rilanciato prima di ogni file (il range lo dà Tid se lavorano due
  sessioni DB)
- [ ] `dbops.fn_storico_arma_scope` con la forma nuova (`20_code`)
- [ ] Le `ALTER POLICY` per schema (`00_schema`), generate dal testo vivo, confrontate sullo scratch
- [ ] Il pgTAP della forma (Q-TR-3), e un caso che costruisce una tabella sotto policy e ne confronta la stima
- [ ] I 24 pgTAP che leggono `pg_policies`, letti uno per uno; corretti quelli che cercano la forma vecchia
- [ ] La prova: `prova_changeset.py` coi changeSet in testa, la suite `rls/` e i due presidi del §4; l'`EXPLAIN` del
  cruscotto emulato come al §3.2
- [ ] Linee guida §10.3 e §10.4; `contratto-guc-app`; `database-che-resta-veloce` §4; le pagine manuali
  `fn_scope_ef_whitelist*`
- [ ] `/verifica-db` in una sessione nuova
