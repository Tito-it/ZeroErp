# Brief DB — Gli accessi e l'area clienti: la porta dell'azienda, l'iscrizione da sé, la veste cliente unica

## ⏭️ Chi riparte — aggiornato al 2026-12-08

**Riparte: la sessione DB su R-F-2 e R-F-1, poi R-B6-2 (la decisione di una domanda: quali righe della coda sono decidibili, §5.15.18 «La /verifica»). Il BE/FE di R-B6-1 e R-B7-1 (la coda delle domande con dettaglio, «Approva» e «Rifiuta»; l'interruttore «da verificare» sulle liste clienti e soggetti), il passo 9-ter e la /verifica (il BB `vocabolariAnagrafici`, le due firme di `InvitoVeste.invita`) sono committati il 2026-12-08; B9, B8 e B7 senza le liste in `3b15ecd74`** (§5.15.16, «L'analisi BE/FE di B6-B10», 2026-12-08: Q-BE-B6-1, Q-BE-B8-1, Q-BE-B10-1 decise da Tid lo stesso giorno; B10 senza lavoro). Il blocco C (C13, C12, C11) è committato il 2026-12-08 (`0cc8bae3e`); in parallelo la sessione DB sul calcolo del codice fiscale (§5.15.17, passo 8-bis). L9 è applicato, verde e committato il 2026-12-07 (`6201410a9`); arrivato al BE lo stesso giorno, che ha fatto D15 (la congruenza), rigenerato le policy coi ripieghi `E_ISCRIZIONE_*` e deciso Q-CR-7 (punto 14). ⚠️ Ciò che segue in questo paragrafo è la storia di L9, non chi riparte. `/verifica-db` di L9 fatta il 2026-12-07: un `COMMENT` di colonna rimasto indietro (`anagrafiche.iscrizioni.indirizzi`, ora in `20261207-07`) e il caso pgTAP del ruolo del soggetto nato (`test-iscrizione-percorsi-v1` 13). L9 è scritto e provato sullo scratch il 2026-12-07: i pgTAP dei casi che mancavano (P-1 … P-8), la nota di `E_TOKEN`, il «Vedi anche», la richiesta al team BE/FE consolidata (§5.15.16) e la correzione di F-18 (una società non poteva completare l'iscrizione; Q-L9-4 (a), `20261207-07`). Q-L9-1 … Q-L9-4 decise da Tid il 2026-12-07. L'analisi di L9 è fatta il 2026-12-07: tutti i codici del punto 9 sono a catalogo (resta la nota di `E_TOKEN`); dei casi pgTAP ne mancano otto (P-1 … P-8), fra cui la ricevuta vera rifiutata, che L3 dichiarava non provabile e che L8 ha reso costruibile; le guide sono coerenti; tre ritiri aspettano il BE (Q-L9-2). L8 è applicato su dbdev, verde col runner, con la doc auto-generata rifatta, e committato il 2026-12-07 (`6fc788e62`, §5.15.14, «L'apply»). Q-L8-15 decisa (a) da Tid il 2026-12-07 e costruita lo stesso giorno in `20261207-04`. `/verifica-db` fatta il 2026-12-07: due
difetti corretti nei file non applicati (il `BEGIN ATOMIC` di `-60` divideva il suo `sql:` col `COMMENT`; undici
`COMMENT` vivi dei BB chiamati dal lotto restavano coi chiamanti di prima), un presidio adeguato
(`dbops/test-character-n-v1`), una domanda di modello (Q-L8-15, il freno e la scadenza del registro), decisa (a). La costruzione di L8 è scritta:
`20261206-60` … `77`, `20261207-03` … `-06` e i CSV. Q-L8-10 e Q-L8-11 (F-13, F-14) sono decise come proposto il
2026-12-07: la domanda porta gli indirizzi (la colonna `indirizzi`, in `20261206-69`, che per questo sposta il verbo
della domanda a `20261207-04`) e il motivo sta anche in `RICHIESTA`. La seconda prova (la strada NUOVO intera) ha
trovato altri due buchi, F-15 (il cliente nuovo non ha una categoria) e F-16 (il conto nasce `ADMIN`), chiusi lo
stesso giorno (Q-L8-12: i parametri dell'iscrizione con l'override per azienda; Q-L8-13: `PORTALE`; `20261207-05`,
`-06`), e il pgTAP del lotto F-17 (il ruolo cliente nuovo di un soggetto che c'era non ha indirizzi; Q-L8-14: copia
quello del soggetto). Il pgTAP del lotto è verde sullo scratch (40). Guide e pagine aggiornate il 2026-12-07. Verificato lo stesso giorno. L'analisi di L8 e Q-L8-1 … Q-L8-9 (decise il 2026-12-06) sono al §5.15.14. L7, la madre
della credenziale (`20261206-37` … `48`), è applicato, verde col runner e committato il 2026-12-06 (`820420700`, PR
#375). Analisi, verifica, Q-CR-1 … Q-CR-8 e la costruzione restano al §5.15.12.

L'iscrizione si costruisce a lotti (§5.15.1): L1 … L6 sono applicati, verdi col runner, documentati e committati
(L7, L6 e L5 il 2026-12-06); L8 è applicato, verde col runner, documentato e committato il 2026-12-07; L9 è applicato, documentato e committato il 2026-12-07 (`6201410a9`). Restano i ritiri che aspettano il passaggio del BE (passo 8). Ciò che i lotti chiusi lasciano a L8 e L9 (le richieste al team BE/FE,
le note per L8, i debiti aperti) è raccolto al §5.15.13.

Il 2026-12-06 il lavoro chiuso è passato nell'archivio
[brief-db-accessi-area-clienti-storia](../work-done/2026/brief-db-accessi-area-clienti-storia.md), con la numerazione
originale: come il 2026-12-03 i giri 1 … 4 (§1-§5.5), ora anche l'analisi critica del 2026-12-03 (§5.8), la veste per
soggetto o per azienda (§5.9), il giro «la veste cliente per azienda» (§5.10-§5.13), il giro delle porte (§5.14) e i
lotti L1 … L6 (§5.15.2-§5.15.11), con la tabella di questa testata e il piano a spunta com'erano quel giorno. I rimandi
a quei paragrafi vanno all'archivio.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~sessione DB~~ | ~~Lo spostamento del lavoro chiuso nell'archivio~~ (Tid: sì), 2026-12-06 | archivio | — |
| 2 | ~~sessione DB~~ | ~~L7, l'analisi sul catalogo~~: Q-CR-1 … Q-CR-4, 2026-12-06 | §5.15.12 | — |
| 3 | ~~Tid~~ | ~~Q-CR-1 … Q-CR-4 (con Q-CR-2, S-T5-a)~~: come proposto, 2026-12-06; ~~Q-CR-5 … Q-CR-7~~ (dalla verifica): come proposto, 2026-12-06; ~~il via e il range di L7~~, 2026-12-06 | §5.15.12 | — |
| 4 | ~~sessione DB~~ | ~~La costruzione di L7, la madre della credenziale del cliente; la prova~~: `20261206-37` … `47`, 2026-12-06; ~~`/verifica-db`, Q-CR-8~~: `20261206-48`, 2026-12-06 | §5.15.12 | — |
| 5 | ~~Tid~~ | ~~L'apply di L7, il runner, la doc auto-generata~~, 2026-12-06; ~~il commit~~: `820420700`, PR #375, 2026-12-06 | — | — |
| ~~6~~ | ~~sessione DB~~ | ~~L8, i verbi dell'iscrizione e il freno per provenienza (punto 8 del §5.6.5)~~: analisi 2026-12-06; costruzione, pgTAP, guide, `/verifica-db`, Q-L8-15 (a), apply e commit (`6fc788e62`) 2026-12-07 | §5.6.5, §5.15.13, §5.15.14 | — |
| ~~6-quinquies~~ | Tid | ~~Q-L8-15: il registro del freno scade prima di finestra e blocco lunghi~~, decisa (a), 2026-12-07 | §5.15.14 | — |
| 6-bis | ~~Tid~~ | ~~Q-L8-1 … Q-L8-9~~: come proposto, Q-L8-9 in L8, Q-L8-7 a 254, 2026-12-06; ~~il via e il range di L8~~: `20261206-60` … `77`, 2026-12-06 | §5.15.14 | — |
| 6-ter | ~~Tid~~ | ~~Q-L8-10 (gli indirizzi della domanda), Q-L8-11 (il motivo della richiesta)~~: come proposto, 2026-12-07 | §5.15.14 | — |
| 6-quater | ~~Tid~~ | ~~Q-L8-12 (la categoria del cliente nuovo), Q-L8-13 (il canale del conto)~~: i parametri con l'override per azienda; `PORTALE`, 2026-12-07 | §5.15.14 | — |
| ~~7~~ | ~~sessione DB~~ | ~~L9, i codici, i pgTAP trasversali, le guide; la richiesta al team BE/FE consolidata~~: analisi e costruzione, 2026-12-07 | §5.6.5, §5.15.13, §5.15.15 | — |
| ~~7-bis~~ | ~~Tid~~ | ~~Q-L9-1 … Q-L9-3; il via di L9~~: come proposto, 2026-12-07 | §5.15.15 | — |
| ~~7-ter~~ | ~~Tid~~ | ~~Q-L9-4 (F-18)~~: (a), 2026-12-07; il numero: il prossimo libero, `20261207-07` | §5.15.15 | — |
| ~~7-quater~~ | ~~sessione DB nuova~~, poi ~~Tid~~ | ~~`/verifica-db` di L9~~, 2026-12-07; ~~l'apply di `20261207-07` e del CSV, il runner, la doc auto-generata, il commit~~: `6201410a9`, 2026-12-07 | §5.15.15 | — |
| 7-quinquies | team BE/FE | La richiesta consolidata: ~~le policy e i ripieghi `E_ISCRIZIONE_*`~~, ~~D15 la congruenza~~, ~~E19, E20~~ (già nel giro del 2026-12-06), ~~Q-CR-7~~ (Tid: l'email), 2026-12-07; ~~C13~~, ~~C12~~, ~~C11~~ (committati il 2026-12-08, `0cc8bae3e`); ~~l'analisi di B6-B10~~ (2026-12-08); ~~le decisioni~~ (Tid, 2026-12-08); poi B9, B8, B7, B6, A1-A5; ~~il censimento F~~ (2026-12-08: nessun lettore da adeguare; ~~F-BE-1~~, ~~F-BE-2~~ fatti; ~~Q-F-1~~ (b); ~~Q-F-2~~ (a); R-F-1, R-F-2 al DB) | §5.15.16 | per B6 e le liste del B7: R-B6-1, R-B7-1; per il cruscotto: R-F-2 (DB) |
| 7-sexies | ~~sessione DB~~, poi Tid | ~~R-B6-1, R-B7-1: l'analisi sul catalogo~~ (2026-12-08); ~~Q-LI-1 (`iscrizioni.motivo` dice due cose)~~ (a), ~~Q-LI-2 (il segno nei preset)~~ sì, 2026-12-08; ~~il via e il range~~ (`20261208-01` …), 2026-12-08 | §5.15.18 | — |
| 7-septies | ~~sessione DB, sessione DB nuova, Tid~~, poi sessione DB | ~~R-B6-1, R-B7-1: la costruzione e la prova~~ (`20261208-01` … `-07`, i CSV di `ui`; ~~Q-LI-3~~, BB e ritiro; ~~Q-LI-4~~, il contatto sul BB, 2026-12-08); ~~`/verifica-db`; apply, `db-ci-apply`, runner, doc auto-generata, commit~~ (2026-12-08); R-F-2 e R-F-1 a seguire | §5.15.18, §5.15.16 | — |
| 8 | sessione DB | Il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app; con Q-L9-2, la firma vecchia di `fn_invita_veste`, il ponte del JSON del token, l'`EXECUTE` dell'app su `fn_accendi_veste` | archivio §5.3.6, §5.15.15 | 7, il passaggio del BE e il via di Tid |
| 8-bis | sessione DB | Il calcolo del codice fiscale (richiesta del BE, D15): il carattere di controllo in una funzione sua e il calcolo intero, coi pgTAP; poi il BE ritira `genera_cf_it` | §5.15.17 | — |
| 9 | ~~Tid~~ | ~~S-T5-a: in quale giro~~: in L7, con Q-CR-2, 2026-12-06 | §5.7, §5.15.12 | — |
| 9-bis | ~~sessione DB, Tid~~ | ~~I due rossi del lotto L5/L6 (il nome della FK della provincia REA, il token fuori dal perimetro RLS)~~: `20261207-51` … `-53` e la riga 93 del registro del debito, scritti e provati sullo scratch, 2026-12-08; ~~l'apply, il runner, la doc auto-generata, il commit~~ (2026-12-08) | §5.15.19 | — |
| ~~9-ter~~ | ~~team BE/FE~~ | ~~`p_id_prov_iscri_rea` diventa `p_provincia_rea_id` nella chiamata di `fn_registra_iscrizione`~~: fatto e committato, 2026-12-08 | §5.15.19 | — |
| 9-quater | sessione DB | R-B6-2: la regola «questa domanda la può decidere chi agisce» (livello, azienda di lavoro, stato; primo motivo) in una check, da cui il BE compone `can_decidere_*` nella coda e nel dettaglio | §5.15.18 «La /verifica» | — |
| 10 | sessione DB | Archiviazione in `work-done/` | — | 7-quinquies, 8, 8-bis, 9-quater |

**Decisioni aperte di Tid:** se coprire i clienti della veste per azienda in «Altri accessi» (un progressivo in più,
`dbops.fn_pgtap_crea_cliente` col quarto parametro: archivio §5.13, «Il G6», in fondo); D-M6, che aspetta il cantiere
del negozio ([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7).
**Da committare:** niente. Il BE/FE di R-B6-1 e R-B7-1, il passo 9-ter e la `/verifica` (con la correzione del tipo di `scrivi_data_consegna`, fuori perimetro) sono committati il 2026-12-08. R-B6-1 e R-B7-1 lato DB (§5.15.18) e i due rossi del §5.15.19 sono committati insieme il 2026-12-08. Il censimento F, con F-BE-1 e F-BE-2, è committato il 2026-12-08. L'analisi di B6-B10 e la correzione di `risorse-umane-e-accessi` sono in `3b15ecd74`. Il blocco C è committato (`0cc8bae3e`), L9 pure (`6201410a9`).

---

## 0. Il piano da percorrere

Il piano dei giri e dei lotti chiusi, tutto spuntato, è nell'archivio (com'era il 2026-12-03 e il 2026-12-06).

- **Costruzione dell'iscrizione** (§5.6.5, «Che cosa si costruisce», riscritta il 2026-12-03; i lotti al §5.15.1)
  - [x] L1 … L6: scritti, provati, applicati, verdi col runner, documentati, committati (archivio §5.15.2-§5.15.11) — 2026-12-06
  - [x] Lo spostamento del lavoro chiuso nell'archivio; §5.15.13, ciò che resta a L8 e L9 — 2026-12-06
  - [x] L7: l'analisi sul catalogo, Q-CR-1 … Q-CR-4 (§5.15.12) — 2026-12-06
  - [x] L7: Q-CR-1 … Q-CR-4 come proposto, Q-CR-3 (a) (Tid, §5.15.12) — 2026-12-06
  - [x] L7: la verifica dell'analisi sul catalogo; le correzioni al §5.15.12, Q-CR-5 … Q-CR-7 — 2026-12-06
  - [x] L7: Q-CR-5 … Q-CR-7 come proposto (Tid, §5.15.12) — 2026-12-06
  - [x] L7: il via e il range (Tid) — 2026-12-06
  - [x] L7, la madre della credenziale del cliente (punto 7): scritta e provata, `20261206-37` … `47` (§5.15.12, «L7 costruito») — 2026-12-06
  - [x] L7: `/verifica-db`; Q-CR-8 (1 + (a), Tid) costruita, `20261206-48` — 2026-12-06
  - [x] L7: apply (Tid), pgTAP col runner verdi (il test 14 col lucchetto vero), doc auto-generata — 2026-12-06
  - [x] L7: il commit (Tid), `820420700`, PR #375 — 2026-12-06
  - [x] L8: l'analisi sul catalogo, Q-L8-1 … Q-L8-9 (§5.15.14) — 2026-12-06
  - [x] L8: Q-L8-1 … Q-L8-6, Q-L8-8, Q-L8-9 come proposto, Q-L8-9 già in L8 (Tid) — 2026-12-06
  - [x] L8: Q-L8-7 confermata, `contatti.email` a 254 (Tid) — 2026-12-06
  - [x] L8: il via e il range (Tid): `20261206-60` … `77` — 2026-12-06
  - [x] L8, i verbi dell'iscrizione e il freno per provenienza (punto 8) — 2026-12-07
    - [x] I changeSet `20261206-60` … `77` e `20261207-03`, i CSV; provati sullo scratch in `ROLLBACK` — 2026-12-06
    - [x] La sonda della nascita: F-13 (gli indirizzi), F-14 (il motivo) — 2026-12-06
    - [x] Q-L8-10, Q-L8-11 (Tid): come proposto — 2026-12-07
    - [x] Gli indirizzi della domanda (Q-L8-10) e il motivo della richiesta (Q-L8-11): `20261206-69`, il verbo a
      `20261207-04`, `-67` e `-71`; il pgTAP della tabella al `CHECK` nuovo — 2026-12-07
    - [x] La seconda prova, la strada NUOVO intera: F-15 (la categoria), F-16 (il canale) — 2026-12-07
    - [x] Q-L8-12 (i parametri con l'override per azienda), Q-L8-13 (`PORTALE`) (Tid) — 2026-12-07
    - [x] `20261207-05`, `-06`, i CSV dei parametri, `-71`; la strada NUOVO verde sullo scratch — 2026-12-07
    - [x] F-17 dal pgTAP; Q-L8-14 (Tid): l'indirizzo del soggetto sul ruolo nuovo, in `-71` — 2026-12-07
    - [x] Il pgTAP del lotto (`anagrafiche/test-iscrizione-v1`, 40 verdi) e quello della tabella (15 verdi) sullo
      scratch con l'estratto e i seed simulati; verdi anche i presidi trasversali e i vicini (`fn-crea-cliente`,
      `copia-indirizzo-destinazione`, i tre del registro dei parametri, `guard-campi-ammessi`, `definer-senza-public`,
      `stati-check-scrittori`, `storico-scope-policy`, `vw-codici-errore-motivo-nominato`,
      `catalogo-messaggi-errore-completo`). `soggetto-da-verificare` ha tre rossi uguali senza e con il lotto: il test
      è scritto per l'app, e la prova gira come proprietario — 2026-12-07
    - [x] Guide e pagine (dieci indietro, corrette; tre coerenti), `PROJECT_CONTEXT` — 2026-12-07
    - [x] `/verifica-db` in una sessione nuova: `-60` e undici `COMMENT` corretti, `dbops/test-character-n-v1`
      adeguato, Q-L8-15 a Tid (§5.15.14, «La verifica») — 2026-12-07
    - [x] Q-L8-15 (Tid): decisa (a) — 2026-12-07
    - [x] Q-L8-15 (a), la costruzione, in `20261207-04`: `fn_registra_iscrizione` scrive a ogni domanda
      `cleanup_at` = la più lontana fra l'ultima domanda più il `ttl`, la fine della finestra e la fine del freno;
      `anagrafiche/test-iscrizione-v1` 38 e 39 costruiscono finestra e blocco oltre i 1440 minuti (42/42 sullo
      scratch). Il login si allinea nel suo giro (debito) — 2026-12-07
    - [x] L8: apply su dbdev (Tid), pgTAP verdi col runner, doc auto-generata rifatta — 2026-12-07
    - [x] L8: commit — 2026-12-07
  - [x] L9, i codici, i pgTAP trasversali, le guide (punto 9) — 2026-12-07
    - [x] L'analisi: i codici, i casi P-1 … P-8, le guide, Q-L9-1 … Q-L9-3 (§5.15.15) — 2026-12-07
    - [x] Q-L9-1 … Q-L9-3 come proposto; il via (Tid) — 2026-12-07
    - [x] La nota di `E_TOKEN`, i pgTAP di P-1 … P-8, il «Vedi anche»; la prova sullo scratch — 2026-12-07
    - [x] F-18 (la società non completa l'iscrizione): Q-L9-4 (a) (Tid); `20261207-07`, provato, guide corrette — 2026-12-07
    - [x] La richiesta al team BE/FE consolidata, in una sezione sola (§5.15.16) — 2026-12-07
    - [x] `/verifica-db`: il `COMMENT` di `iscrizioni.indirizzi`, il caso 13 di `test-iscrizione-percorsi-v1` — 2026-12-07
    - [x] Apply (Tid), doc auto-generata, commit (`6201410a9`, PR #380) — 2026-12-07
  - [x] Apply di ogni lotto (Tid), doc auto-generata: L1 … L9 — 2026-12-07
  - [x] La richiesta al team BE/FE, consolidata con quelle del §5.15.13 (§5.15.16) — 2026-12-07
- **Le richieste del BE/FE dopo B6-B10** (§5.15.16)
  - [x] R-B6-1, R-B7-1: l'analisi sul catalogo, Q-LI-1, Q-LI-2 (§5.15.18) — 2026-12-08
  - [x] Q-LI-1 (a), Q-LI-2 sì, come proposto (Tid) — 2026-12-08
  - [x] Il via e il range (Tid): `20261208-01` … — 2026-12-08
  - [x] Q-LI-3 (Tid): il BB del nominativo e il ritiro della copia nella colonna generata — 2026-12-08
  - [x] R-B6-1, R-B7-1: la costruzione (`20261208-01` … `-06`, i CSV), la prova sullo scratch, le guide — 2026-12-08
  - [x] Q-LI-4 (Tid): sì, stesso significato; il contatto prende il nominativo dal BB (`20261208-07`), provato — 2026-12-08
  - [x] `/verifica-db` in una sessione nuova, insieme al §5.15.19 (due correzioni di testo, quattro guide in più
    coerenti, il cancello i18n rosso per il FE: §5.15.18, «La verifica») — 2026-12-08
  - [x] Apply (Tid), `db-ci-apply`, pgTAP col runner, doc auto-generata, `EXPLAIN` della vista come app, commit (§5.15.18, «L'apply») — 2026-12-08
  - [ ] R-F-2 (il cruscotto dell'emissione), R-F-1 (la pagina di `fn_check_fattura_emettibile`)
  - [x] Il BE/FE di R-B6-1 e R-B7-1, la `/verifica`, il commit (§5.15.18, «Il BE», «Il FE», «La /verifica») — 2026-12-08
  - [ ] R-B6-2: quali domande della coda sono decidibili (sessione DB, poi il BE/FE spegne i gesti)
- **I due rossi del lotto L5/L6** (§5.15.19, riportati da Tid il 2026-12-08)
  - [x] La colonna `iscrizioni.id_prov_iscri_rea` diventa `provincia_rea_id`, e il parametro del verbo la segue (Tid); `20261207-51` … `-53`, provati sullo scratch — 2026-12-08
  - [x] `config.token_monouso` nel registro del debito RLS (riga 93), legato al punto 26 (Tid) — 2026-12-08
  - [x] Apply (Tid), runner, doc auto-generata, commit (insieme al §5.15.18) — 2026-12-08
  - [x] Il BE chiama il verbo con `p_provincia_rea_id` (§5.15.19, «Il BE») — 2026-12-08
  - [ ] Il punto 26: il verbo del reset e la chiusura del DML; si arma la RLS e si toglie la riga 93
- **Dopo l'iscrizione**: il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app (archivio §5.3.6; la
  fusione è passata nel giro «la veste cliente per azienda», D-P3)
  - [ ] Il via di Tid
- **S-T5-a**, il confronto di `E_CREDENZIALE_ALTRA_PERSONA` (§5.7)
  - [x] Arrivata dalla revisione di `anagrafiche` §32 (Tid) — 2026-12-01
  - [x] In quale giro: L7, con Q-CR-2 (Tid) — 2026-12-06
  - [x] Costruito con L7 (`20261206-39`, `-40`, `-43`), applicato e verde col runner — 2026-12-06

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25; riorganizzato il 2026-12-03 e il 2026-12-06 (il lavoro chiuso nell'archivio). **A chi:** Tid; il team BE/FE
> per le richieste dei giri.
> **Origine:** T9 di [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §17.1 e R-4 di
> [brief-be-accessi-credenziale-e-vesti](../work-done/2026/brief-be-accessi-credenziale-e-vesti.md); il modello dei
> giri sta in [analisi-modello-area-clienti](analisi-modello-area-clienti.md). Un brief solo per decisione di Tid
> (2026-11-25).
> **Brief vicini verificati:** i tre dell'origine, che rimandano qui per il lavoro DB;
> [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) §3.6 (la registrazione da sé: il giro
> dell'iscrizione la costruisce qui); [sviluppo-portale-shop](../work-done/2026/sviluppo-portale-shop.md) §1.4 e §3.2 (superati
> dall'analisi, si marcano al giro dell'iscrizione);
> [brief-db-be-fe-permessi-sotto-oggetti](brief-db-be-fe-permessi-sotto-oggetti.md) (verificato il 2026-12-03: il
> permesso dell'operatore sul sotto-oggetto; le vesti dei portali le dichiara «altro tema»; si rilegge se D-VA-1
> tocca il guard di gestione della veste).
> **Guide verificate:** quelli dell'iscrizione al §5.6.5; quelli di L7 al §5.15.12; quelli di L8 al §5.15.14. Nell'archivio: i giri chiusi
> (§3.3), D-VA-1 (§5.9), il giro «la veste cliente per azienda» (§5.10.4, §5.12, §5.13), il giro delle porte (§5.14.3,
> §5.14.5) e i lotti L1 … L6 (§5.15.2-§5.15.11), ciascuno con le guide trovate dalla sua `/verifica-db`.

---

## 5. I giri aperti

§1-§5.5, §5.8-§5.14 e §5.15.2-§5.15.11, i giri e i lotti chiusi, sono
nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) con la stessa numerazione: i rimandi a quei
paragrafi, qui sotto, vanno lì.

### 5.6 L'iscrizione da sé — l'azienda e l'utility del cliente nuovo (proposta del 2026-11-28)

Il punto aperto in [sviluppo-multi-face-da-completare](sviluppo-multi-face-da-completare.md) §3.6 («quale
emittente riceve il cliente iscritto da sé, quando ce n'è più d'uno») e, scoperto leggendo il verbo, il secondo
che gli sta attaccato: **con quale utility** nasce il suo billing account. Letto sulla doc auto-generata
(`fn_crea_cliente`, `fn_crea_billing_account`) e sulla nota
[_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md), 2026-11-28.

#### 5.6.1 Che cosa dice il modello oggi

- **Il cliente non ha un'azienda: ce l'ha il suo billing account**, sempre, dal collegamento che nasce con lui
  (`trgfn_billing_account_link_ef`): l'azienda di **chi agisce**, oppure, quando non agisce nessun operatore, il
  **gestore globale** (`is_default`), uno e uno solo nell'installazione.
- **Il collegamento si corregge finché il billing account non ha documenti** (la «finestra di correzione»); dal
  primo documento, anche in bozza, l'azienda è fissata.
- **Il billing account vive su un'utility, e l'azienda deve gestirla** (`fk_emittenti_fiscali_ba_utility_gestita`,
  verso `emittenti_fiscali_utilities`: riga accesa = utility gestita).
- `fn_crea_cliente` vuole o un billing account esistente o una `p_utility_id`: senza utility il cliente non nasce.
- Nell'iscrizione da sé **non agisce nessun operatore**: agisce la persona, che non ha un'azienda sua.

⚠️ I §5.6.2 (la proposta del gestore globale) e §5.6.3 (le sue guide), superati dal §5.6.4, sono nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) al §5.6-bis (C1, 2026-12-03).

#### 5.6.4 La correzione di Tid (2026-11-28)

- **L'azienda viene dalla porta.** Un cliente non si iscrive «nell'installazione»: si iscrive dal portale o dal
  negozio di un'azienda, e il cliente nasce sotto quell'azienda. Il gestore globale non c'entra. «Una porta sola»
  (M-3) vuol dire portale e negozio fusi, non una porta comune a tutte le aziende.
- **L'utility la sceglie il cliente** fra quelle che l'azienda gestisce; se l'azienda ne gestisce una sola, è quella.
- Fatto sul modello che resta da chiudere: lato DB la sessione del cliente **non porta un'azienda**
  (`app.current_emittente_id` è solo dell'operatore, contratto GUC) e la veste ha il soggetto, non l'emittente. La
  porta deve quindi dire al verbo di iscrizione di quale azienda è.

| # | Decisione (Tid, 2026-11-28) |
| --- | --- |
| D-IS-1-bis | **(a) Ogni azienda ha il suo indirizzo** del portale e del negozio (un dominio o un percorso), scritto sull'azienda. L'iscrizione che arriva da quell'indirizzo nasce sotto quell'azienda. Scartata (b): una porta per l'installazione col codice dell'azienda nel link |
| D-IS-2-bis | **Il cliente sceglie solo fra le utility che l'azienda dichiara aperte all'iscrizione.** Una sola: in automatico; nessuna: l'iscrizione su quella porta è chiusa. Il motivo: un'utility che chiede il PDP non accetta un cliente senza PDP, e chi si iscrive non ce l'ha ancora |

Da progettare nel giro: dove si scrive l'indirizzo dell'azienda (e la sua unicità), dove si scrive «aperta
all'iscrizione» (candidata: la riga di `emittenti_fiscali_utilities`, che è già «l'utility che l'azienda gestisce»), e
come il BE passa l'azienda al verbo. La richiesta al BE/FE (riconoscere l'azienda dall'indirizzo) nasce dall'analisi
del giro.

#### 5.6.5 L'analisi del giro (2026-11-28; decisioni del 2026-12-03)

⚠️ **Riaperta in parte dall'analisi critica del 2026-12-03** (§5.8, §5.9): D-IS-3 regge per l'errore di battitura e per il robot, non per il codice fiscale occupato (P-1); D-IS-4 prende la forma che esce da D-VA-1 (§5.9). «Che cosa si costruisce», qui sotto, è **riscritta per intero il 2026-12-03** (C1) con tutte le decisioni; la tabella «Che cosa c'è oggi» resta la lettura del 2026-11-28, corretta dove serve nella lista nuova.

Letta sulla doc auto-generata e sui CSV di seed (`config.stati_cliente`), 2026-11-28. Il percorso è quello
dell'analisi del modello (§3.3: email, chi sei, esisti già, cosa nasce, conferma, dopo).

**Che cosa c'è oggi, sul modello**

| Oggetto | Fatto | Che cosa vuol dire per l'iscrizione |
| --- | --- | --- |
| `anagrafiche.billing_account` | **non si cancella**, nemmeno dal proprietario (`E_BA_NON_SI_CANCELLA`, nessuna porta); il cliente si chiude annullandolo | un cliente nato da un'iscrizione mai confermata resta per sempre in anagrafica |
| `anagrafiche.soggetti` | `uq_soggetto_idstato_id_fiscale_univoco` (stato, codice fiscale o partita IVA) | chi iscrive per primo un codice fiscale lo **occupa**: chi arriva dopo, anche il vero titolare, finisce in «esiste già» |
| `config.token_monouso` | `auth_user_id NOT NULL`; il token lo scrive e lo consuma il BE, nessuna funzione DB lo consuma | un token esiste solo per una credenziale che esiste già |
| `anagrafiche.contatti` | `email` facoltativa, per soggetto e (facoltativo) ruolo | R-2 («l'email è fra i contatti di quel cliente») si legge da qui |
| `config.stati_cliente` | `PR` «Pre-contrattuale» → `AT` o `AN` | candidato per «da completare» (R-3) |
| `script.fn_scope_ba_ownership`, `fn_get_identita_sr_perimetro` | il perimetro del cliente è il **soggetto** della veste, senza azienda | sul portale dell'azienda X un cliente di X e di Y vede anche i documenti di Y |
| `fn_crea_veste_portale` | INVOKER; i tipi `CLIENTE_PORTALE` e `SHOP_CUSTOMER` | la fusione in `CLIENTE` è il giro dopo (D-3c-6) |
| `emittenti_fiscali` | nessuna colonna per un indirizzo; `brand_meta` è l'impaginazione dei documenti | l'indirizzo della porta (D-IS-1-bis) è un dato nuovo |
| `emittenti_fiscali_utilities` | riga accesa = utility gestita; nessun segno «aperta all'iscrizione» | D-IS-2-bis è una colonna nuova |
| `config.utilities.richiede_pdp` | un cliente su un'utility col PDP senza PDP lo rifiuta `trgfn_clienti_sync_pdp` | un'utility col PDP non si apre all'iscrizione |

⚠️ L'«Analisi critica» del 2026-11-28 (otto punti, da cui sono nate D-IS-3 … D-IS-5) è nell'archivio al §5.6-bis; i problemi che ha lasciato li hanno ripresi i §5.8 e §5.11 (C1, 2026-12-03).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| D-IS-3 | Che cosa nasce **prima** della conferma? (a) tutto, come dice R-1; (b) niente: la domanda si parcheggia | **(b)**. Una tabella nuova, `anagrafiche.iscrizioni`: i dati dichiarati, l'email, l'azienda della porta, l'utility, il token (solo l'hash) con la scadenza, lo stato (`IN_ATTESA`, `CONFERMATA`, `RICHIESTA`, `RIFIUTATA`). Soggetto, cliente, credenziale e veste nascono **alla conferma**, in una transazione. Le domande scadute e mai confermate le cancella un job: non sono anagrafica. **Revoca in parte R-1** (2026-11-25): cambia il momento in cui nascono le cose, non che cosa nasce ✅ **Tid, 2026-12-03: sì.** Con gli esempi che l'hanno decisa: l'email scritta male lascia un doppione, un robot lascia clienti finti, e un estraneo che iscrive il codice fiscale di un altro lo occupa; con la domanda in attesa scadono tutti e tre senza lasciare niente |
| D-IS-4 | Sulla porta dell'azienda X il cliente vede **solo** i dati di X? | **Sì**: al login gli si offrono solo le vesti dei clienti che hanno un conto con X, e il perimetro mostra solo i conti di X. Da costruire in un giro a sé, **prima** di aprire l'iscrizione. ✅ **Tid, 2026-12-03: sì** |
| D-IS-5 | Con quale veste nasce chi si iscrive, finché la fusione non c'è? | Il privato `SHOP_CUSTOMER`, la partita IVA `CLIENTE_PORTALE`. La scelta sta in un punto solo del verbo; la fusione cambia quel punto. ✅ **Tid, 2026-12-03: sì** ⚠️ *Superata da D-P3: la veste cliente unica si costruisce prima, e chi si iscrive nasce `CLIENTE`.* |
| D-IS-6 | ⚠️ *Revocata da D-P6 (Tid, 2026-12-03): il fatto su cui poggiava è falso (§5.8.1, P-6).* Lo stato del cliente con partita IVA, finché l'operatore non lo verifica (R-3) | `PR`, «Pre-contrattuale»; la verifica lo porta ad `AT`. Il privato nasce `AT`. Nel giro si verifica sul catalogo che `PR` non vada in fatturazione. ✅ **Tid, 2026-12-03: sì** |

**Che cosa si costruisce** (riscritta per intero il 2026-12-03, C1; numeri da `scripts/prossimo_changeset.py`)

> Prende il posto della lista del 2026-11-28, che con l'«Analisi critica» del §5.6.5 e i §5.6.2-§5.6.3 è
> nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) al §5.6-bis. Raccoglie le decisioni
> D-IS-1-bis … D-IS-4, D-QBE3 (b), D-P1 … D-P12, R-3-bis, B1, B4, E-7 e quelle del giro della veste che l'iscrizione
> usa (D-VC-7, D-VC-8, E-2, E-3). Letta sul catalogo di dbdev il 2026-12-03: `fn_crea_soggetto_pf`,
> `fn_crea_soggetto_pg`, `fn_crea_cliente`, `fn_crea_auth_user`, `fn_id_fiscale_bloccato`, `fn_check_fattura_emettibile`,
> `token_monouso`, `emittenti_fiscali_utilities`, `config.tipi_soggetto_dettaglio`, i pezzi del freno del login.

**Il punto di partenza: il giro della veste è costruito.** L'iscrizione usa ciò che quel giro porta e non lo rifà:
la tabella delle porte e la funzione che risolve l'azienda da un indirizzo (§5.10.2, punto 5), la veste `CLIENTE`
con l'azienda (D-IS-5 è superata: la veste è una sola), la madre della veste senza guard (E-3), il controllo
differito «la veste vuole un conto con la sua azienda» (D-VC-8), `fn_vesti_della_porta` (E-2). `activate-shop` è
spento dall'apply di quel giro (D-VC-7 b).

**1. La coerenza fra codice fiscale e dati anagrafici, prima di tutto il resto (B1).** Il modulo del privato e
della ditta individuale chiede cognome, nome, data e comune di nascita, sesso; il codice fiscale italiano si
confronta con quelli. Oggi la regola sta solo nel BE (`SoggettiService._valida_cf_congruenza`, il solo sesso, solo
alla creazione: residuo «La coerenza tra codice fiscale e sesso ha una sede sola, e parziale»), e il verbo
dell'iscrizione è del DB, anonimo: non può contare sul BE.
- Un building block del DB che dice se un codice fiscale è coerente con cognome, nome, data e comune di nascita e
  sesso, e perché no. Solo per lo stato `IT`: fuori dall'Italia il codice si accetta come scritto (D-P9).
- La copia del BE si ritira nello stesso giro (regola del 2): richiesta al team BE/FE.
- Il BB entra anche nel **guard dei soggetti**, per ogni creazione e modifica (D-IC-1, Tid 2026-12-03): chiude il
  residuo. Il guard confronta solo quando cambia il codice fiscale o uno dei dati che lo compongono, così un
  soggetto di oggi con un codice incoerente non blocca la modifica di un campo che non c'entra; quei soggetti li
  trova un censimento in costruzione, e la correzione è dentro la finestra di D-P8 o del SUPER_ADMIN.

**2. Le utility aperte all'iscrizione (D-IS-2-bis).** `emittenti_fiscali_utilities` non ha una colonna «accesa»:
la riga **è** l'utility gestita (correzione del testo del 2026-11-28, che chiedeva il `CHECK` «solo su una riga
accesa»).
- `aperta_iscrizione boolean NOT NULL DEFAULT false`; un guard rifiuta il `true` su un'utility con
  `richiede_pdp`, e il cambio di `richiede_pdp` su un'utility aperta in qualche azienda.
- La colonna si scrive dalla stessa strada della riga (oggi il DML dell'app, sotto lo scope dell'operatore).
- Una funzione «le utility aperte di un'azienda», che il verbo e il modulo leggono.

**3. Il segno «da verificare» sul soggetto (D-P1, D-P6, D-P10, D-P12).**
- `anagrafiche.soggetti.da_verificare boolean NOT NULL DEFAULT false`. Lo accende solo la conferma di
  un'iscrizione che crea il soggetto, lo spegne solo il verbo della verifica: un guard come quello del segno della
  revoca (solo il proprietario della tabella, cioè i verbi). Chi l'ha tolto e quando lo dice lo storico dei soggetti.
- `anagrafiche.fn_verifica_soggetto(soggetto_id)`, `SECURITY DEFINER`: livello `TUTTO` sul cliente, e l'azienda
  dell'operatore ha un conto del soggetto (D-P12 c, scritta sul modello vero con E-7: un operatore ha un'azienda
  sola). Quando un operatore crea un cliente su un soggetto da verificare, il BE gli propone la verifica: è il
  momento naturale, ma resta un gesto suo.
- **Il freno della fattura** (D-P6 esteso da D-P10): un motivo nuovo in `script.fn_check_fattura_emettibile`, la
  sede che c'è già e che `trgfn_fatture_guard_stato` legge entrando in `EMESSA`: la fattura di un soggetto da
  verificare, privato o partita IVA, non si emette. L'ordine si accetta (R-3-bis).
- **La ricevuta dello shop** segue la fattura (D-P10, punto 1 di D-P8): la stessa regola, nella sede dove la
  ricevuta nasce (`shop.ricevute` non ha uno stato «emessa»; la sede si legge in costruzione).

**4. La finestra di correzione dell'identificativo (D-P8, D-P12 c, E-7).** Cambia la regola che oggi sta in un posto
solo, `anagrafiche.fn_id_fiscale_bloccato` (e la sua lettura sulla riga, `fn_soggetto_id_fiscale_bloccato`, che il
form usa da `dbops.lock_columns_conditional`). La funzione oggi risponde sul valore e su chi agisce; da qui risponde
anche sul soggetto:
- finché il soggetto non ha un **documento fiscale emesso** di qualunque suo ruolo (la fattura entrata in
  `EMESSA`, la ricevuta dello shop, i documenti fiscali d'acquisto quando ci saranno), stato, codice fiscale e
  partita IVA li corregge l'operatore col livello `TUTTO` **se tutti i conti del soggetto sono della sua azienda**;
  altrimenti, e dopo la finestra, il SUPER_ADMIN, come oggi;
- «il soggetto ha un documento fiscale» è un BB nuovo accanto a `fn_ba_ha_storia_emittente`, o lo stesso con un
  filtro sulle famiglie: si sceglie in costruzione leggendo il corpo di quello, con la regola del 2;
- correggere il codice non tocca le vesti del soggetto: la revoca resta un gesto a parte (D-P8, punto 3).
- È una garanzia ritirata: GR-I-1, sotto.

**5. La domanda d'iscrizione: `anagrafiche.iscrizioni` (D-IS-3 b, D-P5, D-P7).**
- Colonne: la porta e l'azienda della porta, l'utility scelta, l'email (minuscola, senza spazi), la natura
  (`config.tipi_soggetto_dettaglio`: `PR`, `DI`, `SP`, `SC`, `ENC`, quelle che le due porte di creazione accettano),
  lo stato del soggetto (D-P9), l'**identificativo dichiarato** nella forma in cui il DB lo confronta (codice fiscale
  e partita IVA come `soggetti.id_fiscale_univoco_cf_piva`), gli altri dati dichiarati con i nomi degli argomenti di
  `fn_crea_soggetto_pf` / `fn_crea_soggetto_pg`, lo stato della domanda, l'esito (soggetto, cliente, chi ha approvato
  o rifiutato, il motivo, quando).
- Stati: `IN_ATTESA` → `CONFERMATA`, `RICHIESTA`, `RIFIUTATA`; `RICHIESTA` → `CONFERMATA` o `RIFIUTATA`
  (l'operatore).
- Una domanda in attesa per porta, email e identificativo dichiarato (D-P7), indice unico parziale: una domanda
  nuova sulla stessa chiave **riscrive la vecchia** e il suo token vecchio si cancella.
- RLS: l'app non scrive (solo i verbi); legge le domande dell'azienda dell'operatore (scope emittente sulla colonna
  dell'azienda), per la lista delle richieste.
- Fuori dallo storico: è un dato di lavoro, classe «nessuno» ([storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md)),
  dichiarato nel registro con la ragione, e la tabella nuova entra nei due registri che una tabella nuova chiede.
- La pulizia (D-P5, B4): un job cancella le domande `IN_ATTESA` col token scaduto e quelle `CONFERMATA` o
  `RIFIUTATA` dopo un numero di giorni **suo**, un parametro nuovo in `config.parameters` (non quello dei token,
  B4); le `RICHIESTA` restano finché l'operatore decide. Il job entra nel registro dei processi.

**6. Il token in una sede sola (D-P4, D-QBE3 b, E-4).** `config.token_monouso` oggi vuole una credenziale
(`auth_user_id NOT NULL`), ha l'hash (`token_hash`, unico), il tipo libero e il legame alla veste dentro `meta`.
- `auth_user_id` diventa facoltativo; nasce `iscrizione_id` (FK verso `iscrizioni`) e `identita_id` (FK verso la
  veste, che oggi sta in `meta`, E-4); un `CHECK` dice che il token è di una credenziale **o** di una domanda.
  `fn_stato_veste` legge la colonna e non più il JSON.
- Un verbo del DB che **consuma** il token: per tipo e hash, non usato e non scaduto, lo segna usato in
  un'istruzione sola e rende la riga (due conferme insieme: una sola vince). Lo usano la conferma dell'iscrizione
  e l'accettazione dell'invito, che oggi il BE fa da sé: si chiude il limite accettato con D-3c-1 (a).
- Il token lo genera il BE e ne calcola l'hash, come oggi per gli inviti (D-IC-2, Tid 2026-12-03): il DB riceve e
  confronta solo l'hash, e il token in chiaro non passa per il database. L'algoritmo è uno e lo scrive la guida dei token.
- È una garanzia ritirata: GR-I-2, sotto.

**7. La credenziale (D-QBE3 b).** Una madre della credenziale del cliente, con dentro i guard di
`fn_crea_auth_user` (il `TRIM`, `E_ADMIN_USERNAME_DUPLICATO`, l'email senza distinguere maiuscole), chiamata dall'invito
dell'operatore e dalla conferma dell'iscrizione; `PortaleRepository.create_auth_user_portale` (l'`INSERT` a mano del
BE) si ritira. Se l'email ha già una credenziale, la conferma la usa: la persona entra con la password che ha.

**8. I verbi dell'iscrizione.**
- `anagrafiche.fn_registra_iscrizione(…)`, `SECURITY DEFINER`, **anonimo**: un'eccezione dichiarata al modello
  «una scrittura = un verbo col guard», come i verbi del login (D-P7). Fa, in ordine: il freno per provenienza
  (D-IC-3: un registro suo per provenienza, col passo di `fn_login_freno_passo` e parametri suoi); l'azienda dalla porta (porta sconosciuta o spenta: un codice); l'utility fra le aperte (una sola: quella;
  nessuna: l'iscrizione su quella porta è chiusa); la natura e lo stato; il controllo dei dati come lo farebbero le
  porte di creazione (forma del codice fiscale e della partita IVA dove c'è un validatore, la coerenza del punto 1);
  la riga, con la sostituzione di D-P7; il token. **Non** guarda se il soggetto esiste: la risposta è sempre la
  stessa («ti abbiamo scritto»), e «esiste già» si decide alla conferma.
- `anagrafiche.fn_conferma_iscrizione(…)`, `SECURITY DEFINER`, anonimo: consuma il token (punto 6), blocca la
  domanda, e sotto un lucchetto sulla chiave «stato, identificativo» (due conferme dello stesso codice non creano
  due soggetti, né urtano l'indice a metà) decide:

  | Il soggetto (stato, identificativo) | Che cosa succede |
  | --- | --- |
  | non esiste | **R-1**: il soggetto (`fn_crea_soggetto_pf` o `_pg`, col contatto dell'email confermata), **da verificare**; il cliente sotto l'azienda della porta con l'utility scelta (`fn_crea_cliente`, `p_emittente_soggetto_ruolo_id`), `AT` (D-P6); la credenziale (punto 7); la veste `CLIENTE` accesa sull'azienda (madre della veste). `CONFERMATA` |
  | esiste, verificato, l'email è fra i suoi contatti, **privato** | **R-2** (D-P2, D-P11): già cliente di X, solo la veste su X; cliente solo di Y, un cliente e un conto sotto X con l'utility scelta, e la veste su X. `CONFERMATA` |
  | esiste, verificato, l'email è fra i suoi contatti, **partita IVA**, cliente solo di Y | `RICHIESTA` all'operatore di X (D-P11) |
  | esiste, verificato, l'email è fra i suoi contatti, **partita IVA**, già cliente di X | `RICHIESTA` all'operatore di X (D-IC-4): il contatto non prova il potere di rappresentare la società |
  | esiste ma è da verificare, oppure l'email non è fra i suoi contatti | `RICHIESTA` all'operatore di X (D-P1) |
  | la veste su (credenziale, soggetto, X) è revocata | niente nasce: `RIFIUTATA`, col motivo (la revoca tiene, R-4) |
  | la credenziale dell'email ha una veste su un'altra persona fisica (l'email di famiglia, di un referente) | `RICHIESTA` all'operatore di X (Q-CR-5, Tid 2026-12-06): l'email non basta a dire chi è la persona |

  Il corpo che crea è una madre interna, `fn_applica_conferma_iscrizione(iscrizione_id)`, senza `EXECUTE` per l'app:
  la chiamano la conferma col token, l'approvazione dell'operatore e, quando ci sarà, la strada del provider (D-M9),
  dove l'email è provata da chi la fornisce e il token non c'è. La password, quando la credenziale è nuova, arriva
  con la conferma.
- `anagrafiche.fn_approva_iscrizione(id)` e `fn_rifiuta_iscrizione(id, motivo)`, `SECURITY DEFINER`, per
  l'operatore: livello `TUTTO` sul cliente e l'azienda della domanda nel suo scope. Si approva solo una `RICHIESTA`.
  Approvare crea o aggancia come la tabella sopra; **non** verifica il soggetto, che resta un gesto a parte.

**9. I codici e i pgTAP.**
- I codici nuovi a catalogo con i loro messaggi (porta, iscrizione chiusa, utility non aperta o col PDP, codice
  fiscale incoerente, token non valido, domanda non in richiesta, fattura di un soggetto da verificare, freno). Il
  token scaduto, già usato o inesistente risponde **con lo stesso codice**: la risposta non dice quale dei tre.
- pgTAP che costruiscono ogni caso (regola zero: nessuno itera sui dati): porta spenta; nessuna utility aperta, una,
  due; utility col PDP rifiutata come aperta; codice fiscale incoerente e coerente, stato estero; domanda sostituita
  (il token vecchio non vale più); token scaduto, usato, inesistente (stesso codice); ogni riga della tabella del
  punto 8; due conferme dello stesso codice insieme; veste revocata; la fattura e la ricevuta di un soggetto da
  verificare rifiutate, e emesse dopo la verifica; la finestra dell'identificativo (operatore con tutti i conti
  nella sua azienda: corregge; con un conto su un'altra azienda: no; dopo la prima fattura: solo il SUPER_ADMIN);
  la verifica da un operatore senza conti del soggetto nella sua azienda, rifiutata; la pulizia per stato.

**Garanzie ritirate**

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB |
| --- | --- | --- | --- |
| GR-I-1 | `soggetti.codice_fiscale`, `partita_iva`, `stato_id` | «un identificativo scritto lo cambia solo il SUPER_ADMIN» | da censire in costruzione, uno per uno: chi copia l'identificativo altrove (istantanee di ordini e documenti non fiscali, titoli IVA, il catasto delle istanze) e chi lo usa come chiave stabile; i documenti fiscali **non ne dipendono**, perché la finestra si chiude al primo |
| GR-I-2 | `config.token_monouso.auth_user_id` | «ogni token ha una credenziale» | `fn_stato_veste` (legge per veste: **si adegua** con `identita_id`), `config.fn_cleanup_token_scaduti` (**non ne dipende**: scadenza e uso). Lato BE il censimento lo fa il team |
| GR-I-3 | `script.fn_check_fattura_emettibile` | «l'emissione dipende solo dalla fattura e dalle sue righe» | `vendite.trgfn_fatture_guard_stato` (**non ne dipende**: rende i motivi che riceve), `vendite.fn_ricalcola_riepilogo_iva_fattura` (da leggere in costruzione); lato BE la pipeline di fatturazione, che deve reggere il rifiuto di una fattura del lotto |
| GR-I-4 | `anagrafiche.contatti.email` | «un contatto è un recapito» | da qui un'email fra i contatti di un privato verificato apre da sé un conto con un'altra azienda (R-2): chi scrive un contatto concede di fatto un accesso. Nessun lettore DB cambia; lo dice la guida dei contatti |

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro, 2026-12-03: 14 guide, 3 note)

| Guida o nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **indietro, già dichiarata** (§8.2, la registrazione come stub e solo shop): si riscrive col giro; §3.2 (il freno del login) coerente, l'iscrizione ne riusa il passo |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al giro**: il token di una domanda, non solo di una credenziale; l'accettazione dell'invito diventa un verbo; la madre della credenziale |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), `_identificativo-fiscale` | **contraddette, cambio di modello già deciso** (D-P8, 2026-12-03, revoca in parte la regola del 2026-11-09 e D-T5-3 a): la finestra di correzione; e **indietro**: il segno «da verificare», la coerenza del codice fiscale |
| [generazione-cliente](../../guide/generazione-cliente.md) | **indietro al giro**: un cliente nasce dalla conferma di un'iscrizione, attivo, sotto un soggetto da verificare |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md), `_emittente-del-billing-account` | **indietro al giro**: le utility aperte all'iscrizione; il conto nato senza operatore prende l'azienda della porta, non il gestore globale |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md), `_contatto-predefinito` | **indietro al giro**: GR-I-4; il contatto predefinito nasce dall'email confermata |
| [fatturazione](../../guide/fatturazione.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) | **indietro al giro**: il motivo nuovo dell'emissione (GR-I-3) |
| `gestione-delle-istanze-utility` | coerente: l'istanza fittizia nasce da `fn_crea_cliente` come oggi; un'utility col PDP non si apre (punto 2) |
| `gestione-dei-pagamenti`, `gestione-pratiche`, `messaggi-audit`, `automazione-db`, `pgtap-come-si-scrive-un-test` | coerenti: nominano gli stessi oggetti con regole che il giro non cambia |

`script.fn_login_freno_passo` non lo cita nessuna guida: è un dettaglio del freno, che
`architettura-multi-face-auth` §3.2 descrive senza nominarlo. Detto in chat; decide Tid se va nel «Vedi anche».

**La richiesta al team BE/FE** (si dettaglia dopo l'apply; l'elenco è il punto di partenza, non il confine) ⚠️ *Consolidata il 2026-12-07 nel §5.15.16, che la sostituisce.*
- Le pagine anonime d'iscrizione e di conferma, col throttle per IP ed email accanto al freno del DB, e la risposta
  sempre uguale; la scelta dell'utility quando ce n'è più d'una; i dati anagrafici completi per i privati e le ditte.
- La porta dall'indirizzo, passata ai verbi (gli host ammessi: il DB si fida del BE, il limite scritto del modello).
- L'accettazione dell'invito passa dal verbo che consuma il token; l'invito usa la madre della credenziale e ritira
  `create_auth_user_portale`.
- Il ritiro di `_valida_cf_congruenza` (punto 1).
- La lista delle richieste per l'operatore, con approva e rifiuta; la verifica del soggetto, proposta quando
  l'operatore crea un cliente su un soggetto da verificare; il segno «da verificare» dove il soggetto si mostra.
- Censite chi conta su «ogni token ha una credenziale» (GR-I-2) e chi regge il rifiuto di una fattura del lotto
  (GR-I-3); chi legge `abilita_fattura` e lo stato del cliente prima di fatturare (D-P6: lato DB nessuno).
- Dopo l'apply, il passo 3: il ritiro di `activate-shop` e dello stub `shop/register/check-email/`, e la chiusura
  dell'`INSERT` dell'app sulle vesti.

**Decisioni per Tid** (nate dalla riscrittura; decise il 2026-12-03)

| # | Domanda | Proposta |
| --- | --- | --- |
| D-IC-1 | La coerenza fra codice fiscale e dati anagrafici: solo nell'iscrizione, o anche nel guard dei soggetti, per ogni creazione e modifica (il residuo aperto) | **Anche nel guard**: è la stessa regola, e con la sede nel DB la copia del BE si ritira; altrimenti restano due sedi che rispondono in modo diverso (il BE solo sul sesso, il DB su tutto). Chiude il residuo ✅ **Tid, 2026-12-03: come proposto.** |
| D-IC-2 | Il token: chi lo genera e chi ne calcola l'hash | **Il BE, come oggi per gli inviti**: il DB riceve e confronta solo l'hash, e il token in chiaro non passa mai per il database (né per i parametri di un'istruzione né per i log). L'algoritmo è uno, scritto nella guida dei token ✅ **Tid, 2026-12-03: come proposto.** |
| D-IC-3 | Il freno per provenienza dell'iscrizione | **Un registro suo** (provenienza, domande, freno fino a), col passo di `fn_login_freno_passo` riusato e **parametri suoi**: i registri del login contano fallimenti di una credenziale o di un nome, l'iscrizione conta domande, e un parametro per due significati è il difetto di B4 ✅ **Tid, 2026-12-03: come proposto.** |
| D-IC-4 | Una partita IVA già cliente di X, l'email fra i contatti: la veste nasce da sé? | **No, `RICHIESTA`**: l'argomento di D-P11 vale anche qui. Il contatto non prova il potere di rappresentare la società, e la veste apre i suoi documenti; oggi a dare quella veste è l'invito di un operatore ✅ **Tid, 2026-12-03: come proposto.** |


#### 5.6.6 Q-BE-3 — la credenziale dell'invito del portale (arrivata dal brief anagrafiche, 2026-11-29)

> Spostata qui da [brief-db-revisione-anagrafiche](../work-done/2026/brief-db-revisione-anagrafiche.md) §26.3 (Tid, 2026-11-29), con la
> fase 7 R-BE6 di quel brief. Il motivo: la nascita della credenziale del cliente si progetta in questo brief, col
> giro dell'iscrizione (D-IS-3: «soggetto, cliente, credenziale e veste nascono alla conferma»). Una credenziale che
> nasce dall'invito dell'amministratore e una che nasce dalla conferma di un'iscrizione sono la stessa nascita, e
> vanno progettate una volta. Non è ancora analizzata sul catalogo.

**La domanda del team BE/FE** (2026-11-27, testo intero in quel brief §26.3):
`PortaleRepository.create_auth_user_portale` fa un `INSERT INTO django.auth_user` scritto a mano. È una copia di
`anagrafiche.fn_crea_auth_user` senza il `TRIM` e senza i suoi guard: `E_ADMIN_USERNAME_DUPLICATO`, ed
`E_ADMIN_EMAIL_DUPLICATA` senza distinguere maiuscole. Oggi una corsa fra due inviti arriva come `23505` anonimo. Il
BE ha provato a chiamare la madre, ma il ruolo dell'app **non ha `EXECUTE`** («permesso negato per la funzione
fn_crea_auth_user»), dopo il ritiro del wrapper BE del 2026-11-26. Serve il permesso, oppure una madre del portale.
Il BE resta com'è finché il DB non risponde.

**Che cosa si sa già, in questo brief:**
- la credenziale del portale nasce nella stessa transazione della veste (§4, B7: `_invia_invito_common`), quindi
  non resta mai senza veste, e la sincronizzazione di S59 (§5.1) non la spegne nel mezzo;
- `AuthRepository.crea_auth_user` è ritirato (Tid, 2026-11-26);
- con D-IS-3 **b** la credenziale dell'iscrizione nasce alla conferma, da un verbo del DB.

**Da decidere col giro dell'iscrizione (Tid):** **D-QBE3** — (a) l'`EXECUTE` di `fn_crea_auth_user` all'app,
dichiarato nel loop dei grant (linee-guida-sql §11.8); (b) una madre della credenziale del cliente, che l'invito
dell'amministratore e la conferma dell'iscrizione chiamano tutti e due, con dentro i guard di `fn_crea_auth_user`.
La proposta si scrive con l'analisi del giro, sul catalogo. ✅ **Tid, 2026-12-03: (b)**, con D-P4 (§5.8.3): la madre della credenziale, chiamata dall'invito e dalla
conferma, e il token in una sede sola.

### 5.7 S-T5-a — la credenziale «di un'altra persona» e la ditta individuale (arrivata il 2026-12-01)

Dalla revisione di `anagrafiche` (§20.6 dell'archivio
[brief-db-revisione-anagrafiche-storia](../work-done/2026/brief-db-revisione-anagrafiche-storia.md), giro T5),
portata qui da Tid il 2026-12-01 insieme agli altri residui con un tema proprio.

`E_CREDENZIALE_ALTRA_PERSONA` si decide confrontando `soggetti.id_fiscale_univoco_cf_piva` col codice fiscale passato
(`s.id_fiscale_univoco_cf_piva IS DISTINCT FROM UPPER(TRIM(p_codice_fiscale))`). Per una persona con una ditta
individuale l'identificativo vale «CF P.IVA», e una veste sulla ditta conta come «un'altra persona». Il confronto va
fatto sul codice fiscale. Il segnalato era `fn_crea_operatore_v2`; dal 3c (§5.3.7) il corpo sta in
`anagrafiche.fn_applica_crea_operatore` (letto sulla doc auto-generata il 2026-12-01: il confronto è ancora quello).
Da verificare nell'analisi gli altri punti che confrontano una credenziale con la persona sullo stesso identificativo.

✅ **Tid, 2026-12-06: in L7** (Q-CR-2, §5.15.12): il confronto passa sul codice fiscale, nella madre della credenziale.


### 5.15 La costruzione dell'iscrizione (via di Tid, 2026-12-04)

Il riferimento resta «Che cosa si costruisce» del §5.6.5: qui stanno il piano dei lotti, le domande nate leggendo
il catalogo e, lotto per lotto, ciò che è stato scritto.

#### 5.15.1 I lotti

Un lotto per punto del §5.6.5, nell'ordine delle dipendenze: ogni lotto si prova sullo scratch, Tid lo applica, e
il successivo parte dal catalogo vivo.

| Lotto | Punto | Che cosa | Dipende da |
| --- | --- | --- | --- |
| L1 | 1 | Il BB della coerenza del codice fiscale e il suo ingresso nel guard dei soggetti (D-IC-1) | ~~Q-CF-1 … Q-CF-3~~ (decise il 2026-12-05) |
| L2 | 2 | `aperta_iscrizione` sulle utility gestite, i due guard, «le utility aperte di un'azienda» | — |
| L3 | 3 | `soggetti.da_verificare`, `fn_verifica_soggetto`, il motivo nuovo dell'emissione, la ricevuta | — |
| L4 | 4 | La finestra di correzione dell'identificativo (D-P8, D-P12 c) | L3 |
| L5 | 5 | `anagrafiche.iscrizioni` e la sua scadenza (Q-IS-1: il framework CLEANUP, non un parametro e un job suoi) | L2 |
| L6 | 6 | Il token di una credenziale o di una domanda, `identita_id`, il verbo che lo consuma, il link dell'invito (Q-TK-3), la pulizia col framework CLEANUP (Q-TK-1) | L5 |
| L7 | 7 | La madre della credenziale del cliente | — |
| L8 | 8 | Il freno per provenienza, `fn_registra_iscrizione`, `fn_conferma_iscrizione`, la madre interna, approva e rifiuta | L1 … L7 |
| L9 | 9 | I codici che restano, i pgTAP trasversali, le guide del §5.6.5; la richiesta al team BE/FE | L8 |

#### 5.15.12 Il lotto L7: la madre della credenziale del cliente — che cosa dice il catalogo (letto su dbdev il 2026-12-06; decise il 2026-12-06)

Il punto 7 del §5.6.5, con D-QBE3 (b) e la domanda R-BE6 del team BE (§5.6.6). Analisi, nessuno sviluppo.

**Che cosa c'è**

| Oggetto | Fatto | Che cosa vuol dire per L7 |
| --- | --- | --- |
| `anagrafiche.fn_crea_auth_user` | INVOKER, `EXECUTE` solo del proprietario. Valida username, email e hash (`E_ADMIN_VALIDAZIONE`), rifiuta username (`E_ADMIN_USERNAME_DUPLICATO`) ed email (`E_ADMIN_EMAIL_DUPLICATA`, senza maiuscole via `script.fn_get_auth_user_id_for_email`), inserisce col `TRIM`, `is_active` vero. Nessun lucchetto: fra il controllo e l'`INSERT` due chiamate sulla stessa email arrivano all'indice `ix_auth_user_email_lower_unique` con un `23505` nudo | resta il passo che crea; la madre ci gira attorno |
| I chiamanti di `fn_crea_auth_user` (`prosrc`) | `fn_applica_crea_operatore` (solo se l'email non ha credenziale), `fn_provisiona_dati_di_sviluppo` (gli utenti `dev_*@sviluppo.invalid`) | il cliente oggi **non** passa dal DB: la credenziale la scrive il BE (`create_auth_user_portale`, un `INSERT` suo, R-BE6) |
| `fn_applica_crea_operatore`, passo 1 | **trova o crea** la credenziale dell'email: `fn_get_auth_user_id_for_email`; se c'è, `FOR UPDATE` sulla riga di `auth_user`, `E_CREDENZIALE_GIA_OPERATORE`, `E_CREDENZIALE_ALTRA_PERSONA` (una veste della credenziale su una persona fisica diversa), `riusata`; altrimenti `fn_crea_auth_user`. Il consenso al riuso (`p_riusa_auth_user_id`, `E_CREDENZIALE_DA_CONFERMARE`, con username e vesti da `script.fn_get_credenziale_per_email`) viene **dopo** il soggetto | è la **prima copia** di ciò che la madre del cliente deve fare: la madre è la seconda, quindi si estrae (regola del 2) |
| `E_CREDENZIALE_ALTRA_PERSONA` | confronta `soggetti.id_fiscale_univoco_cf_piva` col codice fiscale passato (flusso A) o l'id del soggetto (flusso B), sulle vesti dei soggetti `tipo_soggetto_id = 'PF'`. La ditta individuale (`DI`) è `PF`, e il suo identificativo vale «CF P.IVA»: la veste sulla ditta della stessa persona conta come «un'altra persona» | è S-T5-a (§5.7), sia nel flusso A sia nel B. Il confronto giusto è sul `codice_fiscale` |
| `anagrafiche.fn_invita_veste` | `DEFINER`, app: guard sul tipo e sull'azienda (`fn_guard_gestione_veste`), la porta principale, poi `fn_crea_veste` spenta. Riceve **`p_auth_user_id`**: la credenziale la trova o la crea il BE prima di chiamarlo | la madre entra qui: l'invito riceve l'email, non la credenziale |
| Il consenso al riuso, fuori dall'operatore | il DB non lo chiede: `fn_invita_veste` non ha `p_riusa_auth_user_id`. La guida `architettura-multi-face-auth` §3.1 lo scrive come regola di ogni veste («creare una veste su un'email che ha già una credenziale riusa quella, ma non in silenzio») | per il cliente la regola oggi la tiene, se la tiene, solo il BE: Q-CR-3 |
| `script.fn_applica_crea_utente_tecnico` | un suo `INSERT INTO django.auth_user`, senza email, con la password inutilizzabile `'!' \|\| md5(…)` (la convenzione di Django) | non è una credenziale di una persona e non passa da `fn_crea_auth_user` (che vuole l'email); la password inutilizzabile però serve anche all'invito del cliente: Q-CR-4 |
| `django.auth_user` | l'app ha `INSERT`, `SELECT`, `UPDATE`; niente RLS, niente trigger | chiudere l'`INSERT` dell'app è il passo 8 della testata (dopo `activate-shop`), non L7 |
| `config.credenziali` | la riga dello stato della credenziale; nessun verbo la crea alla nascita (la scrivono i verbi del login e del blocco) | non riguardata: la madre non la tocca |

**Che cosa ne segue, senza decisioni nuove**
- Il lucchetto: la madre serializza le nascite sulla **chiave dell'email** (`lower(btrim(email))`) prima di cercare la
  credenziale. Così due inviti, o un invito e una conferma, sulla stessa email non arrivano al `23505`: il secondo
  aspetta e trova la credenziale del primo. È la corsa che il team BE ha segnalato (R-BE6).
- La madre è interna: nessun `EXECUTE` per l'app, come `fn_crea_auth_user` e `fn_crea_veste`. La chiamano i verbi
  (l'operatore, l'invito, in L8 la conferma) e i dati di sviluppo; entra nelle tre sedi delle riservate.
- `fn_invita_veste` con l'email cambia firma, e il BE oggi chiama quella con la credenziale: la firma nuova nasce
  **accanto** alla vecchia, e la vecchia si ritira quando il BE passa (si consolida in L9). Prima cambia il DB.
  La firma nuova rende la veste, la credenziale e `riusata`: oggi rende solo la veste, e il BE sceglie il tipo del
  token (invito o attivazione cross) da `riusata` (verifica del 2026-12-06).
- `fn_invita_veste` invita anche il fornitore (`FORNITORE_PORTALE`): la madre è la nascita della credenziale di
  **ogni** veste invitata, non solo del cliente, e vale per tutte e due.
- Con Q-CR-2 e Q-CR-3 (a) l'invito ha **due rifiuti nuovi**, `E_CREDENZIALE_ALTRA_PERSONA` ed
  `E_CREDENZIALE_DA_CONFERMARE`: sono regole nuove, non garanzie ritirate, e vanno nella richiesta al team BE/FE.
- ~~Nell'operatore cambia l'ordine dei rifiuti~~ ⚠️ *Corretto alla costruzione, 2026-12-06*: con Q-CR-5 l'«altra
  persona» non sta nella madre, e l'operatore chiama il suo guard dopo `E_CREDENZIALE_GIA_OPERATORE`, come oggi.
  L'ordine dei rifiuti non cambia (`E_CREDENZIALE_GIA_OPERATORE`, `E_CREDENZIALE_ALTRA_PERSONA`, il consenso).
- La conferma dell'iscrizione (L8) **non** chiede il consenso: il token prova che l'email è di chi conferma, e il
  consenso è il suo (punto 7: «se l'email ha già una credenziale, la conferma la usa»).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-CR-1 | **La forma della madre.** | Una funzione interna, `anagrafiche.fn_applica_credenziale_dell_email(email, codice fiscale della persona, username, hash, nome, cognome)` → `(auth_user_id, riusata)`: il lucchetto sull'email, trova o crea (con `fn_crea_auth_user`), `E_CREDENZIALE_ALTRA_PERSONA` dove si sa dire. Il passo 1 di `fn_applica_crea_operatore` passa alla madre nello stesso giro (la copia si ritira); `E_CREDENZIALE_GIA_OPERATORE` resta dell'operatore, perché riguarda solo lui ✅ **Tid, 2026-12-06: come proposto.** ⚠️ *Corretta da Q-CR-5: `E_CREDENZIALE_ALTRA_PERSONA` non sta nella madre, ma in un building block suo, chiamato dall'operatore e dall'invito.* |
| Q-CR-2 | **S-T5-a in L7.** Con la madre il confronto «un'altra persona» sta in un posto solo | **Sì, qui**: il confronto passa sul `codice_fiscale` delle vesti su persone fisiche, contro il codice fiscale della persona (operatore, flusso A: quello passato; flusso B e invito: quello del soggetto, se è `PF`). Senza codice fiscale da confrontare (una società, uno straniero senza codice) non si sa dire, e decide il consenso. I testi di `E_CREDENZIALE_ALTRA_PERSONA` («come operatore») diventano generali. Chiude la decisione aperta 9 della testata ✅ **Tid, 2026-12-06: come proposto**, S-T5-a si costruisce in L7. |
| Q-CR-3 | **Il consenso al riuso nell'invito del cliente.** La guida lo dà per ogni veste, il DB lo chiede solo all'operatore | **(a)** `fn_invita_veste` riceve anche `p_riusa_auth_user_id` e chiede il consenso come l'operatore: la regola del consenso diventa un building block (la seconda copia), chiamato dall'operatore e dall'invito, e la guida resta vera. (b) Riuso in silenzio per il cliente: la guida si corregge, ed è un cambio di modello ✅ **Tid, 2026-12-06: (a).** |
| Q-CR-4 | **Username e password della credenziale nuova di un cliente.** Nell'iscrizione nessuno sceglie lo username, e all'invito la password non c'è ancora | Lo username, se chi chiama non lo passa, è l'email minuscola e senza spazi, lo stesso per invito e conferma (l'operatore continua a passare il suo). La password, se non arriva (l'invito), è **inutilizzabile**: la sceglie la persona dal link. La convenzione di Django («`!` e un valore a caso») diventa un building block, usato anche dall'utente tecnico (regola del 2) ✅ **Tid, 2026-12-06: come proposto.** ⚠️ *Lo username uguale all'email non regge sempre: Q-CR-7.* |
| Q-CR-5 | **`E_CREDENZIALE_ALTRA_PERSONA` nella conferma dell'iscrizione** (nata dalla verifica del 2026-12-06). Con Q-CR-1 il controllo sta nella madre, e la madre la chiama anche la conferma (L8). Caso: l'email di famiglia, o quella di un referente, la cui credenziale ha già una veste su un'altra persona fisica. La conferma anonima va in errore, la transazione torna indietro, il token resta buono, e la tabella del punto 8 del §5.6.5 non ha una riga per questo caso | **Il controllo esce dalla madre** e diventa un building block, chiamato dall'operatore e dall'invito; nella conferma il caso è una riga in più della tabella del punto 8: **`RICHIESTA` all'operatore** dell'azienda, come ogni caso in cui l'email non basta a dire chi è la persona. ✅ **Tid, 2026-12-06: come proposto.** |
| Q-CR-6 | **La persona fisica senza codice fiscale** (nata dalla verifica del 2026-12-06). Q-CR-2 dice «senza codice fiscale decide il consenso». Oggi invece si rifiuta: nel flusso B il confronto è sul soggetto, che c'è anche senza codice; nel flusso A una veste su una persona fisica senza codice risulta «diversa» (`IS DISTINCT FROM NULL` è vero). Con Q-CR-2 così com'è scritta, tutti e due i casi passano al consenso: si allenta anche per gli stranieri senza codice, non solo per la ditta individuale | **Il confronto sul codice fiscale quando ce l'hanno tutte e due; altrimenti sul soggetto, come oggi.** Due soggetti diversi senza codice restano due persone; la ditta individuale, che il codice ce l'ha, è la stessa persona. Così GR-I-5 allenta solo il caso della ditta ✅ **Tid, 2026-12-06: come proposto.** |
| Q-CR-7 | **Lo username di default** (nata dalla verifica del 2026-12-06). `username` è `varchar(150)`, l'email `varchar(254)`: un'email più lunga di 150 caratteri non entra (`22001`). E `auth_user_username_key` è unico e distingue le maiuscole: l'email può essere già lo username di un'altra credenziale, e la conferma anonima risponde `E_ADMIN_USERNAME_DUPLICATO` senza via d'uscita. Allargare la colonna a 254 non è la strada: `django.auth_user` è di Django (il suo modello dice 150, e lo schema lo scrive il suo `migrate`, dopo Liquibase), e cambiarla vuol dire un modello utente del BE | **Lo username di default è l'email solo se entra e se è libero; altrimenti un nome derivato**: l'email tagliata con un suffisso che lo rende unico, entro i 150. La regola sta nel building block di Q-CR-4, e nessuno la vede se il login avviene con l'email. Da chiedere al team BE/FE: il login di una porta usa lo username o l'email ✅ **Tid, 2026-12-06: come proposto.** |

**Garanzie ritirate**

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB |
| --- | --- | --- | --- |
| GR-I-5 | `E_CREDENZIALE_ALTRA_PERSONA` (con Q-CR-2) | «una credenziale con una veste su un altro soggetto persona fisica non diventa operatore di questo» | nessun lettore DB: il codice lo solleva solo `fn_applica_crea_operatore`. Allenta il caso del titolare di una ditta individuale, che resta la stessa persona. ⚠️ *Verifica del 2026-12-06*: con Q-CR-2 così com'è scritta, il codice smette di fermare anche la persona fisica senza codice fiscale (passa al consenso). Con Q-CR-6 (Tid, 2026-12-06: senza codice fiscale si confronta il soggetto, come oggi) resta il solo caso della ditta |

**Le guide** (`scripts/guide_coinvolte.py` su `fn_crea_auth_user`, `fn_get_auth_user_id_for_email`,
`config.credenziali`, `fn_applica_crea_operatore`, `fn_crea_operatore`, `fn_accetta_invito_veste`, 2026-12-06)

| Guida o nota | Esito |
| --- | --- |
| `risorse-umane-e-accessi` | **indietro al lotto**: `fn_crea_auth_user` «la chiama solo la funzione dell'operatore»; la madre, l'invito che riceve l'email, `E_CREDENZIALE_ALTRA_PERSONA` sul codice fiscale. ✅ *Aggiornata con L7, 2026-12-06* |
| `architettura-multi-face-auth` | §3.1 (il consenso per ogni veste): **coerente** per l'invito, con Q-CR-3 (a) decisa il 2026-12-06; **indietro per L8**: la conferma dell'iscrizione riusa la credenziale senza consenso (punto 7 del §5.6.5, il token prova l'email), e la guida lo dirà come eccezione; §8.1 punto 2 («crea o riusa la credenziale»): **indietro**, ora lo fa il DB, anche per il fornitore. ✅ *§3.1 e §8.1 aggiornati con L7, 2026-12-06* (l'eccezione della conferma si scrive con L8) |
| `architettura-permessi-e-autorizzazioni` | coerente: l'invito resta il verbo col guard, prima di scrivere; la madre è interna come `fn_crea_veste` |
| `_ultimo-super-admin` | non riguardata: nomina `config.credenziali` per il blocco, che la madre non tocca |

`anagrafiche.fn_applica_crea_operatore` non lo cita nessuna guida: è la primitiva interna del verbo, che le guide
descrivono col nome del verbo. Non manca una guida.

Rilanciato dalla verifica del 2026-12-06 anche su `fn_invita_veste`, `fn_crea_veste`, `fn_get_credenziale_per_email`,
`fn_applica_crea_utente_tecnico`, `fn_provisiona_dati_di_sviluppo`: le stesse tre guide, nessuna persa. Gli orfani
sono quattro, e nessuno è inutilizzato (orfano vuol dire «nessuna guida lo cita», non «nessuno lo chiama»):

- `fn_applica_crea_operatore`: lo chiamano `fn_crea_operatore`, `fn_crea_primo_amministratore`,
  `fn_provisiona_dati_di_sviluppo`, la fixture `dbops.fn_pgtap_fixture_crea_operatore`;
- `script.fn_get_credenziale_per_email`: lo chiama `fn_applica_crea_operatore`, e l'app lo esegue per il dialogo di
  conferma del riuso;
- `script.fn_applica_crea_utente_tecnico`: lo chiamano `script.fn_crea_utente_tecnico` e la sua fixture pgTAP;
- `anagrafiche.fn_provisiona_dati_di_sviluppo`: lo chiama il comando `provision_utenti_sviluppo` del BE.

Sono primitive interne o strumenti di sviluppo, che le guide descrivono col nome del verbo: non manca una guida, e
nessuno si ritira.

**Che cosa si scriverà** (decise il 2026-12-06; col via e il range di Tid)
- La madre; il building block del consenso (Q-CR-3 a), quello dell'«altra persona» (Q-CR-5: codice fiscale se
  tutte e due lo hanno, altrimenti il soggetto, Q-CR-6), quello della password inutilizzabile e dello username di
  default (Q-CR-4, Q-CR-7: l'email se entra nei 150 caratteri ed è libera, altrimenti l'email tagliata con un
  suffisso che la rende unica).
- `fn_applica_crea_operatore`: il passo 1 dalla madre, il consenso dal building block.
- `fn_invita_veste` con l'email, accanto alla firma di oggi; rende veste, credenziale e `riusata`.
- `fn_applica_crea_utente_tecnico` e `fn_provisiona_dati_di_sviluppo` sui building block, dove li toccano.
- I testi di `E_CREDENZIALE_ALTRA_PERSONA` **ed `E_CREDENZIALE_DA_CONFERMARE`** nei due CSV (tutti e due parlano
  dell'operatore, e con Q-CR-3 (a) li solleva anche l'invito); la postura (le tre sedi delle riservate).
- pgTAP: nuova e riusata; due nascite sulla stessa email insieme (una crea, l'altra riusa, nessun `23505`), che in
  una transazione sola non si prova: la prima nascita da una seconda sessione con `dblink` (installato, già usato dai
  test di `maintenance/`), la seconda con un `lock_timeout` breve, che deve aspettare il lucchetto;
  la ditta individuale e il privato della stessa persona (non è «un'altra persona»); due persone fisiche diverse
  (lo è); due persone fisiche senza codice fiscale su soggetti diversi (lo è, Q-CR-6) e sullo stesso soggetto (non
  lo è); una veste solo su una società (decide il consenso); la conferma con l'email di un'altra persona
  (`RICHIESTA`, Q-CR-5: in L8); il consenso dell'invito; username e password di default, con l'email più lunga di
  150 caratteri e con l'email già usata come username da un'altra credenziale (Q-CR-7). Si adeguano `test-crea-operatore-riusa-credenziale-v1`, `test-fn-crea-auth-user`,
  `test-credenziale-email-unica-v1`, `test-fn-crea-veste-e-invito-v1`.
- Le guide qui sopra.

**Richiesta al team BE/FE** (L7; si consolida con L9) ⚠️ *Consolidata il 2026-12-07 nel §5.15.16, che la sostituisce.*
- `PortaleRepository.create_auth_user_portale` si ritira: l'invito chiama `fn_invita_veste` con l'email (e, con
  Q-CR-3 a, la credenziale confermata), che trova o crea la credenziale. Il tipo del token (invito o attivazione
  cross) si sceglie da `riusata`, che la firma nuova rende.
- L'invito ha due rifiuti nuovi: `E_CREDENZIALE_DA_CONFERMARE` (il dialogo di conferma, come per l'operatore, con
  `script.fn_get_credenziale_per_email`) ed `E_CREDENZIALE_ALTRA_PERSONA`.
- Vale per il cliente **e per il fornitore**: censire chi conta su «la credenziale di una veste invitata la crea il
  BE» e sullo username che il BE sceglie oggi.
- ~~Per Q-CR-7: il login delle porte usa lo username o l'email?~~ L'email, com'è oggi (Tid, 2026-12-07; §5.15.16 punto 14).

**L7 costruito** (2026-12-06, range `20261206-37` … `47`, l'altra sessione ferma)

| changeSet | Che cosa |
| --- | --- |
| `20_code/script/…-37` | `script.fn_password_inutilizzabile()`: la convenzione di Django, «`!`» e un valore a caso |
| `20_code/script/…-38` | `script.fn_username_di_default(email)`: l'email minuscola se entra nei 150 caratteri ed è libera; altrimenti l'email tagliata a 141 con `-` e 8 caratteri di md5, fino a 100 tentativi (Q-CR-7) |
| `20_code/anagrafiche/…-39` | `anagrafiche.fn_credenziale_di_altra_persona(auth_user, soggetto, codice fiscale)`: il predicato; codice fiscale se ce l'hanno tutte e due le persone, altrimenti il soggetto (Q-CR-2, Q-CR-6) |
| `…-40` | `anagrafiche.fn_guard_credenziale_stessa_persona(…, email, porta)`: `E_CREDENZIALE_ALTRA_PERSONA` (Q-CR-5) |
| `…-41` | `anagrafiche.fn_guard_riuso_credenziale_confermato(email, trovata, riusa, porta)`: il blocco del consenso, spostato com'era dall'operatore (Q-CR-3 a) |
| `…-42` | la madre `anagrafiche.fn_applica_credenziale_dell_email(email, username, hash, nome, cognome)` → `(auth_user_id, riusata)`: lucchetto advisory sull'email normalizzata, `FOR UPDATE` sulla credenziale trovata, `fn_crea_auth_user` coi default (Q-CR-1, Q-CR-4) |
| `…-43` | `fn_applica_crea_operatore`: il passo 1 dalla madre, i due guard; le copie ritirate (`v_vesti`, il blocco del consenso). Gli id della credenziale su `identita_digitali.auth_user_id%TYPE` |
| `…-44` | `anagrafiche.fn_invita_veste(email, soggetto_ruolo, ruolo, emittente, riusa, nome, cognome)` → `(identita_id, auth_user_id, riusata)`, DEFINER, accanto alla firma di oggi (sette argomenti, senza DEFAULT: nessuna chiamata ambigua) |
| `20_code/script/…-45`, `20_code/anagrafiche/…-46` | `fn_applica_crea_utente_tecnico` e `fn_provisiona_dati_di_sviluppo` sulla password inutilizzabile (le copie ritirate) |
| `90_end/…-47` | la madre riservata: le tre sedi (questo forward, `v_fn_riservate` nel loop `20260205-41`, `provision_zeroerp.sql`) |

Anche: le note dei due codici in `codici_errore.csv` e i testi italiani in `messaggi_errore.csv` (generali, non più
«come operatore»); il pgTAP nuovo `anagrafiche/test-credenziale-dell-email-v1` (17 test: nuova e riusata, il consenso
dell'invito, l'altra persona, la ditta individuale, la persona senza codice fiscale su soggetti diversi e sullo stesso,
username e password di default, il lucchetto con `dblink`, la postura); `script/test-fn-get-credenziale-per-email-v1`
adeguato (il presidio sul testo ora guarda il guard, chiamato da operatore e invito); le pagine manuali di
`fn_crea_operatore`, `fn_applica_crea_operatore`, `fn_crea_auth_user`, `fn_get_credenziale_per_email`; le due guide.

**La prova** (`scripts/prova_changeset.py`, scratch, 2026-12-06): gli undici changeSet in testa, catalogo uguale prima e
dopo il `ROLLBACK`; il test nuovo 17/17, ma il test 14 (il lucchetto) sullo scratch si salta, perché manca
`myapp.dblink_log_connection`: si prova davvero su dbdev col runner. Verdi coi changeSet in testa i vicini:
riusa-credenziale (20), fn-crea-auth-user (7), credenziale-email-unica (9), crea-veste-e-invito (15),
fn-crea-operatore (12), primo-amministratore (18), area-accessi (18), vesti-sync (14), risorsa-umana-gia-presente (8),
processo-vivo (26), definer-senza-public (5), porte-url-principale (22), fn-get-credenziale-per-email (9).
`test-credenziale-di-sistema-v1`: due rossi preesistenti, uguali senza e con L7. I quattro test che l'analisi dava da
adeguare sono verdi senza modifiche: il comportamento dell'operatore non cambia.

**L'apply** (Tid, 2026-12-06): `20261206-37` … `48` applicati su dbdev; pgTAP verdi col runner, compreso il test 14
di `test-credenziale-dell-email-v1` (il lucchetto con `dblink`, che sullo scratch si saltava) e
`test-crea-primo-amministratore-v1` 21/21; doc auto-generata rigenerata (le sei pagine nuove: la madre, i due guard,
il predicato, username e password di default). Resta il commit.

**Da aggiungere alla richiesta al team BE/FE** (dalla costruzione) ⚠️ *Consolidata il 2026-12-07 nel §5.15.16, che la sostituisce.*
- Le note di `E_CREDENZIALE_ALTRA_PERSONA` ed `E_CREDENZIALE_DA_CONFERMARE` sono cambiate in `codici_errore.csv`: si
  rigenera `error_policies_generated.py`.
- La firma vecchia di `fn_invita_veste` (quattro argomenti, la credenziale) si ritira in L9, quando il BE è passato.

**Dalla verifica di L7** (`/verifica-db`, 2026-12-06)
- **Q-CR-8 — il primo amministratore senza password.** Con Q-CR-4 `fn_applica_crea_operatore` non rifiuta più
  username e password mancanti su un'email nuova: la madre mette lo username di default e una password
  inutilizzabile. Per l'operatore va bene (la veste nasce spenta e la accende l'invito). Ma
  `fn_crea_primo_amministratore` passa dalla stessa primitiva e **accende subito** la veste, senza invito: chiamato
  senza `p_password_hash` crea un SUPER_ADMIN che non può entrare, e il verbo non si riapre più
  (`E_PRIMO_AMMINISTRATORE_GIA_PRESENTE`). Il reset della password di Django salta le credenziali con password
  inutilizzabile. Prima di L7 lo fermava `fn_crea_auth_user` (`E_ADMIN_VALIDAZIONE`). Q-CR-4 diceva «l'operatore
  continua a passare il suo», e la costruzione ha esteso il default a tutti i chiamanti della primitiva. Proposta:
  il verbo del primo amministratore chiede username e password da sé, prima della primitiva (`E_ADMIN_VALIDAZIONE`,
  com'era), con un pgTAP che costruisce la chiamata senza password; l'operatore resta col default. Da decidere: se
  vale anche per l'operatore (cioè il default della password solo per l'invito, come diceva Q-CR-4).
  ✅ **Tid, 2026-12-06: 1 + (a)**: il primo amministratore li esige, l'operatore resta col default (la password la
  sceglie dal link dell'invito). Costruita in `20_code/anagrafiche/20261206-48`: il controllo sta **dopo** la
  primitiva, sul suo esito `riusata` (deciso dalla madre sotto il lucchetto), e vale solo per la credenziale nuova;
  su quella riusata la password non serve. pgTAP `test-crea-primo-amministratore-v1` 19-21 (senza password, senza
  username, non nasce niente) e il 17 che riusa senza password; rossi con L7 senza il `48`, verdi con. Pagina
  manuale e `risorse-umane-e-accessi` §Il primo amministratore aggiornate.

#### 5.15.13 Ciò che i lotti chiusi lasciano a L8 e L9 (raccolto il 2026-12-06)

I lotti L1 … L6 sono nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) (§5.15.2-§5.15.11, spostati il 2026-12-06). Qui resta ciò che serve ancora.

**Per L8**
- La fixture `dbops.fn_pgtap_segna_da_verificare(soggetto)` accende il segno «da verificare» come farà la conferma: i pgTAP di L8 passano dal verbo vero (archivio §5.15.4).
- La scadenza della domanda in attesa è quella del suo token, e la scrive il verbo; confermata o rifiutata, `esito_at` + 30 giorni (archivio §5.15.10).
- Il token si consuma con `config.fn_consuma_token(hash, tipi, ip)`, interna, che risponde zero righe quando il token non vale: il verbo risponde `E_TOKEN`. Il token di una domanda lo scrive solo il DB, con un tipo suo (archivio §5.15.11).

**I debiti aperti del lotto L6**

**Debito dichiarato: il ponte del JSON** (Q-TK-2). Il trigger `a01`, la funzione e
`chk_token_monouso_veste_come_meta` si ritirano in un changeSet quando il backend scrive `identita_id` e smette di
scrivere la chiave nel JSON; nello stesso changeSet la chiave esce dalle righe.
**Debito residuo: chi consuma ancora da sé.** Il reset della password consuma il token con l'`UPDATE` del
backend, e l'app ha ancora tutto il DML della tabella. Il consumo in un punto solo vale per l'invito (con la
richiesta qui sotto) e per la conferma della domanda (L8); il reset ha bisogno di un suo verbo, che decide Tid
quando chiudere il DML dell'app.
**Il limite dichiarato del lotto L4**: V-L4-3, il «secondo padre» (archivio §5.15.8), è scritto in `soggetti-e-ruoli-anagrafici` e in `_identificativo-fiscale`; si apre quando un lavoro riprende la gerarchia dei billing account.

**Le richieste al team BE/FE dei lotti chiusi** (si consolidano con L9; ciascuna com'era nel suo lotto) ⚠️ *Consolidata il 2026-12-07 nel §5.15.16, che la sostituisce.*

**Lotto L2**: il segno «aperta all'iscrizione» nella riga
dell'utility gestita dell'emittente (lettura e scrittura) e i due codici nuovi; il modulo d'iscrizione legge
`fn_utility_aperte_iscrizione` dopo `fn_porta_dell_indirizzo`.

**Lotto L3**: il segno «da verificare» dove il soggetto si mostra
(scheda, liste, la scelta del cliente); il gesto «Verifica» sulla scheda del soggetto, proposto da
`fn_check_verifica_soggetto` e nascosto senza il livello `TUTTO`, che chiama `fn_verifica_soggetto`; la proposta
della verifica quando l'operatore crea un cliente su un soggetto da verificare; i quattro codici nuovi; la pipeline
del lotto, che regge il rifiuto di una fattura (GR-I-3); chi scrive `shop.ricevute`, quando ci sarà, riceve
`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`. ⚠️ (2026-12-06, dal pre-commit del lotto L1): la chiave
`anagrafiche.soggetti.verifica_reason.senza_conto_azienda`, che `fn_check_verifica_soggetto` emette, manca dai
locales `it.json`/`en.json`: `check-i18n-keys` è rosso finché il FE non la aggiunge.

**Lotto L1**:
- **si ritira la copia del BE** (D-IC-1): `SoggettiService._valida_cf_congruenza` (`soggetti_service.py`, la
  creazione) e il ramo `valida_cf_congruenza_it` della validazione dei campi nello stesso service; poi
  `cf_validator_it.valida_cf_congruenza_it`, se non ha altri chiamanti;
- i cinque codici nuovi, ciascuno col `campo` (`cognome`, `nome`, `data_nascita`, `sesso`, `comune_id`) da mettere
  sul campo del modulo; la classe è `DATO_ERRATO`;
- il censimento dei test e delle fixture Django che creano o modificano persone fisiche italiane con un codice
  fiscale scritto a mano (otto file in `tests/db/`, più i `services` e le `api` di anagrafiche, amm_software,
  portale, core): ciascuno prende un codice coerente;
- `cf_validator_it.genera_cf_it` (il calcolo proposto nel modulo) è una seconda copia della regola delle quattro
  parti: da decidere col BE se legge le funzioni del DB.

**Lotto L4**: il form spegne i tre campi per la stessa regola,
che ora dipende dal soggetto, e chiede la check per spiegare il motivo; il messaggio di
`E_SOGGETTO_ID_FISCALE_IMMUTABILE` cambia; i codici nuovi dei motivi; censire nel BE chi legge codice fiscale,
partita IVA o stato del soggetto contando sul fatto che **solo il SUPER_ADMIN li cambia** (GR-I-1).

**Lotto L4, la correzione della verifica**:

1. i tre codici nuovi (`E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`, `_ALTRA_AZIENDA`, `_GERARCHIA_CONTI`), con il
   campo nel contesto, e le `reason_key`
   `anagrafiche.soggetti.correzione_id_fiscale_reason.{documento_fiscale, altra_azienda, gerarchia_conti}` nei
   locales (come per `verifica_reason.senza_conto_azienda` di L3, `check-i18n-keys` è rosso finché mancano: il
   cancello gira in `CI-Frontend` sul prossimo push FE, non al lotto L9);
2. il messaggio di `E_SOGGETTO_ID_FISCALE_IMMUTABILE` cambiato (1465);
3. il form: i tre campi si accendono per l'operatore col livello `TUTTO` dentro la finestra (la regola è la
   stessa di `dbops.fn_non_editable_fields`); per spiegare un campo spento si legge
   `anagrafiche.fn_check_correzione_id_fiscale(soggetto)`;
4. il censimento BE di chi conta su «solo il SUPER_ADMIN cambia codice fiscale, partita IVA o stato» (GR-I-1).

**Lotto L6**:
- `apps/core/services/invito_veste.py`, `attiva_veste`: al posto di `svc.consume` + `repo.attiva_identita`
  (`apps/core/db/auth_repository.py`), `SELECT * FROM anagrafiche.fn_accetta_invito_veste(<hash>, <porta.token_tipi>,
  <porta.ruoli>, <ip>)`, nella stessa `transaction.atomic()` della password. La validazione prima del consumo resta
  (una password rifiutata non brucia il link). Il verbo risponde `E_TOKEN` per ogni rifiuto: il BE sceglie se
  rimapparlo sul codice della porta.
- `apps/core/db/token_repository.py`: `create` scrive `identita_id` in colonna e non più in `meta`;
  `invalidate_for_identita` filtra su `identita_id`; `extract_identita_id_from_token_meta`
  (`apps/core/services/auth_helpers.py`) si ritira. Dopo, il DB ritira il ponte.
- GR-I-2: censire chi conta su «ogni token ha una credenziale» (`TokenService.validate`, `consume`, i lettori di
  `auth_user_id`). Il token di una domanda lo scrive solo il DB (L8), con un tipo suo.
- Quando `attiva_veste` passa dal verbo, il DB toglie all'app l'`EXECUTE` di `anagrafiche.fn_accendi_veste`.
- La nota di `E_TOKEN` in `config/codici_errore.csv` è quella di un codice AI ritirato, e la copia
  `error_policies_generated.py`: va riscritta («il token monouso non vale: scaduto, usato, inesistente o di un altro
  tipo; la risposta non dice quale») e il file rigenerato, nello stesso giro.

#### 5.15.14 Il lotto L8: i verbi dell'iscrizione — che cosa dice il catalogo (letto su dbdev il 2026-12-06)

Il punto 8 del §5.6.5, sul catalogo vivo dopo L1 … L7. Analisi, nessuno sviluppo: le domande vanno a Tid (Q-L8-1 …
Q-L8-9; tutte decise il 2026-12-06), poi il via e il range.

**Che cosa c'è**

| Oggetto | Fatto | Che cosa vuol dire per L8 |
| --- | --- | --- |
| `anagrafiche.iscrizioni` (L5) | la domanda: porta e azienda (FK composita), utility gestita (FK composita), email minuscola (`varchar(254)`), natura, stato, identificativo nella forma di `fn_identificativo_fiscale_forma`, i dati dichiarati, `referente`, lo stato e l'esito con i loro `CHECK`, `cleanup_at`; `uq_iscrizioni_in_attesa` parziale (`porta, email, stato, cf, piva`, `NULLS NOT DISTINCT`, solo `IN_ATTESA`); RLS in lettura per l'operatore dell'azienda, nessuna scrittura dell'app | la tabella è pronta: la riscrittura di D-P7 è un `INSERT … ON CONFLICT` su quell'indice |
| `config.token_monouso` (L6) | `chk_token_monouso_di_chi`: una credenziale **o** una domanda; `fk_token_monouso_iscrizione` con `ON DELETE CASCADE`; il tipo è testo libero; nessun tipo di domanda in uso | il token della domanda ha un tipo suo, e cancellare la domanda cancella il suo token |
| `config.fn_consuma_token(hash, tipi, ip)` | INVOKER, interna; un `UPDATE … RETURNING` solo: zero righe se il token non vale | la conferma la chiama come `fn_accetta_invito_veste`, e risponde `E_TOKEN` |
| `anagrafiche.fn_accetta_invito_veste` | DEFINER, anonimo, `EXECUTE` dell'app: consuma, accende, `E_TOKEN` per ogni rifiuto | è la forma da seguire per la conferma |
| `script.fn_registra_tentativo_login`, `script.fn_login_freno_passo`, `script.fn_login_parametri` | due registri per provenienza (credenziale, nome tentato), il passo del freno puro («dopo **un** fallimento»), cinque parametri `login_*` letti fail-loud; il conteggio lo azzera il **successo** (`fn_azzera_tentativi_credenziale`) o la fine del blocco; la scadenza delle righe dalla regola CLEANUP_AT | il passo si riusa (D-IC-3); l'iscrizione non ha un successo che azzeri: vedi F-2 |
| `anagrafiche.fn_crea_soggetto_pf`, `_pg` | INVOKER, `EXECUTE` dell'app; creano il contatto predefinito con `p_email` e nominativo «cognome nome» o la **ragione sociale**; il doppione d'identificativo arriva come errore parlante (catturano il `23505`) | il referente dichiarato non ha dove entrare: F-6 |
| `anagrafiche.fn_crea_cliente` → `fn_crea_billing_account` | con `p_emittente_soggetto_ruolo_id`: **senza** utente in sessione il collegamento appena nato passa all'azienda chiesta; **con** un utente in sessione il conto è dell'azienda di chi agisce, e un'azienda diversa è `E_SCRIPT_CHIAMATA_NON_VALIDA` | F-1 |
| `anagrafiche.trgfn_billing_account_guard_admin_globale` | solo con un utente in sessione: vuole che possa creare un conto | F-1 |
| `anagrafiche.trgfn_soggetti_guard_cf_coerente` (L1) | il SUPER_ADMIN in sessione scrive anche un codice incoerente (Q-CF-3) | la coerenza dei dati della domanda la controlla `fn_registra_iscrizione` alla nascita: l'approvazione di un SUPER_ADMIN non la salta |
| `anagrafiche.fn_applica_credenziale_dell_email` (L7) | interna; lucchetto advisory sull'email normalizzata; trova o crea; senza password, una inutilizzabile | la conferma la chiama; la regola della password è F-4, F-5 |
| `anagrafiche.fn_credenziale_di_altra_persona` (L7) | la regola dell'«altra persona», sul codice fiscale quando c'è | l'ultima riga della tabella del punto 8 (Q-CR-5) la legge così com'è |
| `anagrafiche.fn_crea_veste` (E-3) | INVOKER, `EXECUTE` del solo proprietario, nessun permesso; azienda, conto, unicità e revoca li giudicano i guard della tabella | la madre interna la chiama, accesa o spenta |
| `script.fn_porta_dell_indirizzo`, `anagrafiche.fn_utility_aperte_iscrizione` (L2, giro delle porte) | la porta accesa di un indirizzo; le utility aperte di un'azienda | i primi due passi di `fn_registra_iscrizione` |
| `anagrafiche.soggetti.id_fiscale_univoco_cf_piva` | colonna generata: «CF P.IVA» se ci sono tutti e due e sono diversi, altrimenti quello che c'è; `uq_soggetto_idstato_id_fiscale_univoco` su (stato, quella) | la conferma cerca il soggetto con la **stessa** composizione: F-7 |
| `anagrafiche.contatti.email` | `varchar(100)`, facoltativa; nominativo `NOT NULL` | 100 contro i 254 della domanda: F-8 |
| `config.tipi_soggetto_dettaglio` | `tipo_soggetto_id` `PF` (`PR`, `DI`) o `PG` (`SP`, `SC`, `ENC`), le policy dei campi | sceglie la porta di creazione, `_pf` o `_pg` |

**Che cosa si trova**

- **F-1. La madre interna gira con due sessioni diverse.** La chiamano la conferma (anonima: le GUC d'identità sono
  vuote, [contratto-guc-app](../../guide/contratto-guc-app.md) §«Request anonime») e l'approvazione (l'operatore in
  sessione). Due regole rispondono in modo diverso secondo chi c'è:
  - il conto nuovo: senza sessione va all'azienda della domanda; con l'operatore va alla **sua** azienda, che per un
    operatore è quella della domanda (E-7 e il controllo dello scope dell'approvazione), ma per un SUPER_ADMIN è
    l'azienda di lavoro (`app.current_emittente_id`) o nessuna, e l'approvazione muore con
    `E_SCRIPT_CHIAMATA_NON_VALIDA`;
  - `trgfn_billing_account_guard_admin_globale` gira solo con l'operatore.

  Lato anonimo il rischio è l'opposto: il modello protegge da un backend che sbaglia, e un verbo anonimo chiamato con
  un `app.current_user_id` rimasto acceso legherebbe il cliente all'azienda di quell'utente (memoria del 2026-11-23:
  un verbo DEFINER eredita le GUC che l'app accende). → Q-L8-1.
- **F-2. Il freno del login non ha una finestra.** Il passo conta i fallimenti e torna a 1 solo quando un blocco è
  scaduto; il login azzera col successo. L'iscrizione conta domande, e una domanda non è un fallimento: con il passo
  così com'è, la quinta domanda di un ufficio dietro un solo IP, anche a mesi di distanza, fa scattare il blocco. La
  pulizia CLEANUP è settimanale: non fa da finestra. → Q-L8-2.
- **F-3. Il freno conta solo ciò che resta scritto.** Una domanda rifiutata (codice fiscale incoerente, porta spenta,
  utility chiusa) solleva un errore, e l'errore annulla anche l'incremento del registro nella stessa transazione. Il
  freno del DB conta dunque le domande **accettate**; i tentativi rifiutati li frena solo il throttle del BE per IP
  ed email (già nella richiesta al BE del §5.6.5). → Q-L8-3.
- **F-4. La durata del token della domanda non ha una sede.** Il token degli inviti lo scrive il BE con la sua
  scadenza; quello della domanda lo scrive il DB (L6), e la scadenza è anche il `cleanup_at` della domanda in attesa
  (L5). → Q-L8-4.
- **F-5. La pagina di conferma non sa se chiedere la password.** La password serve solo se l'email non ha ancora una
  credenziale (§5.6.5, punto 8), e si saprebbe solo consumando il token. Chi ha il token ha provato l'email: dirgli
  «hai già un accesso» non svela niente a un estraneo. → Q-L8-5.
- **F-6. Il referente della società non entra.** `fn_crea_soggetto_pg` scrive il contatto col nominativo uguale alla
  ragione sociale e non riceve un nominativo; la domanda ha `referente`. → Q-L8-6.
- **F-7. Il soggetto si cerca con la chiave dell'indice.** La conferma deve comporre «stato, identificativo» come
  `id_fiscale_univoco_cf_piva`, non cercare per codice fiscale: il privato (`CF`) e la sua ditta individuale
  (`CF P.IVA`) sono due soggetti, ed è il modello (S-T5-a, Q-CR-2). La composizione oggi sta solo nella colonna
  generata: alla seconda copia (il verbo) diventa un BB, e la colonna lo usa (regola del 2; un BB `IMMUTABLE`, perché
  una colonna generata lo vuole). Nel lucchetto della conferma entra la stessa chiave.
- **F-8. L'email della domanda è più larga del contatto.** `iscrizioni.email` è `varchar(254)` come `auth_user`;
  `contatti.email` è `varchar(100)`. Un'email di 101 … 254 caratteri passa la domanda e fa morire la conferma, dopo
  che il token è stato consumato (l'errore annulla anche il consumo, ma il link non funzionerà mai). → Q-L8-7.
- **F-9. Dove va la password quando la domanda passa all'operatore.** Alla conferma l'esito può essere `RICHIESTA`
  (le quattro righe del punto 8). Se l'email non ha una credenziale, la password scritta nella pagina non ha dove
  stare: una credenziale senza vesti la segnala il presidio (`NESSUNA_VESTE`, nota
  [_sincronizzazione-accesso](../../dbzero/anagrafiche/_sincronizzazione-accesso.md)), e un hash sulla domanda è un
  segreto in una tabella di lavoro. → Q-L8-8.
- **F-10. Due lucchetti, un ordine.** La conferma prende il lucchetto su «stato, identificativo», poi la madre della
  credenziale prende il suo sull'email (L7). Ogni strada che li prende tutti e due li prende in quest'ordine;
  l'approvazione passa dalla stessa madre interna, quindi l'ordine è uno per costruzione.
- **F-11. «Cliente di X»** si legge sul collegamento del conto (`emittenti_fiscali_billing_account`) dei conti del
  ruolo `CL` del soggetto; la veste è per (credenziale, ruolo, `CLIENTE`, X), non per conto: più conti con X non
  fanno ambiguità. Veste già accesa: niente da fare, `CONFERMATA`; spenta e non revocata: si accende; revocata:
  `RIFIUTATA` (R-4).
- **F-12. L'email «fra i contatti del soggetto».** Nessun BB la confronta oggi (`fn_get_contatti` elenca, non
  confronta). Con la conferma nasce la prima lettura; l'approvazione passa dalla stessa madre: una funzione sola
  dentro di lei, nessun BB nuovo finché la lettura è una (regola del 2).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-L8-1 | La sessione dei verbi (F-1) | **(a)** I due verbi anonimi rifiutano una chiamata con un utente in sessione (`E_SCRIPT_CHIAMATA_NON_VALIDA`: un verbo anonimo con un operatore è una chiamata sbagliata, e si dice, non si corregge in silenzio). L'approvazione e il rifiuto vogliono che l'azienda risolta di chi agisce (`fn_resolve_emittente_for_user`) sia quella della domanda: l'operatore la ha per costruzione, il SUPER_ADMIN lavora su quell'azienda. Scartata (b), spegnere le GUC dentro i verbi: l'audit e la firma della riga perderebbero chi ha approvato ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-2 | La finestra del freno (F-2) | **Una finestra sua**, parametro `iscrizione_freno_finestra_minuti`: una riga del registro il cui ultimo passaggio è più vecchio della finestra riparte da zero (il verbo passa `0, NULL` al passo). Il passo resta com'è, e i parametri sono tre e suoi (`iscrizione_freno_max_domande`, `iscrizione_freno_blocco_minuti`, la finestra), letti fail-loud come `fn_login_parametri`. Il registro, `config.iscrizioni_provenienze`, entra nel framework CLEANUP come quelli del login, e nei due registri di una tabella nuova ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-3 | Il freno conta solo le domande accettate (F-3) | **Sì, dichiarato**: il DB frena chi riesce a scrivere domande, il BE frena chi prova; il limite si scrive nella guida accanto al freno. L'alternativa, un registro scritto in una transazione autonoma (`dblink`), è un costo che il problema non giustifica ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-4 | La durata del token della domanda (F-4) | **Un parametro del DB**, `iscrizione_token_ore`, letto da `fn_registra_iscrizione`: chi scrive il token ne scrive la scadenza, e la scadenza è anche quella della domanda. Il BE non la passa ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-5 | La password nella pagina di conferma (F-5) | **Una lettura anonima del token che non lo consuma**, `anagrafiche.fn_iscrizione_del_token(hash)`, DEFINER: risponde se il token vale e se serve la password (l'email non ha una credenziale), nient'altro; un token che non vale risponde come gli altri rifiuti. È lo stesso gesto del `…-validate/` del reset. Alla conferma, la password manca su una credenziale nuova: un codice, come Q-CR-8 per il primo amministratore ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-6 | Il referente della società (F-6) | **`fn_crea_soggetto_pg` riceve il nominativo del contatto**, facoltativo (vuoto: la ragione sociale, come oggi). Cambia la firma: DROP e CREATE, i chiamanti DB censiti nel lotto, la richiesta al BE se la chiama. Scartata: correggere il contatto dopo, due scritture per un dato che si conosce alla nascita ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-7 | Email più lunga del contatto (F-8) | **`contatti.email` a 254**, come `auth_user` e la domanda: l'email della credenziale è la stessa che diventa contatto, e il limite giusto è uno. Si allarga (nessun dato si perde), e si censiscono le funzioni con `%TYPE` o `varchar(100)` che la leggono. Scartata: rifiutare alla domanda le email oltre 100, che tiene un limite arbitrario in due sedi ⏳ **Tid, 2026-12-06: chiarimento.** Il dubbio: «l'email non prende la misura dello user di Django, 150?». No: 150 è `auth_user.username` (Q-CR-7, lo username di default ricavato dall'email), `auth_user.email` è 254 (letto su dbdev il 2026-12-06). La proposta resta 254. ✅ **Tid, 2026-12-06: confermata, 254.** |
| Q-L8-8 | La credenziale quando la domanda va all'operatore (F-9) | **Alla conferma non nasce niente, e la password non si chiede**: la pagina lo dice dopo la risposta (`RICHIESTA`). All'approvazione: email con una credenziale → la veste nasce **accesa**; email senza credenziale → la credenziale nasce con la password inutilizzabile e la veste **spenta**, e il BE manda l'invito che esiste già (`fn_accetta_invito_veste` imposta la password e accende). L'approvazione rende la veste e se serve l'invito. Così l'approvazione è l'invito dell'operatore, con la stessa strada ✅ **Tid, 2026-12-06: come proposto.** |
| Q-L8-9 | La composizione «CF P.IVA» (F-7) | **Un BB `IMMUTABLE`** in `script`, usato dalla colonna generata e dalla conferma. Cambiare l'espressione di una colonna generata riscrive la tabella dei soggetti: se Tid preferisce non toccarla in L8, il BB nasce per la conferma e la colonna lo adotta nel giro 4 dell'immutabilità, con un pgTAP che le tiene uguali fino ad allora ✅ **Tid, 2026-12-06: come proposto, e la colonna adotta il BB in L8** (non nel giro 4 dell'immutabilità): l'espressione della colonna generata cambia nel lotto, con la riscrittura della tabella dei soggetti; in costruzione si censiscono ciò che dipende dalla colonna (l'indice unico, viste e funzioni che la leggono) e il pgTAP che tiene uguali colonna e BB non serve più. |

**Che cosa si costruisce** (dopo le decisioni; i numeri da `scripts/prossimo_changeset.py`)

1. I parametri del freno e del token (Q-L8-2, Q-L8-4), `config.iscrizioni_provenienze` con la regola CLEANUP e i due
   registri; il BB della composizione (Q-L8-9); `contatti.email` a 254 (Q-L8-7); il nominativo in
   `fn_crea_soggetto_pg` (Q-L8-6).
2. `anagrafiche.fn_registra_iscrizione(…)`, DEFINER, anonimo: nessun utente in sessione (Q-L8-1); il freno; la porta
   accesa (`fn_porta_dell_indirizzo`; nessuna: un codice); l'utility fra le aperte (una sola: quella; nessuna:
   iscrizione chiusa; una non aperta: un codice); natura, stato, forma e coerenza dei dati (L1); la riga con la
   riscrittura di D-P7; il token del suo tipo con l'hash del BE, scadenza da `iscrizione_token_ore`, uguale al
   `cleanup_at`. Rende la domanda e la scadenza; non guarda se il soggetto esiste.
3. `anagrafiche.fn_iscrizione_del_token(hash)`, anonima, in sola lettura (Q-L8-5).
4. `anagrafiche.fn_applica_conferma_iscrizione(iscrizione_id, password_hash, chi)`, interna, senza `EXECUTE` per
   l'app: la domanda `FOR UPDATE`, il lucchetto sulla chiave del soggetto (F-7), la tabella del punto 8, la
   credenziale (L7), il cliente (`fn_crea_cliente` con l'azienda e l'utility della domanda), la veste
   (`fn_crea_veste`), l'esito sulla domanda. Una sola per le tre strade (conferma, approvazione, provider).
5. `anagrafiche.fn_conferma_iscrizione(hash, password_hash, ip)`, DEFINER, anonima: consuma (`fn_consuma_token`,
   `E_TOKEN`), poi la madre.
6. `anagrafiche.fn_approva_iscrizione(id)` e `fn_rifiuta_iscrizione(id, motivo)`, DEFINER, per l'operatore: livello
   `TUTTO` sul cliente, la domanda nel suo scope e nell'azienda risolta (Q-L8-1), solo una `RICHIESTA`; l'approvazione
   secondo Q-L8-8.
7. Postura: `EXECUTE` all'app dei quattro verbi pubblici, la madre riservata, nelle tre sedi come in L7; i codici
   nuovi del lotto (porta, iscrizione chiusa, utility non aperta, freno, domanda non in richiesta, password mancante);
   i pgTAP del lotto, che costruiscono ogni riga della tabella del punto 8 e i casi delle F (F-1: un utente in
   sessione davanti al verbo anonimo; F-2: domande fuori e dentro la finestra; F-8: email di 254 caratteri).

**Garanzie ritirate**

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB |
| --- | --- | --- | --- |
| GR-L8-1 | `anagrafiche.contatti.email` (Q-L8-7) | «un'email di contatto sta in 100 caratteri» | da censire in costruzione: le funzioni che la copiano in una variabile `varchar(100)` o in un'altra colonna (istantanee dei documenti, outbox delle mail) e i `%TYPE` che la ereditano da sé; lato BE il censimento lo fa il team |
| GR-L8-2 | `anagrafiche.fn_crea_soggetto_pg` (Q-L8-6) | «il contatto della società porta la ragione sociale» | nessun lettore DB dipende dal nominativo; cambia la firma: chiamanti DB censiti in costruzione |

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del lotto, 2026-12-06: 13 guide, 5 note)

| Guida o nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **indietro, già dichiarata** (§8.2: la registrazione come stub dello shop, «da rivedere»): si riscrive con L9; §3.2 il freno, che l'iscrizione riusa con i suoi parametri |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al lotto**: il token di una domanda e la sua conferma; l'approvazione che invita (Q-L8-8) |
| [contratto-guc-app](../../guide/contratto-guc-app.md) | **coerente**: le richieste anonime hanno le GUC vuote; Q-L8-1 rende il verbo fedele a quella regola invece di contarci |
| [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) | **coerente**: «senza sessione il collegamento passa all'azienda chiesta» è proprio la strada della conferma; con Q-L8-1 l'approvazione passa dal ramo «con un operatore», con l'azienda giusta |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), [_identificativo-fiscale](../../dbzero/anagrafiche/_identificativo-fiscale.md) | **coerenti**: la chiave del soggetto è quella che la conferma usa (F-7); **indietro** se Q-L8-9 sposta la composizione in un BB |
| [generazione-cliente](../../guide/generazione-cliente.md), [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md) | **indietro al lotto** (già dichiarate al §5.6.5): il cliente che nasce dalla conferma; l'istanza fittizia come oggi |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md), [_contatto-predefinito](../../dbzero/anagrafiche/_contatto-predefinito.md) | **indietro al lotto**: la lunghezza dell'email (Q-L8-7), il referente della società (Q-L8-6), GR-I-4 |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **coerente**: porta e utility aperte sono di L2 e del giro delle porte |
| [automazione-db](../../guide/automazione-db.md) | **coerente**: il registro nuovo entra nel framework CLEANUP come gli altri |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | **coerente**: i verbi anonimi sono l'eccezione già dichiarata (D-P7); approva e rifiuta seguono il modello |
| `storicizzazione-tabelle`, `processi-pgagent-funzionali`, `pgtap-come-si-scrive-un-test`, [_sincronizzazione-accesso](../../dbzero/anagrafiche/_sincronizzazione-accesso.md), `_ultimo-super-admin` | **coerenti**: nominano le vesti con regole che il lotto non cambia; con Q-L8-8 non nasce una credenziale senza vesti |

`script.fn_login_freno_passo` resta senza una guida che la nomini (già detto il 2026-12-03): con L8 ha due lettori,
e il «Vedi anche» di `architettura-multi-face-auth` è il posto naturale; decide Tid.

**Le guide, a costruzione scritta** (2026-12-07): rilette sui changeSet del lotto, con Q-L8-10 … Q-L8-14. Nessuna
è contraddetta; l'iscrizione da sé non la raccontava nessuna per intero, e la sede del racconto è
`architettura-multi-face-auth` §8.2, a cui le altre rimandano. Aggiornate nello stesso giro, con la data di revisione:

| Guida o nota | Esito e correzione |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **indietro, corretta**: §8.2 riscritta («L'iscrizione da sé del cliente»: domanda, link, conferma con i quattro esiti, operatore), in anticipo su L9; §3 la veste che nasce accesa e la madre chiamata dalla conferma; §3.2 il freno per provenienza; §6.4 il canale detto alla nascita; §12 restano le API; «Vedi anche» con i cinque verbi. Il vecchio disegno «email già registrata: si rifiuta» era già sospeso, e si toglie |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro, corretta**: i chiamanti di `fn_crea_veste`, `fn_accendi_veste` e `fn_applica_credenziale_dell_email`; la riga «Il cliente che si iscrive da sé»; il token della domanda (invalidazione, mail) |
| [generazione-cliente](../../guide/generazione-cliente.md) | **indietro, corretta**: «Creazione dall'iscrizione da sé» (i cinque parametri, `PORTALE`, gli indirizzi del ruolo); l'azienda esplicita della conferma anonima; §3-bis |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro, corretta**: il referente come nome del contatto della società; chi accende `da_verificare` (conferma o approvazione); approvare non verifica |
| [_identificativo-fiscale](../../dbzero/anagrafiche/_identificativo-fiscale.md) | **indietro, corretta** (Q-L8-9): la colonna compone col BB; la conferma cerca con la stessa chiave, sotto il lucchetto |
| [configurazione-e-gestione-parametri](../../guide/configurazione-e-gestione-parametri.md) | **indietro, corretta**: la lettura con l'azienda esplicita (`iscrizione_*`); freno e durata del link fra gli interi positivi |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **indietro, corretta**: i codici dell'utility aperta, e la porta anche per la domanda |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) | **indietro, corretta**: «Gli indirizzi di chi si iscrive da sé» (Q-L8-10, Q-L8-14) |
| [_copia-indirizzo](../../dbzero/anagrafiche/_copia-indirizzo.md) | **indietro, corretta**: la copia dal soggetto al ruolo ha un chiamante che non è il drawer (Q-L8-14) |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md) | **indietro, corretta** (Q-L8-7): l'email arriva a 254 |
| [_contatto-predefinito](../../dbzero/anagrafiche/_contatto-predefinito.md), [_indirizzi-obbligatori](../../dbzero/anagrafiche/_indirizzi-obbligatori.md), [_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md) | **coerenti**: la nota del contatto non nomina la ragione sociale; il soggetto da verificare non ha eccezioni sugli obbligatori, e la prova della domanda anticipa i differiti come la nota ammette; la conferma passa dal ramo senza sessione, l'approvazione da quello con l'operatore |

I link alle pagine delle funzioni nuove (`/dbzero/anagrafiche/funzioni/fn_*iscrizione*`) si risolvono: la doc
auto-generata è rifatta dopo l'apply (2026-12-07). `fn_login_freno_passo` è entrata nel «Vedi anche» di `architettura-multi-face-auth` (Tid, 2026-12-07).

**La costruzione** (via e range `20261206-60` … `77` di Tid, 2026-12-06; `20261207-03`, `-04` da
`prossimo_changeset`; Q-L8-10 e Q-L8-11 il 2026-12-07)

| File | Che cosa |
| --- | --- |
| `20261206-60`, `-61` | il BB `script.fn_id_fiscale_univoco_cf_piva` (Q-L8-9) e la colonna generata che lo adotta (`SET EXPRESSION`) |
| `-62` | `contatti.email` a 254 (Q-L8-7) |
| `-63`, `-64` | `config.iscrizioni_provenienze` e il trigger della scadenza; regola CLEANUP_AT (CSV `automation_rules_tbl`, id 32) |
| `-65` | `script.fn_iscrizione_parametri`; i quattro parametri (CSV `parameters`, id 66 … 69; Q-L8-2, Q-L8-4) |
| `-66` | `fn_crea_soggetto_pg` col nominativo del contatto (Q-L8-6), e lo stato dal BB di `-77` |
| `-67`, `-68` | interne: `fn_crea_soggetto_da_iscrizione` (con gli indirizzi della domanda); `fn_esito_conferma_iscrizione`, la tabella del punto 8 |
| `-69` | `anagrafiche.iscrizioni`: la colonna `indirizzi` (Q-L8-10) e `chk_iscrizioni_motivo` al posto di `chk_iscrizioni_motivo_rifiuto` (Q-L8-11) |
| `-70` | `fn_iscrizione_del_token` (Q-L8-5) |
| `-71`, `-72` | la madre interna `fn_applica_conferma_iscrizione` (scrive il motivo della `RICHIESTA`; gli indirizzi della domanda al cliente di un soggetto nuovo, quello del soggetto al ruolo nuovo di un soggetto che c'era; le condizioni dei parametri e il conto `PORTALE`); `fn_conferma_iscrizione` |
| pgTAP | `anagrafiche/test-iscrizione-v1` (40, nuovo); `anagrafiche/test-iscrizioni-tabella-v1` al `CHECK` del motivo |
| `-73`, `-74` | `fn_approva_iscrizione` (Q-L8-8), `fn_rifiuta_iscrizione` |
| `-75` | la postura nelle tre sedi (le tre interne riservate, il freno in sola lettura) |
| `-76` | via le tre dichiarazioni ESENTI degli stati della domanda, dal CSV e con un `DELETE` |
| `-77`, `20261207-03` | il BB `script.fn_stato_id_dichiarato`; `fn_crea_soggetto_pf` lo adotta |
| `20261207-04` | `fn_registra_iscrizione`, con `p_indirizzi`: il giorno dopo la colonna, che la firma ancora con `%TYPE` |
| `20261207-05` | `anagrafiche.fn_iscrizione_cliente_proposto`: le condizioni di partenza del cliente, dai parametri con l'override dell'azienda della domanda (Q-L8-12) |
| `20261207-06` | `fn_crea_billing_account` accetta `canale_origine` (Q-L8-13) |
| CSV dei parametri | `parameters` id 70 … 74; `parameter_fk_surrogate` id 11 … 14 (categoria, valuta, modalità, termine: il codice si controlla alla scrittura) |
| CSV dei codici | nove codici `E_ISCRIZIONE_*` (messaggi 1612 … 1620); la nota di `E_PORTA_NON_TROVATA` |

*Scelte di costruzione* (dentro le decisioni, senza cambiare il modello):

- **SC-1. La prova della nascita.** `fn_registra_iscrizione` crea il soggetto dai dati della domanda
  (`fn_crea_soggetto_da_iscrizione`, indirizzi compresi) in una sottotransazione che si annulla sempre: i vincoli
  `DEFERRED` durante la creazione e `IMMEDIATE` alla fine, così i guard differiti dei soggetti parlano a creazione finita,
  come al `COMMIT`. I dati si controllano con le regole della creazione vera, senza copiarle. Si salta quando il soggetto c'è: i dati della domanda
  non creano niente, e un `E_ADMIN_CF_DUPLICATO` catturato finirebbe comunque nel log degli errori (scritto fuori
  transazione) a ogni domanda di un cliente noto. Il doppione nato nel frattempo si tace.
- **SC-2. Lo stato della domanda.** La regola «ISO2 detto, o lo stato proposto; nessuno: `E_CODICE`» stava in
  `fn_crea_soggetto_pf` e `_pg`; la domanda ne è il terzo lettore, quindi un BB (`-77`) e le due copie ritirate. Il
  range era pieno: pf in `20261207-03`, da `prossimo_changeset` e occupato subito (l'altra sessione è su `20261207-01`,
  `-02`).
- **SC-3. «Altra persona» senza soggetto** si giudica solo su una domanda di persona fisica: sul soggetto che c'è,
  `fn_credenziale_di_altra_persona` tace se non è PF, e il ramo senza soggetto fa lo stesso.
- **SC-4. La strada la dice la sessione.** La madre legge chi c'è: nessuno, la conferma su una domanda `IN_ATTESA`;
  l'operatore, l'approvazione su una `RICHIESTA`, firmata. L'azienda di chi approva o rifiuta la vogliono i due verbi
  con `fn_get_ba_nuovo_emittente_sr_id`, la stessa che riceve il conto nuovo.
- **SC-5. Due codici in più** del previsto: il rifiuto senza motivo (`E_ISCRIZIONE_MOTIVO_OBBLIGATORIO`) e più utility
  aperte senza una scelta (`E_ISCRIZIONE_UTILITY_DA_SCEGLIERE`, campo `utility_id`).
- **SC-6.** Il tipo del token della domanda è `ISCRIZIONE`, scritto nei tre verbi che lo toccano, come gli stati. La
  nota di `E_TOKEN` resta alla richiesta al BE di L6 (§5.15.13): la copia il file generato del backend.
- **SC-7. Il lettore delle condizioni non è riservato.** `anagrafiche.fn_iscrizione_cliente_proposto` è `INVOKER` e
  resta eseguibile dall'app (i privilegi di default), come `script.fn_iscrizione_parametri`: legge parametri che la
  maschera dei parametri già mostra, e non scrive. Le tre riservate (`-75`) sono la madre, che scrive, e le due che
  decidono o creano per lei.

*Che cosa ha trovato la prova* (una sonda sullo scratch, con i seed simulati, 2026-12-06):

- **F-13. La domanda non porta indirizzi, e nessuna natura nasce senza.** Il guard differito degli indirizzi del
  soggetto (`fn_guard_indirizzi_obbligatori_soggetto`, nessuna eccezione) vuole, per natura: PR residenza, domicilio
  fiscale e fatturazione; DI domicilio fiscale; SP, SC, ENC sede legale. Il ruolo CL vuole la fatturazione (ripiego: il
  domicilio fiscale). La sonda: un privato nuovo con dati coerenti risponde
  `E_INDIRIZZO_OBBLIGATORIO_MANCANTE_TIPO_SOGGETTO` («richiede l'indirizzo Residenza») alla prova della nascita. Così
  nessuna domanda di un soggetto nuovo si registra, e R-2 su un soggetto senza il ruolo CL muore in `fn_crea_cliente`.
  Né il punto 8 del §5.6.5 («col contatto dell'email confermata») né L5 li avevano visti. Il resto della strada
  (anonimato, freno, porta, utility, natura, stato) la sonda l'ha percorso. → Q-L8-10.
- **F-14. Il motivo di una RICHIESTA non ha dove stare.** `chk_iscrizioni_motivo_rifiuto` vuole `motivo` se e solo se
  `RIFIUTATA`: il motivo che manda la domanda all'operatore (`ALTRA_PERSONA`, `DA_VERIFICARE`,
  `EMAIL_NON_TRA_I_CONTATTI`, `PARTITA_IVA`) si perde, e la lista dell'operatore non sa dire perché la domanda aspetta
  lui. Oggi la madre lo rende al chiamante, e basta. → Q-L8-11.

*Che cosa ha trovato la seconda prova* (la strada NUOVO intera sullo scratch, con gli indirizzi, 2026-12-07):

- **F-15. Il cliente nuovo non ha una categoria.** `anagrafiche.billing_account.categoria_cliente_id` è `NOT NULL`,
  senza default: la categoria commerciale del conto (promo e listino per categoria, `vendite.fn_resolve_prezzo_listino_v2`)
  la sceglie chi crea il cliente, e la madre (`fn_crea_cliente` → `fn_crea_billing_account`) la riceve in
  `p_billing_account`. L'operatore la sceglie nel modulo; il provisioning di sviluppo prende la prima. La domanda non
  ce l'ha, e nessuno l'ha decisa: la conferma di un privato nuovo cade con un `23502` su `categoria_cliente_id`, e così
  R-2 su un soggetto che non è ancora cliente dell'azienda. Con una categoria passata a mano (una copia della madre
  nello scratchpad) la strada NUOVO va a verde fino in fondo: soggetto con gli indirizzi, cliente, credenziale, veste.
  → Q-L8-12.
- **F-16. Il conto nato dall'iscrizione si dice nato dall'operatore.** `billing_account.canale_origine` ha `ADMIN` di
  default, e `fn_crea_billing_account` non lo accetta fra i campi (`categoria_cliente_id`, `codice`,
  `fatturazione_ordini`, `parent_account_id`, `valuta_id`): il conto del cliente iscritto da sé nasce `ADMIN`, e non si
  corregge dopo (`script.trgfn_canale_origine_immutable`). L'analisi (§3.6) tiene il canale «come dato: serve alle
  statistiche e alle regole commerciali», quindi deve essere vero. → Q-L8-13.
- **Dopo le risposte** (2026-12-07): con `-05`, `-06`, i CSV e `-71` la strada NUOVO va a verde sullo scratch coi
  file veri; il conto nasce `PORTALE`, `STANDARD`, `CONFERMATO`.
- **F-17. Il ruolo cliente nuovo di un soggetto che c'era non ha indirizzi.** Il pgTAP del lotto, al caso AGGANCIA:
  il soggetto c'è ma non è cliente, la madre gli crea il ruolo CL e passa `'[]'` (la domanda anonima non scrive sui
  dati di un soggetto esistente), e il guard del ruolo risponde «Il ruolo Cliente richiede l'indirizzo Fatturazione /
  Domicilio Fiscale». Vale anche per l'approvazione. → Q-L8-14, decisa lo stesso giorno: il ruolo copia come
  Fatturazione l'indirizzo del soggetto (Fatturazione, o Domicilio fiscale, o Sede legale) col BB che esiste,
  `anagrafiche.fn_copia_indirizzo_soggetto_su_ruolo`; un ruolo che ha già indirizzi li tiene.
- **Debiti che restano** (fuori dal lotto): `config.modalita_pagamento` non ha `codice_interno` né un lock sul
  `codice` (il parametro usa il codice MPxx della fattura elettronica, §6b punto 2; un codice rinominato lo ferma il
  lettore con `E_DEFAULT_ERRATO`); `fatturazione_ordini` non ha un catalogo, e il suo valore lo giudica il `CHECK`
  del conto quando il conto nasce, non alla scrittura del parametro.
- Il guard differito nel test: `dbops.fn_pgtap_crea_emittente_operatore` chiude con `SET CONSTRAINTS ALL IMMEDIATE`,
  e da lì il test non è più nel modo di una transazione del backend. Il pgTAP del lotto chiama ogni verbo fra
  `DEFERRED` e `IMMEDIATE`, come un `COMMIT`. Non è un difetto dei verbi.

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-L8-10 | Gli indirizzi della domanda (F-13) | ✅ Tid, 2026-12-07: come proposto. **(a) La domanda porta gli indirizzi**: una colonna `indirizzi` jsonb su `anagrafiche.iscrizioni`, con la grammatica di `anagrafiche.fn_indirizzo_elemento`, che `fn_registra_iscrizione` riceve. La nascita del soggetto li scrive con `fn_crea_indirizzi_soggetto` (con le copie dei tipi obbligatori, come fa il backend), ~~il cliente nuovo con `p_indirizzi`~~ (rivisto da Q-L9-4 (a), 2026-12-07: il ruolo cliente riceve la Fatturazione dal soggetto, F-18); la prova della nascita li controlla con le regole vere (forma per stato, comune). Un cliente si fattura: l'indirizzo serve comunque, e chiederlo dopo sarebbe una seconda strada. Scartate: (b) un soggetto «da verificare» esente dagli indirizzi obbligatori, un'eccezione nel guard che sposta il buco alla prima fattura; (c) ogni soggetto nuovo in `RICHIESTA`, che toglie l'iscrizione da sé. Costo: una colonna sulla tabella di L5, un parametro del verbo, i campi d'indirizzo nel modulo (richiesta al BE/FE) |
| Q-L8-11 | Il motivo della `RICHIESTA` (F-14) | ✅ Tid, 2026-12-07: come proposto. **`motivo` anche in `RICHIESTA`**: il `CHECK` diventa «assente in `IN_ATTESA`, presente in `RICHIESTA` e `RIFIUTATA`»; in una `CONFERMATA` da un'approvazione resta come storia di perché ha deciso l'operatore. La scrive la madre. Scartata: una colonna in più per lo stesso dato |
| Q-L8-12 | La categoria del cliente nuovo (F-15) | ✅ Tid, 2026-12-07: **i parametri dell'iscrizione, con l'override per azienda**, e non la colonna su `emittenti_fiscali_utilities` proposta prima. Cinque parametri (`config.parameters`, id 70 … 74) danno le condizioni commerciali di partenza del cliente: `iscrizione_categoria_cliente` (`STANDARD`) e `iscrizione_fatturazione_ordini` (`CONFERMATO`), obbligatori; `iscrizione_valuta`, `iscrizione_modalita_pagamento`, `iscrizione_termine_pagamento`, vuoti (la catena della valuta; nessuna modalità, nessun termine). Ogni azienda li sovrascrive (`config.parameter_overrides.emittente_fiscale_id`); poi l'operatore li cambia sul cliente, secondo il rapporto commerciale. L'override per utility non serve (Tid) |
| Q-L8-13 | Il canale del conto nato dall'iscrizione (F-16) | ✅ Tid, 2026-12-07: come proposto, **`PORTALE`**. `canale_origine` entra fra i campi ammessi di `fn_crea_billing_account`, e la madre della conferma lo passa |
| Q-L8-14 | L'indirizzo del ruolo cliente nuovo di un soggetto che c'era (F-17) | ✅ Tid, 2026-12-07: **dal soggetto**. La madre copia sul ruolo, come Fatturazione, l'indirizzo che il soggetto ha già (Fatturazione, o Domicilio fiscale, o Sede legale) con `anagrafiche.fn_copia_indirizzo_soggetto_su_ruolo`: dati già verificati, nessun dato anonimo su un soggetto esistente; l'operatore lo cambia poi. Scartate: gli indirizzi della domanda (anonimi, e la prova della nascita non li controlla quando il soggetto c'è); la domanda col soggetto di riserva (due strade) |

**Richiesta al team BE/FE** (L8, 2026-12-07; si consolida con L9). ⚠️ *Consolidata il 2026-12-07 nel §5.15.16, che la sostituisce.* Il DB cambia per primo: fino all'apply nulla
di ciò che segue esiste; dopo, il BE oggi non chiama nessuno dei verbi nuovi, e le firme che già chiama restano
compatibili (`fn_crea_soggetto_pg` ha `p_nominativo_contatto` in coda con default; `fn_crea_billing_account` e
`fn_crea_cliente` accettano in più `canale_origine` nel conto).

1. **Il modulo d'iscrizione, dalla porta.** Chiede l'utility solo se l'azienda ne apre più d'una
   (`anagrafiche.fn_utility_aperte_iscrizione(azienda)`), la natura, i dati della persona o della società, e gli
   **indirizzi** che la natura vuole (Q-L8-10): un elenco nella grammatica di `anagrafiche.fn_indirizzo_elemento`
   (`tipo_indirizzo_codice_interno` o `tipo_indirizzo_id`; via libera con `indirizzo_libero`, `stato_id` e comune e CAP
   per l'Italia, `locality` e `postal_code` all'estero). Basta il primo tipo obbligatorio: la nascita copia gli altri.
   Chiama `anagrafiche.fn_registra_iscrizione(p_indirizzo := l'URL della richiesta, p_email, p_tipo_soggetto_dettaglio_id,
   p_token_hash, p_provenienza := l'IP del client, …, p_indirizzi)` **senza utente in sessione**, e manda l'email col
   link; la scadenza del link la rende il verbo. La risposta al cliente è sempre la stessa («ti abbiamo scritto»),
   tranne gli errori dei dati.
2. **Il link della conferma.** `anagrafiche.fn_iscrizione_del_token(hash)` dice se chiedere la password; poi
   `anagrafiche.fn_conferma_iscrizione(hash, password_hash, ip)`, senza utente in sessione: `CONFERMATA` (si entra),
   `RICHIESTA` (la domanda passa all'operatore: un messaggio, nessun accesso), `RIFIUTATA` (la revoca tiene).
3. **L'operatore.** La lista delle domande in `RICHIESTA` della sua azienda (`anagrafiche.iscrizioni`, sotto RLS, col
   `motivo`: `ALTRA_PERSONA`, `DA_VERIFICARE`, `EMAIL_NON_TRA_I_CONTATTI`, `PARTITA_IVA`), il dettaglio coi dati
   dichiarati e gli indirizzi; `anagrafiche.fn_approva_iscrizione(id)` → se `serve_invito`, l'invito che esiste per la
   veste resa (`identita_id`); `anagrafiche.fn_rifiuta_iscrizione(id, motivo)`, col motivo obbligatorio.
4. **I parametri dell'iscrizione** (Q-L8-12): `iscrizione_categoria_cliente`, `iscrizione_fatturazione_ordini`,
   `iscrizione_valuta`, `iscrizione_modalita_pagamento`, `iscrizione_termine_pagamento`, con l'override per azienda
   (`config.parameter_overrides.emittente_fiscale_id`), più i quattro del freno e del link (`iscrizione_freno_*`,
   `iscrizione_token_ore`). La maschera dei parametri li mostra; l'operatore dell'azienda scrive gli override. Un
   codice che non c'è lo rifiuta il DB alla scrittura (`E_PARAMETER_OVERRIDE_VALUE_INVALID`).
5. **I codici.** Nove nuovi, `E_ISCRIZIONE_*` (frenata col numero di minuti, chiusa, utility non aperta o da
   scegliere col campo `utility_id`, password mancante col campo `password`, non trovata, altra azienda, non in
   richiesta, motivo obbligatorio col campo `motivo`); la nota di `E_PORTA_NON_TROVATA` cambiata. Si rigenera
   `error_policies_generated.py`.
6. **L'email a 254 caratteri** (Q-L8-7): `anagrafiche.contatti.email` è `varchar(254)`; i serializer e i form che la
   limitano si allineano.
7. **Da censire nel BE:** chi crea un conto con un canale diverso da `ADMIN` può ora dirlo alla nascita
   (`canale_origine` in `p_billing_account`); oggi nessuno lo fa.

**La verifica** (`/verifica-db` in una sessione nuova, 2026-12-07; nessun changeSet del lotto è applicato su dbdev)

Corretti nei file non applicati:

- **V-L8-1. `20261206-60`: il `BEGIN ATOMIC` divideva il suo `sql:` col `COMMENT`** (`guardrail_forme_changeset`,
  regola `begin-atomic-da-solo`, linee-guida-sql §5c): pgjdbc dopo l'`END` non spezza più, e il changeSet sarebbe
  morto all'apply. La prova con `psql` non lo vede. Il `COMMENT` sta ora in un `sql:` suo.
- **V-L8-2. Undici `COMMENT` di BB chiamati dal lotto elencavano i chiamanti di prima**, in un elenco chiuso. Si
  riscrivono dal testo vivo di dbdev con la sola aggiunta, nel changeSet che porta il chiamante nuovo, e il rollback
  rimette quelli di prima: `fn_crea_veste`, `fn_accendi_veste`, `fn_applica_credenziale_dell_email` (`-71`);
  `fn_credenziale_di_altra_persona`, `script.fn_get_auth_user_id_for_email` (`-68`; il suo elenco era già indietro:
  nominava `fn_crea_operatore_v2`, che non la chiama più); `script.fn_stato_id_da_iso2`, `script.fn_stato_proposto_id`
  (`20261207-03`: le porte dei soggetti ora passano da `fn_stato_id_dichiarato`); `script.fn_intero_positivo_da_testo`
  (`-65`); `script.fn_porta_dell_indirizzo`, `script.fn_login_freno_passo` (`20261207-04`; il passo si descrive per
  ogni evento che conta, non solo per il fallimento di login); `script.fn_get_ba_nuovo_emittente_sr_id` (`-73`). Dove
  il testo vivo portava marche di storia (brief, `rev`), escono (§5d). Nel `COMMENT` di `fn_crea_soggetto_pg` (`-66`)
  la frase dello stato nominava ancora `fn_stato_id_da_iso2`: ora dice `fn_stato_id_dichiarato`, come `_pf`.
- **V-L8-3. `dbops/test-character-n-v1`, test 3, rosso con l'estratto**: `fn_registra_iscrizione` e
  `fn_stato_id_dichiarato` ancorano `p_stato_iso2` a `config.stati.codice_iso2` (character(2), nel registro delle
  colonne). Entrano nel registro delle funzioni, come `fn_crea_soggetto_pf` e `_pg`.

**La prova** (`scripts/prova_changeset.py`, scratch, i 24 changeSet nell'ordine del migrate, la SIMULAZIONE dei
mirror dei CSV prima di `-76` e `-75`): estratto per intero, catalogo identico dopo il `ROLLBACK`. Verdi con
l'estratto: `test-iscrizione-v1` 40/40, `test-iscrizioni-tabella-v1` 15/15,
`test-data-consegna-confermata-riga-spedita-v1` 28/28 (l'altro cantiere, `20261207-01`, `-02`, nella stessa lista),
`test-comment-al-presente-v1`, `test-credenziale-dell-email-v1`, `test-fn-crea-cliente-v1`,
`test-stati-check-scrittori-v1`, `test-character-n-v1` (dopo V-L8-3), `test-catalogo-messaggi-errore-completo`,
`test-definer-senza-public-v1`, `test-corpo-funzione-senza-commenti-v1`, `test-riferimenti-morti-v1`,
`test-fn-crea-soggetto-pf`, `test-fn-pgtap-crea-soggetto-pf-v1` e `-pg-v1`, i due `test-vw-codici-errore-*`,
`test-copia-indirizzo-destinazione-v1`. `test-soggetto-da-verificare-v1`: i tre rossi di sempre, uguali senza e con.
Cancelli puliti: `comment_al_presente`, `forme_changeset`, `run_on_change`, `precondition_seed`, `sql_letterali`,
`timestamp_senza_fuso`, `pgtap_preambolo`, `pgtap_testo_catalogo`. CSV: campi contati, nessun CRLF, id liberi su
dbdev e sullo scratch.

**Guardato e coerente**: i corpi di `fn_crea_soggetto_pg`, `_pf` e `fn_crea_billing_account` confrontati col vivo
(cambiano solo i punti dichiarati); la firma del rollback di `fn_registra_iscrizione` coi tipi delle colonne; la
postura nelle tre sedi; l'ordine del migrate (l'autogen per data mette `-60` prima di `-61`, `-69` prima di
`20261207-04`); i lookup dei parametri per codice su chiavi univoche. Le guide: quelle che `guide_coinvolte.py` trova
sui file del lotto e il brief non nomina (`uso-di-obsoleto`, `audit-e-tracciabilita`, `gestione-listini`,
`termini-di-pagamento`, `presidi-e-registri-del-debito`, `_tipo-indirizzo-ammesso`, `_dati-societari`,
`_indirizzo-libero-o-dettaglio`, `_guard-di-ruolo`, `_chiave-unica-cliente` e le altre a una o due occorrenze)
condividono col lotto solo oggetti generici (il log, `config.parameters`, le tabelle degli indirizzi), con regole che
il lotto non cambia: coerenti.

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-L8-15 | Il registro del freno scade prima della finestra e del blocco | `config.iscrizioni_provenienze` scade un giorno dopo l'ultima domanda (regola CLEANUP_AT 32, `ttl_days` 1), ma `iscrizione_freno_finestra_minuti` e `iscrizione_freno_blocco_minuti` sono interi positivi fino a 999999: con una finestra o un blocco oltre i 1440 minuti, il giro CLEANUP cancella la riga e la provenienza riparte da zero, o esce dal freno prima del tempo. Oggi i default sono 60 e 60 (fatto datato); il modello lo ammette. È la stessa forma dei due registri del login (`ttl_days` 1, `login_blocco_minuti`). **Proposta**: la scadenza della riga è la più lontana fra l'ultima domanda più il `ttl`, la fine della finestra e la fine del freno (`GREATEST`), scritta da `fn_registra_iscrizione` a ogni domanda; il login si allinea nel suo giro. In alternativa un tetto ai due parametri (1440), che però mette un limite nel tipo del valore. **✅ Tid, 2026-12-07: (a)**, la proposta. Il login (stessa forma, `login_blocco_minuti`) si allinea nel suo giro: debito |

**La costruzione di Q-L8-15 (a)** (2026-12-07, in `20261207-04`, applicato col lotto lo stesso giorno). Dopo il passo del freno,
`fn_registra_iscrizione` riscrive `cleanup_at` della riga con `GREATEST(ultima_domanda_at + ttl, ultima_domanda_at +
iscrizione_freno_finestra_minuti, bloccato_fino_a)`; con la regola CLEANUP_AT saltata resta `NULL`, come prima. È un
`UPDATE` a sé e non un pezzo dell'`ON CONFLICT`, perché vale anche per la riga appena nata: il trigger alla nascita
(`20261206-64`) le dà solo l'ultima domanda più il ttl. La regola 32 ha `apply_on_update` falso: il giro scrive solo
le scadenze vuote, e non riporta la riga al solo ttl. Allineati nello stesso giro: il `COMMENT` della colonna
`cleanup_at` (`20261206-63`), la nota della regola 32 (`automation_rules_tbl.csv`), il `COMMENT` del verbo, la guida
[automazione-db](../../guide/automazione-db.md) (un registro di freno scade quando smette di contare, col ⚠️ sui
due registri del login) e [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §3.2. Prova:
`test-iscrizione-v1` 42/42, `cleanup-at-regola-unica`, `cleanup-framework`, `cleanup-job-ambito-registro`,
`comment-al-presente`, `corpo-funzione-senza-commenti` verdi, col lotto intero sullo scratch.
**Debito**: `credenziali_provenienze` e `nomi_tentati_provenienze` hanno la stessa forma (`ttl_days` 1 contro
`login_blocco_minuti`); si allineano nel giro del login, e la seconda copia della scadenza estrae il BB (regola del 2).

**L'apply** (Tid, 2026-12-07): il lotto intero (`20261206-60` … `77`, `20261207-03` … `-06`, i CSV) è applicato su
dbdev, i pgTAP sono verdi col runner e la doc auto-generata è rifatta. Committato lo stesso giorno (`6fc788e62`).

#### 5.15.15 Il lotto L9: i codici, i pgTAP, le guide — che cosa resta (letto su dbdev il 2026-12-07)

Il punto 9 del §5.6.5 confrontato con ciò che L1 … L8 hanno portato: i corpi vivi dei verbi (`pg_get_functiondef`), il
catalogo dei codici, i pgTAP del cantiere. Analisi, nessuno sviluppo.

**I codici.** Tutti quelli del punto 9 sono a catalogo, ciascuno col messaggio, scritti dal lotto che li solleva:
la porta (`E_PORTA_NON_TROVATA`, la nota cambiata in L8), l'iscrizione chiusa e le utility (`E_ISCRIZIONE_CHIUSA`,
`_UTILITY_NON_APERTA`, `_UTILITY_DA_SCEGLIERE`; `E_UTILITY_PDP_NON_APRIBILE`, `E_UTILITY_APERTA_ISCRIZIONE` di L2), il
codice fiscale incoerente (i cinque `E_CF_INCOERENTE_*` di L1), il token (`E_TOKEN`, uno per scaduto, usato e
inesistente: lo garantisce `config.fn_consuma_token`, che risponde zero righe in tutti e tre i casi), la domanda non
in richiesta, la fattura e la ricevuta di un soggetto da verificare (L3), il freno (`E_ISCRIZIONE_FRENATA`). Resta
**una nota**: quella di `E_TOKEN` in `codici_errore.csv` è il testo di un codice AI ritirato il 2026-08-06, più un
separatore di sezione («--- Autenticazione: token, … ---»). La richiesta di L6 la dava al BE, ma il CSV è del DB:
si riscrive in L9 («il token monouso non vale: scaduto, usato, inesistente o di un altro tipo; la risposta non dice
quale; lo sollevano `fn_accetta_invito_veste`, `fn_iscrizione_del_token`, `fn_conferma_iscrizione`»), e il BE
rigenera `error_policies_generated.py`. Il messaggio (`messaggi_errore.csv`) è già generico e resta.

**I pgTAP: i casi del punto 9, uno per uno**

| Caso del punto 9 | Dove è costruito | Esito |
| --- | --- | --- |
| Porta spenta | `test-porte-emittente-v1` 17 (il BB salta la spenta e rende `NULL`), `test-iscrizione-v1` 5 (`NULL` → `E_PORTA_NON_TROVATA`) | coperto per composizione: il verbo legge solo il BB |
| Nessuna utility aperta, una, due | `test-iscrizione-v1` 6, 10, 8 | coperto |
| L'utility col PDP rifiutata come aperta | `test-utility-aperte-iscrizione-v1` 7 … 10 | coperto |
| Codice fiscale incoerente e coerente, stato estero | `test-soggetti-cf-coerente-v1` (il guard, dall'operatore); dal verbo solo il coerente (`test-iscrizione-v1` 10, tutte le domande sono `IT`) | **P-1, P-2** |
| La domanda sostituita, il token vecchio | `test-iscrizione-v1` 11: sulla domanda resta un token solo, il nuovo | coperto |
| Token scaduto, usato, inesistente, stesso codice | il consumo: `test-token-sede-unica-v1` 10, 11; il verbo: usato (18) e inesistente (12) | **P-3**: lo scaduto dal verbo |
| Le righe della tabella del punto 8 | R-1 (14 … 16); privato cliente solo di Y (20); da verificare (21); email non fra i contatti (27); privato con partita IVA (31); altra persona (32); revoca (34) | **P-4**: il privato già cliente di X; **P-5**: la società che c'è |
| Due conferme dello stesso codice insieme | nessuno (il lucchetto `pg_advisory_xact_lock` sulla chiave c'è, in `fn_applica_conferma_iscrizione`) | **P-6** |
| La domanda di una società, dal verbo | nessuno: il 33 scrive la domanda da proprietario («la natura SC vuole i dati societari, fuori da qui») | **P-7** |
| La fattura e la ricevuta di un soggetto da verificare | la fattura: `test-soggetto-da-verificare-v1` 9, 16; la ricevuta: solo il montaggio (10), col limite dichiarato | **P-8** |
| La finestra dell'identificativo | `test-soggetti-finestra-id-fiscale-v1` (operatore, altra azienda, documento fiscale, SUPER_ADMIN) | coperto |
| La verifica da un operatore senza conti nella sua azienda | `test-soggetto-da-verificare-v1` 12, 13 | coperto |
| La pulizia per stato | `test-iscrizioni-tabella-v1` 13 … 15 | coperto |

**Che cosa si trova**
- **P-1. Il codice fiscale incoerente dal verbo.** `fn_registra_iscrizione` non chiama la check: il guard parla
  dalla **prova della nascita** (passo 7), che crea il soggetto in una sottotransazione e ri-solleva ogni codice
  tranne `E_ADMIN_CF_DUPLICATO`. Il guard esonera il SUPER_ADMIN (Q-CF-3) e la sessione anonima non lo è: la regola
  vale, ma nessun test la costruisce dal verbo. Il caso: `E_CF_INCOERENTE_*` col `campo`, e la domanda non resta.
- **P-2. La domanda dall'estero.** Il ramo `p_stato_iso2` diverso da `IT` (`fn_stato_id_dichiarato`, il guard del
  codice fiscale che non giudica, gli indirizzi con `locality` e `postal_code`) non ha un test dal verbo.
- **P-3. Il token scaduto dalla conferma**: `E_TOKEN`, come l'usato e l'inesistente.
- **P-4. Il privato già cliente di X.** La madre salta `fn_crea_cliente` (passo 5) e fa solo la veste; sulla domanda
  `cliente_id` resta vuoto, come dice il `COMMENT` della colonna («quando la conferma ne crea uno»). Il ramo non è
  costruito: il 20 aggancia un soggetto che non era cliente di A.
- **P-5. La società che c'è.** `fn_esito_conferma_iscrizione` manda all'operatore con `PARTITA_IVA` per due condizioni
  (`tipo_soggetto_id <> 'PF'` **oppure** `partita_iva` presente): il 31 costruisce solo la seconda.
- **P-6. Due conferme insieme.** Il lucchetto c'è; il caso si costruisce con `dblink`, come il 14 di
  `test-credenziale-dell-email-v1` (e come quello si salta sullo scratch senza la connessione).
- **P-7. La società dal verbo.** La domanda di natura `SC` (dati societari, il referente come nome del contatto,
  Q-L8-6) e la sua conferma `NUOVO`, che crea il soggetto con `fn_crea_soggetto_pg`.
- **P-8. Il limite della ricevuta è caduto con L8.** L3 dichiarava «non provato: la ricevuta vera rifiutata», perché
  la ricevuta vuole un conto `SHOP` e «nessuna strada del database ne crea uno (`fn_crea_billing_account` non ammette
  `canale_origine`)» (archivio §5.15.4; la stessa frase in `shop/test-ricevute-nella-grammatica-documenti-v1`). Da L8
  `fn_crea_billing_account` ammette `canale_origine`, e `SHOP` è un valore di `config.canale_origine`: la ricevuta
  vera si costruisce. Il caso: rifiutata col soggetto da verificare, nasce dopo la verifica; i due test tolgono la
  dichiarazione del limite. Se alla costruzione la ricevuta chiede altro che il conto, lo si scrive qui.
- La fattura **emessa** dopo la verifica: il 16 prova che la check non ha più motivi e che il BB del conto non frena;
  l'emissione è la strada di sempre, coi suoi test. Coperto per composizione.

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti di L9, 2026-12-07: 6 guide, 1 nota). Rilette con le
tabelle del §5.6.5 e del §5.15.14: le dieci «indietro» sono corrette in L8.

| Guida o nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **coerente**: §8.2 racconta già l'iscrizione da sé (L8); la ricevuta del soggetto da verificare (§6) è scritta come regola, senza il limite del test |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **coerente** (corretta in L8); la firma vecchia di `fn_invita_veste` si toglie quando si ritira |
| [Messaggi-di-Errore-e-Generazione-Log](../../guide/Messaggi-di-Errore-e-Generazione-Log.md), [presidi-e-registri-del-debito](../../guide/presidi-e-registri-del-debito.md) | **coerenti**: nominano il catalogo dei codici con regole che L9 non cambia |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md), [automazione-db](../../guide/automazione-db.md) | **coerenti** (la seconda corretta con Q-L8-15) |
| [_identificativo-fiscale](../../dbzero/anagrafiche/_identificativo-fiscale.md) | **coerente** (corretta in L8) |
| [fatturazione](../../guide/fatturazione.md), [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) (dal §5.6.5) | **coerenti**: la prima ha il motivo del soggetto da verificare; la seconda parla solo del motivo dell'IVA e nomina la check |

Orfani: `anagrafiche.fn_esito_conferma_iscrizione` è la tabella del punto 8, cioè un concetto del dominio: §8.2 di
`architettura-multi-face-auth` la racconta e non la nomina. `shop.trgfn_ricevute_guard_soggetto_da_verificare` è un
dettaglio: la regola la nomina col codice. Q-L9-3.

**Che cosa non entra in L9, perché aspetta il BE.** Tre ritiri DB sono legati a un passaggio del BE che non è
avvenuto: la firma vecchia di `fn_invita_veste` (L7), il ponte del JSON del token (Q-TK-2, L6) e l'`EXECUTE`
dell'app su `fn_accendi_veste` (L6). La sessione DB non legge `backend/` e non sa se il BE è passato. Q-L9-2.

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-L9-1 | Dove stanno i casi P-1 … P-8 | **Un file nuovo**, `anagrafiche/test-iscrizione-percorsi-v1` (P-1 … P-5, P-7), con le fixture di `test-iscrizione-v1`. P-6 sta in un file suo, perché si salta senza `dblink`. P-8 va in `test-soggetto-da-verificare-v1`, accanto alla fattura, e `shop/test-ricevute-nella-grammatica-documenti-v1` toglie il limite. `test-iscrizione-v1` ha 42 casi in 721 righe: allungarlo mescola il percorso base coi rami |
| Q-L9-2 | I tre ritiri che aspettano il BE | **Escono da L9 ed entrano nel passo 8 della testata**, accanto ad `activate-shop` e all'`INSERT` dell'app: è lo stesso momento, quello in cui il BE è passato. L9 si chiude col lato DB intero e con la richiesta consolidata, che li nomina come «dopo il vostro passaggio il DB ritira» |
| Q-L9-3 | `fn_esito_conferma_iscrizione` senza una guida che la nomini | **Nel «Vedi anche» di `architettura-multi-face-auth`**, come `fn_login_freno_passo`: è la tabella dei quattro esiti che §8.2 racconta |

✅ **Tid, 2026-12-07: Q-L9-1 … Q-L9-3 come proposto; il via a L9.**

**Che cosa si scriverà** (col via di Tid, 2026-12-07): la nota di `E_TOKEN` nel CSV (nessun changeSet: il CSV
dei codici si ricarica); i pgTAP di P-1 … P-8 secondo Q-L9-1; con Q-L9-3 il «Vedi anche»; la richiesta al team BE/FE
consolidata (§5.6.5, L7 §5.15.12, §5.15.13, L8 §5.15.14, e la nota di `E_TOKEN`), in una sezione sola che prende il
posto delle sei sparse. Se un caso di P-1 … P-8 trova un difetto, il difetto si corregge in un changeSet di L9.

**La costruzione** (2026-12-07, in corso). Scritto e provato sullo scratch (`scripts/prova_changeset.py` con uno
YAML vuoto come veicolo, da owner; il P-8 anche come app, da `postgres` con `SET LOCAL ROLE zeroerp_app`):

- `anagrafiche/test-iscrizione-percorsi-v1` (P-1 … P-5, P-7, 12 casi): **10 verdi, 2 rossi** (11, 12: F-18,
  qui sotto). La natura estera è una fixture (`PGTAPIFR`, privato francese, codice di 13 cifre): il seed ha nature
  solo italiane, e il modello ne ammette di ogni stato.
- `anagrafiche/test-iscrizione-conferme-insieme-v1` (P-6, 6 casi): 4 verdi; il 5 e il 6 (il lucchetto tenuto da
  una sessione `dblink`) si saltano sullo scratch, che non ha il canale, e girano col runner su dbdev.
- `anagrafiche/test-soggetto-da-verificare-v1` (P-8, plan 19 → 21): il 10-bis (la ricevuta vera sul conto `SHOP`,
  rifiutata) e il 16-bis, verdi da owner e da app. ⚠️ **Corretto rispetto all'analisi**: «dopo la verifica la
  ricevuta nasce» vale solo da owner. `shop.ricevute` ha una sola policy, in lettura per il cliente: dall'app
  l'`INSERT` lo ferma la RLS (`42501`, letto sullo scratch). I guard `BEFORE` parlano prima della RLS, quindi il
  16-bis prova che il guard del soggetto non frena più, e accetta i due esiti. I tre rossi di sempre da owner (4, 7,
  19) restano gli stessi, e da app sono verdi.
- `shop/test-ricevute-nella-grammatica-documenti-v1`: il limite **resta**, col motivo giusto. Il conto `SHOP` ora
  si crea, ma la ricevuta non ha una strada di scrittura per l'app (nessuna policy di `INSERT`, nessun verbo), e il
  test gira come l'app: il percorso con lo storico si prova quando lo shop avrà un verbo. La sola dichiarazione è
  riscritta.
- La nota di `E_TOKEN` in `codici_errore.csv` riscritta (1357 righe a cinque campi, nessun CRLF).
- Q-L9-3: `fn_esito_conferma_iscrizione` nel «Vedi anche» di `architettura-multi-face-auth`, e nominata in §8.2.

**F-18. Una società non può completare l'iscrizione** (dal 11 di `test-iscrizione-percorsi-v1`). La conferma di
una società nuova risponde `E_TIPO_INDIRIZZO_NON_PERMESSO`. La domanda porta gli indirizzi che la natura vuole
(Q-L8-10): per `SC`, `SP` ed `ENC` l'unico obbligatorio è la **Sede legale**. La madre della conferma passa gli
stessi indirizzi al ruolo cliente nuovo (`p_indirizzi := v_isc.indirizzi`), e il ruolo `CL` non ammette la Sede
legale (`config.tipi_ruolo_tipi_indirizzo`: Fatturazione obbligatoria, poi Domicilio fiscale, Residenza, Posta,
Spedizione, Fornitura). Il privato passa perché il suo primo obbligatorio è la Residenza, che il ruolo ammette. Il
difetto non si vede alla domanda: la prova della nascita crea il soggetto, non il ruolo. Quindi la guida
[gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) («un indirizzo sbagliato risponde subito, non
al link») non è vera per la società, che scopre il rifiuto dopo aver scelto la password. Vale anche per
l'approvazione, che passa dalla stessa madre.

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-L9-4 | Gli indirizzi del ruolo cliente di un soggetto **nato** dalla domanda (F-18) | **(a) Dal soggetto, come Q-L8-14**: gli indirizzi della domanda vanno solo al soggetto (la madre del soggetto li scrive con la copia degli obbligatori, e la prova della nascita li controlla). Il ruolo cliente nuovo riceve come Fatturazione l'indirizzo del soggetto appena nato (Fatturazione, Domicilio fiscale, Sede legale) con `fn_copia_indirizzo_soggetto_su_ruolo`, come per il soggetto che c'era. Una regola sola per i due rami, e la conferma non può più fallire sugli indirizzi del ruolo. Rivede una frase di Q-L8-10 (2026-12-07: «il cliente nuovo con `p_indirizzi`»); la colonna e la prova restano. Per il privato il ruolo riceve la Fatturazione invece della Residenza. (b) Passare al ruolo gli indirizzi della domanda filtrati sui tipi che il ruolo ammette, e far provare anche il ruolo alla domanda: due regole su che cosa riceve il ruolo, e il filtro ricopia la matrice dei tipi. Costo di (a): un changeSet su `fn_applica_conferma_iscrizione` (il `CASE` di `p_indirizzi` cade, la copia vale per i due rami), la frase della guida degli indirizzi. **✅ Tid, 2026-12-07: (a)**, come proposto |

**F-18 costruito** (2026-12-07, Q-L9-4 (a), `20_code/anagrafiche/20261207-07`, il prossimo libero). Generato dal
`20261206-71`, unico sulla funzione e uguale al corpo vivo (confrontato): la copia dell'indirizzo del soggetto
come Fatturazione vale per i due rami (cade `NOT v_nuovo`), il cliente nasce con `p_indirizzi` vuoto, e il
`COMMENT` lo dice. Il rollback rimette corpo e `COMMENT` del `-71`. La prova sullo scratch: `test-iscrizione-percorsi-v1`
10/12 senza, **12/12 con** (l'11 e il 12 sono il controesempio); `test-iscrizione-v1` 42/42,
`test-iscrizione-conferme-insieme-v1` 6/6 (il 5 e il 6 saltati), `test-iscrizioni-tabella-v1` 15/15,
`test-comment-al-presente-v1`, `test-corpo-funzione-senza-commenti-v1`, `test-riferimenti-morti-v1` uguali e verdi.
Cancelli puliti, tutti quelli del CI. Limite dichiarato: il soggetto deve avere uno dei tre tipi (Fatturazione,
Domicilio fiscale, Sede legale); le nature del seed ne hanno sempre uno obbligatorio (`PR`, `DI`: Domicilio
fiscale; `SC`, `SP`, `ENC`: Sede legale). Una natura configurata senza nessuno dei tre lascerebbe il ruolo senza
indirizzo, e il guard del ruolo lo fermerebbe alla conferma: è la lista di Q-L8-14, che resta.

**Le guide di F-18** (`scripts/guide_coinvolte.py` sul changeSet, 2026-12-07: 27 guide, la più parte per oggetti
generici come i soggetti e le vesti, con regole che F-18 non cambia: coerenti):

| Guida o nota | Esito |
| --- | --- |
| [gestione-degli-indirizzi](../../guide/gestione-degli-indirizzi.md) | **indietro, corretta**: gli indirizzi della domanda sono del soggetto; il ruolo cliente senza indirizzi riceve la Fatturazione dal soggetto, appena nato o che c'era |
| [generazione-cliente](../../guide/generazione-cliente.md) | **indietro, corretta**: la stessa frase |
| [_copia-indirizzo](../../dbzero/anagrafiche/_copia-indirizzo.md) | **indietro, corretta**: il chiamante della conferma copia anche per il soggetto appena nato |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **coerente**: §8.2 dice che il soggetto nasce dagli indirizzi della domanda, e del ruolo non dice niente |
| `risorse-umane-e-accessi`, `soggetti-e-ruoli-anagrafici`, `architettura-permessi-e-autorizzazioni`, `gestione-delle-istanze-utility`, `automazione-db` e le altre | **coerenti**: nominano vesti, soggetti, clienti e la regola CLEANUP_AT, che F-18 non tocca |

**La verifica** (`/verifica-db` in una sessione nuova, 2026-12-07; `20261207-07` non applicato su dbdev, il corpo
del `-71` uguale a quello vivo). Il changeSet cambia solo i tre punti dichiarati. Due difetti, corretti nei file
non applicati:

- **Il `COMMENT` della colonna `anagrafiche.iscrizioni.indirizzi`** (dal `20261206-69`) diceva ancora «i tipi che
  la natura e il ruolo cliente vogliono» e che la conferma li scrive «sul soggetto e sul cliente nuovo». Il verbo
  della domanda non guarda i tipi del ruolo, e dopo Q-L9-4 il ruolo non riceve gli indirizzi della domanda. Il
  `COMMENT` nuovo entra in `20261207-07`, col vecchio nel rollback.
- **Nessun test guardava gli indirizzi del ruolo del soggetto nato.** L'11 di `test-iscrizione-percorsi-v1` vede
  solo `CONFERMATA`, il 20 di `test-iscrizione-v1` il soggetto che c'era. Il **13** (plan 12 → 13) li costruisce per
  la società e per il privato francese: la sola Fatturazione, dal soggetto. Rosso senza il changeSet, verde con.
- Allineati: l'intestazione di `test-iscrizione-v1` (plan 40 → 42, come il `plan()`), la frase di Q-L8-10 rivista
  da Q-L9-4 (barrata, con la data).

La prova sullo scratch, da owner (`scripts/prova_changeset.py`): `test-iscrizione-percorsi-v1` 10/13 senza, **13/13
con**; `test-iscrizione-v1` 42/42; `test-iscrizione-conferme-insieme-v1` 6/6 (il 5 e il 6 saltati: nessun canale
`dblink` sullo scratch); `test-iscrizioni-tabella-v1` 15/15; `test-soggetto-da-verificare-v1` 18/21, i tre rossi di
sempre da owner (4, 7, 19: la postura dell'app); `test-comment-al-presente-v1`, `test-corpo-funzione-senza-commenti-v1`,
`test-riferimenti-morti-v1` verdi. Le note `_indirizzi-obbligatori` e `_tipo-indirizzo-ammesso`, che lo script trova
sul changeSet, non parlano dell'iscrizione: **coerenti**. Il `CSV` dei codici è `M` su un file pushato, ma il suo
changeSet è `runOnChange` con `validCheckSums: ANY`: si ricarica.

#### 5.15.16 La richiesta al team BE/FE, consolidata (2026-12-07)

Prende il posto delle cinque richieste sparse (§5.6.5, L7 §5.15.12, i lotti chiusi §5.15.13, L8 §5.15.14), che restano
dove sono, marcate. **Chi va per primo:** il DB. L1 … L8 sono applicati su dbdev, quindi il BE può partire da tutto ciò
che segue; la nota di `E_TOKEN` (L9) esiste dopo l'apply di L9. Le firme che il BE chiama oggi restano compatibili:
nessun passo qui sotto si rompe se il BE non lo fa subito. L'elenco è il punto di partenza, **non il confine**: le
voci «censite» chiedono di cercare tutti i lettori, non solo i file nominati.

**A. L'iscrizione da sé: le pagine anonime**
1. **La porta.** Il modulo nasce dall'indirizzo della richiesta, passato ai verbi così com'è (`p_indirizzo`). Il DB
   lo risolve con `script.fn_porta_dell_indirizzo` e si fida del BE sugli host ammessi: è il limite scritto del
   modello.
2. **Il modulo.** Chiede l'utility solo se l'azienda ne apre più d'una
   (`anagrafiche.fn_utility_aperte_iscrizione(azienda)`), poi la natura, i dati completi della persona o della società
   (per la società anche i dati societari e il referente) e gli **indirizzi** che la natura vuole, nella grammatica di
   `anagrafiche.fn_indirizzo_elemento`: basta il primo tipo obbligatorio. Chiama
   `anagrafiche.fn_registra_iscrizione(p_indirizzo, p_email, p_tipo_soggetto_dettaglio_id, p_token_hash,
   p_provenienza := l'IP del client, …, p_indirizzi)` **senza utente in sessione**, e manda l'email col link; la
   scadenza la rende il verbo. Il token lo genera il BE, e al DB arriva solo l'hash (D-IC-2).
3. **La risposta è sempre la stessa** («ti abbiamo scritto»), tranne gli errori dei dati: il verbo non dice mai che
   un soggetto esiste. Il throttle del BE per IP ed email sta accanto al freno del DB (`E_ISCRIZIONE_FRENATA`, col
   numero di minuti), non al suo posto.
4. **Il link.** `anagrafiche.fn_iscrizione_del_token(hash)` dice se chiedere la password, poi
   `anagrafiche.fn_conferma_iscrizione(hash, password_hash, ip)`, senza utente in sessione: `CONFERMATA` (si entra),
   `RICHIESTA` (un messaggio, nessun accesso), `RIFIUTATA` (la revoca tiene). Una conferma fermata non consuma il
   link.
5. **L'email arriva a 254 caratteri** (`anagrafiche.contatti.email` è `varchar(254)`): i serializer e i form che la
   limitano si allineano.

**B. L'operatore**
6. **Le domande in `RICHIESTA`** della sua azienda (`anagrafiche.iscrizioni`, sotto RLS), col `motivo`
   (`ALTRA_PERSONA`, `DA_VERIFICARE`, `EMAIL_NON_TRA_I_CONTATTI`, `PARTITA_IVA`), i dati dichiarati e gli indirizzi.
   `anagrafiche.fn_approva_iscrizione(id)`: se rende `serve_invito`, il BE manda l'invito che esiste per la veste resa
   (`identita_id`). `anagrafiche.fn_rifiuta_iscrizione(id, motivo)`, col motivo obbligatorio.
7. **Il soggetto da verificare.** Il segno dove il soggetto si mostra (scheda, liste, la scelta del cliente). Il
   gesto «Verifica» sulla scheda, proposto da `anagrafiche.fn_check_verifica_soggetto` e nascosto senza il livello
   `TUTTO`, chiama `anagrafiche.fn_verifica_soggetto`. La verifica si propone anche quando l'operatore crea un cliente
   su un soggetto da verificare.
8. **La finestra di correzione dell'identificativo.** Il form accende codice fiscale, partita IVA e stato per
   l'operatore col livello `TUTTO` dentro la finestra (la regola di `dbops.fn_non_editable_fields`); per spiegare un
   campo spento legge `anagrafiche.fn_check_correzione_id_fiscale(soggetto)`.
9. **L'utility aperta all'iscrizione.** Il segno `aperta_iscrizione` nella riga dell'utility gestita dall'azienda,
   in lettura e in scrittura.
10. **I parametri dell'iscrizione** (`iscrizione_categoria_cliente`, `_fatturazione_ordini`, `_valuta`,
    `_modalita_pagamento`, `_termine_pagamento`, con l'override per azienda; `iscrizione_freno_*`,
    `iscrizione_token_ore`). La maschera dei parametri li mostra, e l'operatore dell'azienda scrive gli override. Un
    codice che non c'è lo rifiuta il DB (`E_PARAMETER_OVERRIDE_VALUE_INVALID`).

**C. Gli inviti e i token**
11. **L'invito passa dalla madre della credenziale.** `PortaleRepository.create_auth_user_portale` si ritira:
    l'invito chiama `anagrafiche.fn_invita_veste` con l'email (e la credenziale confermata, Q-CR-3), che trova o crea
    la credenziale e rende `riusata`; il tipo del token (invito o attivazione cross) si sceglie da lì. Due rifiuti
    nuovi: `E_CREDENZIALE_DA_CONFERMARE` (il dialogo di conferma, come per l'operatore, con
    `script.fn_get_credenziale_per_email`) ed `E_CREDENZIALE_ALTRA_PERSONA`. Vale per il cliente **e per il
    fornitore**.
    ✅ **BE 2026-12-07** (non committato; il FE no, vedi sotto): `InvitoPortaleService._veste_dell_invito` legge la
    credenziale dell'email (`AuthRepository.get_credenziale_per_email`, estratta in core per Q-BE-C11-1:
    `AmmSoftwareService` e `crea_primo_amministratore` la chiamano da lì) e la veste con `find_veste_credenziale`: se
    la credenziale ha già la veste è il reinvio, senza consenso (accesa: `E_INVITO_PORTALE` come prima); altrimenti
    `PortaleRepository.invita_veste` chiama il verbo con l'email (parametri per nome) e `riusa_auth_user_id`, che le
    view dei due inviti leggono dal corpo (`optional_int`) e passano a `invia_*`/`reinvia_*`. `nuovo_utente` nella
    risposta è `not riusata`. Ritirati `create_auth_user_portale`, `_build_unique_username`, `_username_exists`,
    `_ensure_auth_user`, `_ensure_identita`: **lo username lo sceglie il DB** (censimento F24). Test: il service coi
    mock (il rifiuto del verbo ferma l'invito prima del token), la view (il consenso dal corpo al service, cliente e
    fornitore), `test_creazioni_dalle_madri_db` 4 riscritto sulla firma con l'email (senza consenso e con un altro id
    `E_CREDENZIALE_DA_CONFERMARE`, col consenso `riusata`), `portale/tests/db/test_invito_portale_db` nuovo (il
    percorso del service sul DB vero: email nuova, reinvio senza consenso, un altro cliente vuole il consenso, veste
    accesa). Per il DB: **dopo 11** la firma di `fn_invita_veste` con `auth_user_id` non ha più chiamanti BE, e si
    ritira appena il commit è su `Tito-dev`.
    - **Q-FE-C11-1** (regola del 2): il dialog del consenso al riuso, con la sua logica, stava in
      `OperatoreDrawer.vue`; `PortaleAccessoPanel.vue` è il secondo consumatore. ✅ **Decisa** da Tid il 2026-12-07:
      si estrae il BB.
    - **Q-FE-C11-2** (perimetro): `fn_get_credenziale_per_email` rende lo username e le vesti della credenziale,
      anche su soggetti e aziende che l'operatore non vede? ✅ **Decisa** da Tid il 2026-12-07: le sole vesti del
      perimetro. Il perimetro lo dà già il DB: la funzione è `SECURITY INVOKER` e legge `identita_digitali` sotto la
      row level security (le vesti CLIENTE le vede l'operatore della loro azienda, le altre tutti), quindi il BE non
      filtra niente; lo prova `test_invito_portale_db` 5 (l'operatore di un'altra azienda legge la credenziale ma non
      la veste CLIENTE). Guida coerente, aggiornata al §8.1 di `architettura-multi-face-auth` (lì c'era ancora «oggi
      il backend crea da sé la credenziale»).
    ✅ **FE 2026-12-07** (non committato): estratti `useRiusoCredenziale` (sopra `useForzaturaConfermata`: la lettura
    della credenziale fra i due tempi con l'email del gesto, la dichiarazione `{ riusa_auth_user_id }`, la domanda
    nuova che rilegge, la credenziale sparita) e `RiusoCredenzialeDialog` (la frase di spiegazione è del dominio,
    prop `spiegazione`), con la spec; `OperatoreDrawer` li usa al posto della sua copia; `PortaleAccessoPanel`
    invita col gesto a due tempi e legge la credenziale da `getCredenzialeInvitoCliente/Fornitore` (endpoint BE
    nuovi `…/invita-portale/credenziale/?email=`, permesso dell'invito); `invitaClientePortale` /
    `invitaFornitorePortale` portano `riusa_auth_user_id`. I testi comuni del dialog passano in
    `common.riuso_credenziale.*` (da `amministrazione.riuso_*`; la radice in cima `riuso_credenziale.*` spostata
    sotto `common` dalla /verifica del 2026-12-08, §7 delle radici i18n), più `portale.riuso_spiegazione`; `portale.invito_errore`,
    che nessuno leggeva più, è tolta. Catalogo BB (BE e FE) e indici rigenerati.
12. **L'accettazione dell'invito passa dal verbo.** In `attiva_veste` (`apps/core/services/invito_veste.py`), al
    posto di `svc.consume` + `repo.attiva_identita`: `anagrafiche.fn_accetta_invito_veste(hash, token_tipi, ruoli,
    ip)`, nella stessa transazione della password, con la validazione della password prima (una password rifiutata
    non brucia il link). Il verbo risponde `E_TOKEN` per ogni rifiuto.
    ✅ **BE 2026-12-07** (non committato): `attiva_veste` chiama il verbo (`TokenService.accetta_invito_veste` →
    `TokenRepository.accetta_invito_veste`, BB nuovo a catalogo) con i tipi e le vesti della porta, poi la password,
    in una transazione; la lettura senza consumo resta (decide se chiedere la password e la valida prima), e la
    password va solo alla credenziale letta, quella che il verbo rende. `AuthRepository.attiva_identita` è ritirata:
    i due test DB che la usavano (`test_revoca_veste_db` 3-4, `test_operatore_altre_vesti_db`) passano ora da un
    token vero e dal verbo; `test_token_veste_db` 3-ter e 3-quater provano il giro intero sul DB (veste accesa, l'altra
    spenta, token consumato con l'IP, password; il link usato non riattiva). Il FE non cambia: le pagine
    d'attivazione mostrano il messaggio dell'envelope. Per il DB: **dopo 12** l'`EXECUTE` dell'app su
    `anagrafiche.fn_accendi_veste` si può togliere, appena il commit è su `Tito-dev`; nessun altro chiamante BE.
13. **Il token scrive la veste in colonna.** `token_repository.create` scrive `identita_id` in colonna e non più in
    `meta`; `invalidate_for_identita` filtra sulla colonna; `extract_identita_id_from_token_meta` si ritira. Il
    token di una domanda lo scrive solo il DB, col tipo `ISCRIZIONE`.
    ✅ **BE 2026-12-07** (non committato): `TokenService.create(…, identita_id=)` e `TokenRepository.create` scrivono
    la colonna, `InvitoVeste.emetti` non mette più la chiave nel `meta`; `invalidate_for_identita` filtra
    `identita_id = … OR identita_id IS NULL`; `risolvi_token` legge la veste dalla colonna
    (`TokenService.validate_veste`, BB nuovo a catalogo) ed `extract_identita_id_from_token_meta` è ritirata. Il
    `test_token_veste_db` usava due vesti finte nel meta, che la FK composita rifiuta: ora vesti vere, più il caso
    3-bis (la colonna scritta, il meta senza la chiave). Per il DB: **dopo 13** il ponte (`a01`, la funzione,
    `chk_token_monouso_veste_come_meta`) si può ritirare, appena il commit è su `Tito-dev`; nello stesso giro
    la pagina manuale `dbzero/config/manual/token_monouso.md` («Il ponte col backend»: dice ancora che il backend
    scrive la veste in `meta.identita_id`).
    🔎 **`/verifica` di C11-C13, 2026-12-08** (non committata, come il resto): `GET …/invita-portale/credenziale/`
    chiedeva la sola lettura del cliente o del fornitore (`view`) mentre l'invito chiede `add`, e rende lo
    username di un'email qualunque: ora `get_accesso = "add"` sulle due view, col test
    (`test_invito_portale_views` 7, rosso senza la correzione). Guide indietro sul punto 12, aggiornate:
    `architettura-multi-face-auth` §3.1 e `architettura-permessi-e-autorizzazioni` («l'accensione di una
    veste»: il limite che resta è l'`EXECUTE` dell'app su `fn_accendi_veste`); `risorse-umane-e-accessi`
    coerente. Pagine manuali BE allineate (`api_invito_operatore`, `api_invito_portale_shop`: il verbo del
    link, la colonna `identita_id`, il consenso, l'endpoint della credenziale). La radice i18n
    `riuso_credenziale.*`, nuova in cima, è passata sotto `common` (§7 delle radici). La riga
    `security.attivazione_veste_fallita`, sparita col punto 12 (scattava sul rowcount 0 di `attiva_identita`), è
    tornata sul rifiuto del verbo (`motivo=` il codice del DB, letto da `db_error_code`) e sulla credenziale
    diversa: test `test_invito_veste` 10/10b e `test_token_veste_db` 3-quinquies (la corsa sul DB vero, `E_TOKEN`),
    rossi senza la riga.
14. **Domanda aperta (Q-CR-7):** il login delle porte usa lo username o l'email?

**L'analisi BE di C11-C13 (2026-12-07, letta sul catalogo di dbdev).** Ordine proposto: 13, 12, 11.
- **13** non dipende da nulla: `chk_token_monouso_veste_come_meta` ammette un `meta` senza la chiave, quindi
  `TokenService.create` riceve `identita_id` e `TokenRepository.create` lo scrive in colonna; `InvitoVeste.emetti`
  lo toglie dal `meta`; `invalidate_for_identita` filtra `identita_id = … OR identita_id IS NULL` (la stessa
  semantica di oggi: i token senza veste si spengono anch'essi). Vale per le tre porte, operatore compreso.
- **12** in `attiva_veste` (tutte le porte): la lettura senza consumo resta, perché decide se chiedere la password e
  la valida prima; nella transazione `fn_accetta_invito_veste(hash, porta.token_tipi, porta.ruoli, ip)` al posto di
  `consume` + `attiva_identita`, poi la password. Si ritirano `AuthRepository.attiva_identita` (nessun altro chiamante
  di produzione; due test DB la usano come fixture) ed `extract_identita_id_from_token_meta`: la veste la rende il
  verbo. Il rifiuto della corsa (token consumato fra lettura e verbo, veste sparita) diventa `E_TOKEN`.
- **11** cambia un comportamento: oggi la credenziale di un'email che c'è si riusa **in silenzio**; col verbo serve
  il consenso (`E_CREDENZIALE_DA_CONFERMARE`), quindi il pannello dell'invito (`PortaleAccessoPanel`) prende il
  dialog di conferma dell'operatore (`useForzaturaConfermata`) e una lettura `fn_get_credenziale_per_email` con il
  permesso dell'invito, non quello dell'amministrazione. Il reinvio su una veste che c'è non chiede consenso: la
  credenziale si trova con `fn_get_credenziale_per_email` e la veste con `find_veste_credenziale`. Si ritirano
  `create_auth_user_portale`, `_build_unique_username`, `_ensure_auth_user` (lo username lo sceglie il DB: censimento
  F24). **Q-BE-C11-1** (a Tid): la lettura della credenziale per email ha oggi una sede sola,
  `AmmSoftwareRepository.get_credenziale_per_email`; il portale è il secondo consumatore, e per la regola del 2 si
  estrae in `AuthRepository` (core), con l'endpoint dell'operatore che la chiama da lì. ✅ **Decisa** da Tid il
  2026-12-07: sì; il via a 13, poi 12, poi 11.

**L'analisi BE/FE di B6-B10 (2026-12-08, letta sul catalogo e sul codice).** Nel BE/FE non c'è niente del
blocco B: è tutto da costruire. Guide lette: `soggetti-e-ruoli-anagrafici` (§La finestra di correzione,
§Il soggetto da verificare), `architettura-multi-face-auth` §8.2, `risorse-umane-e-accessi`: coerenti col
blocco; `risorse-umane-e-accessi` è **indietro** su C11-C12 (le righe della madre della credenziale e
dell'accensione dicono ancora «oggi il backend chiama la forma vecchia / la chiama da sé»), corretta in questo
giro. Le altre (`automazione-db`, `configurazione-e-gestione-parametri`, `emittenti-fiscali`, note di dominio
`_identificativo-fiscale`, `_emittente-del-billing-account`) toccano gli oggetti senza dire niente che il
blocco cambi: coerenti.

- **6, le domande in `RICHIESTA`.** I due verbi e i quattro codici `E_ISCRIZIONE_*` ci sono (policy generate).
  ⛔ **Manca il prerequisito DB della lista**: la coda è una `ListaConfigurabile`, e la lista nasce dal seed
  `ui` (`lista_definizione`, `lista_colonna`, preset) che non c'è; il BE la registra in `_LISTE` con la sua
  whitelist. → **richiesta al team DB R-B6-1**: la lista `anagrafiche.iscrizioni` (colonne: data, porta,
  azienda, email, natura, nome o ragione sociale, identificativo, `motivo`; filtro di partenza sullo stato
  `RICHIESTA`), sopra la tabella o una vista `security_invoker` che porti i display field (porta, natura,
  azienda). Il dettaglio di una domanda (i dati dichiarati e gli `indirizzi`) lo legge il BE dalla tabella.
  L'invito dopo l'approvazione: `InvitoVeste.emetti` + `spedisci` partono già da una veste che c'è; la sequenza
  sta oggi solo in `InvitoPortaleService._invia_invito_common`. L'approvazione è il secondo consumatore →
  **regola del 2**: si estrae «invita la veste che c'è» (porta della veste, emetti in transazione, spedisci
  fuori, con l'azienda per il link) e `_invia_invito_common` la chiama (Q-BE-B6-1). Il rifiuto usa
  `MotivoDialog` con `obbligatorio`. Il menu non ha un cancello per oggetto: la voce sta sotto
  `anagrafiche` con `requireArea`, il livello `TUTTO` sul cliente lo giudica il verbo.
- **7, il soggetto da verificare.** `da_verificare` non è letto da nessuna parte. Lato BE: il dettaglio
  (`soggetti_repository` 383-410), `list_soggetti`, il lookup del conto (`_LOOKUP_SELECT_COLUMNS`) e la
  scelta del soggetto in `SoggettoResolver` (che legge `list_soggetti`). Il gesto «Verifica» sulla scheda
  sul modello di `can_elimina_dati_societari` (primo motivo di `fn_check_verifica_soggetto` →
  `can_verifica` + `_reason`/`_reason_key`/`_dettaglio`; nascosto senza `TUTTO` sul cliente). Dopo «crea
  cliente» su un soggetto da verificare, il drawer propone il gesto. ⛔ **Prerequisiti DB per le due liste
  configurabili**: la colonna `da_verificare` in `vw_clienti_lista` e nel catalogo colonne di
  `anagrafiche.soggetti` e `anagrafiche.clienti` → **richiesta R-B7-1**. Il dettaglio, il lookup e il
  resolver non aspettano il DB.
  ✅ **BE/FE 2026-12-08, senza le liste** (committato, `3b15ecd74`): `da_verificare` nel dettaglio, in `list_soggetti`
  e nel lookup delle forniture (`_LOOKUP_SELECT_COLUMNS`); la terna `can_verifica_soggetto_*` nel dettaglio
  (`_terna_primo_motivo` su `check_verifica_soggetto`); `POST soggetti/<id>/verifica/` → `fn_verifica_soggetto`,
  `{verificato}` (`false` = era già spento), `model_permission` sul **cliente** (il livello che il verbo
  chiede): la rotta è ritagliata dal perimetro del soggetto in quello del cliente in
  `test_catalogo_oggetti_rotte`, come i conti bancari. FE: il composable `useVerificaSoggetto` (chi vede il
  gesto: `TUTTO` sul cliente; la conferma; il verbo), usato dalla scheda (avviso in cima, «Verifica» spento
  col motivo) e da `ClienteDrawer`, che dopo la creazione su un soggetto da verificare **propone** la
  verifica; il segno «Da verificare» nei risultati di `SoggettoResolver` (che lo passa alla scelta) e in
  `IstanzaUtilityLookup`. Test: `test_soggetto_verifica_db` 1-3 sul DB vero (verifica e ripetizione; fuori
  azienda: la terna e il 403 col segno acceso; il lookup), `useVerificaSoggetto.spec` 1-4,
  `ClienteDrawer.spec` 11. Manuale `api_soggetti` §1, §3, §15. Guida `soggetti-e-ruoli-anagrafici` e nota
  `_emittente-del-billing-account` coerenti. ⏳ Restano le colonne delle due liste, dopo R-B7-1.
- **8, la finestra di correzione.** Il form **la segue già**: `SoggettoForm` spegne CF e P.IVA da
  `non_editable_fields`, che il BE chiede a `dbops.fn_non_editable_fields` sul record (dal 2026-11-09).
  Mancano due cose: il **motivo** del campo spento (primo motivo di `fn_check_correzione_id_fiscale`,
  stessa forma del punto 7, come hint sotto i tre campi) e lo **stato** del soggetto, che il form e il
  dettaglio oggi non hanno (Q-BE-B8-1).
  ✅ **BE/FE 2026-12-08** (committato, `3b15ecd74`): il dettaglio porta `stato_id`, `stato_iso2`,
  `stato_descrizione` e la terna `can_correggere_id_fiscale_*` (`SoggettiRepository.check_correzione_id_fiscale`,
  primo motivo); `stato_id` entra nella PATCH (`SOGGETTO_UPDATE_COLS`, `null` è un 400). Il lock non è del BE:
  `dbops.lock_columns_conditional` copre già i tre campi. FE: `useSoggettoForm` ha `stato_id` e il lookup
  degli stati; `SoggettoForm` il select «Stato dell'identificativo fiscale», spento da `non_editable_fields`,
  e la frase del motivo una volta sola sotto i tre campi, solo se ne spegne almeno uno. In creazione il
  drawer preseleziona lo stato `proposto` prima della sua fotografia e manda `stato_iso2`. Test:
  `test_soggetti_id_fiscale_immutabile_db` 4-6 sul DB vero (finestra aperta: stato e P.IVA si correggono;
  azienda altrui: `E_SOGGETTO_ID_FISCALE_ALTRA_AZIENDA` col suo `reason_key` e lo stato spento; `stato_id`
  `null` è un 400), `SoggettoForm.spec` 1-5. Manuale `api_soggetti` §2-§4.
  ✅ **Regola del 2** (ok Tid 2026-12-08): la terna `can_<verbo>_*` dal primo motivo è l'helper privato
  `_terna_primo_motivo(prefisso, motivi)` di `soggetti_service.py`, usato da «Elimina i dati societari» e dalla
  finestra di correzione; lato FE `ternaDa(data, prefisso)` nel drawer.
- **9, l'utility aperta all'iscrizione.** `EmittenteFiscaleUtilitiesTab` (matrice) e il repository con la
  whitelist `UTILITIES_PARAMETRI`: si aggiunge `aperta_iscrizione` in lettura, scrittura e
  `_parametri_utility` (un booleano: `optional_bool`), una colonna `SiNoTag`/interruttore nella matrice.
  Il «ripristina» manda a `null` tutti i parametri: `aperta_iscrizione` non è un parametro di fabbrica e
  ne resta fuori. Il rifiuto `E_UTILITY_PDP_NON_APRIBILE` ha già la policy col campo. Nessun prerequisito DB.
  ✅ **BE/FE 2026-12-08** (committato, `3b15ecd74`): `UTILITIES_SEGNI` accanto a `UTILITIES_PARAMETRI` nel
  repository (lettura con `COALESCE(…, false)`, POST e PATCH), `_parametri_utility` lo legge con
  `require_bool` se presente (mai `null`: la colonna è NOT NULL); lo schema OpenAPI delle due scritture.
  `EmittenteFiscaleUtilitiesTab`: la colonna «Aperta all'iscrizione» (`SiNoTag` in lettura,
  `ToggleSwitch` nella modifica di riga), fuori da `PARAMETRI`, quindi fuori dal «togli i parametri».
  Test: `test_emittente_utility_gestita_db` 6-8 sul DB vero (apri e richiudi un'utility senza PDP, il
  ripristino non la tocca; col PDP `E_UTILITY_PDP_NON_APRIBILE` col campo, dal guard; `null` è un 400),
  lo spec del tab 5 (il ripristino esatto, senza il segno) e 6 (l'interruttore, clic vero). Manuale
  `api_emittenti_fiscali` §6.1-6.3; guida `emittenti-fiscali` coerente.
- **10, i parametri dell'iscrizione.** Compaiono da soli nella maschera (l'elenco è un dato) e il DB
  valida già i codici (`parameter_fk_surrogate`). ⚠️ **Il brief e il BE dicono due cose diverse su chi
  scrive l'override per azienda**: il brief «l'operatore dell'azienda», il BE (`ParameterOverrideView`)
  solo `IsAdminZeroERP`, e il FE mostra la scelta dell'ambito al solo SUPER_ADMIN (Q-BE-B10-1).

Ordine: **9** (nessuna dipendenza), **8**, **7** senza le liste, **6** e le colonne del 7 dopo il seed
del team DB (R-B6-1, R-B7-1). **10** non ha lavoro (Q-BE-B10-1 (a)). Le domande, ✅ **decise** da Tid il
2026-12-08:
- **Q-BE-B6-1** (regola del 2): estrarre «invita la veste che c'è» da `_invia_invito_common`, chiamata anche
  dall'approvazione. ✅ Sì.
- **Q-BE-B8-1**: lo stato del soggetto entra nel form (oggi non c'è, nemmeno in creazione), acceso solo
  dentro la finestra? ✅ Sì, come select degli stati, spento da `non_editable_fields` come CF e P.IVA, col
  motivo sotto i tre campi.
- **Q-BE-B10-1** (modello dei permessi): chi scrive l'override di un parametro per azienda? (a) resta il
  SUPER_ADMIN, e il punto 10 si riduce a «li mostra»; (b) l'operatore dell'azienda col livello `TUTTO`
  sull'area `config`, sulla sola azienda del suo perimetro: oggi la scrittura è del BE, quindi è un verbo
  DB nuovo (la regola dei domini nuovi: il permesso lo applica il DB), richiesta al team DB.
  ✅ **(a)**: l'override per azienda resta del SUPER_ADMIN. Il punto 10 è fatto (i parametri compaiono da
  soli nella maschera, il DB valida i codici): «l'operatore dell'azienda scrive gli override» è superato.

**L'analisi BE/FE di A1-A5** (2026-12-08). Guide: `architettura-multi-face-auth` §8.2 (coerente; la riga «le
API dell'iscrizione da sé: gli endpoint sono ancora stub» si aggiorna quando ci sono), `emittenti-fiscali`,
`risorse-umane-e-accessi`, `automazione-db`, nota `_identificativo-fiscale`: coerenti.
- **Cosa c'è.** Nessuna API: gli stub `shop/register/check-email/` e `portale/profile/activate-shop/` rispondono
  501. Il modello degli endpoint anonimi c'è, ed è il reset della password (`password_reset_views`): `AllowAny`,
  nessuna sessione, la porta dalla richiesta (`porta_della_richiesta`, `indirizzo_della_richiesta`), la stessa
  risposta per tutti, un throttle DRF accanto al freno del DB, il link dalla `url` della porta e mai dall'header
  `Host`. Il FE ha già le rotte pubbliche senza layout (`/reset-password/:token`, `/attivazione-portale/:token`).
- **Gli endpoint.** `POST …/iscrizione/` → `fn_registra_iscrizione` (il token lo genera il BE, al DB l'hash;
  `p_provenienza` = l'IP del client), poi l'email col link `<url della porta>/iscrizione/<token>`;
  `GET …/iscrizione/<token>/` → `fn_iscrizione_del_token` (chiedere la password?); `POST …/iscrizione/<token>/`
  → `fn_conferma_iscrizione(hash, make_password(…), ip)`: `CONFERMATA` apre la sessione come
  l'attivazione, `RICHIESTA` e `RIFIUTATA` un messaggio. A5: i serializer e i form dell'email a 254.
- ⛔ **Prerequisito DB, richiesta R-A-1**: il template email della domanda (in `config.email_template` ci sono
  reset, inviti, cambio password e la notifica generica: nessuno per il link dell'iscrizione).
- ⚠️ **Il modulo è anonimo, e i suoi elenchi no.** Nature, comuni, province, stati, forme giuridiche, tipi di
  indirizzo che la natura vuole: oggi li legge solo un utente autenticato. È la prima scelta (Q-BE-A-1).
- ⚠️ **Quali nature si propongono.** `fn_registra_iscrizione` prova la nascita del **soggetto**
  (`fn_crea_soggetto_da_iscrizione`, in un blocco annullato) ma non dice quali nature possono **iscriversi**:
  da leggere col team DB se la natura che non può diventare cliente si ferma alla domanda o solo alla
  conferma (Q-BE-A-2).

Le domande, ✅ **decise** da Tid il 2026-12-08:
- **Q-BE-A-1** (gli elenchi del modulo anonimo): (a) un endpoint solo, «il modulo della porta», che rende ciò
  che la porta propone (utility aperte, nature, stati, province, forme giuridiche, i tipi di indirizzo per
  natura), più la ricerca anonima dei comuni sotto throttle; (b) aprire `AllowAny` i lookup che esistono.
  ✅ **(a)**, l'endpoint «modulo» e la ricerca dei comuni.
- **Q-BE-A-2** (le nature dell'iscrizione): (a) quelle ammesse per il ruolo cliente (il config-resolver del
  ruolo `CL`, la stessa regola della creazione da operatore), col DB che le giudica alla domanda (richiesta
  R-A-2, se oggi non lo fa); (b) un elenco suo, «nature aperte all'iscrizione» per azienda (verbo e tabella
  nuovi, lavoro DB).
  ✅ **(a)**, le nature del ruolo cliente.

✅ **BE 2026-12-08, la domanda, il link e la conferma** (non committato): `POST /api/v1/auth/iscrizione/`,
`GET`/`POST /api/v1/auth/iscrizione/<token>/`, `AllowAny` come il reset (`views_iscrizione`,
`IscrizioneService`, `IscrizioniRepository`). Il corpo si legge sulla firma del verbo (chiave estranea 400
col campo); il token dal BB `TokenService.nuova_coppia()` (nuovo: la generazione resta una, `create` la usa),
al DB l'hash; l'email col link `<url della porta>/iscrizione/<token>` best-effort fuori transazione; la
password giudicata prima del verbo (`valida_nuova_password`, ora anche senza credenziale) e solo se il DB la
chiede. Throttle `IscrizioneRateThrottle` (3/15m) sulla domanda, `ConfermaTokenRateThrottle` sul link. Test
`test_iscrizione_da_se_db` 1-4 sul DB vero (domanda → link → `CONFERMATA` col soggetto da verificare; la
password rifiutata non brucia il link; la chiave estranea; il token inventato `E_TOKEN`). Guida
`architettura-multi-face-auth` §8.2 e «Non ancora costruito» aggiornate.
✅ **BE 2026-12-08, il modulo della porta** (non committato, Q-BE-A-1 (a)): `GET /api/v1/auth/iscrizione/modulo/`
rende in una lettura le utility aperte (`fn_utility_aperte_iscrizione`), le nature del ruolo `CL` col default
dell'azienda (il config-resolver, con la cascata dell'emittente della porta: `fn_resolve_emittente_fiscale_id`
modo `soggetto_ruolo`), e per ogni natura i tipi di indirizzo e le forme giuridiche; stati e province. Le
ricerche del modulo sono quattro, non una: il form dell'indirizzo chiede anche i CAP del comune e lo stradario.
`GET …/iscrizione/{comuni,codici-postali,stradario,stradario-generale}/`, sugli stessi repository
dell'operatore. Tutte vogliono una porta accesa (`E_PORTA_NON_TROVATA`, 404), sotto
`ModuloIscrizioneRateThrottle` (60/1m). `comune_id` dei CAP obbligatorio (senza, la lettura non filtra); `limit`
fuori dai limiti 400. Test `test_iscrizione_da_se_db` 5-7 sul DB vero, a sessione vuota. Manuale
[api_iscrizione](../../backend/anagrafiche/manual/api_iscrizione.md), throttle in `api_throttling`, guida §8.2.
✅ **A5**: nessun serializer o form tagliava l'email a 100. La domanda la prende a 254; i contatti la lasciano
giudicare al DB, che è a 254 dal giro L8.
✅ **Tid, 2026-12-08: la pagina pubblica non valida il CF al volo e non genera il CF.** «Valida CF/P.IVA» avvisa
dei duplicati: a un anonimo direbbe chi è già cliente. «Genera CF» si spegne con la validazione: il CF lo
scrive chi si iscrive. Per la stessa ragione si spegne il controllo dell'indirizzo duplicato
(`useIndirizzoDuplicato`). Gli errori dei dati arrivano dal DB all'invio della domanda, col campo.
✅ **FE 2026-12-08, le due pagine** (non committato):
- ✅ **Tid, 2026-12-08: una «fonte» sostituibile** delle letture dei form. È il BB nuovo
  `anagrafiche/composables/fonteLetture.js`: `useFonteLetture()` / `fornisciFonteLetture()`, con default
  `FONTE_OPERATORE`. I form chiamano una decina di letture autenticate e le chiedono alla fonte: soggetto,
  indirizzo e dati societari, in `ComuneAutocomplete`, `Stradario*Autocomplete`, `useIndirizzoBase`,
  `useIndirizzoDuplicato`, `useIndirizzoSoggettoForm`, `useSoggettoForm`, `SoggettoForm`. La fonte pubblica
  `fonteIscrizione(leggiModulo)` sta in un modulo suo, perché i form dell'operatore non devono caricare il
  client anonimo. Legge il modulo da un getter, perché il modulo arriva dopo il `provide`. Mette a `null`
  genera CF, valida CF/P.IVA e indirizzo duplicato, e una funzione `null` spegne il suo aiuto.
- ✅ **Tid, 2026-12-08, regola del 2: si allarga il BB `AttivazioneVestePage`.** Diventa la pagina di ogni
  link con password, sul contratto di porta `{i18n, valida, conferma, esito?}`
  (`core/api/attivazioneVeste.js`). Le tre vesti si costruiscono con `portaVeste` e restano uguali.
  `PORTA_ISCRIZIONE` (`anagrafiche/api/iscrizione.js`) mette il token nel percorso e legge l'esito dalla
  risposta: solo `CONFERMATA` porta al login. Il GET del link rende anche `valid: true`. Escono
  `validaTokenAttivazione` e `confermaAttivazione`, perché le funzioni ora stanno nella porta.
- Le pagine:
  - `IscrizioneView` (`/iscrizione`, pubblica) legge il modulo e fornisce la fonte. Dice quando l'iscrizione è
    chiusa (nessuna utility aperta) o la porta non esiste.
  - `IscrizioneDomandaForm` monta gli stessi form dell'operatore, più email, utility (solo se più d'una) e
    referente per le nature non PF. Costruisce il corpo coi nomi della firma del verbo.
  - `IscrizioneLinkView` (`/iscrizione/:token`) è il BB sulla porta dell'iscrizione.
  - CSS: `login-card--modulo` in `auth-pages.css`. i18n: sezione `iscrizione`.
- Spec, tutti verdi (92 sui 14 file toccati), eslint pulito:
  - `fonteLetture.spec` 1-7.
  - `SoggettoForm.spec` 6-7: con la fonte senza aiuti niente «Genera CF» e niente validazione.
  - `AttivazioneVestePage.spec` 1-6: il BB non aveva spec.
  - `IscrizioneDomandaForm.spec` 1-4: le chiavi del corpo sono un sottoinsieme di quelle del verbo. Ha
    trovato un difetto: il messaggio letto due volte dall'envelope.
- ✅ (`/verifica`, 2026-12-08) **Le righe del catalogo BB FE.** Mancavano `fonteLetture` / `fonteIscrizione` (nuovo), la riga di
  `AttivazioneVestePage` (il contratto di porta, `PORTA_ISCRIZIONE`, l'uscita di `validaTokenAttivazione`
  e `confermaAttivazione`) e l'indice rigenerato. Il catalogo e l'indice FE sono in modifica nell'altra
  sessione dello stesso tree: si scrivono quando l'altra ha committato.
- ⏳ **Da provare a mano dalla porta vera:** la pagina da un host che è una porta accesa, l'email (dopo
  R-A-1), il link, la conferma.

**`/verifica` del 2026-12-08 su B7-B9 e A** (sessione nuova, non committata). Corretti:
- il tetto di pagina scritto a mano nei CAP del modulo (`views_iscrizione`, `MAX_LIMIT`): era rosso
  `test_paginazione_fonte_unica`;
- ⚠️ il throttle delle conferme valeva anche sul **GET** del link (`IscrizioneTokenView`): la pagina ri-verifica
  il link dopo ogni conferma fallita, quindi ogni tentativo contava doppio e, a contatore finito, il 429 della
  ri-verifica faceva dire «link non valido» su un link buono. Ora solo il POST, come reset e attivazioni
  (`test_iscrizione_throttle`, rosso col codice di prima); manuali `api_iscrizione` e `api_throttling`;
- il tipo dei facoltativi della domanda era scritto due volte (repository e service): il service lo legge da
  `TIPI_FACOLTATIVI_ISCRIZIONE`;
- l'header di licenza di `IscrizioneLinkView.vue`, la classe morta `iscrizione-domanda`, due errori oxlint
  nello spec della domanda;
- il catalogo BB FE: la riga di `AttivazioneVestePage` (il contratto di porta) e la voce `fonteLetture` /
  `fonteIscrizione`, con l'indice rigenerato (il ⏳ qui sopra è chiuso).
Guide verificate: oltre a quelle dell'analisi, `gestione-degli-indirizzi` (§Gli indirizzi di chi si iscrive da
sé), `generazione-cliente`, `gestione-delle-istanze-utility`: coerenti.
Due estrazioni, ✅ ok Tid lo stesso giorno (regola del 2): i limiti degli autocomplete geografici sono le
costanti `LOOKUP_COMUNI_LIMIT` / `LOOKUP_STRADARIO_LIMIT` / `LOOKUP_MAX_LIMIT` (`apps.core.api.constants`),
lette dall'operatore e dal modulo, con un comportamento solo: oltre il tetto è un 400 (lo stradario
dell'operatore riportava il `limit` a 100 in silenzio; `test_lookup_limiti`, rosso con la view di prima); il
corpo della password delle conferme è `corpoPassword` (`core/api/attivazioneVeste.js`), usato dalle vesti e da
`PORTA_ISCRIZIONE` (`attivazioneVeste.spec`). Le frasi della domanda e degli esiti restano del BE (Tid).

**Le richieste al team DB nate da A** (2026-12-08):
- **R-A-1** (prerequisito dell'email): il template `ISCRIZIONE_CONFERMA` in `config.email_template`, variabili
  `azienda` e `link`. Il BE lo chiama già: finché manca, la domanda risponde come sempre e l'email non parte
  (`iscrizione.email_non_spedita` nel log).
- **R-A-2** (Q-BE-A-2 (a)): `fn_registra_iscrizione` prova la nascita del **soggetto**, non del **ruolo
  cliente**: una natura fuori da `config.tipi_ruoli_nature_ammesse` per `CL` passa la domanda e si ferma solo
  alla conferma. La si giudica alla domanda, col campo `tipo_soggetto_dettaglio_id`.
- **R-A-3**: un codice per «la password non va» (vuota, diversa dalla conferma, rifiutata dalle regole), col
  campo `password`. Oggi il BE usa `E_ISCRIZIONE_PASSWORD_MANCANTE`, che dice solo il primo caso.
- ⚠️ **R-A-4** (difetto): `fn_registra_iscrizione` lascia i vincoli **IMMEDIATE** a chi la chiama. Il
  `SET CONSTRAINTS ALL IMMEDIATE` della prova della nascita sopravvive al blocco annullato, contro il suo
  commento («l'annullamento della sottotransazione rimette il modo di prima»): provato il 2026-12-08, una
  conferma nella stessa transazione si ferma sull'indirizzo obbligatorio che la nascita scrive un attimo
  dopo. Oggi domanda e conferma sono due richieste, quindi non si rompe niente; ma chiunque scriva dopo il
  verbo nella stessa transazione eredita il modo. Il test BE segna il confine (`_richiesta_nuova`).

**D. Le copie del BE da ritirare** (la regola sta nel DB: regola del 2)
15. `SoggettiService._valida_cf_congruenza` e il ramo `valida_cf_congruenza_it` della validazione dei campi
    (`soggetti_service.py`); poi `cf_validator_it.valida_cf_congruenza_it`, se non ha altri chiamanti.
    `cf_validator_it.genera_cf_it` (il calcolo proposto nel modulo) è una seconda copia della regola delle quattro
    parti: da decidere col BE se legge le funzioni del DB.
    ✅ **BE 2026-12-07, la congruenza**: `_valida_cf_congruenza` ritirata (la creazione non giudica più il
    codice, lo rifiuta il guard col campo: `tests/db/test_soggetti_cf_coerente_db`); il referto del blur
    (`valida-cf-piva/`) legge i motivi da `script.fn_check_codice_fiscale_coerente`, con cognome e nome, e la
    frase senza valori del registro (Tid: «chiedere al DB»); `valida_cf_congruenza_it` e il suo test ritirati.
    ⏳ **Il calcolo** (`genera_cf_it`): resta, in attesa della decisione di Tid. Il DB ha le quattro parti e
    l'algoritmo del carattere di controllo, ma chiuso dentro `script.fn_valida_codice_fiscale` (lo ricalcola
    per confrontarlo); il builder `dbops.fn_pgtap_cf_libero` compone già un codice intero provando le 26
    lettere. Manca una funzione che renda il codice intero dai dati della persona: **richiesta al team DB
    scritta al §5.15.17** (2026-12-07).
    ⚠️ **Il referto e il guard non giudicano gli stessi soggetti** (`/verifica` del 2026-12-07, da decidere con
    Tid e il team DB). Il guard confronta solo il codice italiano di persona: stato con ISO2 `IT` e natura con
    `formato_cf = ALFANUM_16`, e tace per il SUPER_ADMIN. La condizione sta scritta dentro
    `anagrafiche.trgfn_soggetti_guard_cf_coerente`, e `fn_check_codice_fiscale_coerente` non riceve né stato né
    natura: il referto (`valida-cf-piva/`) giudica ogni codice di 16 caratteri, quindi un soggetto con stato
    estero e un codice di quella forma riceve in rosso motivi che il salvataggio non solleva. Il BE non può
    ricopiare la condizione (sarebbe una seconda sede della regola). Proposta: la condizione «il codice si
    confronta?» in una funzione del DB, usata dal guard e dal referto (che allora riceve anche `stato_id` e
    `tipo_soggetto_dettaglio_id`, e il FE li manda). Il SUPER_ADMIN resta informato dal referto: per lui il
    motivo è un avviso, non un rifiuto.
16. `create_auth_user_portale` (11) ed `extract_identita_id_from_token_meta` (13).

**E. I codici e le chiavi**
17. Nuovi, ciascuno col suo messaggio a catalogo: i cinque `E_CF_INCOERENTE_*`, col `campo` (`cognome`, `nome`,
    `data_nascita`, `sesso`, `comune_id`) da mettere sul campo del modulo; `E_UTILITY_PDP_NON_APRIBILE`,
    `E_UTILITY_APERTA_ISCRIZIONE`; `E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO`, `E_SOGGETTO_VERIFICA_FUORI_AZIENDA`,
    `E_FATTURA_SOGGETTO_DA_VERIFICARE`, `E_RICEVUTA_SOGGETTO_DA_VERIFICARE`; `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`,
    `_ALTRA_AZIENDA`, `_GERARCHIA_CONTI`, col campo nel contesto; i nove `E_ISCRIZIONE_*` (frenata coi minuti, chiusa,
    utility non aperta o da scegliere col campo `utility_id`, password mancante col campo `password`, non trovata,
    altra azienda, non in richiesta, motivo obbligatorio col campo `motivo`).
18. Cambiati: il messaggio di `E_SOGGETTO_ID_FISCALE_IMMUTABILE`; le note di `E_PORTA_NON_TROVATA`,
    `E_CREDENZIALE_ALTRA_PERSONA`, `E_CREDENZIALE_DA_CONFERMARE` e, con L9, di `E_TOKEN`. Si rigenera
    `error_policies_generated.py`.
19. Le chiavi nei locales (`it.json`, `en.json`): `anagrafiche.soggetti.verifica_reason.senza_conto_azienda` e
    `anagrafiche.soggetti.correzione_id_fiscale_reason.{documento_fiscale, altra_azienda, gerarchia_conti}`.
    `check-i18n-keys` è rosso finché mancano.
20. I test e le fixture Django che creano o modificano persone fisiche italiane con un codice fiscale scritto a mano
    (otto file in `tests/db/`, più i `services` e le `api` di anagrafiche, amm_software, portale, core) prendono un
    codice coerente: il guard dei soggetti lo pretende (L1).

**F. Da censire nel BE** (cercare tutti i lettori, non solo i file nominati)
21. **GR-I-1:** chi legge codice fiscale, partita IVA o stato del soggetto contando che «solo il SUPER_ADMIN li
    cambia». Dentro la finestra li corregge anche l'operatore.
22. **GR-I-2:** chi conta che «ogni token ha una credenziale» (`TokenService.validate`, `consume`, i lettori di
    `auth_user_id`). Il token di una domanda non ne ha.
23. **GR-I-3:** la pipeline del lotto di fatturazione regge il rifiuto di una fattura
    (`E_FATTURA_SOGGETTO_DA_VERIFICARE`); chi legge `abilita_fattura` e lo stato del cliente prima di fatturare
    (D-P6: lato DB nessuno).
24. **La credenziale di una veste invitata:** chi conta che la crei il BE, e sullo username che il BE sceglie oggi.
25. **Il canale del conto:** chi crea un conto con un canale diverso da `ADMIN` può ora dirlo alla nascita
    (`canale_origine` in `p_billing_account`).
26. **Il reset della password** consuma il token con un `UPDATE` suo: resta così finché Tid non decide il suo
    verbo e la chiusura del DML dell'app su `config.token_monouso`.
    ⚠️ **Il debito RLS del token si paga qui** (§5.15.19, 2026-12-08): il giro che chiude il punto arma la RLS di
    `config.token_monouso`, o toglie all'app ogni privilegio sulla tabella, e nello stesso giro toglie la riga 93
    da `80_data/sql/dbops/rls_perimetro_debito.csv` con un `DELETE` forward-only. Se la riga resta, il presidio
    `rls/test-rls-perimetro-scoperto` (2) la vede come `DEBITO_ESTINTO` e diventa rosso.

**Il censimento F, fatto dal BE il 2026-12-08** (letto sul codice di `backend/` e `frontend/src`, dopo il commit
`3b15ecd74`). Guide lette, da `scripts/guide_coinvolte.py` sugli oggetti dei sei punti: `fatturazione` (§«Entrando
in EMESSA la fattura passa un cancello»: dice già che sul lotto il rifiuto di una fattura ferma lo step),
`architettura-multi-face-auth` §6.4 (il conto dell'iscrizione nasce `PORTALE`), `risorse-umane-e-accessi`,
`soggetti-e-ruoli-anagrafici`, `generazione-cliente`: **coerenti**. Le altre undici nominano gli oggetti con regole
che il censimento non tocca: coerenti.

- **21, GR-I-1: nessun lettore ne dipende.** Il BE legge codice fiscale, partita IVA e stato **dal vivo**, con un
  JOIN, in ogni sede: liste e dettagli di anagrafiche, pratiche, titoli IVA, istanze, pagamenti, ricerca globale,
  tool dell'assistente AI, profilo del portale, contesti di stampa di ordine, DDT e offerta. Nessuno copia
  l'identificativo in una sede sua o lo tiene in cache. La stampa conserva il suo valore nel documento generato
  (ristampa fedele), che non deve seguire la correzione. Chi decide se il campo si scrive è solo il DB: il form
  spegne i tre campi da `non_editable_fields` (`SoggettoForm`, `cfDisabled`/`pivaDisabled`/stato), e il BE non ha
  un controllo suo (`SOGGETTO_UPDATE_COLS` li ammette, il guard giudica).
- **22, GR-I-2: nessun lettore ne dipende.** Le letture del token nel BE (`TokenRepository.find_valid`, quindi
  `TokenService.validate`, `validate_veste`, `consume`; `invalidate_all`, `invalidate_for_identita`) filtrano
  **sempre per tipo**, e nessun chiamante passa `ISCRIZIONE`: il reset usa `RESET_PASSWORD`, l'invito i tipi della
  porta. Il token di una domanda lo leggono e lo consumano solo i verbi del DB (`fn_iscrizione_del_token`,
  `fn_conferma_iscrizione`). Le due invalidazioni filtrano anche `auth_user_id = …`, che una domanda (NULL) non
  soddisfa. ⚠️ Un residuo di tipo: `apps.core.types.TokenMonousoRow` dichiara `auth_user_id: int` e non ha
  `identita_id` né `iscrizione_id`; **non lo usa nessuno** (F-BE-1, sotto).
- **23, GR-I-3: la pipeline regge, ma non c'è un test che lo provi.** L'emissione del lotto passa da
  `vendite.fn_sync_lotto_fatture_stato`, che proietta le fatture una alla volta (`fn_fattura_proietta_stato`) dentro
  `_execute_pipeline_step`. Il primo rifiuto del cancello ferma lo step, come per `E_FATTURA_RIGA_IVA_MANCANTE`
  (la stessa sede dal 2026-10-22), e il runner lo traduce in errore di dominio
  (`_errore_di_dominio_dal_database`): il lotto riceve `E_FATTURA_SOGGETTO_DA_VERIFICARE`, non `E_PIPELINE`. Il
  messaggio di ripiego c'è. L'operatore ha le sue strade: verificare il soggetto, oppure togliere la fattura dal
  lotto (`fn_elimina_fattura_da_lotto`), poi rilanciare. La numerazione di riserva della coda di stampa
  (`numera_fattura_backstop`) gira su fatture già emesse dal lotto, e ha comunque l'errore per riga della coda.
  `abilita_fattura` non la legge nessuno (BE e FE); lo stato del cliente lo leggono solo il filtro e l'export
  della lista clienti, non la fatturazione. Mancano due cose:
  - **un test** che costruisca il caso: un lotto con una fattura di un soggetto da verificare si ferma con quel
    codice. Nessun test BE nomina `E_FATTURA_SOGGETTO_DA_VERIFICARE` né `E_FATTURA_RIGA_IVA_MANCANTE` (F-BE-2);
  - **l'avviso prima del giro**: il cruscotto dell'emissione (`vw_dash_competenza_gruppi`,
    `emissione_blocco_reason`) conosce solo `TRATTENUTO_DA_LOTTO`, quindi l'operatore scopre il soggetto da
    verificare solo quando lo step si ferma (Q-F-1, sotto).
- **24, la credenziale della veste invitata: nessun lettore ne dipende.** Le funzioni ritirate con C11
  (`create_auth_user_portale`, `_build_unique_username`, `_username_exists`, `_ensure_auth_user`) non hanno più
  chiamanti, nemmeno nei test. Lo username non è una chiave da nessuna parte: portale e shop entrano con l'email
  (`username_field`, L-4, dal 2026-10-06; Q-CR-7). Lo username si **mostra** soltanto: profilo del portale,
  referenti del pannello, dialog del consenso, e come ripiego del saluto dell'email (`invito_veste`, se mancano
  nome e cognome). Lì quello scelto dal DB va bene come quello di prima.
- **25, il canale del conto: nessun chiamante da adeguare.** Nel BE un conto nasce solo dall'operatore
  (`ClientiRepository` → `fn_crea_cliente`), e per lui il valore giusto è il default `ADMIN`. Portale e shop non
  creano conti: il conto `PORTALE` lo crea il verbo dell'iscrizione. Nessuno legge
  `billing_account.canale_origine` (BE e FE); `canale_origine_id` delle pratiche è un'altra colonna.
- **26: confermato.** `password_reset_views` è l'ultimo chiamante di `TokenService.validate` e `consume` (il suo
  `UPDATE`). Resta così finché Tid non decide.

Le proposte del censimento:
- **F-BE-1**: togliere `TokenMonousoRow`, che non usa nessuno ed è indietro rispetto alla tabella. ✅ Ok di Tid
  e fatto il 2026-12-08 (`apps/core/types.py`; nessun altro riferimento, mypy pulito).
- **F-BE-2**: un test sul DB vero che costruisce il caso. ✅ Ok di Tid e fatto il 2026-12-08:
  `vendite/tests/db/test_lotto_soggetto_da_verificare_db` 1-2. Due fatture della stessa azienda e di due clienti,
  complete come le lascia lo step DRAFT, in un lotto. L'allineamento a EMESSA
  (`VenditePipelineRepository.sync_lotto_fatture_stato`) si ferma, e il ramo del runner
  (`_errore_di_dominio_dal_database`) lo traduce in `E_FATTURA_SOGGETTO_DA_VERIFICARE`, non in `E_PIPELINE`. Le
  due fatture restano in bozza. Dopo `SoggettiService.verifica_soggetto` lo stesso allineamento le porta in
  EMESSA. Senza il segno il test 1 è rosso («DatabaseError not raised»). Il test prova l'allineamento e la
  traduzione, non lo step intero (lo stato del lotto non avanza): i costruttori escono coi vincoli IMMEDIATE, e il
  test torna a DEFERRED dopo averli chiamati, come la transazione vera dello step.
- **Q-F-1** (a Tid, modello): il soggetto da verificare **si annuncia prima** del giro di emissione? (a) no, resta
  com'è: il rifiuto arriva allo step, come per la riga senza IVA, e la guida lo dice già; (b) sì: il cruscotto
  dell'emissione aggiunge il motivo «soggetto da verificare» accanto a `TRATTENUTO_DA_LOTTO`. È una colonna della
  vista, quindi lavoro DB (richiesta al team DB), e il FE la mostra. **Proposta del BE (2026-12-08): (b), solo per
  il soggetto da verificare.** Il motivo si legge dal conto col BB che c'è
  (`anagrafiche.fn_soggetto_da_verificare_del_billing_account`), quindi la vista lo chiama senza ricopiare la
  regola, e l'operatore lo risolve prima del giro invece di rilanciare uno step fermo. La riga senza IVA resta
  fuori: il suo motivo sta sulle righe della fattura, che al cruscotto non esistono ancora, e annunciarla
  vorrebbe una seconda regola sulle attività (una seconda sede). Per lei serve un'analisi a parte.
  ✅ **Decisa (b)** da Tid il 2026-12-08, come proposto: richiesta al team DB R-F-2, sotto.
- **R-F-2** (al team DB, Q-F-1 (b); **chi va per primo: il DB**, il BE e il FE dopo l'apply). Il cruscotto
  dell'emissione annuncia il gruppo il cui cliente è da verificare.
  - **Dove.** `vendite.vw_dash_competenza_gruppi`, nella coppia `emissione_blocco_reason` /
    `emissione_blocco_reason_key` che oggi porta solo `TRATTENUTO_DA_LOTTO`. Un motivo nuovo,
    `SOGGETTO_DA_VERIFICARE`, chiave `vendite.emissione.blocco_reason.soggetto_da_verificare`, più una colonna
    bersaglio `emissione_blocco_soggetto_id` (il soggetto da verificare), accanto a `emissione_blocco_lotto_id`.
    Il bersaglio porta l'operatore alla scheda, dove sta «Verifica».
  - **La regola non si ricopia.** La vista chiama `anagrafiche.fn_soggetto_da_verificare_del_billing_account` sul
    conto **che avrà la fattura**. Il cancello lo chiama su `fatture.billing_account_id`; la vista calcola già
    `ba_fatturazione_id` (`COALESCE(parent_account_id, id)` del conto della riga). La sessione DB verifica che sia la
    stessa regola con cui la testata nasce (`vendite.fn_get_or_create_fattura_header`). Se non lo è, la vista legge
    il conto da quella sede, perché un avviso su un conto diverso da quello del cancello sarebbe una seconda regola.
  - **I due motivi insieme.** La coppia porta un motivo solo. Proposta: vince `TRATTENUTO_DA_LOTTO`. Finché il
    lotto trattiene il documento, la prima cosa da fare è liberarlo, e dopo il motivo del soggetto compare da sé. Il
    bersaglio del soggetto si scrive comunque, così il FE può mostrarlo anche quando vince l'altro motivo. Decide la
    sessione DB, e lo scrive nel `COMMENT` della vista.
  - **Prestazioni.** La vista è il cruscotto di una competenza intera. Il BB è `STABLE` e fa un accesso per chiave a
    conto, ruolo e soggetto. La sessione DB lo prova con `EXPLAIN` sul DB vero
    ([database-che-resta-veloce](../../guide/database-che-resta-veloce.md)).
  - **pgTAP**: un gruppo di un soggetto da verificare porta il motivo e il bersaglio; dopo la verifica, niente; un
    gruppo trattenuto e da verificare porta il motivo che vince e il bersaglio del soggetto; il conto figlio legge
    il soggetto del padre (se la regola del conto è quella del padre).
  - **Garanzia ritirata**: «`emissione_blocco_reason` vuol dire trattenuto da un lotto». Lettori lato DB: da censire
    in costruzione. Lato BE/FE li ho già letti, ed è il passo dopo l'apply:
    `VenditeRepository` (proiezione e commento, `vendite_repository.py`), e `DashboardCompetenzaView.vue`, dove
    `motivoTrattenuto`, `isGruppoPrendibile` e il kebab trattano **ogni** motivo come trattenuto, e il bersaglio è
    sempre il lotto. Il FE deve distinguere i due motivi (il nome, il bersaglio del soggetto) e aggiungere la chiave
    nei locales. La riga resta non prendibile: un gruppo che non si emette non entra in un giro scelto a mano.
  - **Q-F-2** (a Tid): l'avviso protegge solo la selezione. Il giro **di massa** prende ogni gruppo
    emittibile, e il suo step si ferma come oggi. Va bene così (a), perché lo step dice il motivo e l'operatore
    verifica il soggetto o toglie la fattura? Oppure (b) il pull del giro di massa lascia fuori i gruppi dei soggetti
    da verificare, come lascia fuori i trattenuti? (b) è un cambio di modello del pull, e la decisione viene prima
    della costruzione di R-F-2, perché ne cambia i pgTAP.
    ✅ **Decisa (a)** da Tid il 2026-12-08: il pull del giro di massa non cambia. Lo step si ferma col motivo, come
    prova `vendite/tests/db/test_lotto_soggetto_da_verificare_db`. R-F-2 è solo l'avviso del cruscotto, e la
    sessione DB può costruirlo.
- **R-F-1** (al team DB, documentazione): la pagina manuale `dbzero/script/manual/fn_check_fattura_emettibile.md`
  elenca un motivo solo, la riga senza IVA, ed è indietro rispetto al `COMMENT` e alla guida (due motivi, il
  soggetto da verificare per primo).

**G. Dopo il vostro passaggio il DB ritira** (Q-L9-2, il passo 8 della testata). Il BE dice quando è passato:
la firma vecchia di `anagrafiche.fn_invita_veste` (quattro argomenti, la credenziale; dopo 11); il ponte del JSON
del token, cioè il trigger `a01`, la funzione e `chk_token_monouso_veste_come_meta`, con la chiave che esce dalle
righe (dopo 13); l'`EXECUTE` dell'app su `anagrafiche.fn_accendi_veste` (dopo 12). Poi `activate-shop`, lo stub
`shop/register/check-email/` e la chiusura dell'`INSERT` dell'app sulle vesti.

#### 5.15.17 Richiesta del BE: il calcolo del codice fiscale (D15, 2026-12-07)

**Chi va per primo:** il DB. Il BE oggi resta com'è (il pulsante «Genera CF» chiama `genera_cf_it`): niente si
rompe se il giro DB arriva dopo. Nasce dal punto 15 (D15) del §5.15.16, dopo la decisione di Tid del 2026-12-07
(«bisogna capire se il DB possa fare tutto l'algoritmo»): sì, può.

**Il problema.** Il modulo del soggetto propone il codice fiscale dai dati della persona
(`POST /anagrafiche/soggetti/genera-cf/`). Il calcolo lo fa `cf_validator_it.genera_cf_it`, una **seconda copia**
della regola che il DB ha già: le quattro parti (`script.fn_codice_fiscale_cognome`, `_nome`, `_data`, `_luogo`) e
il carattere di controllo. Le due copie sono già divergenti: quella Python prende il luogo dal solo codice
catastale del comune, quindi **per chi è nato all'estero calcola un codice sbagliato** (il DB usa il codice Z…
dello stato, `fn_codice_fiscale_luogo`). La congruenza è già passata al DB il 2026-12-07 (punto 15); resta il
calcolo.

**Che cosa c'è già nel DB** (letto sulla doc auto-generata il 2026-12-07):
- le quattro parti, ciascuna con NULL quando il dato manca;
- l'algoritmo del carattere di controllo, ma **chiuso dentro** `script.fn_valida_codice_fiscale`, che lo ricalcola
  per confrontarlo col sedicesimo carattere;
- la fixture `dbops.fn_pgtap_cf_libero`, che compone un codice intero e trova il carattere di controllo
  **provando le 26 lettere** contro `fn_valida_codice_fiscale`.

**Che cosa chiede il BE** (la forma la decide la sessione DB; questa è la proposta):

1. **Il carattere di controllo in una funzione sua**, per esempio `script.fn_codice_fiscale_controllo(p_corpo
   text)`: dai primi quindici caratteri, il sedicesimo. La usano `fn_valida_codice_fiscale` (al posto del ciclo
   interno) e la fixture (al posto dei 26 tentativi): regola del 2, una sede sola dell'algoritmo.
2. **Il calcolo intero**, per esempio `script.fn_codice_fiscale_calcolato(p_cognome, p_nome, p_data_nascita,
   p_sesso, p_comune_id) RETURNS text`: le quattro parti più il controllo. `STABLE`, `EXECUTE` a `zeroerp_app`.
   - **Il sesso solo `M` o `F`.** `fn_codice_fiscale_data` legge `X` e NULL come `M`, che va bene per il confronto
     ma nel calcolo sarebbe un sesso inventato. Oggi lo rifiuta il BE (`E_ANAG_VALIDAZIONE`, campo `sesso`): con la
     funzione la regola scende nel DB e il BE toglie il suo controllo.
   - **Un dato mancante** (cognome o nome senza lettere, data, comune, o un comune di cui `fn_codice_fiscale_luogo`
     non sa il codice) è un rifiuto col **campo** (`cognome`, `nome`, `data_nascita`, `sesso`,
     `comune_nascita_id`), non un codice con `XXX` o un luogo di ripiego. I codici li sceglie la sessione DB, a
     catalogo coi messaggi; il BE rigenera le policy e scrive i ripieghi.
   - **Nessuna omocodia**: rende il codice base. La variante omocodica la assegna l'Agenzia delle entrate e si
     scrive a mano. Il calcolo non guarda se il codice è già di un altro soggetto: lo dice il referto del blur
     (il duplicato), e al salvataggio il vincolo.
3. **I pgTAP**: un codice vero noto; una donna (giorno + 40); una persona nata all'estero (codice Z…); il giro
   completo (il codice calcolato è valido per `fn_valida_codice_fiscale` e coerente per
   `fn_check_codice_fiscale_coerente` coi dati da cui nasce); un rifiuto per ogni dato mancante, col campo; `X`
   rifiutato.

**Dopo il DB, il BE** (stesso giro BE, non prima): `SoggettiService.genera_cf` chiama la funzione e ne traduce i
rifiuti; si ritirano `genera_cf_it` (e con lei il modulo `cf_validator_it.py`), il controllo del sesso nel service
e `SoggettiRepository.get_codice_catastale`, che resta senza chiamanti. Il FE non cambia (il pulsante si accende
già solo con cognome, nome, sesso M/F, data e comune). Si aggiornano `api_soggetti.md` §11 e la riga di
`cf_validator_it` in `frontend-standards.md` (dal 2026-12-07 la descrive come «solo il calcolo, in attesa del DB»: col
ritiro del modulo la riga si toglie).

**Guide:** `soggetti-e-ruoli-anagrafici` (§«Il codice fiscale corrisponde alla persona») — **guida indietro**
dopo il giro: va aggiunta la funzione del calcolo nel «Vedi anche» e una riga «il calcolo proposto ha la stessa
sede delle parti». **Garanzie ritirate:** nessuna (funzioni nuove, `fn_valida_codice_fiscale` cambia solo
dentro, stesso esito).

#### 5.15.18 R-B6-1 e R-B7-1: le liste — che cosa dice il catalogo (letto su dbdev il 2026-12-08)

Le due richieste del §5.15.16 («L'analisi BE/FE di B6-B10», punti 6 e 7). Letti: `anagrafiche.iscrizioni`
(colonne, `CHECK`, policy, `COMMENT`), `vw_clienti_lista` (corpo, `security_invoker`, dipendenti), `ui.lista_definizione`,
`ui.lista_colonna` e `ui.lista_preset` delle liste 1 (clienti), 2 (soggetti) e 116 (porte, il modello più recente), i
corpi di `fn_applica_conferma_iscrizione` e `fn_rifiuta_iscrizione`.

**R-B7-1, il segno «da verificare» nelle due liste.** Nessun ostacolo.
- **Clienti (lista 1, `vw_clienti_lista`).** La vista non ha dipendenti (`pg_depend`): `s.da_verificare` si aggiunge
  **in fondo** con `CREATE OR REPLACE VIEW`, `security_invoker` resta, il `COMMENT` si riscrive. Poi la riga di
  `lista_colonna` e la riga nel preset di sistema `clienti_default` (il segno è un avviso: se sta solo nel catalogo,
  nessuno lo vede finché non personalizza la lista).
- **Soggetti (lista 2).** `vista_sql` è vuota: la lista la serve il BE, che legge già `da_verificare` in
  `list_soggetti` (B7 del 2026-12-08). Basta la riga di `lista_colonna` (il campo sorgente non si valida, la lista non ha
  una vista) e quella in `soggetti_default`.
- **La resa.** `tipo_dato = boolean`, `formato = yesno`, il formato dei booleani in lista
  ([configurazione-liste](../../guide/configurazione-liste.md) §5.2.1): «Sì» sulle poche righe da verificare, «No» su
  tutte le altre. Un formato che mostra solo il vero (come `predefinito`, ma come avviso) sarebbe un formato nuovo, cioè
  lavoro FE: non lo propongo, lo dico.

**R-B6-1, la lista delle domande.** Una lista nuova, `anagrafiche.iscrizioni`, sopra una vista nuova
`anagrafiche.vw_iscrizioni_lista` (`security_invoker`): la RLS della tabella (l'operatore vede le domande delle aziende
del suo perimetro) arriva alla lista da sola.
- **Le colonne** (quelle chieste, coi nomi delle liste vicine): la data (`data_insert`), la porta (`porta_url`,
  da `emittenti_fiscali_porte.url`), l'azienda (`emittente_fiscale` → `emittente_ragione_sociale`, il nome che hanno
  le liste dei documenti), l'email, la natura (`tipi_soggetto_dettaglio.descrizione`), il nominativo (la ragione
  sociale, oppure cognome e nome), l'identificativo (`script.fn_id_fiscale_univoco_cf_piva`, la sede che c'è), lo stato,
  il motivo, l'azione. La vista porta anche gli id (domanda, porta, azienda, soggetto, cliente) per il dettaglio e i
  bersagli.
- **Il filtro su `RICHIESTA`** non è del DB: i filtri di partenza li decide la schermata, non il preset
  (configurazione-liste §2.3). Il BE lo mette nella schermata.
- **Perimetro e bollino.** `perimetro_emittente = true` (ogni domanda è di un'azienda). La lista **può** guadagnare il
  bollino `multi_emittente`, perché espone l'azienda in una colonna; la guida vuole che si accenda «quando la colonna
  mostra un nome su dati veri» (§11.6): nasce spento, e lo si accende in un seed successivo, dopo il collaudo a video.
- **Le prestazioni.** I join (porta, azienda, natura) sono per chiave su tabelle sotto policy: la vista si prova come
  app con `EXPLAIN` sul vivo (il join sotto policy che diventa un nested loop si vede solo da app).

⚠️ **Il buco: `iscrizioni.motivo` dice due cose.** In `RICHIESTA` è un **codice** scritto dal verbo
(`ALTRA_PERSONA`, `DA_VERIFICARE`, `EMAIL_NON_TRA_I_CONTATTI`, `PARTITA_IVA`, da
`fn_esito_conferma_iscrizione`); in `RIFIUTATA` è il codice `VESTE_REVOCATA` **oppure il testo libero
dell'operatore**, che `fn_rifiuta_iscrizione` scrive **sopra** il codice della richiesta. Due conseguenze:
1. una colonna «motivo» della lista non sa se tradurre il valore (un codice va in una chiave i18n) o mostrarlo com'è;
   `esito_da_user_id` non basta a distinguerli, perché anche l'approvazione dell'operatore può chiudere in
   `RIFIUTATA` con `VESTE_REVOCATA`;
2. una domanda rifiutata dall'operatore perde il perché era arrivata a lui.

Riconoscere i codici dentro la vista con un elenco scritto lì sarebbe una seconda sede del vocabolario (la prima è
`fn_esito_conferma_iscrizione`).

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-LI-1 | Come si separano il codice del sistema e il testo dell'operatore? (a) una colonna nuova, `iscrizioni.motivo_rifiuto` (il testo dell'operatore), e `motivo` resta **solo** codice: il rifiuto dell'operatore non lo sovrascrive più; (b) la vista riconosce i codici con un elenco suo; (c) resta com'è, e il FE prova a tradurre e ripiega sul valore grezzo | **(a)**. Una colonna per un significato. `motivo` diventa un vocabolario chiuso (un `CHECK` sui codici, la sede unica), e la vista ne fa la chiave i18n (`motivo_key`) accanto al testo dell'operatore. Cambiano `fn_rifiuta_iscrizione` (scrive `motivo_rifiuto`, `motivo` resta il codice), `chk_iscrizioni_motivo` (in `RIFIUTATA` almeno uno dei due) e il `COMMENT`. Le domande `RIFIUTATA` dall'operatore che ci sono: il testo passa in `motivo_rifiuto` e `motivo` torna `NULL` (il codice di prima è perso), con un `UPDATE` di bonifica nello stesso changeSet |
| Q-LI-2 | Il segno «da verificare» nei preset di sistema delle liste clienti e soggetti, o solo nel catalogo? | **Nei preset**: è un avviso; nel solo catalogo non lo vede nessuno finché non personalizza la lista ✅ **Tid, 2026-12-08: sì.** |

✅ **Q-LI-1 decisa (a) da Tid il 2026-12-08**: `motivo_rifiuto` per il testo dell'operatore, `motivo` solo codice
(vocabolario chiuso col `CHECK`), `motivo_key` nella vista, la bonifica delle domande già rifiutate dall'operatore nello
stesso changeSet. La garanzia ritirata qui sotto entra nel giro.

**Garanzie ritirate** (con Q-LI-1 (a)): «in `RIFIUTATA` `motivo` è il perché del rifiuto». Lettori lato DB:
`fn_rifiuta_iscrizione` (**si adegua**), `fn_applica_conferma_iscrizione` (**non ne dipende**: scrive solo codici),
`fn_esito_conferma_iscrizione` (**non ne dipende**: produce i codici), `chk_iscrizioni_motivo` (**si adegua**). Lato
BE/FE: **censisci i lettori di `anagrafiche.iscrizioni.motivo` che contano sul testo dell'operatore in `RIFIUTATA`**;
quelli noti: il `MotivoDialog` del rifiuto (scrive, non legge) e il dettaglio della domanda, che non c'è ancora.

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti delle due liste, 2026-12-08: 16 guide, 2 note):

| Guida o nota | Esito |
| --- | --- |
| [configurazione-liste](../../guide/configurazione-liste.md) | coerente: lista nuova col perimetro e senza bollino, booleano `yesno`, filtro della schermata |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md), [generazione-cliente](../../guide/generazione-cliente.md) | coerenti: il segno c'è già e lo descrivono; le liste lo mostrano soltanto |
| [automazione-db](../../guide/automazione-db.md), `_identificativo-fiscale` | coerenti; con Q-LI-1 (a) la tabella cambia colonne, non regole d'automazione |
| le altre (istanze, pgTAP, permessi, catasto, commesse, contatti, pratiche, IVA, audit, processi, risorse umane, `uso-di-obsoleto`, `_emittente-del-billing-account`) | coerenti: nominano soggetti e clienti per regole che le liste non toccano |

`vw_clienti_lista` non la cita nessuna guida: è la sorgente di una lista, un dettaglio interno, non un concetto del
dominio.

**I pgTAP.** La vista nuova: un operatore vede le domande della sua azienda e non quelle di un'altra; il nominativo
della persona e della società; con Q-LI-1 (a), il rifiuto dell'operatore lascia il codice della richiesta e scrive il
testo a parte, e `motivo_key` c'è solo sul codice. Le liste: il campo sorgente valido (il presidio del catalogo), la
colonna nei preset.

**Dopo l'apply, il BE/FE** (chi va per primo: il DB): la lista 6 in `_LISTE` con la sua whitelist e il filtro
`RICHIESTA` della schermata; le chiavi i18n dei codici del motivo; le colonne `da_verificare` delle liste 1 e 2.
⚠️ *Sostituita dalla richiesta completa in «La costruzione», sotto.*

**La costruzione (via e range `20261208-01` … di Tid, 2026-12-08).** Scritta e provata sullo scratch; applicata lo stesso giorno («L'apply», sotto).

| # | File | Che cosa |
| --- | --- | --- |
| `-01` | `00_schema/anagrafiche/…-alter-iscrizioni-motivo-rifiuto` | `motivo_rifiuto`; `chk_iscrizioni_motivo` riscritto (il testo solo in `RIFIUTATA`), `chk_iscrizioni_motivo_codice` (i cinque codici), `chk_iscrizioni_motivo_rifiuto_testo`; la bonifica delle domande rifiutate dall'operatore; i due `COMMENT` |
| `-02` | `20_code/anagrafiche/…-update-fn-rifiuta-iscrizione-motivo-rifiuto` | il testo in `motivo_rifiuto`, il codice della richiesta resta; firma ri-ancorata con `%TYPE` (stessi tipi risolti: nessun overload) |
| `-03` | `20_code/script/…-create-fn-ragione-sociale-completa` | **Q-LI-3** (sotto): il BB del nominativo, `IMMUTABLE`, `BEGIN ATOMIC` |
| `-04` | `00_schema/anagrafiche/…-alter-soggetti-ragione-sociale-completa-dal-bb` | la colonna generata adotta il BB (`SET EXPRESSION`, riscrive `soggetti` e i suoi due indici; nessun valore cambia) |
| `-05` | `20_code/anagrafiche/…-create-vw-iscrizioni-lista` | la vista della lista, `security_invoker`, display in `LEFT JOIN`, `stato_key` e `motivo_key` |
| `-06` | `20_code/anagrafiche/…-update-vw-clienti-lista-da-verificare` | `da_verificare` in coda |
| `-07` | `20_code/anagrafiche/…-update-fn-crea-soggetto-pf-nominativo-dal-bb` | **Q-LI-4** (sotto): il contatto di default prende il nominativo del soggetto (`RETURNING ragione_sociale_completa`), non lo ricompone |
| CSV | `80_data/sql/ui/lista_definizione` (117), `lista_colonna` (1196 … 1208 della lista 117; 1209 e 1210, `da_verificare` delle liste 1 e 2), `lista_preset` (117, ordinata per `data_insert` decrescente), `lista_preset_colonna` (la lista 117; la colonna nei preset 1 e 2, Q-LI-2) | |

- **Q-LI-3** (Tid, 2026-12-08, durante la costruzione): il nominativo della domanda è la regola della colonna generata
  `soggetti.ragione_sociale_completa`, che non aveva una funzione sua. ✅ **BB e ritiro della copia**:
  `script.fn_ragione_sociale_completa`, letta dalla colonna generata e dalla vista. Per questo il range è passato da
  quattro a sei file, e la vista è andata a `-05` (da zero si va per numero: la funzione nasce prima).
- **Q-LI-4** (Tid, 2026-12-08): `anagrafiche.fn_crea_soggetto_pf` componeva il nominativo del contatto predefinito
  con `TRIM(p_cognome) || ' ' || TRIM(p_nome)`, la terza copia della regola. ✅ **Stesso significato, sul BB**
  (`-07`): l'`INSERT` del soggetto rende `ragione_sociale_completa` (la colonna generata, cioè il BB sui valori già
  scritti) e il contatto la usa. Il valore non cambia: cognome e nome sono pretesi e scritti già ripuliti.
  `vw_accessi_altri` («nome cognome» della credenziale Django, con l'username di ripiego) è un altro oggetto e resta.
- **La prova** (`scripts/prova_changeset.py`, mirror dei CSV simulati dalle righe nuove, 2026-12-08): l'estratto gira
  per intero. Verdi: `anagrafiche/test-iscrizioni-tabella-v1` 17/17 (casi 16, il vocabolario, e 17, la vista come
  operatore di A; il caso 11 riscritto), `script/test-fn-ragione-sociale-completa-v1` 4/4 (nuovo),
  `anagrafiche/test-iscrizione-v1` 42/42 (il caso 29 riscritto: il codice resta, il testo in `motivo_rifiuto`),
  `test-iscrizione-percorsi-v1` 13/13 e `test-iscrizione-conferme-insieme-v1`; con `-07`,
  `anagrafiche/test-fn-crea-soggetto-pf` 10/10 (il caso 10, nuovo: il nominativo del contatto è quello del soggetto;
  verde anche senza `-07`, perché il valore non cambia: presidia la regola, non la correzione),
  `test-fn-pgtap-crea-soggetto-pf-v1` 9/9 e `test-soggetto-natura-identificativo-ruoli-v1` 32/32; i presidi trasversali (COMMENT,
  `character(n)`, `stati-check-scrittori`, `security-definer-search-path`, `definer-senza-public`,
  `parallel-safe-non-solleva`, `rls-viste-security-invoker`) e quelli di `ui` (campo sorgente, testi, vuoto
  ordinato, preset di default, perimetro, multi-emittente, catalogo, legami dei preset, casi del modello, ricerca)
  hanno lo stesso esito senza e con il giro. Tre note:
  - `dbops/test-viste-app-solo-select-v1` è rosso sullo scratch col giro e torna alla sua baseline col loop dei
    grant di `ci_apply` (`90_end/ci_apply/20260205-41`) in coda: la vista nuova nasce coi privilegi di default
    (`arwd` all'app) e la chiude quella passata. Su dbdev, dopo il migrate, serve `db-ci-apply`;
  - `test-iscrizione-percorsi-v1` si interrompe sullo scratch senza i changeSet del §5.15.19 (`p_provincia_rea_id`):
    provato con `20261207-51` … `-53` in testa;
  - le prestazioni della vista come app (`EXPLAIN`, §13.1) si leggono sul vivo dopo l'apply: lo scratch non ha
    domande.
- **Le guide**: `architettura-multi-face-auth` (il «Vedi anche» con la tabella e la lista; il rifiuto lascia il
  codice accanto al testo) e `soggetti-e-ruoli-anagrafici` (il BB nel «Vedi anche», coi suoi tre lettori) aggiornate; le altre del §5.15.18
  restano coerenti.

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-08, insieme al §5.15.19). Nessuno dei dieci changeSet è
applicato su dbdev. I corpi di `-52`, `-53`, `-02` e `-07` sono confrontati con `pg_get_functiondef` del vivo: cambia
solo ciò che dichiarano, e i `%TYPE` delle firme risolvono agli stessi tipi (nessun overload). Le viste `-05` e `-06`
sono coerenti col vivo e con le liste vicine.
- Corretti due testi: l'intestazione di `-01` citava `20261208-03` come la vista (rinumerata a `-05` con Q-LI-3);
  in `test-documenti-template-standard-app-v1` (§5.15.19) il caso 4 diceva «idem» rispetto al 3, che ha cambiato codice.
- Censimenti: nessun altro scrittore di `iscrizioni.motivo` (corpi vivi, pgTAP, seed) né copia della riga con elenco
  esplicito; nessun'altra copia della regola del nominativo fra funzioni e viste (`prosrc`, `pg_get_viewdef`).
- Guide che `guide_coinvolte.py` trova sugli oggetti del perimetro e che il brief non nominava: `gestione-dei-contatti`
  (non dice come nasce il nominativo del contatto di default), `emittenti-fiscali` (le porte, che la vista legge
  soltanto), `gestione-degli-indirizzi` (`config.province`, non la colonna) e `presidi-e-registri-del-debito` (non
  elenca le righe del registro): coerenti. Le altre nuove dell'elenco arrivano da `script.fn_log_and_raise_error` e
  `config.stati`, che il perimetro non tocca.
- La prova (scratch, mirror dei CSV simulati dalle righe aggiunte): gli esiti di «La costruzione» e del §5.15.19 si
  ripetono identici; i presidi di `ui` e `rls/test-rls-perimetro-scoperto` (8/8) col mirror simulato.
- ⚠️ **Il cancello `check-i18n-keys` è rosso** finché il FE non aggiunge ai locales le 13 intestazioni di colonna
  del catalogo: `anagrafiche.iscrizioni.col_` + `nominativo`, `data_insert`, `stato`, `emittente_fiscale`,
  `porta_url`, `email`, `natura`, `utility`, `motivo`, `motivo_rifiuto`, `esito_at`;
  `anagrafiche.clienti.col_da_verificare`; `anagrafiche.soggetti.col_da_verificare`. È il rosso del lato FE: la
  richiesta è qui sotto.

**La richiesta al team BE/FE, dopo l'apply** (chi va per primo: il DB; l'elenco è il punto di partenza, non il
confine):
- **R-B6-1, la lista delle domande** (`anagrafiche.iscrizioni`, lista 117, vista `vw_iscrizioni_lista`): la voce in
  `_LISTE` con la whitelist; il filtro di partenza su `stato = RICHIESTA` nella schermata; lo stato e il motivo si
  traducono dalle chiavi della vista (`stato_key`, `motivo_key`: prefissi `anagrafiche.iscrizioni.stato.*` e
  `anagrafiche.iscrizioni.motivo.*`, i quattro stati e i cinque codici), con uno slot di cella; le etichette delle
  colonne (`anagrafiche.iscrizioni.col_*`, le undici elencate in «La verifica»: finché mancano, il cancello
  `check-i18n-keys` è rosso).
- **Il motivo del rifiuto** (Q-LI-1 a): il dettaglio di una domanda mostra `motivo` (il codice, tradotto) e
  `motivo_rifiuto` (il testo dell'operatore). Il verbo del rifiuto non cambia firma, e il rifiuto senza testo resta
  `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO` col campo `motivo`. **Censisci i lettori di `anagrafiche.iscrizioni.motivo` che
  contano sul testo dell'operatore in `RIFIUTATA`** (garanzia ritirata).
- **R-B7-1**: le colonne `da_verificare` delle liste 1 (dalla vista) e 2 (la lista dei soggetti la serve il BE: la
  whitelist la deve portare, filtrabile e ordinabile), chiavi `anagrafiche.clienti.col_da_verificare` e
  `anagrafiche.soggetti.col_da_verificare`; sono nei preset di sistema.

**L'apply** (Tid, 2026-12-08). `20261208-01` … `-07` e i mirror dei CSV di `ui` applicati su dbdev, insieme al
§5.15.19; `db-ci-apply` fatto: l'app ha solo `SELECT` su `vw_iscrizioni_lista`. I pgTAP col runner sono verdi e la doc
auto-generata è rifatta (le pagine di `iscrizioni`, `fn_rifiuta_iscrizione`, `fn_crea_soggetto_pf`,
`vw_clienti_lista`, le nuove di `vw_iscrizioni_lista` e di `fn_ragione_sociale_completa`).
- **`EXPLAIN` della vista come app** (`zeroerp_app`, la lista ordinata per `data_insert` decrescente, 50 righe;
  dbdev, 2026-12-08, **nessuna domanda**): la policy delle domande si valuta una volta (`InitPlan`) e poi riga per
  riga; azienda e soggetto per chiave primaria (`pk_soggetti_ruoli`, `pk_soggetto`); porta, utility e natura in
  `Seq Scan` su tabelle vuote o di poche righe. Nessun join sotto policy degenerato. È un fatto datato su una tabella
  vuota: il piano si rilegge quando le domande ci sono.

**Il BE** (2026-12-08, committato). R-B6-1 e R-B7-1 lato BE, verdi sul DB vero.
- **La coda** (`/api/v1/anagrafiche/iscrizioni/`, oggetto `cliente`): lista 117 sulla vista con la whitelist dai
  `campo_sorgente` del seed (registrata in `_LISTE`), la ricerca del catalogo, il filtro `stato` (i quattro valori,
  fuori vocabolario un 400); il dettaglio con i dati dichiarati e gli indirizzi decodificati; «Approva» e «Rifiuta».
  Manuale [api_iscrizioni_operatore](../../backend/anagrafiche/manual/api_iscrizioni_operatore.md).
- **Q-BE-B6-1**: il BB `InvitoVeste.invita` (la veste e il token in una transazione, l'email dopo) ha tre consumatori:
  l'invito del portale, quello dell'operatore e l'approvazione, che chiama `fn_approva_iscrizione` dentro la callable
  della veste. Nello stesso giro l'etichetta «Cliente <codice del conto>» dell'email d'invito, scritta nel portale e
  necessaria all'approvazione, è estratta in `entita_cliente` (regola del 2).
- **R-B7-1**: `da_verificare` filtrabile (`?da_verificare=true|false`) e ordinabile nelle liste clienti e soggetti, e
  nell'export coi filtri a video.
- **Il censimento dei lettori di `anagrafiche.iscrizioni.motivo`** che contavano sul testo dell'operatore in
  `RIFIUTATA`: **nessuno** nel BE né nel FE (prima di oggi nessun codice leggeva la colonna). La garanzia ritirata non
  ha lettori da adeguare.

**Il FE** (2026-12-08, committato). R-B6-1 e R-B7-1 lato FE, la suite vitest intera verde.
- **La coda** (`/anagrafiche/iscrizioni`, voce di menu «Domande d'iscrizione» sotto Anagrafiche, più schede):
  `IscrizioniView` sulla lista configurabile `anagrafiche.iscrizioni`, store `useIscrizioniStore` (`storeDellaScheda`)
  col filtro di partenza `RICHIESTA`; stato e motivo tradotti da `stato_key` e `motivo_key` (`labelOrCode`: una chiave
  che manca mostra il codice, mai il percorso). La pagina possiede la decisione: «Approva» con una conferma e l'esito
  dell'invito dal BB `useEsitoInvito` (un'email non partita è un avviso, una veste revocata un avviso «la domanda è
  chiusa»), «Rifiuta» col `MotivoDialog` obbligatorio (il rifiuto del BE lascia il dialog aperto col campo segnato).
  I gesti stanno accesi solo su una domanda in `RICHIESTA` e fuori dalla consultazione (livello sul cliente).
- **Il dettaglio** `IscrizioneDrawer`: sola lettura (la domanda non si corregge, si decide), sezioni esito, domanda,
  soggetto, dati societari, indirizzi, a sole righe con un valore; i due gesti li **emette** alla pagina, una sede
  sola per la decisione. I due motivi restano distinti: il codice del sistema tradotto, il testo dell'operatore com'è.
- **R-B7-1**: l'interruttore «Solo da verificare» (`FiltroToggle`) sulle liste clienti e soggetti.
- Nuovi BB nel catalogo FE: la costante `STATO_ISCRIZIONE` e `statoIscrizioneSeverity`. Le chiavi i18n degli stati,
  dei motivi, della pagina e del drawer in `it.json`/`en.json`, accanto alle 13 delle colonne scritte da un'altra
  sessione (ok di Tid a toccare i due file).

**La /verifica** (2026-12-08, committata). Corretto: `InvitoVeste.invita` ha due firme (`@overload`), e i due
`assert spedito is not None` dell'invito del portale e dell'operatore sono ritirati; il log dell'approvazione va al
logger `security`, come gli altri inviti; nel dettaglio della domanda il capitale è un importo (`formatCurrency`) e
sesso, socio unico, liquidazione e canale FE hanno la loro parola invece del codice grezzo. Le terne sono nel BB nuovo
`anagrafiche/utils/vocabolariAnagrafici.js` (regola del 2, ok Tid): lo leggono `SoggettoForm`, `DatiSocietariForm` e
`IscrizioneDrawer` (spec `vocabolariAnagrafici.spec.js`, caso 4 di `IscrizioneDrawer.spec.js`, rosso col codice grezzo).
- **Richiesta al team DB (R-B6-2)**: la coda mostra le domande di **tutte** le aziende del perimetro (RLS), ma i due
  verbi decidono solo quelle dell'azienda su cui lavora l'operatore (`E_ISCRIZIONE_ALTRA_AZIENDA`). Il FE non sa quali
  righe sono decidibili, e su una domanda di un'altra azienda «Approva» e «Rifiuta» restano accesi per finire in un
  403. Serve la regola dal DB: un `fn_check_decisione_iscrizione` (livello, azienda, stato; primo motivo) da cui il BE
  componga la terna `can_decidere_*` nella lista e nel dettaglio, come per `can_verifica_soggetto_*`. Il BE non
  riscrive il confronto con l'azienda di lavoro: è la regola del verbo. Finché non c'è, il gesto si spegne solo fuori
  da `RICHIESTA` e in consultazione.

#### 5.15.19 I due rossi del lotto L5/L6: il nome della provincia REA e il token fuori dal perimetro (2026-12-08)

Tid ha riportato cinque pgTAP rossi il 2026-12-08. Tre erano test rimasti indietro rispetto al codice, e sono
corretti nel file del test: `test-dati-societari-alla-nascita-v1` (3), `test-istanza-dello-stesso-soggetto-v1` (8)
e `test-documenti-template-standard-app-v1` (3). Gli altri due sono difetti dei lotti L5 e L6 di questo brief.

**1. Una FK nuova con un nome fuori regola** (`dbops/test-fk-nome-dice-cosa-porta-v1` 1). La colonna
`anagrafiche.iscrizioni.id_prov_iscri_rea` (L5, `20261206-14`) aveva copiato il nome storico di
`dati_societari`. La regola (linee-guida-sql §2, D-2 «b» del 2026-11-21) dice che una FK nuova fuori regola non
entra nell'elenco congelato: si rinomina. **Tid, 2026-12-08: si rinomina, e il parametro del verbo la segue.**

| changeSet | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261207-51` | la colonna diventa `provincia_rea_id`, il vincolo `fk_iscrizioni_provincia_rea`; il `COMMENT` dice che alla nascita del soggetto il valore va in `dati_societari.id_prov_iscri_rea`, che tiene il nome storico |
| `20_code/anagrafiche/20261207-52` | `fn_registra_iscrizione`: `DROP` + `CREATE` col parametro `p_provincia_rea_id` (tipo e posto invariati), il corpo vivo di `-04` col solo nome nuovo; `REVOKE` da `PUBLIC`, l'`EXECUTE` dell'app dai privilegi di default |
| `20_code/anagrafiche/20261207-53` | `fn_crea_soggetto_da_iscrizione`: legge `v_isc.provincia_rea_id`; alle porte di creazione il parametro resta `p_id_prov_iscri_rea`, il nome storico di `dati_societari` |

Il censimento dei lettori (corpi, firme, viste, registri, 2026-12-08): solo i due verbi del `-52` e del `-53`. Gli
altri verbi dell'iscrizione leggono la riga in un `%ROWTYPE` senza nominare il campo. Nessuna vista legge la
tabella, e nessun indice, trigger con `UPDATE OF`, lucchetto o riga di registro tocca la colonna o il vincolo. La
vista della lista delle domande (R-B7-1, §5.15.18) non è ancora scritta: nasce col nome nuovo.

Il pgTAP: `test-iscrizione-percorsi-v1` passa la chiave nuova al verbo, e il 10 e l'11 asseriscono ora la provincia
REA ai due capi, nella domanda e poi nei dati societari del soggetto nato. Prima il passaggio non lo guardava
nessuno.

**2. Il token fuori dal perimetro RLS** (`rls/test-rls-perimetro-scoperto` 2). Dal `20261206-19` (L6)
`config.token_monouso` ha due FK verso tabelle protette, `iscrizione_id` verso `anagrafiche.iscrizioni` e
`identita_id` verso `anagrafiche.identita_digitali`: il criterio la trova `FIGLIA_DI_TABELLA_PROTETTA`, non
dichiarata. In L7 la scelta era stata «niente RLS, l'app ha tutto il DML» (archivio §5.15.12), e la chiusura del DML
aspetta il punto 26 del §5.15.16 (il verbo del reset della password). **Tid, 2026-12-08: una riga di debito, che il
punto 26 paga.** È la riga 93 di `80_data/sql/dbops/rls_perimetro_debito.csv`: la ragione rimanda al punto 26 e
dice che cosa lo chiude. Il punto 26 porta la nota del pagamento. L'`id` 93 non è mai stato usato: il 91 e il 92
sono nella storia del CSV.

Che cosa garantisce che il debito si paghi: il presidio rende rossa una riga rimasta senza il suo difetto
(`DEBITO_ESTINTO`), quindi chi arma la RLS deve togliere la riga. Il presidio non obbliga però ad armarla: lo
obbligano la riga del piano a spunta e la nota sul punto 26.

**La prova** (scratch, in `ROLLBACK`, 2026-12-08; il mirror del CSV simulato con un `INSERT` della riga 93):

| pgTAP | Senza | Con |
| --- | --- | --- |
| `dbops/test-fk-nome-dice-cosa-porta-v1` | 1/2 | 2/2 |
| `rls/test-rls-perimetro-scoperto` | 7/8 | 8/8 |
| `anagrafiche/test-iscrizione-percorsi-v1` | interrotto (la chiave nuova) | 13/13 |
| `anagrafiche/test-iscrizione-v1` (la postura del verbo) | 42/42 | 42/42 |
| `anagrafiche/test-iscrizione-conferme-insieme-v1` | 6/6 | 6/6 |
| `dbops/test-character-n-v1` | 8/8 | 8/8 |

**Le guide** (`scripts/guide_coinvolte.py --oggetti anagrafiche.iscrizioni config.token_monouso`, 2026-12-08):
`automazione-db`, `architettura-multi-face-auth`, `risorse-umane-e-accessi` e la nota `_identificativo-fiscale`
sono coerenti. Nessuna nomina la colonna, e il token resta la sede di prima. Nessuna pagina `manual/` nomina la
colonna o il parametro.

**Al team BE/FE** (il DB va per primo; dopo l'apply la chiamata col nome vecchio fallisce): in
`backend/apps/anagrafiche/db/iscrizioni_repository.py` la chiamata di `fn_registra_iscrizione` passa
`p_provincia_rea_id` al posto di `p_id_prov_iscri_rea`. Censisci anche gli altri lettori del nome della colonna o
del parametro: quello che si conosce è `frontend/src/anagrafiche/components/IscrizioneDomandaForm.spec.js`. La chiave
del form può restare quella dei dati societari: decide il BE dove fa la traduzione.

**L'apply** (Tid, 2026-12-08, insieme al §5.15.18): `20261207-51` … `-53` e il mirror di `rls_perimetro_debito.csv`
applicati, il runner verde sui sei pgTAP della prova e sui tre test corretti, la doc auto-generata rifatta
(`fn_registra_iscrizione`, `fn_crea_soggetto_da_iscrizione`, `iscrizioni`). Tocca al BE la chiamata col nome nuovo
(passo 9-ter).

**Il BE** (2026-12-08, passo 9-ter). Il corpo della domanda tiene la chiave `id_prov_iscri_rea`: il form è quello
dei dati societari (`DatiSocietariForm`, condiviso con l'operatore), e così lo spec del form resta com'è. La
traduzione sta in un punto solo, `iscrizioni_repository._PARAMETRO_DEL_VERBO`, che passa la chiave al verbo come
`p_provincia_rea_id`; service e view parlano la chiave del corpo (manuale `api_iscrizione`, il corpo della domanda).
Censimento dei lettori: nel BE/FE il nome vecchio lo usa solo questa chiamata. Gli altri `id_prov_iscri_rea` sono
quelli di `dati_societari`, che tengono il nome storico. Prima nessun test passava la provincia REA al verbo: il caso
8 di `test_iscrizione_da_se_db` (DB vero) manda una società italiana con REA e asserisce la provincia ai due capi,
nella domanda (letta da operatore: la tabella è sotto RLS) e nei dati societari del soggetto nato. Senza la
traduzione il caso è rosso con l'errore di firma, quello che dopo l'apply colpiva ogni domanda con REA. Lo stesso
giorno mypy ha trovato che la view passava `get_client_ip` (che rende `str | None`) a un service che vuole `str`.
Ora la view legge la provenienza col BB `provenienza_obbligatoria`, come il login: senza IP la domanda è
rifiutata prima del service (`E_AUTH_CHIAMATA_NON_VALIDA`, log `security.provenienza_assente`), e il verbo resta
il secondo cancello. Lo prova `tests/api/test_iscrizione_provenienza`.


### Giri successivi — l'ordine (riscritto il 2026-12-03, dopo D-P3)

⚠️ Prende il posto della lista «Giri 3-6» del 2026-11-25: S64 (giro 3) e l'indice per credenziale e soggetto (giro 4)
sono chiusi e nell'archivio; l'iscrizione aspettava l'emittente, deciso il 2026-11-28 (§5.6.4).

1. **La veste cliente per azienda** (D-VA-1 a, D-P3; analizzato e deciso, §5.10, corretto dai §5.11.1 e §5.12): l'azienda sulla veste, le vesti sotto la RLS dello scope emittente, con indici e segno della revoca per
   credenziale, soggetto e azienda; la fusione in `CLIENTE` (D-M4); il ritiro dei rami shop delle policy, con la
   sezione «Garanzie ritirate»; le policy della controparte riscritte una volta. La ricevuta aspetta D-M6. Prima di
   aprire l'iscrizione.
1-bis. **Le porte** (§5.14, 2026-12-04): l'indirizzo pubblico, la principale, la porta di un indirizzo, la lista.
   Prima dell'iscrizione, che salva la porta sulla domanda e ne manda il link.
2. **L'iscrizione da sé**, come la dice «Che cosa si costruisce» del §5.6.5 (riscritta il 2026-12-03, con D-P1 … D-P12,
   D-QBE3 (b) e la finestra di correzione dell'identificativo, D-P8).
3. **Il ritiro di `activate-shop`** e la chiusura dell'`INSERT` dell'app.
4. **S-T5-a**: in L7 (Tid, 2026-12-06, Q-CR-2; §5.7).

---
{% include-markdown "signature-core.md" %}
