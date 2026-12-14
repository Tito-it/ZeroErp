# Brief DB — Revisione dello schema `pagamenti`: la documentazione, le segnalazioni di codice, i metadati

## ⏭️ Chi riparte — aggiornato al 2026-12-14

**Riparte: la sessione DB, col disegno di dettaglio e la costruzione del giro 2b** (§14.3): la registrazione e ciò
che viene dopo, con le forme decise da Tid il 2026-12-14 (Q21 … Q24 come raccomandato, §14.4). Il giro 2a (la
testata della distinta sui verbi) è chiuso: applicato, pgTAP verdi come app, `/verifica-db` eseguita con D-G2a-1 (a)
costruita, doc rigenerata (Tid, 2026-12-14, §14.7, §14.8).

**In parallelo, il team BE/FE** con le ricadute del giro 1, R-G1-1 … R-G1-5 (§13.4), e, applicato il 2a, con
R-G2a-1 … R-G2a-7 (§14.6): la creazione dell'atto dal
verbo `fn_crea_sistemazione` (fino ad allora la maschera riceve 42501), il livello `TUTTO` sugli endpoint delle
sistemazioni, il permesso `registra_distinta` in `test_rate_lista_db.py`.

**Dove siamo.** Giro 0 (la documentazione) e giro 1 (la porta: tre verbi, otto tabelle in sola lettura,
`vendite_contabili` senza cancellazione, due fixture pgTAP) chiusi: il giro 1 è applicato, verde come app, passato da
`/verifica-db`, con la doc auto-generata rigenerata (Tid, 2026-12-14, §13). Decise: Q1 … Q18 (§8.1 … §8.3), Q20 (a)
(§10.3), l'ordine dei giri del §12.3 ritoccato dal §10.3; ciò che il DB decide il BE lo ritira (Tid, 2026-12-13).

Le segnalazioni di codice sono 59 (§6): 58 del censimento, una ritirata nel giro 0
(S-G12), più S-B16 della rilettura (§12); le più gravi sono riverificate sul catalogo dalla sessione che coordina.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ sessione DB | Il censimento: forma, contenuto per area, pagine mancanti, guide, segnalazioni di codice, metadati (2026-12-12) | §2-§7 | — |
| 2 | ✅ Tid | Il via al giro 0 e Q19 (a), la guida riscritta (2026-12-12) | §8 | 1 |
| 3 | ✅ sessione DB | Giro 0: la documentazione (pagine, pagine nuove, pagine fuori schema, guide), senza changeSet (2026-12-12) | §9 | 2 |
| 3-bis | ✅ Tid | Le decisioni Q1 … Q18, la sede della policy di Q17 (qui), l'ordine dei giri (§12.3) (2026-12-13) | §8, §12.3 | 1 |
| 4 | ✅ Tid | Rigenerazione della doc auto-generata dopo il giro 0 (2026-12-13) | — | 3 |
| 4-bis | ✅ sessione DB | Rilettura critica del brief: fatti indietro corretti, Q1 e i giri riletti (2026-12-12) | §12 | 3 |
| 5-pre | ✅ sessione DB | Rilettura critica della risposta BE/FE sul catalogo; giro 1 ristretto (Tid: «il percorso migliore»); il BE ritira la logica che passa al DB (2026-12-13) | §10.3 | 6 |
| 5-bis | ✅ Tid | Q20 (a): sotto una `CHIUSA` nessuna riga si tocca, ogni ripensamento è una distinta nuova (2026-12-13) | §10.3 | 5-pre |
| 5 | ✅ sessione DB | Disegno e costruzione del giro 1 (la porta), con le segnalazioni 1 e 2 del §10.2 e il §10.3: provato sullo scratch (2026-12-14) | §13 | 4, 3-bis, 6 |
| 5-ter | ✅ Tid | Giro 1 applicato, pgTAP verdi come app, `/verifica-db` eseguita, doc rigenerata (2026-12-14) | §13.5 | 5 |
| 5-quater | team BE/FE ⏭️ | R-G1-1 … R-G1-5: la creazione dell'atto dal verbo, il livello `TUTTO` sugli endpoint, il permesso nel test Django | §13.4 | 5-ter |
| 6 | ✅ team BE/FE | R-1, il censimento delle scritture dirette sulle tabelle di `pagamenti`, e R-3, i lettori di fattura e cliente del movimento, in un passaggio solo (2026-12-13) | §10.2 | — |
| 6-bis | ✅ team BE/FE | La verifica delle otto frasi applicative della guida riscritta (richiesta R-2): sette vere, la 8 corretta nella guida (2026-12-13) | §10.2 | 3 |
| 7-pre | ✅ sessione DB | Disegno del giro 2, la proposta di dividerlo in 2a e 2b, Q21 … Q24 (2026-12-14) | §14 | 5-ter |
| 7-bis | ✅ Tid | Q21 … Q24, tutte (a) come raccomandato (2026-12-14) | §14.4 | 7-pre |
| 7-a | ✅ sessione DB | Giro 2a costruito e provato sullo scratch: tre verbi, quattro guard, sette lucchetti, sync e correzione con la porta, testata e legami in sola lettura, una fixture, 32 casi pgTAP nuovi (28, più quattro da `/verifica-db`) (2026-12-14) | §14.5 … §14.8 | 7-bis |
| 7-b | ✅ Tid | Giro 2a applicato, pgTAP verdi come app, `/verifica-db` eseguita con D-G2a-1 (a), doc rigenerata (2026-12-14) | §14.7, §14.8 | 7-a |
| 7-c | team BE/FE ⏭️ | R-G2a-1 … R-G2a-7: la distinta dai tre verbi, il livello `TUTTO`, i test Django sulle fixture | §14.6 | 7-b |
| 7 | sessione DB ⏭️ | Giri 2-5 di codice, uno per tema: il prossimo è il giro 2b | §9, §12.3, §14 | 7-b |
| 8 | sessione DB | Il giro dei metadati (COMMENT) | §7, §9 | 7 |
| 9 | team BE/FE | Le ricadute dei giri di codice | §10 | 7 |

**Decisioni aperte di Tid:** nessuna (Q21 … Q24 decise il 2026-12-14, §14.4; D-G2a-1 decisa il 2026-12-14, §14.8).
**Da committare:** niente. Il disegno del giro 2 e il giro 2a sono nel commit «Revisione pagamenti, giro 2a» del
2026-12-14 (`dev/db-tid`). Il giro 1 col §10.3 e il §13 è nel commit «Revisione pagamenti, giro 1» del
2026-12-14 (`dev/db-tid`). Il giro 0 è nel commit `654ebda46`, la rilettura e le decisioni in `d39b954bf`, la
risposta del team BE/FE in `3e6e50486`.

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-12-12. **A chi:** Tid e team DB.
> **Origine:** richiesta di Tid, 2026-12-12: una revisione dello schema `pagamenti` sullo stile di
> [brief-db-revisione-magazzino](../work-done/2026/brief-db-revisione-magazzino.md). Prima si verifica la documentazione esistente,
> poi se è tutto documentato correttamente, poi se lo sviluppo coincide davvero.
> **Brief vicini verificati:**
> [brief-incassi-riconciliazione-rate-promemoria](brief-incassi-riconciliazione-rate-promemoria.md), il brief del
> cantiere «contabili di pagamento», sede delle decisioni D1 … D20 (§2-bis) e delle domande aperte D4, D6, D8 (§4-bis).
> È lavoro di sviluppo, non una revisione: questo brief cita le sue decisioni dove una segnalazione le tocca, dice se
> le completa, le contraddice o le revoca, e non riapre D4 (abbinamento automatico) né D6 (import del flusso).
> [collaudo-in-app-incassi-distinte-e-sistemazioni](collaudo-in-app-incassi-distinte-e-sistemazioni.md) e
> [piano-be-fe-distinta-ricerca-rate](piano-be-fe-distinta-ricerca-rate.md): il collaudo a video e il piano BE/FE
> del picker delle rate. Nessun punto in comune, restano lì.
> [registro-residui-aperti](registro-residui-aperti.md): tre voci toccano il perimetro e **non si riaprono qui**.
> La scala di `vendite_contabili_righe.importo` (P-8, decisa da Tid il 2026-09-18, strada A) entra nel giro 3
> (S-C8). Le altre due si citano soltanto: su quale documento si può registrare un incasso (Q-4, decisa il
> 2026-09-18: si aspetta SDI) e la distinta del fondo fattura fuori lotto.
> [brief-db-immutabilita-parla-per-prima](../work-done/2026/brief-db-immutabilita-parla-per-prima.md) (archiviato)
> ha diviso `trgfn_sistemazioni_guard_transizione` e scritto `trgfn_sistemazioni_guard_atto_terminale`, e ha il
> presidio dell'ordine dei lucchetti: i lucchetti di colonna nuovi (S-B4, S-A5) si dichiarano a quel presidio.
> Nessun altro brief aperto è una revisione della documentazione di `pagamenti`.
> **Guide verificate:** §5.

⚠️ Il DDL e il corpo di ogni oggetto si prendono dalla doc auto-generata (`docs/it/dbzero/pagamenti/…`,
rigenerata il 2026-12-08), non dagli YAML. Dopo quella data il solo changeSet sul dominio è `20261209-08` (le
policy): policy e GRANT si leggono dal catalogo.

## 0. Il piano da percorrere

Si spunta una voce quando è fatta, nello stesso turno, con la data. Il dettaglio sta nella sezione indicata.

* **Fase 1 — Il censimento in sola lettura** (§2-§7)
  * [x] La forma delle 41 pagine e delle 9 fuori schema contro `standard-guide.md` (2026-12-12)
  * [x] Il contenuto, quattro aree lette per intero contro scheda e catalogo (2026-12-12)
  * [x] Le guide, con l'esito (2026-12-12)
  * [x] Le segnalazioni di codice, le più gravi riverificate sul catalogo (2026-12-12)
  * [x] I metadati (2026-12-12)
* **Fase 2 — Le decisioni** (§8)
  * [x] Il via al giro 0 prima delle altre decisioni, e Q19 (a) (Tid, 2026-12-12)
  * [x] Q1, la porta: (a) (Tid, 2026-12-13)
  * [x] Q3 … Q7, Q9 … Q18 come raccomandato, Q14 dalla rata più vecchia (Tid, 2026-12-13, §8.1)
  * [x] Q2: solo il SUPER_ADMIN (Tid, 2026-12-13, §8.2)
  * [x] Q8: la strada (d) di Tid, con (d1); le scartate fuori ma segnalate (Tid, 2026-12-13, §8.3)
  * [x] La policy di Q17 si scrive in questo brief, al giro 4 (Tid, 2026-12-13)
  * [x] L'ordine dei giri: quello del §12.3 (Tid, 2026-12-13)
  * [x] Rilettura critica del brief (2026-12-12, §12)
  * [x] Rilettura della risposta BE/FE, giro 1 ristretto, il BE ritira ciò che passa al DB (Tid, 2026-12-13, §10.3)
  * [x] Q20 (a): sotto una `CHIUSA` nessuna riga si tocca, si rimedia con una distinta nuova (Tid, 2026-12-13, §10.3)
* **Fase 3 — Il giro 0, la documentazione** (§9)
  * [x] Area A: 8 pagine (2026-12-12). Due correzioni al censimento: `richiede_abbinamento` ha un solo lettore (§3.1, M9), S-G12 è ritirata (§6.5)
  * [x] Area B: 8 pagine, 4 pagine nuove, 4 pagine fuori schema (2026-12-12). Non toccate, perché reggono: `guard_transizione`, `guard_ente_centro`, `guard_validazione`, `lotti_guard_sistemazione`. Le 4 pagine nuove entrano nelle schede alla rigenerazione. In `fn_check_contabile_validabile` restano nel corpo espressioni di cantiere («collaudo»): vanno al giro dei metadati
  * [x] Area C: 7 pagine, 3 pagine fuori schema (2026-12-12). La frase sulla `POSTATA` di `fn_check_riga_contabile_eliminabile_su_distinta` sta nel COMMENT, non nella pagina: resta a M8
  * [x] Area D: 12 pagine (le 11 del §3.4 più `trgfn_sistemazioni_guard_transizione`, che regge e ora dichiara il ramo `UPDATE` irraggiungibile), 2 pagine fuori schema (2026-12-12). `vendite/manual/fatture_scadenze` riportata anche alla cornice (data in testa allo Scopo, SQL nel corpo, date nei titoli, firma mancante), perché una pagina datata oggi passa la verifica
  * [x] La guida `gestione-dei-pagamenti` riscritta (Q19 (a)), da 1.493 a 785 righe sull'indice del §9.1 (2026-12-12, §9.3)
  * [x] Le tre guide vicine ritoccate (`termini-di-pagamento`, `fatturazione`, `numerazione-documenti-e-codici`), `gestione-conti-bancari` §«I mandati SEPA» (2026-12-12, §9.2)
  * [x] Controllo di forma e `guide_coinvolte.py` sul giro (2026-12-12): i sei controlli passano sulle 48 pagine `manual/` toccate, tutti i link `/dbzero/` e `/guide/` esistono, i 45 oggetti dello schema sono citati da una guida; orfano solo `script.fn_scope_ef_whitelist_via_contabile`, che non chiama nessuno
  * [x] Rigenerazione della doc (Tid, 2026-12-13)
* **Fase 4 — I giri di codice** (§6, §9): uno per tema, nell'ordine deciso
  * [x] Giro 1, la porta: tre verbi, otto tabelle in sola lettura, `vendite_contabili` senza cancellazione, S-B13
    ritirata, due fixture pgTAP, 19 pgTAP adeguati, guide e pagine (sessione DB, 2026-12-14, §13)
  * [x] Giro 1 applicato, pgTAP verdi come app, `/verifica-db` eseguita, doc rigenerata (Tid, 2026-12-14, §13.5)
  * [ ] Le ricadute BE/FE del giro 1, R-G1-1 … R-G1-5 (team BE/FE, §13.4)
  * [x] Disegno del giro 2, con la proposta di dividerlo in 2a e 2b e le domande Q21 … Q24 (sessione DB, 2026-12-14, §14)
  * [x] Q21 … Q24, tutte (a) (Tid, 2026-12-14, §14.4)
  * [x] Giro 2a, la testata sui verbi: costruito e provato sullo scratch (sessione DB, 2026-12-14, §14.5 … §14.7)
  * [x] Giro 2a applicato, pgTAP verdi come app, `/verifica-db` eseguita, doc rigenerata (Tid, 2026-12-14, §14.7)
  * [ ] Le ricadute BE/FE del giro 2a, R-G2a-1 … R-G2a-7 (team BE/FE, §14.6)
  * [ ] Giro 2b, la registrazione e ciò che viene dopo (§14.3)
  * [ ] Giri 3 … 5
* **Fase 5 — Il giro dei metadati** (§7)
* **Fase 6 — Le ricadute BE/FE** (§10)
* **Fase 7 — Chiusura**: suite pgTAP intera, residui nel registro, archiviazione

## 1. Il perimetro

Lo schema `pagamenti` ha 12 tabelle, 3 viste e 30 funzioni (catalogo di dbdev, 2026-12-12; coincide con la doc
auto-generata). La documentazione scritta a mano che lo descrive è:

* **41 pagine** in `docs/it/dbzero/pagamenti/manual/` (5.603 righe);
* **nessuna nota di dominio** (`_*.md`);
* **una guida**, [gestione-dei-pagamenti](/guide/gestione-dei-pagamenti) (1.493 righe al censimento, 785 dopo
  la riscrittura del giro 0). Lo toccano di lato
  `termini-di-pagamento`, `gestione-conti-bancari`, `uso-di-obsoleto`, `fatturazione`,
  `numerazione-documenti-e-codici`, `architettura-permessi-e-autorizzazioni`.

Rientrano anche gli oggetti di altri schemi che fanno parte del dominio: `script.fn_check_contabile_validabile`,
`script.fn_check_riga_contabile_eliminabile`, `script.fn_check_riga_contabile_eliminabile_su_distinta`,
`script.fn_check_scadenza_di_fattura`, `script.fn_get_contabile_stato_origine`,
`script.fn_get_sistemazione_di_contabile`, `script.fn_scope_ef_whitelist_via_contabile`,
`vendite.fn_sync_contabili_fondo_fattura` e, per la parte che i pagamenti leggono (lo stato della rata),
`vendite.fatture_scadenze`. Due nomi trovati cercando **non** sono del dominio:
`script.fn_check_legame_distinta_chiudibile` (la distinta dei kit) e `script.fn_stato_scadenza_id` (la scadenza dei
preventivi).

Il censimento è diviso in quattro aree, più le guide:

| Area | Contenuto | Pagine |
| --- | --- | --- |
| **A** | Anagrafiche (centri, canali, mandati SEPA), i loro guard, i cataloghi degli stati e le due matrici | 9 |
| **B** | La distinta (testata), i legami coi lotti, la registrazione, i movimenti | 12 (+4 mancanti) |
| **C** | Le righe della distinta e l'abbinamento alla rata | 7 |
| **D** | I saldi, le viste, le sistemazioni | 13 |
| **G** | Le guide del dominio | — |

**Come è fatto.** Due passate. La prima è meccanica: su ogni pagina i sei controlli di `standard-guide.md`
§«Verifica di una pagina `manual/`», più i link. La seconda è di contenuto: cinque agenti, uno per area e uno per le
guide, hanno letto ogni pagina per intero contro la scheda auto-generata e contro il catalogo di dbdev
(`pg_get_functiondef`, `pg_policies`, `pg_trigger`, GRANT), in sola lettura. Le segnalazioni marcate ✔︎ hanno il corpo
riletto dal catalogo. Quelle marcate ✔︎✔︎ sono riverificate anche dalla sessione che coordina: S-B1, S-C1 nella
premessa, S-D1, S-D2 nel tratto della conferma, e i GRANT e la sicurezza delle funzioni di S-A2, S-B5, S-B6, S-B12,
S-D3, S-D4. Tutte sono **ragionate sul corpo**: prima di scriverne la correzione si provano con un caso costruito.
Ogni fatto si regge sul **modello**: nessun conteggio di righe entra come motivo, e i numeri del brief contano pagine
e oggetti.

## 2. La forma: allo standard nello schema, no fuori

⚠️ **§2, §3 e §5 sono la fotografia di prima del giro 0.** Le pagine e le guide che descrivono come false sono
corrette dal giro 0 (2026-12-12, §0 fase 3, §9.2, §9.3, commit `654ebda46`). Restano come registro di che cosa era
falso e perché; le segnalazioni di codice del §6 restano aperte.

Censimento meccanico del 2026-12-12 sulle 41 pagine di `pagamenti/manual/`, contro `standard-guide.md`:

| Controllo | Esito |
| --- | --- |
| Titolo nella cornice, un solo `##`, nessun `#` | ✅ tutte |
| `### 🎯 Scopo Principale` presente, primo paragrafo senza marcatori | ✅ tutte |
| «Vedi anche» in una citazione unica, link alle schede e non a `manual/` | ✅ tutte |
| Riga «Ultimo aggiornamento» | ✅ tutte (dal 3 novembre all'8 dicembre 2026) |
| Marcatori nel corpo (nomi di brief, «Lotto N», id di changeSet) | ✅ nessuno fuori da «Note di migrazione» |
| Firma `signature-core.md` | ✅ tutte |
| Blocchi di codice diversi da `text` e `mermaid` | ✅ nessuno |
| Link `/dbzero/…` e `/guide/…` a file che esistono | ✅ tutti |

Le **9 pagine fuori schema** del perimetro non sono allo standard:

* 8 su 9 non hanno la riga «Ultimo aggiornamento» (tutte tranne `fn_get_contabile_stato_origine`; riletto sul
  commit precedente al giro 0 il 2026-12-12: il censimento contava 7 perché metteva fra le 9 anche
  `fn_check_legame_distinta_chiudibile`, che è fuori perimetro, e lasciava fuori `vendite/manual/fatture_scadenze`);
* i titoli di `fn_check_contabile_validabile()`, `fn_check_riga_contabile_eliminabile()` e
  `fn_check_riga_contabile_eliminabile_su_distinta()` portano le `()`;
* tre pagine non hanno il blocco «Vedi anche»: `fn_check_scadenza_di_fattura`, `fn_get_sistemazione_di_contabile`
  e `fn_scope_ef_whitelist_via_contabile`.

Fuori perimetro, `script.fn_stato_scadenza_id` non ha né Scopo né firma e porta `(regclass)` nel titolo. Si segnala
alla revisione di `script`.

## 3. Il contenuto: che cosa è falso o stantio, per area

⚠️ Fotografia di prima del giro 0: vedi l'avviso in testa al §2.

Una riga per pagina che non regge; le pagine non elencate reggono. Il rimando `S-…` porta alla segnalazione di
codice in §6, quando la frase falsa nasce da lì.

### 3.1 Area A — anagrafiche e vocabolari

Regge: `trgfn_enti_incasso_guard_psp`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `centri_riscossione` | ritocco di sostanza | «I centri si seminano, non si inseriscono a mano; il dato si cambia dal CSV»: la tabella è nel pannello, nascita compresa, con `is_fondo_fattura`, `is_compensazione`, `codice_interno` e `attivo` scrivibili (S-A1), e l'app ha DML diretto (S-A2). «Non si disattiva finché distinte **attive** lo usano»: `vendite_contabili` non ha `attivo`, una distinta qualsiasi lo blocca per sempre (S-A4). Il «Vedi anche» omette metà dei lettori delle bandiere (`fn_get_saldi_rate`, `trgfn_sistemazioni_guard_dati`, `fn_conferma_sistemazione`, `fn_posta_contabile`) |
| `enti_incasso` | ritocco di sostanza | Mancano: il trigger del conto ritirato (`E_CATALOGO_OBSOLETO_NUOVA_ISTANZA`), il centro facoltativo ma preteso dalla distinta (S-A8), lo spegnimento impossibile dopo la prima distinta (S-A4), conto e centro senza lucchetto (S-A5), il codice unico su tutto il database sotto una RLS per azienda (S-A10), l'assenza di storico (S-A14), la sezione «Codici errore», che la policy apre alla sola veste `OPERATORE`. «Si fallisce alla configurazione» non regge per un legame `INCASSO` di un soggetto che non è emittente (S-A6) |
| `sepa_mandati` | ritocco di sostanza | «L'IBAN viene ripulito e portato in maiuscolo»: `iban_snapshot` è **sovrascritto** a ogni scrittura con l'IBAN del legame corrente. «Lo snapshot fotografa il conto al momento del mandato»: segue il legame (S-A12). «Nessun file pgTAP presidia la tabella»: la presidiano `test-conti-bancari-forma-e-legami-v1` e `test-conto-bancario-ritirato-v1`. Mancano le coerenze che il DB non tiene (S-A13) |
| `trgfn_enti_incasso_guard_conto_incasso` | ritocco | «Se il conto non esiste tace: la chiave esterna lo rifiuta»: prima parla `a09_padri_esistenti`, con `E_PADRE_INESISTENTE`. Manca il caso che il guard non vede (S-A6) |
| `vendite_contabili_stati` | ritocco | «I valori si cambiano nel CSV, mai con un UPDATE»: il pannello scrive le bandiere e crea righe (S-A1, S-A2). Fra i test manca `test-stati-contabili-vocabolario` |
| `vendite_contabili_righe_stati` | ritocco di sostanza | «Chi scrive risolve sempre per `codice_interno`»: `codice_interno` non è unico, il loader ha per chiave `codice` (S-A3). «Ritirata, non spenta»: nessun guard impedisce di far nascere una riga in `STORNATA` (S-A11). Il «Vedi anche» omette sei lettori di `is_postabile`. Di `richiede_abbinamento` l'unico lettore è `guard_stato_dati`: `guard_distinta_finale` e `vendite.fn_sync_contabili_fondo_fattura` la nominano solo in un commento (corretto dall'area A del giro 0, riverificato su `pg_get_functiondef`) |
| `transizioni_stati_contabile` | ritocco | La matrice è scrivibile dall'app senza verbo né permesso (S-A2). «Una distinta può nascere in uno stato qualunque» è presentato col solo caso dei fondi: comprende la nascita in `CHIUSA` o `ANNULLATA` (S-A11) |
| `transizioni_stati_contabile_riga` | ritocco | Come la gemella; comprende la nascita in `POSTATA` senza movimento (S-A11, S-C1). Il test elencato verifica il contenuto della matrice, nessuno il rifiuto del guard |

