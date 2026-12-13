# Brief DB — Revisione dello schema `magazzino`: la documentazione, le segnalazioni di codice, i metadati

## ⏭️ Chi riparte — aggiornato al 2026-12-13

**Riparte: nessuno. Il brief è chiuso e archiviato il 2026-12-13** (§19): suite pgTAP intera verde (Tid), i residui
nel [registro](../../work-in-progress/registro-residui-aperti.md), con la loro riga in `PROJECT_CONTEXT.md`. Il giro 7 (la guida del magazzino, §18) è scritto. Il giro 6 (i metadati) è chiuso: i cinque
changeSet `20261212-01 … -05` sono applicati da Tid su dbdev e scratch il 2026-12-13, pgTAP verdi (§17.5). I due CSV del §16.18 sono applicati da Tid il 2026-12-13; il team BE/FE allinea i due ripieghi. La prova con due sessioni del §16.13 è fatta il 2026-12-13 e regge, mutazione
compresa (§16.18). Il team BE/FE ha fatto la richiesta del §16.14 il 2026-12-12 (§16.17).
Il giro del §16.13 (il trasferimento da un magazzino a sé stesso nasce solo con le ubicazioni, §16.9; si annulla solo
una bozza, Q27, §16.10) è verificato (§16.15) e applicato da Tid su dbdev e sullo scratch il 2026-12-12, coi `-27` e
`-28` del registro dei residui; doc rigenerata, pgTAP verdi (§16.16).
Il giro 5 è chiuso anche lato BE/FE: la richiesta (§16.8), la verifica e la prova a video del trasferimento di Tid
(2026-12-12, §16.11), tutto committato su `dev/backend-tid`. Il giro 5 è chiuso lato DB: i dieci changeSet `20261211-11 … -20` e i
CSV sono applicati su dbdev il 2026-12-12, la verifica è fatta, la doc è rigenerata, i pgTAP sono verdi sul runner
(§16.5, §16.7). In parallelo, a Tid, la prova a video del ritiro e del pannello (§15.7), col copione della
[Parte III del collaudo](../../work-in-progress/collaudo-in-app-magazzino.md).
Il **giro 4** (le anagrafiche) è chiuso lato DB: i ventuno changeSet `20261210-34 … -54` e i CSV sono applicati su dbdev e
sullo scratch dal 2026-12-11, la verifica è fatta, la doc è rigenerata, i test sono verdi (§15.5).
Il team BE/FE ha chiuso la richiesta del giro 3 (§14.5); l'etichetta «A sistema» è entrata nel giro 5 (§16.5).
Il **giro 3** (l'inventario) è chiuso lato DB: gli otto changeSet `20261209-37 … -44` e le quattro righe dei CSV sono
applicati su dbdev e sullo scratch dal 2026-12-10, la verifica è fatta, la doc è rigenerata, i test sono verdi
(§14.4). Q17 (a) e Q18 (a) sono decise il 2026-12-10.
Il giro 1+2 è chiuso: i ventidue changeSet
`20261209-13 … -34` sono applicati su dbdev e sullo scratch dal 2026-12-10, la doc è rigenerata, la concorrenza con
due sessioni è provata, le pagine `manual/` e la nota di dominio sono aggiornate (§13.9 … §13.11). Le decisioni Q10 … Q14 dell'analisi critica (§12) sono prese da Tid il 2026-12-06,
come raccomandato; indicazione di Tid: nello sviluppo si sceglie la soluzione migliore, senza riguardo per i
dati (nessuna produzione).
Tid ha deciso il 2026-12-06 Q1 … Q9 e l'ordine dei giri del §9; l'analisi critica (2026-12-06) ne
riapre due, Q3 e Q9 (§12). Il giro 0 (la documentazione) è fatto, la doc rigenerata da Tid e committato il
2026-12-06 (§9.1).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il censimento: forma, contenuto per area, pagine mancanti, guide, segnalazioni di codice, metadati (2026-12-05) | §2-§7 | — |
| 2 | ✅ Tid | Le decisioni Q1 … Q9; l'ordine dei giri (2026-12-06) | §8, §9 | 1 |
| 3 | ✅ sessione DB | Giro 0: la documentazione (pagine, pagine nuove, note di dominio), senza changeSet (2026-12-06) | §9.1 | 2 |
| 4 | ✅ Tid | Rigenerazione della doc auto-generata dopo il giro 0 (2026-12-06) | — | 3 |
| 4-bis | ✅ sessione DB | Analisi critica prima del giro 1 (2026-12-06) | §12 | 4 |
| 4-ter | ✅ Tid | Le decisioni Q10 … Q14 (2026-12-06, come raccomandato) | §12 | 4-bis |
| 4-quater | ✅ sessione DB | Il disegno del giro 1+2 (2026-12-10) | §13 | 4-ter |
| 4-quinquies | ✅ Tid | Q15 (a) e il range `20261209-13 … -42` (2026-12-10) | §13.7 | 4-quater |
| 4-sexies | ✅ sessione DB | Giro 1+2: changeSet, CSV, postura, pgTAP scritti e provati (2026-12-10) | §13.9 | 4-quinquies |
| 4-septies | ✅ sessione DB | `/verifica-db` sul giro 1+2 (2026-12-10) | §13.10 | 4-sexies |
| 4-octies | ✅ Tid | Giro 1+2 applicato su dbdev e scratch, doc rigenerata, test verdi (2026-12-10) | §13.9 | 4-septies |
| 4-novies | ✅ Tid, sessione DB | Q16 (a) decisa; `-34` e i suoi test scritti e provati (2026-12-10) | §13.10 | 4-octies |
| 4-decies | ✅ Tid | `-34` applicato su scratch e dbdev, doc rigenerata (2026-12-10) | §13.10 | 4-novies |
| 4-undecies | ✅ sessione DB | La chiusura del giro 1+2: concorrenza, pagine `manual/`, nota di dominio (2026-12-10) | §13.11 | 4-octies |
| 4-duodecies | ✅ sessione DB | Analisi critica prima del giro 3 (2026-12-10) | §14 | 4-undecies |
| 4-terdecies | ✅ Tid | Q17 (a), Q18 (a) e il via al giro 3 (2026-12-10) | §14.2 | 4-duodecies |
| 4-quaterdecies | ✅ sessione DB | Giro 3: changeSet, CSV, pgTAP, pagine, la concorrenza (2026-12-10) | §14.4 | 4-terdecies |
| 4-quaterdecies-bis | ✅ sessione DB | `/verifica-db` sul giro 3 (2026-12-10) | §14.4 | 4-quaterdecies |
| 4-quindecies | ✅ Tid | Giro 3: apply su dbdev e scratch, doc rigenerata, test verdi (2026-12-10) | §14.4 | 4-quaterdecies |
| 4-sexdecies | ✅ team BE/FE | Giro 3: le sei voci i18n, la data, lo smoke (2026-12-10); l'etichetta «A sistema» nel giro 5 | §14.5, §16.5 | 4-quaterdecies |
| 4-septdecies | ✅ sessione DB | Analisi critica prima del giro 4 (2026-12-10) | §15 | 4-quindecies |
| 4-octodecies | ✅ Tid | Q19 … Q24, come raccomandato (2026-12-10) | §15.3 | 4-septdecies |
| 4-novodecies | ✅ Tid | Il via al giro 4, dal primo numero libero: `20261210-34 … -54` (2026-12-10) | §15.5 | 4-octodecies |
| 4-vicies | ✅ sessione DB | Giro 4: changeSet, CSV, pgTAP, pagine, guide, la concorrenza (2026-12-10) | §15.5 | 4-novodecies |
| 4-vicies-semel | ✅ sessione DB | `/verifica-db` sul giro 4 (2026-12-11) | §15.5 | 4-vicies |
| 4-vicies-bis | ✅ Tid | Giro 4: apply su dbdev e scratch, doc rigenerata, test verdi (2026-12-11) | §15.5 | 4-vicies-semel |
| 4-vicies-ter | ✅ team BE/FE | Giro 4: la richiesta (2026-12-11) | §15.6, §15.7 | 4-vicies-bis |
| 4-vicies-quater | Tid → registro | La prova a video del ritiro e del pannello (il commit è fatto, `bc43887d6`): passa al registro dei residui (§19) | §15.7 | 4-vicies-ter |
| 4-vicies-quinquies | ✅ sessione DB | Le liste 80 e 81: la colonna `obsoleto_dal`, nel giro 5 (2026-12-12) | §16.5 | 4-vicies-quater |
| 4-vicies-sexies | ✅ Tid | Q25 (c) (2026-12-11) | §15.5 | 4-vicies-bis |
| 4-vicies-septies | ✅ sessione DB | Analisi critica prima del giro 5 (2026-12-11) | §16 | 4-vicies-sexies |
| 4-vicies-octies | ✅ Tid | Q26 (b), il via e il range `20261211-11 … -26` (2026-12-12) | §16.3 | 4-vicies-septies |
| 5 | ✅ sessione DB | Il giro 5: changeSet, CSV, pgTAP, pagine, guide, la concorrenza (2026-12-12) | §16.5 | 4-vicies-octies |
| 5-bis | ✅ sessione DB | `/verifica-db` sul giro 5 (2026-12-12) | §16.7 | 5 |
| 5-ter | ✅ Tid | Giro 5: apply su dbdev, doc rigenerata, pgTAP verdi (2026-12-12) | §16.7 | 5-bis |
| 5-quater | ✅ team BE/FE | Giro 5: la richiesta, con le chiavi i18n delle liste 118 e 119 (2026-12-12) | §16.6, §16.8 | 5-ter |
| 5-quinquies | ✅ Tid | Giro 5: la prova a video del trasferimento (2026-12-12) | §16.8, §16.11 | 5-quater |
| 5-sexies-bis | ✅ sessione DB | La verifica del §16.9 e della Q27 sul catalogo (2026-12-12) | §16.12 | — |
| 5-sexies | ✅ sessione DB | Il trasferimento nato fermo: scritto e provato (2026-12-12) | §16.9, §16.13 | 5-sexies-bis |
| 5-septies | ✅ Tid | Q27 (a): si annulla solo una bozza, sulle tre famiglie (2026-12-12) | §16.10 | — |
| 5-octies | ✅ sessione DB | Q27: la matrice senza `CONFIRM → CANCEL`: scritta e provata (2026-12-12) | §16.10, §16.13 | 5-septies |
| 5-novies | ✅ sessione DB | `/verifica-db` sul giro del §16.13, in una sessione nuova (2026-12-12) | §16.15 | 5-sexies, 5-octies |
| 5-decies | ✅ Tid | Apply su dbdev e scratch, doc rigenerata, pgTAP verdi (2026-12-12) | §16.16 | 5-novies |
| 5-decies-bis | ✅ sessione DB | La prova con due sessioni: il trasferimento su sé stesso e lo spegnimento delle ubicazioni, mutazione compresa (2026-12-13) | §16.13, §16.18 | 5-decies |
| 5-undecies | ✅ team BE/FE | La richiesta del giro, Q27 compresa (2026-12-12) | §16.14, §16.17 | 5-decies |
| 5-duodecies | ✅ sessione DB | Le soluzioni di `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` e `_PROVENIENZA_IMMUTABILE` dopo la Q27, nei CSV (2026-12-13) | §16.17, §16.18 | 5-undecies |
| 5-terdecies | ✅ Tid | L'apply dei due CSV (2026-12-13) | §16.18 | 5-duodecies |
| 5-quaterdecies | team BE/FE → registro | I due ripieghi di `error_messages_fallback.py`: passano al registro dei residui (§19) | §16.18 | 5-terdecies |
| 6 | ✅ sessione DB | Il giro dei metadati: cinque changeSet e il presidio, scritti e provati (2026-12-13) | §17 | 5 |
| 6-bis | ✅ Tid | Il range: `20261212-01 … -05` (2026-12-13) | §17.5 | 6 |
| 6-ter | ✅ Tid | Giro chiuso da Tid (2026-12-13) | §17.5 | 6-bis |
| 6-quater | ✅ Tid | L'apply su dbdev e scratch, pgTAP verdi (2026-12-13) | §17.5 | 6-ter |
| 7 | ✅ sessione DB | La guida del magazzino, scritta il 2026-12-13 (decisione di Tid, 2026-12-05) | §5.1, §18 | 5, 6 |
| 7-bis | Tid | La rilettura della guida e delle note: Tid chiude il brief (2026-12-13) | §18 | 7 |
| 8 | ✅ team BE/FE | Le ricadute dei giri di codice, chiuse giro per giro (4-sexdecies, 4-vicies-ter, 5-quater, 5-undecies) | §10 | 5 |
| 9 | ✅ Tid, sessione DB | La suite pgTAP intera, verde (Tid); i residui nel registro; l'archiviazione del brief e dell'analisi del carico e scarico (2026-12-13) | §19 | 7 |

**Decisioni aperte di Tid:** nessuna.
**Da committare:** su `dev/db-tid`, i due CSV e il §16.18, il giro 6, il giro 7, la chiusura (2026-12-13). Il giro del §16.13, coi `-27` e `-28` del
registro dei residui, è committato (`94bcb4619`), e così il suo lato BE/FE (`a3364f92a`): tutti e due sono su
`Tito-dev`. Il lato BE/FE del giro 5 è committato su `dev/backend-tid` (2026-12-12, §16.11); il lato DB è nella PR #442, e così il giro 4, DB e BE/FE.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-05. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2026-12-05: una revisione dello schema `magazzino` sullo stile di
> [brief-db-revisione-maintenance](brief-db-revisione-maintenance.md) e
> [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md): la documentazione
> contro lo standard, poi lo sviluppo contro le guide; per ogni incongruenza, se sbaglia la documentazione o
> il codice, e come correggere.
> **Brief vicini verificati:**
> [piano-be-fe-magazzino-lotto-3](../../work-in-progress/piano-be-fe-magazzino-lotto-3.md) e
> [collaudo-in-app-magazzino](../../work-in-progress/collaudo-in-app-magazzino.md) (il collaudo a video di Lotti 2, 3, 3-bis: nessun
> punto in comune, il collaudo resta lì);
> [analisi-db-magazzino-carico-e-scarico](analisi-db-magazzino-carico-e-scarico.md) e
> [analisi-db-magazzino-aggancio-documento-e-produzione](analisi-db-magazzino-aggancio-documento-e-produzione.md)
> (le sedi delle decisioni M-1 … M-9 e D-1 … D-9: questo brief le cita dove una segnalazione le tocca, e non le
> riapre senza dirlo); [brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md) (ha già
> la divisione di `trgfn_documento_interno_guard_transizione` e lo spostamento dei guard d'immutabilità fra
> `a03`/`a05`/`a10`: **fuori da qui**; i lucchetti nuovi di S-A5 e S-C2 si coordinano con il suo giro 2, §6.4).
> Nessun altro brief aperto è una revisione della documentazione di `magazzino`.
> **Guide verificate:** §5.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dalla doc auto-generata (`docs/it/dbzero/magazzino/…`,
rigenerata il 2026-12-05), non dagli YAML.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Il dettaglio sta nella sezione indicata.

* **Fase 1 — Il censimento in sola lettura** (§2-§7)
  * [x] La forma delle 75 pagine contro `standard-guide.md` (2026-12-05)
  * [x] Il contenuto, tre aree lette per intero contro scheda e catalogo (2026-12-05)
  * [x] Le guide e le note di dominio, con l'esito (2026-12-05)
  * [x] Le segnalazioni di codice, le più gravi riverificate sul catalogo (2026-12-05)
  * [x] I metadati (2026-12-05)
* **Fase 2 — Le decisioni** (§8)
  * [x] Q1 … Q7 (Tid, 2026-12-06: come raccomandato)
  * [x] Q8 (Tid, 2026-12-06: (a), il trasferimento a video) e Q9 (Tid, 2026-12-06: (a))
  * [x] L'ordine dei giri (Tid, 2026-12-06: quello del §9)
* **Fase 3 — Il giro 0, la documentazione** (§9)
  * [x] Pagine da ritoccare e da riscrivere, area per area (2026-12-06)
  * [x] Le quattro pagine nuove (§4) (2026-12-06)
  * [x] Le due pagine di `script` ferme a due famiglie (§4), più `script.fn_check_disponibilita_uscita` (2026-12-06)
  * [x] Le note di dominio `_dominio-magazzino`, `_documenti-interni`, `_verbi-di-scrittura`, `_note-partizioni` (2026-12-06)
  * [x] La guida dei permessi §7.4: la porta dei documenti interni (§5) (2026-12-06)
  * [x] Rigenerazione della doc (Tid, 2026-12-06)
* **Fase 3-bis — L'analisi critica prima del giro 1** (§12)
  * [x] I corpi del giro 1 riletti, le decisioni Q10 … Q14 scritte (2026-12-06)
  * [x] Q10, Q11 (Tid, 2026-12-06: come raccomandato)
  * [x] Q12 … Q14 (Tid, 2026-12-06: come raccomandato; su Q12 anche le tre risposte sul blocco, §12.4)
* **Fase 4 — I giri di codice** (§6, §9): uno per tema, nell'ordine deciso
  * [x] Giro 1+2: il disegno (§13) (2026-12-10)
  * [x] Giro 1+2: Q15 (a) e il range (Tid, 2026-12-10)
  * [x] Giro 1+2: changeSet, CSV, pgTAP, postura nelle tre sedi (2026-12-10)
  * [x] Giro 1+2: apply su dbdev (Tid, 2026-12-10)
  * [x] Giro 1+2: apply sullo scratch, doc rigenerata, test verdi (Tid, 2026-12-10)
  * [x] Giro 1+2: `-28` riallineato su dbdev (Tid, 2026-12-10)
  * [x] Giro 1+2: Q16 (a), `-34` scritto e provato sullo scratch (2026-12-10)
  * [x] Giro 1+2: `-34` applicato, doc rigenerata (Tid, 2026-12-10)
  * [x] Giro 1+2: la concorrenza con due sessioni, le pagine `manual/` e la nota di dominio (2026-12-10, §13.11)
  * [x] Giro 1+2: `/verifica-db` in una sessione nuova (2026-12-10, §13.10)
  * [x] Giro 3: l'analisi critica (2026-12-10, §14)
  * [x] Giro 3: Q17 (a), Q18 (a) e il via (Tid, 2026-12-10)
  * [x] Giro 3: changeSet, CSV, pgTAP, pagine, la concorrenza con due sessioni (2026-12-10, §14.4)
  * [x] Giro 3: `/verifica-db` in una sessione nuova (2026-12-10, §14.4)
  * [x] Giro 3: apply su dbdev e scratch, doc rigenerata, test verdi (Tid, 2026-12-10)
  * [x] Giri 1+2 e 3: le voci i18n, i censimenti e le altre modifiche del team BE/FE (2026-12-10, §13.8, §14.5)
  * [x] Giro 4: l'analisi critica (2026-12-10, §15)
  * [x] Giro 4: Q19 … Q24 (Tid, 2026-12-10: come raccomandato)
  * [x] Giro 4: il via e il range `20261210-34 … -54` (Tid, 2026-12-10)
  * [x] Giro 4: changeSet, CSV, pgTAP, pagine, guide, la concorrenza con due sessioni (2026-12-10, §15.5)
  * [x] Giro 4: `/verifica-db` in una sessione nuova (2026-12-11, §15.5)
  * [x] Giro 4: Q25 (c), la check unica dell'annullo del reso, dentro il giro 5 (Tid, 2026-12-11)
  * [x] Giro 4: apply su dbdev e scratch, doc rigenerata, test verdi (Tid, 2026-12-11)
  * [x] Giro 4: le modifiche del team BE/FE (2026-12-11, §15.7)
  * [ ] Giro 4: la prova a video (Tid)
  * [x] Giro 4: la colonna `obsoleto_dal` nelle liste 80 e 81, nel giro 5 (2026-12-12, §16.5)
  * [x] Giro 5: l'analisi critica (2026-12-11, §16)
  * [x] Giro 5: Q26 (b), il via e il range `20261211-11 … -26` (Tid, 2026-12-12)
  * [x] Giro 5: changeSet, CSV, pgTAP, pagine, guide, la concorrenza con due sessioni (2026-12-12, §16.5)
  * [x] Q27 (a): «Annulla» solo dalla bozza, per inventari, rettifiche e trasferimenti (Tid, 2026-12-12, §16.10)
  * [x] Giro 5: `/verifica-db` (sessione nuova), poi l'apply e la suite (Tid, 2026-12-12, §16.7)
  * [x] Giro 5: la richiesta al team BE/FE (2026-12-12, §16.6, §16.8)
  * [x] §16.9 e Q27: la verifica sul catalogo (2026-12-12, §16.12)
  * [x] §16.9 e Q27: changeSet, CSV, pgTAP, pagine, collaudo (2026-12-12, §16.13)
  * [x] §16.9 e Q27: `/verifica-db` in una sessione nuova (2026-12-12, §16.15)
  * [x] §16.9 e Q27: apply su dbdev e scratch, doc rigenerata, pgTAP verdi (Tid, 2026-12-12, §16.16)
  * [x] §16.9 e Q27: la prova con due sessioni (2026-12-13, §16.18)
  * [x] §16.9 e Q27: la richiesta al team BE/FE (2026-12-12, §16.17)
  * [x] §16.9 e Q27: le due soluzioni rimaste a catalogo, nei CSV (2026-12-13, §16.18)
  * [x] §16.9 e Q27: l'apply dei due CSV (Tid, 2026-12-13, §16.18)
  * [ ] §16.9 e Q27: i due ripieghi del BE (§16.18)
* **Fase 5 — Il giro dei metadati** (§7, §17)
  * [x] Il censimento sul catalogo e i testi (2026-12-13, §17.1-§17.3)
  * [x] Cinque changeSet e il presidio, scritti e provati sullo scratch (2026-12-13, §17.4)
  * [x] Il range `20261212-01 … -05` (Tid, 2026-12-13) e la numerazione (2026-12-13, §17.5)
  * [x] L'apply su dbdev e scratch, pgTAP verdi: giro chiuso da Tid (2026-12-13, §17.5)
* **Fase 6 — La guida del magazzino** (§5.1, §18)
  * [x] La guida, le quattro note accorciate, `readme` e `mkdocs.yml` (2026-12-13, §18)
  * [x] Tid chiude il brief (2026-12-13)
* **Fase 7 — Le ricadute BE/FE** (§10)
  * [x] Chiuse giro per giro, con le richieste di ogni giro (2026-12-10 … 2026-12-12)
  * [ ] I due ripieghi del §16.18: passano al registro dei residui (§19)
* **Fase 8 — Chiusura** (§19)
  * [x] La suite pgTAP intera, verde (Tid, 2026-12-13)
  * [x] Le sezioni «⚠️ Che cosa oggi non copre» chiuse dai giri, tolte dalle pagine (2026-12-13)
  * [x] I residui nel registro e in `PROJECT_CONTEXT.md` (2026-12-13)
  * [x] L'archiviazione del brief e di `analisi-db-magazzino-carico-e-scarico` (2026-12-13)

## 1. Il perimetro

Lo schema `magazzino` ha 25 tabelle (più 36 partizioni), 8 viste e 46 funzioni (catalogo di dbdev,
2026-12-05). La documentazione scritta a mano che lo descrive è:

* **75 pagine** in `docs/it/dbzero/magazzino/manual/` (circa 5.800 righe);
* **quattro note di dominio**: `_dominio-magazzino.md`, `_documenti-interni.md`, `_verbi-di-scrittura.md`,
  `_note-partizioni.md`;
* **nessuna guida** in `docs/it/guide/` (§5.1). Lo toccano di lato `storicizzazione-tabelle`,
  `uso-di-obsoleto`, `architettura-permessi-e-autorizzazioni`, `sorgente-polimorfa`, `gestione-ddt`,
  `emittenti-fiscali`, `modello-documento-di-vendita`.

Rientrano anche gli oggetti di altri schemi che fanno parte del dominio: `script.fn_check_disponibilita_uscita`,
`script.fn_check_riga_magazzino`, `script.fn_check_documento_interno_registrabile`,
`script.fn_available_actions_documento_interno`, e i posting in `vendite` per ciò che toccano del registro
(`fn_posta_ddt`, `fn_posta_reso`, `fn_annulla_reso`, `fn_cambia_stato_ddt`).

Il censimento è diviso in tre aree:

| Area | Contenuto | Pagine |
| --- | --- | --- |
| **A** | Anagrafiche (magazzini, ubicazioni, lotti, asset, eventi, causali), i loro verbi, le note | 29 |
| **B** | Il registro (movimenti, attese, valore) e le sette viste | 13 |
| **C** | I documenti interni (inventario, rettifica, trasferimento), i loro verbi, le loro note | 33 |

**Come è fatto.** Due passate. La prima è meccanica: su ogni pagina i sei controlli di `standard-guide.md`
§«Verifica di una pagina `manual/`», più i link. La seconda è di contenuto: tre agenti, uno per area, hanno letto
ogni pagina per intero contro la scheda auto-generata e il catalogo. Le segnalazioni portate come gravi sono
riverificate sul catalogo dalla sessione che coordina (✔︎ in §6). Ogni fatto si regge sul **modello**: nessun
conteggio di righe entra come motivo; i numeri del brief contano pagine e oggetti.

## 2. La forma: quasi tutta allo standard

Censimento meccanico del 2026-12-05 sulle 75 pagine, contro `standard-guide.md`:

| Controllo | Esito |
| --- | --- |
| Titolo nella cornice, un solo `##`, nessun `#` | ✅ tutte |
| `### 🎯 Scopo Principale` presente, primo paragrafo senza marcatori | ✅ tutte |
| «Vedi anche» in una citazione unica | ✅ tutte |
| Riga «Ultimo aggiornamento» | ✅ tutte (dal 1 al 23 novembre 2026) |
| Marcatori nel corpo (nomi di brief, «Lotto N», id di changeSet) | ✅ solo in «Note di migrazione», dove sono ammessi |
| Firma `signature-core.md` | ✅ tutte |
| Blocchi di codice diversi da `text` e `mermaid` | ✅ nessuno |
| Link `/dbzero/…` e `/guide/…` a file che esistono; file pgTAP citati | ✅ tutti |

Il lavoro della forma è fatto. Resta una scelta di stile, non una violazione: le «Note di migrazione» di
`movimenti`, `inventari`, `rettifiche`, `fn_scrivi_movimento` portano nomi di brief e sezioni (§4.4,
«M-1 → M-8»). Lo standard lo ammette; si possono ridurre al fatto e alla data, senza il nome del cantiere.

## 3. Il contenuto: che cosa è falso o stantio, per area

Una riga per pagina che non regge. Le pagine non elencate reggono. Il rimando `S-…` porta alla segnalazione di
codice in §6, quando la frase falsa nasce da lì.

### 3.1 Area A — anagrafiche e note

Reggono: `fn_aggiungi_ubicazione`, `fn_aggiungi_lotto`, `fn_aggiungi_asset`, `fn_crea_magazzino`,
`fn_modifica_ubicazione`, `fn_modifica_lotto`, `fn_ubicazioni_colonne_ammesse`, `fn_lotti_colonne_ammesse`,
`fn_guard_magazzino_nel_perimetro`, `note`, `note_movimento`. Nei verbi di nascita manca fra i codici
`E_EMITTENTE_NON_RISOLTO` (modalità «tutti» senza emittente).

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `magazzini` | ritocco | `fn_scope_ef_whitelist_via_magazzino` presentata come la risalita delle policy: le policy usano `fn_scope_ef_perimetro(…, fn_resolve_emittente_fiscale_id('magazzino', …))`, la via_magazzino la usano solo verbi e guard. «Un super admin in modalità tutti deve dichiararlo»: il verbo non ha il parametro (S-A12). L'elenco dei figli che bloccano lo spegnimento non nomina trasferimenti, eventi, `ddt.magazzino_arrivo_id`. Manca: l'emittente non ritirato, il predefinito spento (S-A9), il codice nella lista di modifica ma bloccato (S-A6) |
| `ubicazioni` | ritocco | Mancano fra i blocchi allo spegnimento le righe di trasferimento; manca il codice in maiuscolo e che il codice non è bloccato (a differenza del magazzino) |
| `lotti` | ritocco | Manca il maiuscolo; manca che articolo ed emittente non sono bloccati in tabella (S-A5); manca che un lotto usato non si spegne più (S-A2) |
| `assets` | ritocco | Stessa frase stantia sulla risalita (`via_asset`); «lo dichiara» non si può dal verbo; manca il guard billing account ↔ emittente; «la matricola è unica» è vero a livello globale, senza il perché (S-A7) |
| `eventi_assets` | riscrivere in parte | Manca «chi scrive» (nessun verbo); `stato_da_id`/`stato_a_id` senza FK (S-A3); i magazzini dell'evento non vincolati all'azienda (S-A4); manca il trigger del lato in uscita della sorgente |
| `causali` | ritocco | «Uguali su ogni installazione», «chi crea una causale» dal seed: la tabella è nel pannello, che scrive anche `segno` e i flag (S-A1). Manca `causali_trasporto` fra i blocchi allo spegnimento. Contraddice il COMMENT di `is_installazione_asset` (S-A11) |
| `fn_crea_ubicazione`, `fn_crea_lotto`, `fn_crea_asset` | ritocco | «La usano il provisioning e le fixture»: l'unico chiamante è il verbo `fn_aggiungi_*`; le fixture chiamano il verbo |
| `fn_modifica_magazzino`, `fn_magazzini_colonne_ammesse` | ritocco | `codice` nella lista di modifica, rifiutato sempre dal lucchetto (S-A6) |
| `fn_assets_colonne_ammesse` | ritocco | Cita un verbo di modifica che non esiste e tre lettori (sono due); «la sua storia la scrivono gli eventi»: nessuna operazione scrive gli eventi |
| `trgfn_magazzini_guard_usa_ubicazioni` | ritocco | «Legge sotto la sicurezza di riga di chi scrive»: lo scrittore è un verbo DEFINER. Manca ciò che il guard non vede (S-A8) |
| `trgfn_ubicazioni_guard_parent` | ritocco | Stessa frase falsa: il corpo usa il perimetro esplicito dell'utente |
| `note_asset`, `note_evento_asset` | ritocco | Manca che una nota impedisce di spegnere l'asset o l'evento (S-A2) |
| `vw_note` | ritocco | «Le note si scrivono sulla madre o sulla partizione»: oggi non le scrive nessuno (l'app ha solo `SELECT`, nessun verbo) |

### 3.2 Area B — il registro e le viste

Reggono: `trgfn_movimenti_guard_verso`, `vw_giacenza`, `vw_disponibilita_articolo`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `movimenti` | ritocco | «Storno di alcune righe, per esempio all'annullo di una bolla»: l'annullo storna il documento intero, nessun chiamante passa le righe. Mancano i guard di riferimento all'azienda e i `require_attivo` differiti; il costo del carico da reso; che l'identità non contiene il magazzino e che un documento stornato non si ri-registra (S-B11) |
| `movimenti_attesi` | riscrivere | «La merce prelevata non ancora uscita»: nessuno scrive attese con sorgente, gli unici scrittori sono `fn_apri_blocco` e `fn_libera_blocco`. «Ferma gli scarichi degli altri»: ferma anche il suo beneficiario (S-B1). Manca: causale fissa, nessun controllo di disponibilità all'apertura, la grana effettiva (S-B2), nessuno chiude il blocco all'uscita, un'attesa anche chiusa impedisce per sempre di spegnere magazzino, lotto, asset, ubicazione |
| `valore_giacenza` | ritocco | Regola di valorizzazione incompleta (storno, gemella, reso); manca che il valore può restare a giacenza zero o diventare negativo (S-B4, S-B8) e la corsa del ricalcolo (S-B7) |
| `fn_scrivi_movimento` | ritocco | Ferma al 1 novembre: non nomina la provenienza `sorgente_id`/`sorgente_riga`/`sorgente_dettaglio`; la «gemella» è la prima uscita dello stesso articolo col `transfer_uid`, non quella della stessa riga (S-B5); il passo 11 non guarda l'ubicazione (S-B3); una causale di storno senza originale passa (S-B9); non dice che l'app non la esegue |
| `fn_ricalcola_valore_giacenza` | ritocco | Strumento d'esercizio (solo il proprietario la esegue); nessun lucchetto (S-B7) |
| `vw_giacenza_ubicazione` | ritocco | Può mostrare quantità negative per ubicazione (S-B3) |
| `vw_giacenza_valorizzata` | ritocco | «A giacenza zero valore zero» non vale per costruzione (S-B4, S-B8) |
| `vw_costo_medio` | ritocco | «Un carico senza costo aggiunge zero»: prende la media, se c'è |
| `vw_costo_medio_globale` | ritocco | Un magazzino senza riga di valore abbassa la media globale in silenzio; entrano anche i magazzini a quantità negativa |
| `vw_disponibilita` | ritocco | «L'unica differenza col controllo sono i blocchi di chi chiede»: il controllo guarda anche il fisico a grana lotto o seriale, esonera le rettifiche e le causali con stock negativo |

### 3.3 Area C — i documenti interni

Reggono: `rettifiche_righe`, `fn_aggiungi_inventario`, `fn_aggiungi_rettifica` (due refusi), `fn_documento_interno_blocca`,
`fn_documento_interno_famiglia`, `fn_documento_interno_transizioni`, `fn_elimina_documento_interno`,
`fn_modifica_documento_interno`, `fn_togli_riga_documento_interno`, `fn_posta_rettifica`,
`trgfn_documento_interno_guard_transizione`, `trgfn_documento_interno_righe_guard_testata`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `inventari`, `rettifiche` | ritocco | «La `data` resta modificabile»: in tabella sì, ma il verbo la congela fuori dalla bozza. «Vede e scrive»: l'app ha solo `SELECT` |
| `inventari_righe`, `fn_inventario_piano`, `fn_posta_inventario` | ritocco di sostanza | «`qta_sistema` è la fotografia», «ciò che l'operatore vede è esattamente ciò che verrà registrato»: il piano somma tutto il registro del magazzino al momento della registrazione, senza taglio alla data e senza blocco del magazzino (S-C1) |
| `trasferimenti`, `fn_aggiungi_trasferimento` | ritocco | «Partenza e arrivo non cambiano»: lo dice solo la lista delle colonne, la tabella no (S-C2). La destinazione è nel perimetro per il verbo di nascita, non per il guard dell'emittente. Il trasferimento registrato si corregge con un trasferimento inverso, non con una rettifica |
| `trasferimenti_righe` | ritocco | Manca che le ubicazioni si controllano contro i due magazzini solo alla registrazione |
| `fn_aggiungi_riga_*`, `fn_modifica_riga_documento_interno`, `fn_documento_interno_colonne_ammesse` | ritocco | «La posizione la dicono i controlli della riga»: ubicazione, lotto e seriale dell'articolo si giudicano solo alla registrazione (S-C3). «In modifica la data e la descrizione»: la descrizione c'è solo sull'inventario. Manca il codice dell'unicità di posizione dell'inventario |
| `fn_cambia_stato_documento_interno` | ritocco | «Lo stato uguale non scrive niente»: l'`UPDATE` parte e riscrive l'audit (S-C10) |
| `trgfn_trasferimenti_guard_stesso_emittente` | ritocco | «Legge con i diritti di chi scrive, fail-closed»: lo scrittore è il proprietario |
| `note_inventario` … `note_trasferimento_riga` (sei) | ritocco | Manca che oggi nessuno le scrive (nessun verbo) e che nessun controllo guarda lo stato del documento |

## 4. Le pagine che mancano

| Oggetto | Che cosa deve dire la pagina |
| --- | --- |
| `magazzino.fn_apri_blocco` | Il verbo (`blocca_merce`), la quantità positiva scritta negativa con la causale fissa, il «per chi» del `CHECK`, la grana effettiva (Q2), che il blocco non si consuma uscendo, che non controlla la disponibilità, i codici |
| `magazzino.fn_libera_blocco` | L'unico modo di chiudere un'attesa: solo blocchi manuali, nel perimetro, `CHIUSA` con chi e quando in `meta`; mai cancellata; i due codici |
| `magazzino.fn_storna_movimenti_sorgente` | Chi la chiama (annullo di bolla e reso), l'ordine (l'entrata prima dell'uscita), il significato di `NULL` e di `'{}'` per le righe, i tre presidi contro lo storno doppio, che lo storno d'entrata passa dai blocchi (S-B10) |
| `magazzino.fn_posta_trasferimento` | Il verbo e l'azione `registra_magazzino`, il perimetro sulla partenza, i motivi della check, la coppia di movimenti con lo stesso `transfer_uid` e il costo che passa dall'uscita all'entrata, che il rifiuto di giacenza arriva dalla primitiva, che non ha la capability (S-C4) |

Fuori schema, ferme a «due famiglie» (inventario e rettifica): le pagine `manual/` di
`script.fn_check_documento_interno_registrabile` e `script.fn_available_actions_documento_interno`. Vanno
riscritte per tre.

## 5. Le guide e le note di dominio

Esiti di `scripts/guide_coinvolte.py` sui 90 oggetti del perimetro (2026-12-05), più le guide che citano il
magazzino senza nominarne gli oggetti:

| Guida o nota | Esito |
| --- | --- |
| `storicizzazione-tabelle` | **coerente**: le sei tabelle dei documenti interni in classe `C`, con lo storico montato |
| `uso-di-obsoleto` | **coerente**: le righe di magazzino non si bloccano su un articolo ritirato; un magazzino nuovo non nasce su un'azienda ritirata. Q1 la tocca, se Tid sceglie il ritiro per le anagrafiche usate |
| `emittenti-fiscali` | **coerente** (il magazzino fra le radici che un'azienda ritirata rifiuta) |
| `gestione-ddt` §4.3 | **coerente** («da emessa il magazzino storna»). Il codice regge solo finché l'annullo parte dall'emissione (S-B6) |
| `sorgente-polimorfa` | **coerente** sulle parti lette (il registro vuole il dettaglio della bolla) |
| `architettura-permessi-e-autorizzazioni` §7.4 | **guida indietro**: la tabella «Le porte» non elenca la porta dei documenti interni (`zeroerp.magazzino_posting_*`, del flusso, sulla riga) né la regola che la regge (ogni verbo sul documento spegne la variabile della sua famiglia). Si aggiorna nel giro 0. **Il codice la contraddice** in un punto: l'app esegue `fn_documento_interno_blocca`, che non è un verbo (S-C8) |
| `architettura-permessi-e-autorizzazioni` §7.5 | **il codice la contraddice**: `magazzino.causali` è nel pannello con `segno` e i flag scrivibili, mentre la guida esclude i vocabolari di sistema che il codice interpreta per codice (S-A1, Q5) |
| `linee-guida-trigger` | **coerente**: i trigger `trg_magazzino_<tabella>_a10_sorgente_in_uscita_dlt` col prefisso dello schema sono generati, e la guida dichiara che il loro nome dipende dal database; sono `AFTER`, nessun ordine da governare |
| `_dominio-magazzino` | **indietro**: «si creano con `fn_crea_magazzino`» (per l'app è `fn_aggiungi_magazzino`); «bloccata per altri» (S-B1); «stessa formula» fra vista e controllo (vale per una parte); «nessuna operazione attraversa due emittenti» (eccezione degli eventi, S-A4); «la `data` resta modificabile» (solo in bozza); «un movimento non si spegne: si storna» vale per bolla e reso, non per i documenti interni (S-C6). «Che cosa manca ancora» è vero, e va completato (blocco, ubicazione, storno dei documenti interni) |
| `_documenti-interni` | **indietro**: «la provenienza non cambia, come il magazzino» (S-C2); manca che `POSTED` è terminale e senza storno (S-C6), e che le note non hanno scrittore |
| `_verbi-di-scrittura` | **indietro**: «il permesso è il livello tutto» (la registrazione chiede l'azione `registra_magazzino`); «il building block di nascita lo usano provisioning e fixture» (le fixture chiamano il verbo); «la tabella fa rispettare tutto il resto» (S-A5, S-A6, S-C2); «si disattivano con la modifica» (S-A2) |
| `_note-partizioni` | **indietro**: «le note seguono il ciclo di vita» vale per la cancellazione, non per lo spegnimento (S-A2) |

**Nomi che nessuna guida cita.** 70 dei 90 oggetti. Sono concetti del dominio (magazzino, ubicazione, lotto,
seriale, causale, giacenza, disponibilità, blocco, inventario, rettifica, trasferimento), non dettagli interni:
manca una guida.

### 5.1 La guida del magazzino — decisa da Tid, 2026-12-05

Tid: «servirà una guida magazzino, lo faremo dopo le verifiche». Si scrive **dopo** i giri di codice e dei
metadati, così descrive il modello corretto e non i difetti di oggi. Il suo «Vedi anche» elenca **tutti** gli
oggetti del dominio, perché `guide_coinvolte.py` porti a lei ogni sviluppo futuro. Il contenuto delle note di
dominio che è racconto del modello (il disegno, il perimetro, la porta, le famiglie) passa nella guida; le note
restano blocchi comuni brevi che rimandano.

## 6. Le segnalazioni di codice

Per ognuna: il fatto, perché il modello non lo regge, chi sbaglia e la correzione proposta. ✔︎ = corpo riletto sul
catalogo dalla sessione che coordina; le altre sono lette sul corpo dall'agente dell'area e vanno provate con un
caso costruito prima di scriverne la correzione. Quelle che sono domande di modello rimandano a §8.

### 6.1 Il registro e la disponibilità

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-B1 ✔︎ | `script.fn_check_disponibilita_uscita` non legge `soggetto_ruolo_id` delle attese: ogni blocco manuale conta come «altrui». La primitiva non chiude nessuna attesa | Il blocco «per Rossi» ferma anche la bolla per Rossi, e dopo l'uscita resta aperto e continua a contare. Pagina, nota e COMMENT promettono «ferma gli scarichi degli altri» | Tutti e due: la doc promette ciò che il codice non fa. Domanda di modello → **Q2** |
| S-B2 | `fn_apri_blocco` accetta e valida lotto, seriale, ubicazione; il controllo somma i blocchi per (magazzino, articolo) | Un blocco sul seriale S non impedisce che S esca. La grana fine è decorativa | → **Q2** |
| S-B3 ✔︎ | Il controllo del fisico in uscita guarda lotto, seriale, articolo, **mai l'ubicazione**: la check non ha il parametro | In un magazzino con ubicazioni un'uscita da uno scaffale vuoto passa se c'è merce altrove; `vw_giacenza_ubicazione` va sotto zero | **Codice**: la check riceve l'ubicazione e la primitiva la passa; pgTAP: uscita da ubicazione vuota rifiutata con merce altrove |
| S-B4 | Lo storno va al costo dell'originale anche per uno storno d'**entrata** (annullo di un reso) | Il valore può restare a giacenza zero o diventare negativo; un'uscita successiva scrive un costo negativo; la spia della divergenza non lo vede, perché la ri-somma coincide | Il costo dell'originale è la decisione M-8 (2026-09-02, `analisi-db-magazzino-carico-e-scarico` §7-quinquies) → **Q3** |
| S-B8 | L'uscita alla media arrotonda (`round(V/Q,6)`, poi `round(q*costo,6)`) | Uscire con tutta la giacenza lascia un residuo di valore a quantità zero, che passa nel carico successivo | → **Q3** |
| S-B5 | La «gemella» dell'arrivo è la prima uscita dello stesso articolo col `transfer_uid` (`ORDER BY id LIMIT 1`) | Con più righe dello stesso articolo (lotti diversi) ogni arrivo prende il costo della prima uscita. Oggi le uscite stanno alla stessa media e la differenza è d'arrotondamento, ma la regola scritta non è quella letta | **Codice**: la gemella per `sorgente_riga` e `sorgente_dettaglio`; doc allineata |
| S-B6 | `vendite.fn_cambia_stato_ddt` storna solo se lo stato di partenza è quello di emissione | Anche spedito e consegnato hanno movimenti (la bolla di trasferimento consegnata ha gli arrivi). Accendere una transizione «consegnato → annullato» lascerebbe il registro falso senza errore | **Codice**: il predicato è «il documento ha movimenti non stornati», non lo stato |
| S-B7 | `fn_ricalcola_valore_giacenza` non prende lucchetti; il `DELETE` delle copie orfane non passa dal guard di scope | Una scrittura concorrente perde il suo incremento: lo strumento di riparazione crea la divergenza che ripara | **Codice** (gravità bassa): lo stesso lucchetto advisory della primitiva, per (magazzino, articolo) |
| S-B9 | La porta accetta `STORNO_POS`/`STORNO_NEG` senza `p_storno_di_movimento_id`; la posizione del seriale (9-bis) si controlla **prima** del lucchetto | Uno «storno» senza originale è un movimento qualunque. Giro 0: la corsa di due uscite dello stesso seriale **non regge** in generale, perché dentro il lucchetto `fn_check_disponibilita_uscita` rilegge il fisico alla grana del seriale; resta aperta con una causale che consente lo stock negativo, che non chiama la check | **Codice**: la causale di storno pretende l'originale; il controllo del seriale dentro il lucchetto |
| S-B10 | `STORNO_NEG` ha `is_rettifica = false`: lo storno di un'entrata passa dai blocchi | Un blocco altrui può impedire di annullare un fatto: la promessa vince sul fatto, il contrario del principio del controllo | **Codice**: nel ramo storno il controllo ignora i blocchi (`p_ignora_blocchi`) |
| S-B11 | L'identità del movimento non ha versione: dopo lo storno le stesse righe danno `E_MAG_MOVIMENTO_GIA_REGISTRATO` | Oggi nessun percorso lo provoca (annullato è terminale) | **Doc**: si scrive, così chi aprirà «riapri dopo l'annullo» lo trova |

### 6.2 Le anagrafiche

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-A1 ✔︎ | `magazzino.causali` è nel pannello generico, con `segno`, `is_rettifica`, `consente_stock_negativo`, `codice_interno` scrivibili | Guida permessi §7.5. Cambiare `segno` su una causale usata lascia il registro in contrasto col guard del verso, che giudica solo il movimento nuovo; `consente_stock_negativo` su una causale di scarico spegne il controllo per tutti | **Codice** → **Q5** |
| S-A2 ✔︎ | `dbops.trgfn_prevent_deactivate_if_children` conta ogni figlio se la figlia non ha `attivo`. Non l'hanno movimenti, attese, valore, testate e righe dei documenti, prelievi, note | Un magazzino, un lotto, un'ubicazione, un asset, una causale usati una volta non si spengono più, nemmeno a saldo zero. Le pagine e `_verbi-di-scrittura` dicono «si disattivano con la modifica». Una nota blocca lo spegnimento di un asset | Domanda di modello → **Q1**. Le note escono dai blocchi in ogni caso |
| S-A3 | `eventi_assets.stato_da_id`, `stato_a_id`: nessuna FK verso `config.stati_assets` | Accettano qualunque numero | **Codice**: le due FK |
| S-A4 | `eventi_assets.magazzino_id_from`/`_to` senza il guard dello stesso emittente; la tabella senza il guard di scope | Un evento dell'asset di un'azienda può nominare il magazzino di un'altra: «nessuna operazione attraversa due emittenti» | **Codice**: i due guard `trgfn_guard_riferimento_stesso_emittente` e `trgfn_guard_emittente_scope` |
| S-A5 | Nessun lucchetto su `magazzini.emittente_fiscale_id`, `lotti.articolo_id`/`emittente_fiscale_id`, `assets.articolo_id`/`emittente_fiscale_id`: l'immutabilità la dice solo la lista dei verbi | `_verbi-di-scrittura`: «la tabella fa rispettare tutto il resto». Un cambio dell'articolo di un lotto rende incoerenti i movimenti già scritti, che il guard giudica solo dal lato di chi cita. `ubicazioni.magazzino_id` ha il lucchetto | **Codice**: righe in `dbops.automation_lock_columns`, in `a03` (coordinato col giro 2 dell'immutabilità) |
| S-A6 ✔︎ | `fn_magazzini_colonne_ammesse('modifica')` contiene `codice`, che il lucchetto rifiuta sempre | La sede unica che disegna il form propone un campo che fallisce sempre | **Codice**: `codice` esce dalla lista di modifica (ricaduta FE, §10) |
| S-A7 | `uq_mag_assets_seriale` è unico su tutto il database; il lotto è unico per (emittente, articolo, codice) | L'argomento che la pagina dà per il lotto (ognuno numera per sé) vale per le matricole; e il rifiuto rivela che una matricola esiste in un'altra azienda | → **Q6** |
| S-A8 ⚠️ corretta in §15.2 | `trgfn_magazzini_guard_usa_ubicazioni` guarda solo `movimenti`; la check della riga legge `usa_ubicazioni` senza lucchetto | Righe di documenti in bozza e attese con ubicazione sopravvivono al cambio e diventano non registrabili; una scrittura concorrente può registrare con la grana vecchia (ragionata sui corpi, non provata) | **Codice**: il guard guarda anche righe in bozza e attese aperte; la check prende `FOR SHARE` sul magazzino |
| S-A9 | Un magazzino spento può restare `predefinito` | Il default della bolla lo ignora in silenzio, e l'indice unico impedisce di nominarne un altro | **Codice**: `CHECK (NOT predefinito OR attivo)` |
| S-A10 | `note_*_riga`: nessun controllo che la riga appartenga alla testata | Una nota di riga può stare sotto la testata di un altro documento | **Codice**, quando nasce il verbo delle note (oggi nessuno scrive). Il building block lo costruisce [brief-db-righe-documento-posizione-descrizione-note](brief-db-righe-documento-posizione-descrizione-note.md) nel suo giro 2 (D-RD-20, Tid 2026-12-07); il magazzino lo aggancia |
| S-A11 | `causali.is_installazione_asset` non ha lettori, né nel DB né nel BE | Il suo COMMENT: «il consumatore nasce col Lotto 2; se allora non lo trova, esce» | → **Q7** |
| S-A12 | Il messaggio di `E_EMITTENTE_NON_RISOLTO` dice «oppure indicalo nella richiesta»; i verbi di nascita non hanno il parametro | Il messaggio promette una strada che non c'è | **Doc**: il messaggio, per i verbi di magazzino; oppure il parametro (decide Tid, insieme a §10) |

### 6.3 I documenti interni

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-C1 ✔︎ | Il piano dell'inventario somma **tutto** il registro del magazzino (`fn_inventario_piano`, CTE `registro`, nessun filtro su `data_mov`) e la registrazione posta alla data dell'inventario; il lucchetto prende solo la testata | Un inventario datato ieri con movimenti di oggi posta un delta di oggi con la data di ieri. Fra la conferma e la registrazione, bolle e rettifiche cambiano il delta. Due inventari dello stesso magazzino registrati insieme possono postare due volte la stessa correzione | **Codice** (manca una regola) e **doc** («fotografia») → **Q4** |
| S-C2 ✔︎ | `automation_lock_columns` blocca `inventari.magazzino_id` e `rettifiche.magazzino_id`; nulla su `trasferimenti.magazzino_id_from`/`_to`, nulla sulla provenienza delle tre famiglie | Asimmetria fra le famiglie; la nota presenta come invariante ciò che la tabella non presidia | **Codice**: le righe di lucchetto per partenza e arrivo; la provenienza nello stesso giro (si sceglie alla nascita e non cambia: `_documenti-interni`) |
| S-C3 | Le righe non hanno un guard «l'ubicazione è del magazzino della testata», né quello dello stesso emittente sull'ubicazione (ce l'hanno lotto e asset) | Che la posizione si giudichi alla registrazione è una scelta; ma una riga in bozza può nominare l'ubicazione di **un'altra azienda**, cosa che lotto e seriale non possono | **Doc** per la frase «la dicono i controlli della riga»; **codice** per l'ubicazione di un'altra azienda: il guard dello stesso emittente anche su `ubicazione_id` |
| S-C4 | Esistono `script.fn_available_actions_inventario` e `_rettifica`, non `_trasferimento`; il BE conosce due famiglie | Il trasferimento è una famiglia intera lato DB, senza strada dall'applicazione | → **Q8** |
| S-C5 | Le note dei documenti interni non hanno scrittore; nessun controllo sullo stato | — | **Doc**; il verbo delle note è «che cosa manca ancora» |
| S-C6 | Un documento registrato è terminale, senza storno | Scelta coerente (si corregge con un documento nuovo), non scritta | **Doc** |
| S-C7 | La porta delle righe in conferma si apre per tutte e tre le famiglie; solo l'inventario scrive righe registrando (`qta_sistema`) | Porta più larga del necessario | **Codice** (lieve): la porta delle righe solo per l'inventario |
| S-C8 ✔︎ ⚠️ cade, §16.2 | `fn_documento_interno_blocca` (INVOKER, building block interno) ha `EXECUTE` per `zeroerp_app` | Guida permessi §7.4: l'app esegue i verbi. Oggi non fa danni | **Codice**: `REVOKE` all'app (dal loop dei grant, linee-guida-sql §11.8) |
| S-C9 | `fk_mag_inventari_sorgenti_tipo` è `ON UPDATE RESTRICT`, le gemelle di rettifiche e trasferimenti `CASCADE` | Asimmetria senza ragione di dominio | **Codice** (lieve): una forma sola |
| S-C10 | `fn_cambia_stato_documento_interno` con lo stato uguale scrive comunque (audit) | Pagina e COMMENT dicono «non scrive niente» | **Doc**, oppure il no-op vero nel codice |

### 6.4 Presidi

| # | Fatto | Correzione |
| --- | --- | --- |
| P1 ✔︎ | Nessun pgTAP asserisce `E_MAG_TRASFERIMENTO_EMITTENTI_DIVERSI` (`trgfn_trasferimenti_guard_stesso_emittente`): la regola «nessun trasferimento fra aziende» non ha presidio | Un caso nel pgTAP dei verbi dei documenti interni: trasferimento fra magazzini di due aziende, rifiutato con la frase |

**Coordinamento con l'immutabilità.** S-A5 e S-C2 aggiungono lucchetti di colonna su tabelle di magazzino; il
[brief dell'immutabilità](brief-db-immutabilita-parla-per-prima.md) sposta i lucchetti in `a03` e ha il presidio
dell'ordine effettivo. Il giro che li scrive parte dopo il giro 1 di quel brief (già applicato) e dichiara le
righe nuove al suo presidio.

## 7. I metadati

Stato dei COMMENT al 2026-12-05 (catalogo di dbdev). Si riscrivono interi, secondo `linee-guida-sql.md` §5d, nel
giro dei metadati, dopo i giri di codice.

**Senza COMMENT.** Nessuna funzione, nessuna tabella madre. Le partizioni `note_*` (nove). Colonne, le più fitte:
`note` (10 su 13), `ubicazioni` (8 su 12), `inventari` (5 su 10); e `movimenti.data_mov`, `movimenti.meta`,
`movimenti_attesi.meta` (dove vivono chi, quando e perché di un blocco).

**Con marcatori** (nomi di brief, «Lotto N», «D-L2-x», «M-n», «§», date): 14 funzioni su 46 (fra cui
`fn_scrivi_movimento`, le tre `fn_posta_*`, i due blocchi, lo storno, i guard), le tabelle `assets`, `causali`,
`movimenti`, `movimenti_attesi`, `valore_giacenza`, `trasferimenti`, e una dozzina di colonne; fuori schema
`script.fn_check_disponibilita_uscita`, `fn_check_documento_interno_registrabile`,
`fn_available_actions_documento_interno`, l'indice `uq_mag_movimenti_identita`.

**Dicono il falso.**

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | Tabella `magazzino.note` | Cita `script.fn_get_note`, ritirata |
| M2 | `magazzini.emittente_fiscale_id` | «NOT NULL, senza default»: il default lo mette il trigger; «la leggono via_magazzino» (le policy no) |
| M3 | `trgfn_magazzini_guard_usa_ubicazioni`, `trgfn_ubicazioni_guard_parent`, `trgfn_trasferimenti_guard_stesso_emittente` | «Legge sotto la RLS di chi scrive»: lo scrittore è il proprietario. Il terzo scrive nel log lo schema `'database'` invece di `'magazzino'` |
| M4 | Tabella `movimenti` | «Una chiave fra `sorgente_riga` e `sorgente_uid`, guard tipizzato»: oggi `sorgente_id`/`sorgente_uid` e il guard unico |
| M5 | Tabella `movimenti_attesi`, `.stato`, `.causale_id`, `.ubicazione_id` | «La merce prelevata non ancora uscita»; stati «evasa, superata» che nessuno scrive; lessico vecchio |
| M6 | `movimenti.magazzino_id`, `.costo_unitario` | «Origine o unico» (residuo di `magazzino_id_dest`); «tre significati» senza storno e reso |
| M7 | `fn_apri_blocco`; catalogo `E_MAG_MERCE_BLOCCATA` | «Ferma gli scarichi degli altri» (S-B1) |
| M8 | Catalogo `E_MAG_STORNO_INCOERENTE` | «Passo 9-bis»: lo storno è il passo 9 |
| M9 | Corpo di `fn_scrivi_movimento`, passo 13 | Un trigger di storico sul registro che non esiste |
| M10 | Tabella `trasferimenti` | Cita `chk_mag_trasferimenti_da_a_distinti`, che non esiste più |
| M11 | `fn_documento_interno_transizioni`, `trgfn_documento_interno_guard_transizione`, `trgfn_documento_interno_righe_guard_testata`, `script.fn_check_documento_interno_registrabile`, `script.fn_available_actions_documento_interno` | «Due famiglie (inventari, rettifiche)», consumatori senza il trasferimento; l'ultima cita `outlined`, che non c'è |
| M12 | `fn_documento_interno_colonne_ammesse`, `fn_aggiungi_riga_*`, `fn_aggiungi_trasferimento`, `fn_documento_interno_famiglia` | «La posizione la dicono i guard della riga» (S-C3); «in modifica data e descrizione» per tutte; «partenza e arrivo non cambiano» (S-C2); la variabile «apre la porta POSTED» (apre anche le righe) |
| M13 | `causali.is_installazione_asset` | «Il consumatore nasce col Lotto 2» (S-A11) |

**Forma.** `eventi_assets.user_insert` nullable e senza default, `data_update` nullable; `assets.user_insert` e
`data_update` nullable: rientrano nel residuo già aperto «`data_update` nullable e senza default su tabelle che
hanno l'audit» del [registro](../../work-in-progress/registro-residui-aperti.md), che Tid ha scelto di decidere a parte; qui non si
riapre. `eventi_assets.asset_id` (FK con `ON DELETE CASCADE`) senza indice: da verificare contro
`apply_fk_index_policy` nel giro delle anagrafiche. ⚠️ *2026-12-10*: l'indice c'è (§15.2).

## 8. Le decisioni di Tid

Le domande di modello. Per ognuna la raccomandazione della sessione DB e, dove c'è, la decisione esistente che
tocca.

**Deciso da Tid, 2026-12-06:** «da Q1 a Q8 come raccomandato». Valgono quindi **Q1 (a)**, **Q2 (a) + (c)**,
**Q3 (a)**, **Q4 (a) + il lucchetto per magazzino**, **Q5 (b)**, **Q6 (a)**, **Q7 (a)**. **Q8**, che non aveva
una raccomandazione, Tid l'ha decisa il 2026-12-06: **(a)**, il trasferimento si porta a video; il giro 5 scrive
l'involucro di capability e la richiesta al BE/FE (§10). **Q9 (a)** decisa da Tid il 2026-12-06, come
raccomandato: entra nel giro 4.

| # | Domanda | Strade | Raccomandazione |
| --- | --- | --- | --- |
| **Q1** ⚠️ ristretta da Q19 a magazzino e ubicazione (2026-12-10, §15.3) | Che cosa vuol dire spegnere un'anagrafica di magazzino che ha una storia (S-A2)? | (a) come gli articoli: un magazzino, un lotto, un'ubicazione, un asset usati **non si spengono, si ritirano** (`obsoleto_dal`), e il ritiro chiede saldo zero e nessun documento aperto; (b) lo spegnimento resta, ma il blocco conta solo i figli «vivi» (saldo non zero, documenti non chiusi, attese aperte): un guard di dominio al posto del generico; (c) com'è oggi, dichiarato nelle pagine | **(a)**: è il modello già scritto in [uso-di-obsoleto](/guide/uso-di-obsoleto) per gli articoli, e un ledger non perde mai il padre. In ogni strada le note escono dai blocchi |
| **Q2** | Il blocco manuale: per chi vale, quando si chiude, a che grana (S-B1, S-B2)? | Beneficiario: (a) il blocco non ferma l'uscita verso il suo soggetto, e l'uscita lo consuma; (b) il blocco ferma tutti e si libera solo a mano, e la doc lo dice. Grana: (c) solo articolo, il verbo rifiuta lotto, seriale, ubicazione; (d) il controllo somma i blocchi alla grana dell'uscita | **(a) + (c)**: è ciò che pagina e messaggio promettono («per altri»); la grana fine si apre quando un lettore la chiederà. (a) tocca la decisione M-3 (2026-09-02: «fisico meno blocchi espliciti altrui») e la **completa**: oggi «altrui» non è implementato. ⚠️ *Corretto il 2026-12-06*: (a) **revoca in parte** la regola «si libera esplicitamente, non si consuma da sé» della stessa decisione (§12.4, «Le decisioni del 2026-09-02») |
| **Q3** ⚠️ riaperta da Q10 (§12) | Il valore a giacenza zero (S-B4, S-B8) | (a) la primitiva azzera il valore quando la quantità arriva a zero (la differenza va nel movimento che ci arriva); (b) si dichiara il residuo e si lascia | **(a)**: completa M-8 (lo storno al costo originale resta) senza revocarla; la spia della divergenza vede il caso. Il valore negativo a quantità positiva dopo lo storno di un carico resta possibile ed è da scrivere: è l'effetto del costo medio con lo storno all'originale |
| **Q4** | L'inventario e il tempo (S-C1) | (a) il piano conta il registro **fino alla data** dell'inventario, e i movimenti dopo restano; (b) un inventario confermato **blocca** il magazzino (nessun movimento fino alla registrazione); in tutte e due, un lucchetto per magazzino alla registrazione | **(a) + il lucchetto**: (b) ferma bolle e resi di un magazzino intero; (a) è il conteggio datato che il documento dichiara già |
| **Q5** ⚠️ il come in Q22 (2026-12-10, §15.3) | Le causali nel pannello (S-A1) | (a) escono dal pannello; (b) restano, con solo descrizione, ordine e attivo scrivibili, senza nascita | **(b)**: §7.5 della guida dei permessi; le causali nuove nascono dal seed, con il codice interno che il codice legge |
| **Q6** | La matricola è unica dove (S-A7)? | (a) per (azienda, articolo, matricola), come il lotto; (b) su tutto il database, scritto il perché | **(a)**: nessuna operazione attraversa due aziende, e il rifiuto oggi rivela un dato di un'altra azienda |
| **Q7** | `causali.is_installazione_asset` senza lettori (S-A11) | (a) esce, come diceva il suo COMMENT; (b) resta per gli eventi degli asset | **(a)**: rientrerà con il suo consumatore |
| **Q8** | Il trasferimento interno senza strada dall'applicazione (S-C4) | (a) l'involucro di capability nel giro dei documenti interni, e la richiesta al BE/FE; (b) resta solo DB finché non serve | Decide Tid sulla priorità: lato DB l'involucro è piccolo; il lato BE/FE è una famiglia nuova di drawer |
| **Q9** ⚠️ riaperta da Q11 (§12) | Una **causale** usata si può spegnere? (emersa nel giro 0: Q1 nomina magazzini, lotti, ubicazioni, asset; oggi `trgfn_prevent_deactivate_if_children` blocca anche la causale citata da un movimento) | (a) sì: una causale è un vocabolario, spenta vuol dire «non per movimenti nuovi», e il blocco non conta le righe del registro; (b) come Q1, con un ritiro; (c) com'è oggi | **(a)**: una causale non ha saldo né documenti aperti, e Q5 tiene `attivo` scrivibile dal pannello proprio per spegnerla. Le causali di sistema lette per codice (`SCARICO_VEN`, gli storni) restano protette da `codice_interno` |

Senza decisione (correzioni del codice): S-B3, S-B5, S-B6, S-B7, S-B9, S-B10, S-A3, S-A4, S-A5, S-A6, S-A8, S-A9,
S-C2, S-C3, S-C7, S-C8, S-C9, P1. Solo documentazione: S-B11, S-C5, S-C6, S-C10, S-A12 (il messaggio).

## 9. I giri — proposta

| Giro | Contenuto | Perché in quest'ordine |
| --- | --- | --- |
| 0 | **La documentazione**: le pagine del §3 al presente, le quattro pagine nuove, le due di `script`, le note di dominio, la porta in §7.4 della guida dei permessi. Un difetto di codice si scrive nella pagina in una sezione «⚠️ Che cosa oggi non copre», che si toglie quando il giro che lo corregge è applicato. Nessun changeSet | Le pagine dicono oggi cose false a chi legge; il giro 0 le rende vere sul codice di oggi |
| 1+2 | **Il registro e il blocco** (fusi da Q12, 2026-12-06): S-B3, S-B5, S-B6, S-B7, S-B9, S-B10, Q2, Q3/Q10, Q14, G1-a … G1-f | Difetti della porta, da cui passa ogni operazione; la firma della check cambia una volta sola |
| 3 | **L'inventario**: Q4 | Indipendente; la regola più grave dei documenti interni |
| 4 | **Le anagrafiche**: Q1, Q5, Q6, Q7, S-A3, S-A4, S-A5, S-A6, S-A8, S-A9 | Q1 è il tema più largo; S-A5 dopo il giro 2 dell'immutabilità |
| 5 | **I documenti interni**: S-C2, S-C3, S-C7, S-C9, S-C11, S-B13, P1, Q8 (a), Q25 (c); S-C8 cade (§16) | Lucchetti e simmetria delle famiglie |
| 6 | **I metadati** (§7) | Si riscrivono una volta sola, dopo i giri di codice |
| 7 | **La guida del magazzino** (§5.1) | Descrive il modello corretto |

### 9.1 Il giro 0 — fatto il 2026-12-06

Quattro parti in parallelo, ciascuna verificata sul corpo (doc auto-generata e catalogo in sola lettura); il
controllo di forma è vuoto su tutte le pagine di `magazzino` e sulle tre di `script` toccate; nel corpo nessuna
sigla del brief, nessun nome di cantiere.

* **Area A** (22 pagine): le tabelle delle anagrafiche, i `fn_crea_*`, le liste di colonne, i due guard, le note
  di asset ed eventi, `vw_note`; `E_EMITTENTE_NON_RISOLTO` nei verbi di nascita di magazzino, lotto, asset (lo
  solleva il trigger di default dell'emittente; `fn_aggiungi_ubicazione` no, l'ubicazione non ha emittente suo).
* **Area B** (10 pagine e 3 nuove: `fn_apri_blocco`, `fn_libera_blocco`, `fn_storna_movimenti_sorgente`;
  `movimenti_attesi` riscritta; `script.fn_check_disponibilita_uscita` riportata alla cornice).
* **Area C** (24 pagine e una nuova, `fn_posta_trasferimento`; le due pagine di `script` riscritte per tre
  famiglie e alla cornice; i refusi di `fn_aggiungi_rettifica` e `fn_aggiungi_inventario`).
* **Note di dominio** (le quattro) e **guida dei permessi** §7.4 (la porta dei documenti interni e la regola
  «una porta che un verbo può ereditare si spegne»).

Ogni difetto di codice sta nella pagina in una sezione «⚠️ Che cosa oggi non copre», con «È deciso che …» dove
Tid ha deciso: si toglie quando il giro che lo corregge è applicato (§11).

**Che cosa il giro 0 ha corretto del censimento:**

* `fn_assets_colonne_ammesse` ha **un** lettore (`fn_crea_asset`), non due: il BE non la legge.
* `fn_crea_magazzino` la chiamano anche `fn_provisiona_dati_di_sviluppo` e sei pgTAP; gli altri `fn_crea_*`
  solo il loro verbo.
* S-B9: la corsa del seriale, vedi la tabella del §6.1.

**Emerso nel giro 0, da portare nei giri di codice:**

| Giro | Che cosa |
| --- | --- |
| 1 | S-B7: il lucchetto della primitiva c'è solo in uscita; il ricalcolo va chiuso anche contro le entrate (un lucchetto per (magazzino, articolo) preso dal ricalcolo e da **ogni** scrittura del valore) |
| 2 | Q2 (c): oggi `fn_apri_blocco` giudica la posizione con `fn_check_riga_magazzino`, che **pretende** lotto o ubicazione dove l'articolo o il magazzino li vogliono. Rifiutare lotto, seriale e ubicazione vuol dire togliere anche quel controllo dal verbo |
| 4 | Q9 (le causali usate) |
| 5 | ⚠️ *Cade, §16.2.* S-C8 si allarga: `zeroerp_app` ha `EXECUTE` anche su `fn_documento_interno_famiglia` e sui quattro `fn_crea_*` (INVOKER, oggi innocui: l'app non scrive le tabelle); `script.fn_check_disponibilita_uscita` è eseguibile da `PUBLIC`. Un solo giro dei grant |
| 4 | Guida dei permessi §7.5: con Q5 (b) la frase «fuori dal pannello i vocabolari di sistema che il codice interpreta per codice» non descrive più le causali; quando il giro è applicato, la §7.5 prevede la forma «nel pannello con le sole colonne di presentazione, senza nascita» |

`magazzini` e `lotti` hanno due trigger del codice in maiuscolo (`a01_…` e `a15_…`): è la scelta «in due
passaggi» del giro 1 del [brief dell'immutabilità](brief-db-immutabilita-parla-per-prima-storia.md), non un doppione.

## 10. Ricadute su BE e FE

⚠️ «Nessuna finché i giri non sono decisi» è superato: i giri sono decisi. Le ricadute del giro 1 sono in §12.3.
Prevedibili, da scrivere come richieste nel giro che le produce:

* S-A6: il form del magazzino non propone più `codice` in modifica (legge la lista dal DB: probabilmente nessuna
  modifica, da verificare);
* Q2 (a): la bolla verso il soggetto del blocco non è più fermata; il blocco si chiude da solo;
* Q5: il pannello delle causali mostra meno colonne scrivibili e non crea righe;
* Q8 (a): il trasferimento interno nell'applicazione (famiglia, drawer, capability);
* i codici errore nuovi o cambiati di ogni giro: rigenerare `error_policies_generated.py`.

## 11. Alla chiusura

Ogni segnalazione chiusa aggiorna la sua pagina `manual/` (togliendo la sezione «⚠️ Che cosa oggi non copre») e
la nota di dominio. La suite pgTAP intera si lancia una volta, prima di spostare il brief in `work-done/`; i
residui vanno nel [registro](../../work-in-progress/registro-residui-aperti.md), con la loro riga in `PROJECT_CONTEXT.md`.

Scritta la guida del magazzino (§5.1), si archivia in `work-done/` anche
[analisi-db-magazzino-carico-e-scarico](analisi-db-magazzino-carico-e-scarico.md): il modello è passato nella
guida, e ciò che resta suo (lotti 4 e 5, eventi asset, vista del portale) ha sede nelle analisi di acquisti e
produzione, o va nel brief nuovo dei residui. Chi lo archivia aggiorna i rimandi che puntano lì.

## 12. Analisi critica prima del giro 1 — 2026-12-06

Fatta sui corpi (doc auto-generata rigenerata dopo il giro 0, nessun changeSet dopo): `fn_scrivi_movimento`,
`script.fn_check_disponibilita_uscita`, `fn_storna_movimenti_sorgente`, `fn_ricalcola_valore_giacenza`,
`vw_costo_medio`, `vendite.fn_cambia_stato_ddt`, il seed di `causali`, le colonne di `inventari` e delle
anagrafiche. Guide di `guide_coinvolte.py` sugli oggetti del giro 1: `gestione-ddt` **coerente** (G1-c non
cambia ciò che la guida dice); `_dominio-magazzino` **coerente** (descrive come «⚠️ oggi non copre» ciò che il
giro 1 corregge, e si aggiorna quando il giro è applicato). Orfani: `causali`, `fn_posta_trasferimento`,
`fn_ricalcola_valore_giacenza`, `fn_storna_movimenti_sorgente`: già coperti dalla decisione della guida (§5.1).

### 12.1 Due decisioni prese che, così scritte, non reggono

**Q10 — Q3 (a) non si costruisce sul registro di oggi.** Il valore non è una colonna del movimento: la copia
somma `round(qta * costo_unitario, 6)` e `fn_ricalcola_valore_giacenza` ri-somma la stessa espressione. «La
differenza va nel movimento che porta a zero» vuol dire scrivere un `costo_unitario` tale che
`qta * costo = valore residuo`, e con sei decimali non esiste in generale: valore 10, uscita di 3 →
`3.333333 × 3 = 9.999999`, il residuo resta. Azzerare solo la copia la fa divergere dal registro, e la spia
della divergenza (che ri-somma) lo riporterebbe. In più Q3 non dice che cosa succede quando la quantità
**attraversa** lo zero con una causale che ammette lo stock negativo: `vw_costo_medio` è `NULL` a giacenza
≤ 0, l'uscita che passa da +2 a −1 prende la media su tutte e tre le unità e lascia un valore negativo a
quantità negativa; le uscite successive scrivono costo `NULL`.

| Strada | Che cosa |
| --- | --- |
| (a) | Il movimento porta il **suo valore** (colonna `valore`, il fatto); `costo_unitario` resta come informazione; copia e ricalcolo sommano `valore`. Il movimento che porta la quantità a zero (o la attraversa) prende come valore l'opposto del residuo |
| (b) | Un movimento di sola **rettifica di valore** (quantità zero, causale dedicata): tocca il guard del verso (`sign(qta) = segno`) e l'identità |
| (c) | Il residuo si dichiara, sotto una soglia, e la spia lo tollera (Q3 (b), cioè Q3 revocata) |

**Deciso da Tid, 2026-12-06: (a)**, con la regola «a giacenza ≤ 0 il valore è zero». È una colonna nuova sul registro
(cambio di modello sul ledger: completa M-8 e M-4, non le revoca). Tocca il giro 1.

**Q11 — Q9 (a) contraddice `uso-di-obsoleto`, e insieme a Q5 (b) rompe la porta.** La guida (§«attivo»):
«da non usare se qualcuno la sta già referenziando … per ritirare si usa sempre `obsoleto_dal`, mai
`attivo`». Q9 (a) è dunque un **cambio di modello**, non dichiarato come tale. E c'è di peggio: la porta
cerca la causale con `AND c.attivo` (passo 2), e **tutte** le sedici causali del seed hanno un
`codice_interno`. «Le causali di sistema restano protette da `codice_interno`» non è vero: il `codice_interno`
non protegge `attivo`. Con Q5 (b) (`attivo` scrivibile dal pannello) chi spegne `STORNO_NEG` rende
impossibile annullare un reso (`E_CONFIG_MANCANTE`), chi spegne `SCARICO_VEN` blocca l'emissione delle bolle.

| Strada | Che cosa |
| --- | --- |
| (a) | Il pannello delle causali scrive solo descrizione e ordine; `attivo` resta del seed. Q9 decade: una causale si spegne solo dal seed |
| (b) | Le causali si ritirano con `obsoleto_dal` come le altre anagrafiche (Q1); la porta rifiuta una causale ritirata; quelle lette dal codice non si ritirano (un flag nel seed) |

**Deciso da Tid, 2026-12-06: (a)**; Q9 decade. Con Q5 (b) «senza nascita» ogni causale ha un consumatore nel codice, oggi o
quando nasce il suo ciclo (ordini di lavoro, asset, acquisti): nessuna ha senso spenta da un operatore. Giro 4.

### 12.2 Decisioni nuove

**Q12 — Giri 1 e 2 cambiano due volte la stessa firma.** S-B3 aggiunge l'ubicazione a
`script.fn_check_disponibilita_uscita`; Q2 (a) le deve far arrivare il **beneficiario** dell'uscita, che oggi
né la porta né la check conoscono (il registro «non conosce chi lo usa»: il soggetto della bolla lo sa solo il
posting in `vendite`). La check è anche la funzione che la UI chiama per spegnere i pulsanti: due cambi di
firma sono due `DROP`+`CREATE`, due ricadute BE e due giri di pgTAP sullo stesso oggetto. In più Q2 (a)
apre domande che il §8 non ha: il beneficiario è il ruolo (`soggetto_ruolo_id`, ciò che l'attesa porta) o il
soggetto; chi chiude il blocco (il posting in `vendite`, con un verbo di `magazzino`); un consumo parziale
(blocco di 10, bolla di 4) chiude e riapre il residuo, visto che un'attesa non si modifica.
(a) i giri 1 e 2 si fondono sulla porta e sulla check, con la firma decisa una volta; (b) restano separati, e
la firma cambia due volte. **Deciso da Tid, 2026-12-06: (a)**, con le tre risposte del §12.4.

**Q13 — L'inventario: quale giorno, e la data di chiusura (giro 3).** `inventari.data` è una `date`, e la
registrazione posta a `fn_inizio_giorno_operativo(data)`: Q4 (a) «fino alla data» deve dire se il conteggio
vale **all'apertura** del giorno (si contano i movimenti prima del giorno, come la registrazione di oggi) o
**alla chiusura** (si contano anche quelli del giorno, e la registrazione va a fine giornata). E il lucchetto
per magazzino non basta: un movimento **retrodatato** scritto dopo la registrazione (una rettifica con data di
ieri, `p_data_mov` di un posting) cambia la giacenza a una data che l'inventario ha già fissato, e il delta
registrato non è più vero. (a) dopo un inventario registrato al giorno D, il magazzino rifiuta movimenti con
data ≤ D (la data di chiusura); (b) si accetta e si scrive. **Deciso da Tid, 2026-12-06: (a)**, e il conteggio alla
chiusura del giorno; il valore dell'inventario resta alla media corrente, non a quella del giorno D (da
scrivere).

**Q14 — Il seriale: un lucchetto suo (S-B9).** Il passo 9-bis legge la posizione del seriale prima del
lucchetto, e il lucchetto è per (magazzino, articolo): spostare il controllo dentro chiude la corsa delle
**uscite** nello stesso magazzino, non quella delle **entrate** in due magazzini, che D-L2-e (Lotto 2) ha
dichiarato benigna. Un lucchetto per seriale (`pg_advisory_xact_lock` sull'asset, in entrata e in uscita,
prima del 9-bis) le chiude tutte e due con una riga. (a) il lucchetto del seriale, e D-L2-e si **revoca**;
(b) solo il 9-bis dentro il lucchetto, e D-L2-e resta. **Deciso da Tid, 2026-12-06: (a)**, D-L2-e revocata: «benigna» si reggeva sul
fatto che oggi le due entrate non capitano, non sul modello (un seriale in due magazzini è un registro falso).

### 12.3 Il disegno del giro 1 — punti che non chiedono una decisione

⚠️ G1-a, G1-c e G1-d sono corretti dal §13.1 (2026-12-10).

| # | Che cosa |
| --- | --- |
| G1-a | **Il lucchetto su ogni scrittura.** S-B7 (il ricalcolo) e Q10 (l'entrata che porta a zero da negativo legge la quantità) chiedono tutti e due che anche le **entrate** prendano il lucchetto (magazzino, articolo). Oggi lo prendono solo le uscite, e due trasferimenti incrociati non si incastrano; con il lucchetto in entrata, A→B e B→A dello stesso articolo vanno in **deadlock**. I posting (`fn_posta_*`, `vendite.fn_posta_ddt`, lo storno) prendono prima tutti i lucchetti delle coppie che toccano, **in ordine** (magazzino, articolo), con un building block di `magazzino`; i lucchetti advisory di transazione sono rientranti, e quello della porta diventa un no-op. pgTAP: due trasferimenti incrociati non si bloccano (o, se non si prova la concorrenza in pgTAP, l'ordine si asserisce sul corpo). ⚠️ *2026-12-06*: è la **revoca parziale** di M-2 («solo in uscita», 2026-09-02); vedi §12.4, «Le decisioni del 2026-09-02» |
| G1-b | **S-B5, la gemella.** Non per `sorgente_riga` e `sorgente_dettaglio` soltanto: per l'intera provenienza dell'arrivo (tipo, documento, riga, dettaglio), lotto e seriale, più `transfer_uid` e articolo. Ne deve esistere **una** sola: senza `LIMIT 1`; più di una è un chiamante rotto (`E_MAG_GEMELLA_NON_TROVATA` o un codice nuovo) |
| G1-c | **S-B6, l'annullo della bolla.** `fn_storna_movimenti_sorgente` è già idempotente (salta storni e stornati): il verbo storna **sempre** all'annullo di una bolla che muove merce, senza guardare lo stato di partenza. Nessun predicato nuovo da scrivere |
| G1-d | **S-B3, la firma della check.** Il parametro nuovo cambia la firma: `DROP` + `CREATE`, e la funzione rinasce con `EXECUTE` a `PUBLIC` (il default). Il `REVOKE` da `PUBLIC` che il §9.1 rimandava al giro 5 si fa **qui**, nello stesso changeSet. Da definire la regola: a grana ubicazione il fisico si conta per (ubicazione, e lotto o seriale se c'è); i blocchi restano per articolo (Q2 (c)) |
| G1-e | **S-B10, lo storno d'entrata.** Ignora i blocchi, ma resta il controllo del fisico: annullare un reso la cui merce è già ripartita si rifiuta per giacenza insufficiente. È coerente (un fatto non si disfa se la merce non c'è più) e va scritto nella pagina e nel messaggio |
| G1-f | **S-B9, la causale di storno senza originale.** Il controllo è al passo 9 solo quando `p_storno_di_movimento_id` c'è; va anche al contrario: `STORNO_POS`/`STORNO_NEG` senza originale → `E_MAG_STORNO_INCOERENTE` |

**Ricadute BE/FE del giro 1** (richiesta da scrivere nel giro, percorso intero): **censire i chiamanti di
`script.fn_check_disponibilita_uscita` che contano sulla sua firma e sul suo numero** (il pannello di
disponibilità, i pulsanti); con S-B3 passano l'ubicazione quando la riga la porta, o il numero della UI non è
più quello con cui la porta rifiuta. Con Q10 (a): i lettori di `costo_unitario` come «valore del movimento».
I codici errore nuovi o cambiati: `error_policies_generated.py`.

### 12.4 Le decisioni del 2026-12-06 e che cosa cambiano

Tid, 2026-12-06: Q10 … Q14 come raccomandato; nello sviluppo la soluzione migliore, senza riguardo per i dati
(nessuna produzione: una colonna nuova sul registro o una firma rotta non si evitano per prudenza).

| # | Deciso | Dove entra |
| --- | --- | --- |
| Q10 | Il movimento porta il suo **valore** (colonna sul registro); copia e ricalcolo sommano `valore`; a giacenza ≤ 0 il valore è zero, e lo azzera il movimento che ci porta o attraversa lo zero. Sostituisce la strada di Q3 (a), non la sua regola | Giro 1+2 |
| Q11 | Il pannello delle causali scrive solo descrizione e ordine; `attivo` resta del seed; Q9 decade | Giro 4 (con Q5) |
| Q12 | Giri 1 e 2 fusi, una sola firma nuova di `script.fn_check_disponibilita_uscita` (ubicazione e beneficiario). Le tre risposte su Q2 (a): **(1)** il beneficiario è il ruolo del soggetto che il blocco porta (`soggetto_ruolo_id`), non il soggetto: lo stesso soggetto in un altro ruolo non consuma il blocco; **(2)** il blocco lo chiude il posting dell'uscita (`vendite.fn_posta_ddt`) attraverso un verbo di `magazzino`, nella stessa transazione; **(3)** un consumo parziale chiude il blocco e ne apre uno nuovo per il residuo, con lo stesso beneficiario (un'attesa non si modifica) | Giro 1+2 |
| Q13 | L'inventario vale **alla chiusura** del suo giorno: il piano conta i movimenti fino alla fine del giorno, e la registrazione scrive a fine giornata; dopo un inventario registrato al giorno D il magazzino rifiuta movimenti con data ≤ D (la data di chiusura) — ⚠️ **corretta da Q17** (2026-12-10): solo per gli articoli contati; il valore resta alla media corrente, scritto | Giro 3 |
| Q14 | Un lucchetto per seriale, in entrata e in uscita, prima del 9-bis; **D-L2-e** (Lotto 2, la corsa «benigna» delle entrate) è revocata | Giro 1+2 |

**Le decisioni del 2026-09-02 che il giro 1+2 revoca o completa** (riscontro del 2026-12-06 con
[analisi-db-magazzino-carico-e-scarico](analisi-db-magazzino-carico-e-scarico.md), la sede di M-1 … M-9, ora
marcata nelle sezioni toccate). Il §8 e il §12.3 le presentavano come «completa» o «non chiede una decisione»:
due sono revoche parziali, e si dichiarano come tali.

| Decisione esistente | Che cosa ne fa il giro 1+2 | Natura |
| --- | --- | --- |
| M-2, §5-bis «Il blocco contro la giacenza negativa» (02-09): il lucchetto (magazzino, articolo) **solo in uscita**, perché in entrata due trasferimenti incrociati vanno in deadlock | G1-a: il lucchetto anche in entrata; il deadlock si evita prendendo i lucchetti in ordine | **Revoca parziale**: la ragione del «solo in uscita» (il deadlock) è risolta in altro modo, non smentita. Granularità, momento e durata restano |
| M-3, §7-bis «E si libera esplicitamente, non si consuma da sé» (Tid, 02-09: «un blocco messo da una persona lo toglie una persona») e «Che cosa ne discende»: esclusi i blocchi «di questo documento» per identità della sorgente | Q2 (a) e Q12: l'uscita verso il beneficiario non è fermata e chiude il blocco; consumo parziale = blocco nuovo per il residuo | **Revoca parziale**: verso chiunque altro il blocco ferma e lo libera una persona, come prima; verso il beneficiario si consuma. L'esclusione per sorgente cade: un blocco manuale non ha documento (S-B1) |
| M-4, §7-ter punti 3-4 (02-09 e 04-09): l'accumulatore ri-somma `qta × costo_unitario` | Q10: la colonna `valore` sul movimento, e si somma quella | **Completa**: la verità resta il registro, il ricalcolo resta una ri-somma |
| M-8, §7-quinquies (02-09): lo storno al costo originale | Q10 (a giacenza ≤ 0 il valore è zero), S-B10, G1-f | **Completa**: il costo originale resta |
| M-5, §7-ter punto 4: «la retrodatazione smette di essere un problema» | Q13: dopo l'inventario del giorno D, nessun movimento con data ≤ D (giro 3) | **Completa**: un vincolo in più, il ricalcolo resta |

Prima dei changeSet del giro 1+2 si scrive qui il disegno: firma della check e della porta, colonna `valore` e
ricalcolo, il building block dei lucchetti in ordine (G1-a), il verbo che consuma il blocco, i codici errore,
i pgTAP per caso costruito, la richiesta al BE/FE (percorso intero: i chiamanti della check, i lettori di
`costo_unitario`, la bolla verso il beneficiario del blocco).

## 13. Il disegno del giro 1+2 — 2026-12-10

Scritto sui corpi letti dal catalogo di dbdev il 2026-12-10 (nessun changeSet sul registro dopo il §12). Guide:
`gestione-ddt` **coerente**; `_dominio-magazzino` **coerente** (si aggiorna all'apply, §11).

### 13.1 Che cosa il disegno corregge del §12

| # | Il §12 diceva | Che cosa si fa, e perché |
| --- | --- | --- |
| D-1 | G1-d: `REVOKE` da `PUBLIC` sulla check | **Non si fa.** La check è INVOKER, e `linee-guida-sql` §11.8 (Tid, 2026-11-29) dice che le INVOKER restano di `PUBLIC`: si chiudono le DEFINER. Cade anche dalla riga del giro 5 in §9.1 |
| D-2 | G1-a: i lucchetti in ordine di (magazzino, articolo) | L'ordine è quello della **chiave del lucchetto** (l'hash), senza doppioni: due coppie diverse possono avere la stessa chiave, e l'ordine sulle coppie non è più l'ordine dei lucchetti. Nell'ordine entrano anche i **seriali** di Q14: due documenti con gli stessi due seriali in ordine opposto si bloccherebbero a vicenda |
| D-3 | G1-c: si storna all'annullo «di una bolla che muove merce» | Si storna **sempre** all'annullo, senza `fn_ddt_muove_merce`: quella risposta si calcola sulla configurazione di oggi (causale di trasporto, articolo gestito), che può essere cambiata dopo l'emissione. Decide il registro. `vendite.fn_annulla_reso` prende la stessa forma, ma lì non cura un caso: «il reso muove merce» si legge dai prelievi della bolla, congelati, e non dalla configurazione |
| D-4 | §12.4: «l'esclusione per sorgente cade» | Cade per i **blocchi manuali**, dove non si applicava. Per un'attesa **con** documento, che la tabella ammette, resta: senza, il documento inciamperebbe nella propria attesa |
| D-5 | Q10: il movimento che attraversa lo zero azzera il valore | Vale in discesa. In **salita** (da −3, entrata di 5) sono in casa 2 unità, non 5: il valore è quello delle 2, altrimenti la media risulta gonfiata |

**Un difetto nuovo, S-B12.** `script.fn_check_ddt_merce` (passo 5) chiede la disponibilità una volta per (articolo,
lotto, seriale), ma i blocchi si contano per articolo. Giacenza 10, blocco altrui 3, bolla con due lotti da 5: ogni
gruppo passa (7 ≥ 5), il pulsante è acceso, e l'emissione si ferma sul secondo lotto. Con l'ubicazione nella grana
il caso si allarga. Provato col caso costruito (2026-12-10). **Correzione**: due passate, il totale per
articolo con i blocchi, e ogni posizione sul solo fisico (`p_ignora_blocchi`). Le posizioni si guardano per prime:
la frase nomina il lotto o lo scaffale che manca.

**S-B13, per il giro 5.** Spostare merce fra due scaffali dello stesso magazzino è un'uscita e un'entrata, e
l'uscita si ferma sui blocchi: ma la merce non lascia il magazzino, e un blocco è sull'articolo nel magazzino.
Letto sul corpo, non corretto qui: il perimetro è quello dei documenti interni.

### 13.2 La struttura

* **`magazzino.movimenti.valore`** `numeric(18,6) NOT NULL`, col CHECK «finito»: il contributo firmato del movimento
  al valore della coppia. `costo_unitario` resta il costo a cui il movimento è stato scritto. Le righe esistenti
  prendono `round(qta * costo_unitario, 6)`; dove la giacenza finale è ≤ 0 il residuo va sull'ultimo movimento.
* **`magazzino.movimenti_attesi`**: `consumato_da_movimento_id` (FK al movimento che ha consumato il blocco) e
  `consumo_qta`, valorizzate insieme e solo su una riga `CHIUSA`. Un CHECK dice che un blocco manuale non porta
  lotto, seriale né ubicazione (Q2 (c)).

### 13.3 Le funzioni

| Funzione | Che cosa cambia |
| --- | --- |
| `magazzino.fn_prendi_lucchetti_registro` (nuova, riservata) | Riceve magazzini, articoli, seriali. Prende nell'ordine: il magazzino **condiviso**, le coppie, i seriali. Il ricalcolo di un magazzino intero lo prende **esclusivo**: un lucchetto solo invece di uno per articolo, ed è lo stesso che serve all'inventario (Q4, giro 3) |
| `script.fn_check_disponibilita_uscita` | In coda `p_ubicazione_id` e `p_beneficiario_soggetto_ruolo_id`. Il fisico si conta su tutte le dimensioni passate insieme (seriale, lotto, ubicazione); la frase nomina la posizione. Un blocco manuale del beneficiario non è altrui; uno con la sola nota ferma tutti |
| `magazzino.fn_scrivi_movimento` | In coda il beneficiario. Lucchetti su ogni scrittura, prima dello storno e del seriale (G1-a, Q14); causale di storno senza originale rifiutata (G1-f); lo storno ignora i blocchi, non il fisico (G1-e); gemella per intera provenienza, una sola (G1-b); scrive `valore` (§13.4) |
| `magazzino.fn_ricalcola_valore_giacenza` | Somma `valore`, sotto il lucchetto |
| `magazzino.fn_apri_blocco` | Rifiuta lotto, seriale e ubicazione (`E_MAG_BLOCCO_SOLO_ARTICOLO`, nuovo). Dell'articolo chiede solo che sia gestito a magazzino. La firma resta: i tre parametri si tolgono quando il BE non li passa più (§5f) |
| `magazzino.fn_consuma_blocchi` (nuova, riservata) | Dal movimento d'uscita e dal beneficiario: chiude i suoi blocchi dal più vecchio, e apre il residuo con stesso beneficiario e stessa nota |
| `vendite.fn_ddt_beneficiario` (nuova) | Il destinatario della bolla; `NULL` per la bolla di trasferimento, che sposta la merce e non la consegna. La leggono la check della bolla e il posting |
| `vendite.fn_posta_ddt` | Lucchetti, beneficiario, e il consumo dopo ogni uscita |
| `fn_posta_reso`, `fn_posta_inventario`, `fn_posta_rettifica`, `fn_posta_trasferimento`, `fn_storna_movimenti_sorgente` | I lucchetti di tutte le righe prima della prima scrittura |
| `vendite.fn_cambia_stato_ddt`, `vendite.fn_annulla_reso` | Lo storno sempre, all'annullo (D-3) |
| `script.fn_check_ddt_merce` | Le due passate (S-B12), l'ubicazione, il beneficiario |
| `dbops.vw_magazzino_valore_giacenza_divergente` | Somma `valore`; segnala anche una coppia a giacenza ≤ 0 con valore diverso da zero |

Le funzioni riservate nuove vanno nelle **tre sedi** della postura (§11.8). `fn_scrivi_movimento` rinasce con
`DROP` + `CREATE`, quindi perde la revoca: la rimette lo stesso changeSet, e un forward in `90_end` non serve.

### 13.4 La regola del valore

Sotto il lucchetto, con giacenza prima `Q0`, dopo `Q1`, valore prima `V0`. Il **valore pieno** `F` è l'opposto del
valore dell'originale per lo storno, l'opposto di quello dell'uscita per l'arrivo gemello, altrimenti
`round(qta * costo, 6)` (costo assente: zero).

| Caso | `valore` del movimento |
| --- | --- |
| `Q1 ≤ 0` | `−V0`: la coppia va a zero |
| `Q0 < 0` e `Q1 > 0` | `round(costo * Q1, 6)`: solo le unità rimaste in casa. Dal costo e non da `F`: uno storno copia un valore già ridotto, e si ridurrebbe due volte |
| storno di un carico, `Q1 > 0` | `−min(valore dell'originale, V0)`: al massimo il valore che c'è (Q16) |
| altrimenti | `F` |

Storno e gemella copiano il **valore**, non lo ricalcolano dal costo: spostare tutta la merce fra due scaffali, o
annullare una bolla, non deve cambiare il valore di un arrotondamento. Il costo dell'originale resta (M-8).

⚠️ **Il limite.** Con una causale che ammette la giacenza negativa e un carico fra il movimento e il suo storno, la
media dopo lo storno può non tornare quella di prima: il valore copiato è quello di allora. Accettato: un'altra
regola dovrebbe riscrivere i movimenti in mezzo.

### 13.5 Garanzie ritirate

| Garanzia | Chi ci contava | Esito |
| --- | --- | --- |
| Il valore di un movimento è `qta × costo_unitario` | DB: ricalcolo, vista della divergenza | adeguati qui. BE/FE: da censire |
| Un blocco chiuso l'ha liberato una persona (`meta.liberato_da`) | DB: nessun lettore. | BE/FE: da censire (la lista dei blocchi) |
| Un blocco aperto ferma ogni scarico | DB: check, `vw_disponibilita` | la check è adeguata; la vista resta il totale, senza beneficiario, e lo dice |

### 13.6 Le prove (pgTAP, casi costruiti)

Ubicazione vuota con merce altrove; valore 10 in 3 pezzi e uscita di 3 (zero esatto); discesa e salita attraverso
lo zero; spostamento totale fra due scaffali a valore invariato; storno che rende il valore esatto; gemella con due
lotti dello stesso articolo; storno senza originale; storno d'entrata con blocco altrui (passa) e con merce già
uscita (rifiutato); blocco per Rossi contro bolla per Rossi (passa e consuma), per Bianchi (rifiutata), per Rossi in
un altro ruolo (rifiutata), con la sola nota (rifiutata); consumo parziale e su due blocchi; bolla di trasferimento
che non consuma; due lotti con blocco altrui (S-B12); annullo dopo il cambio della causale di trasporto (D-3); blocco
con lotto rifiutato. L'ordine dei lucchetti si asserisce su `pg_locks` e sul corpo: un pgTAP ha una sessione sola, e
la concorrenza vera si prova a mano con due sessioni sullo scratch.

### 13.7 Q15 — decisa da Tid, 2026-12-10: (a), il blocco si riapre

**Q15 — L'annullo di una bolla che ha consumato un blocco: il blocco torna?** Il blocco dice «questi pezzi sono per
Rossi»; la bolla per Rossi lo consuma, poi si annulla e la merce rientra. (a) Il blocco **si riapre** per la
quantità consumata, con stesso beneficiario e stessa nota; (b) resta chiuso, e chi vuole lo riapre a mano.
**Raccomandazione: (a)**: la consegna non è avvenuta, e senza riapertura la merce promessa a Rossi diventa libera
per tutti senza che nessuno l'abbia deciso, che è ciò che M-3 voleva impedire.

### 13.8 Richiesta al team BE/FE

* **Censite i lettori di `magazzino.movimenti.costo_unitario` che contano su «valore = quantità × costo»**: il
  valore è la colonna `valore`.
  ✅ **Censiti il 2026-12-10**: nessuno. Il registro dei movimenti mostra il solo costo unitario, e nessuno moltiplica.
* **Censite i lettori dei blocchi che contano su «chiuso = liberato da una persona»**: un blocco può essere chiuso
  da un'uscita (`consumato_da_movimento_id`, `consumo_qta`), e il residuo è un blocco nuovo.
  ✅ **Censiti il 2026-12-10**: nessuna logica ci conta (l'elenco legge solo i blocchi aperti). Erano superati i testi:
  l'aiuto della finestra, il ripiego di `E_MAG_BLOCCO_GIA_CHIUSO`, tre commenti, il manuale API §18-ter. Corretti.
* **Censite i chiamanti di `script.fn_check_disponibilita_uscita`** e chi legge `dettaglio.grana`: valore nuovo
  `UBICAZIONE`, campo nuovo `ubicazione_id`. Una ricerca per nome in `backend/` e `frontend/` (2026-12-10) trova solo
  commenti.
  ✅ **Riverificato il 2026-12-10**: nessun lettore.
* `magazzino_repository.py:649` passa a `fn_apri_blocco` otto argomenti: lotto, seriale e ubicazione vanno tolti
  dalla chiamata e dal form; fino ad allora, se valorizzati, il verbo risponde `E_MAG_BLOCCO_SOLO_ARTICOLO`.
  ✅ **Fatto il 2026-12-10**: il BE passa cinque argomenti, il corpo con una delle tre chiavi è un 400, il form non le
  chiede più. ⇒ Al team DB: i tre parametri si possono togliere dalla firma (§13, riga di `fn_apri_blocco`).
* Rigenerare `error_policies_generated.py`. ✅ **Fatto** (verificato il 2026-12-10: i codici `E_MAG_*` ci sono tutti).

### 13.9 Che cosa è scritto, come è provato, che cosa resta — 2026-12-10

**Scritto** (applicato su dbdev e sullo scratch il 2026-12-10). ⚠️ I numeri `-35 … -42`
del range non sono più liberi: `-35` e `-36` li usa un'altra sessione (viste del cruscotto, 2026-12-10).

| ChangeSet | Che cosa |
| --- | --- |
| `-13`, `-14` | `movimenti.valore` col riempimento; `movimenti_attesi`: il consumo, e il blocco manuale solo sull'articolo |
| `-15`, `-20`, `-21`, `-24` | Le funzioni nuove: i lucchetti, il consumo, la riapertura, il beneficiario della bolla |
| `-16`, `-17` | La check e la primitiva: firma nuova (`DROP` + `CREATE`) |
| `-18`, `-19` | Il ricalcolo e la spia sommano `valore` |
| `-22`, `-23`, `-25` … `-32` | Storno, blocco, posting, annulli, check della bolla: firma invariata |
| `-33` | `fn_libera_blocco`: solo i testi, che dicevano «non si consuma da sé» |
| `-34` | La primitiva: lo storno di un carico entro il valore che c'è (Q16) |

Con loro: `codici_errore.csv` e `messaggi_errore.csv` (`E_MAG_BLOCCO_SOLO_ARTICOLO` nuovo; riscritti
`E_MAG_GEMELLA_NON_TROVATA` e `E_MAG_BLOCCO_GIA_CHIUSO`), `fk_index_policy.csv`, `presidi.csv`, il loop dei grant e
il provisioning. Test nuovi: `test-blocco-beneficiario-v1` (21) e `test-registro-lucchetti-e-valore-v1` (35).

**Attese cambiate nei test esistenti, per regola ritirata:**

* `test-ddt-scarico-v1`, 12: chiamava «altrui» un blocco intestato allo stesso cliente della bolla. Ora il blocco ha
  la sola nota.
* `test-porta-ledger-v1`, 15 e 16: cercavano la chiave del lucchetto nel corpo della primitiva. Ora sta nella
  funzione dei lucchetti.
* `test-fn-scrivi-movimento-controlli-v1`, 20: la frase nuova della gemella.
* `test-movimenti-vincoli-v2`, `test-rls-magazzino-perimetro-v1`: gli `INSERT` diretti danno `valore`.

**Provato sullo scratch, in `ROLLBACK`:** il lotto intero; 73 file pgTAP coi changeSet e coi messaggi nuovi (tutto
`magazzino`, e ciò che fuori nomina gli oggetti toccati), nessun rosso in più di prima; il riempimento di `valore` su righe costruite, col
residuo sull'ultimo movimento e i trigger com'erano.

**Dopo l'apply** (2026-12-10): i test sono verdi, corsi da Tid; i messaggi d'errore nuovi sono caricati.

**La concorrenza vera**, che qui mancava, è provata: §13.11.

### 13.10 La verifica del giro 1+2 — 2026-12-10

**Corretto:**

| Dove | Difetto | Prova |
| --- | --- | --- |
| `-16` | Un'attesa aperta per una riga spariva dalla somma quando chi chiede non dice la riga (confronto con `NULL`): merce riservata risultava libera | test 30 e 31; il 30 è rosso col corpo di prima |
| `-32` | La check della bolla non diceva di quale documento fosse: un'attesa della bolla stessa spegneva «Emetti», mentre la primitiva l'avrebbe lasciata uscire | test 28 e 29, rossi col corpo di prima |
| `-13`, `-14`, `-33`, `presidi.csv` | Testi smentiti dal giro: il valore come «quantità per costo», il blocco che «non si consuma da sé», i soli due verbi che raggiungono la primitiva | lettura |

**`-28`, chiuso** (2026-12-10): dbdev aveva letto i testi di `fn_annulla_reso` prima della correzione; Tid l'ha
riallineato, e i due database hanno lo stesso checksum.

**Q16 — decisa da Tid, 2026-12-10: (a).**

* **Lo storno di un carico poteva portare via più valore di quello che c'era.** Ci si arriva annullando un reso:
  rientrano 10 pezzi a 10, in casa ce ne sono 10 a 1, ne escono 5 alla media (5,5), si annulla il reso. Restano 5
  pezzi che valgono −17,5 (provato sullo scratch con due carichi qualunque), e le uscite dopo avrebbero un costo
  negativo. (a) Lo storno porta via **al massimo il valore che c'è**: i 5 pezzi restano a valore zero; (b) resta
  com'è, e il valore negativo si riassorbe quando la giacenza si svuota; (c) l'annullo si rifiuta.
  **Raccomandazione: (a)**: è la regola che già vale quando la giacenza arriva a zero, e il costo dell'originale
  resta scritto sul movimento (M-8).
* **Fatto in `-34`**: il passo 12-bis della primitiva, firma invariata. Test 32-35: il 32 e il 34 sono rossi senza il
  changeSet; il 33 dice che il costo resta quello dell'originale, il 35 che senza uscite in mezzo lo storno è intero.
* **Il limite**: la merce rimasta vale zero, non il suo costo d'acquisto. Per riaverlo si dovrebbero ricalcolare le
  uscite già scritte.

**Aperto:**

* **L'attesa di una sola riga**: la check della bolla somma per articolo e la conta altrui, la primitiva la
  riconosce propria. Il pulsante resta spento per prudenza. Nessun verbo apre oggi attese con documento: si
  chiude col verbo che le aprirà.

### 13.11 La chiusura: la concorrenza e le pagine — 2026-12-10

**La concorrenza, con due sessioni.** Su una copia dello scratch in un cluster PostgreSQL 19 usa-e-getta, poi
cancellato: lì le due sessioni possono fare `COMMIT`. La prima scrive e tiene aperta la transazione 1,5 secondi, la
seconda parte dopo 0,4. Corpi di `-13 … -33`; `-34` non c'era, e non tocca i lucchetti.

| Caso | La seconda sessione |
| --- | --- |
| Due bolle sugli stessi 10 pezzi | aspetta, poi `E_MAG_GIACENZA_INSUFFICIENTE` (disponibili 0); giacenza finale 0 |
| Due entrate su articoli diversi dello stesso magazzino | non aspetta |
| Due storni dello stesso documento | aspetta, poi non storna niente; giacenza finale 10 |
| Ricalcolo del magazzino contro un'entrata, nei due ordini | aspetta; nessuna divergenza |
| Lo stesso seriale in entrata in due magazzini | aspetta, poi è rifiutato |
| Una bolla consuma un blocco mentre qualcuno lo libera | aspetta, poi `E_MAG_BLOCCO_GIA_CHIUSO` |
| Un blocco liberato mentre parte la bolla del suo beneficiario | aspetta, poi esce dal libero, senza consumarlo |

**L'ordine dei lucchetti** è provato sulla funzione, sullo scratch e in `ROLLBACK`: 80 coppie e 20 seriali chiesti
in ordine opposto da due sessioni, 300 giri, nessun deadlock. La controprova, una coppia alla volta, va in deadlock
10 volte su 10.

⚠️ 40 coppie di bolle a righe opposte sono passate senza deadlock, ma **non provano l'ordine**: passano anche
togliendo a `fn_posta_ddt` la presa dei lucchetti. Il perché non è stato cercato.

**Le pagine** (§11): 21 aggiornate, più la nota `_dominio-magazzino`, e quattro nuove per le funzioni nate nel giro
(`fn_prendi_lucchetti_registro`, `fn_consuma_blocchi`, `fn_riapri_blocchi_consumati`, `fn_ddt_beneficiario`). Le
sezioni «Che cosa oggi non copre» corrette dal giro sono tolte. Restano quelle dei giri 3, 4 e 5; S-B13 è scritto in
`fn_posta_trasferimento`.

**Per il giro 3.** La registrazione prende già i lucchetti degli articoli contati, prima di leggere il piano: due
inventari dello stesso magazzino non scrivono più due volte la stessa correzione (letto sul corpo, non provato con
due sessioni). A Q4 restano il taglio alla data e il lucchetto sul magazzino intero.

## 14. Analisi critica prima del giro 3 — 2026-12-10

Letta sui corpi della doc auto-generata (rigenerata dopo `-34`): `fn_inventario_piano`, `fn_posta_inventario`,
`fn_scrivi_movimento`, `fn_prendi_lucchetti_registro`, `fn_aggiungi_inventario`,
`script.fn_check_documento_interno_registrabile`, `fn_check_ddt_merce`, `fn_check_reso_merce`, e chi passa
`p_data_mov`. Niente è provato con un caso costruito. Guide: `_documenti-interni` e `_dominio-magazzino`
**indietro per costruzione** (descrivono già il taglio come «deciso», si aggiornano all'apply);
`storicizzazione-tabelle` e `gestione-ddt` **coerenti**.

### 14.1 Che cosa la lettura trova

| # | Fatto | Conseguenza |
| --- | --- | --- |
| G3-a | I posting datano i movimenti all'**inizio** del giorno del documento; l'arrivo della bolla di trasferimento e lo storno a `now()` | Il taglio è `data_mov < fn_inizio_giorno_operativo(data + 1)`; la registrazione scrive all'ultimo istante del giorno |
| G3-b | Il piano decide `INV_INIZIALE` con «nessun movimento, di qualunque data» | Anche questa domanda si taglia alla data, o un articolo mosso solo dopo D riceve `RETT_POS` sul suo primo carico |
| G3-c | Col taglio, un delta negativo può superare la giacenza di **oggi** (a registro 10, contati 4, poi ne escono 7: il delta è −6, in casa ce ne sono 3). Oggi non può succedere | Il rifiuto è giusto (manca un'entrata a registro), ma la check non lo sa: «Registra» resterebbe acceso. La check chiede anche la disponibilità delle righe con delta negativo |
| G3-d | Una riga senza differenza non scrive movimenti | La chiusura si legge dalle **righe degli inventari registrati**, non dai movimenti |
| G3-e | La data arriva al registro da inventario, rettifica, trasferimento (due magazzini), bolla e reso | La regola sta in **una** funzione `script.fn_check_*`, che chiamano la primitiva (sotto i lucchetti) e le tre check dei pulsanti |
| G3-f | `inventari.data` non ha un limite: si può registrare un inventario di domani | Con Q13 chiuderebbe il magazzino in anticipo → Q18 |

### 14.2 Le decisioni

**Decise da Tid il 2026-12-10, come raccomandato: Q17 (a), Q18 (a).**

**Q17 — Che cosa chiude un inventario registrato: il magazzino o gli articoli contati?** Q13 dice «il magazzino
rifiuta movimenti con data ≤ D». Ma un inventario può contare una parte degli articoli (il piano chiama il resto
`NON_CONTATA`: «informazione, non blocco»), e un movimento retrodatato di un articolo non contato non smentisce nessun
delta. (a) Si chiude la coppia **(magazzino, articolo contato)**; (b) si chiude il magazzino intero, come scritto.
**Raccomandazione: (a)**. **Corregge Q13** nel perimetro, e **fa cadere il lucchetto sul magazzino intero di Q4**: i
lucchetti per (magazzino, articolo), che registrazione e primitiva prendono già, bastano. Con (b) il lucchetto
esclusivo serve.

**Q18 — Un inventario si registra prima che il suo giorno sia finito?** «Alla chiusura del giorno» è vero solo a giorno
finito. Registrato a mezzogiorno con la data di oggi, fino a mezzanotte ferma ogni movimento degli articoli contati:
bolle, resi, annulli, arrivi. (a) Si registra solo un inventario di un giorno **già finito**: la conta fatta al
mattino prima di aprire porta la data di ieri; annulli e arrivi, datati adesso, non incontrano mai una chiusura;
(b) si ammette anche oggi, col blocco fino a mezzanotte; in ogni caso mai una data futura. **Raccomandazione: (a)**.
Il default della testata (oggi) resta: il pulsante è spento col motivo finché il giorno non è finito.

### 14.3 Il contenuto del giro

1. La check della chiusura (nuova) e il suo codice d'errore. La frase dice il rimedio: una rettifica con data
   successiva. Cambiare solo la data di una bolla già uscita davvero prima della conta scaricherebbe la merce **due
   volte**, perché il conteggio l'ha già trovata mancante.
2. `fn_scrivi_movimento`: la check dopo i lucchetti, firma invariata. L'inventario non ferma sé stesso: mentre
   registra è ancora `CONFIRM`.
3. `fn_inventario_piano`: il taglio (G3-a, G3-b). `fn_posta_inventario`: la data di fine giorno.
4. `fn_check_documento_interno_registrabile`: chiusura, giorno finito (Q18), disponibilità (G3-c).
   `fn_check_ddt_merce` e `fn_check_reso_merce`: la chiusura.
5. pgTAP: movimento dopo D fuori dal piano; movimento retrodatato di un articolo contato rifiutato, di uno non contato
   ammesso; riga invariata che chiude lo stesso; secondo inventario a data ≤ D rifiutato; delta negativo oltre la
   giacenza, pulsante spento; i due estremi del giorno. I test che registrano un inventario con la data di default
   vanno censiti: con Q18 (a) cambiano data.
6. Pagine `manual/`, le due note di dominio, la richiesta al BE/FE (codici e `reason_key` nuovi).

### 14.4 Che cosa è scritto, come è provato, che cosa resta — 2026-12-10

**Applicato da Tid il 2026-12-10** su dbdev e sullo scratch; doc rigenerata, test verdi. Le firme esistenti non
cambiano.

| ChangeSet | Che cosa |
| --- | --- |
| `-37` | `script.fn_check_registro_chiuso` (nuova): il giorno già contato, per (magazzino, articolo) |
| `-38` | `fn_inventario_piano`: il registro fino alla chiusura del giorno, anche per decidere il primo carico |
| `-39` | `fn_posta_inventario`: i movimenti all'ultimo istante del giorno; i commenti di `inventari_righe.qta_sistema` e `inventari.data` |
| `-40` | `fn_scrivi_movimento`: il passo 8-ter, dentro i lucchetti |
| `-41` | `fn_check_documento_interno_registrabile`: giorno non finito, giorno chiuso, merce già uscita |
| `-42`, `-43` | `fn_check_ddt_merce`, `fn_check_reso_merce`: il giorno chiuso |
| `-44` | `dbops.fn_pgtap_crea_inventario`: senza data, l'inventario è di ieri |

Con loro: due righe in `codici_errore.csv` e due in `messaggi_errore.csv` (id 1640 e 1641). Test nuovo
`test-inventario-alla-data-v1` (31); `test-fn-scrivi-movimento-controlli-v1` passa da 26 a 28. Pagine: undici
aggiornate e una nuova (`fn_check_registro_chiuso`), le due note di dominio, l'analisi del carico e scarico.

**Test esistenti adattati.** Nessuna attesa è allentata: cambiano le fixture, che registravano inventari di oggi o
contavano due volte lo stesso articolo alla stessa data. Sono `test-fn-posta-inventario-v1`,
`test-sorgente-registro-v1`, `test-capability-documenti-interni-v1`, `test-presidi-magazzino-grana-v1` e
`test-sorgenti-orfane-v1`.

**Provato sullo scratch, in `ROLLBACK`:** il lotto intero; i pgTAP che nominano gli oggetti toccati, senza rossi in
più di prima. ⚠️ Non corso: `test-documenti-numerazione-trasloco-v1`, che lo strumento non sa provare perché non
comincia con `BEGIN`. Il caricamento dei due CSV, che la prova non copre, è confermato dall'apply: le quattro righe
ci sono su tutti e due i database.

**Provato su una copia dello scratch** in un cluster PostgreSQL 19 usa-e-getta, poi cancellato. Come
l'applicazione, con RLS e permessi veri: `test-inventario-alla-data-v1`, `test-fn-posta-inventario-v1` e
`test-capability-documenti-interni-v1`, tutti verdi. Con due sessioni, la prima aperta 1,5 secondi e la seconda
partita dopo 0,5:

| Prima sessione | Seconda sessione | Esito |
| --- | --- | --- |
| inventario di X al giorno D | rettifica di X a D | aspetta, poi `E_MAG_REGISTRO_CHIUSO` |
| inventario di X a D | rettifica di W, non contato, a D | non aspetta, passa |
| rettifica di X (+1) a D | inventario di X a D | aspetta, poi conta anche quel +1 (`qta_sistema` 11) |
| inventario di X a D | un altro inventario di X a D | aspetta, poi `E_MAG_REGISTRO_CHIUSO` |
| inventario di X in A a D | trasferimento di X da B ad A, a D | aspetta, poi `E_MAG_REGISTRO_CHIUSO` |
| trasferimento di X da B ad A, a D | inventario di X in A a D | aspetta, poi conta anche l'arrivo |

È la prova che, con Q17 (a), il lucchetto sul magazzino intero di Q4 non serve.

**Un residuo per il giro 5 — S-C11.** La check dei documenti interni non vede la merce che manca a una **rettifica**
negativa o a un **trasferimento**, né il seriale in entrata già presente altrove: il pulsante resta acceso e rifiuta la
primitiva. C'era già prima del giro; per l'inventario è corretto (motivo `MERCE_GIA_USCITA`). È scritto nella pagina
della check.

**La verifica del giro 3** (`/verifica-db`, sessione nuova, 2026-12-10). Nessun difetto nei corpi. Corretti un
censimento saltato e una riga stantia:

* il commento di `inventari_righe.qta_sistema` diceva ancora «al momento del confronto»: ora dice la chiusura del
  giorno, e `inventari.data`, che non ne aveva, dice che cosa chiude (`-39`);
* la testata di `test-fn-scrivi-movimento-controlli-v1` contava ancora 25 asserzioni.

Provato anche un sospetto, caduto: più righe dello stesso articolo non ingannano il motivo `MERCE_GIA_USCITA`, perché
ogni riga è una posizione diversa. Dopo le correzioni il lotto è stato rieseguito insieme al giro del token
(`20261210-01 … -19`), in `ROLLBACK` sullo scratch, coi pgTAP verdi.

### 14.5 Richiesta al team BE/FE

**Prima del merge:** sei voci nuove in `it.json` e `en.json`. Senza, il pulsante è spento con un suggerimento vuoto.
✅ **Fatto il 2026-12-10**: le sei voci sono nei due locales, coi testi proposti qui sotto, e il cancello
`check-i18n-keys` è verde.

| `reason_key` | Testo proposto |
| --- | --- |
| `magazzino.registro.blocco.registro_chiuso` | Articolo già contato da un inventario a questa data o dopo |
| `magazzino.documenti_interni.registra_reason.giorno_non_finito` | L'inventario si registra quando il suo giorno è finito |
| `magazzino.documenti_interni.registra_reason.registro_chiuso` | Un articolo è già stato contato da un inventario a questa data o dopo |
| `magazzino.documenti_interni.registra_reason.merce_gia_uscita` | Una differenza toglie più merce di quella rimasta: a registro manca un'entrata |
| `vendite.ddt.azione_reason.registro_chiuso` | Un articolo è già stato contato da un inventario alla data della bolla o dopo |
| `vendite.reso.azione_reason.registro_chiuso` | Un articolo è già stato contato da un inventario alla data del reso o dopo |

**Da cambiare:**

* Rigenerare `error_policies_generated.py`: due codici nuovi, `E_MAG_REGISTRO_CHIUSO` e
  `E_MAG_INVENTARIO_GIORNO_APERTO`, tutti e due `CONFLITTO_STATO`.
  ✅ **Fatto** (verificato il 2026-12-10).
* `frontend/src/magazzino/components/ApriDocumentoInternoDialog.vue`: la data nasce **oggi** per tutte le famiglie. Un
  inventario di oggi si registra da domani: valutate la data di ieri per l'inventario, o dirlo in `data_aiuto`.
  ✅ **Deciso da Tid e fatto il 2026-12-10**: la data resta oggi, e lo dice l'aiuto sotto il campo, ora diverso per famiglia
  (`magazzino.inventari.data_aiuto`, `magazzino.rettifiche.data_aiuto`), nella finestra e nel pannello.
* `backend/scripts/tests/smoke-magazzino-inventario-primo-carico.py`: crea due inventari senza data (righe 99 e 127) e
  li registra: dall'apply del 2026-12-10 tutti e due ricevono `E_MAG_INVENTARIO_GIORNO_APERTO`, anche il secondo, che si aspetta
  il rifiuto della riga. Vogliono `data` di ieri.
  ✅ **Fatto il 2026-12-10**, nello smoke e in `magazzino/tests/db/test_documento_interno_db`, che aveva sette test rossi per
  la stessa ragione.

**Censite:**

* chi altro crea e registra inventari senza passare la data. `test_ddt_cambia_stato_db.py` usa il builder pgTAP, che ora
  nasce a ieri, e dalla lettura non va toccato;
  ✅ **Censiti il 2026-12-10**: oltre allo smoke e a `test_documento_interno_db`, già corretti, nessun altro;
* chi mostra o usa `qta_sistema` come «giacenza di adesso»: è la giacenza **alla chiusura del giorno
  dell'inventario**, nel piano e sulla riga registrata. La colonna «A sistema» si può chiamare «A sistema a quella
  data».
  ✅ **Fatto il 2026-12-10**: la colonna si chiama così nei due locales, sulle righe e nel piano. ⇒ Al team DB: in
  `lista_colonna.csv` la descrizione della colonna 800 dice ancora «al momento del posting», e le etichette di 800 e
  813 dicono «A sistema».

**Non cambia:** nessuna firma, nessun campo tolto o rinominato nelle risposte.

## 15. Analisi critica prima del giro 4 — 2026-12-10

Letta sui corpi e sui trigger del catalogo dello scratch, dopo l'apply del giro 3. Dove non c'è scritto «provato», è
letto e non provato con un caso costruito.

**Guide** (`scripts/guide_coinvolte.py`, 13 oggetti):

| Guida o nota | Esito |
| --- | --- |
| `uso-di-obsoleto` | **indietro per costruzione**: nel giro entrano le due tabelle col ritiro e i loro guard. Con Q21 (a) il ritiro di un magazzino non si programma: è un'eccezione alla regola della data futura, e la guida la scrive col perché |
| `architettura-permessi-e-autorizzazioni` §7.5 | **contraddetta da Q5 (b)**, decisione già presa (§9.1): si aggiorna nel giro |
| `automazione-db` §4.2 | **indietro per costruzione**: due eccezioni nuove (le note) |
| `_dominio-magazzino`, `_verbi-di-scrittura`, `_note-partizioni` | **indietro per costruzione**: dicono già «è deciso che» |
| `emittenti-fiscali` | **coerente**: è il modello da copiare (il gestore globale e la data di ritiro non stanno insieme) |
| `distinta-dei-kit`, `gestione-conti-bancari`, `presidi-e-registri-del-debito`, `risorse-umane-e-accessi`, `unita-di-misura`, `storicizzazione-tabelle` | **coerenti**: nominano i meccanismi generici, che il giro usa e non cambia. Viste le righe che li citano, non le guide intere |

### 15.1 Che cosa la lettura trova

| # | Fatto | Conseguenza |
| --- | --- | --- |
| G4-a | Un seriale ha già la sua fine: lo stato `DISMISSED` («Dismesso / rottamato») e l'evento `DISMISSIONE`. Nessun verbo modifica un asset | Un `obsoleto_dal` sul seriale sarebbe una seconda sede dello stesso fatto → **Q19** |
| G4-b | Un lotto a saldo zero è esaurito, e il registro lo sa già. Dopo può rientrare con un reso | Ritirarlo a saldo zero non aggiunge niente, e potrebbe fermare un reso vero → **Q19** |
| G4-c | Una bolla `EMESSO` si può ancora annullare, e lo storno rimette la merce nel magazzino di partenza. Una bolla di trasferimento `SPEDITO` deve ancora arrivare | «Nessun documento aperto» non vuol dire «nessuna bozza» → **Q20** |
| G4-d | Saldo zero si controlla quando si scrive la data. Con una data futura, quel giorno il saldo può non essere più zero | Il ritiro programmato e il saldo zero non stanno insieme → **Q21** |
| G4-e | `causali.csv` è un mirror che si ricarica: riscrive descrizione e ordine a ogni modifica del file | Q5 (b), così com'è scritta, fa perdere ciò che il pannello scrive. Il meccanismo c'è già, `SEED_PRIMO_IMPIANTO` per colonna, e ferma da solo le colonne del software → **Q22** |
| G4-f | `uq_magazzini_codice` è unico su tutto il database, come la matricola di Q6 | Stesso argomento: due aziende non possono avere tutte e due `CENTRALE`, e il rifiuto rivela che il codice esiste altrove → **Q23** |
| G4-g | La matricola non passa dal maiuscolo automatico (la colonna non si chiama `codice`) e non ha il `CHECK` «non vuoto» che ha il lotto | `sn1` e `SN1` sono due seriali → **Q24** |

### 15.2 Che cosa corregge del censimento

* **S-A8, il lucchetto.** `FOR SHARE` nella check **non si può**: `fn_check_riga_magazzino` è `STABLE`, e PostgreSQL lo
  rifiuta (provato sullo scratch il 2026-12-10); in più gira coi diritti dell'app, che ha solo `SELECT`. Lo prende la
  **primitiva** sulla riga del magazzino, al passo 4, prima di leggere la grana. I verbi di modifica prendono già la
  riga con `FOR UPDATE`, quindi chi cambia e chi scrive si aspettano. Da provare con due sessioni.
* **S-A8, le bozze.** Il guard **non** deve contare le bozze: una riga in bozza si corregge, e fermare il cambio
  obbligherebbe a buttare l'inventario iniziale di chi si accorge tardi che gli servono le ubicazioni. Deve contare la
  **bolla di trasferimento partita e non arrivata**: i suoi prelievi sono congelati, il magazzino d'arrivo può non avere
  ancora movimenti, e cambiando la grana l'arrivo non si registra più.
* **S-A9.** Il `CHECK` diventa `NOT predefinito OR (attivo AND obsoleto_dal IS NULL)`, con un codice che dice il
  rimedio: prima si nomina un altro predefinito.
* **§7.** `eventi_assets.asset_id` ha il suo indice (`ix_mag_eventi_assets_asset`): la verifica chiesta è chiusa.
* **Le note fuori dai blocchi** (Q1): due righe in `automazione_attivo_eccezioni`, `solo_blocco`, per `note_asset` e
  `note_evento_asset`. Lo stesso blocco c'è su sei tabelle di righe di `vendite` e non si tocca qui: non è magazzino.

### 15.3 Le decisioni

**Decise da Tid il 2026-12-10, come raccomandato: Q19 (a), Q20 (a), Q21 (a), Q22 (a), Q23 (a), Q24 (a).** Q19
restringe Q1 a magazzino e ubicazione; Q22 conferma Q5 (b) e porta la deroga a `linee-guida-sql` §11.7.

**Q19 — Quali anagrafiche si ritirano?** Q1 (a) le nomina tutte e quattro. (a) **Magazzino e ubicazione**: un deposito
che chiude, uno scaffale tolto. Il lotto finisce col suo saldo, il seriale col suo stato; usati, restano non
spegnibili, come oggi. (b) Tutte e quattro, come Q1. **Raccomandazione: (a)**. **Restringe Q1**
(2026-12-06).

**Q20 — Che cosa ferma il ritiro, e che cosa ferma un magazzino ritirato?** (a) Il ritiro chiede saldo zero in ogni
posizione, nessun blocco aperto e nessun documento che possa **ancora muovere merce lì**: bozze e confermati, bolle
emesse non ancora spedite, trasferimenti non ancora arrivati. Da ritirato non entra né esce niente, **storni compresi**;
chi deve correggere toglie la data. (b) Contano solo bozze e confermati, e lo storno passa: un magazzino chiuso può
tornare ad avere merce. **Raccomandazione: (a)**: «ritirato» vuol dire «vuoto» sempre, non solo il giorno del ritiro.
Per l'ubicazione la regola è la stessa, e in più non deve contenere ubicazioni ancora in uso.

**Q21 — Il ritiro si può programmare?** (a) No: la data va dal giorno dell'ultimo movimento a oggi. (b) Sì, come per gli
altri ritiri, e il saldo zero non è più garantito. **Raccomandazione: (a)**.

**Q22 — Come si realizza Q5 (b)?** (a) `magazzino.causali` entra nel primo impianto **per colonna**: dell'installazione
descrizione e ordine, del software tutto il resto. Il pannello propone solo le colonne dell'installazione, e una colonna
nuova di `config.tabelle_gestibili` dice che lì non nascono righe. (b) Le causali escono dal pannello e restano nelle
tendine: è Q5 (a), molto meno lavoro, ma nessuno cambia più una descrizione. **Raccomandazione: (a)**: conferma Q5. ⚠️
Deroga a `linee-guida-sql` §11.7 («una tabella entra in un rilascio precedente al primo ritocco del suo CSV»): Q7 toglie
una colonna dal CSV nello stesso giro. Senza produzione non c'è una personalizzazione da perdere.

**Q23 — Il codice del magazzino è unico dove?** (a) Per azienda, come il lotto e come la matricola dopo Q6. (b) Su tutto
il database, col perché scritto. **Raccomandazione: (a)**. Chi lavora in modalità «tutti» può vedere due magazzini con
lo stesso codice: la lista deve mostrare l'azienda (da chiedere al BE/FE).

**Q24 — La matricola distingue maiuscole e minuscole?** (a) No: si salva in maiuscolo con
`script.fn_codice_normalizzato`, come ogni codice dell'operatore, e non può essere vuota. (b) Sì, si salva com'è scritta.
**Raccomandazione: (a)**.

### 15.4 Il contenuto del giro

1. **Struttura**: `obsoleto_dal` su `magazzini` e `ubicazioni`; il `CHECK` del predefinito (S-A9); le due FK degli stati
   dell'evento (S-A3); unicità di matricola (Q6, Q24) e di codice magazzino (Q23); esce `is_installazione_asset`, dalla
   tabella e dal CSV (Q7); la colonna di `config.tabelle_gestibili` (Q22).
2. **Ritiro**: due funzioni `script.fn_check_*_ritirabile` coi motivi, e il guard che le legge; `obsoleto_dal` nelle
   liste di modifica.
3. **Niente di nuovo su un ritirato**: il guard generico su bolla (partenza e arrivo), reso, inventario, rettifica,
   trasferimento, blocco, evento, ubicazione e sulle righe che nominano un'ubicazione. **Senza esenzione** per la bolla
   derivata: da un magazzino vuoto non può uscire niente. La bolla nata senza magazzino non prende un predefinito
   ritirato.
4. **La primitiva**: il lucchetto sulla riga del magazzino, e il rifiuto di magazzino e ubicazione ritirati. Firma
   invariata.
5. **Identità ferme** (S-A5): l'azienda del magazzino; articolo e azienda di lotto e seriale. Righe in
   `automation_lock_columns`, ognuna col suo codice. `codice` esce dalla lista di modifica del magazzino (S-A6).
6. **Eventi** (S-A4): il guard del perimetro e quello della stessa azienda sui due magazzini.
7. **Il guard di `usa_ubicazioni`** (S-A8): anche il trasferimento in viaggio.
8. **Causali** (Q22): il registro del primo impianto, il verbo del pannello e la sua lista di colonne.
9. pgTAP coi casi costruiti, pagine, guide, richiesta al BE/FE; la concorrenza con due sessioni (ritiro contro
   movimento, ritiro contro bozza nuova, cambio di grana contro arrivo).

**Garanzie ritirate**, da censire nel giro:

| Garanzia | Lettori lato DB | BE/FE |
| --- | --- | --- |
| Il codice trova **un** magazzino in tutto il database | `anagrafiche.fn_provisiona_dati_di_sviluppo`, da adeguare: cerca per solo codice | da censire, col traduttore di `uq_magazzini_codice` |
| La matricola trova **un** asset in tutto il database | nessuno trovato con la ricerca nei corpi | da censire |
| `attivo` basta a dire «scegliibile» per magazzino e ubicazione | `trgfn_ddt_default_magazzino`, `fn_apri_blocco`, `fn_check_riga_magazzino`, la primitiva: da adeguare | da censire: le tendine «per il nuovo» |

**Range**: `20261210-34 … -54`, col via di Tid del 2026-12-10 («parti dal primo numero disponibile»). I numeri
`-20 … -32` sono di un'altra sessione.

### 15.5 Che cosa è scritto, come è provato, che cosa resta — 2026-12-10

**Applicato da Tid il 2026-12-11** su dbdev e sullo scratch; doc rigenerata, test verdi. Nessuna firma esistente cambia.

| ChangeSet | Che cosa |
| --- | --- |
| `-34` | `obsoleto_dal` su `magazzini` e `ubicazioni`; `chk_magazzini_predefinito_in_uso` (S-A9) |
| `-35` | `uq_magazzini_codice` per azienda (Q23): stesso nome, colonne nuove |
| `-36` | le due FK degli stati di `eventi_assets` (S-A3) |
| `-37` | esce `causali.is_installazione_asset` (Q7) |
| `-38` | `config.tabelle_gestibili.ammette_righe_nuove` (Q22) |
| `-39`, `-40` | `script.fn_magazzino_documenti_aperti` e `script.fn_check_magazzino_ritirabile` (nuove) |
| `-41` | i guard del ritiro su magazzini e ubicazioni |
| `-42`, `-43` | niente di nuovo su un ritirato: quattordici trigger in `magazzino`, sei in `vendite` |
| `-44` | la bolla senza magazzino non prende un predefinito ritirato |
| `-45`, `-46`, `-47` | `fn_check_riga_magazzino`, la primitiva e `fn_apri_blocco`: il rifiuto dei ritirati e il lucchetto sul magazzino (S-A8) |
| `-48` | le liste di modifica: entra `obsoleto_dal`, esce `codice` del magazzino (S-A6) |
| `-49` | la matricola in maiuscolo, non vuota, unica per azienda e articolo (Q6, Q24) |
| `-50` | gli eventi: perimetro e stessa azienda sui due magazzini (S-A4) |
| `-51` | `usa_ubicazioni` non cambia con un trasferimento in viaggio (S-A8) |
| `-52` | il pannello: righe nuove e colonne del software (Q22) |
| `-53` | `fn_provisiona_dati_di_sviluppo` cerca il magazzino per azienda |
| `-54` | `fn_cambia_stato_ddt`: all'emissione di un trasferimento il lucchetto sul magazzino d'arrivo |

Con loro i CSV: diciassette codici e diciassette messaggi (id 1642 … 1658), cinque lucchetti di colonna (S-A5), due
eccezioni dell'automazione `attivo`, il primo impianto delle causali, `tabelle_gestibili` e `causali`; e i due mirror
`20251001-51` e `20260925-30`, che seguono le colonne.

**Scelte diverse dal §15.4:**

* **una sola check del ritiro**, non due: `fn_check_magazzino_ritirabile` con l'ubicazione facoltativa. I motivi sono
  gli stessi, e due corpi sarebbero due copie;
* **«aperto» si legge dalle matrici di stato**, non da un elenco di codici scritto nella funzione. Un **reso confermato
  non conta**, anche se si può sempre annullare: contandolo, un magazzino che ha ricevuto un reso non si ritirerebbe
  mai. Annullato dopo il ritiro, il suo storno è rifiutato;
* **il lucchetto anche sull'ubicazione**, non solo sul magazzino: senza, un ripiano si ritirava mentre un movimento ci
  entrava;
* **il changeSet `-54`**, non previsto: senza il lucchetto all'emissione, il cambio di grana e la partenza della bolla
  passavano tutti e due;
* **un'ubicazione torna in uso solo se quella che la contiene è in uso**;
* **la deroga di Q22** a `linee-guida-sql` §11.7 sta qui e non nella linea guida: vale una volta sola.

**Una conseguenza.** Magazzino e ubicazione usati, spenti con `attivo`, rispondono ora `E_ATTIVO_BLOCK_SI_RITIRA` invece di
`E_ATTIVO_BLOCK_CHILDREN_EXIST` o `_ACTIVE`: lo fa il meccanismo generico, quando la tabella ha `obsoleto_dal`. Provato.

**Test.** Nuovi: `test-ritiro-magazzini-ubicazioni-v1` (43) e `test-identita-magazzino-lotto-seriale-v1` (17). Estesi:
`test-fn-pannello-scrivi-v1` (da 15 a 18), `test-fn-pannello-colonne-scrivibili-v1` (da 7 a 9),
`test-fn-scrivi-movimento-controlli-v1` (da 28 a 31). Adeguati, perché contano ciò che il giro aggiunge:
`test-rubinetto-primo-motivo-v1` (da 69 a 71 funzioni sull'helper) e `test-lotto-dell-azienda-v1` (i due montaggi di
`eventi_assets`).

**Provato sullo scratch, in `ROLLBACK`:** il lotto intero, anche con i CSV simulati; nessuna divergenza del primo impianto
resta.

**Provato su una copia dello scratch** in un cluster PostgreSQL 19 usa-e-getta, poi cancellato:

* **la suite pgTAP intera, 1245 file, senza e con il giro 4**: nessun rosso in più, dopo l'adeguamento dei due
  test qui sopra. Tredici file sono rossi **anche senza il giro**, su quella copia, con lo stesso esito prima e dopo: non
  indagati qui;
* `plpgsql_check` sulle sedici funzioni toccate: nessun errore;
* **la concorrenza, due sessioni**: undici gare, undici esiti attesi. La seconda aspetta la prima, poi riceve:

| Prima sessione | Seconda sessione | Esito della seconda |
| --- | --- | --- |
| ritiro del magazzino | movimento | `E_MAG_MAGAZZINO_RITIRATO` |
| movimento | ritiro | `E_MAG_RITIRO_CON_GIACENZA` |
| ritiro | documento interno in bozza | `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` |
| documento interno in bozza | ritiro | `E_MAG_RITIRO_CON_DOCUMENTI_APERTI` |
| ritiro | bolla nuova | `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` |
| blocco di merce | ritiro | `E_MAG_RITIRO_CON_BLOCCHI` |
| emissione del trasferimento | cambio di `usa_ubicazioni` all'arrivo | `E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO` |
| cambio di `usa_ubicazioni` all'arrivo | emissione del trasferimento | `E_DDT_PRELIEVI_INCOMPLETI` |
| ritiro del ripiano | riga d'inventario sul ripiano | `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` |
| riga d'inventario sul ripiano | ritiro del ripiano | `E_MAG_RITIRO_CON_DOCUMENTI_APERTI` |
| ritiro dello scaffale | il suo ripiano torna in uso | `E_MAG_UBICAZIONE_PADRE_RITIRATO` |

Il caricamento dei CSV e l'ordine delle preCondition di Liquibase, che la prova simula soltanto, sono confermati
dall'apply: i ventuno changeSet e i diciassette messaggi ci sono su tutti e due i database.

**Guide** (`scripts/guide_coinvolte.py` sugli oggetti toccati): `uso-di-obsoleto`, `architettura-permessi-e-autorizzazioni`
§7.5, `automazione-db` §4.2, `gestione-ddt` e le tre note di dominio di `magazzino` aggiornate;
`storicizzazione-tabelle` coerente. Diciotto pagine `manual/` aggiornate e due nuove: `fn_check_magazzino_ritirabile` e
`fn_magazzino_documenti_aperti`.

**La verifica del giro 4** (`/verifica-db`, sessione nuova, 2026-12-11). Un difetto, corretto prima dell'apply:

* **`-52`, il pannello proponeva anche `meta` delle causali.** Q11 e Q22 dicono «solo descrizione e ordine». `meta` è una
  colonna **libera** del primo impianto: scriverla non personalizza la riga, e la ricarica del CSV la rimette com'era senza
  un avviso. È la perdita di G4-e. Provato con una ricarica simulata su una riga personalizzata: descrizione e ordine
  restano, `meta` torna quella del CSV. Ora la funzione toglie anche le colonne libere, lette da
  `dbops.fn_seed_primo_impianto_argomenti`; il test 8, che si aspettava `meta`, è corretto con le pagine.

Allineati anche: il ramo del reso in `-44`, che guardava solo il ritiro e non `attivo`; il COMMENT di `-39` e la sua
pagina, che per la bolla in arrivo parlavano di matrici dove conta l'ordine dello stato; la data di tre pagine di `config`.

Riprovati in `ROLLBACK` sullo scratch, coi CSV e le automazioni simulati: il lotto intero e i sette pgTAP del giro. Gli
unici rossi sono i casi 6 e 9 di `test-lotto-dell-azienda-v1`, che chiedono la RLS e qui girano da owner: verdi dopo
l'apply (Tid, 2026-12-11). Contate sul catalogo: 18 tabelle con `obsoleto_dal` in 7 schemi, 38 guard generici, le 16
causali tutte iscritte nel registro del primo impianto.

**Decisa da Tid il 2026-12-11: Q25 (c)**, la check unica dell'annullo del reso, dentro il giro 5.

**Q25 — Il pulsante «Annulla» di un reso confermato, quando il suo magazzino è ritirato?** Oggi resta acceso
(`script.fn_available_actions_reso` guarda solo gli accrediti) e il rifiuto arriva dalla primitiva,
`E_MAG_MAGAZZINO_RITIRATO`. `linee-guida-sql` §12 chiede che pulsante e guard leggano la stessa check. (a) Il pulsante si
spegne col suo motivo: un changeSet e una `reason_key` nuovi. (b) Resta così, e il messaggio dice il rimedio.
~~Raccomandazione: (a), in un giro suo: non ferma l'apply.~~

⚠️ **Riletta il 2026-12-11, prima della risposta di Tid: la domanda è più larga, e la (a) direbbe il rimedio sbagliato.**

* **Il ritiro non è il motivo vero.** Un magazzino ritirato ha saldo zero in ogni posizione, e lo storno del reso è
  un'uscita che non può andare sotto zero (`STORNO_NEG`, `consente_stock_negativo` falso). Tolta la data, come dice il
  messaggio, l'annullo è rifiutato lo stesso, con `E_MAG_GIACENZA_INSUFFICIENTE`: la merce di quel reso è già uscita.
* **Succede uguale su un magazzino in uso**, quando la merce rientrata è ripartita: pulsante acceso, rifiuto al clic.
* **Altri due rifiuti non arrivano al pulsante**: il reso già ri-spedito (`E_RESO_ANNULLO_CON_RICONSEGNE`) e
  l'inventario registrato in giornata (`E_MAG_REGISTRO_CHIUSO`). Oggi il pulsante legge solo gli accrediti, con una
  copia dell'`EXISTS` del verbo.
* Al reso manca la check che hanno preventivo, offerta, ordine, commessa e lotto: `script.fn_check_<documento>_annullabile`.

⚠️ *Corretto il 2026-12-11 (§16.2)*: il motivo «registro chiuso» non può capitare, e non entra nella check.

**(c)** Nasce `script.fn_check_reso_annullabile`, letta dal verbo `vendite.fn_annulla_reso` e dal pulsante: ri-spedito,
accreditato, merce non più in magazzino, registro chiuso. La merce si guarda sui **movimenti** del reso, sommati per
posizione, e non sul magazzino di testata: un reso senza carichi si annulla anche se il magazzino è ritirato. Il ritiro
non è un motivo a sé: lo copre la merce non più in magazzino, che va detta per prima. La primitiva resta l'ultima difesa.
Il permesso e lo stato restano dove sono. Ricadute: una o più `reason_key` nuove per il FE, e il passo 11.10 di
`collaudo-in-app-magazzino`, che oggi si aspetta il rifiuto al clic.

⚠️ **Superata dalla (c).** Il ramo DB aveva registrato «Q25 (a), in un giro suo» (commit `bab8f425c`, 10:21); la (c) è
successiva (`326aa92e9`, 11:20) e il merge ha tenuto tutte e due le righe. Vale la (c), non sviluppata: aspetta il via al
giro 5. Gli appunti qui sotto restano utili: portano alla stessa check.

Da sapere prima di cominciare (lettura dei changeSet del 2026-12-11, niente è scritto né provato):

* `script.fn_check_reso_merce` dà già i motivi di magazzino, ma il pulsante li usa solo per «Conferma». Non si riusa
  com'è per «Annulla»: i suoi motivi riguardano il rientro della merce, non lo storno. Serve una check dell'annullo, letta
  sia dal pulsante sia da `vendite.fn_annulla_reso`.
* Vale anche per l'**ubicazione** ritirata: la primitiva rifiuta lo storno in tutti e due i casi.
* Si guardano i movimenti che il reso ha a registro, non la testata: un reso senza carichi non ha niente da stornare, e
  si annulla anche se il magazzino è ritirato.
* Le chiavi `magazzino.riga.blocco.magazzino_ritirato` e `magazzino.riga.blocco.ubicazione_ritirata` esistono già
  (§15.6): si valuta se bastano, prima di aggiungerne una.
* **Da censire nello stesso giro:** il verbo rifiuta anche il reso con merce già riconsegnata
  (`E_RESO_ANNULLO_CON_RICONSEGNE`), e il pulsante non lo dice. È lo stesso difetto. Da guardare anche l'annullo della
  bolla, che storna con la stessa funzione.

### 15.6 Richiesta al team BE/FE

Si può cominciare: l'apply e la rigenerazione della doc sono del 2026-12-11. L'elenco viene da una ricerca in sola lettura nel codice del 2026-12-10.

**Da cambiare, backend:**

| Dove | Che cosa |
| --- | --- |
| `error_policies_generated.py` | Rigenerare: diciassette codici nuovi. Tre sono `DATO_ERRATO` (`E_MAG_RITIRO_DATA_FUTURA`, `E_MAG_RITIRO_PRIMA_DI_UN_MOVIMENTO`, `E_PANNELLO_RIGHE_NUOVE_NON_AMMESSE`), gli altri `CONFLITTO_STATO` |
| `anagrafiche_magazzino_repository.py` | Le proiezioni di magazzini e ubicazioni non portano `obsoleto_dal`; `ubicazioni_count` conta per solo `attivo` |
| `magazzino_repository.py`, `lookup_ubicazioni` | Filtra per solo `attivo`: proporrebbe ubicazioni ritirate, che il DB rifiuta |
| `magazzino_repository.py`, `get_magazzino` | «Attivo» non basta più a dire «usabile»: decidere, chiamante per chiamante, se il ritirato va escluso o solo letto |
| `anagrafiche_magazzino_service.py`, `_UNIQUE_CONSTRAINTS` | `uq_magazzini_codice` è ora per azienda: la frase dice «in questa azienda» |
| `tabelle_gestibili_repository.py` | Leggere `ammette_righe_nuove` e passarla al pannello |
| `docs/it/backend/magazzino/manual/api_anagrafiche_magazzino.md` | La regola del codice (ora `E_CAMPO_NON_AMMESSO`, non più `E_CODICE_NON_MODIFICABILE`), lo spegnimento (ora `E_ATTIVO_BLOCK_SI_RITIRA`), l'unicità, il ritiro |

**Da cambiare, frontend:**

| Dove | Che cosa |
| --- | --- |
| `MagazzinoDrawer.vue`, `UbicazioneDrawer.vue` | Il campo «Ritirato dal» (`obsoleto_dal`), che si può svuotare per rimettere in uso. Nel magazzino `codice` in modifica è in sola lettura |
| `MagazzinoDocumentoSelect.vue`, `ApriDocumentoInternoDialog.vue` | Scelta per il nuovo: `includi-obsoleti` a `false`, tenendo la voce corrente. I filtri delle liste restano con tutti |
| `MagazziniSearchTable.vue` | In modalità «tutti» due aziende possono avere lo stesso codice: mostrare la colonna dell'azienda, e quella del ritiro |
| `ConfigTablePanel.vue` | Senza `ammette_righe_nuove` niente «Nuovo». Le colonne scrivibili le dice già il DB |
| `it.json`, `en.json` | Esce `is_installazione_asset`; entrano le otto chiavi qui sotto |

| `reason_key` | Testo proposto |
| --- | --- |
| `magazzino.ritiro.blocco.data_futura` | La data di ritiro non può essere nel futuro |
| `magazzino.ritiro.blocco.prima_di_un_movimento` | Dopo quella data risulta ancora un movimento |
| `magazzino.ritiro.blocco.con_giacenza` | C'è ancora merce |
| `magazzino.ritiro.blocco.con_blocchi` | Ci sono blocchi di merce aperti |
| `magazzino.ritiro.blocco.con_documenti_aperti` | Ci sono documenti che possono ancora muovere merce |
| `magazzino.ritiro.blocco.con_ubicazioni_in_uso` | Contiene ubicazioni ancora in uso |
| `magazzino.riga.blocco.magazzino_ritirato` | Il magazzino è ritirato |
| `magazzino.riga.blocco.ubicazione_ritirata` | L'ubicazione è ritirata |

⚠️ `check-i18n-keys` è **rosso** dal 2026-12-11, finché le otto chiavi non ci sono: vanno scritte prima del merge.

**Da censire:** chi cerca un magazzino per solo codice o un seriale per sola matricola. La ricerca nel codice non ne ha
trovati, ma file importati e integrazioni non si vedono da lì.

**Non cambia:** nessuna firma, nessun campo tolto dalle risposte di magazzino. Lotti e seriali non hanno il ritiro (Q19):
`lookup_lotti` e `lookup_assets` restano come sono.

### 15.7 Che cosa ha fatto il team BE/FE, e che cosa chiede — 2026-12-11

Tutte le righe del §15.6 sono fatte. Il giro non era solo un'aggiunta: con il giro 4 applicato, **ogni modifica** di un
magazzino o di un'ubicazione rispondeva 500, perché il backend leggeva ancora `codice` e non `obsoleto_dal` (provato sul
DB vero: 7 test rossi su 11 in `test_anagrafiche_magazzino_db`, ora verdi).

**Scelte del giro:**

* Le righe di magazzini e ubicazioni portano `obsoleto_dal` e `ritirato`, calcolato da `script.fn_e_obsoleto`: il FE non
  confronta date. `ubicazioni_count` conta quelle in uso, cioè attive e non ritirate.
* `get_magazzino` ha un solo chiamante, la creazione di un documento interno: esclude il ritirato, e la frase lo dice.
* `codice` non è più fra le chiavi della modifica: il backend risponde 400 prima del verbo.
* Il calendario del ritiro si ferma a oggi; la regola resta del DB.
* La tendina del padre, nell'ubicazione, tiene la voce corrente: un'ubicazione ritirata sta di solito in una ritirata, e
  il campo sarebbe apparso vuoto.

**Trovati in più, non nell'elenco del §15.6:**

* Il lookup specializzato `magazzino.magazzini` era dichiarato senza ritiro (`dbops_repository.py`, `has_obsoleto`):
  `includi-obsoleti=false` non avrebbe filtrato niente, senza un errore. Corretto.
* Due test creavano causali di magazzino dal pannello, che il giro 4 vieta: `test_pannello_verbo_db` crea ora su
  `config.aspetti_beni` e prova il rifiuto sulle causali; `test_attivo_fk_senza_suffisso_db` usa la coppia
  `config.iva.id_iva_split`.

**Censimento:** nessun punto del backend cerca un magazzino per solo codice o un seriale per sola matricola.

**Richiesta alla sessione DB, le liste a catalogo:**

| Dove | Che cosa |
| --- | --- |
| `ui.lista_colonna`, lista 80 (`magazzino.magazzini`) e 81 (`magazzino.ubicazioni`), e i loro preset | La colonna `obsoleto_dal`, sul modello della riga 1169 degli emittenti (`date`, `date_short`, `vuoto_ordinato_come_massimo` vero). Chiavi i18n già presenti: `magazzino.magazzini.col_obsoleto_dal`, `magazzino.ubicazioni.col_obsoleto_dal` |
| Riga 901, `ubicazioni_count` | L'etichetta estesa dice «Le ubicazioni attive del magazzino»: ora sono quelle in uso |

Se la colonna nasce ordinabile, nello stesso giro il BE aggiunge `obsoleto_dal` a `MAGAZZINI_SORT_COLUMNS` e
`UBICAZIONI_SORT_COLUMNS`: prima non può, `test_liste_configurabili_seed` rifiuta una chiave senza colonna, e dopo
rifiuta la colonna senza chiave. Fino ad allora il ritirato si riconosce dal tag accanto ad «Attivo». La colonna
dell'azienda c'era già ed è visibile di partenza.

**Trovato scrivendo il copione a video, e corretto** (2026-12-11): nel pannello l'elenco delle causali mostrava la sola
Descrizione. `ConfigTablePanel` decide le colonne Codice, Codice Interno e Stato dal metadata, che portava le sole colonne
scrivibili. Ora `ConfigMetadataRepository.get_table_columns` porta anche le colonne d'identità, ognuna con `scrivibile`, e
`GenericConfigDrawer` le mostra spente e non le manda. Verdi i vitest dei due componenti e i test del pannello sul DB vero.
Resta la conferma a video: R5.2 e R5.3 del [copione](../../work-in-progress/collaudo-in-app-magazzino.md), le cui Parti I e II sono ora
riallineate ai giri 1-4.

**Prove:** i test di `apps.magazzino` (anche sul DB vero) e quelli di `core` toccati, i vitest di `src/magazzino`, i
cancelli `guard:*`, `check_i18n_keys`, `genera_error_policies --check` e la baseline mypy sono verdi. Non fatte: la
prova a video e la suite intera.

**Guide verificate** (`/verifica`, 2026-12-11): `uso-di-obsoleto` (*Il caso del posto vuoto*), `_dominio-magazzino` e
`_verbi-di-scrittura` **coerenti**; `api_config_tables`, `api_magazzino` e `api_anagrafiche_magazzino` aggiornati nel
giro. La verifica non ha trovato difetti di comportamento in questa parte; ha aggiunto gli spec del ritiro nel drawer
del magazzino e di «Nuovo» nel pannello di configurazione. I campi «Attivo» e «Ritirato dal», scritti uguali nei drawer di
magazzino, ubicazione ed emittente, sono il building block `AttivoRitiroCampi` (regola del 2, ok Tid).

## 16. Analisi critica prima del giro 5 — 2026-12-11

Letta sui corpi, sui trigger e sui vincoli del catalogo dello scratch, allineato al giro 4. Le righe con «provato» hanno un
caso costruito sullo scratch, in `ROLLBACK`; le altre sono lette.

**Guide** (`scripts/guide_coinvolte.py`, 18 oggetti; delle tre guide sono viste le righe che citano il magazzino, non le
guide intere):

| Guida o nota | Esito |
| --- | --- |
| `_documenti-interni`, `_verbi-di-scrittura`, `_dominio-magazzino` | **indietro per costruzione**: dichiarano già ciò che manca (provenienza, partenza e arrivo fermi solo per il verbo; il trasferimento senza strada dall'applicazione; lo spostamento fra scaffali). Si aggiornano nel giro |
| `architettura-permessi-e-autorizzazioni` §7.4 | **coerente**: con S-C7 la porta delle righe resta la stessa, per una famiglia sola |
| `uso-di-obsoleto`, `storicizzazione-tabelle` | **coerenti** |
| `gestione-ddt` (il reso), `modello-documento-di-vendita` §11 | **indietro**: non dicevano quando un reso confermato non si annulla. Aggiunte dalla verifica (§16.7) |
| `automazione-db` (i lucchetti di colonna), `Messaggi-di-Errore-e-Generazione-Log` (il primo motivo) | **coerenti** (verifica, §16.7) |

`fn_annulla_reso` e le capability non sono citate da nessuna guida: quelle dei documenti interni spettano alla guida del
magazzino (§5.1), il reso al modello del documento di vendita.

### 16.1 Che cosa la lettura trova

| # | Fatto | Conseguenza |
| --- | --- | --- |
| G5-a | Due residui assegnati al giro 5 non erano nell'elenco del §9: **S-C11** (§14.4) e **S-B13** (§13.1) | Rientrano |
| G5-b | S-C11, provato: giacenza 10, una rettifica di −20 e un trasferimento di 50 hanno «Registra» acceso, e la registrazione risponde `E_MAG_GIACENZA_INSUFFICIENTE` | La check chiede anche la merce. **Non basta la somma per posizione**: la primitiva scrive riga per riga, quindi +5 e poi −5 passa, −5 e poi +5 no. La check segue l'ordine delle righe |
| G5-c | S-B13, provato: tutta la merce bloccata, 4 pezzi da uno scaffale all'altro dello stesso magazzino danno `E_MAG_MERCE_BLOCCATA`, col pulsante acceso | Il blocco sta sull'articolo nel magazzino, e da lì la merce non esce: lo spostamento non guarda i blocchi. La primitiva non sa dove va la merce, quindi glielo dice il posting, con un parametro nuovo (cambia la firma) |
| G5-d | S-C3, provato: una riga in bozza accetta lo scaffale di un altro magazzino, e anche quello di un'altra azienda | → **Q26** |
| G5-e | S-C2, provato: partenza e arrivo di un trasferimento si scambiano con un `UPDATE` in tabella | Lucchetti di colonna, come deciso |
| G5-f | Q8 (a) non è solo l'involucro: il backend chiede a ogni famiglia anche le due liste a catalogo, e in `ui` ci sono quelle di inventario e rettifica, non quelle del trasferimento | Il giro semina `magazzino.trasferimenti` e `magazzino.trasferimento_righe`: definizione, colonne, preset |

### 16.2 Che cosa corregge

* **S-C8 cade, tutta.** `fn_documento_interno_blocca`, `fn_documento_interno_famiglia` e i quattro `fn_crea_*` sono
  INVOKER, e `linee-guida-sql` §11.8 (Tid, 2026-11-29) lascia le INVOKER a `PUBLIC`: girano coi permessi di chi chiama, e
  l'app su quelle tabelle ha solo `SELECT`. È lo stesso motivo per cui era già caduta la revoca sulla check (§13.1, D-1).
  Per `fn_documento_interno_famiglia` la revoca avrebbe anche **rotto** la capability, che la legge da INVOKER.
* **Q25 (c), il motivo «registro chiuso» esce.** Lo storno è datato adesso, e un inventario si registra solo a giorno
  finito (Q18): un annullo non incontra mai una chiusura. Restano ri-spedito, accreditato, merce non più in magazzino.
  La merce si somma per posizione, e qui la somma basta: lo storno di un reso è fatto di sole uscite.
* **Q25, l'annullo della bolla non ha lo stesso difetto** (letto, non provato): una bolla emessa ferma il ritiro del suo
  magazzino, e il suo storno è un'entrata, che non chiede disponibilità.
* **S-C9, il verso.** `RESTRICT` sulle due che hanno `CASCADE`, non il contrario: con S-C2 la provenienza è ferma, e una FK
  che promette di riscriverla contraddice il lucchetto. `magazzino_id`, fermo allo stesso modo, è già `RESTRICT`.

### 16.3 La decisione

**Q26 — Lo scaffale di una riga si giudica quando si scrive, o alla registrazione?** Oggi solo alla registrazione, ed è una
scelta scritta (S-C3). (a) Alla scrittura si rifiuta solo lo scaffale di **un'altra azienda**, come già per lotto e seriale;
quello di un altro magazzino aspetta la registrazione. (b) Alla scrittura lo scaffale deve essere **del magazzino della
testata**: partenza e arrivo, ognuno col suo, nel trasferimento. Copre anche l'altra azienda.
**Decisa da Tid il 2026-12-12: (b)**, come raccomandato. Il magazzino della testata e quello dello scaffale non cambiano mai (il primo con S-C2): una riga
sbagliata alla nascita non può diventare giusta, e aspettare sposta solo l'errore. Ciò che può ancora cambiare, cioè se il
magazzino usa gli scaffali e se l'articolo vuole lotto o seriale, resta alla registrazione. **Cambia in parte** la scelta di
S-C3. Il codice c'è già (`E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO`); uno scaffale fuori dal perimetro si nomina col solo id.

### 16.4 Il contenuto del giro

1. **Identità ferme** (S-C2), con le righe in `automation_lock_columns`. Partenza e arrivo del
   trasferimento col codice che c'è (`E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE`, la frase si allarga al trasferimento); le
   quattro colonne della provenienza sulle tre famiglie, con un codice nuovo. Le due FK a `RESTRICT` (S-C9).
2. **Le righe**: il guard dello scaffale sulle tre tabelle (Q26); la porta a documento confermato resta al solo inventario
   (S-C7), che è l'unico a scrivere righe registrando.
3. **La primitiva** e `fn_posta_trasferimento` (S-B13). Firma nuova: `DROP` + `CREATE`, con la revoca nello stesso changeSet.
4. **La check dei documenti interni** (S-C11, S-B13): la merce di rettifica e trasferimento nell'ordine delle righe, coi
   blocchi dove la primitiva li guarda, e il seriale in entrata già presente altrove.
5. **Il trasferimento verso l'applicazione** (Q8): `script.fn_available_actions_trasferimento` e le due liste.
6. **Il reso** (Q25): `script.fn_check_reso_annullabile`, letta da `vendite.fn_annulla_reso` e dalla capability. I due
   `EXISTS` del verbo e quello della capability si ritirano nello stesso giro.
7. **Le liste, nello stesso CSV**: `obsoleto_dal` su 80 e 81 e l'etichetta di 901 (§15.7); la descrizione delle colonne 800 e
   813, «A sistema» alla chiusura del giorno (§14.5). ⚠️ La colonna ordinabile vuole la chiave nel backend nello stesso
   rilascio: si coordina il merge.
8. **pgTAP** coi casi costruiti: i cinque del §16.1; rettifica +5/−5 nei due ordini; P1, il trasferimento fra due aziende;
   l'annullo di un reso con la merce ripartita, anche a magazzino ritirato, e quello di un reso senza carichi. Pagine, note
   di dominio, richiesta al BE/FE.

**Garanzie ritirate:** nessuna. Il giro aggiunge vincoli; S-B13 toglie un rifiuto, e nessun lettore contava su quello.

**Ricadute BE/FE** (scritte al §16.6): la famiglia del trasferimento (voce in `famiglie.py`, drawer, liste, i18n);
`reason_key` nuove per la merce che manca a un documento interno e per i due motivi dell'annullo del reso (ri-spedito,
merce ripartita); i codici rigenerati; i passi di `collaudo-in-app-magazzino` che si aspettano il rifiuto al clic.

**Range:** `20261211-11 … -26`, dato da Tid col via il 2026-12-12. Stima: sedici changeSet.

### 16.5 Che cosa è scritto, come è provato, che cosa resta — 2026-12-12

**Scritto**: dieci changeSet, `20261211-11 … -20` (`-21 … -26` restano liberi), non applicati.

| ChangeSet | Che cosa |
| --- | --- |
| `-11` | Le FK della provenienza di rettifiche e trasferimenti a `ON UPDATE RESTRICT` (S-C9) |
| `-12` | Il guard delle righe: l'impostazione di registrazione diventa facoltativa, e rettifiche e trasferimenti si rimontano senza (S-C7) |
| `-13` | `magazzino.trgfn_documento_interno_righe_guard_ubicazione`, `SECURITY DEFINER`, sulle tre tabelle di righe (Q26 (b)) |
| `-14` | `magazzino.fn_scrivi_movimento`: il parametro `p_magazzino_arrivo_id` (ultimo, `DROP` + `CREATE` con la revoca); lo spostamento nello stesso magazzino non guarda i blocchi (S-B13) |
| `-15` | `magazzino.fn_posta_trasferimento` passa l'arrivo alla primitiva |
| `-16` | `script.fn_check_documento_interno_registrabile`: la merce di rettifica e trasferimento, movimento per movimento (S-C11) |
| `-17` | `script.fn_available_actions_trasferimento` (Q8 (a)) |
| `-18` | `script.fn_check_reso_annullabile` (Q25 (c)) |
| `-19` | `vendite.fn_annulla_reso` solleva il primo motivo della check: i suoi due `EXISTS` si ritirano |
| `-20` | `script.fn_available_actions_reso` spegne «Annulla» dalla check: il suo `EXISTS` si ritira |

**CSV**: due codici nuovi (`E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE`, `E_RESO_ANNULLO_MERCE_USCITA`, messaggi 1661 e 1662),
la frase di `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` allargata al trasferimento (messaggio 1114); quattordici lucchetti di
colonna (partenza e arrivo del trasferimento; le quattro colonne della provenienza sulle tre famiglie); nelle liste, la
118 `magazzino.trasferimenti` e la 119 `magazzino.trasferimento_righe` con colonne 1211 … 1228 e preset 118 e 119, la
colonna `obsoleto_dal` sulle 80 e 81 (1229, 1230, ordinabili, sul modello della 1169), l'etichetta estesa della 901,
etichetta e descrizione delle 800 e 813 («A sistema a quella data», alla chiusura del giorno dell'inventario).

**pgTAP**: tre file nuovi (⚠️ i conti di questo paragrafo sono quelli della scrittura: dopo la verifica il primo file ha
25 test come app e cinque sono nel file owner, §16.7). `magazzino/test-documenti-interni-merce-e-identita-v1` (30 test): la merce detta prima del
clic, l'ordine delle righe nei due versi, il seriale, i blocchi fra scaffali e fra magazzini, lo scaffale del magazzino
del documento, le identità ferme, le FK, la porta delle righe. `vendite/test-check-reso-annullabile-v1` (16 test): la
merce ripartita vista dalla check, dal pulsante e dal verbo; la merce che torna; il magazzino ritirato, col reso coi
carichi e con quello senza. Adeguato `script/test-rubinetto-primo-motivo-v1`: da 71 a 72 funzioni sull'helper.

**Provato** con `prova_changeset.py`, sullo scratch, in `ROLLBACK`, coi mirror e il giro dei lucchetti simulati:

* i due file nuovi verdi (30/30, 16/16); senza il lotto si fermano, perché gli oggetti non ci sono;
* verdi e invariati, prima e dopo: `test-fn-posta-trasferimento`, `test-documenti-interni-guard`,
  `test-verbi-documenti-interni`, `test-capability-documenti-interni`, `test-fn-scrivi-movimento-controlli`,
  `test-reso-carico`, `test-reso-carico-kit-seriali`, `test-identita-magazzino-lotto-seriale`, `test-resi-motore`,
  `test-annulla-reso-gate-accredito`, `test-immutabilita-parla-per-prima` (e giro 4a), `test-definer-senza-public`,
  `test-rubinetto-primo-motivo` (dopo l'adeguamento); i quattordici pgTAP di `ui` sulle liste, con le righe dei CSV
  simulate. I rossi che restano (`test-porta-ledger` 4, `test-ui-catalogo-liste` 8 e altri tre in `ui`) sono gli
  stessi senza il lotto: casi che chiedono il runner app, e due liste `tst.*` lasciate sullo scratch;
* le ACL: la primitiva nuova resta del solo proprietario, i verbi tengono il `GRANT` all'app, le INVOKER nuove sono di
  `PUBLIC` come le gemelle;
* `plpgsql_check` sulle nove funzioni toccate: nessun errore. Gli avvisi «STABLE che chiama una VOLATILE» sono i due
  guard di chiamata, come nelle gemelle già vive.

**La concorrenza, due sessioni.** Su una copia dello scratch in un cluster PostgreSQL 19 usa-e-getta, col lotto
applicato, poi cancellato. La prima sessione tiene la transazione aperta 1,5 secondi, la seconda parte dopo 0,4.

| Prima sessione | Seconda sessione | Esito della seconda |
| --- | --- | --- |
| rettifica di −10, tutta la merce di U1 | trasferimento di 4 da U1 a un altro magazzino | aspetta, poi `E_MAG_GIACENZA_INSUFFICIENTE` (disponibili 0); U1 finisce a 0 |
| blocco su tutti i 10 | spostamento di 4 da U1 a U2, stesso magazzino | non aspetta, passa; il blocco resta aperto |
| blocco su tutti i 10 | trasferimento di 4 verso un altro magazzino | non aspetta, passa |
| rettifica di −7 sugli 8 | annullo del reso che ne ha portati 2 | aspetta, poi `E_MAG_GIACENZA_INSUFFICIENTE` (disponibili 1); il reso resta confermato |
| annullo del reso (−2 sugli 8) | rettifica di −7 | aspetta, poi `E_MAG_GIACENZA_INSUFFICIENTE` (disponibili 6) |

Nelle gare la check legge prima che l'altra transazione chiuda, e la rete è la primitiva, dentro i lucchetti: per
questo il codice è il suo, non quello della check. La terza riga non è un difetto: un blocco **non guarda la
disponibilità** e non prende i lucchetti, quindi l'esito è quello dell'ordine «trasferimento, poi blocco», che è
ammesso (un blocco può superare la giacenza: pagina di `fn_apri_blocco`).

**Pagine**: le tre note di dominio (`_documenti-interni`, `_verbi-di-scrittura`, `_dominio-magazzino`, che erano
indietro per costruzione), tredici pagine `manual/` aggiornate e tre nuove (il guard dello scaffale, l'involucro del
trasferimento, la check del reso); il passo R4.10 del collaudo. Le guide `uso-di-obsoleto` e
`storicizzazione-tabelle` restano **coerenti**.

**Scostamenti dal §16.4, e perché:**

* **P1** (il trasferimento fra due aziende) risponde «magazzino non trovato» e non
  `E_MAG_TRASFERIMENTO_EMITTENTI_DIVERSI`: il verbo mette tutti e due i magazzini nel perimetro di chi scrive, prima del
  guard. È voluto (un arrivo fuori perimetro vale come una partenza fuori perimetro); il guard resta per chi scrive da
  proprietario. Il test 30 fissa la risposta del verbo.
* **Lo scaffale nella frase**: col codice se è della stessa azienda del magazzino, col solo id se è di un'altra. Il
  guard legge da proprietario, quindi «fuori perimetro» del §16.3 vuol dire «di un'altra azienda».

**Che cosa resta:**

* ⚠️ **Un seriale in un magazzino che l'operatore non vede.** La check dei documenti interni è INVOKER sotto la
  sicurezza di riga, come la disponibilità: un seriale dentro un magazzino di un'altra azienda non si vede, e
  «Registra» resta acceso. La registrazione lo vede e rifiuta col codice della primitiva.
* **La suite pgTAP intera** e l'apply: a Tid. `/verifica-db` in una sessione nuova.

### 16.6 Richiesta al team BE/FE — giro 5

Il lato DB del giro è scritto e non applicato. Chi cambia per primo: il **DB**, poi il BE/FE; tranne la riga 2, che va
nello **stesso rilascio**.

| # | Dove | Che cosa |
| --- | --- | --- |
| 1 | `backend/apps/magazzino/db/famiglie.py` e ciò che legge la famiglia; FE: il drawer, le liste, i locales | **La famiglia del trasferimento**, come inventario e rettifica. Capability `script.fn_available_actions_trasferimento(id)`; verbi `magazzino.fn_aggiungi_trasferimento`, `fn_aggiungi_riga_trasferimento`, i comuni (`fn_modifica_documento_interno`, `fn_cambia_stato_documento_interno`, `fn_elimina_documento_interno`, `fn_modifica_riga_documento_interno`, `fn_togli_riga_documento_interno`) e `fn_posta_trasferimento`. Le liste 118 `magazzino.trasferimenti` (campi `data`, `stato`, `magazzino_from_codice`, `magazzino_to_codice`, `righe_count`, `data_insert`, `user_insert`, `id`) e 119 `magazzino.trasferimento_righe` (`articolo_codice`, `articolo_descrizione`, `qta`, `ubicazione_da_codice`, `ubicazione_a_codice`, `lotto_codice`, `asset_seriale`, `id`): la proiezione le porta, la whitelist d'ordinamento le ordina tutte, e le due liste entrano nel registro di `test_liste_configurabili_seed` quando il FE le monta. Chiavi i18n nuove: `magazzino.trasferimenti.col_{data, stato, magazzino_from_codice, magazzino_to_codice, righe_count, data_insert, user_insert, id}` e `magazzino.righe.col_{qta, ubicazione_da_codice, ubicazione_a_codice}` |
| 2 | `backend/apps/magazzino/db/anagrafiche_magazzino_repository.py` | `obsoleto_dal` in `MAGAZZINI_SORT_COLUMNS` e `UBICAZIONI_SORT_COLUMNS`: le colonne 1229 e 1230 nascono ordinabili, e senza la chiave `test_liste_configurabili_seed` è rosso. Le chiavi i18n ci sono già |
| 3 | I locales del FE | Le `reason_key` nuove: `magazzino.documenti_interni.registra_reason.{merce_non_disponibile, seriale_fuori_posto}` e `vendite.reso.annulla_reason.{rispedito, merce_uscita}` (`con_accrediti` c'è). «Registra» di rettifica e trasferimento si spegne ora quando la merce manca, coi `valori` della primitiva in `can_registra_reason_valori`; «Annulla» del reso porta l'array intero in `reasons`, coi `valori` in quello della merce |
| 4 | I codici generati | Rigenerare: `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE`, `E_RESO_ANNULLO_MERCE_USCITA` |
| 5 | Il form delle righe | `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` arriva ora alla scrittura della riga, dai verbi di riga, con `campo` nel contesto (`ubicazione_id`, `ubicazione_id_da`, `ubicazione_id_a`): il form accende quel campo |
| 6 | Il collaudo | R4.10 di `collaudo-in-app-magazzino`: «Annulla» spento col motivo, non più rifiutato al clic |
| 7 | `docs/it/backend/vendite/manual/api_resi.md` | L'annullo del reso (§Annullo e §Codici errore) cita solo il reso già ri-spedito: si rifiuta anche con un accredito (`E_RESO_ANNULLO_CON_ACCREDITO`) e con la merce già ripartita (`E_RESO_ANNULLO_MERCE_USCITA`), e il pulsante è spento col motivo, coi `reasons` |
| 8 | I locales del FE | ⚠️ Le undici chiavi della riga 1 servono anche al DB: senza, `check-i18n-keys` rifiuta il commit di `lista_colonna.csv` (§16.7). Il commit del CSV aspetta le chiavi, o va nello stesso giro |

### 16.7 La verifica del giro 5 — 2026-12-12

`/verifica-db` in una sessione nuova, sui dieci changeSet, i CSV, i pgTAP e le pagine. I corpi di `-12 … -20` sono
confrontati col catalogo dello scratch: portano solo le modifiche dichiarate. S-B13 regge sul modello: la disponibilità
conta i blocchi alla grana articolo-magazzino, non per scaffale. Il guard dello scaffale rispetta nome, fase e lunghezza,
legge da `SECURITY DEFINER`, e il suo `UPDATE OF` non ha altri scrittori. Le colonne lucchettate non le riscrive nessuno
dopo la nascita (i verbi di registrazione aggiornano solo lo stato; il lato «in uscita» della provenienza blocca o
cancella). Id dei CSV liberi, nessun numero doppio.

**Corretto prima dell'apply** (Tid ha applicato dopo, i checksum sono quelli dei file):

* `-18`: il vincolo reciproco degli accrediti (C-3, tre posti che si cambiano insieme) stava nel commento della guardia
  del verbo, ritirata: ora è nel motivo 2 della check, dove vive il predicato;
* `-15`: il `COMMENT` di `fn_posta_trasferimento` riscritto al presente, con la merce nella check e i blocchi nello
  stesso magazzino;
* `codici_errore.csv`: `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` nomina il guard nuovo; `E_RESO_ANNULLO_CON_ACCREDITO` dice
  che il predicato sta nella check; `E_RESO_ANNULLO_CON_RICONSEGNE` aveva la descrizione vuota;
* le pagine di `fn_check_accredito_annullabile`, `fn_check_rinuncia_reversibile`, `fn_annulla_accredito_riga_reso`
  rimandano alla check; le guide `gestione-ddt` e `modello-documento-di-vendita` dicono quando un reso confermato non
  si annulla.

**Corretto dopo l'apply, sui rossi del runner** (la prova di `prova_changeset.py` gira da owner e non li vedeva):

* `test-documenti-interni-merce-e-identita-v1`: sei casi scrivevano a mano dove l'app non scrive (`permesso negato`).
  La riga che cambia scaffale passa ora dal verbo `fn_modifica_riga_documento_interno`; la primitiva chiamata a mano,
  l'`UPDATE` di partenza, arrivo e provenienza e la riga in CONFIRM da proprietario sono in un file nuovo,
  `magazzino/test-documenti-interni-identita-owner-v1` (5 test, `pgtap-runner: owner`, forma 3). Il primo file ha 25
  test, e il caso dei lucchetti dal catalogo copre ora anche partenza, arrivo e la provenienza della rettifica;
* `test-check-reso-annullabile-v1`: il magazzino si ritira dal verbo `fn_modifica_magazzino`, col livello `TUTTO`
  sull'area, non con l'`UPDATE` in tabella.

Esito sul runner di dbdev: 25/25, 5/5, 16/16; dopo l'apply Tid riporta i test verdi (2026-12-12). Il controllo chiesto
dalla verifica era sugli undici pgTAP che scrivono a mano righe di documenti interni (`presidi-magazzino-grana`,
`sorgente-registro`, `fn-scrivi-movimento-seriali`, `-disponibilita`, `-valore`, `sorgenti-orfane`,
`registro-lucchetti-e-valore`, `valore-giacenza-divergenza-owner`, `movimenti-attesi-forma`, `movimenti-vincoli`,
`rls-magazzino-perimetro`).

**Resta:**

* il pre-commit `check-i18n-keys` rifiuta `lista_colonna.csv`: undici intestazioni delle liste 118 e 119 senza chiave nei
  locales (§16.6, righe 1 e 8);
* due corpi già applicati, `script.fn_check_rinuncia_reversibile` e `vendite.fn_annulla_accredito_riga_reso`, nei
  commenti chiamano ancora «guardia di `fn_annulla_reso`» il terzo posto del vincolo: è vero per il codice che il verbo
  solleva, e si corregge la prossima volta che quelle funzioni si toccano.

### 16.8 Che cosa ha fatto il team BE/FE — 2026-12-12

Sessione `dev/backend-tid`, sulla richiesta del §16.6. Tutte le righe sono chiuse.

| # | Esito |
| --- | --- |
| 1 | ✅ **La famiglia del trasferimento.** BE: `TRASFERIMENTI` in `famiglie.py`, coi **lati** dichiarati (`Lato(colonna, prefisso)`: un magazzino e un'ubicazione per inventario e rettifica, due per il trasferimento, il primo è la partenza) e `ha_costo`. Ne derivano, senza `if`, le proiezioni (un JOIN per lato), le whitelist d'ordinamento (`documenti_sort_columns(f)`, `righe_sort_columns(f)`), la ricerca, il filtro `magazzino_id` (vale su qualunque lato), la nascita (`create_documento(f, magazzini_id=(…))`, un `bigint` per lato) e il filtro `trasferimento_id` del registro. Le liste 118 e 119 sono in `test_liste_configurabili_seed`, `test_ricerca_full_seed`, `test_lista_proiezione_campo_sorgente` e `test_ricerca_full_db`. FE: `FAMIGLIE.trasferimenti` con gli stessi lati, il dialog con due magazzini, il form con due ubicazioni (ciascuna del magazzino del suo lato), niente costo, l'header del drawer con partenza → arrivo, la rotta, il menu. I deep-link del registro dei movimenti non hanno più i nomi scritti a mano: store, chip e vista li prendono da `FAMIGLIE`. Le undici chiavi i18n ci sono, in it ed en |
| 2 | ✅ `obsoleto_dal` in `MAGAZZINI_SORT_COLUMNS` e `UBICAZIONI_SORT_COLUMNS` |
| 3 | ✅ Le quattro `reason_key`, in it ed en. «Registra» del drawer passa ora dalla sede unica `testoMotivi`, coi `valori` della capability |
| 4 | ✅ Codici rigenerati (solo le due voci del giro); i due codici nuovi hanno il ripiego |
| 5 | ✅ Inventario e rettifica accendevano già `ubicazione_id`; il form del trasferimento accende `ubicazione_id_da` e `ubicazione_id_a` |
| 6 | ✅ R4.10 del collaudo era già aggiornata dalla sessione DB |
| 7 | ✅ `api_resi.md`: l'annullo e i tre codici. Anche `api_magazzino.md` è aggiornata: il trasferimento, i lati, i codici |
| 8 | ✅ Vedi la riga 1: il commit di `lista_colonna.csv` non è più bloccato |

**Come è provato.** BE: 175 test sui moduli toccati, **col DB vero acceso** (`ZEROERP_TEST_DB_E2E=1`): il trasferimento
nasce dal verbo, si ordina su ogni colonna e si cerca su testata e righe. Ruff e mypy puliti. FE: vitest sul dominio
magazzino, su navigazione e icone (527 test), eslint, `check_i18n_keys`.

**Trovato dai test col DB acceso, e corretto:**

* il test che confronta le chiavi lette dal BE con `fn_documento_interno_colonne_ammesse` era rosso sul trasferimento.
  Il DB elenca **l'arrivo** (`magazzino_id_to`) fra le colonne della nascita, e poi il verbo lo toglie (`c_argomenti`);
  la partenza non la elenca. Sono argomenti del verbo, non chiavi di `p_campi`: il test li toglie entrambi. Per la
  sessione DB è una piccola asimmetria da guardare: o tutti e due i lati in lista, o nessuno, come per il magazzino di
  inventario e rettifica;
* il pin degli stati (`test_stati_documento_interno`) guardava due `CHECK`: ora fa un giro su `FAMIGLIE`, e il
  trasferimento è dentro.

**Note per la sessione DB.**

* `registra_reason.merce_non_disponibile` copre due codici con `valori` di forma diversa
  (`E_MAG_GIACENZA_INSUFFICIENTE` quattro, `E_MAG_MERCE_BLOCCATA` cinque): la frase usa solo `{0}` (articolo) e `{1}`
  (magazzino), che sono uguali in tutti e due. Se un giorno servisse la quantità, servono due chiavi;
* l'asimmetria di `magazzino_id_to` qui sopra.

**Guide e note di dominio** (`guide_coinvolte.py` sui file del lavoro): `_documenti-interni` **coerente** (le tre
famiglie, partenza e arrivo, il perimetro della partenza); `_dominio-magazzino` era **indietro**: fra le cose che mancano
c'era ancora «una strada dall'applicazione per il trasferimento interno». La voce è tolta in questo giro. Le guide
`configurazione-liste`, `uso-di-obsoleto` e `storicizzazione-tabelle` citano gli oggetti ma non ne descrivono il
comportamento toccato: **coerenti**.

**Resta a Tid:** la prova a video. Si apre un trasferimento fra due magazzini (uno a ubicazioni), si scrivono due righe,
si conferma e si registra. Il registro dei movimenti si apre filtrato dal documento. Poi lo stesso fra due scaffali
dello stesso magazzino.

### 16.9 Il trasferimento nello stesso magazzino senza ubicazioni — 2026-12-12

Segnalato da Tid durante `/verifica` del lato BE/FE: nel dialog del trasferimento si può scegliere lo stesso magazzino in
partenza e in arrivo. Verificato sul modello, non sui dati.

* **È ammesso per decisione**, e resta: P-4 di `work-done/2026/brief-db-magazzino-lotto-3-scarico-da-ddt.md`
  (2026-09-28) ha tolto `chk_mag_trasferimenti_da_a_distinti` per lo spostamento fra due scaffali dello stesso
  magazzino; la regola che lo sostituisce è il ramo (a) di `script.fn_check_documento_interno_registrabile`: nello
  stesso magazzino ogni riga porta `ubicazione_id_da` e `ubicazione_id_a`, altrimenti
  `E_MAG_TRASFERIMENTO_STESSA_POSIZIONE` alla registrazione.
* **Il buco**: se quel magazzino **non** `usa_ubicazioni`, la riga non può portare un'ubicazione
  (`script.fn_check_riga_magazzino`, regola 8, e il guard di riga), e senza ubicazioni il ramo (a) la rifiuta. Il
  documento è quindi **non registrabile per costruzione**, qualunque riga si scriva; eppure
  `magazzino.fn_aggiungi_trasferimento` lo fa nascere, e l'operatore lo scopre solo al clic su «Registra», dopo aver
  scritto le righe. È lo stesso difetto che il giro 5 ha tolto altrove: la regola detta dopo il lavoro, non prima.
* **Richiesta alla sessione DB**: la nascita (il verbo, o un guard della testata che copre anche le scritture non dal
  verbo) rifiuta partenza = arrivo quando il magazzino non usa le ubicazioni, con un codice nuovo (DATO_ERRATO, campo
  `magazzino_id_to`, il lato che l'operatore sceglie per ultimo) e il suo ripiego. Da guardare insieme: un magazzino che
  passa a `usa_ubicazioni = false` con un trasferimento su sé stesso ancora aperto. `trgfn_magazzini_guard_usa_ubicazioni`
  **non** lo copre: guarda i movimenti e le bolle in viaggio, e dichiara che «le bozze e i blocchi non contano» (COMMENT
  letto il 2026-12-12). Senza un presidio anche lì, la regola rientra dalla porta dell'anagrafica.
* **Lato BE/FE, dopo il DB**: nessun ripiego nell'attesa. Quando il codice c'è: rigenerare i codici, e il dialog
  `ApriDocumentoInternoDialog` accende il campo da `campiErrati` senza altro lavoro (il `campo` del contesto è la colonna
  del lato). Il collaudo del §16.8 aggiunge il caso: stesso magazzino senza ubicazioni → rifiutato all'apertura.

### 16.10 Q27 — Si annulla solo una bozza — 2026-12-12

**Q27 — Da quali stati si annulla un documento interno?** Oggi la matrice comune
(`magazzino.fn_documento_interno_transizioni`) dice `DRAFT → {CONFIRM, CANCEL}`, `CONFIRM → {POSTED, CANCEL, DRAFT}`.
Tid propone, in `/verifica` sul trasferimento, che «Annulla» valga solo in bozza. Le strade: (a) per le tre famiglie,
togliendo `CONFIRM → CANCEL` dalla matrice comune; (b) per il solo trasferimento, con una matrice per famiglia.

**Decisa da Tid il 2026-12-12: (a).** La matrice resta una sola, come vuole il Lotto 2
(`work-done/2026/brief-db-magazzino-lotto-2-motore.md`, «davvero una matrice sola»): questa decisione ne cambia una
riga, non la forma. Da confermato si annulla ancora, in due passi: «Riapri» (`CONFIRM → DRAFT`), poi «Annulla». Nessun
documento resta senza uscita: `CONFIRM` conserva `POSTED` e `DRAFT`.

**Richiesta alla sessione DB** (giro nuovo, numero e range da `prossimo_changeset.py`):

* `magazzino.fn_documento_interno_transizioni`: `CONFIRM → {POSTED, DRAFT}`, col COMMENT. Ne seguono senza altro
  lavoro i suoi due lettori: `magazzino.trgfn_documento_interno_guard_transizione` rifiuta `CONFIRM → CANCEL`
  (`E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA`, codice esistente), e `script.fn_available_actions_documento_interno` non
  propone più «Annulla» su un confermato. Verificare che nessun altro corpo DB porti un documento interno da `CONFIRM`
  a `CANCEL` (job, storni, verbi di provenienza): se c'è, passa da `DRAFT` o la regola ha un'eccezione da dichiarare.
* i pgTAP sulle transizioni e sulla capability, la nota `_documenti-interni` (riga 36: «da confermato si torna in bozza
  o si annulla»), il manual della funzione.

**La metà BE/FE, nello stesso rilascio** (il DB cambia per primo; i lettori sotto sono quelli trovati il 2026-12-12, e
la richiesta al team è di censire anche gli altri che contano su «un confermato si annulla»):

| Dove | Che cosa |
| --- | --- |
| `backend/apps/magazzino/tests/db/test_documento_interno_db.py` (~r. 465-471) | In `CONFIRM` le azioni attese diventano `{"DRAFT"}`, e `CONFIRM → CANCEL` va fra i rifiuti del guard. Diventa rosso all'apply: va nello stesso giro |
| `docs/it/backend/magazzino/manual/api_magazzino.md` (r. 38, §stato) | La matrice: `CANCEL` solo da `DRAFT` |
| `frontend/src/magazzino/vocabolari.js` (r. 30) | Il commento della matrice |
| `docs/it/dev/work-in-progress/collaudo-in-app-magazzino.md` (1.5) | Da confermato: «Riapri» presente, «Annulla» **assente** |

`STATI_RICHIEDIBILI` resta com'è: `CANCEL` si chiede ancora, dalla bozza. Il drawer disegna i pulsanti dalla capability e
non cambia.

### 16.11 La verifica e la prova a video del lato BE/FE — 2026-12-12

* **`/verifica`** sul lato BE/FE del giro 5 (sessione `dev/backend-tid`): nessun difetto di comportamento. Rilanciati
  175 test BE col DB vero (nessuno saltato), 60 vitest del dominio, ruff, eslint, `check_i18n_keys`,
  `check_classi_morte`; gli indici BB rigenerati sono identici. Corretti due commenti rimasti alle due famiglie
  (`types.py`, `DocumentiInterniSearchTable.vue`).
* **La doc delle API** riletta contro il codice e contro la check di registrazione: `api_magazzino.md` era indietro su
  quattro punti, corretti — i `can_registra_reason_valori` della capability; i rifiuti della registrazione di rettifica
  e trasferimento (la merce e il seriale, nell'ordine dei movimenti; le tre domande di riga del trasferimento);
  `E_MAG_UBICAZIONE_DI_ALTRO_MAGAZZINO` alla scrittura della riga, non solo alla registrazione; i codici del
  trasferimento nella tabella. `api_anagrafiche_magazzino.md`: `obsoleto_dal` fra le colonne ordinabili dei magazzini.
  `api_resi.md` coerente.
* **La prova a video del trasferimento** (Tid): passata. Ne sono nate due richieste alla sessione DB, il §16.9 (lo stesso
  magazzino senza ubicazioni) e la Q27 del §16.10 (si annulla solo una bozza).
* Resta aperta, a Tid, la prova a video del giro 4 (§15.7).

### 16.12 La verifica delle due richieste nate dalla prova — 2026-12-12

Sessione DB, sul catalogo dello scratch (`zeroerp_ruoli`), in sola lettura: niente è scritto. Guide
(`guide_coinvolte.py` sui cinque oggetti): `_documenti-interni` **indietro** su Q27 (riga 36) e **coerente** sul
§16.9 (riga 29-31: lo scaffale è del magazzino del suo lato); `_dominio-magazzino` (riga 63, «`usa_ubicazioni` si
cambia solo a registro vuoto») era già incompleta dopo il giro 4, che ha aggiunto la bolla in viaggio, e lo sarà
ancora dopo il §16.9; `storicizzazione-tabelle` e `uso-di-obsoleto` citano `trasferimenti` per altro: **coerenti**.

**Il §16.9 regge sul modello.** Letto sui corpi: `script.fn_check_riga_magazzino`, regola 8, vieta l'ubicazione su un
magazzino che non `usa_ubicazioni`; il ramo (a) di `script.fn_check_documento_interno_registrabile` chiede le due
ubicazioni quando partenza e arrivo coincidono. Le due regole insieme non lasciano nessuna riga registrabile. Da
sapere per il disegno:

* **I due magazzini non cambiano dopo la nascita** (`trg_trasferimenti_a03_lock_columns_upd`,
  `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE`): la regola sulla testata serve solo all'`INSERT`. Un guard `BEFORE INSERT`
  della tabella copre il verbo e le scritture dirette; il verbo resta senza regola propria.
* **Il lucchetto.** Il guard gira coi diritti dell'app, che non può prendere `FOR SHARE` su `magazzini` (lo stesso limite
  del §15.2, S-A8); la `FOR KEY SHARE` della FK non ferma un `UPDATE` di `usa_ubicazioni`. Lo prende il verbo
  (`SECURITY DEFINER`) sulla riga del magazzino prima di scrivere: chi cambia la grana e chi apre il trasferimento si
  aspettano. Da provare con due sessioni.
* **Il presidio dalla porta dell'anagrafica.** Il §15.2 non conta le bozze **perché si correggono**: un trasferimento
  su sé stesso non si corregge (il magazzino è immutabile), si può solo annullare. È lo stesso motivo per cui conta la
  bolla in viaggio: quindi `trgfn_magazzini_guard_usa_ubicazioni` rifiuta il passaggio a `false` con un trasferimento
  aperto (`DRAFT` o `CONFIRM`) da quel magazzino a sé stesso. È un completamento del §15.2, non una revoca: la regola
  «le bozze si correggono» resta, e il COMMENT dice l'eccezione col suo motivo. Il passaggio a `true` non serve: le
  righe si completano con le ubicazioni.

**L'asimmetria di `magazzino_id_to` (nota del §16.8): non è un difetto.** Il COMMENT di
`magazzino.fn_documento_interno_colonne_ammesse` la dichiara: fra le colonne della nascita ci sono quelle che il verbo
riceve come argomenti (il magazzino d'arrivo, e nelle righe l'articolo e la quantità, che i verbi tolgono con
`c_argomenti`), mai il magazzino **della testata**, cioè il perimetro: `magazzino_id` per inventario e rettifica,
`magazzino_id_from` per il trasferimento. Il test BE che li toglie entrambi è corretto. Niente da fare.

**Q27: nessun altro corpo porta un documento interno da `CONFIRM` a `CANCEL`.** Lo stato lo scrivono solo
`fn_cambia_stato_documento_interno` (il verbo) e le tre `fn_posta_*` (solo `POSTED`); nessun job, storno o verbo di
provenienza. Il censimento della richiesta va completato così:

* **Il corpo** di `fn_documento_interno_transizioni` ha ancora i commenti di Lotto 2 («inventari e rettifiche», i
  consumatori `fn_available_actions_inventario / _rettifica`, che non esistono più): il changeSet che lo riscrive li
  corregge, non li lascia al giro 6 (M11). Il COMMENT scrive la matrice per intero e cambia con lei.
* **I pgTAP** da adeguare sono tre, non uno: `test-documenti-interni-guard-v1` (il 3, `CONFIRM → CANCEL` passa: diventa
  un rifiuto); `test-capability-documenti-interni-v1` (l'1, la matrice; il 3, da quattro a tre transizioni ammesse,
  `(0,3,0,9)`; il 5, in `CONFIRM` solo «riapri»). Gli altri annullano da bozza e non cambiano
  (`test-verbi-documenti-interni-v1` 26, `test-ritiro-magazzini-ubicazioni-v1` 6, 34, 41).
* **Le pagine `manual/`**, oltre alla funzione: `inventari` (r. 60-61, «da `DRAFT` o da `CONFIRM` si può annullare»),
  `trgfn_documento_interno_guard_stato_strada` (r. 68, «da `CONFIRM` in poi l'uscita è `CANCEL`»),
  `trgfn_documento_interno_guard_transizione` (r. 69-70), `fn_documento_interno_transizioni` (r. 33). La nota
  `_documenti-interni`, r. 36.

### 16.13 Il giro delle due richieste: scritto e provato — 2026-12-12

Via di Tid il 2026-12-12 («procedi come da consiglio»). Numeri: la coda del range del giro 5 (`20261211-11 … -26`),
`-21 … -23`; `-24 … -26` occupati e poi tolti, non servivano. Niente è applicato.

| changeSet | Che cosa |
| --- | --- |
| `20261211-21` | `magazzino.trgfn_trasferimenti_guard_stesso_magazzino`, montata `trg_trasferimenti_a10_guard_stesso_magazzino_ins_upd` (`BEFORE INSERT OR UPDATE OF magazzino_id_from, magazzino_id_to`): partenza = arrivo in un magazzino senza ubicazioni → `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI`, campo `magazzino_id_to` |
| `20261211-22` | `magazzino.trgfn_magazzini_guard_usa_ubicazioni`: spegnendo le ubicazioni, un trasferimento aperto da quel magazzino a sé stesso → `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI`, campo `usa_ubicazioni`. Lo trova `script.fn_magazzino_documenti_aperti` (il trasferimento compare in partenza e in arrivo), che usa la matrice: Q27 vale anche qui senza altro lavoro |
| `20261211-23` | `magazzino.fn_documento_interno_transizioni`: `CONFIRM → {POSTED, DRAFT}` (Q27), il COMMENT e i commenti del corpo (le tre famiglie, i tre lettori di oggi) |

Con loro: due righe in `codici_errore.csv` e due in `messaggi_errore.csv` (id 1663 e 1664: il massimo era 1662 sul
CSV, sullo scratch e su dbdev).

**Una scelta diversa dal §16.12.** Lì il lucchetto lo prendeva il verbo. Il guard nuovo legge il magazzino con i
diritti del proprietario (`SECURITY DEFINER`, la regola di `linee-guida-trigger` per le righe correlate), quindi può
prendere lui `FOR SHARE`: una sede sola, che copre anche le scritture non dal verbo. `fn_aggiungi_trasferimento` non
cambia. Il lucchetto si prende solo quando partenza e arrivo coincidono.

**Come è provato.** `prova_changeset.py` sullo scratch, in `ROLLBACK`, con i tre changeSet e una simulazione dei due CSV
(generata dal CSV, non prova il caricatore): tutti i pgTAP di `magazzino` (tranne `test-reso-carico-v1`, che non
comincia con `BEGIN`) e sei presidi di `dbops` (codice errore conforme, DEFINER senza PUBLIC, search_path delle
DEFINER, immutabilità che parla per prima, riferimenti morti, corpi senza commenti).

* Nuovo: `test-trasferimento-stesso-magazzino-v1` (16), verde; senza il giro è rosso dal primo caso.
* Adeguati per Q27, con la ragione in testa: `test-documenti-interni-guard-v1` (il 3 si ribalta: `CONFIRM → CANCEL`
  è un rifiuto; la rettifica arriva a `CANCEL` dalla bozza), `test-capability-documenti-interni-v1` (l'1, il 3 da
  quattro a tre transizioni ammesse, il 5 col solo «riapri»). Verdi: 18 e 15.
* Invariati fra senza e con: tutti gli altri. I rossi che restano sono gli stessi senza il giro (test di perimetro
  corsi da owner: `documenti-interni-sola-lettura`, `lotto-dell-azienda`, `porta-ledger`, `ritiro` 1).
  `test-fn-posta-inventario-v1` si interrompe sullo scratch anche senza il giro, nel guard dell'ubicazione delle righe.
  ⚠️ **Corretto il 2026-12-13:** è del giro, cioè del `-13` (Q26 (b)), applicato prima. Il test 13 metteva lo scaffale
  di un altro magazzino sulla riga, e quella riga non nasce più. Il test ora segue la strada che resta: un magazzino a
  ubicazioni senza movimenti, una bozza con un suo scaffale, le ubicazioni spente. Verde 17/17 sul runner. Nello stesso
  giro `test-ritiro-magazzini-ubicazioni-v1` 30 passa a `E_RESO_ANNULLO_MERCE_USCITA` (Q25: il ritiro non è il motivo,
  lo è la merce uscita). Verde 43/43.

**Da provare dopo l'apply:** la concorrenza con due sessioni. Ragionata sui modi di lucchetto (la `FOR SHARE` del
guard e l'`UPDATE` del magazzino si escludono; chi arriva secondo, in `READ COMMITTED`, rilegge e vede l'altro), non
provata: i corpi nuovi non sono sullo scratch fuori dalla transazione di prova. Copione: sessione A apre un
trasferimento da `C` a `C` (magazzino a ubicazioni) e non chiude; sessione B spegne le ubicazioni di `C` e aspetta;
A conferma il `COMMIT`, B riceve `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI`. Poi a rovescio: B spegne e non
chiude, A apre e aspetta, B chiude, A riceve `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI`.

**Pagine.** Nuova `manual/trgfn_trasferimenti_guard_stesso_magazzino`. Aggiornate: `trgfn_magazzini_guard_usa_ubicazioni`,
`trasferimenti`, `magazzini`, `fn_aggiungi_trasferimento`, `fn_documento_interno_transizioni`,
`trgfn_documento_interno_guard_transizione`, `trgfn_documento_interno_guard_stato_strada`, `inventari`,
`script/manual/fn_magazzino_documenti_aperti`; le note `_documenti-interni` (la matrice, il trasferimento su sé stesso)
e `_dominio-magazzino` (il cambio di `usa_ubicazioni`, il ciclo dei documenti interni). Il collaudo: 1.5, 1.10, 4.5
(Q27) e R2.5 … R2.8 nuovi (§16.9), senza rompere il R3, che vuole `RIT-COLL` a ubicazioni.

**Guide** (`guide_coinvolte.py` sui file del giro): `_documenti-interni` e `_dominio-magazzino` erano **indietro**,
aggiornate nel giro. `pgtap-come-si-scrive-un-test` (i builder), `storicizzazione-tabelle`, `uso-di-obsoleto`,
`Messaggi-di-Errore-e-Generazione-Log` e le altre che citano solo `script.fn_log_and_raise_error`: **coerenti**, il giro
non tocca ciò che descrivono.

**Garanzie ritirate:** una, «un documento interno confermato si annulla». Lettori DB censiti (§16.12): il guard e la
capability la leggono dalla matrice e si adeguano da soli; `script.fn_magazzino_documenti_aperti` conta come aperto
`CONFIRM` come prima, perché ha ancora un seguito; nessun altro corpo annulla un documento interno. Il lato
applicativo è nella richiesta qui sotto.

⚠️ *Superato dal §16.15 e dal §16.16:* verifica, apply, doc e pgTAP sono fatti. Restano la prova con due sessioni e la
richiesta al team BE/FE (§16.14).

**Resta:** `/verifica-db` in una sessione nuova; poi l'apply su dbdev e scratch, la doc rigenerata, la suite dei pgTAP
(Tid); la prova con due sessioni; la richiesta al team BE/FE (§16.14).

### 16.14 Richiesta al team BE/FE — il giro del §16.13

Il DB cambia per primo. Le righe 1-3 vengono dal §16.9, le 4-7 dalla Q27 (§16.10), che le aveva già elencate. Oltre ai
file nominati, **censire i lettori che contano su «un documento interno confermato si annulla»** (azioni attese,
menu, testi, test) e su «un trasferimento nasce con partenza e arrivo qualunque».

| # | Dove | Che cosa |
| --- | --- | --- |
| 1 | codici d'errore del BE e FE | Rigenerare: `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI` (DATO_ERRATO, campo `magazzino_id_to`) ed `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI` (CONFLITTO_STATO, campo `usa_ubicazioni`), coi loro ripieghi |
| 2 | `ApriDocumentoInternoDialog` | Il campo dell'arrivo si accende da `campiErrati` sul primo codice; da verificare che non serva altro |
| 3 | il form del magazzino | Il secondo codice arriva sul salvataggio di `usa_ubicazioni`, come `E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO` |
| 4 | `backend/apps/magazzino/tests/db/test_documento_interno_db.py` (~r. 465-471) | In `CONFIRM` le azioni attese diventano `{"DRAFT"}`, e `CONFIRM → CANCEL` va fra i rifiuti del guard. Diventa rosso all'apply |
| 5 | `docs/it/backend/magazzino/manual/api_magazzino.md` (r. 38, §stato) | La matrice: `CANCEL` solo da `DRAFT`. E il rifiuto nuovo della nascita del trasferimento |
| 6 | `frontend/src/magazzino/vocabolari.js` (r. 30) | Il commento della matrice |
| 7 | test BE che creano un trasferimento da un magazzino a sé stesso | Se il magazzino non usa le ubicazioni, ora la nascita è rifiutata: censirli col DB acceso |
| 8 | `backend/apps/core/services/error_messages_fallback.py` (`E_MAG_DOCUMENTO_NON_ELIMINABILE`, `_RIGHE_CONGELATE`, `_TESTATA_CONGELATA`, `_SENZA_RIGHE`, `_TRANSIZIONE_NON_AMMESSA`) | Le frasi di ripiego dicono «un documento confermato si annulla»: da confermato si riporta in bozza, e da lì si annulla o si elimina. Il catalogo (`messaggi_errore.csv`) è corretto nel §16.15; il fallback è scritto a mano e va allineato. Aggiunta dalla verifica del 2026-12-12 |

Il collaudo (1.5, 1.10, 4.5, R2.5 … R2.8) l'ha già aggiornato la sessione DB.

### 16.15 La verifica del giro del §16.13 — 2026-12-12

`/verifica-db` in una sessione nuova, sul lavoro non committato: i tre changeSet del §16.13, i CSV, i tre pgTAP, le
pagine; e, nello stesso working tree, la rinomina di `"uq:codice"` (`20261211-27`, `-28`, dal registro dei residui).
Nessuno è applicato, né sullo scratch né su dbdev (letto il `databasechangelog`).

**Regge.** I corpi riscritti partono dal vivo (doc auto-generata): `trgfn_magazzini_guard_usa_ubicazioni` aggiunge solo
il ramo nuovo, `fn_documento_interno_transizioni` cambia una riga e i commenti. Numeri senza doppi; i due id dei messaggi
(1663, 1664) liberi sul CSV, sullo scratch e su dbdev. Il guard nuovo segue il vicino `20261211-13` (DEFINER, search_path
bloccato, `REVOKE` da `PUBLIC` e `zeroerp_app`) e parla dopo `a09_padri_esistenti` e dopo il guard dell'emittente.
Q27: nessun corpo DB porta un documento interno da `CONFIRM` a `CANCEL` (cercato nei corpi di `magazzino`, `script`,
`dbops`, `vendite`, `acquisti`); i pgTAP che annullano lo fanno dalla bozza. Rinomina: sul catalogo nominano
`uq:codice` solo il COMMENT di `fn_crea_emittente_fiscale` e il corpo di `fn_pgtap_crea_emittente`, i due che il giro
riscrive; le altre fixture lo citano solo in YAML vecchi, non nel corpo vivo.

**Corretto: un censimento saltato della garanzia ritirata.** Il catalogo dei messaggi diceva ancora che un documento
confermato si annulla:

* `messaggi_errore.csv`, la soluzione di `E_MAG_DOCUMENTO_NON_ELIMINABILE` («per chiudere un documento confermato,
  annullarlo (CANCEL)»: ora falso), di `E_MAG_DOCUMENTO_RIGHE_CONGELATE` e `E_MAG_DOCUMENTO_TESTATA_CONGELATA`
  («riportarlo in bozza (se ammesso) o annullarlo e rifarlo»), di `E_MAG_DOCUMENTO_SENZA_RIGHE` («oppure annullare il
  documento», detto a un confermato); e quella di `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA`, il codice che la Q27 fa
  uscire, ora dice che si annulla solo una bozza;
* `codici_errore.csv`, le note di `E_MAG_DOCUMENTO_TRANSIZIONE_NON_AMMESSA` (la matrice `DRAFT/CONFIRM -> CANCEL`, due
  famiglie) e di `E_MAG_DOCUMENTO_NON_ELIMINABILE` («l'uscita da un documento confermato è CANCEL»);
* `manual/trasferimenti`, §Il motore: `CANCEL` dalla bozza.

La copia del BE (`error_messages_fallback.py`) è la riga 8 del §16.14.

**Come è provato.** `prova_changeset.py` sullo scratch, in `ROLLBACK`, coi cinque changeSet (`-21`, `-22`, `-23`,
`-27`, `-28`) e una simulazione dei due CSV generata dal CSV corretto (non prova il caricatore):
`test-trasferimento-stesso-magazzino-v1` 16/16 (senza: 6 verdi, 6 rossi, interrotto), `test-documenti-interni-guard-v1` 18/18,
`test-capability-documenti-interni-v1` 15/15, `test-fn-crea-emittente-fiscale-v1` 14/14 (senza: un rosso, il nome del vincolo),
`test-verbi-documenti-interni-v1` 33/33 invariato, `test-ritiro-magazzini-ubicazioni-v1` 42/43 invariato (il rosso di
perimetro da owner già noto). `pre-commit` sui file del perimetro: verde.

**Da sapere, non corretto.** Fra gli `a10` della testata il guard nuovo parla prima di
`a10_magazzini_require_attivo_*` e di `a10_magazzino_*_non_ritirato`: su un magazzino spento o ritirato e senza
ubicazioni, un trasferimento da lì a lì riceve il rifiuto del §16.9 e non quello del ritiro. Rifiutato in ogni caso,
col campo giusto; lo stesso ordine vale per il guard dell'emittente.

### 16.16 L'apply del giro del §16.13 — 2026-12-12

**Applicato da Tid** su dbdev e sullo scratch, insieme ai `-27` e `-28` del registro dei residui: i cinque changeSet
hanno la stessa ora nel `databasechangelog` dei due database (letto dalla sessione DB). Sul catalogo: la matrice dà
`CONFIRM → {POSTED, DRAFT}`, il trigger `trg_trasferimenti_a10_guard_stesso_magazzino_ins_upd` è montato e i messaggi
1663 e 1664 ci sono, quindi i CSV sono caricati. Doc rigenerata, pgTAP verdi (Tid).

**Resta del giro:**

* la prova con due sessioni della concorrenza, col copione del §16.13: ora i corpi sono sullo scratch e si può fare;
* la richiesta al team BE/FE (§16.14). `test_documento_interno_db.py` è rosso da questo apply finché il team non lo
  adegua (riga 4).

⚠️ *Superato dal §16.17:* la richiesta al team BE/FE è fatta.

### 16.17 Che cosa ha fatto il team BE/FE — 2026-12-12

Sessione `dev/backend-tid`, dopo l'apply del §16.16 (changeSet e CSV in git, applicati). Le otto righe del §16.14:

| # | Esito |
| --- | --- |
| 1 | `genera_error_policies`: entrano i due codici con la classe del catalogo (`DATO_ERRATO`, `CONFLITTO_STATO`), nessuna classe esistente cambia (il diff tocca solo le note di due codici, riscritte dal §16.15); `--check` pulito. I due ripieghi senza segnaposto in `error_messages_fallback.py` |
| 2 | `ApriDocumentoInternoDialog`: niente da scrivere. Il campo arriva nel contesto del DB e il dialog accende `magazzino_id_to` da `campiErrati` (la `colonna` del lato d'arrivo, `vocabolari.js`). Provato col DB vero, sotto |
| 3 | `MagazzinoDrawer`: niente da scrivere, il codice arriva sul campo `usa_ubicazioni` come `E_MAG_MAGAZZINO_CON_ARRIVO_IN_VIAGGIO`. Provato col DB vero, sotto; aggiornate la testata di `anagrafiche_magazzino_service.py` e `api_anagrafiche_magazzino.md` |
| 4 | `test_documento_interno_db.py`, test 10: in `CONFIRM` le azioni sono `{DRAFT}`, e `CONFIRM → CANCEL` è rifiutato dal guard (409). Nuovo test 19, `test_il_trasferimento_su_se_stesso_vuole_le_ubicazioni`: la nascita da `C` a `C` senza ubicazioni → `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI`, 400, campo `magazzino_id_to`; con le ubicazioni nasce, e lo spegnimento → `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI`, 409, campo `usa_ubicazioni`; annullato il trasferimento, si spegne |
| 5 | `api_magazzino.md`: la matrice (§backend sottile), la rotta 2 (il trasferimento su sé stesso nasce solo con le ubicazioni), la rotta 6 (`CANCEL` solo da `DRAFT`), il codice nuovo e `CANCEL` da `CONFIRM` nella tabella degli errori, i presidi; `api_anagrafiche_magazzino.md`, le regole, i codici e i presidi. Riletta dopo `/verifica` (2026-12-13) |
| 6 | `vocabolari.js`: il commento della matrice |
| 7 | Censiti: nessun test BE apre un trasferimento da un magazzino a sé stesso (i due di `test_documento_interno_db.py` vanno da `mag_a` a `mag_u`, quello di `test_magazzino_spento_con_trasferimenti_db.py` fra due magazzini distinti); nessuno smoke apre trasferimenti |
| 8 | `error_messages_fallback.py`: i cinque ripieghi allineati alle soluzioni del catalogo corrette nel §16.15 |

**Il censimento dei lettori di «un confermato si annulla»**, oltre ai file nominati: un solo lettore in più,
`tests/services/test_magazzino_service.py` (`test_capabilities_trasportate_intatte`), che usava come esempio di blob un
`CONFIRM` con «annulla»: il test prova il trasporto e non la matrice, ma l'esempio era ora falso, ed è diventato
«riapri». Nel FE nessun testo i18n del magazzino promette l'annullo di un confermato, e il drawer disegna i pulsanti
dalla capability. `STATI_RICHIEDIBILI` resta com'è.

**Prove:** `test_documento_interno_db`, `test_magazzino_spento_con_trasferimenti_db`, `test_stati_documento_interno`,
`test_error_policies_classi` col DB vero (`ZEROERP_TEST_DB_E2E=1`): 39 verdi, nessuno saltato;
`test_magazzino_service` 32; vitest `vocabolari.spec.js` 19; ruff ed eslint sui file toccati.

**Richiesta alla sessione DB (5-duodecies).** Due soluzioni a catalogo dicono ancora «annullare il documento» senza la
bozza, e valgono in ogni stato, quindi anche su un confermato, che ora non si annulla:
`E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` («Se un magazzino è sbagliato, annullare il documento e aprirne uno nuovo…») ed
`E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE` («Se il riferimento è sbagliato, annullare il documento…»). Il §16.15 non le ha
nel suo elenco. Proposta: «annullare il documento (se è confermato, prima si riporta in bozza) e aprirne uno nuovo…».
I due ripieghi del BE dicono lo stesso e **non** sono stati toccati: si allineano dopo il catalogo, così le due copie
non divergono.

⚠️ *Superato dal §16.18:* le due soluzioni sono corrette nel catalogo.

### 16.18 Le due soluzioni e la prova con due sessioni — 2026-12-13

**Le due soluzioni (5-duodecies).** In `messaggi_errore.csv` le soluzioni di `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` (id
1114) e `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE` (id 1661) ora dicono «annullare il documento (se è confermato, prima si
riporta in bozza) e aprirne uno nuovo…», con la frase proposta dal team BE/FE. In `codici_errore.csv` anche la nota di
`E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` diceva «la via e' annullarlo», ed è allineata. Il censimento è rifatto su tutte
le soluzioni `E_MAG_*` che nominano l'annullo: le altre erano già giuste dopo il §16.15, oppure parlano di bolle e resi,
fuori dalla Q27. Nelle pagine `manual/` del magazzino e nelle guide non c'è la frase. Campi contati dopo l'ultima
modifica: 6 su tutte le 1398 righe di `messaggi_errore.csv`, 5 su tutte le 1400 di `codici_errore.csv`. Non c'è un
changeSet: le due righe cambiano dal CSV. **Da applicare** (Tid). Dopo l'apply il BE allinea i due ripieghi di
`error_messages_fallback.py` (richiesta qui sotto).

**La prova con due sessioni (5-decies-bis).** È fatta su una copia dello scratch in un cluster PostgreSQL 19
usa-e-getta (dump di `zeroerp_ruoli`, con i `-21 … -23` applicati), poi cancellato: lì le due sessioni possono fare
`COMMIT`. La fixture viene dai builder del pgTAP (`fn_pgtap_crea_emittente_operatore`, `fn_pgtap_crea_magazzino`), un
magazzino nuovo per ogni corsa. La prima sessione scrive e tiene aperta la transazione 2 secondi; la seconda parte 0,5
secondi dopo. Ogni esito porta l'ora, così si vede se la seconda ha aspettato.

| Strada | Ordine | Guard vero | Guard senza `FOR SHARE` (mutazione) |
| --- | --- | --- | --- |
| verbi (`fn_aggiungi_trasferimento`, `fn_modifica_magazzino`), come app | apre `C → C`, poi spegne | aspetta ~1,5 s, poi `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI` | lo stesso: lo ferma il `FOR UPDATE` del verbo sul magazzino contro il `FOR KEY SHARE` della FK |
| verbi, come app | spegne, poi apre `C → C` | aspetta ~1,5 s, poi `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI`; nessun trasferimento | ⛔ nasce `C → C` in un magazzino senza ubicazioni |
| `UPDATE` diretto del magazzino, da owner | apre, poi spegne | aspetta, poi `E_MAG_MAGAZZINO_CON_SPOSTAMENTO_FRA_SCAFFALI` | ⛔ le ubicazioni si spengono sotto il trasferimento aperto |
| `UPDATE` diretto, da owner | spegne, poi apre | aspetta, poi `E_MAG_TRASFERIMENTO_STESSO_MAGAZZINO_SENZA_UBICAZIONI` | ⛔ nasce `C → C` |

Il ragionamento del §16.13 regge: chi arriva secondo aspetta, e in `READ COMMITTED` il guard rilegge e vede l'altro. La
mutazione dice anche **perché** serve il lucchetto nel guard e non nel verbo. Il verbo copre da solo un ordine solo, e
soltanto quando la scrittura passa da lui. Il `FOR SHARE` del guard copre i quattro casi: è la «sede sola» scelta nel
§16.13.

Vicolo cieco del copione, da non ripetere: `'testo' || <jsonb>` fa leggere il testo come JSON
(«sintassi di input non valida per il tipo json»). Il ritorno del verbo va convertito in `::text`, oppure si leggono
codice e ora da un involucro `EXCEPTION`.

**Richiesta al team BE/FE**, dopo l'apply dei CSV: in `backend/apps/core/services/error_messages_fallback.py` vanno
allineati i ripieghi di `E_MAG_DOCUMENTO_MAGAZZINO_IMMUTABILE` ed `E_MAG_DOCUMENTO_PROVENIENZA_IMMUTABILE` alle due
soluzioni nuove. Oltre a questi due, censire gli altri testi del BE e del FE che dicono di annullare un documento
interno senza passare dalla bozza: è la garanzia ritirata dalla Q27, già censita nel §16.17.

**Resta del giro del §16.13:** l'apply dei due CSV (Tid) e i due ripieghi del BE.

## 17. Il giro 6: i metadati — 2026-12-13

Via di Tid il 2026-12-13 («inizia il giro 6, non credo servano decisioni»). Le quattro scelte del giro sono quelle che
Tid ha già preso per `anagrafiche` il 2026-12-03 (D-MD-1 … D-MD-4 del brief archiviato
[brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §36.3): lo schema entra nel
presidio; i COMMENT mancanti si scrivono per tabelle e colonne dello schema; i commenti falsi nei corpi si correggono
nel giro; i testi delle colonne comuni (audit, `tx_id`, `meta`) sono quelli delle famiglie già riscritte.

**Guide verificate** (`guide_coinvolte.py` sugli oggetti del giro): `uso-di-obsoleto`, `storicizzazione-tabelle`, le note
`_dominio-magazzino`, `_documenti-interni`, `_note-partizioni`, `storico/_tabelle-storico`. Tutte **coerenti**: il giro
cambia testi di COMMENT e un commento in un corpo, non il comportamento, e i COMMENT nuovi dicono ciò che le guide e le
note già descrivono. Le pagine `manual/` citano i fatti stantii (`script.fn_get_note`, la «merce prelevata») solo
nelle righe di storia.

### 17.1 Il censimento sul catalogo

Letto sullo scratch il 2026-12-13, dopo l'apply del §16.16. I numeri sono di oggetti, non di dati, e valgono a questa
data. Con lo schema di trigger e policy preso dalla tabella, come fa il presidio:

| Tipo | COMMENT | Con le marche del presidio | Con date o sigle |
| --- | --- | --- | --- |
| colonne | 144 | 7 | 5 |
| funzioni | 55 | 3 | 3 |
| trigger | 39 | 0 | 0 |
| policy | 24 | 24 | 0 |
| tabelle | 16 | 3 | 1 |
| vincoli | 15 | 2 | 2 |
| indici | 14 | 2 | 0 |
| viste | 8 | 0 | 0 |

Senza COMMENT: nessuna funzione; le nove partizioni `note_*`; 119 colonne, quasi tutte di audit, `id`, `meta`, `tx_id`,
più `note` (le colonne della nota), `ubicazioni` (le coordinate) e `movimenti.data_mov`. Fuori schema hanno le marche
`script.fn_scope_ef_whitelist_via_magazzino`, `fn_scope_note_magazzino_ef_perimetro` e `fn_magazzino_dell_emittente`.

### 17.2 Le voci del §7, una per una

I giri 1-5 hanno già riscritto quasi tutte le funzioni. Delle 14 funzioni con marcatori del 2026-12-05 ne restano 3.

| Voce | Esito |
| --- | --- |
| M1 | ancora falsa: la tabella `note` cita `script.fn_get_note`, che non esiste più. Corretta: si legge da `magazzino.vw_note` |
| M2 | ancora falsa: `magazzini.emittente_fiscale_id` dice «senza default» (il default lo mette `trgfn_default_emittente_fiscale`) e che le policy leggono da `fn_scope_ef_whitelist_via_magazzino` (le policy risalgono con `fn_resolve_emittente_fiscale_id`). Corretta, insieme al COMMENT di `fn_scope_ef_whitelist_via_magazzino`, che diceva lo stesso |
| M3 | il COMMENT di `trgfn_trasferimenti_guard_stesso_emittente` diceva «legge sotto RLS»: è INVOKER, e dai verbi DEFINER li legge tutti. Corretto. `trgfn_ubicazioni_guard_parent` e `trgfn_magazzini_guard_usa_ubicazioni` erano già giusti. ⚠️ **Il log con area `'database'` non si corregge**: la guida dei messaggi d'errore definisce `p_area` come «area funzionale», senza legarla allo schema, e `'database'` è un valore che il progetto usa (fatto datato: 318 funzioni il 2026-12-13). Non è un difetto di questo schema |
| M4 | ancora falsa: `movimenti` diceva «una chiave fra sorgente_riga e sorgente_uid, guard tipizzato». Corretta |
| M5 | ancora falsa: `movimenti_attesi` diceva «la merce prelevata non ancora uscita», lo stato «superata», l'ubicazione «picking, staging»: lo scrivono solo i verbi del blocco, e il blocco senza provenienza non porta l'ubicazione (CHECK). Corretta |
| M6 | `movimenti.magazzino_id` diceva «origine o unico». Corretta. `costo_unitario` era già giusto |
| M7, M8 | chiuse dai giri di codice |
| M9 | ancora falso: il passo 13 della primitiva nomina un trigger di storico sul registro. Corretto nel corpo (`-05`) |
| M10 | ancora falsa: `trasferimenti` citava `chk_mag_trasferimenti_da_a_distinti` e ammetteva lo stesso magazzino senza condizioni. Corretta, con §16.9 e la Q27 |
| M11, M12 | chiuse dai giri 4 e 5 |
| M13 | chiusa: la colonna `is_installazione_asset` non c'è più |

**Trovati dal censimento, dopo la Q27:** le colonne di stato di `inventari` dicevano «DRAFT/CONFIRM -> CANCEL»; quelle di
`rettifiche` e `trasferimenti` portavano il solo elenco dei valori. Riscritte con la matrice di oggi, una frase sola per
le tre (la sede resta `fn_documento_interno_transizioni`). Le 24 policy portavano «Brief: …» e cronaca («provato il
09-09», «da 20260915-07»): riscritte sul predicato di oggi.

### 17.3 I testi

La sede dei testi è una tabella oggetto → COMMENT; i changeSet ne sono generati, con la `preCondition` che conta gli
oggetti e il rollback coi COMMENT di prima letti dal catalogo. Le colonne comuni hanno i testi più usati nelle famiglie
già riscritte (`anagrafiche`, `catalogo`, `documenti`, `dbops`, `ui`). Quelle di `note` hanno i testi di `catalogo.note`:
stesso significato, stesso testo. Ogni fatto nuovo è letto sul catalogo: i lucchetti di colonna
(`dbops.automation_lock_columns`), i trigger di default, audit e storico, i vincoli, chi scrive `movimenti_attesi`.

### 17.4 Che cosa è scritto, come è provato

Range di Tid, 2026-12-13: `20261212-01 … -05`, tutti in `20_code/magazzino/`.

| changeSet | Che cosa | Oggetti |
| --- | --- | --- |
| `20261212-01` | `20_code/magazzino/…-comment-magazzino-anagrafiche-al-presente`: magazzini, ubicazioni, causali, lotti, assets, eventi_assets, il guard del padre delle ubicazioni, l'indice del predefinito | 52 |
| `20261212-02` | `…-comment-magazzino-registro-al-presente`: movimenti, movimenti_attesi, valore_giacenza, il guard del verso, l'indice dell'identità | 32 |
| `20261212-03` | `…-comment-magazzino-documenti-interni-al-presente`: le tre famiglie con le righe, `fn_posta_rettifica`, il guard dello stesso emittente | 72 |
| `20261212-04` | `…-comment-magazzino-note-e-perimetro-al-presente`: `note`, le nove partizioni, le 24 policy, le tre funzioni di `script` | 52 |
| `20261212-05` | `…-update-fn-scrivi-movimento-commento-passo-13`: M9, il corpo vivo del `20261211-14` (uguale al catalogo a meno degli spazi) cambiato in tre righe di commento. `CREATE OR REPLACE` sulla stessa firma ancorata; la `preCondition` vuole quella firma, una sola | 1 |

Il presidio `dbops/test-comment-al-presente-v1`: `magazzino` entra nella lista degli schemi e nei test 7 e 8 (trigger e
policy), le tre funzioni di `script` in quella degli oggetti fuori schema.

**Come è provato.** `prova_changeset.py` sullo scratch, in `ROLLBACK`, coi cinque file. Le preCondition valgono 52, 32,
72, 52, 1. Il catalogo è identico dopo la prova.

* Un controllo di copertura scritto per il giro: nessun COMMENT di `magazzino` e delle tre funzioni porta le marche
  del presidio o date e sigle; nessuna colonna e nessuna tabella resta senza COMMENT. Senza il giro 0 su 4, con il
  giro 4 su 4.
* `test-comment-al-presente-v1`: senza il giro 5 su 8 (rossi i tre delle marche), con il giro 8 su 8.
* `vendite/test-sorgente-commenti-al-presente-v1` (legge i COMMENT delle provenienze di magazzino): 7 su 7 invariato.
  `magazzino/test-porta-ledger-v1` (la postura della primitiva): 14 su 18 invariato, i 4 rossi di perimetro da owner già
  noti.

Fasi tardive: nessun changeSet di `70_dati_sistema`, `80_data`, `85_pgagent`, `90_end` scrive un COMMENT su un oggetto di
`magazzino`. `90_end/20261129-14` lo fa solo nel suo rollback.

**Garanzie ritirate:** nessuna.

### 17.5 Resta

* ✅ il range `20261212-01 … -05` (Tid, 2026-12-13). I file numerati sono identici alle bozze provate a meno del
  numero; rifatta la prova dalle sedi vere (preCondition 52, 32, 72, 52, 1; presidio 5/8 → 8/8; catalogo identico);
  pre-commit, `guardrail_comment_al_presente`, `guardrail_run_on_change` e `guardrail_precondition_seed` verdi;
* ✅ l'apply su dbdev e scratch e i pgTAP verdi (Tid, 2026-12-13), che chiude il giro. Sul runner si sono adeguati due
  test rimasti indietro rispetto ai giri precedenti (§16.13, nota del 2026-12-13);
* fuori da qui, nessuna richiesta al team BE/FE: il giro non tocca codici, messaggi né comportamento.

## 18. Il giro 7: la guida del magazzino — 2026-12-13

Scritta come chiede il §5.1: dopo i giri di codice e dei metadati, sul modello corretto.

* **Nuova** `docs/it/guide/gestione-magazzino.md`, «Il magazzino». Le sezioni: che cos'è; le anagrafiche (di chi
  sono, che cosa è fermo, gli scaffali, la fine); il registro (la porta, il movimento, lo storno, i lucchetti); il
  valore; disponibilità e blocchi; i documenti interni (vita, che cosa si cambia, registrazione, giorni contati,
  piano, trasferimento, storico); le operazioni di bolla e reso; chi può fare che cosa; le note; che cosa manca
  ancora. Il «Vedi anche» nomina gli 88 oggetti dello schema e gli oggetti di `script`, `dbops` e `vendite` che
  descrive. In `readme.md` (Anagrafiche e dati di base) e nella nav di `mkdocs.yml`, dopo le unità di misura.
* **Le note di dominio accorciate**, che rimandano alla guida: `_dominio-magazzino` (la mappa tecnica e le famiglie),
  `_documenti-interni` (il registro delle famiglie, una tabella «regola · sede · codice», lo storico, la porta della
  registrazione), `_verbi-di-scrittura` (chi controlla che cosa, il delta, che cosa non fanno), `_note-partizioni`
  (solo il rimando). Il racconto del modello sta ora solo nella guida.
* **Controlli**: `guide_coinvolte.py` sugli 88 oggetti di `magazzino` trova la guida per tutti, e non resta nessun
  orfano (erano 70 al §5); ogni link della guida punta a una pagina che esiste; gli anchor nuovi sono costruiti come
  quelli dell'HTML già generato (accenti tolti, apostrofo caduto); i codici errore delle note esistono nel catalogo; nel
  corpo della guida nessun brief, data, sigla o id, e solo blocchi `text`; pre-commit verde. La build della doc non
  si lancia (regola della sessione).
* **Guide vicine** (esiti del §5, riletti): `uso-di-obsoleto`, `storicizzazione-tabelle`, `emittenti-fiscali` e
  `architettura-permessi-e-autorizzazioni` §7.4 e §7.5 restano **coerenti**, e la guida nuova rimanda a loro invece di
  rispiegarle. `gestione-ddt` non è riletta per intero: la guida nuova le lascia emissione e annullo, e dice solo che
  cosa bolla e reso fanno alla merce.
* **Residuo visto, non di questo brief**: i COMMENT di sei `script.fn_scope_ef_whitelist_via_*` (asset, evento_asset,
  inventario, lotto, rettifica, trasferimento) cominciano con «⭐ rev 2026-10-18 (20261018-…)». Lo schema `script` non
  è nell'elenco del presidio `test-comment-al-presente-v1`, e il giro 6 era sul solo schema `magazzino`.

**Resta:** la rilettura di Tid; poi la Fase 8 (suite pgTAP intera, residui nel registro, archiviazione del brief e
dell'analisi del carico e scarico). Nessuna richiesta al team BE/FE.

## 19. La chiusura — 2026-12-13

**La suite pgTAP intera** l'ha lanciata Tid il 2026-12-13, dopo l'apply del giro 6: verde. Prima, sul runner, due test
erano rimasti indietro rispetto ai giri e sono stati adeguati (§16.13, nota del 2026-12-13).

**Le sezioni «⚠️ Che cosa oggi non copre»** (§9, giro 0) chiuse dai giri sono tolte dalle pagine, con la data:

| Sezione | Chiusa da | Pagine |
| --- | --- | --- |
| l'applicazione non conosce il trasferimento | giro 5, lato BE/FE (Q8 (a)) | `trasferimenti`, `fn_posta_trasferimento`, `script.fn_available_actions_documento_interno`, `script.fn_available_actions_trasferimento` |
| lo scaffale di un'altra azienda sulla riga | giro 5 (Q26 (b), `-13`) | `fn_aggiungi_riga_inventario`, `_rettifica`, `_trasferimento`, `fn_modifica_riga_documento_interno` |
| partenza, arrivo e provenienza fermi solo nel verbo | giro 5 (S-C2) | `fn_aggiungi_trasferimento`, `fn_documento_interno_colonne_ammesse` |
| una nota impedisce di spegnere l'asset o l'evento | giro 4 (S-A2): sugli asset non c'è più un blocco che conti le note | `note_asset`, `note_evento_asset` |
| una causale usata non si spegne | non è un difetto: è la scelta (Q11, le causali sono del programma) | `causali`, la sezione resta col titolo «Una causale usata non si spegne» |

Restano, perché sono veri: la nota di riga che può nominare la riga di un altro documento (`note_inventario_riga`,
`note_rettifica_riga`, `note_trasferimento_riga`: è parte dello sviluppo del verbo delle note) e il seriale che
l'operatore non vede (`script.fn_check_documento_interno_registrabile`, residuo sotto).

**I residui**, nel [registro](../../work-in-progress/registro-residui-aperti.md) con la riga in `PROJECT_CONTEXT.md`:

* i due ripieghi di `error_messages_fallback.py` (§16.18). Team BE;
* la prova a video del ritiro e del pannello (§15.7). Di Tid;
* il pulsante «Registra» acceso su un seriale in un magazzino che l'operatore non vede (la pagina di
  `script.fn_check_documento_interno_registrabile`). Team DB;
* i COMMENT delle sei `script.fn_scope_ef_whitelist_via_*` con la marca «rev 2026-10-18», fuori dal presidio (§18). Team DB.

**Parte degli sviluppi futuri**, non debito: restano qui e nella guida, §10 «Che cosa manca ancora». Il ricevimento da
fornitore con le colonne «impegnata» e «in arrivo» (sviluppo `acquisti`, `analisi-simmetria-acquisti-vendite`); la
produzione (`analisi-db-commessa-e-produzione-predisposizione`); le operazioni e i verbi degli eventi dei seriali e
il verbo di modifica del seriale; il verbo delle note, con la coerenza fra testata e riga della nota; la vista del
portale.

**Archiviati** in `work-done/2026/`: questo brief e `analisi-db-magazzino-carico-e-scarico` (§11), coi rimandi che
puntavano lì aggiornati. Il collaudo `collaudo-in-app-magazzino` resta in `work-in-progress/`: è il copione delle prove a
video ancora da fare.