### 3.2 Area B — la distinta, la registrazione, i movimenti

Reggono: `trgfn_vendite_contabili_guard_transizione`, `trgfn_vendite_contabili_guard_ente_centro`,
`trgfn_vendite_contabili_guard_validazione`, `trgfn_vendite_contabili_lotti_guard_sistemazione`,
`script.fn_check_contabile_validabile`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `vendite_contabili` | ritocco di sostanza | «Una distinta non si cancella»: l'app ha `DELETE` e nessun guard la ferma (S-B12). «Il codice fornito è per le fixture»: anche l'app ha `INSERT` (S-B11). Dopo la nascita codice, registro, anno, data, emittente, origine e `data_conferma` si riscrivono, anche da `CHIUSA` (S-B4). Manca che la chiave di riuso cattura la distinta di correzione (S-B1) |
| `vendite_contabili_lotti` | ritocco | Nessuno controlla che lotto e distinta abbiano lo stesso emittente: la propria distinta si lega al lotto di un'altra azienda (S-B9) |
| `vendite_movimenti` | ritocco di sostanza | «I movimenti li scrivono `fn_posta_contabile` e `fn_posta_riga_tardiva`»: l'app ha `INSERT/UPDATE/DELETE` e nessun guard rende il fatto immutabile (S-B5). «Chi passa un riferimento diverso dalla riga è rifiutato»: falso per un `UPDATE` della sola `scadenza_id`, e `importo` non è mai confrontato. La frase sull'istante in cui il perimetro non si risolve è stantia dopo `20261209-08` |
| `fn_get_or_create_vendite_contabile` | ritocco di sostanza | «È l'unica strada che il progetto ammette»: correzione e sistemazione fanno `INSERT` diretto, e l'app ha `INSERT`. Mancano: la chiave che non esclude le correzioni (S-B1), il lotto non confrontato con l'emittente (S-B9), la nascita in qualunque stato (S-B10), `AUTOMATICA` accettata ma impossibile (S-G6). Fra i test manca `test-fn-get-or-create-vendite-contabile` |
| `fn_posta_contabile` | ritocco di sostanza | «Rifiuta prima di scrivere qualsiasi cosa»: falso in concorrenza, i controlli e l'`INSERT … SELECT` leggono due istantanee (S-B3). La data del movimento è la data d'apertura della bozza, non quella della registrazione (S-B15). «È la strada dei processi automatici»: nessun processo la chiama. Manca che il DB non chiede `registra_distinta` (S-B6) e che la dichiarazione è facoltativa (S-G9) |
| `fn_posta_riga_tardiva` | ritocco | «La distinta porta la data della prima registrazione»: quella data è `data_conferma` (S-B15). Manca che su una distinta già corretta crea un movimento che nessuna correzione guidata potrà correggere (S-B2) |
| `trgfn_vendite_contabili_guard_chiusura` | ritocco | «Il database lascia chiudere solo quando è vero»: una `VALIDATA` senza righe pronte si chiude a mano senza conferma, e le sue `SOSPESA` restano senza strada (S-B7). Legge il letterale `'CHIUSA'`, mentre posting e validazione leggono le bandiere |
| `trgfn_vendite_movimenti_sync_contabile_from_riga` | ritocco | «Alla fine i valori sono quelli della riga»: non su un `UPDATE` della sola `scadenza_id`, né sull'`importo`, né mettendo `contabile_riga_id` a NULL (S-B5) |
| `script.fn_scope_ef_whitelist_via_contabile` | riscrivere o ritirare | «La usano le policy delle righe e della testata»: nessuna policy, vista o funzione la chiama (S-B13) |
| `script.fn_get_contabile_stato_origine` | ritocco | «Non allarga niente»: è DEFINER ed eseguibile dall'app, e risponde per qualunque id (S-B14) |
| `vendite.fn_sync_contabili_fondo_fattura` | ritocco di sostanza | Manca che la distinta nasce `VALIDATA` e `GENERATA` legata al lotto, e che senza lotto l'emittente lo decide la sessione (S-B8). «Si logga e non si solleva»: solleva `E_CONFIG_MANCANTE`, `E_PARAMETRO_INVALIDO` e i codici della sede unica. Il ramo `UPDATE` può spostare la riga in un'altra distinta |

### 3.3 Area C — le righe e l'abbinamento alla rata

Reggono: `script.fn_check_riga_contabile_eliminabile_su_distinta` e `script.fn_check_scadenza_di_fattura`, salvo la
frase della prima sulla `POSTATA` (S-C2).

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `vendite_contabili_righe` | ritocco di sostanza | Una riga anche `POSTATA` può **uscire** da una `CHIUSA`, e fattura, rata e cliente si cambiano separandosi dal movimento (S-C2). `POSTATA` non è garantita da un movimento (S-C1). `importo` senza scala, P-8 deciso e non applicato (S-C8). Il guard sui dati pretende la presenza di fattura e cliente, non la coerenza (S-C7). Manca chi scrive: l'app ha DML diretto, e i quattro scrittori DB non sono nominati. `fondo_source_id` è libero (S-C10) |
| `trgfn_vendite_contabili_righe_guard_rata` | ritocco di sostanza | «Il posting non lo incontra, il movimento è escluso dal conto»: falso, il guard tace perché `POSTATA` non è postabile. Mancano: nessun lucchetto (S-C5), la forzatura che sopravvive a un cambio di rata (S-C3), nessuna capienza senza rata (S-C6), le righe miste perse da `in_lavorazione` (S-C4), il buco dichiarato Q-4 (S-C12) |
| `trgfn_vendite_contabili_righe_guard_contenuto` | ritocco | «Sotto una chiusa l'importo resta modificabile» è incompleto: si cambiano anche la distinta, la fattura, la rata e il cliente di una `POSTATA` (S-C2). La porta 1 risponde `E_RIGA_CONTABILE_NON_TROVATA` a chi vede la riga dalla fattura (S-C11) |
| `trgfn_vendite_contabili_righe_guard_distinta_finale` | ritocco | Non dice che lo spostamento **fuori** da una `CHIUSA` passa (S-C2) |
| `trgfn_vendite_contabili_righe_guard_stato_dati` | ritocco | Controlla che fattura e cliente ci siano, non che il cliente sia quello della fattura (S-C7) |
| `trgfn_vendite_contabili_righe_guard_transizione` | ritocco | «Il giro dei fondi crea le righe in `ABBINATA`, che non è raggiungibile per transizione»: falso, `DA_ABBINARE → ABBINATA` e `SOSPESA → ABBINATA` sono in matrice. «`POSTATA` è l'unico stato dopo il quale esiste il movimento»: il DB non lo garantisce (S-C1) |
| `trgfn_vendite_contabili_righe_marca_fondo_eseguito` | ritocco | Elenca la correzione a mano fra le strade verso `POSTATA` (S-C1). Il caso silenzioso sotto RLS è dato per teorico ed è raggiungibile (S-C9). Manca che `fondo_source_id` lo scrive chiunque (S-C10) |
| `script.fn_check_riga_contabile_eliminabile` | ritocco | «Chi vede la riga vede la testata per la stessa catena di scope»: la policy ha una seconda strada, la fattura; e la funzione citata (`via_contabile`) non la usa nessuno (S-B13). «Una `POSTATA` sta per costruzione sotto una `CHIUSA`» è falso finché resta S-C2 |

### 3.4 Area D — i saldi e le sistemazioni

Reggono: `trgfn_sistemazioni_guard_transizione` (il ramo `UPDATE` è irraggiungibile, si scrive),
`vw_rate_fuori_capienza`, `script.fn_get_sistemazione_di_contabile`.

| Pagina | Giudizio | Che cosa non è vero o manca |
| --- | --- | --- |
| `fn_get_saldi_rate` | ritocco di sostanza | «La somma dei saldi delle rate è uguale al saldo del documento, sempre»: falso per un documento a totale zero, che non ha rate (S-D8). «Non solleva mai»: le policy che legge chiamano funzioni che sollevano (S-D12). Il numero è falso per una sessione `CLIENTE` (S-D11). `has_movimenti` non coincide con quello del documento (S-D9) |
| `fn_get_saldo_fattura` | ritocco | Non dice che la formula è una copia parallela di quella del nucleo (S-D9). Manca il lettore `fn_conferma_sistemazione`; il perimetro `CLIENTE` non è dichiarato (S-D11) |
| `fn_get_saldo_fattura_contabili` | ritocco di sostanza | «È la sede unica di questo numero»: il nucleo riscrive lo stesso predicato, e `vendite.fn_saldo_sorgente_fondo` ne scrive una terza copia senza il filtro sulla distinta non finale (S-D9) |
| `fn_get_saldo_rata` | ritocco | «La stessa distinzione che a livello di fattura vive in due funzioni»: stantio, `fn_get_saldo_fattura` porta `in_lavorazione`. «Una rata sovra-incassata ha `saldo < 0`»: su una nota di credito è lo stato normale; sovra-incassata vuol dire saldo di segno opposto all'importo |
| `vw_saldi_rate` | ritocco | «Solo aperte» = saldo diverso da zero include le sovra-incassate: «aperta» è `saldo <> 0` con lo stesso segno dell'importo. Perimetro `CLIENTE` (S-D11) |
| `vw_eccedenze_da_sistemare` | ritocco di sostanza | `eccedenza_cliente` somma i valori assoluti mescolando i due versi (S-D7); i documenti a totale zero restano fuori (S-D8); il costo per riga non è dichiarato (S-D10) |
| `sistemazioni` | ritocco | Il segno di `importo` non conta, ogni lettore usa `abs()` (S-D13). «`user_esecuzione` vuota fuori da `CONFERMATA`»: nessun `CHECK`, la svuota solo il verbo. Il diagramma non disegna il varco del riporto. Manca la porta larga: `DELETE` e `UPDATE` all'app, nessun guard sul `DELETE` (S-D3) |
| `fn_conferma_sistemazione` | ritocco di sostanza | «Un'altra sistemazione può aver consumato lo stesso credito»: il controllo non vede gli atti confermati e non ancora registrati (S-D1). «Il segno si ricava dal saldo»: non per il riporto (S-D2). Non dice che è INVOKER, eseguibile da tutti e senza controllo di livello (S-D4). La compensazione non controlla la destinazione (S-D5) |
| `fn_annulla_sistemazione` | ritocco | `E_SISTEMAZIONE_IMMUTABILE` ed `E_SISTEMAZIONE_ANNULLO_NON_AMMESSO` li solleva `guard_atto_terminale` (`a05`), non il guard di transizione. «Un annullo col fondo ancora vivo non è raggiungibile»: solo dal verbo (S-D3) |
| `trgfn_sistemazioni_guard_atto_terminale` | ritocco | «Il riporto ha già consumato l'eccedenza»: non finché il fondo non è eseguito (S-D1). Il varco si apre anche da un `UPDATE` diretto (S-D3) |
| `trgfn_sistemazioni_guard_dati` | ritocco | «Parlano prima i guard di scope (`a10`) e di transizione (`a15`)»: stantio, dall'8 dicembre la transizione è `a10` e l'atto terminale `a05`. Non controlla verso e capienza della destinazione (S-D5) |
| `vendite.fatture_scadenze` (la parte dei pagamenti) | ritocco di sostanza | «Nessuna FK incasso → rata» e «lo stato pagato/scaduto non è derivabile»: falsi, le FK ci sono sulla riga e sul movimento e lo stato si deriva dal nucleo. «Base zero o negativa: zero rate»: la nota di credito ha una rata |

## 4. Le pagine che mancano

| Oggetto | Che cosa deve dire la pagina |
| --- | --- |
| `pagamenti.fn_crea_distinta_correzione` | La correzione guidata: si corregge solo una `CHIUSA`, una correzione per distinta (`uq_vendite_contabili_correzione`), copia le sole `POSTATA` a segno opposto con fattura, rata e riferimento, in `DA_ABBINARE`; le altre in `righe_saltate`. Esiti `CREATA` e `NULLA_DA_CORREGGERE`. Nasce `BOZZA` `MANUALE` sul canale e sull'emittente dell'originale, numerata sul registro; il lucchetto sull'originale; i codici; il test. I limiti: S-B1, S-B2 |
| `pagamenti.fn_get_emittente_distinta` | La sede unica dell'emittente della distinta: dal dato, dal canale (letto dal risolutore DEFINER, senza ricadere sulla sessione), dalla sessione, altrimenti il rifiuto; i codici; i due chiamanti |
| `pagamenti.trgfn_vendite_contabili_emittente` | All'`INSERT` i livelli della sede unica; all'`UPDATE` la sola coerenza col canale; l'ordine dei `BEFORE` per nome; che cosa non ferma (il cambio d'emittente di una distinta numerata, S-B4) |
| `pagamenti.trgfn_vendite_contabili_gen_codice` | La famiglia `DISTINTA_INCASSO`, il codice `DIS-<sigla>-<anno>-<7>`, l'anno dalla data contabile, registro, anno e codice scritti insieme; il no-op sul codice fornito (S-B11) e l'assenza di rinumero all'`UPDATE` (S-B4); il pregresso `VC_…` non si rinumera |

## 5. Le guide e le note di dominio

⚠️ Esiti del censimento, prima del giro 0 (vedi l'avviso in testa al §2). Dopo il giro 0 `gestione-dei-pagamenti`
è riscritta e dichiara il dominio «a metà» (§9.3); le quattro guide vicine sono corrette (§9.2). Restano vere le
contraddizioni col **codice**, che la guida ora dichiara nei suoi «⚠️ Che cosa oggi non copre».

Esiti di `scripts/guide_coinvolte.py` sui 58 oggetti cercati (2026-12-12): i 45 dello schema, i 9 di dominio fuori
schema (§1), le due funzioni che generano le rate (lette per le sole guide) e i due nomi che si sono rivelati fuori
dominio. Alle guide trovate si aggiunge `architettura-permessi-e-autorizzazioni`, che il dominio tocca senza esserne nominato:

| Guida o nota | Esito |
| --- | --- |
| `gestione-dei-pagamenti` | **il codice la contraddice** in 15 sezioni, **guida indietro** in 9, coerente in 9 (tabella completa in §5.1). Nella forma viola lo standard in 27 sezioni più l'header: changelog nei titoli e nel corpo (circa 30 «dal <data>»), testo barrato, due link a brief, il contratto ricopiato (10 tabelle di colonne, firme, «logica di calcolo»), più posti per la stessa regola, dati del DB come fatti, l'import del flusso descritto come vivo. Il «Vedi anche» non nomina 12 oggetti dello schema e una decina fuori. → **Q19**, riscrittura |
| `architettura-permessi-e-autorizzazioni` §7.4 | **guida indietro, e il dominio non la rispetta.** `pagamenti` è un dominio **a metà**: `fn_posta_riga_tardiva` e `fn_annulla_sistemazione` sono verbi DEFINER con guard, ma l'app scrive direttamente tutte e 12 le tabelle. §7.4 vuole che la guida del dominio lo dichiari, con l'elenco delle tabelle aperte; `gestione-dei-pagamenti` non lo fa. → **Q1** |
| `architettura-permessi-e-autorizzazioni` §7.5 | **il codice la contraddice**: centri e i due cataloghi di stato sono nel pannello con le bandiere che il codice interpreta (S-A1, Q2), come lo erano le causali del magazzino |
| `gestione-conti-bancari` | **il codice la contraddice** in §«I mandati SEPA»: «il conto del legame non cambia, resta quello con cui il mandato è nato» (S-A12, Q7). Coerente sul conto chiuso che si ritira |
| `uso-di-obsoleto` | **coerente** sui montaggi per `enti_incasso` e `sepa_mandati`. Q3 la tocca, se Tid sceglie il ritiro del canale |
| `termini-di-pagamento` | **il codice la contraddice**: §5 «totale negativo → nessuna rata» (nasce una rata unica di credito, con `W_SCADENZE_TOTALE_NEGATIVO`); §9 «non dice ancora se è stata pagata» (esistono l'aggancio alla rata e i saldi). **Guida indietro** sull'header e sul «Vedi anche»; §2 ricopia il seed |
| `fatturazione` (rate e fondi) | **guida indietro**: le condizioni della numerazione sono sette, non sei, e la 3 e la 4 sono cambiate; «sui dati veri la nota di credito non si numera, piano rate assente» è falso e porta una misura come argomento. Coerente sul reset dei fondi |
| `numerazione-documenti-e-codici` (la distinta) | **il codice la contraddice** in §4: «un controllo automatico pretende che codice e colonne coincidano» copre solo la commessa, e il DB accetta un codice fornito con registro e anno vuoti (S-B11). **Guida indietro**: «cinque famiglie» (sono sei), nessun «Vedi anche», link ai brief |
| `Messaggi-di-Errore-e-Generazione-Log` | **coerente**: cita `fn_get_or_create_vendite_contabile` come esempio di messaggio che nomina il dato |
| `distinta-dei-kit` | fuori perimetro: la trova `script.fn_check_legame_distinta_chiudibile`, che è dei kit |

**Nomi che nessuna guida cita.** 22 dei 58. Quasi tutti sono guard interni; quelli di dominio sono
`fn_get_emittente_distinta`, `fn_sync_contabili_fondo_fattura`, le funzioni di generazione delle rate. Il rimedio è
il «Vedi anche» completo della guida riscritta, non una guida nuova. **Note di dominio**: nessuna, e non ne
servono finché la guida tiene il modello (§5.1).

### 5.1 La guida `gestione-dei-pagamenti` — sezione per sezione

| Sezione | Esito | Frase e fatto |
| --- | --- | --- |
| Introduzione | il codice la contraddice | «La scrittura diretta in `vendite_movimenti` è un'eccezione tecnica» è una convenzione: l'app ha DML (S-B5). Il flusso bancario importato non esiste (D6 aperta) |
| Il modello in sintesi | indietro | Gli stati non mostrano `is_registrabile`, `righe_lavorabili`, `lavorata`. «`sepa_mandati` oggi vuota» è un dato |
| Il piano rate, l'aggancio alla rata, che cosa si può chiedere | coerente | La forma no (date nei titoli) |
| Le due domande che il database tiene separate | coerente, incompleta | La capienza tace senza rata (S-C6) |
| Il punto cieco della rata | coerente, incompleta | Gli importi negativi senza rata vanno tutti alla prima rata (S-D6); «la somma delle rate è sempre il documento» non vale a totale zero (S-D8) |
| Due avvertenze | coerente | In coda un link a un brief |
| Centri di riscossione | coerente | «Un solo centro può averlo attivo»: l'indice vale con o senza `attivo`. Il pannello scrive le bandiere (S-A1) |
| Enti di incasso | il codice la contraddice | «Ogni ente appartiene a un centro»: la colonna è nullable (S-A8). Manca lo spegnimento impossibile (S-A4) |
| Testata contabile | indietro | `origine` ha tre valori, non due; mancano i due `CHECK` sul dichiarato; l'elenco dei trigger è incompleto |
| Righe contabili | coerente, incompleta | Manca il congelamento sotto una `ANNULLATA` |
| Movimenti effettivi | indietro | Il sync copia anche la rata; «creato solo dopo il posting» non ha presidio (S-B5) |
| Stati testata | il codice la contraddice | «`is_final`: la testata non può più essere modificata» (S-B4); una `CHIUSA` si ottiene senza conferma (S-B7); `IMPORTATA` non ha uscite |
| Le due matrici | indietro | Il guard di validazione porta tre regole, non due; manca la regola della chiusura |
| Stati riga | indietro | «`ABBINATA` ha fattura **e rata**»: la rata è facoltativa |
| Le sistemazioni | il codice la contraddice | «Annullare si può finché non si è confermato»: il riporto confermato si annulla. «Un collega può aver già usato lo stesso credito»: il controllo non lo vede (S-D1). «Il riporto va sull'altra fattura come sconto»: il fondo nasce positivo, un addebito (S-D2) |
| Fondi fattura | indietro | Il reset ha quattro esiti, non due; non nomina `fn_sync_contabili_fondo_fattura` |
| Chi decide su un fondo | coerente | — |
| `fn_get_or_create_vendite_contabile` | il codice la contraddice | Il default è `fn_data_operativa()`, la chiave comprende emittente, origine e operatore, nessun flusso di import la usa, `AUTOMATICA` è impossibile (S-G6) |
| Saldi delle fatture, conferma e annullo | coerente, incompleta | La conferma non ha il controllo di livello che ha l'annullo (S-D4) |
| `fn_posta_contabile` | il codice la contraddice | «La chiusura è una conseguenza»: con `NULLA_DA_POSTARE` resta `VALIDATA` (S-B7); la dichiarazione è facoltativa (S-G9) |
| Saldi: tre domande, una formula | il codice la contraddice | Le formule sono due, copiate (S-D9); manca il perimetro `CLIENTE` (S-D11) |
| Chi vede che cosa | il codice la contraddice | «Una riga senza fattura né canale la vedono tutti»: quel ramo della policy non c'è più. «In questo sistema sono due» è un dato |
| Trigger di guardia | indietro | Mancano `E_ENTE_INCASSO_SENZA_CENTRO` e la rata nel sync |
| Gli altri guard, in breve | il codice la contraddice | `guard_chiusura` non impedisce di riaprire (lo fa la matrice), impedisce di chiudere con righe pronte; `guard_stato_dati` non blocca importi e date (lo fa `guard_contenuto`), pretende fattura e cliente |
| Flusso logico | il codice la contraddice | «Il saldo mostra le righe in lavorazione da validata»: le conta da `BOZZA` (D16). Il diagramma ha un import che non esiste |
| Il giro operativo | il codice la contraddice | «Il codice lo assegna il registro, non il client» (S-B11); la dichiarazione «pretesa» è facoltativa (S-G9); `registra_distinta` non chiesto dal DB (S-B6) |
| La correzione guidata | coerente | Il buco con la tardiva (S-B2) |
| Chi resta indietro | coerente | Non dice che rifiuta una `CHIUSA` senza conferma |
| Regole di dominio | il codice la contraddice | La regola 1 non ha presidio (S-B5); la 6 senza la scala (S-C8); la 7 senza l'eccezione della tardiva |
| Best practice | il codice la contraddice | «Usare sempre `fn_get_or_create`»: le distinte nascono da tre funzioni. «Righe postabili solo dopo la validazione»: contraddice D16 |
| Dashboard | non è modello | Stato del frontend «al 20-09» |
| Diagrammi ER | indietro | Mancano la colonna del conto sul canale, le bandiere degli stati, `fondo_source_id` |

## 6. Le segnalazioni di codice

Per ognuna: il fatto, perché il modello non lo regge, chi sbaglia e la correzione proposta. ✔︎ = corpo riletto sul
catalogo; ✔︎✔︎ = riverificato anche dalla sessione che coordina. Quelle che sono domande di modello rimandano a §8.

**Un fatto che le regge quasi tutte** (✔︎✔︎, catalogo del 2026-12-12). `zeroerp_app` ha
`INSERT/UPDATE/DELETE` su **tutte e 12** le tabelle, matrici e cataloghi compresi, e `automation_lock_columns`
non ha nessuna riga di `pagamenti`. Fra le funzioni, solo `fn_posta_riga_tardiva` (`fn_guard_azione`) e
`fn_annulla_sistemazione` (`fn_guard_livello_area`) sono verbi DEFINER con guard. Le altre nove, registrazione e
conferma comprese, sono INVOKER eseguibili da `PUBLIC`. Molte segnalazioni qui sotto sono la stessa porta vista da
un oggetto diverso: si curano insieme con **Q1**.

### 6.1 Area A — anagrafiche e vocabolari

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-A1 ✔︎ | `centri_riscossione`, `vendite_contabili_stati`, `vendite_contabili_righe_stati` sono nel pannello con nascita (`ammette_righe_nuove`), e bandiere e `codice_interno` scrivibili | Guida permessi §7.5. Ragionato sui corpi: `is_registrabile` acceso su `BOZZA` registra senza validare; `lavorata` su `DA_ABBINARE` svuota la validazione; spostare `is_fondo_fattura` riscrive l'incassato all'indietro | → **Q2** |
| S-A2 ✔︎✔︎ | L'app ha DML diretto sulle due matrici, sui due cataloghi e sui centri | Un `INSERT` `CHIUSA → BOZZA` riapre il registro senza passare nemmeno dal pannello | **Codice**: in sola lettura per l'app (loop dei grant, linee-guida-sql §11.8) → **Q1** |
| S-A3 ✔︎ | `vendite_contabili_righe_stati.codice_interno` senza indice unico (la gemella ce l'ha); il loader ha per chiave `codice`; `fn_sync_contabili_fondo_fattura` risolve `ABBINATA` con `LIMIT 1` | Un `codice` rinominato più un ricaricamento del CSV danno due stati con lo stesso codice interno | **Codice**: `UNIQUE (codice_interno)`, loader per `codice_interno` |
| S-A4 ✔︎ | `prevent_deactivate_if_children` conta ogni distinta (non ha `attivo`); canali e centri senza `obsoleto_dal` | Un canale usato una volta non si spegne né si ritira; di conseguenza nemmeno il suo PSP | → **Q3** |
| S-A5 ✔︎ | Nessun lucchetto su conto, centro e tipo del canale; la coerenza canale↔distinta si giudica solo scrivendo la distinta | Spostando un canale usato sul conto di un'altra azienda, le distinte già scritte cambiano perimetro. È D-T8a-4 (2026-11-27, «il legame è la sua identità») non applicata al canale | → **Q4** |
| S-A6 ✔︎ | Il guard del conto controlla solo l'uso `INCASSO`, non che il legame sia di un emittente | Un utente in modalità «tutti» crea un canale di nessuno, e ogni sua distinta fallisce poi con `E_CONFIG_MANCANTE`. D5 (2026-08-09) chiede di fallire alla configurazione | **Codice**: il guard pretende l'emittente risolto dal legame; completa D5 |
| S-A7 ✔︎ | `enti_incasso` senza `trgfn_guard_emittente_scope`: fuori perimetro risponde solo il `WITH CHECK` | La guida («Due presidi») vuole un errore di dominio, non un 42501 | **Codice**: il guard di scope sul legame del conto |
| S-A8 ✔︎ | `enti_incasso.centro_riscossione_id` nullable (riletto su `pg_attribute`, 2026-12-12), rifiutato solo all'uso; nessun divieto dei centri interni sul canale. (La parte sul ramo `num_nulls` della policy è ritirata: vedi S-G12) | «Ogni ente appartiene a un centro»; i centri interni sono della macchina | **Codice**: `NOT NULL`, rifiuto dei centri interni |
| S-A9 | Il canale `BANCA` porta una filiale, e il suo conto porta già la sua | Due sedi dello stesso fatto: l'argomento dell'addendum D5 (2026-08-27) | → **Q5** |
| S-A10 | `uq_enti_incasso_codice` vale su tutto il database, la RLS separa per azienda | Il rifiuto rivela un codice di un'altra azienda | → **Q5** |
| S-A11 | Nessun vincolo sullo stato di nascita di distinta e riga; nessun controllo di ritiro sugli stati | Una distinta nasce `CHIUSA` o `ANNULLATA`, una riga `POSTATA` senza movimento o in `STORNATA` ritirata. Gli altri domini hanno lo stato iniziale (`script.trgfn_doc_stato_iniziale`) | → **Q6** |
| S-A12 ✔︎ | `sepa_mandati.soggetto_ruolo_conto_id` senza lucchetto, e `iban_snapshot` riscritto dal legame corrente | COMMENT, guard e guida dei conti promettono l'IBAN della firma | → **Q7** |
| S-A13 ✔︎ | Su `sepa_mandati` mancano l'uso del legame, l'appartenenza al cliente, l'unicità dell'UMR, il confronto firma ≤ revoca senza attivazione | Regole del dominio SDD (brief incassi §3.5). ⚠️ «Non ha ancora scrittori» vale per le funzioni, non per il modello: l'app ha `INSERT/UPDATE` sulla tabella (rilettura, §12.1) | **Doc** ora; **codice**: con Q1 (a) la tabella è in sola lettura e i controlli nascono col verbo del cantiere SDD; con Q1 (b) o (c) i controlli entrano in un giro di questo brief, perché la scrittura è possibile oggi |
| S-A14 | `enti_incasso` senza storico (`centri_riscossione` e `sepa_mandati` ce l'hanno) | Il conto del canale decide il perimetro, e chi lo ha spostato non resta scritto | **Codice** (gravità bassa): si storicizza |
| S-A15 | `enti_incasso.soggetto_ruolo_id` sui tipi diversi da `PSP` senza regola, ma blocca lo spegnimento del PSP nominato | Un canale `BANCA` impedisce di spegnere un PSP | → **Q5** |

### 6.2 Area B — la distinta, la registrazione, i movimenti

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-B1 ✔︎✔︎ | La correzione nasce `BOZZA` `MANUALE` dell'operatore, con le date di oggi e il canale dell'originale: è la chiave di riuso di `fn_get_or_create`, che non esclude `contabile_corretta_id` e prende `ORDER BY id DESC` | Il primo incasso a mano dell'operatore, quel giorno e su quel canale, finisce **dentro la correzione**. Rompe D12-a («riaprire con gli stessi dati ridà quella di prima») | **Codice**: la chiave esclude le correzioni e le distinte nate da un atto; pgTAP costruito |
| S-B2 ✔︎ | La tardiva blocca la sola riga e non chiede se la distinta è già corretta; la correzione copia le `POSTATA` della sua istantanea, e ce n'è una sola (C-4) | Una `SOSPESA` registrata dopo la correzione produce un movimento che la correzione guidata non potrà mai stornare | → **Q8** |
| S-B3 ✔︎ | In `fn_posta_contabile` quadratura e dichiarazione contano su un'istantanea, l'`INSERT … SELECT` su un'altra; il `FOR UPDATE` della testata non blocca l'`UPDATE` di una riga esistente | Si registra una riga diventata pronta dopo il controllo (contro D13), o la riga va `POSTATA` col nuovo importo e il movimento col vecchio | **Codice**: `FOR UPDATE` sulle righe della distinta prima dei conteggi |
| S-B4 ✔︎✔︎ | Nessun lucchetto sulla testata: codice, registro, anno, data, emittente, origine, `data_conferma`, `contabile_corretta_id` si riscrivono in ogni stato | Una `CHIUSA` si riscrive (contro D9-c e la guida); `origine` da `GENERATA` a `MANUALE` aggira l'annullo riservato alla manuale (D-4); `data_conferma` a mano apre la tardiva; il codice `DIS-<sigla A>` resta sul registro sbagliato | **Codice**: immutabili dopo la nascita le colonne d'identità; in uno stato finale si muove solo ciò che scrive il posting. Coordinato col presidio dei lucchetti (`a03`) |
| S-B5 ✔︎✔︎ | `vendite_movimenti`: DML all'app, nessuna immutabilità, `attivo` scrivibile; il mirror non scatta su `UPDATE OF scadenza_id` e non confronta `importo` | «Il movimento è il fatto, irreversibile» (D3-d, regola 1 della guida) non ha presidio: un incasso si riscrive, si sposta di rata, si cancella | → **Q1**. Subito, in ogni strada: `scadenza_id` e `importo` nel mirror |
| S-B6 ✔︎✔︎ | `fn_posta_contabile` INVOKER, nessun `fn_guard_azione`, `EXECUTE` a `PUBLIC`; la gemella tardiva è DEFINER e chiede `registra_distinta` | La registrazione intera è meno presidiata di quella di una riga | → **Q1** |
| S-B7 ✔︎ | `VALIDATA → CHIUSA` è in matrice; `guard_chiusura` passa a zero righe pronte; `fn_posta_contabile` su `NULLA_DA_POSTARE` non chiude | Nasce una `CHIUSA` senza conferma: la tardiva la rifiuta, la correzione non ha niente, le `SOSPESA` restano per sempre. È il buco che D20-b aveva chiuso | → **Q10** |
| S-B8 ✔︎ | `fn_sync_contabili_fondo_fattura` non passa l'emittente: senza lotto decide la sessione | La distinta del fondo va all'azienda di chi ricalcola; un amministratore «tutti» fa fallire la pipeline che «non solleva». Contro D4 | **Codice**: l'emittente della fattura figlia. Tocca la voce del registro «La distinta del fondo fattura fuori lotto», che qui non si riapre: la si chiude, se Tid lo conferma |
| S-B9 ✔︎ | Nessun controllo lotto ↔ distinta sull'emittente; con emittente e lotto insieme il ramo STRICT si salta | La distinta di A si lega al lotto di B, anche invisibile | **Codice**: un guard su `vendite_contabili_lotti`, letto fuori RLS |
| S-B10 ✔︎ | `get_or_create` accetta qualunque stato e origine | Una distinta nasce `CHIUSA` o `ANNULLATA`; una manuale nasce `GENERATA` | → **Q6** |
| S-B11 ✔︎ | `gen_codice` rispetta un codice fornito, e l'app ha `INSERT` e `UPDATE` sul codice | Un `DIS-…` scritto a mano pianta il numeratore (23505 al successivo). Completa D5 del brief della distinta numerata, che lo voleva per le sole fixture | **Codice**: il codice fornito solo dal proprietario; il codice nel lucchetto di S-B4 |
| S-B12 ✔︎✔︎ | L'app ha `DELETE` sulla testata, nessun guard; le FK fermano solo una distinta con figli | Una bozza vuota o una `CHIUSA` senza righe sparisce dal registro. Il gesto del modello è `ANNULLATA` (D9-c) | → **Q1**; in ogni strada la tabella va fra quelle senza `DELETE` |
| S-B13 ✔︎ | `script.fn_scope_ef_whitelist_via_contabile` non ha chiamanti | Building block morto che COMMENT e pagina dicono vivo | **Codice e doc**: si ritira nello stesso giro |
| S-B14 ✔︎ | `EXECUTE` all'app su building block interni (`fn_get_emittente_distinta`, `via_contabile`, `vendite.fn_sync_contabili_fondo_fattura`); `fn_get_contabile_stato_origine` DEFINER risponde per id fuori perimetro | L'app esegue solo i verbi (§7.4) | **Codice** (gravità bassa): in `v_fn_riservate` ciò che non serve; l'oracolo si accetta e si scrive, oppure cade con Q1 |
| S-B15 ✔︎ | Il movimento del posting porta la data d'apertura della bozza (o della fattura sorgente, per il fondo); quello della tardiva il giorno operativo; la testata non registra la sua data | Le gemelle danno alla stessa colonna due significati | → **Q9** |
| S-B16 ✔︎ | `fn_crea_distinta_correzione` è INVOKER, `EXECUTE` all'app, nessun guard di permesso (scheda auto-generata e `pg_proc`, 2026-12-12). Aggiunta dalla rilettura del §12 | Apre una distinta con le righe di segno opposto di una registrazione: è un gesto di processo come la registrazione, e oggi lo fa chiunque veda l'originale | → **Q1**: diventa un verbo col suo `fn_guard_azione` (quale azione, `registra_distinta` o una propria, si decide nel disegno del giro 1) |

### 6.3 Area C — le righe e l'abbinamento

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-C1 ✔︎✔︎ | `ABBINATA → POSTATA` è in matrice e l'app ha `UPDATE` su `stato_id`; il guard di transizione è solo `UPDATE OF stato_id`, quindi l'`INSERT` nasce in qualunque stato; nessun guard lega `POSTATA` a un movimento; `marca_fondo_eseguito` scatta anche lì | Una `POSTATA` senza movimento esce dal saldo, il posting la salta, il fondo diventa `ESEGUITO` senza denaro | **Codice**: entrare in `POSTATA` pretende il movimento attivo della riga (il posting scrive prima il movimento). Si somma a Q1 e Q6 |
| S-C2 ✔︎ | Una riga, anche `POSTATA`, si sposta da una `CHIUSA` a una distinta non finale; sulla `POSTATA` restano libere fattura, rata e cliente; il movimento non si riallinea | Rompe «la `POSTATA` sta sotto una `CHIUSA`», su cui reggono la check e il blocco della disattivazione. Allarga il residuo R-16.1 (2026-09-15), che parlava dei soli fatti | → **Q11** |
| S-C3 ✔︎ | `guard_rata` esce su `forzata`: una riga forzata cambia rata, fattura o importo senza controllo. «Motivo solo con forzatura» vive solo nel BE | Q-H (2026-09-15): la forzatura conferma **questa** scrittura | **Codice**: la forzatura vale solo se dichiarata nella scrittura (o si azzera al cambio di destinazione o importo); `CHECK (motivo_forzatura IS NULL OR forzata)` |
| S-C4 ✔︎ | Il nucleo dei saldi legge lo stato della distinta in `lav` sotto RLS: una riga mista (distinta di un'altra azienda, fattura mia) sparisce da `in_lavorazione` | La capienza concede uno spazio che non c'è. È il difetto corretto nei guard il 2026-11-03, non portato nel nucleo | **Codice**: `script.fn_get_contabile_stato_origine` nel nucleo |
| S-C5 ✔︎ | Nessun lucchetto fra la lettura dello spazio e la scrittura (corpo di `guard_rata` riletto, 2026-12-12: nessun `FOR UPDATE` né advisory) | Due abbinamenti concorrenti sulla stessa rata passano entrambi, senza forzatura | **Codice** (gravità bassa): lucchetto advisory per fattura |
| S-C6 ✔︎ | Senza rata il guard esce: una riga sulla sola fattura non ha capienza (anche S-G1) | D14-b e D14-c (2026-08-21): «a tutti e due i livelli, rata e fattura». Oggi D14-c è scritta a metà | **Codice**, completa D14-c: senza rata la stessa formula sul residuo del documento, la stessa forzatura; esenti le righe del fondo |
| S-C7 ✔︎ | Nessun guard lega il cliente della riga al cliente della fattura; il mirror lo copia sul movimento (anche S-G11) | Il saldo per cliente diventa falso | → **Q12** |
| S-C8 | `importo` senza scala | P-8, decisa da Tid il 2026-09-18 (strada A): `CHECK (importo = round(importo, 2))`. Non applicata | **Codice**: il changeSet già deciso |
| S-C9 ✔︎ | `marca_fondo_eseguito` e `fn_posta_contabile` INVOKER: l'`UPDATE` del fondo scrive zero righe se l'atto è fuori dal perimetro di chi registra | L'atto resta `ASSEGNATO` con la riga `POSTATA`: si rompe in silenzio l'invariante di `fn_saldo_sorgente_fondo` | **Codice**: fail-closed, oppure l'`UPDATE` da una primitiva DEFINER |
| S-C10 ✔︎ | `fondo_source_id` scrivibile su qualunque riga e distinta | Una riga manuale etichettata porta l'atto a `ESEGUITO`; la cancellazione del fondo la cancella fisicamente | **Codice**: solo su una distinta `GENERATA` del centro fondi, coerente con la fattura dell'atto, immutabile |
| S-C11 ✔︎ | A chi vede la riga solo dalla fattura la check risponde `E_RIGA_CONTABILE_NON_TROVATA` | Il rifiuto è giusto, il messaggio è falso | **Doc**; poi **codice** (gravità bassa), un motivo proprio |
| S-C12 | `guard_rata` non chiede lo stato del documento: la rata di una bozza si abbina | Buco dichiarato, Q-4 decisa il 2026-09-18 (si aspetta SDI) | **Doc**: si cita nella pagina del guard. Non si riapre |

### 6.4 Area D — i saldi e le sistemazioni

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-D1 ✔︎✔︎ | `fn_conferma_sistemazione` misura l'eccedenza sul solo `saldo` registrato; il rimborso o la compensazione già confermati sono righe in lavorazione, il riporto confermato è un fondo `ASSEGNATO`; il lucchetto è solo sull'atto | Due atti da 50 su un'eccedenza di 50 si confermano tutti e due: doppio rimborso. Contro la guida e D15-d; asimmetria con la capienza della rata, che usa `saldo - in_lavorazione` | **Codice**: eccedenza disponibile = saldo meno in lavorazione meno i fondi manuali non eseguiti; `FOR UPDATE` sulla fattura d'origine |
| S-D2 ✔︎✔︎ | Il fondo del riporto nasce con `abs(importo)`, mentre nella convenzione dei fondi il negativo è il credito riportato | Ragionato: riportare 50 di credito **addebita** 50 al cliente sulla destinazione. Il tratto a valle, nell'area dei fondi, va confermato con un caso costruito | **Codice**: `sign(saldo) * abs(importo)`, come le righe; pgTAP del riporto fino all'emissione della figlia |
| S-D3 ✔︎✔︎ | `sistemazioni`: DML all'app, policy `FOR ALL`, nessun trigger sul `DELETE`; un `UPDATE` diretto porta `BOZZA → CONFERMATA` senza eccedenza né documento, e il varco del riporto lascia il fondo vivo | «Annullare non è cancellare», «l'atto è un fatto alla conferma» valgono solo passando dai verbi | → **Q1** |
| S-D4 ✔︎✔︎ | `fn_conferma_sistemazione` INVOKER, `EXECUTE` a `PUBLIC`, nessun guard; la gemella `fn_annulla_sistemazione` è DEFINER col livello `TUTTO` sull'area | Il verbo che muove denaro ha la porta più debole della coppia (anche S-G7) | → **Q1** |
| S-D5 ✔︎ | Compensazione: la riga sulla destinazione non ha rata, e il guard non controlla né il verso né il residuo della destinazione | Si compensa su un documento già saldato o su una nota di credito, senza segnale | **Codice**: alla conferma il verso e lo spazio della destinazione; rifiuto con un codice nuovo (decisione interna, non un fatto del mondo: niente forzatura) |
| S-D6 ✔︎ | Le righe della sistemazione non hanno rata, e il nucleo manda il non imputato di verso contrario tutto alla prima rata | Fattura 100 su rate 30 e 70, rata 2 pagata due volte, rimborso di 40: rata 1 «movimento contrario», rata 2 «sovra-incassata», per sempre, su un documento corretto | → **Q14** |
| S-D7 ✔︎ | `eccedenza_cliente` somma i valori assoluti | Un cliente a credito 50 su una fattura e a debito 30 su una nota risulta a 80; la compensazione ha bisogno del netto, 20 | → **Q15** |
| S-D8 ✔︎ | Un documento a totale zero non ha rate, nessun guard impedisce una riga su di lui, la vista lo esclude, la conferma vede eccedenza zero | Denaro entrato su un documento coperto da acconti: un'eccedenza vera che nessun elenco mostra e nessun atto chiude | **Codice**: a totale zero ogni saldo è eccedenza, il verso dal segno del saldo; la stessa regola in vista e conferma |
| S-D9 ✔︎ | «Una formula» sono due formule copiate (documento e nucleo delle rate) più una terza copia del dichiarato in `fn_saldo_sorgente_fondo`, senza il filtro sulla distinta finale; già divergono su `has_movimenti`, sull'arrotondamento, sul totale zero | Le pagine dichiarano una sede unica che non c'è | → **Q16** |
| S-D10 ✔︎ | `vw_eccedenze` chiama `fn_get_saldo_fattura` (plpgsql VOLATILE) per ogni documento candidato | Il costo N × letture che la pagina del nucleo rifiuta per lo scadenzario | Si risolve con Q16 (a) |
| S-D11 ✔︎ | Dopo `20261209-08`, fatture e rate hanno una policy `CLIENTE`, movimenti e righe solo `OPERATORE`; i saldi sono INVOKER eseguibili da tutti | Una sessione `CLIENTE` (il portale scadenze è un consumatore previsto, brief incassi §3.3) riceve `saldo = importo` su ogni rata: un numero **falso**, non zero righe | → **Q17** |
| S-D12 ✔︎ | Le pagine dei saldi motivano il «non `STABLE`» con il ramo d'errore che scrive nel registro; ma funzioni `STABLE` che sollevano con `fn_log_and_raise_error` esistono e il nucleo le esegue (`fn_utente_di_sessione`, `fn_resolve_emittente_fiscale_id`) | La regola di volatilità è applicata in due modi opposti. Fatto già provato il 2026-12-06 (giro 3-bis dell'immutabilità): una `STABLE` non impedisce la scrittura della `VOLATILE` che chiama | → **Q18** |
| S-D13 ✔︎ | `sistemazioni.importo` accetta i due segni, ogni lettore usa `abs()`; nessun indice su `fattura_destinazione_id` (FK) | Due scritture per lo stesso atto | **Codice** (minore): `CHECK (importo > 0)`; l'indice, da verificare contro `apply_fk_index_policy` |

### 6.5 Le guide portano le stesse segnalazioni, più tre

La lettura delle guide ha ritrovato dal suo lato S-C6 (S-G1), S-B4 (S-G2), S-B5 (S-G3), S-B6 (S-G4), S-B7 (S-G5),
S-D4 (S-G7), S-B11 (S-G8), S-B2 (S-G10), S-C7 (S-G11) e S-A8 (S-G12). Dove la raccomandazione diverge, la domanda
del §8 porta tutte e due le strade; S-G12 è ritirata. Sono nuove:

| # | Fatto | Perché non regge | Chi sbaglia · correzione |
| --- | --- | --- | --- |
| S-G6 ✔︎ | `fn_get_or_create` accetta `AUTOMATICA`, ma non scrive `importo_dichiarato`, e il `CHECK` lo pretende: l'`INSERT` fallisce sempre. Accetta `IMPORTATA`, che non ha uscite (D12-f) | Un vocabolario ammesso con una strada impossibile; D12-e vuole l'import come atto unico, che non esiste (D6) | **Codice**: `AUTOMATICA` e `IMPORTATA` rifiutate finché non arriva D6; dentro **Q6** |
| S-G9 ✔︎ | La dichiarazione di `fn_posta_contabile` (righe e totale attesi) è facoltativa: assenti tutte e due, il controllo salta | D13: «chi chiama passa ciò che ha visto» | → **Q13** |
| S-G12 ritirata | Il ramo `num_nulls(soggetto_ruolo_conto_bancario_id) = 1` della policy degli enti è su una colonna `NOT NULL` | **Ritirata il 2026-12-12** (contestazione dell'area A, riletta sul catalogo): il `WITH CHECK` si valuta prima dei vincoli e il guard BEFORE `guard_conto_incasso` lascia passare il conto vuoto, quindi senza il ramo un canale senza conto darebbe l'errore di permesso al posto del 23502. Il ramo fa parlare il `NOT NULL`. Si conferma con un caso eseguito come `zeroerp_app` al giro 5 | Nessuna correzione |

### 6.6 Presidi

I codici che nessun pgTAP asserisce **per codice**: sono provati solo con `throws_ok(…, 'P0001', NULL)` o con la
frase, che passerebbero con un altro errore di dominio. Lo strumento esiste:
`dbops.fn_pgtap_codice_errore`.

* **A**: `E_ENTE_INCASSO_PSP_SOGGETTO_RUOLO_OBBLIGATORIO`, `E_ENTE_INCASSO_PSP_RUOLO_NON_PSP`,
  `E_ENTE_INCASSO_PSP_NON_CENSITO`, `E_ENTE_INCASSO_CONTO_NON_DI_INCASSO`; `E_DATA_ERRATA` di `sepa_mandati`
  senza prova di comportamento.
* **B**: `E_CONTABILE_NON_REGISTRABILE`, `E_CONTABILE_DICHIARAZIONE_NON_CORRISPONDE`,
  `E_CONTABILE_CORREZIONE_NON_REGISTRATA`, `E_CONTABILE_GIA_CORRETTA`, `E_CONTABILE_RIAPERTURA_NON_MANUALE`,
  `E_CONTABILE_SISTEMAZIONE_CON_LOTTO`, `E_CONTABILE_DATI_OBBLIGATORI`, `E_CONTABILE_STATO_NON_CONFIGURATO`,
  `E_MOVIMENTO_RIFERIMENTO_INCOERENTE`; `E_CONTABILE_NON_TROVATA` solo dalla check di validazione.
* **C**: `E_RIGA_CONTABILE_RATA_INCOERENTE` (solo frase), `E_RIGA_CONTABILE_ABBINAMENTO_INCOMPLETO`,
  `E_RIGA_CONTABILE_TRANSIZIONE_NON_AMMESSA` (nessun test del rifiuto: si prova solo il contenuto della matrice),
  `E_RIGA_CONTABILE_SENZA_ABBINAMENTO`; `E_RIGA_CONTABILE_CAPIENZA_SUPERATA` per codice solo nella tardiva.
* **D**: `E_FATTURA_NON_TROVATA`, `E_PAGAMENTI_CHIAMATA_NON_VALIDA`, `E_SISTEMAZIONE_NON_CONFERMABILE`,
  `E_SISTEMAZIONE_ECCEDENZA_INSUFFICIENTE`, `E_SISTEMAZIONE_DOCUMENTI_INCOERENTI`,
  `E_SISTEMAZIONE_MOTIVO_OBBLIGATORIO`, `E_SISTEMAZIONE_TRANSIZIONE_NON_AMMESSA`. **Mai asseriti**:
  `E_SISTEMAZIONE_RIPORTO_NON_POSSIBILE`, `E_CONFIG_MANCANTE` nella conferma, `E_SISTEMAZIONE_NON_TROVATA` dalla
  conferma, `E_RATA_NON_TROVATA` su una rata invisibile.

Le regole senza test sono quelle delle segnalazioni di codice: ognuna entra nel giro che la corregge con un caso
**costruito** (regola zero, corollario sui test). Senza segnalazione: il blocco dello spegnimento di canali e centri,
`chk_sepa_mandati_date`, il lucchetto di `codice_interno` sui due cataloghi.

## 7. I metadati

Stato dei COMMENT al 2026-12-12 (catalogo di dbdev). Si riscrivono interi, secondo `linee-guida-sql.md` §5d, nel
giro dei metadati, dopo i giri di codice.

**Senza COMMENT.** Nessuna funzione, tabella o vista. Colonne: le quattro d'audit su tutte le tabelle;
`sistemazioni.user_esecuzione`; `id`, `stato_da_id`, `stato_a_id`, `attivo` delle due matrici.

**Con marcatori** (nomi di brief, sigle D-n, P-n, Q-n, «lotto N», «§», date): **20 funzioni su 30** (tutte tranne
`fn_annulla_sistemazione`, `fn_posta_contabile`, `fn_posta_riga_tardiva`, i due guard degli enti, i due guard di
sistemazione `atto_terminale` e `transizione`, e tre guard di riga), le tabelle `sistemazioni` e le due matrici, le
tre viste, l'indice `uq_centri_riscossione_compensazione` e 21 colonne. Le più fitte sono `vendite_contabili` (7
colonne), `sistemazioni` (4) e `vendite_contabili_righe` (4). L'elenco si rigenera dal catalogo (`obj_description` e
`col_description` contro le forme dei marcatori) all'inizio del giro dei metadati.

**Dicono il falso.**

| # | Dove | Che cosa |
| --- | --- | --- |
| M1 | `vendite_contabili.codice` | «`VC_` + istante, lo compone il DEFAULT»: è il numero di registro `DIS-…` |
| M2 | `trgfn_vendite_contabili_lotti_guard_sistemazione` | «La distinta di una compensazione è interna, visibile a tutti»; «tutte e tre le destinazioni»: il riporto non genera distinta |
| M3 | `script.fn_scope_ef_whitelist_via_contabile`, `script.fn_check_riga_contabile_eliminabile` | «Serve alle policy dei satelliti», «stessa catena di scope»: nessuno la chiama (S-B13) |
| M4 | `vendite_movimenti.scadenza_id`, `trgfn_vendite_movimenti_sync_contabile_from_riga` | «Lo stesso rifiuto se il chiamante passa una rata diversa»; «un movimento senza riga sbatte sul NOT NULL» (S-B5) |
| M5 | `fn_posta_contabile` | «Porterebbe a `POSTATA` una riga aggiunta nel frattempo» (il rischio vero è S-B3); «la strada dei processi automatici» |
| M6 | `trgfn_vendite_contabili_righe_marca_fondo_eseguito` (COMMENT e corpo) | «Quella tabella non ha RLS»: ce l'ha dal 2026-08-31 (S-C9) |
| M7 | `trgfn_vendite_contabili_righe_guard_rata` | «Il suo movimento è già scritto ed è escluso dal conto»: tace perché `POSTATA` non è postabile |
| M8 | `script.fn_check_riga_contabile_eliminabile_su_distinta` | «La `POSTATA` sta sotto una `CHIUSA` per costruzione» (S-C2) |
| M9 | `trgfn_vendite_contabili_righe_guard_stato_dati`, `vendite_contabili_righe_stati.richiede_abbinamento` | «Quando arriverà `scadenza_id` (slice 2)»: c'è. Il lettore vivo di `richiede_abbinamento` è il guard solo: le altre due funzioni che la nominano lo fanno in un commento |
| M10 | `fn_annulla_sistemazione` (COMMENT e corpo) | Attribuisce al guard di transizione ciò che fa `guard_atto_terminale` |
| M11 | `vw_eccedenze_da_sistemare` | «Un atto confermato sparisce da solo»: la riga sparisce a distinta registrata o fondo eseguito |
| M12 | `sistemazioni.stato` | «Da lì non si torna indietro»: c'è il varco del riporto |
| M13 | `fn_get_saldi_rate`, `fn_get_saldo_rata`, `fn_get_saldo_fattura` | «Σ rate = documento SEMPRE», «non solleva mai» (S-D8, S-D12); «due funzioni a livello di fattura», stantio; «sede del dichiarato» (S-D9) |
| M14 | `transizioni_stati_contabile_riga`, `transizioni_stati_contabile` e i loro `meta` | `ABBINATA → DA_ABBINARE` è spenta; le uscite da `IMPORTATA` non ci sono; «il frontend di pagamenti non esiste» |
| M15 | `sepa_mandati.iban_snapshot`, `anagrafiche.trgfn_sepa_mandati_guard` | «Resta quello con cui il mandato è nato» (S-A12) |

## 8. Le decisioni di Tid

Le domande di modello. Per ognuna la raccomandazione della sessione DB e, dove c'è, la decisione esistente che
tocca. Indicazione di Tid valida per tutte (memoria del progetto): nello sviluppo si sceglie la soluzione migliore,
senza riguardo per i dati, e una rottura del BE è accettabile.

| # | Domanda | Strade | Raccomandazione |
| --- | --- | --- | --- |
| **Q1** ✅ decisa da Tid, 2026-12-13: **(a)** | **La porta.** Chi scrive nelle tabelle di `pagamenti` (S-A2, S-B4, S-B5, S-B6, S-B12, S-B14, S-C1, S-C2, S-C10, S-D3, S-D4)? | (a) il dominio passa **intero** al modello «una scrittura = un verbo» (guida permessi §7.4): le 12 tabelle in sola lettura per l'app; distinta, righe, validazione, annullo, registrazione, correzione, legami, sistemazioni diventano verbi DEFINER col guard in prima riga (`fn_guard_azione` per i gesti di processo, `fn_guard_livello` per crea/modifica); niente `DELETE` di testata, movimento, atto; (b) **a metà**, dichiarato nella guida: subito in sola lettura i fatti e il vocabolario (movimenti, matrici, cataloghi, sistemazioni, legami coi lotti) e verbi per registrare e confermare; testata e righe restano scrivibili, con lucchetti, immutabilità degli stati finali e divieto di `DELETE`; (c) com'è, coi soli guard sulle tabelle | **(a)**, in due giri: prima le tabelle dei fatti e del vocabolario e i due verbi che muovono denaro (la registrazione e la conferma, oggi più deboli delle gemelle); poi testata e righe. È il modello con cui sono nati magazzino e acquisti, e cura alla radice una decina di segnalazioni che (b) e (c) curano una per una. Prima del disegno serve il censimento delle scritture dirette del BE (R-1, §10). ⚠️ Con (a) il perimetro si sposta dalla RLS al verbo (§12.2): coerente con la guida permessi §7.4, ma va scritto come garanzia spostata |
| **Q2** ✅ decisa da Tid, 2026-12-13: **le tre tabelle le scrive solo il SUPER_ADMIN** (§8.2) | Le tre tabelle di sistema nel pannello (S-A1) | (a) escono dal pannello; (b) restano con le sole colonne di presentazione (descrizione, ordine), senza nascita, col primo impianto per colonna; (c) com'è | **(b) per i centri** (un centro neutro nuovo è legittimo, le bandiere restano del seed); **(a) per i due cataloghi di stato**, perché ogni loro colonna la legge il codice. È la decisione Q5/Q22 del magazzino (2026-12-06, 2026-12-10) applicata qui |
| **Q3** ✅ decisa da Tid, 2026-12-13: **(a)** | Spegnere un canale che ha una storia (S-A4) | (a) il canale si **ritira** (`obsoleto_dal`, guida uso-di-obsoleto), e il ritiro chiede nessuna distinta non finale; il guard del PSP conta i canali non ritirati; (b) lo spegnimento conta solo le distinte non finali; (c) com'è, dichiarato | **(a)** per `enti_incasso`: un registro non perde il padre (Q1 del magazzino). Per `centri_riscossione` (c), scritto nella pagina: è un catalogo di sistema |
| **Q4** ✅ decisa da Tid, 2026-12-13: **(b)** | Il canale si sposta su un altro conto o centro (S-A5) | (a) lucchetto su conto e centro; (b) cambio ammesso finché nessuna distinta nomina il canale; (c) cambio ammesso nello stesso emittente | **(b)**: conserva lo spostamento che la guida dei conti ammette e lo chiude dove c'è storia; applica D-T8a-4 al canale |
| **Q5** ✅ decisa da Tid, 2026-12-13: **(a) derivata dal conto, (b) per emittente, (c) nullo fuori da `PSP`** | La forma del canale: (a) la filiale (S-A9); (b) l'unicità del codice (S-A10); (c) il ruolo fuori dal PSP (S-A15) | (a) filiale derivata dal conto, oppure un guard di coerenza, oppure libera e motivata; (b) codice unico per emittente, oppure globale e motivato; (c) ruolo nullo fuori da `PSP` (`CHECK`), oppure libero e motivato | (a) **derivata dal conto** (addendum D5, 2026-08-27: una sede sola); (b) **per emittente** (Q6 del magazzino, deciso); (c) **nullo fuori da `PSP`** |
| **Q6** ✅ decisa da Tid, 2026-12-13: **(a)** | Lo stato di nascita di distinta e riga (S-A11, S-B10, S-G6) | (a) una bandiera `nascita_ammessa` nei due cataloghi (distinta: `BOZZA`, `VALIDATA` solo per `GENERATA`; riga: `DA_ABBINARE`, `ABBINATA`), un guard `BEFORE INSERT`, il controllo di ritiro sugli stati; `AUTOMATICA` e `IMPORTATA` rifiutate finché non arriva l'import (D6); (b) uno stato iniziale per origine; (c) com'è, dichiarato | **(a)**: più stati di nascita sono legittimi (D16), lo stato iniziale unico degli altri domini qui non basta. Con Q1 (a) i verbi lo garantiscono già; la bandiera resta come regola della tabella. Con Q1 (b) o (c) la bandiera e il guard sono l'**unico** presidio, quindi la raccomandazione non cambia |
| **Q7** ✅ decisa da Tid, 2026-12-13: **(b)** | Il mandato SEPA cambia conto (S-A12) | (a) lucchetto: conto diverso, mandato nuovo; (b) lo spostamento è ammesso (l'«amendment» SEPA, stesso UMR) e la storia la tiene lo storico, e la doc smette di promettere l'IBAN della firma; (c) spostamento solo prima dell'attivazione | **(b)**: il rulebook SEPA ammette il cambio di conto con lo stesso UMR. Nessuna funzione scrive il mandato: con (b) basta correggere doc e COMMENT (fatto per la guida dei conti nel giro 0). La scrittura diretta dell'app resta un tema di Q1, non di Q7 |
| **Q8** ✅ decisa da Tid, 2026-12-13: **(d), con (d1)**: una strada nuova, la correzione per riga con storno e correzione, le sospese registrate come incasso da attribuire (§8.3) | La riga registrata in ritardo dopo la correzione (S-B2, S-G10) | (a) la tardiva rifiuta su una distinta già corretta, con un codice suo, e prende il lucchetto sulla testata; (b) la correzione diventa **per riga**: l'unicità passa da «una correzione per distinta» a «una per riga corretta», e una seconda correzione raccoglie le righe registrate dopo; (c) la correzione salta anche le `SOSPESA` e lo dice | **(b)**: una `SOSPESA` registrata in ritardo è un incasso vero, e (a) la costringerebbe su un'altra distinta; con (b) ogni movimento resta correggibile con un atto di segno opposto (D3-d). ⚠️ (b) **revoca** C-4 («una correzione sola», brief incassi); l'area B raccomandava (a) per non toccarla. Decide Tid. Con (b) cambiano anche `uq_vendite_contabili_correzione` e la chiave di riuso di S-B1, che deve escludere **ogni** correzione della distinta, non la sola prima |
| **Q9** ✅ decisa da Tid, 2026-12-13: **(a)** | La data del movimento (S-B15) | (a) il movimento porta il giorno operativo della registrazione anche nel posting; la testata tiene la sua data di lavoro; (b) il posting riscrive la data della testata; (c) com'è, documentato | **(a)**: il movimento è il fatto registrato quel giorno, e la `CHIUSA` resta immutabile (S-B4) |
| **Q10** ✅ decisa da Tid, 2026-12-13: **(a)** | Chiudere senza registrare (S-B7, S-G5) | (a) si chiude solo dentro `fn_posta_contabile` (la transizione `→ CHIUSA` dietro la porta del verbo), che chiude con conferma anche quando non c'è niente da registrare, e `guard_chiusura` pretende `data_conferma` entrando in uno stato finale non annullato; (b) vietare la chiusura senza movimenti; (c) la tardiva lavora anche su una `CHIUSA` senza conferma | **(a)**: è D13 («la chiusura è una conseguenza della registrazione») scritta nel DB; il guard legge le bandiere e non il letterale. ⚠️ (a) presuppone Q1 (a) o (b) (la chiusura dietro la porta del verbo). Con Q1 (c) resta la sola metà del guard: entrare in uno stato finale non annullato pretende `data_conferma`, e `fn_posta_contabile` chiude anche con `NULLA_DA_POSTARE` |
| **Q11** ✅ decisa da Tid, 2026-12-13: **(a)** | La riga in stato finale (S-C2) | (a) una riga `POSTATA` non accetta nessun `UPDATE` (salvo ciò che scrive il posting), come sotto una distinta annullata; (b) si vieta solo lo spostamento fuori da una distinta finale; (c) com'è, dichiarato | **(a)**: la riga finale congela come la distinta finale; sotto una `CHIUSA` le righe non registrate (`SOSPESA`, `SCARTATA`) restano lavorabili. Completa R-16.1 (2026-09-15) |
| **Q12** ✅ decisa da Tid, 2026-12-13: **(a)** | Chi è il cliente della riga (S-C7, S-G11) | (a) il titolare della fattura: guard di coerenza, o cliente derivato dalla fattura quando c'è; (b) il pagatore (l'inferenza di D12-d), scritto come tale | **(a)**: i lettori trattano `vendite_movimenti.billing_account_id` come il cliente del documento; il pagatore, se servirà, è un dato suo. ⚠️ (a) **revoca** la parte di D12-d (brief incassi) che ricava il cliente della riga dal pagatore: va marcata là alla chiusura (§11) |
| **Q13** ✅ decisa da Tid, 2026-12-13: **(a)** | La dichiarazione della registrazione (S-G9) | (a) obbligatoria: righe e totale attesi sempre; (b) facoltativa, scritta come tale | **(a)**: il gesto è irreversibile e il costo è un parametro. D13 diceva «la firma si decide adesso» |
| **Q14** ✅ decisa da Tid, 2026-12-13: **(b), ma dalla rata più vecchia** (non dall'ultima) | Dove va un incasso di verso contrario senza rata (S-D6) | (a) la conferma della sistemazione scrive la rata sulle sue righe, una riga per rata in eccesso; (b) il nucleo imputa il contrario prima alle rate oltre lo zero, dall'ultima, e solo il resto alla prima; (c) com'è, documentato | **(b)**: resta derivato e nessuno scrive. Tocca la regola del nucleo del 2026-09-17 (Q-A/γ) e la **completa** |
| **Q15** ✅ decisa da Tid, 2026-12-13: **(a)** | L'eccedenza del cliente (S-D7) | (a) somma col segno, la posizione netta; (b) due colonne, una per verso; (c) la partizione anche per verso | **(a)**, con (b) accanto se il cruscotto la vuole |
| **Q16** ✅ decisa da Tid, 2026-12-13: **(a)** | Una formula dei saldi (S-D9, S-D10) | (a) un nucleo per documento, per insiemi, che condivide le CTE col nucleo delle rate, da cui leggono `fn_get_saldo_fattura`, la vista delle eccedenze e `fn_saldo_sorgente_fondo`; (b) le copie restano, con un pgTAP di quadratura documento = Σ rate sui casi costruiti (totale zero, nota di credito) | **(a)**: la regola del 2 (AGENTS.md) applicata; chiude anche il costo di S-D10 |
| **Q17** ✅ decisa da Tid, 2026-12-13: **(a)** | I saldi visti da una sessione `CLIENTE` (S-D11) | (a) una policy `CLIENTE` sui movimenti, per billing account della fattura (le righe in lavorazione restano interne); (b) una porta DEFINER filtrata per billing account; (c) saldi negati al cliente (zero righe) | **(a)**: i movimenti sono fatti suoi, e il saldo torna vero. Tocca [brief-db-accessi-area-clienti](../work-done/2026/brief-db-accessi-area-clienti.md), archiviato: la policy si scrive **qui**, al giro 4 (Tid, 2026-12-13) |
| **Q18** ✅ decisa da Tid, 2026-12-13: **(b)** | La volatilità dei saldi (S-D12) | (a) la regola «chi può sollevare non è `STABLE`» vale, e le `STABLE` che sollevano diventano `VOLATILE`; (b) non vale: i saldi diventano `STABLE` e le pagine smettono di motivare il contrario | **(b)**: `STABLE` non impedisce la scrittura della funzione `VOLATILE` chiamata (provato il 2026-12-06), quindi il ramo d'errore che scrive non è un argomento; `STABLE` dà al pianificatore il piano migliore per la vista delle eccedenze |
| **Q19** ✅ decisa da Tid, 2026-12-12: **(a)** | La guida `gestione-dei-pagamenti` (§5) | (a) **riscritta** nel giro 0 sull'indice proposto (§9.1), al presente sul codice di oggi, coi difetti in un «⚠️ Che cosa oggi non copre» che si toglie quando il giro che li corregge è applicato; ritoccata a ogni giro; (b) ritoccata ora, riscritta dopo i giri di codice, come la guida del magazzino (Tid, 2026-12-05) | **(a)**: a differenza del magazzino la guida esiste, è dichiarata anche per gli operatori, e oggi dice il falso in 15 sezioni. Il 40% del testo è contratto ricopiato o storia di cantiere, e un ritocco lo lascerebbe |

### 8.1 Le decisioni del 2026-12-13

Tid ha deciso come raccomandato Q1, Q3, Q4, Q5, Q6, Q7, Q9, Q10, Q11, Q12, Q13, Q15, Q16, Q17, Q18. Q14 è (b) con
una variante: l'incasso di verso contrario senza rata si toglie prima dalle rate pagate in eccesso partendo dalla
**più vecchia** (lo stesso verso in cui il nucleo imputa gli incassi senza rata, per scadenza), e solo il resto va
alla prima rata. Su Q2 e Q8 Tid ha chiesto più dettagli, poi ha deciso Q2 (§8.2) e proposto una strada nuova per Q8 (§8.3). Restano da dire la sede della policy di Q17 e l'ordine dei
giri.

Le decisioni che toccano decisioni precedenti, da marcare nel brief incassi alla chiusura (§11): Q12 (a) revoca la
parte di D12-d sul cliente della riga; Q14 completa la regola del nucleo del 2026-09-17 (Q-A/γ); Q11 (a) completa
R-16.1 (2026-09-15).

### 8.2 Q2 — solo il SUPER_ADMIN (Tid, 2026-12-13)

Centri di riscossione e i due cataloghi di stato li scrive solo il SUPER_ADMIN; l'operatore li legge. Il precedente
c'è: profili e override (guida permessi, §«Chi scrive i profili», §«Chi scrive gli override») sono in sola lettura
per l'app e li scrivono verbi che chiedono `fn_guard_super_admin` in prima riga. Il come si decide nel disegno del
giro 5. La proposta della sessione DB: una bandiera su `config.tabelle_gestibili` che fa chiedere a
`config.fn_pannello_scrivi` il SUPER_ADMIN, così si tiene la schermata del pannello e il guard è uno solo, da
riusare per gli altri cataloghi di sistema (`config.termini_pagamento`, §9.2). Il lucchetto di `codice_interno`
resta anche per il SUPER_ADMIN: è la chiave che il codice legge. ⚠️ Una bandiera cambiata dal SUPER_ADMIN cambia il
comportamento anche all'indietro (per esempio `is_fondo_fattura` ricalcola l'incassato già scritto): la pagina lo
dichiara.

### 8.3 Q8 — la strada (d) di Tid (proposta e confermata il 2026-12-13)

**Come l'ha letta la sessione DB.**

1. **Una riga registrata non si modifica mai** (è Q11 (a)).
2. **La correzione è per riga, e porta due movimenti.** La riga da correggere finisce in una distinta nuova, con un
   movimento di storno (segno opposto all'originale) e uno di correzione (quello giusto). Oggi la correzione guidata
   copia i soli storni, in `DA_ABBINARE`, e l'importo giusto lo riscrive l'operatore.
3. **Anche la `SOSPESA` si registra, come incasso non ancora attribuito.** I soldi sono arrivati in banca, quindi
   alla registrazione della distinta diventano un movimento «in sospeso», senza cliente. Quando si scopre di chi
   sono, la riga passa in una distinta nuova con due movimenti: lo storno del sospeso e l'addebito sul cliente
   giusto. È lo stesso gesto della correzione del punto 2.
4. Non resta niente di «non registrato» sotto una `CHIUSA`, e la registrazione tardiva non serve più.

**Che cosa cambia nel modello.** Q8 (d) è un cambio di modello e **revoca** tre decisioni:

* **C-4** (2026-08-28, `work-done/2026/brief-db-posting-e-abbinamento-rata.md`), «una correzione per distinta»: la
  correzione diventa per riga;
* **D20-b** (2026-09-18, brief incassi): la registrazione tardiva per riga (`fn_posta_riga_tardiva`). D20-b scartava
  «ricreare la riga in una distinta di recupero» perché raddoppia l'euro. Con (d) non lo raddoppia, perché la
  distinta nuova porta storno più addebito e il suo totale netto è zero. L'obiezione di allora cade, ed è da scrivere
  là;
* **D3-a** (brief incassi), «registra tutto il pronto, lascia lì il resto»: anche il resto si registra, come sospeso.

**Che cosa il modello oggi non ammette.** `vendite_movimenti.fattura_id` e `billing_account_id` sono `NOT NULL`
(catalogo, 2026-12-13), e `SOSPESA` non è postabile. Un movimento senza cliente richiede una di queste strade:

* (d1) le due colonne diventano nullable per il solo movimento in sospeso, con un `CHECK` sullo stato della riga.
  Saldi e interessi lo escludono da soli, perché non ha fattura. Ma la policy dei movimenti oggi trova l'azienda
  dalla fattura, e qui deve trovarla dalla distinta;
* (d2) un cliente tecnico «incassi da attribuire» per emittente, con una fattura tecnica. Non cambia nessun vincolo,
  ma la fattura tecnica entra in ogni elenco e ogni lettore la deve escludere.

La sessione DB raccomanda (d1): un movimento senza cliente dice il vero, una fattura finta no.

**Confermato da Tid, 2026-12-13.** La lettura dei punti 1-4 è giusta. La strada è **(d1)**. `SCARTATA` («non è
nostra») resta fuori dalla registrazione, ma **va segnalata**: è denaro arrivato che non è un nostro incasso, e
qualcuno deve occuparsene (restituirlo o spiegarlo). La sessione DB propone, da fissare nel disegno del giro 2, che
l'esito della registrazione conti le scartate e che un elenco delle scartate sotto le distinte registrate le mostri
finché qualcuno non le chiude, sulla forma di `vw_eccedenze_da_sistemare`.

**Garanzie ritirate.** (d1) toglie il `NOT NULL` a `vendite_movimenti.fattura_id` e `billing_account_id`. La
proprietà che i lettori davano per scontata è «ogni movimento ha una fattura e un cliente». Il primo elenco dei
lettori DB, preso dalla doc auto-generata, è `fn_get_saldi_rate`, `fn_get_saldo_fattura`, `fn_posta_contabile`,
`fn_posta_riga_tardiva` (si ritira), `trgfn_vendite_movimenti_sync_contabile_from_riga`, `vw_eccedenze_da_sistemare`,
`vw_rate_fuori_capienza`, `vendite.fn_saldo_sorgente_fondo`, più la policy dei movimenti, che trova l'azienda dalla
fattura. Va completato al disegno del giro 2 con `pg_depend`, i corpi (`prosrc`) e i pgTAP, e ognuno riceve l'esito
(si adegua, oppure non ne dipende, e perché). Al team BE/FE va la richiesta «censisci i lettori di
`vendite_movimenti.fattura_id` e `billing_account_id` che contano su un valore sempre presente» (§10).

**Che cosa cambia nei giri.** Il giro 2 porta Q8 (d): la correzione per riga, il movimento in sospeso, il ritiro di
`fn_posta_riga_tardiva` e della sua porta (GUC). S-B2 si chiude per costruzione. Il giro 3 lo segue: Q11 (a), la
riga registrata che non si modifica, è la metà di (d). La guida `gestione-dei-pagamenti` (§«Dopo la
registrazione») e la frase 6 di R-2 («Abbina e registra è la tardiva») cambiano al giro 2.

Senza decisione (correzioni del codice): S-A3, S-A6, S-A7, S-A8, S-A14, S-B1, S-B3, S-B8, S-B9, S-B11,
S-B13, S-B14, S-C1, S-C3, S-C4, S-C5, S-C6 (completa D14-c), S-C8 (P-8, già decisa), S-C9, S-C10, S-D1, S-D2 (dopo
il caso costruito), S-D5, S-D8, S-D13. Solo documentazione: S-A13 (fino al cantiere SDD), S-C11, S-C12.

## 9. I giri — proposta

⚠️ Proposta del censimento, **superata**: l'ordine deciso da Tid il 2026-12-13 è quello del §12.3 (giri 1-3 e giro 5
diversi). Il contenuto per tema resta valido.

| Giro | Contenuto | Perché in quest'ordine |
| --- | --- | --- |
| 0 | **La documentazione**: le 34 pagine del §3 al presente, le quattro pagine nuove, le nove fuori schema riportate alla cornice, la guida (Q19), le tre guide vicine, e in `gestione-dei-pagamenti` la dichiarazione del dominio «a metà» con l'elenco delle tabelle aperte (§7.4), finché Q1 non lo chiude. Un difetto di codice si scrive nella pagina in «⚠️ Che cosa oggi non copre». Nessun changeSet | Le pagine e la guida dicono oggi cose false a chi legge |
| 1 | **La porta** (Q1): sola lettura dei fatti e del vocabolario, i verbi della registrazione e della conferma, S-A2, S-B6, S-B12, S-B13, S-B14, S-D3, S-D4; poi testata e righe sui verbi | Ogni guard dei giri dopo si scrive sapendo chi scrive. Dipende da R-1 (§10) |
| 2 | **La distinta e il registro**: S-B1, S-B3, S-B4, S-B5, S-B7 (Q10), S-B8, S-B9, S-B10 (Q6), S-B11, S-B15 (Q9), S-B2 (Q8), S-G6, S-G9 (Q13) | Difetti del documento da cui passa ogni incasso |
| 3 | **Le righe e la capienza**: S-C1, S-C2 (Q11), S-C3, S-C4, S-C5, S-C6, S-C7 (Q12), S-C8, S-C9, S-C10, S-C11 | Dopo la testata: la riga eredita la sua immutabilità |
| 4 | **I saldi e le sistemazioni**: S-D1, S-D2, S-D5, S-D6 (Q14), S-D7 (Q15), S-D8, S-D9 e S-D10 (Q16), S-D11 (Q17), S-D12 (Q18), S-D13 | Il nucleo unico (Q16) si scrive una volta, dopo che righe e movimenti sono fermi |
| 5 | **Le anagrafiche**: S-A1 (Q2), S-A3, S-A4 (Q3), S-A5 (Q4), S-A6, S-A7, S-A8, Q5, S-A12 (Q7), S-A14 | Indipendenti; i lucchetti nuovi si dichiarano al presidio dell'immutabilità |
| 6 | **I metadati** (§7) | Si riscrivono una volta sola, dopo i giri di codice |

**Garanzie ritirate.** Il censimento non ne ritira nessuna. Il giro 1 ne **aggiunge** molte (sola lettura, verbi), e
qualcuna può fermare un lettore applicativo che oggi scrive direttamente: è R-1. ⚠️ Il giro 1 però **sposta** una
garanzia, e va trattato come un ritiro (rilettura del 2026-12-12, §12.2): il perimetro dell'emittente sulle scritture,
che oggi tengono le policy, dentro un verbo DEFINER lo tiene solo il verbo. Ogni giro che allenta qualcosa (per
esempio Q4 (b), Q7 (b)) avrà la sua sezione «Garanzie ritirate».

### 9.1 La guida riscritta — l'indice proposto (Q19)

Titoli che dicono la regola:

1. Il denaro entra da una distinta e diventa movimento solo registrandola
2. Il centro dice da dove viene il denaro; due centri non sono cassa
3. Il canale dice su quale conto atterra il denaro, e il conto dice di chi è
4. La distinta: tre specie, il codice del registro, bozza → validata → chiusa, validare non è registrare, registrare è irreversibile
5. La riga: metà fatto e metà decisione, il suo percorso, eliminare non è scartare, sotto un'annullata si legge soltanto
6. La rata: l'incasso si aggancia alla rata e il piano non si tocca; la coerenza si rifiuta, la capienza si segnala e si forza; gli incassi senza rata si imputano per scadenza
7. I saldi: tre numeri, una formula (`incassato` non è `saldo`)
8. Dopo la registrazione: si corregge con un atto di segno opposto; chi resta indietro si registra da solo
9. Le eccedenze: un elenco e un registro, le tre strade, la conferma, l'annullo
10. Il fondo fattura visto dagli incassi (soglie e reset restano in Fatturazione, con rimando)
11. Chi vede che cosa, e chi scrive (la porta di Q1)
12. ⛔ Che cosa non si fa

Si **tiene** ciò che racconta il modello: le due domande coerenza e capienza, l'imputazione derivata, `incassato`
contro `saldo`, validare non è registrare, fatti e decisioni nella riga, correzione e tardiva, elenco e registro delle
sistemazioni, il perimetro dal conto, `ESEGUITO` contro `ANNULLATO`. Si **toglie**: ogni «dal <data>», i blocchi
«aggiunta/riscritta», il testo barrato, i racconti di provenienza, i due link ai brief, «Stato al 20-09», le tabelle
di colonne e parametri, «Strategia di ricerca», «Logica di calcolo», gli elenchi di trigger e vincoli (diventano link
alle schede), la sezione Dashboard. La provenienza che serve va nelle «Note di migrazione» delle pagine `manual/`
(il nome vecchio di `guard_sistemazione`, `fondo_source_id` prima nel `meta`, il codice `VC_…` diventato `DIS-`). Il
«Vedi anche» elenca **tutti** gli oggetti del dominio, perché `guide_coinvolte.py` porti alla guida ogni sviluppo.

### 9.2 Il giro 0 — le guide vicine, fatto il 2026-12-12

Corretto sul corpo vivo (`pg_get_functiondef`, catalogo), solo le parti del dominio:

* `termini-di-pagamento`: header allo standard col «Vedi anche» completo (risolutore, generazione delle rate,
  saldo della rata); §5, il totale negativo dà **una rata unica di credito** con l'avviso nel registro della
  fattura; §7 al presente, e il termine nuovo nasce dal pannello; §9 riscritto: l'incasso si aggancia alla rata. Il
  quarto livello del risolutore («unica rata», `TP_1RATA`) è nel corpo: la guida era giusta, la lettura del
  censimento no.
* `fatturazione`: le condizioni della numerazione sono **sette** (la 3 e la 4 col segno, la 7 sul segno contro la
  natura), la nota sulla nota di credito «senza piano rate» riscritta al presente; tre funzioni nel «Vedi anche».
* `numerazione-documenti-e-codici`: la distinta senza «dal 2026-09-15»; detto che per la distinta il controllo
  automatico codice ↔ colonne **non c'è** e che un codice fornito lascia registro e anno vuoti (S-B11); «cinque
  documenti» corretto; il link alla pagina `manual/` sostituito dalla scheda di `fn_get_emittente_distinta`.
* `gestione-conti-bancari` §«I mandati SEPA»: il mandato si sposta di legame e il suo IBAN segue (S-A12), lo
  storico conserva i valori precedenti.

**Fuori perimetro, trovato lavorando** (si dice qui, decide Tid se e dove aprirlo):

* `config.termini_pagamento` è nel pannello con nascita, e tutte le colonne di calcolo (rate, giorni, intervallo,
  fine mese) sono scrivibili anche su un termine già usato da clienti, preventivi e ordini; il lucchetto copre solo
  `codice_interno`. La guida dice «un termine in uso non si modifica»: ora lo dichiara come regola che tiene chi
  lavora, in un «⚠️ Che cosa oggi non copre». È la stessa domanda di Q2, per un catalogo di `config`.
* Il COMMENT di `vendite.fn_genera_scadenze_fattura` si contraddice: dice «base negativa = zero rate» e più avanti
  «una rata», con nomi di brief e date. Va al giro dei metadati di `vendite`.
* `numerazione-documenti-e-codici` non è allo standard nella forma: niente blocco «Vedi anche», un §10 di link ai
  brief, «il perché sta nei brief» nell'header. Non è del dominio: va alla prossima revisione delle guide.

### 9.3 Il giro 0 — la guida riscritta, fatto il 2026-12-12

La guida segue l'indice del §9.1, con poche variazioni di titolo, e ha in più la sezione «Chi vede che cosa, e chi
scrive». Lì il dominio si dichiara «a metà», come chiede la guida dei permessi al §7.4: i verbi con guard sono due,
`fn_posta_riga_tardiva` e `fn_annulla_sistemazione`, e le 12 tabelle aperte all'app sono elencate per nome. Ogni
sezione apre con la regola, segue «Per chi sviluppa» coi link alle schede e, dove serve, «⚠️ Che cosa oggi non
copre»; questi blocchi sono 15 e riportano al presente le segnalazioni del §6. Tolti dalla guida:
* le tabelle di colonne, le firme e gli elenchi di trigger e vincoli, sostituiti dai link alle schede;
* la storia di cantiere, i link ai brief e i dati del DB usati come fatti;
* la Dashboard;
* l'import del flusso descritto come vivo, che ora sta in un «non copre».

**Debito trovato:** la guida `fatturazione` non contiene le soglie del minimo dei fondi. La guida dei pagamenti ci
rimanda insieme alla scheda di `vendite.fatture_fondi_fattura_source`, che oggi è l'unica a portarle. Va aggiunta a
`fatturazione` alla prossima revisione delle guide di `vendite`.

## 10. Ricadute su BE e FE

La sessione DB non legge `backend/` né `frontend/`: ciò che segue è la richiesta, non il censimento.

* **R-1 (subito, serve al disegno del giro 1; la richiesta completa è nel §10.1).** «Censisci i lettori e gli scrittori diretti delle tabelle di
  `pagamenti` (`vendite_contabili`, `vendite_contabili_righe`, `vendite_contabili_lotti`, `vendite_movimenti`,
  `sistemazioni`, i cataloghi e le matrici, `centri_riscossione`, `enti_incasso`, `sepa_mandati`): ogni
  `INSERT/UPDATE/DELETE` che non passa da una funzione DB, con il file e il gesto dell'utente che lo provoca.» I file
  noti dai brief di settembre sono `pagamenti_service` e `pagamenti_repository` (creazione delle righe, righe da rate,
  `run_fan_out`). L'elenco **non** è chiuso: si cerca ovunque. Dal censimento il giro 1 ricava i verbi.
* **Q2**: le colonne del pannello per i tre cataloghi cambiano; i form del pannello le leggono dalla sede unica.
* **Q17**: il portale scadenze, quando nascerà, legge i saldi come cliente.
* **R-2, la verifica delle frasi applicative della guida riscritta** (dopo il giro 0). La guida
  `gestione-dei-pagamenti` dice al presente otto cose del BE/FE che la sessione DB non può verificare: «controllate
  ciascuna sul codice; se una è falsa, correggete la frase nella guida»:
  1. la riga manuale nasce già abbinata; con «non riesco ad associarlo» nasce `DA_ABBINARE`; senza fattura e senza
     quella dichiarazione il salvataggio è spento;
  2. il cestino a video si spegne leggendo la stessa regola del DB (`fn_check_riga_contabile_eliminabile`);
  3. il pulsante «valida» è spento col motivo letto da `fn_check_contabile_validabile`;
  4. il picker delle rate mostra i numeri del nucleo dei saldi;
  5. l'endpoint della registrazione chiede il permesso `registra_distinta`;
  6. «Riprendi» porta una riga scartata a sospesa; «Abbina e registra» è la tardiva;
  7. la «prossima rata» si calcola nel frontend;
  8. lo scadenzario si costruisce su `vw_saldi_rate` più `vw_fatture_scadenze_lista`.

  Dalla guida sono usciti i nomi delle schermate dell'area Incassi, il menu Pagamenti → PSP e «Fondi da decidere»:
  se servono, vanno nella doc del backend o nella guida dei cruscotti.
* **R-3, Q8 (d) (subito, insieme a R-1; la richiesta completa è nel §10.1).** «Censisci i lettori di `vendite_movimenti.fattura_id` e `billing_account_id`
  che contano su un valore sempre presente: dal giro 2 un movimento in sospeso non ha né fattura né cliente.» Con
  lui cambiano il gesto «Abbina e registra» (la tardiva si ritira: la sospesa si attribuisce con una distinta nuova,
  storno più addebito) e la correzione guidata, che diventa per riga e porta anche il movimento giusto. L'elenco dei
  file **non** è chiuso.
* **Codici d'errore nuovi** (giri 2-5): ognuno con la sua chiave i18n, elencati nella richiesta del giro che li crea.

### 10.1 La richiesta al team BE/FE — R-1 e R-3 (2026-12-13)

> **Da:** sessione DB (`dev/db-tid`). **A:** team BE/FE (`dev/backend-tid`). **Quando:** subito, in un passaggio solo.
> **Si risponde:** nel §10.2 di questo brief. **Non si cambia codice:** è un censimento. Le modifiche arrivano dopo,
> con la richiesta di ciascun giro.

**Perché.** Tid ha deciso il 2026-12-13 (§8.1 … §8.3) tre cose che cambiano il modo in cui il backend parla con lo
schema `pagamenti`:

* **Q1 (a), una scrittura = un verbo.** Le 12 tabelle del dominio diventano in sola lettura per l'applicazione. Ogni
  scrittura passa da una funzione DB (`SECURITY DEFINER`) che chiede il permesso nella prima riga. È il modello di
  `magazzino` e `acquisti` (guida permessi §7.4). Un `INSERT`, `UPDATE` o `DELETE` del backend su queste tabelle
  smetterà di funzionare;
* **Q8 (d), una riga registrata non si modifica mai.** La correzione è per riga e porta due movimenti: lo storno e
  quello giusto. Anche le righe `SOSPESA` si registrano, come incasso da attribuire, e si attribuiscono dopo con lo
  stesso gesto. La registrazione tardiva (`fn_posta_riga_tardiva`) si ritira. Le `SCARTATA` restano fuori dalla
  registrazione, ma vengono segnalate;
* **Q8 (d1).** Un movimento da attribuire **non ha fattura né cliente**: `vendite_movimenti.fattura_id` e
  `billing_account_id` non saranno più sempre valorizzati.

Per disegnare i verbi del giro 1 e il movimento in sospeso del giro 2, la sessione DB deve sapere che cosa il backend
fa oggi. La sessione DB non legge `backend/` né `frontend/`: il censimento lo può fare solo il team BE/FE.

**R-1 — chi scrive direttamente nelle tabelle di `pagamenti`.**

Le tabelle sono queste 12, elenco **chiuso** (catalogo, 2026-12-13): `vendite_contabili`,
`vendite_contabili_righe`, `vendite_contabili_lotti`, `vendite_movimenti`, `sistemazioni`, `centri_riscossione`,
`enti_incasso`, `sepa_mandati`, `vendite_contabili_stati`, `vendite_contabili_righe_stati`,
`transizioni_stati_contabile`, `transizioni_stati_contabile_riga`.

Si censisce ogni `INSERT`, `UPDATE` o `DELETE` su una di queste tabelle che **non** passa da una funzione DB: ORM
Django, SQL scritto nel codice, fixture e command compresi. I file noti dai brief di settembre sono
`pagamenti_service` e `pagamenti_repository` (creazione delle righe, righe da rate, `run_fan_out`). L'elenco dei file
**non** è chiuso: si cerca in tutto `backend/`, anche fuori dall'app `pagamenti` (per esempio `vendite`, il pannello
di configurazione, i test che costruiscono i dati).

Per ogni scrittura serve una riga:

| Tabella | Operazione e colonne | File e funzione | Gesto dell'utente o processo che la provoca | Note |
| --- | --- | --- | --- | --- |

Le scritture dei test vanno in un elenco a parte: dicono quali fixture dovranno passare dai verbi o nascere come
proprietario.

**R-3 — chi conta su fattura e cliente sempre presenti nel movimento.**

Si censisce ogni lettura di `pagamenti.vendite_movimenti.fattura_id` o `billing_account_id`, diretta o attraverso una
vista o una funzione che li restituisce, che **conta su un valore sempre presente**: un join interno, un
raggruppamento, un'etichetta a video, un calcolo per cliente, un export. La domanda non è «chi legge la colonna», è
«chi si rompe o sbaglia se la trova vuota». Anche qui l'elenco dei file **non** è chiuso.

Per ogni lettore serve una riga:

| File e funzione | Che cosa legge | Che cosa succede con un movimento senza fattura né cliente | Va adeguato? |
| --- | --- | --- | --- |

«Non va adeguato» si scrive col motivo. Senza motivo è un lettore non censito (AGENTS.md, §«Una garanzia ritirata si
censisce in tutti i lettori»).

**Insieme a R-3, i due gesti che cambiano.** Per ognuno: endpoint, service, schermata e test che lo toccano.

* **«Abbina e registra»**, cioè la registrazione tardiva: si ritira. La riga sospesa si attribuirà con una distinta
  nuova che porta storno e addebito;
* **la correzione guidata** (`fn_crea_distinta_correzione`): diventa per riga e porta anche il movimento giusto.

**Se è ancora aperta, R-2 nello stesso passaggio.** Si verificano le otto frasi applicative della guida (sopra).
La frase 6 («Abbina e registra è la tardiva») cambierà al giro 2: si verifica com'è oggi.

### 10.2 La risposta del team BE/FE (2026-12-13)

> **Da:** team BE/FE (`dev/backend-tid`), 2026-12-13. **A:** sessione DB, per il disegno del giro 1.
> **Come:** ricerca in tutto `backend/` e `frontend/`, test compresi, delle scritture e delle letture per nome di
> tabella (`INSERT`/`UPDATE`/`DELETE`, ORM, helper dinamici), più il codice del repository, dei service e delle view
> letto gesto per gesto. Nessun codice cambiato, salvo una frase della guida (R-2, frase 8) e due commenti del
> frontend (R-2, frase 7).

**R-1 — le scritture dirette.** Il backend scrive direttamente **4 tabelle su 12**, tutte da
`backend/apps/pagamenti/db/pagamenti_repository.py`:

| Tabella | Operazione e colonne | File e funzione | Gesto dell'utente o processo che la provoca | Note |
| --- | --- | --- | --- | --- |
| `vendite_contabili` | nascita con `fn_get_or_create_vendite_contabile`, poi `UPDATE importo_dichiarato` | `pagamenti_service.crea_distinta` → `get_or_create_distinta`, `update_distinta` · `ApiDistinteList` POST | «Apri distinta» | **Due scritture** in un `transaction.atomic()`: il verbo deve prendere il dichiarato come parametro. Origine `MANUALE`, stato `BOZZA` dal service |
| `vendite_contabili` | `UPDATE` di `data_contabile`, `data_registrazione`, `ente_incasso_id`, `importo_dichiarato`, `meta` | `aggiorna_distinta` → `update_distinta` · `ApiDistintaDetail` PATCH | Compilazione della testata | La whitelist è `_COLONNE_DISTINTA_AGGIORNABILI`. Con Q9 (a) va riletto il senso di `data_registrazione`; il canale tocca Q4 |
| `vendite_contabili` | `UPDATE stato_id` verso `VALIDATA`, `BOZZA`, `ANNULLATA` | `cambia_stato_distinta` → `set_stato_distinta` · `ApiDistintaStato` | Valida, riapri, annulla | `CHIUSA` è già esclusa dagli stati richiedibili: coerente con Q10 (a). Le transizioni le giudicano i guard del DB |
| `vendite_contabili_righe` | `INSERT` con i fatti, la destinazione (fattura, cliente, rata, forzatura) e lo stato | `crea_riga` → `create_riga` (`_RIGA_INSERT`) · `ApiDistintaRighe` POST | Nuovo incasso | Lo stato lo sceglie il service: `ABBINATA` con fattura, altrimenti `DA_ABBINARE`. Il cliente, se manca, il service lo ricava dalla fattura (Q12) |
| `vendite_contabili_righe` | `INSERT` ripetuto, un savepoint per riga (`run_fan_out`) | `crea_righe_da_rate` → `create_riga` · `ApiDistintaRigheDaRate` | Righe create dalle rate scelte nel picker | Va bene con un verbo per riga, purché il rifiuto sollevi: il savepoint annulla la sola riga |
| `vendite_contabili_righe` | `UPDATE` di 12 colonne: i fatti, la destinazione, `forzata`, `motivo_forzatura`, `motivo_sospeso`, `meta` | `aggiorna_riga` → `update_riga` · `ApiRigaDetail` PATCH | Modifica della riga | La whitelist è `_COLONNE_RIGA_AGGIORNABILI`. Comprende fattura, cliente e rata, che Q11 (a) congela sulla `POSTATA` |
| `vendite_contabili_righe` | `UPDATE motivo_sospeso`, poi `UPDATE stato_id` | `cambia_stato_riga` → `update_riga`, `set_stato_riga` · `ApiRigaStato` | Sospendi, scarta, riprendi, riporta da abbinare | **Due scritture** quando si sospende: diventano un verbo solo |
| `vendite_contabili_righe` | un `UPDATE` di fattura, cliente, rata, `forzata`, `motivo_forzatura`, stato | `abbina_riga` → `abbina_riga` · `ApiRigaAbbina` | Abbina, con il secondo tempo della forzatura | È già un gesto solo, cioè la forma del verbo |
| `vendite_contabili_righe` | `UPDATE attivo = false` | `elimina_riga` → `disattiva_riga` · `ApiRigaDetail` DELETE | Elimina (cestino) | Nessun `DELETE` fisico |
| `sistemazioni` | `INSERT` di destinazione, importo, fattura d'origine e di destinazione, cliente, emittente, motivo, `meta` | `sistemazioni_service.crea_sistemazione` → `create_sistemazione` · `ApiSistemazioni` POST | Nuovo atto di sistemazione | ⚠️ Vedi la segnalazione 1 qui sotto |
| `enti_incasso` | `INSERT` (`execute_dynamic_insert`) e `UPDATE` di 11 colonne, `attivo` compreso | `enti_incasso_service.crea_ente_incasso`, `aggiorna_ente_incasso` · `ApiEntiIncasso`, `ApiEnteIncassoDetail` | Gestione dei canali | Giro 5 |

Le scritture che passano già da una funzione DB sono:

* `fn_posta_contabile`, `fn_posta_riga_tardiva`, `fn_crea_distinta_correzione` per la registrazione, la tardiva e la
  correzione: chiedono tutte e tre `registra_distinta` all'endpoint;
* `fn_conferma_sistemazione` e `fn_annulla_sistemazione`, i cui endpoint chiedono la sola area.

**Nessuna scrittura diretta** su `vendite_movimenti`, `vendite_contabili_lotti`, `sepa_mandati`, sulle due matrici e
sui due cataloghi. Centri e cataloghi si scrivono dal pannello attraverso `config.fn_pannello_scrivi`, che è
DEFINER: togliere il DML all'app non lo ferma, e Q2 ne cambia la regola. Nessun command né fixture fuori dai test.

**Le scritture dei test**, cioè le fixture che dovranno passare dai verbi o nascere come proprietario. Tutte in
`backend/apps/pagamenti/tests/db/`:

* `test_validata_e_tardiva_db.py`: `INSERT` di righe; `UPDATE vendite_contabili SET origine = 'GENERATA'` (S-B4);
* `test_rate_lista_db.py`: `INSERT` di righe; `UPDATE vendite_contabili` dello stato;
* `test_riga_elimina_e_transizioni_db.py`: `INSERT` di testate e righe; `UPDATE vendite_contabili`.

**R-3 — i lettori di fattura e cliente del movimento.** Nel backend e nel frontend **nessun lettore diretto** di
`pagamenti.vendite_movimenti`: l'unica menzione è un commento in `frontend/src/core/composables/useScadenzeSintesi.js`.
Ogni lettura passa da oggetti DB, quindi il censimento è tutto della sessione DB:

| File e funzione | Che cosa legge | Che cosa succede con un movimento senza fattura né cliente | Va adeguato? |
| --- | --- | --- | --- |
| `pagamenti_repository` (saldi, rate, picker, scadenzario) | `fn_get_saldi_rate`, `fn_get_saldo_fattura`, `fn_get_saldo_rata` | Dipende dal corpo delle funzioni: il backend riceve numeri per fattura o per rata, e un movimento senza fattura non entra in nessuna chiave | No, lato BE: il backend non legge le due colonne. Le funzioni vanno censite dal DB |
| `pagamenti_repository.list_eccedenze`, `list_rate_fuori_capienza` | `vw_eccedenze_da_sistemare`, `vw_rate_fuori_capienza` | Come sopra | No, lato BE: stesso motivo |
| `pagamenti_repository.list_rate_paginata` | `vendite.vw_fatture_scadenze_lista` più `fn_get_saldi_rate` | Come sopra | No, lato BE: stesso motivo |

All'elenco dei lettori DB del §8.3 mancano `fn_get_saldo_rata` e `fn_get_saldo_fattura_contabili`, e va
verificata `vendite.vw_fatture_scadenze_lista`. Il movimento in sospeso porta invece **una lettura nuova**:
l'elenco degli incassi da attribuire e quello delle scartate. Non c'è niente da adeguare, c'è da costruire, con
la richiesta del giro 2.

**I due gesti che cambiano.**

* **«Abbina e registra»** (la tardiva):
  * endpoint `ApiRigaRegistra` (`POST righe/<id>/registra/`), service `registra_riga_tardiva`, repository
    `posta_riga_tardiva`;
  * a video `CodaRigheSearchTable.vue`, `DistintaDrawer.vue`, `useAzioniRigaContabile.js`, `vocabolari.js`, e il
    testo di `ValidaDistintaDialog.vue` («le sospese hanno un futuro: la tardiva»);
  * test in `test_validata_e_tardiva_db.py`.
* **La correzione guidata**:
  * endpoint `ApiDistintaCorreggi` (`POST distinte/<id>/correggi/`), service `correggi_distinta`, repository
    `crea_distinta_correzione`;
  * a video `CorreggiDistintaDialog.vue`.

**R-2 — le otto frasi della guida.**

| # | Frase | Esito |
| --- | --- | --- |
| 1 | La riga manuale nasce abbinata; con «non riesco ad associarlo» nasce `DA_ABBINARE`; senza fattura e senza quella dichiarazione il salvataggio è spento | ✅ vera (`crea_riga`; `DistintaRigaForm.vue`, `canSave`) |
| 2 | Il cestino si spegne con la regola del DB | ✅ vera: `elimina_blocco_*` dalla check, chiamata sulla testata (`_su_distinta`) |
| 3 | «Valida» è spento col motivo di `fn_check_contabile_validabile` | ✅ vera (`can_validare`, `validazione_blocco_*`) |
| 4 | Il picker delle rate mostra i numeri del nucleo | ✅ vera (`GET rate/` → `fn_get_saldi_rate`) |
| 5 | L'endpoint della registrazione chiede `registra_distinta` | ✅ vera; lo chiedono anche la correzione e la tardiva |
| 6 | «Riprendi» porta una scartata a sospesa; «Abbina e registra» è la tardiva | ✅ vera oggi; cambia al giro 2 |
| 7 | La «prossima rata» si calcola nel frontend | ✅ vera (`useScadenzeSintesi`), ma è la prossima **per data**. Il commento in testa al composable diceva il falso («non esiste una FK incasso → scadenza», «il residuo si conosce solo per fattura»), e così il suo rimando in `FatturaDrawer.vue`: **corretti** il 2026-12-13 |
| 8 | Lo scadenzario si costruisce su `vw_saldi_rate` più `vw_fatture_scadenze_lista` | ❌ falsa: legge `vw_fatture_scadenze_lista` e chiede al nucleo `fn_get_saldi_rate` i saldi delle sole rate che filtra. **Corretta nella guida** (§«I saldi», 2026-12-13) |

**Le segnalazioni per il disegno del giro 1.**

1. **Al giro 1 manca un verbo.** Il §12.3 mette `sistemazioni` in sola lettura già al giro 1, ma porta solo i verbi
   di registrazione, conferma e correzione. Il backend crea l'atto con un `INSERT` diretto: senza un verbo «crea
   sistemazione» nello stesso giro, il gesto si rompe.
2. **Chi scrive attraverso le funzioni INVOKER.** R-1 vede le scritture del backend, non quelle delle funzioni DB che
   girano coi privilegi di chi le chiama. Secondo la doc auto-generata:
   * `fn_get_or_create_vendite_contabile` (INVOKER) scrive testata e **legami coi lotti**;
   * `vendite.fn_sync_contabili_fondo_fattura` (INVOKER) scrive le righe e chiama la nascita della distinta del fondo.
     La chiama `fn_ricalcola_totali_fattura`, cioè la pipeline di fatturazione.

   Se il giro 1 mette in sola lettura i legami coi lotti senza rendere DEFINER (o primitive) queste due nello stesso
   giro, si ferma la pipeline dei fondi, anche per il ruolo batch. Il censimento delle scritture va completato per
   ruolo che scrive, non per file.
3. **I gesti a due scritture** (la nascita col dichiarato, la sospensione col motivo) diventano un verbo solo con un
   parametro in più; `run_fan_out` resta compatibile.
4. **Q12 (a).** Oggi backend e frontend mandano `billing_account_id` alla nascita e all'abbinamento, e il backend lo
   ricava dalla fattura quando manca. Il verbo del giro 3 lo deve ricavare lui, o rifiutare un cliente diverso: è
   una ricaduta BE/FE del giro 3.
5. **Q13 (a).** `righe_attese` e `totale_atteso` sono facoltativi nella view (`ApiDistintaRegistra`) e in
   `frontend/src/pagamenti/api/pagamenti.js`. Il giro 2 li rende obbligatori: va nella richiesta di quel giro.
6. **S-B16, l'azione della correzione.** L'endpoint chiede già `registra_distinta`. Se il verbo chiede la stessa
   azione, DB e backend coincidono senza un'azione nuova da seminare.
7. **S-D4, il livello della conferma.** Gli endpoint di conferma e annullo delle sistemazioni chiedono la sola area,
   mentre il DB chiede all'annullo il livello `TUTTO`. Il livello che il giro 1 dà alla conferma si riporta sui due
   endpoint nella richiesta del giro.

**Che cosa ne segue.** Delle tabelle che il giro 1 mette in sola lettura, il backend scrive solo `sistemazioni`
(segnalazione 1). Il giro 2 non ha lettori applicativi da adeguare. Nessuna risposta del BE ferma il disegno del
giro 1.

### 10.3 La risposta riletta dalla sessione DB (2026-12-13)

Riletta sul catalogo di dbdev (corpi in `pg_proc`, `pg_depend`, GRANT, matrice delle righe), come `zeroerp_app`.

**Regge.** Il BE scrive 4 tabelle su 12; `config.fn_pannello_scrivi` è DEFINER, quindi la sola lettura del giro 1
chiude il DML diretto sui cataloghi (S-A2) ma **non** il pannello: S-A1 resta aperta fino al giro 5 (Q2). La
segnalazione 1 (il verbo che crea la sistemazione) è giusta; il verbo ricava emittente e cliente dalla fattura
d'origine, non li riceve (la stessa regola di Q12). La segnalazione 2 è giusta e si restringe: fra le funzioni che
scrivono le 12 tabelle, il solo `INSERT` in `vendite_contabili_lotti` è di `fn_get_or_create_vendite_contabile`, con
`p_lotto_id`, e glielo passa solo `vendite.fn_sync_contabili_fondo_fattura`. `fn_conferma_sistemazione` scrive la
sua distinta da sé (nomina `get_or_create` solo in un commento).

**Da correggere nella risposta.**

* «Anche per il ruolo batch»: `zeroerp_job` oggi non ha DML su nessuna delle 12 tabelle, solo `zeroerp_app` ce l'ha.
  La pipeline dei fondi gira come app; se un job raggiunge `fn_ricalcola_totali_fattura` fallisce già oggi. Si
  verifica nel disegno del giro 1, non è un effetto suo.
* I lettori diretti di `vendite_movimenti` (corpi e `pg_depend`) sono esattamente quelli del §8.3.
  `fn_get_saldo_rata` e `fn_get_saldo_fattura_contabili` non lo leggono, `vendite.vw_fatture_scadenze_lista` non ne
  dipende: entrano nel censimento del giro 2 come lettori indiretti, con l'esito «segue il nucleo».
* «Il giro 2 non ha lettori applicativi da adeguare» vale per R-3; di **gesti** da adeguare ne ha molti (la
  tardiva ritirata, la correzione, Q13, il testo di `ValidaDistintaDialog`, l'esito della registrazione che conta
  sospese e scartate).

**Il BE ritira ciò che passa al DB** (Tid, 2026-12-13: nessun duplicato fra i livelli). Oggi il service decide lo
stato di nascita della riga (`ABBINATA`/`DA_ABBINARE`), ricava il cliente dalla fattura, tiene «motivo solo con
forzatura» (S-C3). Con Q6, Q12 e S-C3 la regola sta nel DB: la richiesta dei giri 2-3 chiede di **toglierle** dal
service, non solo di adeguare la chiamata. Lo stesso per `meta`, oggi nella whitelist del PATCH di testata e riga
(sovrascrive `meta.sistemazione_id`, una delle due strade dall'atto alla sua distinta): il verbo non riceve `meta`
intero.

**Il giro 1 si restringe** (Tid, 2026-12-13: «il percorso migliore»), perché non scriva due volte ciò che il giro 2
riscrive:

* `fn_crea_distinta_correzione` (S-B16) passa al **giro 2**, dove Q8 (d) la riscrive per riga: scrive testata e
  righe, che al giro 1 restano aperte, quindi non serve DEFINER prima;
* la sola lettura di `vendite_contabili_lotti` passa al **giro 2**, col verbo della testata: il legame nasce con
  lei, e `fn_get_or_create_vendite_contabile` non diventa DEFINER due volte;
* `fn_posta_contabile` resta al giro 1 (i movimenti diventano in sola lettura), con la sola porta: DEFINER, guard,
  perimetro; il corpo lo riscrive il giro 2;
* entrano nella sola lettura del giro 1 anche `sepa_mandati` e `centri_riscossione`: nessuno li scrive
  direttamente (§10.2), i centri passano dal pannello. `enti_incasso` resta al giro 5: il BE lo scrive.

**Da censire nel disegno del giro 1, lato DB.** 13 file pgTAP scrivono direttamente le tabelle che il giro 1 chiude
(fra gli altri `test-sistemazioni-giro-completo`, `test-sistemazione-annullo-riporto`,
`test-vendite-movimenti-contabile-riga`, `test-fondo-fattura-eseguito`, `test-centri-riscossione-vincoli-ruolo`):
si rompono quelli che scrivono come `zeroerp_app` e non come proprietario. Le tre fixture Django del §10.2 toccano
testata e righe: arrivano ai giri 2-3.

**Q20 — «Riprendi» sotto una `CHIUSA`** ✅ decisa da Tid, 2026-12-13: **(a)**. Oggi sotto una `CHIUSA` si sospende, si scarta e
si riprende (`SCARTATA → SOSPESA`): nessuna delle tre ha un movimento. Con Q8 (d) la `SOSPESA` registrata ha il suo
movimento in sospeso e la `SCARTATA` no, quindi cambiare idea sposta denaro: una scartata che si scopre nostra chiede
un incasso nuovo; una sospesa registrata che si scopre non nostra chiede lo storno; una sospesa attribuita chiede
storno più addebito (§8.3). Un cambio di stato sul posto lascia un movimento mancante o di troppo. Manca anche lo
stato di una sospesa **registrata**.

* (a) sotto una `CHIUSA` nessuna riga si tocca, in nessuno stato; ogni ripensamento è una distinta nuova che
  richiama la riga originale, con un movimento (incasso), uno storno, o storno più addebito. È il gesto della
  correzione per riga;
* (b) «Riprendi» resta un cambio di stato e il DB crea o storna il movimento in quel momento: è la tardiva ritirata
  da Q8 (d), sotto un altro nome;
* (c) sotto una `CHIUSA` non si riprende niente, si inserisce un incasso nuovo altrove: perde il legame con la riga e
  lascia la scartata aperta nell'elenco per sempre.

Raccomandazione: **(a)**. Un gesto per tre casi, nessun movimento nasce o sparisce da un cambio di stato; estende Q11
(a) da «la `POSTATA` non si modifica» a «nessuna riga sotto una `CHIUSA` si modifica». L'elenco delle scartate (§8.3)
si chiude quando la riga è ripresa da una distinta nuova o segnata come gestita (restituita, spiegata): la forma al
giro 2. Non ferma il giro 1.

**Che cosa cambia con (a), al giro 2.** Cambia il comportamento scritto in
`trgfn_vendite_contabili_righe_guard_distinta_finale` (oggi sotto una `CHIUSA` «sospendere, scartare, riprendere o
correggere il motivo resta possibile»): sotto una `CHIUSA` ogni `UPDATE` di riga si rifiuta, come sotto
un'`ANNULLATA`, salvo ciò che scrive il verbo. È Q11 (a) estesa a ogni stato; la sua sezione «Garanzie ritirate» non
serve, perché la regola stringe. Cambiano con lei la guida `gestione-dei-pagamenti` (§«Dopo la registrazione»), la
frase 6 di R-2 (anche «Riprendi», non solo la tardiva) e, al team BE/FE, i gesti sospendi, scarta e riprendi su una
riga di una distinta chiusa: vanno nella richiesta del giro 2, coi due gesti del §10.2.

## 11. Alla chiusura

* La suite pgTAP intera, una volta (AGENTS.md, «I test si lanciano sul blocco di attività»).
* I residui in un brief nuovo in `work-in-progress/`, con un rimando breve nel registro.
* Il [brief del cantiere incassi](brief-incassi-riconciliazione-rate-promemoria.md): le decisioni che questo brief
  completa o revoca (D14-c, R-16.1, la Q-A/γ del nucleo; revocate da Q8 (d): C-4, D20-b, D3-a; da Q12 (a): una parte di D12-d) si marcano là con il rimando. La domanda
  D8 di §4-bis è stantia: la nota di credito ha una rata dal 2026-09-17, i rimborsi esistono dal 2026-08-22. La
  chiude Tid.
* `.codex/PROJECT_CONTEXT.md`: la voce del cantiere si toglie.

## 12. Rilettura critica del brief (2026-12-12)

Riletto da una sessione DB dopo il giro 0, sul repo (commit `654ebda46`) e sul catalogo di dbdev letto come
`zeroerp_app`. Le correzioni di fatto sono già applicate nelle sezioni indicate; le proposte aspettano Tid.

### 12.1 Fatti corretti

* Testata: il giro 0 non era «da committare» (commit `654ebda46`); R-1 aspettava il passo 2 invece di Q1.
* §1, §2, §3, §5 marcati come fotografia di prima del giro 0.
* §2: le pagine fuori schema senza «Ultimo aggiornamento» erano 8 su 9, non 7.
* §0: l'area D del giro 0 ha toccato 12 pagine, non 11 (`trgfn_sistemazioni_guard_transizione`).
* S-A8 e S-C5 riverificate (✔︎): `centro_riscossione_id` è nullable; `guard_rata` non prende lucchetti.
* S-B16 aggiunta: `fn_crea_distinta_correzione` è INVOKER, eseguibile dall'app, senza permesso.
* S-A13 e Q7: «nessuno scrittore» vale per le funzioni, non per il modello (l'app ha DML su `sepa_mandati`).
  Il rinvio dei controlli al cantiere SDD ora dipende da Q1.
* Q12 (a) revoca una parte di D12-d; Q8 (b) cambia anche l'indice delle correzioni e la chiave di S-B1; Q10 (a)
  presuppone Q1 (a) o (b). Scritto nelle righe del §8.

### 12.2 Q1 (a) sposta il perimetro dalla RLS al verbo

Catalogo del 2026-12-12: le 12 tabelle sono di `zeroerp_owner`, nessuna ha `FORCE ROW LEVEL SECURITY`, e
`zeroerp_owner` non ha `BYPASSRLS` ma, come proprietario, alla RLS non è soggetto. Un verbo DEFINER, e ogni trigger
che scatta sotto di lui, legge e scrive **senza policy**. È il modello della guida permessi §7.4 («il perimetro che la
RLS non applica più lo rimette il verbo o il guard di ambito»), già seguito da `fn_posta_riga_tardiva` e
`fn_annulla_sistemazione`. Conseguenze per questo brief:

* ogni verbo del giro 1 rimette il perimetro sull'oggetto padre (`fn_check_user_emittente_scope`), come i due che
  esistono. È una garanzia spostata, e va nella sezione «Garanzie ritirate» del giro 1;
* tre segnalazioni cambiano natura sotto un verbo DEFINER e vanno rilette nel disegno del giro 1, prima di entrare
  nei giri 2-3: **S-C9** (l'`UPDATE` del fondo che sotto RLS scrive zero righe: dentro il verbo le scrive tutte),
  **S-C4** (la riga mista che il nucleo perde sotto RLS: dentro il verbo la vede), **S-B9** (il lotto di un'altra
  azienda: dentro il verbo nessuna policy lo nasconde, il guard è l'unico presidio);
* **S-D11** non cambia: i saldi restano letture INVOKER dell'app, e lì la RLS vale.

### 12.3 L'ordine dei giri — deciso da Tid il 2026-12-13

Nel §9 il giro 1 mette testata e righe sui verbi **prima** di Q6, Q8, Q10, Q11, Q13, che decidono che cosa quei
verbi fanno (stato di nascita, tardiva, chiusura, riga finale, dichiarazione). I verbi si scriverebbero due volte.

| Giro | Contenuto |
| --- | --- |
| 1 | Solo la prima metà: sola lettura di fatti e vocabolario (movimenti, matrici, cataloghi, sistemazioni, legami coi lotti); verbi della registrazione, della conferma e della correzione (S-B16); S-A2, S-B6, S-B12, S-B13, S-B14, S-D3, S-D4. ⚠️ La risposta del BE (§10.2, 2026-12-13) aggiunge il verbo che crea la sistemazione e le due funzioni INVOKER che scrivono testata, righe e legami (`fn_get_or_create_vendite_contabile`, `vendite.fn_sync_contabili_fondo_fattura`). ⚠️ Ristretto il 2026-12-13 (§10.3): la correzione (S-B16) e i legami coi lotti passano al giro 2; entrano `sepa_mandati` e `centri_riscossione`; `fn_posta_contabile` ha la sola porta |
| 2 | La distinta, con il **verbo della testata** scritto qui, sulle risposte a Q6, Q8, Q9, Q10, Q13; dal §10.3 anche la correzione per riga (S-B16), la sola lettura dei legami coi lotti e Q20 |
| 3 | Le righe, con il **verbo delle righe** scritto qui, sulle risposte a Q11 e Q12 |
| 4 | Saldi e sistemazioni, invariato |
| 5 | Le anagrafiche: indipendenti da Q1 salvo S-A2 (già nel giro 1), si possono fare **prima** o in parallelo ai giri 2-4 |
| 6 | I metadati, invariato |

R-1 si chiede subito (§10): serve alla sessione DB per disegnare il giro 1. Il giro 2 porta anche Q8 (d) (§8.3) e
aspetta R-3; il giro 4 porta la policy `CLIENTE` dei movimenti di Q17, che si scrive qui e non nel brief dell'area
clienti (Tid, 2026-12-13).

## 13. Il giro 1 — la porta: disegno e costruzione (2026-12-14) ✅

Via di Tid il 2026-12-14 («iniziamo lo sviluppo»). Il contenuto è il §12.3 ristretto dal §10.3. Guide coinvolte
(`guide_coinvolte.py` sugli oggetti del giro): `gestione-dei-pagamenti` (guida indietro: §«Chi vede che cosa, e chi
scrive» dichiara il dominio «a metà» coi due verbi di oggi, si aggiorna in questo giro), `gestione-conti-bancari` e
`uso-di-obsoleto` (coerenti: il mandato e il suo ritiro non cambiano, cambia solo chi lo può scrivere). Orfano
`script.fn_scope_ef_whitelist_via_contabile`, che questo giro ritira (S-B13).

### 13.1 Che cosa fa

* **Sola lettura per l'app** (`v_tabelle_sola_lettura_app`): `vendite_movimenti`, `sistemazioni`,
  `transizioni_stati_contabile`, `transizioni_stati_contabile_riga`, `vendite_contabili_stati`,
  `vendite_contabili_righe_stati`, `centri_riscossione`, `sepa_mandati`. Scrittori che restano, tutti del
  proprietario: i verbi qui sotto, `fn_posta_riga_tardiva` e `fn_annulla_sistemazione` (già DEFINER),
  `config.fn_pannello_scrivi` (centri e cataloghi, fino a Q2 al giro 5), il seed (matrici, cataloghi), e le due
  fixture DEFINER dei pgTAP (§13.3). ⚠️ I pgTAP girano come **app** (runner di default), non come proprietario:
  dodici file scrivevano direttamente le tabelle chiuse e sono stati adeguati.
* **Senza `DELETE`** (`v_tabelle_senza_delete`): `vendite_contabili` (S-B12). Il BE non cancella testate (§10.2).
* **`fn_posta_contabile` diventa verbo** (S-B6): DEFINER, `fn_guard_azione(utente, 'registra_distinta')` in prima
  riga (la stessa azione dell'endpoint e della tardiva), le GUC delle porte spente all'ingresso, il perimetro sulla
  distinta dopo il lucchetto con la risposta di «non trovata» (`E_CONTABILE_NON_TROVATA`, no-leak). Il corpo
  resta: lo riscrive il giro 2 (Q8 (d), Q9, Q10, Q13).
* **`fn_conferma_sistemazione` diventa verbo** (S-D4): DEFINER, `fn_guard_livello_area(utente, 'pagamenti',
  'TUTTO')`, lo stesso della gemella `fn_annulla_sistemazione`; GUC spente; perimetro sull'atto
  (`E_SISTEMAZIONE_NON_TROVATA`, la risposta di oggi). Il controllo dell'eccedenza resta: lo corregge il giro 4
  (S-D1, S-D2).
* **`fn_crea_sistemazione`, verbo nuovo** (segnalazione 1 del §10.2): DEFINER, stesso guard d'area; riceve fattura
  d'origine, destinazione, importo, fattura di destinazione e motivo. Emittente e cliente li **ricava** dalla
  fattura d'origine (`script.fn_get_fattura_intestazione`), non li riceve: è la regola che `guard_dati` già
  pretende. Niente `meta`. La fattura d'origine fuori perimetro risponde come inesistente
  (`E_FATTURA_NON_TROVATA`). Nasce `BOZZA`; il resto lo dicono i guard della tabella.
* **S-B13**: `script.fn_scope_ef_whitelist_via_contabile` si ritira (nessun chiamante in `pg_depend`, nei corpi,
  nelle policy; solo un commento in un pgTAP).

**Restano fuori, e perché.** S-B14 (l'`EXECUTE` dei building block interni): `fn_get_emittente_distinta` e
`fn_get_contabile_stato_origine` le chiamano trigger e funzioni INVOKER che girano come app, e
`vendite.fn_sync_contabili_fondo_fattura` la chiama `fn_ricalcola_totali_fattura`, INVOKER: revocarle oggi rompe
quei chiamanti. Si revocano al giro in cui il chiamante diventa verbo (giro 2 per la testata, giro 3 per le righe).
S-B16 e i legami coi lotti: giro 2 (§10.3). S-A2 è chiusa per il DML diretto; il pannello resta aperto fino a Q2.

### 13.2 Garanzie spostate

Il perimetro dell'emittente su registrazione e conferma lo tenevano le policy, perché le due funzioni giravano come
app. Da DEFINER lo tiene il verbo (§12.2). I lettori che cambiano risposta sotto il proprietario, dentro i due verbi:

| Lettore | Sotto l'app | Sotto il verbo | Esito |
| --- | --- | --- | --- |
| La lettura della distinta e delle sue righe (`fn_posta_contabile`) | la policy della testata | tutte | il perimetro sulla distinta lo rimette il verbo; le righe seguono la distinta (la policy delle righe ha la distinta come prima strada) |
| `trgfn_vendite_contabili_righe_marca_fondo_eseguito` (S-C9) | l'`UPDATE` del fondo fuori perimetro scrive zero righe | le scrive tutte | **migliora**: il caso silenzioso sparisce dentro il verbo. S-C9 resta per la strada INVOKER fino al giro 3 |
| `fn_get_saldo_fattura` dentro la conferma (S-C4) | perde la riga mista | la vede | **migliora**: l'eccedenza è misurata sul denaro vero |
| `trgfn_vendite_movimenti_sync_contabile_from_riga` | legge la riga sotto policy | la legge comunque | non ne dipende: la riga è già nel perimetro della distinta |
| `script.trgfn_guard_emittente_scope` su righe, movimenti, sistemazioni | GUC dell'utente | GUC dell'utente | non ne dipende: resta la rete sotto il verbo |
| La lettura dell'atto e delle fatture (`fn_conferma_sistemazione`) | la policy di `sistemazioni` e di `fatture` | tutte | il perimetro sull'atto lo rimette il verbo; le fatture sono quelle dell'atto, che `guard_dati` ha già legato al suo emittente |
| Il canale del rimborso (`p_ente_incasso_id`) | la policy dei canali | tutti | non ne dipende: `trgfn_vendite_contabili_emittente` rifiuta un canale incoerente con l'emittente dell'atto |

**Porte «GUC + proprietario».** Dentro un DEFINER `current_user` è il proprietario, quindi una GUC accesa dal
chiamante aprirebbe la porta. La registrazione e la conferma spengono all'ingresso `app.registrazione_tardiva_riga_id`,
`zeroerp.allow_contabile_riga_delete_override`, `zeroerp.maintenance_reset_lotto_draft`, come `fn_annulla_sistemazione`.
`fn_crea_sistemazione` non le spegne: scrive solo `sistemazioni`, e nessun trigger di quella tabella legge una GUC
di porta (censito dal catalogo in `/verifica-db`, 2026-12-14). Se un giro le darà un trigger con porta, il verbo
spegnerà la GUC nello stesso giro.

### 13.3 Le sedi e i presidi

* `20_code/pagamenti`: i tre verbi; `20_code/script`: il ritiro di S-B13.
* Postura, le tre sedi di linee-guida-sql §11.8: un forward `90_end`, il loop `90_end/ci_apply/20260205-41`, il blocco
  in `scripts/sql/provision_zeroerp.sql`; presidio `db/pgtap/pagamenti/test-porta-pagamenti-postura-v1.sql`
  (catalogo e comportamento come app).
* pgTAP dei verbi: il rifiuto senza permesso e fuori perimetro, per codice, in `test-porta-pagamenti-verbi-v1.sql`;
  nello stesso file (12, 13, aggiunti da `/verifica-db` il 2026-12-14) le tre GUC di porta accese dal chiamante
  davanti a una registrazione e a una conferma **riuscite** sono spente dopo. Provato per mutazione sullo scratch:
  senza le righe `set_config` i due casi sono rossi.
* I pgTAP che chiamano la registrazione con un operatore costruito ricevono l'azione `registra_distinta`
  (`dbops.fn_pgtap_concedi_azione`): `vendite/test-nc-rata-unica-v1`, `pagamenti/test-fn-posta-contabile`,
  `test-fn-get-saldi-rate-v1`, `test-righe-contabili-eliminazione-v1`, `test-abbinamento-rata`,
  `test-fn-get-saldo-fattura-tre-numeri`, `test-fn-crea-distinta-correzione`, `test-porta-registrazione-tardiva-v1`
  (qui l'azione si concede per la fixture e si toglie subito con `dbops.fn_pgtap_nega_azione`, perché il caso 4 è
  «senza permesso»). I due della conferma (`giro-completo`, `annullo-riporto`) avevano già il livello.
* **Due fixture DEFINER** per le righe che nessun verbo crea, sullo stampo di `dbops.fn_pgtap_inserisci_veste`
  (cancello dei dati di sviluppo, elenco chiuso delle tabelle, nessun guard di permesso):
  `20_code/dbops/20261213-02` `dbops.fn_pgtap_scrivi_pagamenti(tabella, dati, dove)` (inserisce o modifica, dalla
  primitiva `script.fn_scrivi_riga_da_jsonb`) e `-03` `dbops.fn_pgtap_cancella_pagamenti(tabella, filtro)`
  (`to_jsonb(riga) @> filtro`, filtro vuoto rifiutato). Il guard di perimetro le giudica come ogni scrittura: dentro
  un DEFINER `trgfn_guard_emittente_scope` continua a chiedere il perimetro della sessione. L'`EXECUTE` all'app lo dà
  il loop come a ogni funzione non riservata.
* **I dodici file che scrivevano le tabelle chiuse**, adeguati: gli atti normali nascono dal verbo
  `fn_crea_sistemazione` (`giro-completo`, `annullo-riporto`); le righe a mano (un movimento, un centro, un catalogo
  di riserva, un mandato, un atto che il guard deve rifiutare) e le pulizie passano dalle fixture
  (`anagrafiche/test-conti-bancari-forma-e-legami-v1`, `test-conto-bancario-ritirato-v1`,
  `test-ruoli-impresa-psp-vettore-gestore-v1`, `pagamenti/test-abbinamento-rata` caso 10,
  `test-centri-riscossione-vincoli-ruolo`, `test-enti-incasso-psp`, `test-fn-get-or-create-vendite-contabile`,
  `test-sistemazione-annullo-riporto`, `test-sistemazioni-giro-completo`, `test-sistemazioni-registro`,
  `test-vendite-movimenti-contabile-riga`, `vendite/test-porta-reset-lotto-e-fondo-v1`). In
  `test-vendite-movimenti-contabile-riga` la riga e il suo movimento passano da una a due istruzioni: una riga nata
  nella stessa istruzione la fixture non la vedrebbe. `vendite/test-fondi-fattura` e `test-fondo-fattura-eseguito`
  girano già da proprietario e non cambiano.

### 13.4 La richiesta al team BE/FE del giro 1

* **R-G1-1** `sistemazioni_service.crea_sistemazione` chiama `pagamenti.fn_crea_sistemazione(p_fattura_origine_id,
  p_destinazione, p_importo, p_fattura_destinazione_id, p_motivo)` al posto dell'`INSERT`; emittente, cliente e
  `meta` non si passano più. Se il service ricava emittente e cliente, quel codice si **ritira** (§10.3).
* **R-G1-2** Gli endpoint di creazione, conferma e annullo delle sistemazioni chiedono il livello `TUTTO` sull'area
  `pagamenti`, lo stesso del DB (segnalazione 7 del §10.2): oggi chiedono la sola area.
* **R-G1-3** Nessun cambio di firma per la registrazione; i codici `E_PERMESSO_NEGATO` e `E_CONTABILE_NON_TROVATA`
  esistono già. Le fixture Django che scrivono direttamente le tabelle del giro (nessuna, §10.2) restano come sono.
* **R-G1-4** Censisci i lettori applicativi che contavano sul DML diretto delle otto tabelle (§13.1): dal §10.2 non
  ce ne sono; si conferma all'arrivo del giro.
* **R-G1-5** `backend/apps/pagamenti/tests/db/test_rate_lista_db.py` chiama `pagamenti.fn_posta_contabile` (righe 147
  e 494) con un operatore costruito senza l'azione: riceve `E_PERMESSO_NEGATO`. Il test concede
  `registra_distinta` prima di registrare, come fa già `test_validata_e_tardiva_db.py`
  (`dbops.fn_pgtap_concedi_azione`). Se un test Django ha bisogno di una riga che nessun verbo crea su una delle otto
  tabelle, usa `dbops.fn_pgtap_scrivi_pagamenti` / `dbops.fn_pgtap_cancella_pagamenti`.
* **Chi cambia per primo:** il DB. Fra l'applicazione del giro e R-G1-1, la creazione di un atto dalla maschera
  riceve 42501 (l'`INSERT` diretto non c'è più): è il costo accettato di «rotture BE ok» in sviluppo.

### 13.5 La prova, e ciò che resta a Tid (2026-12-14)

**Provato sullo scratch** (`scripts/prova_changeset.py`, i sette changeSet in testa, `ROLLBACK`, catalogo identico
prima e dopo), che gira **da proprietario**:

* i 19 pgTAP adeguati e `test-porta-pagamenti-verbi-v1` verdi (13/13 dal 2026-12-14, coi due casi delle GUC);
* `test-porta-pagamenti-postura-v1` rosso solo in 5 … 9, gli scritti diretti, rossi per costruzione da proprietario;
  `vendite/test-porta-reset-lotto-e-fondo-v1` rosso solo in 3, 7, 8, e `test-porta-registrazione-tardiva-v1` solo
  in 6, come dichiarano le loro teste; `dbops/test-definer-senza-public-v1` verde;
* `plpgsql_check` pulito sulle cinque funzioni (tolta la variabile mai letta `v_stato_id` di `fn_posta_contabile`,
  che c'era già); i cancelli di forma, letterali, COMMENT, timestamp, preambolo e testo di catalogo verdi.

**Esito (Tid, 2026-12-14):** applicato; i pgTAP del giro verdi **come app**; `/verifica-db` eseguita in una sessione
nuova (le sue correzioni sono nel giro: i casi 12 e 13 di `test-porta-pagamenti-verbi-v1` sulle GUC di porta, e il
censimento delle porte di `sistemazioni` nel §13.2); doc auto-generata rigenerata. Il giro 1 è chiuso lato DB.

**Era a Tid, fatto:** applicare; lanciare **come app** (`testpgtap.sh`) `pagamenti/`, `anagrafiche/test-conti-bancari-*`,
`anagrafiche/test-conto-bancario-ritirato-v1`, `anagrafiche/test-ruoli-impresa-psp-vettore-gestore-v1`,
`vendite/test-nc-rata-unica-v1`, `vendite/test-porta-reset-lotto-e-fondo-v1`, `dbops/test-definer-senza-public-v1`:
il rifiuto 42501 delle fixture che scrivevano come app la prova non lo può vedere. Poi rigenerare la doc
auto-generata: nasce la pagina di `fn_crea_sistemazione` e delle due fixture, sparisce quella di
`fn_scope_ef_whitelist_via_contabile`, di cui è già tolta la pagina `manual/`.

**Doc del giro:** la guida `gestione-dei-pagamenti` (la registrazione chiede il permesso nel DB, i tre verbi delle
sistemazioni, il dominio «a metà» riscritto), `architettura-permessi-e-autorizzazioni` (le due fixture fra quelle
senza guard dichiarate), `pgtap-come-si-scrive-un-test` (le due fixture nella tabella dei builder); le pagine
`manual/` di `fn_posta_contabile`, `fn_conferma_sistemazione`, `sistemazioni`, `vendite_movimenti`,
`vendite_contabili`, `centri_riscossione`, `sepa_mandati`, i due cataloghi e le due matrici; nuova
`fn_crea_sistemazione`.

## 14. Il giro 2 — disegno (2026-12-14)

Via di Tid il 2026-12-14 («ripartiamo con lo sviluppo»). Il contenuto è quello del §12.3 per il giro 2, ritoccato
dal §10.3: la testata sui verbi, Q6, Q8 (d) con (d1), Q9, Q10, Q13, Q20 (a), S-B16, i legami coi lotti in sola
lettura, le revoche di S-B14 dei chiamanti che diventano verbi. Letto sul catalogo di dbdev (corpi in `pg_proc`,
trigger, policy, GRANT), non dagli YAML.

**Guide verificate** (`guide_coinvolte.py` su 22 oggetti del giro, nessun orfano):

| Guida | Esito |
| --- | --- |
| `gestione-dei-pagamenti` (22 oggetti) | **guida indietro**: §«La distinta» (nascita, codice, stati), §«Registrare è irreversibile», §«Dopo la registrazione», §«Chi resta indietro si registra da solo», §«Un dominio a metà» descrivono il codice di oggi coi difetti dichiarati. Si aggiornano nel giro che li corregge, 2a o 2b |
| `numerazione-documenti-e-codici` | coerente: il codice resta del registro dell'azienda; S-B11 lo chiude dal lato di chi scrive, non cambia la regola |
| `architettura-permessi-e-autorizzazioni` | guida indietro, aggiornata nel giro 2a: il sync del fondo fra le primitive DEFINER senza guard (esito scritto da `/verifica-db`, 2026-12-14) |
| `automazione-db`, `presidi-e-registri-del-debito`, `distinta-dei-kit`, `unita-di-misura`, note `magazzino/_documenti-interni` e `_verbi-di-scrittura` | coerenti: citano il registro dei lucchetti come sede, e le sette righe nuove la seguono (codice `CONFLITTO_STATO` che nomina l'entità e dice che cosa fare). Trovate da `/verifica-db` sul perimetro, 2026-12-14 |
| `Messaggi-di-Errore-e-Generazione-Log` | coerente: i codici nuovi seguono il registro |
| `pgtap-come-si-scrive-un-test` | coerente; la tabella dei builder si aggiorna se le fixture del giro 1 si allargano alla testata |

### 14.1 La proposta: il giro 2 in due metà

Il giro 2 tiene insieme due cose di natura diversa. **La testata sui verbi** (2a) non ha domande aperte: applica
decisioni prese. **Q8 (d)** (2b) cambia che cosa produce la registrazione e come si rimedia dopo, e per costruirlo
servono tre risposte di forma (§14.4). Le due metà toccano oggetti quasi disgiunti: 2a la testata, la sua nascita, i
legami coi lotti; 2b la registrazione, il movimento, la correzione. Nessuna delle due scrive due volte una funzione
dell'altra, salvo la **porta** di `fn_crea_distinta_correzione` (§14.2): è il precedente di `fn_posta_contabile`
al giro 1, porta subito e corpo dopo.

**Proposta:** si costruisce e si applica 2a adesso; 2b dopo le risposte del §14.4. Se Tid preferisce un'applicazione
sola, 2a aspetta 2b senza cambiare forma.

### 14.2 Il giro 2a — la testata sui verbi

| # | Che cosa | Segnalazioni |
| --- | --- | --- |
| 1 | `vendite_contabili` e `vendite_contabili_lotti` in **sola lettura** per l'app (`v_tabelle_sola_lettura_app`, le tre sedi di linee-guida-sql §11.8) | Q1, §10.3 |
| 2 | **`fn_apri_distinta`**, verbo nuovo: centro, data contabile, canale, totale dichiarato, azienda (facoltativa). Nasce `MANUALE` in `BOZZA`, sempre: la specie e lo stato non si scelgono. Ritrova quella dell'operatore (D12-a) con la chiave che **esclude** le correzioni e le distinte nate da un atto. Il totale dichiarato entra come parametro: le due scritture del BE diventano una (§10.2) | S-B1, S-B10, Q6 |
| 3 | **`fn_modifica_distinta`**, verbo nuovo: data contabile, data di lavoro (`data_registrazione`, Q9 (a)), canale, totale dichiarato. Niente `meta` (§10.3). Solo dove il contenuto è aperto: la stessa regola che `guard_contenuto` applica alle righe | S-B4 |
| 4 | **`fn_cambia_stato_distinta`**, verbo nuovo: valida, riapri, annulla. `CHIUSA` non si chiede: si chiude registrando (Q10 (a)). Le transizioni le giudicano matrice e guard, come oggi | Q10 |
| 5 | I tre verbi: DEFINER, `fn_guard_livello_area(utente, 'pagamenti', 'TUTTO')` in prima riga, come `fn_crea_sistemazione`; le GUC di porta spente; il perimetro sulla distinta dopo il lucchetto, con la risposta «non trovata» (`E_CONTABILE_NON_TROVATA`) | Q1 |
| 6 | **La testata ferma.** Lucchetti (`dbops.automation_lock_columns`) su `codice`, `registro_id`, `anno`, `emittente_soggetto_ruolo_id`, `origine`, `centro_riscossione_id`, `contabile_corretta_id`. Un guard nuovo: in uno stato finale non si muove niente, e la data contabile non cambia anno (il codice è dell'anno del registro). Dichiarati al presidio dei lucchetti | S-B4, S-B11 |
| 7 | **La nascita.** Bandiera `nascita_ammessa` nel catalogo degli stati della distinta (`BOZZA`, `VALIDATA`) e guard `BEFORE INSERT`: si nasce solo in uno stato che la ammette, e in uno stato registrabile non nasce una manuale (deve validare col gesto). `AUTOMATICA` e `IMPORTATA` rifiutate finché non arriva l'import (D6). La bandiera delle righe va al giro 3, col verbo delle righe | Q6, S-G6 |
| 8 | `fn_get_or_create_vendite_contabile` resta il building block interno della nascita: non più eseguibile dall'app, chiamato solo da proprietari (`fn_apri_distinta`, il sync del fondo) | S-B14 |
| 9 | `vendite.fn_sync_contabili_fondo_fattura` diventa **DEFINER**: scrive testata e legami, che chiudono. Il perimetro sulla fattura figlia (fuori: `E_FATTURA_NON_TROVATA`); l'azienda della distinta è quella della fattura figlia, non della sessione. Nessun guard di permesso: è una conseguenza del ricalcolo della fattura, che ha la sua porta. Si dichiara fra le primitive DEFINER senza guard nella guida permessi | S-B8 |
| 10 | Un guard su `vendite_contabili_lotti`: il lotto è della stessa azienda della distinta, letto fuori RLS | S-B9 |
| 11 | `fn_crea_distinta_correzione`: la sola porta (DEFINER, `fn_guard_azione(utente, 'registra_distinta')`, la stessa dell'endpoint, perimetro, GUC spente). Il corpo lo riscrive 2b | S-B16 |
| 12 | Revoca dell'`EXECUTE` all'app su `fn_get_or_create_vendite_contabile` e `fn_get_emittente_distinta` (ora le chiamano solo proprietari). `fn_get_contabile_stato_origine` resta: la chiamano i guard delle righe, che girano come app fino al giro 3 | S-B14 |

**Garanzie spostate** (da completare nella costruzione, come al §13.2):

* il perimetro sulla testata lo tenevano le policy; dentro i tre verbi e il sync lo rimette il verbo;
* `trgfn_vendite_contabili_righe_guard_contenuto` e `trgfn_vendite_contabili_righe_guard_distinta_finale`
  lasciano passare il proprietario, ma **solo insieme a una GUC** che vale l'id della riga o dell'atto
  (`zeroerp.allow_contabile_riga_delete_override`, `app.registrazione_tardiva_riga_id`): è la porta «GUC +
  proprietario» (letto sui corpi, 2026-12-14). Il sync diventato DEFINER **spegne le due GUC all'ingresso**, come i
  verbi del giro 1, e così i due guard lo giudicano come prima. Esito: non ne dipende, con lo spegnimento;
* il guard di perimetro (`script.trgfn_guard_emittente_scope`) resta la rete sotto i verbi, come al giro 1.

**Al team BE/FE (richiesta di 2a, da scrivere alla costruzione):** la creazione chiama `fn_apri_distinta` col
dichiarato; il PATCH chiama `fn_modifica_distinta` (via `meta` dalla whitelist); il cambio di stato chiama
`fn_cambia_stato_distinta`; gli endpoint chiedono il livello `TUTTO` sull'area; le tre fixture Django di §10.2 che
scrivono la testata passano da `dbops.fn_pgtap_scrivi_pagamenti`.

### 14.3 Il giro 2b — la registrazione e ciò che viene dopo (Q8 (d))

* **La registrazione** (`fn_posta_contabile`, il corpo): le righe abbinate diventano `POSTATA` col movimento sulla
  fattura; le **sospese** diventano movimento da attribuire, senza fattura né cliente (d1); le scartate restano fuori
  e si contano. Chiude **sempre** con la conferma, anche a zero righe (Q10 (a)); entrare in `CHIUSA` pretende la
  conferma (il guard legge le bandiere del catalogo). Il movimento porta il giorno operativo (Q9 (a)). La
  dichiarazione è obbligatoria (Q13 (a)) e conta ciò che diventa movimento. Le righe si bloccano `FOR UPDATE` prima
  dei conteggi (S-B3). L'esito porta le righe da attribuire e le scartate al posto di «saltate».
* **Il movimento** (d1): `fattura_id` e `billing_account_id` nullable, insieme (`num_nulls` 0 o 2), solo su un
  movimento nato da una riga; il mirror copia anche `importo` e scatta su `scadenza_id` (S-B5); il movimento non
  cambia dopo la nascita. La policy trova l'azienda dalla fattura, o dalla distinta quando la fattura non c'è; il
  guard di perimetro idem (oggi esce su una colonna vuota).
* **Q20 (a)**: sotto una `CHIUSA` nessuna riga si tocca. È la bandiera `righe_lavorabili` di `CHIUSA` che diventa
  falsa, più il ritiro della porta della tardiva in `guard_distinta_finale`.
* **Il ripensamento** (S-B16, Q8 (d), Q20 (a)): il gesto unico del §14.4, Q22. `fn_posta_riga_tardiva` e la sua GUC
  si ritirano; `fn_crea_distinta_correzione` si ritira o diventa il gesto nuovo.
* **L'elenco delle scartate** sotto le distinte registrate, sulla forma di `vw_eccedenze_da_sistemare`, e il gesto che
  le chiude (Q24).

**Garanzie ritirate** (d1, §8.3): «ogni movimento ha una fattura e un cliente». Censimento dei lettori DB dal catalogo
(2026-12-14: `prosrc`, `pg_depend` delle viste), esito preliminare:

| Lettore | Esito preliminare |
| --- | --- |
| `fn_get_saldi_rate`, `fn_get_saldo_fattura`, `vendite.fn_saldo_sorgente_fondo` | non ne dipendono se filtrano per fattura o rata (un `NULL` non entra in nessuna chiave): si verifica sul corpo |
| `vw_rate_fuori_capienza`, `vw_eccedenze_da_sistemare` | idem, attraverso il nucleo |
| `fn_get_saldo_rata`, `fn_get_saldo_fattura_contabili`, `vendite.vw_fatture_scadenze_lista` | lettori indiretti (§10.3): seguono il nucleo |
| `trgfn_vendite_movimenti_sync_contabile_from_riga` | **si adegua**: oggi rifiuta la riga senza abbinamento |
| `fn_posta_contabile` | **si adegua**: è il giro |
| `fn_posta_riga_tardiva` | si ritira |
| La policy `rls_vendite_movimenti_ef_whitelist`; `trgfn_guard_emittente_scope('fattura', 'fattura_id')` sui movimenti | **si adeguano**: l'azienda dalla distinta quando la fattura manca; il guard oggi esce su `NULL`, e il movimento da attribuire resterebbe senza perimetro |
| `dbops.fn_pgtap_scrivi_pagamenti`, `fn_pgtap_cancella_pagamenti` | non ne dipendono: scrivono ciò che ricevono |

Il lato applicativo non ha lettori diretti (R-3, §10.2): resta da costruire l'elenco degli incassi da attribuire.

### 14.4 Le domande di forma per 2b

| # | Domanda | Strade | Raccomandazione |
| --- | --- | --- | --- |
| **Q21** ✅ decisa da Tid, 2026-12-14: **(a)** | Dividere il giro 2 in 2a e 2b (§14.1) | (a) sì: 2a si costruisce e si applica ora; (b) sì, ma un'applicazione sola; (c) no, un giro solo | **(a)**: 2a non ha domande aperte, e un giro più piccolo si verifica meglio |
| **Q22** ✅ decisa da Tid, 2026-12-14: **(a)** | **Il ripensamento**: che forma ha il gesto con cui si corregge una riga registrata, si attribuisce una sospesa registrata, si riprende una scartata | (a) **un verbo per righe**, che crea **e registra** in un colpo una distinta `GENERATA` (come quella di un atto): per ogni riga ripensata uno storno, se la riga aveva un movimento, e una riga nuova verso la destinazione scelta (una fattura, «da attribuire», «non è nostra»). Le due righe richiamano l'originale (una colonna, unica per ruolo); `contabile_corretta_id` e il suo indice si ritirano; la correzione dell'intera distinta è lo stesso verbo su tutte le sue righe; (b) come oggi: il verbo prepara una distinta in `BOZZA` e l'operatore la valida e la registra | **(a)**: un ripensamento a metà non esiste, nessuna riga di storno resta modificabile in una bozza, e la riga nuova è una riga come le altre (abbinata, sospesa o scartata) che la registrazione tratta come sempre. Dove serve una revisione, la fa il gesto (che sceglie fattura, rata, forzatura) |
| **Q23** ✅ decisa da Tid, 2026-12-14: **(a)** | **Lo stato della sospesa registrata** | (a) uno stato nuovo della riga, `DA_ATTRIBUIRE`, finale, che la registrazione dà alla sospesa insieme al movimento senza cliente; la fattura provvisoria della sospesa, se c'era, si svuota; (b) la sospesa resta `SOSPESA` e il movimento dice da solo che è da attribuire | **(a)**: lo stato della riga dice che cosa ne è stato, come `POSTATA`. Con (b) una `SOSPESA` vuol dire due cose, prima e dopo la registrazione |
| **Q24** ✅ decisa da Tid, 2026-12-14: **(a)** | **La scartata chiusa** (restituita o spiegata): come esce dall'elenco senza toccare la riga (Q20 (a)) | (a) un verbo che scrive **una volta** sulla riga l'esito, la data e l'autore, con un lucchetto dopo; (b) una tabella a parte, un fatto per scartata | **(a)**: è un fatto della riga, scritto una volta sola; non serve una tabella. È l'unica eccezione a «sotto una `CHIUSA` nessuna riga si tocca», ed è scritta dal verbo |

### 14.5 La costruzione di 2a — il piano dei file

Fissato prima di scrivere (2026-12-14). I numeri li dà `scripts/prossimo_changeset.py` al salvataggio di ogni file.

**Le scelte di forma.**

* **Codici nuovi** (`codici_errore.csv`, `messaggi_errore.csv`): `E_CONTABILE_FINALE_IMMUTABILE` (CONFLITTO_STATO:
  la distinta chiusa o annullata non cambia); `E_CONTABILE_ANNO_IMMUTABILE` (DATO_ERRATO, campo `data_contabile`:
  il codice è dell'anno del registro); `E_CONTABILE_IDENTITA_IMMUTABILE` (CONFLITTO_STATO, i lucchetti di
  centro, azienda, specie, registro, anno, distinta corretta); `E_CONTABILE_NON_MODIFICABILE` (CONFLITTO_STATO:
  `fn_modifica_distinta` fuori dalla bozza); `E_CONTABILE_NASCITA_NON_AMMESSA` e
  `E_CONTABILE_LOTTO_ALTRA_AZIENDA` (TECNICO: li produce solo un chiamante interno rotto, nessun gesto ci arriva).
  `codice` resta su `E_CODICE_NON_MODIFICABILE`, come ogni codice. `CHIUSA` chiesta a `fn_cambia_stato_distinta` è
  `E_PAGAMENTI_CHIAMATA_NON_VALIDA`: il BE non la offre (§10.2).
* **Fasi dei trigger** (linee-guida-trigger): `a05_guard_finale_upd` (nessuna colonna cambia sotto uno stato
  finale, tolte `script.fn_colonne_fuori_confronto`); `a10_guard_anno_upd` (`UPDATE OF data_contabile`, l'anno
  di `data_contabile` è `anno`); `a10_guard_nascita_ins` (bandiera `nascita_ammessa`; uno stato registrabile non
  accoglie la nascita di una manuale; `AUTOMATICA` rifiutata finché non c'è l'import). Su
  `vendite_contabili_lotti`: `a10_guard_emittente_ins_upd`.
* **Lucchetti** dal registro `dbops.automation_lock_columns` (CSV) e il rilancio del runner in `90_end`, come
  `20261213-01` delle anagrafiche.
* **La fixture della distinta.** I pgTAP che scrivono la testata o chiamano `get_or_create` come app sono **28**
  (`grep` su `db/pgtap`, 2026-12-14). La nascita passa da una fixture DEFINER nuova con la firma di
  `fn_get_or_create_vendite_contabile` (cancello dei dati di sviluppo, nessun guard di permesso), così
  l'adeguamento è la sostituzione del nome; le scritture dirette della testata passano da
  `dbops.fn_pgtap_scrivi_pagamenti`, il cui elenco chiuso si allarga a `vendite_contabili` e
  `vendite_contabili_lotti`. I casi che nascevano in uno stato che Q6 rifiuta (una distinta nata `CHIUSA`) si
  riscrivono: costruivano una riga che il modello non ammette (linee-guida-sql §11.14).

**Il piano.**

* [x] `00_schema`: `vendite_contabili_stati.nascita_ammessa`, con il valore dal CSV del catalogo (2026-12-14:
  `00_schema/20261213-04`, CSV del catalogo, mirror `80_data/20260821-30`)
* [x] `20_code`: i tre guard della testata e il guard dei legami, coi montaggi (2026-12-14: `20261213-05` nascita,
  `-06` testata ferma in a05, `-07` anno, `-08` legami; il guard a05 entra nell'elenco chiuso di
  `dbops/test-immutabilita-parla-per-prima-v1`)
* [x] `80_data`: codici e messaggi (id 1669 … 1674); lucchetti nel registro (sette righe); `90_end`: il runner dei
  lucchetti (2026-12-14: `90_end/20261213-17`)
* [x] `20_code`: `fn_get_or_create_vendite_contabile` (chiave di S-B1, origine, interno) (2026-12-14: `20261213-09`
  la chiave di riuso esclude le distinte di correzione e quelle di una sistemazione; «interno» è la revoca in
  `90_end/20261213-18`)
* [x] `20_code`: `fn_apri_distinta`, `fn_modifica_distinta`, `fn_cambia_stato_distinta` (2026-12-14: `20261213-10`,
  `-11`, `-12`)
* [x] `20_code`: `vendite.fn_sync_contabili_fondo_fattura` DEFINER (S-B8, GUC spente, perimetro) (2026-12-14:
  `20_code/vendite/20261213-13`; senza utente di sessione il perimetro risponde `E_FATTURA_NON_TROVATA`, come la
  row security rispondeva al sync INVOKER)
* [x] `20_code`: la porta di `fn_crea_distinta_correzione` (2026-12-14: `20261213-14`)
* [x] `20_code/dbops`: la fixture della distinta; l'elenco di `fn_pgtap_scrivi_pagamenti` (2026-12-14:
  `dbops/20261213-16` `dbops.fn_pgtap_apri_distinta`, `dbops/20261213-15` l'elenco)
* [x] `90_end`: la postura (testata e legami in sola lettura, revoche di S-B14, i verbi per nome), il loop
  `20260205-41`, il provisioning (2026-12-14: `90_end/20261213-18`; la testata esce da `v_tabelle_senza_delete`,
  che torna vuoto)
* [x] pgTAP nuovi: verbi, nascita, testata ferma, anno, lucchetti, legami, S-B1, S-B8, postura (2026-12-14:
  `pagamenti/test-distinta-giro-2a-v1`, 28 casi, 31 dopo `/verifica-db` (§14.8); la postura in `test-porta-pagamenti-postura-v1`, ora 12 casi)
* [x] I pgTAP adeguati; prova sullo scratch (2026-12-14, §14.7)
* [x] Guide e pagine `manual/`; la richiesta al team BE/FE (2026-12-14: `gestione-dei-pagamenti`,
  `architettura-permessi-e-autorizzazioni`, `pgtap-come-si-scrive-un-test`, le pagine dei verbi, dei guard e della
  fixture; la richiesta al §14.6)

### 14.6 La richiesta al team BE/FE del giro 2a

Il percorso intero, dal service al test: l'elenco è chiuso sui file sotto.

* **R-G2a-1** `pagamenti_service.crea_distinta` → `PagamentiRepository.get_or_create_distinta` chiama
  `pagamenti.fn_apri_distinta(p_centro_riscossione_id, p_data_contabile, p_ente_incasso_id, p_importo_dichiarato,
  p_data_registrazione, p_emittente_fiscale_id)`. Specie, stato e `meta` non si passano più: la distinta è `MANUALE`
  e nasce in `BOZZA`. Il totale dichiarato entra nella stessa chiamata, quindi la seconda scrittura
  (`update_distinta` col solo `importo_dichiarato`) e il blocco `transaction.atomic` che le teneva insieme si
  **ritirano**. `fn_get_or_create_vendite_contabile` non è più eseguibile dall'applicazione (42501).
* **R-G2a-2** `pagamenti_service.aggiorna_distinta` → `update_distinta` chiama
  `pagamenti.fn_modifica_distinta(p_contabile_id, p_dati jsonb)` col delta, al posto dell'`UPDATE`. `meta` esce da
  `_COLONNE_DISTINTA_AGGIORNABILI` e dai lettori del PATCH (§10.3); una colonna fuori elenco è `E_CAMPO_NON_AMMESSO`.
  Il verbo ritorna la riga scritta; la distinta fuori perimetro è `E_CONTABILE_NON_TROVATA`, quella non in bozza o
  non manuale `E_CONTABILE_NON_MODIFICABILE`.
* **R-G2a-3** `pagamenti_service.cambia_stato_distinta` → `set_stato_distinta` chiama
  `pagamenti.fn_cambia_stato_distinta(p_contabile_id, p_stato)`, che ritorna `void`: il controllo «zero righe
  toccate» si ritira, perché il verbo o scrive o solleva. `CHIUSA` resta fuori da `STATI_DISTINTA_RICHIEDIBILI` (il
  verbo la rifiuta con `E_PAGAMENTI_CHIAMATA_NON_VALIDA`).
* **R-G2a-4** I tre endpoint (creazione, PATCH, cambio di stato della distinta) chiedono il livello `TUTTO`
  sull'area `pagamenti`, come i verbi. La correzione (`crea_distinta_correzione`) chiede l'azione `registra_distinta`.
* **R-G2a-5** I codici nuovi per la tassonomia: `E_CONTABILE_FINALE_IMMUTABILE`, `E_CONTABILE_IDENTITA_IMMUTABILE`,
  `E_CONTABILE_NON_MODIFICABILE` (CONFLITTO_STATO), `E_CONTABILE_ANNO_IMMUTABILE` (DATO_ERRATO),
  `E_CONTABILE_NASCITA_NON_AMMESSA`, `E_CONTABILE_LOTTO_ALTRA_AZIENDA` (TECNICO). `error_policies_generated.py` si
  rigenera.
  ✅ **Fatta il 2026-12-14** dal team BE/FE, nel rigenero di R-A di
  [brief-db-codici-errore-doppioni-e-orfani](brief-db-codici-errore-doppioni-e-orfani.md) §4.4: le sei classi sono
  nel modulo generato e i sei ripieghi senza segnaposto in `error_messages_fallback.py`.
* **R-G2a-6** I test Django che scrivono la testata da fuori:
  `tests/db/test_rate_lista_db.py` (righe 122, 142, 385, 469, 489, 498), `tests/db/test_validata_e_tardiva_db.py`
  (101, 459), `tests/db/test_riga_elimina_e_transizioni_db.py` (211, l'`EXPLAIN`; 493, 554, 574). Una distinta si
  apre con `dbops.fn_pgtap_apri_distinta` (stessa firma del building block, specie e stato compresi), un ritocco di
  colonna con `dbops.fn_pgtap_scrivi_pagamenti`; un cambio di stato che un operatore fa passa dal verbo. L'`EXPLAIN`
  della riga 211 pianifica una funzione che l'app non esegue più: si porta su `fn_apri_distinta` o si ritira.
* **R-G2a-7** Fuori dal BE: nessun lettore cambia. `vendite_contabili` e `vendite_contabili_lotti` si leggono come
  prima.
* **Chi cambia per primo:** il DB. Fra l'applicazione del giro e R-G2a-1 … 3, la maschera della distinta riceve
  42501 su creazione, modifica e cambio di stato: è il costo accettato di «rotture BE ok» in sviluppo.

Resta aperto, non è di questo giro: il pannello generico scrive ancora `vendite_contabili_stati`, compresa la
colonna nuova `nascita_ammessa` (S-A1, si chiude al giro 5).

### 14.7 La prova sullo scratch, e ciò che resta a Tid (2026-12-14)

* **Il lotto** `00_schema/pagamenti/20261213-04` … `90_end/20261213-18` con `scripts/prova_changeset.py`: passa, e il
  catalogo dopo il `ROLLBACK` è identico. I seed del giro (sei codici, sei messaggi 1669 … 1674, sette righe di
  lucchetto, la bandiera `nascita_ammessa`) sono simulati da uno YAML nello scratchpad: le preCondition di `-17` lo
  scratch le legge prima del lotto, e lì risultano false come atteso.
* **I pgTAP**, col runner proprietario dello scratch: il nuovo (28/28), quelli adeguati e i 12 non toccati che usano
  il sync, il ricalcolo o la correzione sono verdi. I rossi sono tutti **del proprietario per costruzione** (il
  proprietario non riceve 42501 né il filtro della policy): `tardiva` #6, `righe-guard-vista` #2/#4,
  `rls-perimetro` (i nove casi di visibilità), `numerazione` #18/#19, `porta-pagamenti-postura` 5 … 9, 11, 12.
* **I cancelli**: forme, COMMENT al presente, letterali, timestamp, preambolo e testo-catalogo dei pgTAP,
  runOnChange, preCondition dei seed, v1 congelato, DDL dei trigger, GRANT a lotti: passano.
* [x] **Tid**: giro applicato, pgTAP verdi come app (compresi i rossi del proprietario sopra), `/verifica-db`
  eseguita, doc auto-generata rigenerata (2026-12-14).


### 14.8 `/verifica-db` del giro 2a (2026-12-14)

Sessione nuova, sul lavoro non committato; il giro non è applicato né su dbdev né sullo scratch
(`databasechangelog`). Corpi riscritti (`fn_get_or_create_vendite_contabile`, il sync del fondo, la correzione)
confrontati col catalogo: cambiano solo dove il giro lo dice. Censiti: chi aggiorna la testata (solo
`fn_posta_contabile`, che entra in `CHIUSA` da uno stato non finale), i chiamanti dei due building block riservati
(solo funzioni del proprietario e il trigger dell'emittente, che dal 2a gira da proprietario), la catena del ricalcolo
(nessun chiamante DEFINER o job arriva al sync senza utente di sessione), la RLS non forzata sulle tabelle che il guard
dei legami legge.

**Corretto:**

* il COMMENT di `fn_cambia_stato_distinta` (`20261213-12`) e la sua pagina `manual/` dicevano che la matrice rifiuta
  lo stato uguale a quello attuale: non è vero, i tre guard di `UPDATE OF stato_id` tornano subito se lo stato non
  cambia. Ora dicono che chiedere lo stato che la distinta ha già non è un passaggio; il caso 10b lo prova;
* S-B1 provato anche sull'altro ramo: la distinta di un atto di sistemazione nasce `GENERATA` in `BOZZA` senza lotto,
  la stessa chiave di una GENERATA in bozza chiesta al get-or-create. Casi 23b (controllo: senza l'atto la si
  riuserebbe) e 23c (con l'atto non la si riusa). Il caso 23 è verificato non a vuoto con una sonda: la correzione
  coincide con la chiave di riuso in tutto tranne `contabile_corretta_id`. Il test passa da 28 a 31 casi (32 con D-G2a-1);
* censimento saltato: `rls/test-rls-vendite-contabili-lotti` (runner proprietario col `FORCE`) si interrompeva al
  caso 9. Il legame fra la distinta di B e il lotto di A lo ferma ora il guard dei legami, che sotto il `FORCE`
  legge la distinta di B attraverso la policy di A e non la trova. Il caso dice che A non scrive, non più quale
  presidio parla; dal 2a l'app non ha `INSERT` sui legami (postura);
* la guida `gestione-dei-pagamenti`, §«Il codice»: il codice passato a mano lo passa ormai solo una funzione del
  proprietario (le fixture dei test).

**La prova** (lotto `00_schema/20261213-04` … `90_end/20261213-18` con i seed simulati dai CSV, runner proprietario
dello scratch): `test-distinta-giro-2a-v1` 31/31, 32/32 dopo D-G2a-1; verdi senza e con il giro i 13 pgTAP che arrivano alla correzione o
al sync del fondo (`vendite/test-numera-fattura-opz-emessa`, `test-ricalcola-*`, `test-fondo-fattura-eseguito`,
`test-fn-prepare-sdi-payload-v1` …), i tre fuori perimetro che scrivono la testata da proprietario
(`script/test-fn-check-registro-disattivabile-v1`, `vendite/test-fondi-fattura`, `rls/test-rls-vendite-contabili-lotti`)
e 12 degli adeguati. Rossi solo `numerazione` 18/19, del proprietario per costruzione (§14.7). `pre-commit` passa sui
file del perimetro.

**D-G2a-1 — decisa da Tid il 2026-12-14: (a), costruita.** Il sync del fondo spegne le GUC di porta con `set_config(…, true)`, che vale fino
alla fine della **transazione**, non della chiamata. Nei verbi del giro 1 va bene: sono il gesto, chiamati dall'app
in cima alla transazione. Il sync invece è un passaggio interno del ricalcolo: chi accende una GUC, ricalcola una
fattura e poi conta sulla GUC la trova spenta. Oggi questo chiamante non c'è (catalogo, 2026-12-14), ma il modello
non lo esclude: è la stessa trappola che linee-guida-sql §«Una GUC di manutenzione alzata si riabbassa prima di
uscire» descrive per chi la alza. Strade: (a) le tre GUC nella dichiarazione della funzione
(`SET app.registrazione_tardiva_riga_id TO ''` …), che PostgreSQL rimette come erano all'uscita, anche in errore; il
caso 26 si riscrive (le GUC del chiamante tornano com'erano, e la dichiarazione le porta); (b) resta com'è, e si
scrive nel COMMENT che il sync spegne le GUC per il resto della transazione. Raccomandazione: **(a)**.

Costruita nel corpo, non nella dichiarazione: `CREATE FUNCTION … SET` su una GUC personalizzata lo concede solo il
superuser, o un `GRANT SET ON PARAMETER` che nessuna installazione dà al proprietario (provato sullo scratch: «permesso
negato per impostare il parametro»). Il sync salva le tre GUC nel `DECLARE`, le spegne, e le rimette prima del
`RETURN`, la sua sola uscita; in errore le rimette l'annullamento della sottotransazione di chi prende l'errore, o della
transazione. `20_code/vendite/20261213-13`, il COMMENT e la pagina `manual/`. pgTAP: il caso 26 (il chiamante ritrova
le GUC dopo una chiamata riuscita: col codice di prima era rosso) e il 27 (dopo un errore preso: presidio della strada
d'errore, verde anche col codice di prima). Che dentro la chiamata le porte siano chiuse non lo asserisce nessun caso:
lo dice il corpo.
