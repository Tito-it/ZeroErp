# Brief DB — La versione di listino: chiusa dalle date, non da uno stato scritto

## ⏭️ Chi riparte — aggiornato al 2026-12-18

**✅ Chiuso e archiviato il 2026-12-18 (Tid). Non riparte nessuno.** Il giro a video (7g) e la stampa delle tre offerte del §17.14 sono passati al copione
[collaudo-in-app-listini-e-prezzi](../../work-in-progress/collaudo-in-app-listini-e-prezzi.md) §8, che non tiene aperto il brief: un difetto trovato lì apre un brief
nuovo. Il limite del §17.8 è in [brief-db-canone-due-pezzi-nello-stesso-mese](../../work-in-progress/brief-db-canone-due-pezzi-nello-stesso-mese.md)
(aperto, non iniziato). Il censimento delle righe di commessa nate prima del giro 0 non si fa: dati di sviluppo (Tid, 2026-12-18). Il team BE/FE ha fatto R-G2-2-BE il 2026-12-18 (§17.15): il builder dell'offerta è in forma 4 e il backend su dbdev è ricaricato, l'offerta si stampa di nuovo. Tid ha applicato `20261217-32` e i due CSV della colonna «Prezzi bloccati» il 2026-12-18, i pgTAP sono verdi, la doc è rigenerata, e ha lanciato l'SQL delle copie (§17.13). La metà BE/FE del giro 2 è fatta e rivista il 2026-12-17 (§17.9). A Tid resta il giro a video (§14.3 e §17.11). D-10 è decisa il 2026-12-17: resta com'è oggi (§17.6). Il giro 2 (il contratto segue il listino, D-9, salvo i
prezzi bloccati, P-2: `20261217-01` … `-26` e due CSV, §17) è applicato su dbdev il 2026-12-17, la doc è rigenerata e i pgTAP sono verdi. Le ricadute BE/FE del giro 1b sono fatte il
2026-12-17 (§16.6); a Tid resta anche il giro a video (§14.3). Il giro 1b, che ritira CHIUSA (`20261216-48` … `-57` e
nove CSV, §16), è applicato su dbdev il 2026-12-16; la doc è rigenerata e i pgTAP del §16.3 sono verdi il 2026-12-17.
Il team BE/FE ha chiuso il 2026-12-16 la sua metà del giro 1a, R-3 e il censimento R-2 (§14). Il giro 1a (§13: `20261216-10` … `-29` e due CSV)
è applicato su dbdev e sullo scratch il 2026-12-16, la doc è rigenerata e i pgTAP sono verdi. Il giro 0 (`20261216-01` … `-05`, §12.6) è applicato su dbdev il 2026-12-16 e i
suoi pgTAP sono verdi come app. L'ordine: giro 0 (sconto), giro 1a, metà BE/FE, giro 1b, giro 2
(il contratto segue il listino, D-9). L'analisi critica del 2026-12-16 è nel §11; le decisioni **rilette dopo D-9** sono nel §12. Il modello è deciso e confermato (§1): la versione di listino tiene la sola
distinzione fra **bozza** e **attivata**, e il fatto che una versione sia finita lo dicono le sue date. Il 2026-12-15 l'analisi critica ha riletto il censimento sul catalogo di dbdev e lo ha corretto
(§3.2, §3.4, §4).

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ✅ Tid | Il modello: niente stato CHIUSA, la bozza resta (2026-12-13, confermato il 2026-12-15) | §1, §1.1 | — |
| 2 | ✅ sessione DB | Il censimento dei lettori e la verifica dei rischi (2026-12-13), corretti il 2026-12-15 | §3, §4 | — |
| 3 | ✅ Tid | D-3, il nome: il codice resta ATTIVA, la descrizione diventa «Attivata»; D-4, lo stato visibile calcolato dal DB (2026-12-15) | §6 | — |
| 4 | ✅ Tid | D-1, D-2 (con l'eccezione dell'ultima versione), D-5, D-6 (2026-12-15) | §6 | — |
| 4b | ✅ Tid | Il resto di D-3: `terminale` e il verbo restano come oggi (2026-12-15) | §6 | — |
| 5 | ✅ team BE/FE | Il censimento dei lettori applicativi dello stato della versione (R-1, 2026-12-15) | §10 | — |
| 5b | ✅ Tid | D-7 (l'attivazione chiude la precedente, come oggi) e D-8 (i prezzi dei kit seguono la fine della versione) (2026-12-15) | §10.4 | — |
| 5c | sessione DB | ✅ L'analisi critica dopo R-1, con D-8 riprodotta sul DB (2026-12-16) | §11 | — |
| 5d | Tid | ✅ Il giro in due tempi, la parola «finita», D-9, le quote fisse nuove, lo sconto per primo (2026-12-16). D-8 nella forma del §11.2 confermata lo stesso giorno | §11.6 … §11.9 | — |
| 5f | Tid | ✅ P-1 (vale la periodicità del contratto, il prezzo si converte), P-2 (i prezzi bloccati sul contratto si sviluppano, nel giro 2), P-3, P-4 (2026-12-16) | §12.4, §12.5 | — |
| 5e | sessione DB | **Giro 0, il primo passo**: i canoni applicano lo sconto globale del contratto e convertono il prezzo alla periodicità della riga. ✅ Applicato su dbdev, pgTAP verdi come app (2026-12-16) | §11.9, §12.4, §12.6 | — |
| 5h | team BE/FE | ✅ (2026-12-16) R-3: il riallineamento e lo sblocco del prezzo di una riga nata da un contratto passano il contratto al risolutore | §12.6, §14.1 | — |
| 6 | ✅ sessione DB | Il giro 1a, che aggiunge: i lettori dalla data, lo stato visibile, D-2, D-5, D-8, i pgTAP. Scritto e provato sullo scratch (2026-12-16) | §13 | — |
| 6b | ✅ Tid | L'apply del giro 1a, la doc rigenerata, i pgTAP verdi (2026-12-16) | §13.4 | — |
| 7 | team BE/FE | ✅ (2026-12-16) La sua metà, dal censimento di R-1 e dal giro 1a. Lo smoke è verde, resta il giro a video | §10.5, §13.5, §14.1, §14.3 | — |
| 7b | ✅ sessione DB | Il giro 1b, che toglie: la conversione delle righe, il ritiro di CHIUSA, la lista 112 sullo stato visibile. Scritto e provato sullo scratch (2026-12-16) | §11.3, §15, §16 | — |
| 7e | ✅ Tid | L'apply del giro 1b (2026-12-16), la doc rigenerata, i pgTAP verdi (2026-12-17) | §16.3 | — |
| 7f | team BE/FE | ✅ (2026-12-17) Le ricadute del 1b: policy rigenerate, il testo di ripiego, la chiave d'ordinamento `stato` ritirata, doc dell'API, commenti e test | §16.5, §16.6 | — |
| 7g | Tid | ➡️ (2026-12-18) Il giro a video: «Prolunga», la conferma su una bozza già finita, la chiusura di un legame; i prezzi bloccati e l'avviso dei contratti senza prezzi. Passato al copione `collaudo-in-app-listini-e-prezzi` §8, alla chiusura | §14.3, §17.11 | — |
| 7c | team BE/FE | ✅ (2026-12-16) R-2: il censimento dei lettori della versione scritta sul contratto | §11.7, §14.2 | — |
| 7d | ✅ sessione DB | Il giro 2: il contratto segue il listino (D-9), salvo i contratti a prezzi bloccati (P-2). Scritto e provato sullo scratch (2026-12-17) | §11.7, §12.2, §12.5, §17 | — |
| 7h | ✅ Tid | L'apply del giro 2, la doc rigenerata, i pgTAP verdi (2026-12-17) | §17.4 | — |
| 7j | ✅ Tid | D-10: l'eccezione di riga si confronta col listino, come oggi, per il momento (2026-12-17) | §17.6 | — |
| 7i | team BE/FE | ✅ (2026-12-17) La metà del giro 2: il campo, la spunta, gli avvisi, i testi | §17.5, §17.9 | — |
| 7k | sessione DB | ✅ (2026-12-18) R-G2-1, la colonna «Prezzi bloccati» nelle liste di contratti e offerte: due CSV, provati sullo scratch | §17.10, §17.12 | — |
| 7l | Tid | ✅ (2026-12-18) D-11 (a), la forma 4, e D-12, i testi | §17.12 | — |
| 7m | sessione DB | ✅ (2026-12-18) R-G2-2: `20261217-32`, i pgTAP, la guida §8.3; provato sullo scratch | §17.13 | — |
| 7o | Tid | ✅ (2026-12-18) L'apply di `20261217-32` e dei due CSV di R-G2-1, i due pgTAP del §17.13, la doc rigenerata | §17.12, §17.13 | — |
| 7n | team BE/FE | ✅ (2026-12-18) R-G2-2-BE, l'elenco chiuso del §17.14: il builder dell'offerta in forma 4, test, doc, le due chiavi i18n, il backend ricaricato | §17.14, §17.15 | — |
| 7p | Tid | ✅ (2026-12-18) L'SQL una tantum delle copie degli emittenti, lanciato prima del passo BE | §17.13 | — |
| 5g | Tid | ✅ B-1 … B-3, le regole dei prezzi bloccati (2026-12-16) | §12.5 | — |
| 8 | ✅ Tid | La chiusura del brief e l'archiviazione (2026-12-18): la verifica fatta, il giro a video nel copione del collaudo | §0 | — |

**Decisioni aperte di Tid**: nessuna (D-11 e D-12 decise il 2026-12-18; i due residui della chiusura decisi lo stesso giorno, §0 Fase 4). Il via al giro 0, al giro 1a e alla scrittura del giro 1b sono del 2026-12-16; l'apply del 1b lo fa Tid.
**Da committare**: R-G2-2-BE (§17.15) e la chiusura (questo brief spostato in `work-done/2026/`, il §8 del collaudo, il brief nuovo del §17.8), su `dev/backend-tid`. R-G2-2 (`20261217-32`, due pgTAP, la guida delle offerte, applicata su dbdev), con la richiesta al BE del §17.14 e questo brief, è committata il 2026-12-18 su `dev/db-tid`. R-G2-1, i due CSV di `ui`, è committata il 2026-12-18 (PR #504). La metà BE/FE del giro 2, con la sua revisione (§17.9), è committata il 2026-12-17 su `dev/backend-tid`. Il giro 2 lato DB (§17) è committato il 2026-12-17 su `dev/db-tid`. Le ricadute BE/FE del giro 1b (§16.6) sono committate il 2026-12-17 su `dev/backend-tid`. Il giro 1b è nel commit `cf83e524f`, il giro 1a nel `d15c3b983`; la metà BE/FE, con R-2, R-3 e la revisione, è committata
il 2026-12-16 su `dev/backend-tid`.

**Brief vicini verificati** (2026-12-13):
* nessun brief aperto lavora sugli stati della versione di listino;
* `listini-fornitori` (analisi di aprile, non avviata) disegna per i listini dei fornitori lo stesso ciclo
  BOZZA → ATTIVA → CHIUSA scritto: quando riparte, segue il modello di questo brief;
* `collaudo-in-app-listini-e-prezzi` non prova la chiusura di una versione: non cambia;
* `sviluppo-rettifiche` (aprile, superato in più punti per la sua nota del 2026-08-18) parla di modifiche
  retroattive delle versioni, non del loro stato: non cambia;
* il registro dei residui aveva la voce «il verbo di chiusura del listino legge gli stati per codice»
  (da `work-done/2026/brief-db-scadenza-preventivi.md` §8.10): questo brief la assorbe, perché il verbo si
  ritira (§2).

**Guide verificate** (`scripts/guide_coinvolte.py` sugli oggetti del §3, 2026-12-13):
* `gestione-listini`: **lo sviluppo la contraddice**. Descrive il ciclo BOZZA → ATTIVA → CHIUSA e la chiusura
  del job. È il cambio di modello del §1, deciso da Tid: si riscrive nel giro 1;
* `processi-pgagent-funzionali`: **lo sviluppo la contraddice** sulla riga del listino del job delle scadenze,
  che si ritira. Si aggiorna nel giro 1;
* `modello-documento-di-vendita`: **guida indietro** sulla riga «Versione di listino» della tabella del §10
  (la chiusura a scadenza dal job). Il resto è coerente: la versione resta al modello (nasce in bozza, matrice,
  verbo, azione sul passaggio). Si aggiorna nel giro 1;
* `unita-di-misura` (aggiunta il 2026-12-15, col lettore mancante del §3.2): **guida indietro** dove dice che una
  conversione non lascia scoperto il prezzo di una versione «attiva»: diventa «attivata e non finita». Si
  aggiorna nel giro 1;
* `distinta-dei-kit` (aggiunta il 2026-12-16, con D-8): **coerente** con la proposta del §11.2 («un prezzo bundle sta
  dentro il periodo del suo legame», §4.3). Non dice che cosa succede ai prezzi quando un legame si allunga: si
  completa nel giro 1;
* `gestione-contratti` (aggiunta il 2026-12-16, con D-9): **lo sviluppo la contraddice** (§3.2, §4.2, §11.2: la
  versione fissata all'attivazione). È il cambio di modello di D-9, deciso da Tid: si riscrive nel giro 2. Il §4-bis.3
  («un giro saltato non perde niente») va riletto col §12.2, punto 3;
* `gestione-offerte-commerciali` (aggiunta il 2026-12-16, con D-9): **guida indietro** nel giro 2 sulla versione
  copiata nel contratto;
* `fatturazione` e `configurazione-liste` (aggiunte il 2026-12-16): **coerenti**, non parlano del prezzo dei canoni né della
  versione fissata;
* giro 0 (2026-12-16): `gestione-contratti` §4-bis e `gestione-listini` §2.1 **indietro** sulla periodicità diversa dal
  listino, aggiornate nello stesso giro;
* giro 1a (2026-12-16): `gestione-listini`, `distinta-dei-kit`, `unita-di-misura`, `modello-documento-di-vendita` §10 e
  `processi-pgagent-funzionali` aggiornate nello stesso giro. Nominano ancora il job che scrive CHIUSA, perché c'è
  fino al 1b: le due righe si tolgono lì. `gestione-ordini`, `gestione-preventivi` e `gestione-offerte-commerciali`
  **coerenti**: non descrivono lo stato di una versione finita;
* giro 1b (2026-12-16): `gestione-listini`, `processi-pgagent-funzionali`, `modello-documento-di-vendita` e
  `processi-automatici-classe-e-identita` **indietro** sulla chiusura del job, aggiornate nello stesso giro;
  `gestione-offerte-commerciali` **indietro** sul codice della versione non attiva (in bozza o finita), aggiornata;
  `gestione-preventivi` **indietro** sul registro delle chiusure (nominava la versione di listino), aggiornata nella revisione;
  `distinta-dei-kit`, `pgtap-come-si-scrive-un-test` e `gestione-code-di-lavoro` **coerenti**;
* giro 2 (2026-12-17): `gestione-contratti` e `gestione-listini` **indietro** (era previsto: è il cambio di modello di D-9), riscritte nello
  stesso giro; `gestione-offerte-commerciali` e `cruscotti-fatturazione` (i motivi di un canone fermo) **indietro**, aggiornate. Coerenti:
  `gestione-commesse`, `fatturazione`, `configurazione-liste`, `processi-pgagent-funzionali`, `automazione-db`,
  `modello-documento-di-vendita`, `righe-del-documento`. Le altre trovate dallo script condividono solo oggetti che il giro legge;
* R-G2-1 e R-G2-2 (2026-12-18, sugli oggetti `ui.lista_colonna`, `documenti.template_documenti_versioni`, `vendite.offerte_commerciali`
  e le due viste delle liste): `configurazione-liste`, `gestione-contratti`, `documenti-e-stampe` e `storicizzazione-tabelle`
  **coerenti**; `gestione-offerte-commerciali` §8.3 **indietro** con R-G2-2, si aggiorna col suo changeSet (§17.12);
* `automazione-db` (aggiunta il 2026-12-15): **coerente**. Cita solo la tabella
  `dbops.automazione_chiusura_scadenze`, che resta per contratti e preventivi.

---

## 0. Il piano da percorrere

**Fase 1 — L'analisi**
- [x] Il modello deciso da Tid (2026-12-13, §1)
- [x] Il censimento lato DB e la verifica dei rischi (2026-12-13, §3, §4)
- [x] L'analisi critica: il censimento riletto sul catalogo e corretto (2026-12-15, §3.2, §3.4, §4)
- [x] D-3 (il nome) e D-4 decise (2026-12-15, §6)
- [x] D-1, D-2, D-5, D-6 decise (2026-12-15, §6)
- [x] Il resto di D-3 deciso (2026-12-15, §6)
- [x] R-1, il censimento applicativo (team BE/FE, 2026-12-15, §10)
- [x] D-7 e D-8 (Tid, 2026-12-15, §10.4)
- [x] L'analisi critica dopo R-1 (2026-12-16, §11)
- [x] Il giro in due tempi e la parola «finita» (Tid, 2026-12-16, §11.6)
- [x] D-9, il contratto segue il listino (Tid, 2026-12-16, §11.7)
- [x] D-8 nella forma del §11.2 (Tid, 2026-12-16)
- [x] D-9 contro la generazione delle attività (2026-12-16, §11.8)
- [x] Le due decisioni del §11.8 (Tid, 2026-12-16)
- [x] Le decisioni rilette dopo D-9 (2026-12-16, §12)
- [x] P-1 … P-4 (Tid, 2026-12-16, §12.4)
- [x] B-1 … B-3, le regole dei prezzi bloccati (Tid, 2026-12-16, §12.5)
- [x] R-2, i lettori della versione sul contratto (team BE/FE, 2026-12-16, §14.2)

**Fase 1-bis — Il giro 0, il primo passo (§11.9)**
- [x] Il pgTAP che riproduce lo sconto mancante, rosso prima della correzione (2026-12-16)
- [x] Il prezzo dei canoni con lo sconto globale del contratto (2026-12-16, §12.6)
- [x] Il prezzo del listino convertito alla periodicità della riga (P-1, §12.4), col suo pgTAP rosso prima (2026-12-16)
- [x] L'apply di `20261216-01` … `-05` e la doc autogenerata (Tid, 2026-12-16)
- [x] I pgTAP del perimetro come app, a partire da `vendite/test-canoni-sconto-e-periodicita-v1` (Tid, verdi il 2026-12-16)
- [x] R-3, il riallineamento col contratto esplicito (team BE/FE, 2026-12-16, §14.1)
- [x] Le attività già generate senza sconto o con la periodicità sbagliata: **non si censiscono**, sono dati di sviluppo (Tid, 2026-12-18)

**Fase 2 — Il giro 1a, aggiunge (§13)**
- [x] I pgTAP che costruiscono i casi del §4 e del §11.1 (2026-12-16)
- [x] I lettori dalla data (§3.2) e il guard della versione ferma (2026-12-16)
- [x] Lo stato visibile (D-4) (2026-12-16)
- [x] La riapertura dell'ultima finita, coi controlli sulle righe e il blocco del listino (D-2, §11.5) (2026-12-16)
- [x] I messaggi e i valori che portano il codice dello stato (D-5) (2026-12-16)
- [x] Il prezzo dei componenti col periodo del legame, e il legame allungato (D-8, §11.2) (2026-12-16)
- [x] Il ritiro di `chk_listini_versioni_chiusa_con_fine` (2026-12-16)
- [x] Le guide e le pagine `manual/` (§5) (2026-12-16)
- [x] La verifica critica del giro, col `20261216-29` (2026-12-16)
- [x] L'apply di `20261216-10` … `-29` coi due CSV, e la doc autogenerata (Tid, 2026-12-16)
- [x] I pgTAP del perimetro (Tid, verdi il 2026-12-16, §13.4)

**Fase 2-bis — Il giro 1b, toglie (dopo la Fase 3, §11.3)**
- [x] La ricognizione sul catalogo dopo il giro 1a (2026-12-16, §15)
- [x] La conversione delle versioni CHIUSA, il ritiro di CHIUSA, del passaggio, del verbo e della riga del job col suo bersaglio (2026-12-16)
- [x] L'esclusione sul solo stato attivato, col registro dell'automazione (2026-12-16)
- [x] L'helper pgTAP, la riga 1156 della lista 112, la descrizione «Attivata» (D-3) (2026-12-16)
- [x] Il ritiro di `stato_versione` da `vendite.fn_prezzi_legame_oltre_la_fine` (2026-12-16)
- [x] La bonifica dei prezzi dei componenti, ripetuta (§13.3) (2026-12-16)
- [x] I pgTAP, le guide e le pagine `manual/` (2026-12-16)
- [x] L'apply di `20261216-48` … `-57` coi nove CSV (Tid, 2026-12-16), e la doc autogenerata (2026-12-17)
- [x] I pgTAP del §16.3, verdi su dbdev (2026-12-17)
- [x] Le ricadute BE/FE del §16.5 (2026-12-17, §16.6)

**Fase 3 — Il giro BE/FE**
- [x] La metà applicativa di R-1 e del giro 1a (§10.5, §13.5), coi test verdi (2026-12-16, §14.1)
- [x] Lo smoke `smoke-test-listini-v5.sh`, verde (2026-12-16, §14.3)
- [x] Il giro a video (§14.3): ➡️ nel copione `collaudo-in-app-listini-e-prezzi` §8 (2026-12-18)

**Fase 3-bis — Il giro 2, il contratto segue il listino (D-9, §11.7, §11.8)**
- [x] I pgTAP dei cinque casi del §11.8 (2026-12-17, §17)
- [x] Versione, quote e periodicità per ogni periodo; lo scarto «listino mancante»; lo storno sul pezzo com'era (2026-12-17, §17)
- [x] I mesi scoperti che non si perdono, l'attivazione alla data d'inizio, l'articolo uscito dal listino (§12.2, punti 1, 3, 4) (2026-12-17, §17)
- [x] I prezzi bloccati: colonna, congelamento solo per chi la sceglie, push dell'offerta, pgTAP (§12.5) (2026-12-17, §17)
- [x] L'avviso dei contratti che restano senza prezzi (P-3): la funzione e la scadenza (2026-12-17, §17); a video dal 2026-12-17 (§17.9)
- [x] Il ritiro della versione fissata sugli altri contratti (2026-12-17, §17)
- [x] Le guide `gestione-contratti`, `gestione-offerte-commerciali`, `gestione-listini`, `cruscotti-fatturazione` e le pagine `manual/` (2026-12-17)
- [x] L'apply di `20261217-01` … `-26` coi due CSV, e la doc autogenerata (Tid, 2026-12-17)
- [x] I pgTAP del §17.4 verdi (Tid, 2026-12-17)
- [x] D-10, il prezzo con cui si confronta un'eccezione di riga: il listino, come oggi (Tid, 2026-12-17, §17.6)
- [x] La metà BE/FE da R-2 e dal §12.5 (2026-12-17, §17.9)
- [x] R-G2-1, la colonna «Prezzi bloccati» nelle due liste: i CSV, provati sullo scratch (2026-12-18, §17.12)
- [x] D-11 (a) e D-12, la forma e il testo della frase nell'offerta stampata (Tid, 2026-12-18, §17.12)
- [x] R-G2-2, la frase nello standard dell'offerta, coi pgTAP e la guida §8.3, provata sullo scratch (2026-12-18, §17.13)
- [x] L'apply di `20261217-32` e dei CSV di R-G2-1, i pgTAP del §17.13 (Tid, 2026-12-18)
- [x] Il builder dell'offerta in forma 4 e le chiavi i18n (team BE/FE, 2026-12-18, §17.15); la colonna a video nel collaudo §8.6
- [x] L'SQL delle copie degli emittenti (Tid, 2026-12-18, §17.13)

**Fase 4 — La chiusura**
- [x] I pgTAP del perimetro verdi come app, la suite alla chiusura: la verifica è fatta, la dichiara Tid alla chiusura (2026-12-18)
- [x] Il brief in `work-done/2026/`, la riga di `PROJECT_CONTEXT` tolta (2026-12-18)
- [x] I residui: il §17.8 in un brief nuovo, `brief-db-canone-due-pezzi-nello-stesso-mese` (Tid, 2026-12-18); il censimento della Fase 1-bis non si fa

---

## 1. Il modello (Tid, 2026-12-13)

Una versione di listino è un **periodo di prezzi**. Per quel periodo vale, e fuori non vale: lo dicono le sue
date (`valido_dal`, `valido_al`), non uno stato. «Attiva» e «chiusa» non sono due fatti distinti dalle date:
una versione è in vigore oggi, sarà in vigore, oppure è finita.

Resta **una** distinzione che le date non sanno dire: la **bozza**. Una bozza ha già le sue date, ma i suoi
prezzi non sono in uso. Li mette in uso un atto: l'attivazione (`vendite.fn_attiva_versione_listino`),
che chiede l'azione `attiva_listino`, i controlli dell'attivabile (almeno un prezzo, la periodicità di ogni
quota fissa a canone), dà la fine validità alle versioni precedenti che si sovrappongono e da lì blocca le
righe. Gli stati diventano due: **BOZZA → ATTIVA**, con ATTIVA che vuol dire «attivata».

La versione in vigore a una data è quella attivata la cui validità **contiene** la data, ed è già così oggi
(`vendite.fn_listino_versione_in_vigore`). ⚠️ Non è la versione con l'inizio più alto: una versione attivata
per il mese prossimo ha l'inizio più alto e oggi non vale ancora.

### 1.1 Perché ATTIVA resta, e non basta il vuoto (Tid, 2026-12-15)

Confermato dopo aver valutato le alternative. Il criterio: uno stato serve quando registra un fatto che gli
altri dati non dicono. CHIUSA ripete `valido_al`; ATTIVA registra un atto, l'attivazione.

* **Scartato: lo stato vuoto al posto di ATTIVA.** Il vuoto vorrebbe dire sia «attivata» sia «stato mai
  scritto», e un errore metterebbe prezzi in uso. La matrice (con l'azione `attiva_listino`) e la scrittura
  comune (`script.fn_doc_scrivi_stato`) vogliono uno stato d'arrivo, e i lettori che uniscono il vocabolario
  perderebbero la versione attivata.
* **Scartato: la bozza senza date.** Le date servono prima dell'attivazione (unità di misura nel periodo,
  componenti del clone, anteprima delle versioni da chiudere), `valido_al` vuota vuol già dire «senza fine», e
  scrivere una data diventerebbe l'atto che mette i prezzi in uso.
* **Non si estende** a contratti e preventivi: i loro stati scritti dal job non si toccano in questo brief.
* Un **ritiro** (un atto con motivo e autore, diverso dalla scadenza) sarebbe un fatto nuovo e meriterebbe uno
  stato suo. Oggi il modello non lo prevede.

## 2. Che cosa revoca

* **La L-2 del 2026-10-28** (`work-done/2026/brief-modello-documento-vendita.md` §16.3): CHIUSA restava uno stato
  scritto da un passaggio di processo, col verbo `vendite.fn_chiudi_versioni_listino_scadute` chiamato dal job,
  e l'alternativa «CHIUSA derivata dalla data» era scartata perché «lo stato non è più un dato, e l'esclusione e
  il CHECK cambiano significato». Il censimento del §3 mostra che nessun prezzo legge quel dato: la scelta del
  prezzo guarda solo «non in bozza» e la data. L'esclusione e il CHECK si riscrivono (§3.1).
* **La L-1 resta**: lo stato è una colonna d'id verso il vocabolario, e l'esclusione è scritta sugli id del seed.
* **La regola dell'esclusione estesa a CHIUSA il 2026-09-28** (`brief-db-liste-righe-documento` §8.15: una
  versione chiusa vale ancora per il suo periodo) è coerente col modello nuovo: è il motivo per cui conta la
  data e non lo stato.

## 3. Il censimento lato DB (catalogo di dbdev, 2026-12-13)

### 3.1 La struttura

| Oggetto | Oggi | Domani |
| --- | --- | --- |
| `config.stati_doc_listino_versioni` | BOZZA (1, iniziale), ATTIVA (2), CHIUSA (3, terminale) | BOZZA e ATTIVA, quest'ultima con descrizione «Attivata» (D-3). La riga 3 si cancella (§11.2: `DELETE` forward-only), dopo la conversione delle righe che la usano |
| `config.transizioni_stati_listino_versioni` | BOZZA → ATTIVA (`attiva_listino`), ATTIVA → CHIUSA (di processo) | la sola BOZZA → ATTIVA. La riga 2 si cancella (`DELETE` forward-only) prima della riga 3 del vocabolario, che la tiene con la FK |
| `chk_listini_versioni_chiusa_con_fine` | CHIUSA ⇒ `valido_al` | si ritira |
| `ex_listini_versioni_no_overlap` | `attivo AND stato IN (2, 3)`, dal CSV `dbops/automazione_overlap.csv` (nasce da `ci_apply`, §11.5) | `attivo AND stato = 2`, cambiando il predicato nel CSV |
| `dbops.automazione_chiusura_scadenze`, riga 1 | il job chiude le versioni scadute | si cancella dal CSV; il job resta per contratti e preventivi |
| `vendite.fn_chiudi_versioni_listino_scadute` | il verbo del job | si ritira |
| `E_LISTINO_VERSIONE_CHIUSA_DATE_IMMUTABILI` | già obsoleto dal 2026-10-28 (`20261028-09`) | resta com'è |

`codice_interno` del vocabolario è bloccato (`trg_stati_doc_listino_versioni_a03_lock_columns_upd`): il codice
ATTIVA non si rinomina (D-3).

### 3.2 I lettori

⚠️ Corretto il 2026-12-15 sui corpi vivi: la riga di `catalogo.fn_articolo_righe_vive_non_ammesse` era sbagliata,
e mancava `vendite.fn_listini_attivi_uom_non_convertibili`.

| Lettore | Che cosa legge oggi | Domani |
| --- | --- | --- |
| `vendite.fn_listino_versione_in_vigore` | non bozza + data | invariato |
| `vendite.fn_listino_ha_storia` | non bozza | invariato |
| `vendite.fn_check_listino_provenienza_emittente`, `vendite.fn_listini_in_scadenza_senza_successore`, `script.fn_check_versione_listino_eliminabile`, `vendite.fn_resolve_prezzo_listino_v2_esito` | `iniziale` | invariati |
| `vendite.fn_attiva_versione_listino` | lo stato d'arrivo `'ATTIVA'` per codice | invariato: tiene il codice, dichiarato nel COMMENT (D-3) |
| `vendite.fn_versioni_listino_da_chiudere` | `'ATTIVA'` | non bozza (quelle che si sovrappongono e non sono finite: D-1) |
| `vendite.trgfn_listini_versioni_guard_per_stato` | ATTIVA: libera la sola `valido_al`; CHIUSA: niente | non bozza e non finita: la sola `valido_al`; finita e ultima del listino: la sola `valido_al`; finita con una versione successiva: niente (D-2) |
| `vendite.trgfn_listini_versioni_guard_transizione_stato` | il ramo `'CHIUSA'` (fine validità passata), il ramo `'ATTIVA'` (l'attivabile) | il ramo CHIUSA si ritira; il ramo dell'attivazione dal vocabolario |
| `script.fn_check_versione_listino_chiudibile` | stato `'ATTIVA'` | non bozza, e non finita oppure finita e ultima del listino (D-2) |
| `script.fn_check_listino_riga_scrivibile`, `script.fn_check_listino_riga_rettificabile` | stato `'CHIUSA'` | finita (stessi codici e motivi: D-5) |
| `script.fn_check_listino_congelabile` | la versione fissata dell'offerta dev'essere `'ATTIVA'` | non bozza e non finita (D-5) |
| `catalogo.fn_articolo_righe_vive_non_ammesse` | ramo del listino: il solo `<> 'CHIUSA'` (la validità aperta o futura è il filtro del ramo delle promo) | non finita: il predicato si **aggiunge**. Togliere soltanto lo stato renderebbe vive le righe delle versioni finite, che fermerebbero `catalogo.fn_articolo_correggi_struttura` senza rimedio. La bozza resta viva, come oggi |
| `vendite.fn_listini_attivi_uom_non_convertibili` (la legge `catalogo.trgfn_uom_guard_listini_attivi`) | `'ATTIVA'` | non bozza e non finita. Senza, una versione finita con un prezzo già scoperto fermerebbe la chiusura di una conversione, e il rimedio del messaggio («chiudere prima quelle versioni») non esisterebbe |
| `vendite.vw_listini_versioni_azioni` | dai `fn_check_*` qui sopra | invariata |
| `dbops.fn_pgtap_porta_a_stato`, `dbops.fn_pgtap_crea_listino` | portano a ATTIVA e CHIUSA | CHIUSA si ritira dagli helper |

Il predicato «finita» lo leggono almeno sei lettori: per la regola del 2 nasce come building block (D-1).

**I COMMENT.** Circa 25 oggetti nominano CHIUSA nel COMMENT parlando del listino, anche fuori da questa tabella
(per esempio `vendite.fn_rettifica_riga_listino`, `vendite.fn_documento_listino_operativo`,
`vendite.trgfn_listini_guard_spegnimento_storia`, `vendite.vw_listini_righe_azioni`, la colonna di stato della
tabella). Si cercano in `pg_description` e si allineano nel giro 1.

### 3.3 I pgTAP da rivedere

`dbops/test-fn-apply-chiusura-scadenze-v1`, `dbops/test-fn-pgtap-crea-listino-v1`,
`dbops/test-fn-pgtap-porta-a-stato-v1`, `vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1`,
`vendite/offerte_commerciali/test_offerte_commerciali_state_machine`, `vendite/test-fn-chiudi-clona-versione-listino-v1`,
`vendite/test-fn-elimina-versione-listino-v1`, `vendite/test-fn-resolve-prezzo-listino-v2-bundle-prioritario-v1`,
`vendite/test-guard-esclusione-figlio-bundle-v1`, `vendite/test-listino-kit-e-periodicita-v1`,
`vendite/test-listino-rettifica-riga-v1`, `vendite/test-listino-riga-scrivibile-v1`,
`vendite/test-listino-spegnimento-storia-v1`, `vendite/test-listino-stati-dal-vocabolario-v1`,
`vendite/test-listino-uom-periodo-v1` (aggiunto il 2026-12-15: il caso della versione finita),
`vendite/test-listino-variazione-percentuale-v1`, `vendite/test-listino-versione-al-modello-v1` (il test 4
asserisce l'intero registro delle chiusure), `vendite/test-listino-versione-in-vigore-v1`, `vendite/test-vw-dash-aperto-v1`.

### 3.4 I seed

`80_data/sql/config/stati_doc_listino_versioni.csv` (riga 3), il CSV della matrice (riga ATTIVA → CHIUSA),
`80_data/sql/dbops/automazione_chiusura_scadenze.csv` (riga 1), `80_data/sql/dbops/automazione_overlap.csv`
(il predicato).

Aggiunti il 2026-12-15:
* `80_data/sql/dbops/processi_bersagli.csv`, riga 2 (il listino fra i bersagli del processo
  `chiusura_scadenze_daily`, «ATTIVA -> CHIUSA»): si cancella con la riga 1 del registro delle chiusure;
* `80_data/sql/config/stati_doc_listino_versioni.csv`, riga 2: la descrizione «Attivata» (D-3);
* `80_data/sql/ui/lista_colonna.csv`, riga 1156 (la colonna `stato` della lista 112): segue D-4;
* `80_data/sql/config/messaggi_errore.csv` e `codici_errore.csv`: i messaggi di D-5.

Le righe tolte da un CSV vogliono anche il `DELETE` (§11.2): il mirror non cancella.

Fatto datato, non motivo: il 2026-12-13 su dbdev le versioni sono 8 BOZZA, 235 ATTIVA, 10 CHIUSA, tutte e 10
con la fine passata; nessuna ATTIVA con la fine già passata.

## 4. Togliere ATTIVA/CHIUSA crea problemi? La verifica (2026-12-13)

Nessun punto blocca. Sette chiedono una regola scritta (il 5 corretto, il 6 e il 7 aggiunti il 2026-12-15).

1. **Quando una versione finita resta ferma.** Oggi una CHIUSA non si tocca. Ma fra la scadenza e il passaggio
   del job la versione è ancora ATTIVA, e il guard per stato le lascia cambiare `valido_al`, con una fine nuova
   da oggi in avanti (`fn_check_versione_listino_chiudibile`). Col modello nuovo la regola si scrive sulle date
   (D-2): se dopo c'è un'altra versione attivata, la finita è ferma; se è l'ultima del listino, la sua fine si
   può spostare. Conta la fine **di prima** (`OLD`): un'attivazione con decorrenza passata dà alla versione
   precedente, non ancora finita, una fine già passata, e deve poterlo fare.
2. **La data che decide è la data operativa.** «Finita» vuol dire `valido_al < script.fn_data_operativa()`,
   la stessa domanda del job di oggi. La data operativa è il giorno nel fuso dell'azienda, letto da `now()`: non
   torna indietro, quindi una versione finita non torna in vigore da sé (D-1). Fa eccezione un cambio del fuso
   aziendale, che è un parametro e può spostare il giorno di uno.
3. **L'offerta che congela una versione.** Oggi `fn_check_listino_congelabile` rifiuta una versione fissata che
   non è ATTIVA. La versione finita ma non ancora chiusa dal job passa, e la versione futura passa. Col modello
   nuovo si rifiuta la bozza e la versione finita: la futura passa ancora, la finestra si chiude (D-5).
4. **Il fatto «chiusa il» nello storico.** Oggi il job scrive lo stato, e quella scrittura lascia una riga nello
   storico della tabella. Domani non c'è una scrittura: resta quella della fine validità, quando è stata messa
   (dall'operatore o dall'attivazione della versione dopo). Nessun lettore DB legge la riga del job; quelli
   applicativi li cerca R-1.
5. **Le righe CHIUSA esistenti** vanno portate ad ATTIVA prima di cancellare la riga 3 del vocabolario (FK).
   ⚠️ Corretto il 2026-12-15: **dalla porta del modello non si può**. La matrice non ha il passaggio, e anche
   aggiungendolo il guard verso ATTIVA chiede i controlli dell'attivabile, regole di oggi su una versione storica.
   Il controesempio su dbdev (2026-12-15): la versione 58 non li passa (`E_LISTINO_VERSIONE_SENZA_RIGHE`).
   Proposta: un changeSet una tantum del proprietario che, nella sua transazione, sospende i due trigger dello
   stato (`trg_listini_versioni_a05_stato_solo_dal_verbo_upd`,
   `trg_listini_versioni_a10_guard_transizione_stato_upd`), converte le righe e li riaccende. È idempotente, e
   su un database ricostruito da zero non trova righe. L'ordine: conversione, `DELETE` della riga 2 della
   matrice, `DELETE` della riga 3 del vocabolario; va provato da zero (§11.14). L'esclusione non si oppone: oggi
   copre già tutti e due gli stati.
6. **La bozza con la fine già passata.** Nessun controllo ne vieta l'attivazione, e con D-6 resta ammessa con
   una conferma. Nasce finita: una data sbagliata si corregge solo se è l'ultima versione del listino (D-2).
7. **La versione finita che si riapre** (conseguenza di D-2). Spostare avanti la fine rimette in uso i suoi
   prezzi, e li dà anche ai giorni fra la vecchia fine e oggi. Nel frattempo quei prezzi non erano «vivi»
   (§3.2): la struttura di un articolo o una conversione di unità possono essere cambiate senza che la versione
   le fermasse. La riapertura deve quindi rifare sulle righe i controlli che la versione finita non faceva più.
   Quali, e con quale funzione, si definisce nel giro 1.

Non sono problemi:
* la scelta del prezzo, la storia del listino, l'eliminazione e la provenienza leggono già «bozza sì o no»;
* il presidio dello stato terminale sul vocabolario (`script.trgfn_doc_terminale_senza_uscita_manuale`)
  vieta solo un'uscita a mano da un terminale, e non pretende che un terminale esista;
* il job delle scadenze gira per righe del registro: tolta quella del listino, contratti e preventivi
  restano com'è.

## 5. Le guide e la documentazione

* `guide/gestione-listini.md`: il ciclo degli stati, «Come finisce un listino», «Lo stato di una versione»,
  «Che cosa si cambia in ogni stato» (bozza, attivata in vigore, finita).
* `guide/processi-pgagent-funzionali.md`: la riga del listino nel job delle scadenze.
* `guide/modello-documento-di-vendita.md` §10: la riga «Versione di listino».
* `guide/unita-di-misura.md`: la regola del catalogo che cambia sotto un listino attivato.
* Le pagine `manual/` dei lettori del §3.2 che cambiano, e del verbo che si ritira.

## 6. Decisioni di Tid (2026-12-15)

* ✅ **D-3, il nome dello stato.** Il codice resta `ATTIVA` (è bloccato) e vuol dire solo «non è più una bozza».
  La descrizione diventa **«Attivata»**: «Attiva» fa pensare a «in vigore oggi», mentre la versione può essere
  futura o finita.
* ✅ **D-4, lo stato visibile.** L'operatore vede lo stato calcolato dal DB: **in bozza, futura, in vigore,
  finita**. Il team BE/FE lo legge invece del codice dello stato. ⚠️ Non basta il building block di D-1, che dice
  solo «finita»: serve una sede sua, che legga anche la bozza e l'inizio. Da definire nel giro 1 come si mostra
  una versione spenta (`attivo = false`), che non è mai in vigore.
* ✅ **D-1, quando una versione è finita.** `valido_al < script.fn_data_operativa()`, la domanda del job di oggi,
  in un building block solo, letto da tutti i lettori del §3.2. La firma prende una **data**, come
  `script.fn_e_obsoleto(date)`, e non la versione: falso se la data manca, mai NULL. Lo stesso confronto è già
  scritto per contratti e preventivi: si portano sul building block in un altro giro, non in questo.
* ✅ **D-2, la versione finita.** È ferma **se il listino ha una versione successiva**. Se non ce l'ha, la sua
  fine si può spostare, e la versione torna in vigore. Esempio: una versione finita il 2026-12-15 si può
  prolungare finché nessun'altra versione parte dopo. Come si applica:
  * «successiva» è una versione **attivata** dello stesso listino che inizia dopo. Una bozza non conta, perché
    i suoi prezzi non sono in uso; una versione futura conta;
  * si cambia la sola `valido_al`, con la regola di oggi sulla fine nuova (da oggi in avanti). I prezzi restano
    fermi finché la versione è finita;
  * la riapertura rifà i controlli sulle righe (§4.7).
* ✅ **D-5, i codici e i motivi.** I codici restano, «chiusa» resta la parola giusta per l'operatore. Alcuni
  messaggi ricevono lo stato come **segnaposto** e su una versione finita direbbero «ATTIVA»: si correggono i
  `valori` passati e, dove serve, il testo:
  * `E_LISTINO_VERSIONE_NON_CHIUDIBILE` («è ATTIVA: si chiude solo una versione attiva»). Per una versione finita
    e ferma anche il motivo cambia, da `VERSIONE_NON_ATTIVA` a `VERSIONE_CHIUSA`, e il testo dice che c'è una
    versione successiva;
  * `E_RIGA_LISTINO_VERSIONE_CHIUSA` («una versione con stato ATTIVA»);
  * `E_LISTINO_VERSIONE_CAMPO_NON_MODIFICABILE` («è ATTIVA: il campo valido_al non si può più cambiare»);
  * `E_OFFERTA_EMISSIONE_VERSIONE_LISTINO_NON_ATTIVA` («non e' ATTIVA»);
  * `E_VENDITE_LISTINO_VERSIONE_OVERLAP`: suggerisce di chiudere la vecchia, impossibile se è finita.
* ✅ **D-6, la bozza con la fine già passata.** Si può attivare: serve a ricostruire i prezzi di un periodo
  passato. Chiede una conferma esplicita a video.
* ✅ **D-3, il resto: come oggi.**
  * `terminale` su ATTIVA resta `false`: il listino è in uso, non concluso, e il presidio ammette uno stato senza
    uscite che non sia terminale;
  * il verbo dell'attivazione tiene il codice `'ATTIVA'`, come scrittore unico, e lo dichiara nel suo COMMENT.
    Scartato: leggerlo dalla matrice come unico passaggio da BOZZA, perché è una lettura per posizione, che il
    `20261031-05` scarta per gli altri documenti.

## 7. Il giro 1 (da scrivere, dopo R-1 e il via di Tid)

⚠️ Diviso in due il 2026-12-16: che cosa va nel 1a e che cosa nel 1b lo dice il §11.3.

1. pgTAP che costruiscono i casi: la versione finita che non si riapre se ce n'è una successiva e si
   riapre se è l'ultima (anche con una bozza dopo, e con righe non più ammesse), la finestra prima
   del job che non c'è più, la versione futura che resta congelabile, la conversione delle righe CHIUSA (anche di
   una versione che oggi non sarebbe attivabile), l'attivazione con decorrenza passata, le righe di una versione finita che non sono
   vive, la conversione di unità che si chiude con una versione finita.
2. Il building block di D-1, e i lettori del §3.2 su di lui; lo stato visibile di D-4; i messaggi di D-5.
3. La conversione delle righe CHIUSA (§4.5), il ritiro della riga ATTIVA → CHIUSA, della riga 3 del
   vocabolario, del CHECK, del verbo, della riga del registro e del suo bersaglio (§3.4); il predicato dell'esclusione nel CSV.
4. Gli helper pgTAP e i test del §3.3.
5. Le guide e le pagine `manual/` (§5).

## 8. Richiesta al team BE/FE

✅ Risposta il 2026-12-15: §10.

* **R-1. Censisci i lettori dello stato della versione di listino che contano su CHIUSA, o su «ATTIVA vuol dire
  in vigore».** Già noti: la lista delle versioni (lista 112, filtri e ordinamento sullo stato, l'etichetta
  dello stato CHIUSA), le capability della versione, la chiusura programmata a video. Il censimento non si
  ferma a questi: è dove i lettori mancanti arrivano uno alla volta. Il risultato torna al team DB tutto
  insieme, prima del giro 1, con quello che il BE/FE chiede al DB.
  Dal 2026-12-15 è deciso (D-4) che lo stato visibile lo calcola il DB, con quattro valori: il censimento dica
  dove serve (lista 112, coi suoi filtri e il suo ordinamento, dettaglio, altre liste) e in che forma.
  Sono decise anche la conferma a video per attivare una bozza con la fine già passata (D-6) e la fine validità
  modificabile su una versione finita, se è l'ultima del listino (D-2): il censimento dica che cosa serve dal DB.

## 9. Garanzie ritirate

| Oggetto | Che cosa garantiva ai lettori | Lettori lato DB | Esito |
| --- | --- | --- | --- |
| lo stato CHIUSA, con `chk_listini_versioni_chiusa_con_fine` e il ramo CHIUSA del guard di transizione | «una versione CHIUSA ha la fine validità, ed è passata» | i lettori di `'CHIUSA'` del §3.2 | si adeguano: leggono la fine validità, cioè il fatto da cui la garanzia veniva |
| il job delle scadenze sul listino | «una versione con la fine passata, dopo la notte, non è più ATTIVA» | `fn_check_listino_congelabile`, `fn_check_versione_listino_chiudibile`, il guard per stato, `fn_listini_attivi_uom_non_convertibili` | si adeguano: leggono la data, senza la finestra (§4.3). La fine validità si può ancora spostare dopo la scadenza solo sull'ultima versione del listino (D-2, §4.1) |
| il guard 7 di `script.trgfn_listini_righe_comp_guard_coerenza_bom`, ritirato col `20261216-22` | «il periodo del prezzo di un componente sta dentro quello della versione» | `fn_resolve_prezzo_listino_v2_esito`, `fn_contratto_kit_componenti`, `fn_espandi_listino_versione`, `fn_contratti_addebiti_maturati_con_provenienza`, `fn_check_esclusione_articolo_documento`, `fn_prezzi_legame_oltre_la_fine`, `fn_check_versione_listino_eliminabile`, `fn_elimina_versione_listino`, `fn_check_versione_listino_attivabile` | i primi cinque non ne dipendono: passano dalla versione, che dice quando vale. `fn_prezzi_legame_oltre_la_fine` si adegua: decide sull'inizio più tardo fra riga e versione. Le due dell'eliminazione non guardano il periodo. `fn_check_versione_listino_attivabile` ne dipendeva (contava come prezzo anche un componente il cui legame non tocca la versione): si adegua col `20261216-29` (Tid, 2026-12-16). Lato BE i tre lettori di `listini_repository` (conteggio, elenco, anteprima del kit) passano dalla versione: non ne dipendono |
| la scrittura dello stato CHIUSA nello storico | «c'è una riga di storico quando la versione si chiude» | nessuno | non ne dipende nessun lettore DB; quelli applicativi li censisce R-1 |

## 10. R-1, il censimento applicativo (team BE/FE, 2026-12-15)

Cercati in tutto `backend/` e `frontend/` il codice dello stato, le colonne della versione, i motivi e i codici
d'errore; letti i file trovati e, dove serviva, i corpi delle funzioni nella doc auto-generata. Niente è stato provato sul database.

### 10.1 I lettori che cambiano

| Lettore | Su che cosa conta oggi | Domani |
| --- | --- | --- |
| `listini_repository._SELECT_VERSIONE`, campo `chiusura_programmata` | `ATTIVA` con `valido_al` scritta: «il job la chiuderà» | attivata, **non finita**, con `valido_al` scritta |
| `listini_repository.VERSIONI_ORDER_COLUMNS["stato"]` | ordina per codice, in ordine alfabetico | ordina per lo stato visibile (R-DB-1) |
| `ListinoVersioniTab.vue`, cella dello stato | mostra il codice nudo (`ATTIVA`), col colore dal codice | lo stato visibile, tradotto |
| `ListinoVersioniTab.vue`, voce «Chiudi» | accesa solo su una ATTIVA | accesa anche sull'ultima versione finita (D-2): lì si chiama «Prolunga» |
| `VersioneDrawer.vue`, testata | il codice nudo | lo stato visibile |
| **`ChiusuraLegamePrezziDialog.vue`** (catalogo, non noto al §8) | mostra `stato_versione`, il codice nudo di `vendite.fn_prezzi_legame_oltre_la_fine` | lo stato visibile (R-DB-3) |
| `severity.js` (`STATO_VERSIONE_LISTINO_MAP`), `constants.js` (`STATO_VERSIONE_LISTINO`) | BOZZA, ATTIVA, CHIUSA | i quattro valori dello stato visibile; resta `ATTIVA`, che il cambio stato manda nel corpo |
| `ChiudiVersioneDialog.vue`, `fn_get_versione_close_defaults` | chiudono una versione in uso; su una fine passata propongono oggi | su una versione finita il dialogo dice che i prezzi tornano in uso, anche per i giorni scoperti, e non propone una data |
| `AttivaVersioneDialog.vue`, `anteprima_attivazione` | nessun avviso se la bozza è già finita | l'avviso con la conferma (D-6) |
| `listini_service._translate_integrity_error` | ripete a mano il testo di `E_VENDITE_LISTINO_VERSIONE_OVERLAP` | lo stesso testo nuovo di D-5 |
| testi it/en: `chiusura_programmata_al`, `azione_reason.versione_non_attiva`, `azione_reason.versione_chiusa`, `offerte…listino_versione_non_attiva` | «il job la chiude», «una chiusa non cambia più», «non è ATTIVA» | riscritti sulle date |

### 10.2 I lettori che non ne dipendono, e perché

* **Prezzi, offerte, contratti, commesse**: passano dalle funzioni del DB (`fn_listino_versione_operativa`,
  `fn_listino_versione_in_vigore`, il resolver), che leggono bozza e date. A video mostrano solo il codice della
  versione. Due commenti di `contratti_repository.py` nominano CHIUSA e si correggono.
* **I default della nuova versione** cercano le sole bozze: la bozza resta.
* **Il cambio di stato** ammette solo `ATTIVA`, e «Attiva» viene da `azioni_permesse`: invariati.
* **Clona, elimina, righe, rettifica, variazione**: portano il motivo del DB, senza leggere lo stato.
* **Lista listini e badge delle scadenze**: leggono `fn_listini_in_scadenza_senza_successore`.
* **La riga di storico del job**: nessun lettore applicativo.
* **Il pannello dei processi** mostra i bersagli che trova nel registro: tolta la riga, ne mostra uno in meno.
* **L'assistente AI** cerca i listini, non le versioni.
* **I filtri della lista 112 sullo stato** (§8) non esistono: il backend ha la sola ricerca sul codice della
  versione. Non se ne chiedono.

### 10.3 Che cosa serve dal DB

* **R-DB-1. Lo stato visibile**, leggibile per tutte le versioni di un listino in una query: un **codice** stabile
  (proposta: `IN_BOZZA`, `FUTURA`, `IN_VIGORE`, `FINITA`) e un **ordine** numerico per l'ordinamento. La traduzione la
  mette il FE. Nella risposta sarà un campo nuovo, `stato_visibile`: `stato` resta il codice del documento.
* **R-DB-2. La riga 1156 della lista 112 cambia dopo il BE**, non nel giro 1. Se `campo_sorgente` passasse prima a
  `stato_visibile`, la whitelist del backend non lo conoscerebbe: ordinamento rifiutato e
  `test_liste_configurabili_seed` rosso.
* **R-DB-3. `vendite.fn_prezzi_legame_oltre_la_fine` manca dal §3.2.** Restituisce `stato_versione`, il codice: una
  versione finita direbbe «ATTIVA». Serve lo stato visibile. L'esito (CHIUDE, TOGLIE, BLOCCA) legge la bozza e non
  cambia. Anche `vendite.fn_elimina_versione_listino` legge il codice, ma solo per il contesto dell'errore.
* **R-DB-4. Una chiave sua per «finita, con una versione successiva»** su «Chiudi» (D-5). `VERSIONE_CHIUSA` oggi
  ha la chiave `vendite.listini.azione_reason.versione_chiusa`, la stessa delle righe, dove la frase giusta è un'altra
  («i prezzi di una versione finita non si cambiano»). Proposta: `…azione_reason.versione_chiusa_con_successiva`.
* **R-DB-5. «Togli la fine» su una versione finita.** Il dialogo manda `valido_al` vuota e
  `fn_check_versione_listino_chiudibile` la ammette. D-2 parla solo di una fine «da oggi in avanti»: il giro 1 lo
  scrive. Proposta: ammessa, con gli stessi controlli della riapertura.
* **R-DB-6. Un test Django si rompe col giro 1**: `test_prezzo_riga_commessa_db` porta una versione a `'CHIUSA'` con
  `dbops.fn_pgtap_porta_a_stato`. Se l'helper perde CHIUSA, la CI della PR DB è rossa finché il BE non lo adegua.

**La versione spenta (D-4, da definire) non chiede un quinto valore.** Fuori dalla bozza `attivo` non si cambia
(`trgfn_listini_versioni_guard_per_stato`) e una bozza spenta non si attiva (`E_LISTINO_VERSIONE_SPENTA`): per le
strade di oggi una spenta è sempre una bozza, e si mostra «in bozza».

⚠️ **Fra il giro 1 e la metà BE/FE il video dice il falso**: le versioni convertite da CHIUSA appaiono «ATTIVA», con
l'icona «Chiusura programmata, poi il job la chiude». I due giri vanno portati su `Tito-dev` insieme.

### 10.4 Decisioni di Tid (2026-12-15)

* ⚠️ Dopo D-9 tocca anche i contratti attivi: §12.1, P-3.
* ✅ **D-7. L'attivazione chiude la versione precedente, come oggi**, anche quando la bozza è già finita. Le versioni di
  un listino sono periodi consecutivi: dopo la fine dell'ultima il listino non ha prezzi, e i documenti non ne
  prendono. Esempio: A vale dal 01/01/2025 senza fine; si attiva B, dal 01/03/2026 al 31/03/2026. A finisce il
  28/02/2026, e dal 01/04/2026 il listino non ha prezzi. Per riprendere i prezzi di A la si clona con inizio
  01/04/2026. `vendite.fn_versioni_listino_da_chiudere` non cambia su questo punto. Scartato: rifiutare
  l'attivazione di una bozza già finita che tocca una versione attivata.
* ⚠️ **D-8, superata dalla forma del §11.2**, confermata da Tid il 2026-12-16. Il difetto c'è; la correzione scritta qui sotto ne apre un altro.
  **I prezzi dei kit seguono la validità della versione.** Non possono finire in una data diversa dalla sua.
  Oggi il prezzo di un componente ha una fine propria, copiata dalla versione quando si scrive in bozza, e «Chiudi»
  sposta solo quella della versione. Esempio: versione con fine 30/06 prolungata al 31/12: dal 01/07 gli articoli
  semplici hanno il prezzo, i componenti dei kit no. Da correggere nel giro 1:
  * quando la fine della versione cambia (dal verbo «Chiudi» o dall'attivazione di un'altra versione), cambia
    nella stessa transazione anche quella dei prezzi dei componenti, sia in avanti sia indietro;
  * resta il limite della distinta: il prezzo di un componente non va oltre la fine del suo legame col kit (la FK
    temporale `fk_listrighe_comp_articoli_comp_temporal`);
  * da definire nel giro 1: il prezzo di un legame che comincia dopo la nuova fine, quando la versione si accorcia;
  * il pgTAP costruisce il caso prima della correzione. Il difetto è letto dai corpi, non ancora riprodotto.

### 10.5 La metà BE/FE (dopo il giro 1)

1. **BE**: `stato_visibile` in `_SELECT_VERSIONE` e nella whitelist dell'ordinamento; `chiusura_programmata` sulla
   versione non finita; `stato_visibile` d'arrivo nell'anteprima dell'attivazione, letto dopo il verbo e prima
   dell'annullamento (così la regola di D-6 resta nel DB e il FE mostra solo l'avviso, che dice da quale giorno il listino non ha prezzi); i default di «Chiudi» senza
   data su una finita; il testo dell'overlap; policy e ripieghi degli errori rigenerati.
2. **FE**: cella, testata e dialogo del catalogo sullo stato visibile; «Prolunga»; l'avviso con conferma nel dialogo
   di attivazione; mappa dei colori, costanti, testi it/en.
3. **Test**: `test_prezzo_riga_commessa_db`, `test_listino_versione_modello_db`, `test_listini_service`, gli spec di
   `ListinoVersioniTab` e `ChiusuraLegamePrezziDialog`, lo smoke `smoke-test-listini-v5.sh` (§28g). Casi da costruire:
   finita ultima, finita con successiva, futura, bozza già finita.
4. **Documenti**: `api_listini.md` (§3, §3.6-bis, §3.7), `modello-contratti.md`, `api_catalogo.md`, il catalogo BB FE
   (voce `statoVersioneListinoSeverity`, con l'indice rigenerato), `frontend-standards.md` §«Transizione a stato
   terminale con data», che porta il listino come esempio e non lo sarà più.

## 11. L'analisi critica dopo R-1 (sessione DB, 2026-12-16)

Riletti sul catalogo di dbdev i corpi nominati nel §10. Le prove del §11.1 girano in una transazione annullata, con
una fixture costruita.

### 11.1 D-8 riprodotta, e il caso che la correzione rompe

`listini_righe` non ha date: il prezzo di un articolo semplice vale finché si legge la sua versione.
`listini_righe_componenti` ha un periodo suo, e i lettori filtrano `validita @> data` anche quando la versione è
**fissata** da un contratto. Un contratto attivo tiene la sua versione anche dopo la fine di questa
(`script.fn_check_listino_congelabile`; `modello-contratti.md` §3: «cambi futuri del listino non toccano il contratto»).

| Caso provato | Articolo semplice | Componenti del kit |
| --- | --- | --- |
| **A.** Contratto fissato su VA, senza fine; si attiva VB e VA finisce. Data dopo la fine di VA | prezzo di VA | **prezzo di VA: oggi è giusto**, perché la fine dei componenti resta aperta |
| **B.** Versione fissata con la fine scritta già in bozza, data dopo la fine | prezzo della versione | **sbagliato già oggi**: un componente senza riga sua non ha prezzo (`E_LISTINO_VERSIONE_NON_ATTIVA`), uno con la riga prende 110 (articolo sciolto) invece di 80 (nel kit), senza errore |
| **C.** Versione prolungata con «Chiudi», data dentro la parte nuova (il difetto di D-8) | prezzo della versione | come B: `E_PREZZO_LISTINO_RIGA_NON_TROVATA`, oppure 110 invece di 80 |
| **D.** Bozza allungata dopo aver scritto i prezzi del kit | segue | la fine dei componenti resta quella vecchia. D-8 non nomina questa strada |

⛔ **D-8 com'è scritta porta il caso A nel caso B**: se l'attivazione di VB accorcia anche i componenti di VA, ogni
contratto attivo fissato su VA perde i prezzi dei kit dal giorno dopo.

### 11.2 Proposta per D-8: il prezzo di un componente porta il periodo del legame, non quello della versione

È lo stesso principio del §1: la fine della versione sta scritta in un posto solo, la versione. Il periodo del
componente dice solo quando il componente sta nel kit. Quando la versione finisce, il kit finisce con lei, perché la
versione non viene più scelta, come per un articolo semplice. L'intento di D-8 è rispettato, e i casi A, B, C e D
tornano giusti senza copiare date.

Che cosa cambia:
* `script.trgfn_listini_righe_comp_guard_coerenza_bom`: il guard 7 (periodo della riga dentro la versione) si ritira.
  È una **garanzia ritirata** (§9). I lettori DB passano tutti dalla versione: `fn_resolve_prezzo_listino_v2_esito`,
  `fn_contratto_kit_componenti`, `fn_espandi_listino_versione`, `fn_contratti_addebiti_maturati_con_provenienza`,
  `fn_check_esclusione_articolo_documento`. Resta la FK temporale verso il legame;
* `vendite.fn_clona_versione_listino` e, lato BE, `upsert_bundle_componenti` scrivono il periodo del legame. Restano
  fuori, come oggi, i legami che non toccano il periodo della versione;
* `vendite.fn_prezzi_legame_oltre_la_fine` decide CHIUDE, TOGLIE e BLOCCA sull'inizio più alto fra riga e versione,
  altrimenti TOGLIE e BLOCCA sparirebbero. Il conteggio da confermare comprende anche le versioni finite;
* un legame **allungato** deve portare con sé i suoi prezzi: oggi la porta del guard ammette solo di accorciarli
  (letto dal corpo, non riprodotto);
* le righe esistenti si riallineano al legame con una conversione una tantum. Se una versione ha più periodi per lo
  stesso legame (l'esclusione lo ammette), si allunga solo l'ultimo.

Cade il punto aperto di D-8 («il legame che comincia dopo la nuova fine»): la riga resta, e nessuno la legge.

Scartati: **copiare la fine in avanti e indietro** (il caso A); **copiarla solo in avanti** (A resta giusto, B no).

### 11.3 Il giro DB in due tempi

Il §10.3 chiude con una finestra in cui il video dice il falso, una CI rossa (R-DB-6) e un passo DB dopo il BE (7b).
Hanno la stessa causa: il giro 1 aggiunge il nuovo e toglie il vecchio insieme. ✅ Deciso da Tid il 2026-12-16:

| Giro | Chi | Che cosa |
| --- | --- | --- |
| **1a, aggiunge** | DB | il building block «finita», lo stato visibile, i lettori dalla data, D-2, D-5, D-8, il ritiro di `chk_listini_versioni_chiusa_con_fine`. CHIUSA resta nel vocabolario, il job continua a scriverla, gli helper pgTAP la conoscono |
| **BE/FE** | BE/FE | il §10.5, e il test di R-DB-6 che non chiede più CHIUSA |
| **1b, toglie** | DB | la conversione, il ritiro di CHIUSA, del passaggio, del verbo, della riga del job e del bersaglio, l'esclusione sul solo id 2, gli helper, la riga 1156 della lista 112, «Attivata» |

Il 1a funziona con le righe CHIUSA ancora presenti, a una condizione: i lettori scrivono «attivata» come **non
iniziale**, mai come `= 'ATTIVA'`. Vale anche per il BE (`chiusura_programmata`). Il CHECK esce già nel 1a, perché
vieterebbe di togliere la fine a una CHIUSA (R-DB-5). I giri DB restano due, come oggi col 7b.

### 11.4 Le richieste del BE, una per una

| Richiesta | Esito |
| --- | --- |
| R-DB-1, lo stato visibile | **accolta**: codice e ordine, quattro valori |
| R-DB-2, la lista 112 dopo il BE | **accolta**: entra nel giro 1b |
| R-DB-3, `fn_prezzi_legame_oltre_la_fine` | **accolta**: mancava dal §3.2. La colonna dello stato visibile si **aggiunge**, `stato_versione` si ritira nel 1b |
| R-DB-4, la chiave sua su «Chiudi» | **accolta**: stesso motivo e due chiavi, come già per `VERSIONE_NON_IN_BOZZA` |
| R-DB-5, togliere la fine a una finita | **accolta**, con i controlli della riapertura |
| R-DB-6, il test Django | **assorbita** dal §11.3: nel 1a l'helper conosce ancora CHIUSA |
| La versione spenta senza un quinto valore | **confermata**: lo garantiscono la nascita in bozza, il guard per stato e l'attivabile |

### 11.5 Correzioni al resto del brief

* **§4.7, i controlli della riapertura.** Le unità di misura sono già coperte:
  `trg_listini_versioni_a10_guard_uom_periodo_upd` scatta quando il periodo si allarga. Manca la struttura
  dell'articolo: `script.fn_check_riga_documento_su_contesto` sulle righe della versione, la stessa di
  `catalogo.fn_articolo_righe_vive_non_ammesse`. L'articolo ritirato non ferma la riapertura, e non serve
  escluderlo: quella check porta il motivo solo per una scelta nuova (`p_scelta_nuova` di
  `script.fn_check_articolo_riga_su_contesto`), non per una riga che c'è già.
* **D-2 e due operatori insieme.** I verbi bloccano la sola versione. Mentre uno prolunga l'ultima finita, un altro può
  attivare la successiva. L'esclusione evita la sovrapposizione, non la riapertura di una versione che ha appena avuto
  una successiva: i due verbi bloccano prima la riga del listino.
* **Commenti nei corpi.** `fn_resolve_prezzo_listino_v2_esito` è invariata nella logica, ma due suoi commenti e quelli di
  `fn_listino_versione_in_vigore` nominano CHIUSA: si allineano alla prima riscrittura.
* **Guide.** `gestione-listini` §5.2 («i prezzi bundle seguono il legame») è coerente col §11.2.
  `modello-contratti.md` non dice che il kit segue la versione fissata: si completa nella metà BE/FE.
* ⚠️ Il caso A si costruisce su un'**offerta**, non su un contratto (§12.1).
* **pgTAP da aggiungere al §7**: i casi A, B, C e D del §11.1, il legame allungato coi suoi prezzi, una CHIUSA
  prolungata nel giro 1a.

### 11.6 Decisioni per Tid

1. ✅ **D-8 rivista** (§11.2): il prezzo di un componente porta il periodo del legame. Deciso il 2026-12-16.
   ⚠️ Il caso A cade con D-9 (§11.7): il contratto seguirà il listino. La forma resta questa, anche per i contratti a prezzi bloccati (§12.5).
2. ✅ **Il giro in due tempi** (§11.3). Deciso il 2026-12-16.
3. ✅ **La parola a video: «finita»** nei testi, i codici (`…_CHIUSA`) restano. Deciso il 2026-12-16. D-4 mostra «finita», D-5 tiene «chiusa» nei messaggi: l'operatore legge due parole per lo
   stesso fatto. Corregge D-5 su questo punto.

### 11.7 ✅ D-9: il contratto è legato al listino, non a una sua versione (Tid, 2026-12-16)

⚠️ Un'eccezione decisa lo stesso giorno: il contratto a **prezzi bloccati** tiene la versione fissata (§12.5).

⚠️ Che cosa comporta sulla generazione delle attività, con le prove: §11.8. «Togliere il blocco» non basta.

Il contratto prende i prezzi della versione del listino **in vigore alla data della competenza**. Esempio: contratto di
Rossi fino al 2028. Una versione nuova dal 01/01/2027: da quel giorno i prezzi sono i nuovi. Il listino chiuso al
31/03/2027 senza altre versioni: le attività dal 01/04/2027 danno l'errore di listino mancante. Vale per articoli
semplici e kit.

**Che cosa revoca**: la versione fissata all'attivazione del contratto (`vendite.trgfn_contratti_freeze_listino_versione`,
punto B; `gestione-contratti` §3 e §4.2; `modello-contratti.md` §3) e la parte di A-D2 del 2026-10-07 che rifiutava il
contratto «galleggiante». **Resta** di A-D2: un contratto con listino non si attiva senza una versione in vigore.
**Resta** la versione fissata dell'**offerta** all'emissione: è una proposta che il cliente firma.

Lo stato di oggi, letto dai corpi:
* `vendite.fn_listino_versione_operativa` rende la versione fissata, altrimenti quella in vigore **oggi**. Al contratto
  serve quella in vigore **alla data della competenza**: generando ad aprile una competenza di marzo vale il prezzo di
  marzo. Togliere solo il congelamento non basta;
* `vendite.fn_contratti_addebiti_maturati_con_provenienza` prezza un pezzo di canone alla data del suo **inizio**: un
  pezzo a cavallo di un aumento resta al prezzo vecchio fino alla fine. Non cambia;
* senza prezzo, il pezzo esce con lo scarto `SENZA_PREZZO`, e non si genera. Serve un motivo suo per il listino mancante;
* il push dell'offerta copia la versione sul contratto: smette;
* uno storno usa il prezzo già addebitato, e le attività già generate tengono il loro: non cambiano.

**Conseguenza da dichiarare**: i contratti già attivi passano ai prezzi in vigore dalla prima generazione successiva.

**È una garanzia ritirata** («la versione sul contratto attivo è quella dei suoi prezzi»), quindi prima serve il
censimento. **R-2, al team BE/FE: censisci i lettori di `vendite.contratti.listino_versione_id` che contano su «è la
versione da cui vengono i prezzi del contratto»**. Già noti: il contesto pricing e il banner del drift,
`contratti_service` (`listino_versione_id_preferito`), il resolver chiamato col percorso rapido. Lato DB i lettori sono
quelli di `fn_documento_listino_operativo` e `fn_listino_versione_operativa`, da chiudere uno per uno nel giro.

È un giro suo (**giro 2**), dopo R-2. Non blocca il giro 1a: la forma di D-8 del §11.2 dà il prezzo giusto sia prima
sia dopo D-9, perché il periodo del componente non dipende dalla versione. Con D-9 la copia della fine non romperebbe
più i contratti, ma resterebbe una data scritta in due posti.

### 11.8 D-9 contro la generazione delle attività (2026-12-16)

La catena: `vendite.fn_contratti_addebiti_maturati_con_provenienza` (una tantum, canoni, storni) →
`vendite.fn_list_contratti_da_pushare` (senza gli scartati) → le attività di commessa → la fattura. I consumi e il
riallineamento chiedono invece il prezzo al risolutore, per cliente, utility e data.

Prova in una transazione annullata: contratto dal 01/06/2026 con sconto globale del 10%; versione V1 con le quote Q a
100 e R a 40; dal 01/09 la versione V2 con Q a 120, senza R e con la quota nuova N a 15. Giro di novembre. La D-9
«ingenua» è una copia temporanea del lister che legge la versione in vigore oggi al posto di quella fissata.

| # | Che cosa si è visto | Natura |
| --- | --- | --- |
| 1 | ⛔ **Già oggi i canoni del listino ignorano lo sconto globale**: il lister dà 100, il risolutore 90 per lo stesso contratto, articolo e giorno. Il lister passa la versione come «preferita», e quel percorso non legge il contratto. `gestione-contratti` dice il contrario («con la variazione globale») | difetto esistente |
| 2 | D-9 ingenua: i mesi arretrati da giugno escono a **120**, il prezzo di settembre | la versione è una per giro, non una per periodo |
| 3 | D-9 ingenua: la quota **N** si addebita da giugno, prima di esistere | come sopra |
| 4 | D-9 ingenua, listino finito: **zero righe**. Nessun errore e nessuno scarto: il canone sparisce | il contrario di D-9 |
| 5 | Lo storno rimisura il pezzo con la periodicità di **adesso**. Trimestre luglio-settembre addebitato, contratto finito il 15/08: con TRIMESTRALE resta dovuto 0,49; se nel listino nuovo la voce è MENSILE resta dovuto 1, cioè **nessun rimborso** | oggi non capita perché la versione è fissa |

Letti dai corpi, non provati:
* una quota tolta dal listino nuovo esce dalle fonti, e con lei i suoi storni;
* passare al risolutore nessuna versione non è il rimedio: `vendite.fn_get_contratto_attivo` cerca un contratto
  **emesso** per cliente e utility e prende l'id più alto. Un contratto CESSATO, che genera ancora gli ultimi periodi,
  prenderebbe il prezzo di categoria; con due contratti sulla stessa utility, quello dell'altro.

**Nessuna contraddizione blocca D-9.** Reggono già: la chiave dei pezzi, che nomina l'articolo e non la riga di listino
(nessun doppio addebito al cambio di versione); il prezzo scritto sull'attività; la versione registrata riga per riga;
il riallineamento con la conferma «versione diversa»; i consumi, che chiedono il prezzo alla data.

**Come si costruisce il giro 2:**
1. il prezzo si chiede **per contratto e data**, col contratto esplicito: sconto, contratti cessati e più contratti
   insieme tornano giusti, e si chiude il punto 1;
2. versione, quote e periodicità si leggono **per ogni periodo**, al suo inizio. Se la periodicità cambia, la nuova
   parte dal giorno dopo l'ultimo periodo addebitato;
3. se a quella data il listino non ha una versione, il contratto esce con uno **scarto suo** (listino mancante), che la
   dashboard mostra già come canone non generabile. Le righe col prezzo del contratto si generano lo stesso;
4. lo storno misura il pezzo com'era quando è stato addebitato, e non dipende dal listino di oggi.

**Deciso da Tid (2026-12-16):**
* ✅ **(a)** il difetto 1 si corregge **per primo**, prima di ogni altro giro: §11.9;
* ✅ **(b)** una quota fissa **nuova** nel listino si addebita anche ai contratti già attivi, dal primo periodo che
  comincia con la versione nuova. È la stessa regola di D-9, e revoca `gestione-contratti` §4.2 («gli articoli non presenti
  nella versione fissata non sono automaticamente disponibili»). Allo stesso modo una quota tolta dal listino smette di
  addebitarsi. Conseguenza nota: su un contratto attivo oggi non si può aggiungere un'esclusione.

### 11.9 Il giro 0: lo sconto del contratto sui canoni (primo passo, non iniziato)

**Il difetto** (§11.8, punto 1): `vendite.fn_contratti_addebiti_maturati_con_provenienza` passa al risolutore la versione
del listino come «preferita». Quel percorso salta il contratto e rende il prezzo senza la variazione globale. Riguarda
i due punti del lister in cui il prezzo viene dal listino: l'ADESIONE, una tantum o a canone, e la quota fissa.

**Il comportamento giusto** è già scritto in `gestione-contratti`: il prezzo del listino all'inizio del periodo, con la
variazione globale. OVERRIDE e AGGIUNTA tengono il prezzo della riga. Sui componenti di un kit la variazione non si
applica: resta così, è la regola del risolutore.

**Da definire alla partenza:**
* il prezzo si chiede col **contratto esplicito**, che serve anche al giro 2 (§11.8). Togliere solo la versione
  preferita non va bene: un contratto cessato prenderebbe il prezzo di categoria, e con due contratti sulla stessa utility
  si prenderebbe quello dell'altro;
* gli altri chiamanti della versione preferita (anteprime di offerta e contratto, componenti dei kit) si censiscono uno
  per uno: chi applica già lo sconto da sé non deve applicarlo due volte;
* la provenienza scritta sull'attività deve portare il tipo e il valore della variazione, oggi «nessuna»;
* le attività già generate senza sconto, distinte fra fatturate e no: l'elenco va a Tid, che decide che cosa farne. Il
  riallineamento le ricalcola già col prezzo giusto.

**pgTAP**: sconto in percentuale e a valore fisso; quota fissa e ADESIONE; una tantum; OVERRIDE e AGGIUNTA invariate; kit
invariato; contratto cessato; due contratti dello stesso cliente sulla stessa utility; lo storno al prezzo addebitato.

## 12. Le decisioni rilette dopo D-9 (sessione DB, 2026-12-16)

D-1 … D-8 sono nate quando un contratto attivo aveva la sua versione fissata e non risentiva del listino. D-9 toglie
questa protezione. Prove su dbdev in una transazione annullata; ciò che è solo letto dai corpi è indicato.

### 12.1 Decisione per decisione

| Decisione | Dopo D-9 |
| --- | --- |
| Il modello (§1), D-1, D-3, D-4, D-5 | **reggono**. L'addebito del contratto non legge «finita»: chiede la versione in vigore all'inizio del periodo |
| D-2, la finita ferma se ha una successiva | **regge**. Se fra le due resta un vuoto, il rimedio è D-6: una versione per il solo periodo scoperto. Funziona solo col punto 3 del §12.2 |
| D-6, la bozza già finita | **regge, e pesa di più**: decide i prezzi degli arretrati dei contratti. L'avviso lo dice |
| D-7, l'attivazione chiude la precedente | **regge, ma l'effetto è cambiato**: se la versione nuova ha una fine, da quel giorno si fermano i canoni di tutti i contratti del listino. Prima non li toccava. Lo stesso vale per «Chiudi». P-3 |
| D-8, il periodo del legame (§11.2) | **regge, con un motivo diverso**: il contratto non tiene più una versione finita, l'**offerta** sì. `vendite.fn_espandi_listino_versione` filtra i componenti a oggi: copiando la fine, il kit sparirebbe dall'ordine generato dopo (letto dai corpi) |
| D-9 (b), le quote nuove e tolte | **regge** per le quote fisse. Non dice nulla dell'**ADESIONE**: §12.2, punti 1 e 2 |
| A-D2, non si attiva senza versione in vigore | **resta, con la data sbagliata**: §12.2, punto 4 |
| Il giro in due tempi (§11.3), il giro 0 (§11.9) | **reggono**. Il giro 0 ha una domanda in più: P-1 |

### 12.2 Che cosa manca a D-9

1. **L'articolo aderito che esce dal listino prende il prezzo di un altro listino.** Provato: ADESIONE a 20, la versione
   nuova non ha l'articolo, da settembre si addebita **77**, il prezzo del listino di categoria, senza scarto. È il
   ripiego del risolutore con la versione preferita. Oggi la versione fissata lo impedisce. Col contratto esplicito del
   giro 0 il ripiego sparisce; nel giro 2 il pezzo esce con uno scarto suo, «articolo non più a listino». Una quota
   fissa tolta invece smette e basta (D-9 b): il cliente non l'aveva scelta.
2. **La periodicità dell'ADESIONE sta sulla riga, il prezzo sul listino.** Provato: riga MENSILE a 10, la versione nuova
   porta la voce a 30 TRIMESTRALE, e il contratto addebita **30 al mese**. Il difetto c'è **già oggi**: riga TRIMESTRALE
   su una voce a 10 MENSILE, si addebitano 10 a trimestre invece di 30. P-1.
3. **Un mese rimasto senza listino si perde.** Il lister riparte dal giorno dopo l'**ultimo** pezzo addebitato. Provato:
   maturati giugno-novembre, inviati ottobre e novembre, al giro dopo giugno-settembre non escono più, nemmeno come
   scarto. Con D-9 il vuoto fra due versioni è un caso ordinario. Il giro 2 cerca i periodi **non coperti**, non
   l'ultimo. Non si recuperano i periodi in cui la quota fissa non era nel listino.
4. **L'attivazione guarda la versione di oggi, non quella dell'inizio.** Provato: contratto dal 01/01/2027 su un listino
   che parte lo stesso giorno, oggi non si attiva. Con la versione fissata aveva senso; con D-9 si chiede la versione in
   vigore alla più tarda fra oggi e l'inizio del contratto, e alla stessa data si controllano le righe.
5. **I periodi non si calcolano più con una chiamata sola** (letto dai corpi). `vendite.fn_canone_periodi` prende una
   periodicità unica: se cambia con la versione, si procede un periodo alla volta. È la parte più costosa del giro 2.

### 12.3 Decisioni per Tid

⚠️ Risposte di Tid e P-1 rivista: §12.4 (2026-12-16). Le proposte di P-1 e P-2 scritte qui sotto sono **superate**.

* **P-1. La periodicità dell'ADESIONE.** Proposta: se la voce di listino ha una periodicità, vale quella, come per la
  quota fissa; quella della riga conta solo se il listino non la dice. Il prezzo è per il periodo del listino. Revoca in
  parte il «vince quella scritta dall'operatore» (2026-10-29, `test-righe-periodicita-da-listino-v1`, caso 5). La parte
  di oggi può entrare nel giro 0.
* **P-2. Il cliente a cui si promette il prezzo fermo.** Con D-9 non c'è modo di dirlo su un canone del listino:
  l'ADESIONE segue, l'OVERRIDE fuori dalle quote fisse non si addebita, l'AGGIUNTA è rifiutata perché l'articolo è a
  listino. Proposta: un listino dedicato, che esiste già nel modello. Alternativa: un «prezzi bloccati» sul contratto,
  cioè la versione fissata come scelta.
* **P-3. Chi ferma i contratti lo deve sapere.** Proposta: l'anteprima dell'attivazione e «Chiudi» dicono quanti contratti
  attivi restano senza prezzi e da quale giorno, senza vietare. E `vendite.fn_listini_in_scadenza_senza_successore` non si
  spegne più per una **bozza** successiva: una bozza non dà prezzi.
* **P-4. L'offerta firmata con una versione, il contratto con un'altra.** Il cliente firma i prezzi di V1; se V2 parte
  prima del contratto, il primo canone è già a V2. Proposta: si accetta, è D-9, ma l'offerta stampata dice che i prezzi
  seguono il listino.

### 12.4 Le risposte di Tid (2026-12-16)

* ✅ **P-2**: i «prezzi bloccati» sul contratto **si sviluppano**, nel giro 2: §12.5. Il listino dedicato resta la strada
  per prezzi diversi da quelli del listino.
* ✅ **P-3**: come proposta.
* ✅ **P-4**: segue P-2. L'offerta a prezzi bloccati porta nel contratto i prezzi che il cliente ha firmato; negli altri
  casi vale il listino. L'offerta stampata dice quale dei due.
* ✅ **P-1**: se la periodicità è scritta sul contratto vale quella. Il «vince quella scritta dall'operatore» del
  2026-10-29 resta, si corregge il prezzo:
  * vale la periodicità della riga, e il **prezzo del listino si converte**: prezzo × mesi della riga / mesi del listino
    (`config.periodicita.mesi`). 10 al mese su una riga trimestrale: 30 a trimestre. Se il listino non dice la
    periodicità, il prezzo si prende com'è;
  * risolve anche il punto 2 del §12.2: se la voce passa a 30 TRIMESTRALE, la riga MENSILE paga 10 al mese. Per le righe
    del contratto la periodicità non cambia più con la versione: il punto 5 resta per le sole quote fisse;
  * si converte solo il prezzo che viene dal **listino** (ADESIONE). OVERRIDE e AGGIUNTA portano un prezzo scritto per
    il periodo della riga;
  * non si converte con la quantità a **durata**: il lister conta già i mesi o i giorni del periodo (letto dal corpo);
  * ✅ definito nel giro 0 (§12.6): il pacchetto di ore a quantità fissa (10 ore al mese, prezzo all'ora), che convertito
    moltiplicherebbe il prezzo dell'ora; l'arrotondamento (100 all'anno su una riga mensile: 8,33, cioè 99,96);
  * **il campo non si può togliere**: serve all'AGGIUNTA, che non ha una voce di listino, e alle voci di listino senza
    periodicità, che sono ammesse fuori dalle quote fisse. Si può togliere solo la scelta sull'ADESIONE.

**D-8, dove sta la data.** Solo in `vendite.listini_righe_componenti` (`valido_dal`, `valido_al`). Le righe componenti di
contratti, offerte, preventivi, ordini e DDT tengono prezzo e versione, senza date: ciò che è già scritto nei documenti non cambia.

### 12.5 P-2: il contratto a prezzi bloccati (deciso da Tid il 2026-12-16, da costruire nel giro 2)

**La regola.** Un contratto con listino segue il listino (D-9). Se è a prezzi bloccati, tiene per tutta la sua durata i
prezzi della versione fissata: è il comportamento che oggi hanno tutti i contratti, e che diventa una scelta.

**Perché nel giro 2 e non prima**: finché D-9 non c'è, tutti i contratti sono a prezzi bloccati e la scelta non avrebbe
effetto. Nel giro 2 il congelamento resta, con una condizione, invece di sparire.

**Che cosa comporta:**
* le quote fisse nuove del listino **non** si addebitano, quelle tolte continuano: D-9 (b) non vale per lui;
* la fine della versione non lo ferma, quindi P-3 non lo conta fra i contratti che restano senza prezzi;
* i prezzi dei kit chiedono la forma di D-8 del §11.2: il giro 1a viene prima;
* la variazione globale e la conversione di P-1 si applicano come agli altri;
* canoni, consumi e riallineamento leggono la stessa versione: il risolutore la prende dal contratto.

**DB** (letto dal catalogo di dbdev, 2026-12-16):
* una colonna booleana, default «no», su `vendite.contratti` e `vendite.offerte_commerciali`, ammessa solo con un listino.
  Nome proposto `listino_versione_bloccata`. ⛔ Non `prezzo_bloccato`: sulle attività di commessa esiste già e vuol dire
  un prezzo corretto a mano;
* `vendite.trgfn_contratti_freeze_listino_versione` fissa la versione solo se la colonna è vera, quella in vigore alla
  più tarda fra oggi e l'inizio (§12.2, punto 4). Se arriva dall'offerta, resta quella dell'offerta;
* la scelta della versione per periodo: la fissata se bloccato, altrimenti quella in vigore all'inizio del periodo. Una
  sede sola, letta dal lister, dal risolutore e dalle anteprime;
* `vendite.fn_push_offerta_a_contratto` copia la colonna, e la versione solo se è vera;
  `vendite.fn_crea_revisione_offerta` la copia nella revisione; `fn_create_contratto` la accetta;
* il lock delle testate (`vendite.trgfn_doc_testata_lock_fuori_bozza`, già montato su entrambe) la ferma fuori bozza;
* la colonna nelle viste `vw_contratti_lista` e `vw_offerte_commerciali_lista`;
* i contratti già attivi: nascono **non** bloccati, come D-9 ha già dichiarato. La versione scritta su di loro non si legge più.

**Richiesta al team BE/FE** (dopo il giro 2 DB): il campo nelle API di contratto e offerta; la spunta «Prezzi bloccati» in
`OffertaDrawer.vue` e nel drawer del contratto, modificabile solo in bozza; l'avviso «versione diversa» solo per i contratti
non bloccati, o ritirato secondo R-2; la frase nell'offerta stampata (P-4).

**pgTAP**: bloccato e no, con una versione nuova (prezzo, quota nuova, quota tolta, kit); versione finita; push da offerta
bloccata e no, con la versione cambiata fra firma e partenza; modifica fuori bozza rifiutata; spunta senza listino rifiutata.

**Decise da Tid (2026-12-16), come proposte:**
* ✅ **B-1. Il blocco ha una scadenza sua?** no, dura quanto il contratto.
* ✅ **B-2. Il rinnovo.** allungando la scadenza il blocco resta; un contratto nuovo riparte dal listino corrente, con
  la spunta da scegliere di nuovo.
* ✅ **B-3. Si può togliere o mettere a contratto attivo?** no, come il listino e la variazione globale.

### 12.6 Il giro 0, applicato su dbdev il 2026-12-16

| ChangeSet | Che cosa fa |
| --- | --- |
| `20261216-01` | `vendite.fn_prezzo_listino_a_periodicita`: la conversione, in una sede sola |
| `20261216-02` | `vendite.fn_resolve_prezzo_listino_v2_esito`: `p_contratto_id` in coda, il **contratto esplicito**, con la sua variazione globale e la periodicità della sua ADESIONE. Ricrea `vendite.fn_contratto_kit_componenti`, che ne dipende, coi componenti convertiti |
| `20261216-03` | `vendite.fn_resolve_prezzo_listino_v2`, il guscio: lo stesso parametro |
| `20261216-04` | `vendite.fn_contratti_addebiti_maturati_con_provenienza`: passa il contratto al posto della versione preferita. `meta.periodicita_listino` quando il prezzo è convertito |
| `20261216-05` | `vendite.fn_documento_righe_preview`: contratto e offerta mostrano il prezzo che si addebita |

**Prove**, sullo scratch da owner, in `ROLLBACK`: `test-canoni-sconto-e-periodicita-v1` 15 su 15 (10 rossi senza `-04` e
`-05`); i 33 pgTAP esistenti che leggono queste funzioni senza rossi nuovi (uno solo, `test-fn-contratto-righe-preview-nuovi-campi-v1`, ne aveva
già uno da owner, lo stesso), salvo `test-fn-resolve-prezzo-listino-esito-v1`,
che contava i parametri ed è aggiornato; andata e ritorno dei rollback, catalogo identico. Da app restano da lanciare, ora che è applicato.

**Definito qui** (§12.4): le **ore** non si convertono (unità di tempo che non si conta dal calendario); la conversione
arrotonda a 10 decimali, l'importo si arrotonda in fattura. La variazione a valore fisso si applica al prezzo del listino, prima
della conversione.

**Che cosa cambia oltre allo sconto:** sui canoni il ripiego silenzioso sul listino di categoria non c'è più (§12.2, punto 1):
l'articolo che manca esce `SENZA_PREZZO`. Le righe nate dal listino citano il contratto (`contratto_id`).

**Le righe già in commessa** tengono il prezzo con cui sono nate. ⚠️ Il censimento di quelle sbagliate **non è fatto**: come
`zeroerp_app` senza operatore la sicurezza per riga ne mostra zero, che non vuol dire che non ce ne siano.

**R-3, al team BE/FE.** `commesse_service._prezzo_dal_listino` (riallinea e sblocca) chiede il prezzo per cliente e data, senza
contratto: su un'ADESIONE convertita riporterebbe 30 a 10. Per le righe con sorgente CONTRATTO passa `p_contratto_id` =
`sorgente_id` (`argomenti_resolver`, `PricingService.resolve_prezzo`, `_sql_resolver`), anche per i componenti di un kit. Finché
non è fatto, quelle righe non si riallineano.

**Non toccato, da sapere:** l'ordine generato da un'offerta (`vendite.fn_offerta_righe_espanse`) porta il prezzo del periodo del
listino: un ordine non ha periodicità.

## 13. Il giro 1a, scritto e applicato il 2026-12-16

Via di Tid del 2026-12-16. Aggiunge, secondo il §11.3: CHIUSA resta nel vocabolario e il job continua a scriverla, ma
nessuna regola ne dipende. I lettori scrivono «attivata» come **non iniziale**, quindi una CHIUSA si comporta come
ogni altra versione finita.

### 13.1 I changeSet

| ChangeSet | Che cosa fa |
| --- | --- |
| `20261216-10` | `script.fn_validita_finita(date)`: il building block di D-1. Mai NULL, falso senza data |
| `20261216-11` | `vendite.fn_listino_versione_stato_visibile(stato, dal, al)`: D-4. Codice (`IN_BOZZA`, `FUTURA`, `IN_VIGORE`, `FINITA`), descrizione, ordine; sempre una riga |
| `20261216-12` | `vendite.fn_listino_versione_ferma`: finita, e il listino ha una versione attivata successiva (D-2) |
| `20261216-13` | ritira `chk_listini_versioni_chiusa_con_fine` |
| `20261216-14` | `fn_versioni_listino_da_chiudere`: una finita non si accorcia |
| `20261216-15` | `fn_check_versione_listino_chiudibile`: la ferma, la riapertura col controllo delle righe |
| `20261216-16` | `fn_check_listino_riga_scrivibile` e `…_rettificabile`: «finita» dalla data |
| `20261216-17` | `fn_check_listino_congelabile`: un'offerta non congela una finita, una futura sì |
| `20261216-18` | `fn_articolo_righe_vive_non_ammesse`: le righe di una finita non sono vive |
| `20261216-19` | `fn_listini_attivi_uom_non_convertibili`: conta le attivate non finite |
| `20261216-20` | `trgfn_listini_versioni_guard_per_stato`: la fine si cambia, salvo che la versione sia ferma |
| `20261216-21` | i due verbi bloccano prima la riga del listino (§11.5) |
| `20261216-22` | ritira il guard 7: il periodo della riga non si confronta con la versione |
| `20261216-23` | la porta del legame ammette anche la fine **uguale** a quella del legame |
| `20261216-24` | `fn_clona_versione_listino` copia il periodo del legame |
| `20261216-25` | `fn_prezzi_legame_oltre_la_fine`, ricreata: l'esito sull'inizio più tardo fra riga e versione, `stato_visibile` in coda |
| `20261216-26` | `trg_articoli_componenti_z10_prolunga_prezzi_upd`: un legame allungato porta con sé i suoi prezzi |
| `20261216-27` | soli COMMENT dei lettori la cui logica non cambia |
| `20261216-28` | bonifica una tantum: i prezzi dei componenti prendono il periodo del legame |
| `20261216-29` | `fn_check_versione_listino_attivabile`: un componente conta solo se il suo periodo tocca la versione |

CSV: `messaggi_errore` (otto testi riscritti, l'id 1706 nuovo) e `codici_errore` (sette note riscritte, un codice nuovo:
`E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA`, CONFLITTO_STATO).

### 13.2 Definito qui

* **Togliere la fine a una finita** è una riapertura, con gli stessi controlli (R-DB-5).
* **Riaprire ridà i prezzi anche ai giorni fra la vecchia fine e oggi**: la versione è un periodo solo, senza buchi.
* **Una finita con «successiva» spenta**: non conta. Fuori dalla bozza `attivo` non si cambia, quindi per le strade di
  oggi il caso non nasce.
* **Due motivi e due chiavi** sotto `E_LISTINO_VERSIONE_NON_CHIUDIBILE`: `VERSIONE_NON_ATTIVA` (bozza) e
  `VERSIONE_CHIUSA` (ferma), con la chiave `vendite.listini.azione_reason.versione_chiusa_con_successiva` (R-DB-4).
* **Il legame allungato non chiede conferma** e vale per i listini di tutte le aziende: non cambia un prezzo, ne
  conserva la validità. Accorciare chiede la conferma, come oggi.
* **Il conteggio da confermare alla chiusura di un legame comprende le versioni finite**, perché la chiave esterna
  temporale le tiene dentro il periodo del legame come le altre. Cresce anche il conteggio dei prezzi di altre aziende
  (`E_BOM_CHIUSURA_PREZZI_ALTRE_AZIENDE`).

### 13.3 La bonifica

Per ogni versione e legame, il primo periodo attivo prende l'inizio del legame e l'ultimo la sua fine; le righe spente
non si toccano. Una seconda corsa non cambia niente. Su dbdev, letto il 2026-12-16, tocca 14 righe.

⚠️ **Si ripete nel 1b.** Finché il BE scrive il periodo ristretto alla versione (§13.5, punto 2), ogni kit salvato in
bozza rinasce col difetto del caso C: prolungata la versione, i suoi componenti non hanno prezzo nella parte nuova.

Il rollback del `-28` riporta le righe dentro la versione, ma non ricostruisce un periodo che era più stretto di così.

### 13.4 Prove, e che cosa resta da provare

Sullo scratch, da owner, in `ROLLBACK`:

* i 19 changeSet fino al `-28` in lotto, e l'andata e ritorno dei rollback: catalogo identico. Firme e risultati delle 924 funzioni
  già presenti in `vendite`, `script` e `catalogo` identici (esclusa quella ricreata apposta);
* `vendite/test-listino-versione-finita-dalle-date-v1` 31 su 31 (coi messaggi del CSV caricati; il 30 è l'articolo ritirato, aggiunto
  dalla verifica del 2026-12-16) e `vendite/test-listino-prezzi-kit-periodo-del-legame-v1`
  22 su 22: i casi A, B, C e D del §11.1, il legame allungato anche in un'altra azienda, una CHIUSA prolungata, e
  l'attivazione coi soli prezzi fuori dal periodo (19-22, `20261216-29`: il 19 è rosso senza il changeSet, il 21 senza
  il filtro sul motivo 3);
* otto pgTAP esistenti aggiornati alla regola nuova, verdi. `test-listini-righe-comp-guard-coerenza-bom-v1` sullo
  scratch saltava tutti i casi per mancanza di dati: ora la fixture è costruita;
* la bonifica su righe costruite, due corse e il rollback;
* la regressione: 164 pgTAP del perimetro, con quattro rossi nuovi, tutti per la regola cambiata e corretti; altri 358 di
  `dbops`, `config`, `script` e `catalogo`, senza rossi nuovi. Due di questi (`test-porta-override-permessi-v1`,
  `test-search-soggetti-universale`) da owner si interrompono allo stesso punto anche senza il lotto. Escluso
  `test-toponomastica-stradario-generale`, che non comincia con `BEGIN`.

**Dopo l'apply** (Tid, 2026-12-16): changeSet e CSV caricati, pgTAP verdi. **Non provato**: il comportamento con due
sessioni insieme (il blocco del listino è letto dal corpo, non costruito).

**I pgTAP del giro**: i due nuovi, poi `test-fn-chiudi-clona-versione-listino-v1`,
`test-listini-righe-comp-guard-coerenza-bom-v1`, `test-listino-riga-scrivibile-v1`, `test-listino-spegnimento-storia-v1`,
`test-listino-uom-periodo-v1`, `test-listino-versione-al-modello-v1`, `test-listino-versione-in-vigore-v1`,
`test-srf-una-riga-rows-v1` (tutti in `vendite/`), e `catalogo/test-chiudi-legame-con-prezzi-v1`.

### 13.5 Al team BE/FE: che cosa si aggiunge al §10.5

1. **Le chiavi di traduzione, subito dopo la doc rigenerata.** Mancano in `it.json` e `en.json`
   `vendite.listini.azione_reason.versione_chiusa_con_successiva` e `…riapertura_riga_non_ammessa`: finché non ci sono,
   `scripts/check_i18n_keys.py` è rosso. `…versione_chiusa` oggi dice «non si cambia niente»: resta la chiave delle
   **righe**, e la frase giusta è che i prezzi di una versione finita non si cambiano.
2. **`listini_repository.upsert_bundle_componenti` scrive il periodo del legame**, non più l'intersezione con la
   versione. Resta il salto dei legami che non toccano il periodo della versione. Con lui il chiamante, che smette di
   passare le date della versione come periodo della riga.
3. **Lo stato visibile** in `_SELECT_VERSIONE`: `CROSS JOIN LATERAL
   vendite.fn_listino_versione_stato_visibile(v.stato_doc_listino_versione_id, v.valido_dal, v.valido_al)`. `codice` a
   video, `ordine` per l'ordinamento. La lista 112 passa al campo nuovo solo nel 1b (R-DB-2).
4. **`ChiusuraLegamePrezziDialog`** legge `stato_visibile` al posto di `stato_versione`, che nel 1b si ritira. La finestra
   mostra anche le versioni finite.
5. **Il testo dell'overlap** sta in tre copie: il catalogo, `listini_service` (`ex_listini_versioni_no_overlap`) e
   `error_messages_fallback`. Quello nuovo è nel CSV; policy e ripieghi si rigenerano, la copia di `listini_service` va
   tolta o allineata.
6. **Il codice nuovo** `E_LISTINO_VERSIONE_RIAPERTURA_RIGA_NON_AMMESSA` in `error_policies_generated` e nel ripiego.
7. **`chiusura_programmata`** dice `stato = 'ATTIVA'`: va scritta come «attivata e non finita» prima del 1b.
8. Il testo `chiusura_programmata_al` («poi il job la chiude») non è più vero: la versione finisce da sé.

## 14. La metà BE/FE del giro 1a, R-3 e R-2 (team BE/FE, 2026-12-16)

### 14.1 Fatto

* **Lo stato visibile** è nella lista e nel dettaglio delle versioni, col suo ordinamento; `chiusura_programmata` dice
  «attivata, con la fine scritta, non finita». Il frontend non legge più il codice CHIUSA: cella, testata e dialogo del
  catalogo mostrano `stato_visibile`. `stato_versione` non ha più lettori applicativi: il 1b lo può ritirare.
* **«Prolunga»** sull'ultima versione finita, senza data proposta, con «Riapri senza fine». Su una versione non finita
  «Chiudi», e «Togli la fine» al posto di «Elimina».
* **D-6**: l'anteprima dell'attivazione dice lo stato d'arrivo, letto dopo il verbo e prima dell'annullamento. Se è
  `FINITA` il dialogo avverte e chiede una conferma in più.
* **D-8**: `upsert_bundle_componenti` scrive il periodo del legame e salta i legami che non toccano la versione. Da
  quando questo codice gira, nessun kit nasce più col difetto del caso C: la bonifica del §13.3 si ripete nel 1b per
  le bozze salvate prima.
* **Errori e testi**: policy rigenerate, ripieghi e copia dell'overlap allineati, chiavi it/en del §13.5.
* **R-3**: riallineamento e sblocco di una riga con sorgente CONTRATTO passano il contratto al risolutore, componenti dei
  kit compresi. Il test sul DB vero è rosso se il contratto non passa.
* **Documenti**: `api_listini`, `api_vendite_form_defaults`, `api_commesse_pricing`, `modello-contratti`, `api_contratti`,
  `api_offerte`, `api_catalogo`, `pricing_service`, i due cataloghi BB, `frontend-standards`.
* **Guide** (`scripts/guide_coinvolte.py`): `gestione-listini` («Prolunga», la conferma di D-6) e `gestione-commesse` (R-3)
  **indietro**, aggiornate. `gestione-contratti` resta da riscrivere nel giro 2; `processi-pgagent-funzionali` nel 1b.

### 14.2 R-2: i lettori di `vendite.contratti.listino_versione_id`

**a) Contano su «è la versione dei prezzi»: cambiano col giro 2.**

| Lettore | Che cosa fa |
| --- | --- |
| `contratti_repository.resolve_contesto_pricing_contratto` e lo schema in `views_contratti.py` | versione fissata, versione corrente, `drift_versione_listino` |
| `ContrattoRigheDrawer.vue` | l'avviso del listino senza versione, i tag «fissata» e drift (`contesto_versione_fissata`, `contesto_drift_versione`) |
| `contratti_service._load_contratto_context_for_pricing` | la versione operativa, per il prezzo suggerito di una riga e per i controlli sul prezzo |
| `list_righe_preview` | l'anteprima delle righe, dalla funzione del DB |

Con D-9 il drift ha senso solo per i contratti a prezzi bloccati (§12.5).

**b) La mostrano soltanto**: la testata del contratto, `vw_contratti_lista` con la colonna `listino_versione` della lista
contratti (ordinabile e filtrabile) e il drawer. Nel giro 2 la colonna resta piena solo per i prezzi bloccati.

**c) Non ne dipendono**: l'offerta (la sua versione fissata resta), la provenienza di riga di documenti e commesse, il
portale, i documenti stampati, l'AI. ⚠️ Il riallineamento di una riga di commessa confronta la versione registrata sulla
**riga** con quella del prezzo nuovo: con D-9 chiederà la conferma più spesso, ed è giusto così.

⚠️ **d) Trovato, non corretto: per il giro 2.** Il prezzo suggerito e i controlli di riga del contratto passano al
risolutore la versione (`listino_versione_id_preferito`), non il contratto. Danno quindi il prezzo **senza** la variazione
globale e **senza** la conversione alla periodicità, mentre l'anteprima e l'addebito dal giro 0 le applicano. Va deciso
nel giro 2 con quale prezzo si confronta un'eccezione: quello del listino o quello del contratto. Deciso il 2026-12-17: il listino, per il momento (D-10, §17.6).

### 14.3 Prove

* Verdi: 580 test backend del perimetro, col DB vero; gli spec frontend dei file toccati; lint, tipi, guardie FE, chiavi
  i18n.
* Lo smoke `smoke-test-listini-v5.sh` è verde, 48 su 48 (2026-12-16). Il primo lancio era rosso al 28g solo perché il
  backend girava ancora col codice di prima: ricaricato gunicorn, passa.
* **Non provato**: il giro a video: «Prolunga», la
  conferma su una bozza già finita, il dialogo della chiusura di un legame.

### 14.4 La revisione (2026-12-16)

Corretto:

* **Dialogo di attivazione**: cambiata la decorrenza e poi rimessa quella di prima, il ritorno non si salvava. A video
  c'era una data, la versione si attivava con l'altra. Dopo un salvataggio rifiutato tornava la data di apertura, non
  quella scritta nel DB.
* **Prezzi dei componenti di un kit**: una voce senza uno dei due id era un errore 500. Ora id, prezzo e IVA di ogni voce
  sono controllati, con un 400 sul campo. Lo schema delle due risposte dichiara `skipped_no_overlap`.
* **«Prolunga»**: il campo diceva «Chiudi al» e la conferma «Chiusura programmata». Ora hanno i loro testi.
* Commenti e `api_vendite_form_defaults` rimasti alla regola di prima (il job che scrive CHIUSA, la fine passata).
* **Documentazione API** riletta contro il codice: `api_listini` (anteprima, eliminazione ed errori dei prezzi dei kit) e
  `pricing_service` (mancava `contratto_id`, descriveva ancora la funzione ritirata dei compositi) erano indietro.
* Tolta da it/en la chiave `chiudi_versione_rimuovi`, senza lettori.

**Guide verificate** sugli oggetti della versione (`guide_coinvolte.py --oggetti`): `gestione-listini` e
`gestione-commesse` coerenti col codice; `gestione-preventivi` coerente, passa dallo stesso risolutore senza contratto;
`gestione-contratti` e `processi-pgagent-funzionali` restano al giro 2 e al 1b, come sopra.

## 15. La ricognizione del giro 1b (sessione DB, 2026-12-16)

Letta sul catalogo dello scratch, col giro 1a applicato, e cercando nel repo. Sola lettura: nessun changeSet scritto o provato.

### 15.1 Chi legge ancora il codice CHIUSA

* **Lato BE/FE: nessuno.** Restano commenti e finte risposte nei test (`test_listini_service`). `stato_visibile` è già
  nell'ordinamento del backend: la riga 1156 della lista 112 può cambiare.
* **Lato DB, tre corpi**: `vendite.fn_chiudi_versioni_listino_scadute` (si ritira),
  `vendite.trgfn_listini_versioni_guard_transizione_stato` (il ramo CHIUSA), `dbops.fn_pgtap_porta_a_stato` (il ramo, il
  messaggio e il filtro che ammette i passaggi di processo). Negli altri `CHIUSA` è parte di un motivo, di un codice
  d'errore o di un commento.
* **COMMENT**: 23 oggetti la nominano, non tutti parlando dello stato del listino. Si rileggono uno per uno.
* **pgTAP**: 13 file la usano nel codice, altri 5 la nominano nei soli commenti. `dbops/test-fn-apply-chiusura-scadenze-v1`
  prova il framework col verbo proprio sulla versione di listino: passa a contratti o preventivi, per non perdere la prova.

### 15.2 Due regole che il §4.5 non diceva

1. **I trigger non si riaccendono con controlli in sospeso.** Su `vendite.listini_versioni` ci sono due trigger differiti
   (`trg_listini_versioni_a10_listini_require_attivo_ins_upd`, `trg_listini_versioni_a10_stati_doc_listino_versioni_requ_7e7d3a`).
   Se la conversione dello stato ne accoda uno, l'`ALTER TABLE` che riaccende i trigger fallisce. Serve
   `SET CONSTRAINTS ALL IMMEDIATE` fra l'`UPDATE` e la riaccensione.
2. **Prima si ferma chi scrive CHIUSA, poi si converte.** La riga del registro delle chiusure e il verbo escono prima della
   conversione. Altrimenti il job, passando in mezzo, riscrive CHIUSA e la cancellazione della riga 3 del
   vocabolario si ferma sulla chiave esterna.

### 15.3 L'ordine del giro

1. Via la riga 1 del registro delle chiusure e il suo bersaglio (CSV e `DELETE`), poi il verbo.
2. La conversione delle righe CHIUSA, e la bonifica ripetuta dei prezzi dei componenti (§13.3).
3. `DELETE` della riga 2 della matrice, poi della riga 3 del vocabolario, coi CSV; la descrizione «Attivata».
4. Il guard di transizione senza il ramo CHIUSA, l'esclusione sul solo id 2, `stato_versione` fuori da
   `vendite.fn_prezzi_legame_oltre_la_fine`, la riga 1156, gli helper e i COMMENT.
5. I pgTAP, le guide, le pagine `manual/`; la prova da zero (§11.14 delle linee guida SQL).

Il giro a video (§14.3) non blocca la scrittura del 1b: prova il codice BE/FE, che non legge più CHIUSA. Conviene farlo
prima dell'**apply**, così un difetto a video si attribuisce al giro giusto.

**Guide verificate** (`guide_coinvolte.py --oggetti`): `gestione-listini` e `processi-pgagent-funzionali` **indietro** nel 1b,
nelle righe sul job; le altre quattro trovate si rileggono durante il giro.

## 16. Il giro 1b, scritto e applicato il 2026-12-16

Applicato da Tid il 2026-12-16 alle 21:35 su dbdev, e sullo scratch; doc rigenerata e pgTAP verdi il 2026-12-17.

### 16.1 I changeSet

| Numero | Fase | Che cosa fa |
| --- | --- | --- |
| `-48` | `20_code` | Il guard di transizione senza il ramo CHIUSA. Le condizioni dell'attivazione valgono per ogni arrivo fuori dallo stato `iniziale`: il guard non nomina più nessun codice |
| `-49` | `20_code` | `vendite.fn_prezzi_legame_oltre_la_fine` senza `stato_versione` (ricreata, coi permessi) |
| `-50` | `20_code` | `dbops.fn_pgtap_porta_a_stato`: della versione di listino conosce la sola attivazione |
| `-51` | `20_code` | I COMMENT di colonna, vocabolario, matrice, trigger della porta e `fn_chiudi_preventivi_scaduti`; la policy dei listini e due colonne del registro delle chiusure |
| `-52` | `80_data` | Via la versione di listino dal registro delle chiusure e dai bersagli del processo |
| `-53` | `80_data` | Le versioni CHIUSA tornano ATTIVA |
| `-54` | `80_data` | Via il passaggio ATTIVA → CHIUSA e lo stato CHIUSA |
| `-55` | `80_data` | La bonifica dei prezzi dei componenti, seconda corsa |
| `-56` | `90_end` | `ex_listini_versioni_no_overlap` sul solo id 2 |
| `-57` | `90_end` | Via `vendite.fn_chiudi_versioni_listino_scadute`; si ferma se il registro la dichiara ancora |

CSV: `stati_doc_listino_versioni`, `transizioni_stati_listino_versioni`, `automazione_chiusura_scadenze`,
`processi_bersagli`, `automazione_overlap`, `lista_colonna` (riga 1156), `coda_lavori_tipi` (la descrizione di
`CHIUSURA_SCADENZE`), `messaggi_errore` (causa e soluzione di `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA`, causa di
`E_LISTINO_VERSIONE_NON_ELIMINABILE`, soluzione di `E_LISTINO_CON_STORIA_NON_SPEGNIBILE`), `codici_errore` (le note di sette codici).

Il vincolo si ricrea nel `-56` e non dal framework, che salta un vincolo già esistente.

### 16.2 Prove sullo scratch, in `ROLLBACK`

* **Il lotto dei dieci** gira per intero. La `preCondition` del `-57` sullo scratch risponde «non girerebbe» perché si legge prima
  della prova: nell'ordine vero la riga l'ha già tolta il `-52`.
* **La conversione**, su righe costruite: una CHIUSA ultima del listino, una ferma, una senza prezzi e una attivata senza
  fine. Le tre chiuse diventano ATTIVA, con le stesse date; restano finite, e la ferma resta ferma. I trigger sono tutti riaccesi.
* **I rollback**, in ordine inverso: le tre tornano CHIUSA, i cataloghi come prima, corpi, commenti e permessi delle quattro
  funzioni identici.
* **I pgTAP**: 51 file del perimetro, senza e con i changeSet e i CSV simulati. Nessun rosso nuovo dopo la correzione di
  `dbops/test-presidi-debito-dichiarato` (usava la versione di listino come bersaglio d'esempio: ora il contratto).
* **Non provato**: il caricamento dei CSV da Liquibase; i test girati come applicazione; la ricostruzione da zero, che è
  stata solo riletta (il CSV dell'overlap si carica dopo il `20261028-30`, quindi vince il predicato nuovo).

Rossi che c'erano già, uguali con e senza il giro: quattro file sono rossi perché la prova gira da proprietario
(`catalogo/test-chiudi-legame-con-prezzi-v1` 10, `script/test-doc-verbo-comune-e-porta-v1` 23 e 24,
`vendite/test-contratto-al-modello-v1` 22, `vendite/test-ordine-al-modello-v1` 17). ⚠️ `script/test-rubinetto-primo-motivo-v1` 5
conta 79 funzioni e ne aspetta 78: non viene da questo giro, va capito a parte.

**La revisione (`/verifica-db`, 2026-12-16)** non ha trovato difetti nei corpi né nell'ordine dei changeSet. Ha corretto i testi
che parlavano ancora della chiusura senza nominare CHIUSA: il tipo di lavoro della coda, due messaggi, due note di codice, la
policy dei listini e gli esempi del registro (`-51`), quattro pagine `manual/` e gli esempi di nome dei job in
`processi-pgagent-funzionali`. Ha riprovato la conversione e i rollback su righe costruite: dopo il ritorno restano
diverse le colonne di audit, la descrizione «Attivata» (viene dal CSV) e le note delle due righe dei registri, più corte.
Riletti 110 file pgTAP sullo scratch, senza e con il giro: nessun rosso nuovo.

**Dopo l'apply (2026-12-17)**, su dbdev e col runner normale: `dbops/test-fn-pgtap-porta-a-stato-v1` era rosso, perché monta un
trigger su `vendite.listini_versioni` e l'applicazione non ne ha il permesso; la prova da proprietario non lo vedeva. Ora dichiara
il runner owner col motivo. I 16 file pgTAP del giro sono verdi, 14 come applicazione e 2 come owner.

### 16.3 Che cosa toccava a Tid (fatto il 2026-12-17)

1. Il giro a video del BE/FE (§14.3), consigliato prima dell'apply: **resta da fare**, ora a giro applicato.
2. L'apply, e la doc rigenerata: la pagina autogenerata del verbo ritirato sparisce lì (la sua pagina `manual/` è già tolta).
3. I pgTAP. Cambiati: `vendite/test-listino-versione-al-modello-v1`, `-versione-in-vigore-v1`, `-versione-finita-dalle-date-v1`,
   `-riga-scrivibile-v1`, `-rettifica-riga-v1`, `-variazione-percentuale-v1`, `-spegnimento-storia-v1`,
   `-stati-dal-vocabolario-v1`, `vendite/test-guard-esclusione-figlio-bundle-v1`, i due di `vendite/offerte_commerciali`
   (`test_offerte_commerciali_state_machine`, `test-offerta-emissione-congela-listino-v1`),
   `dbops/test-fn-apply-chiusura-scadenze-v1`, `dbops/test-fn-pgtap-porta-a-stato-v1`, `dbops/test-presidi-debito-dichiarato`.
   Altri due cambiano nei soli commenti.

### 16.4 Garanzie ritirate

| Che cosa si toglie | Chi ci contava | Esito |
| --- | --- | --- |
| Lo stato CHIUSA e il passaggio che ci arrivava | i tre corpi del §15.1 | due riscritti, uno ritirato |
| La colonna `stato_versione` | nessuno, DB e applicazione (§14.1) | non ne dipende nessuno |
| L'esclusione sull'id 3 | le versioni finite, che ora hanno l'id 2 | coperte: il vincolo vale per ogni attivata, anche finita |
| «Una finita non si riattiva» detta dalla matrice | il verbo dell'attivazione | risponde `E_DOC_GIA_NELLO_STATO`; si riapre con «Chiudi» (D-2) |

Nei corpi di `vendite.fn_listino_versione_in_vigore` e `vendite.fn_resolve_prezzo_listino_v2_esito` resta un commento che nomina
CHIUSA: si corregge alla prima riscrittura (§11.5).

### 16.5 Al team BE/FE, dopo l'apply

* Rigenerare `error_policies_generated.py`: cambiano le note di sette codici.
* `error_messages_fallback.py`, `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA`: il testo di ripiego parla ancora della chiusura
  automatica a fine validità. Il messaggio del DB non è cambiato, causa e soluzione sì.
* La doc dell'API, che descrive ancora il prima: `docs/it/backend/vendite/manual/api_listini.md`, riga del campo `stato` («il job scrive
  ancora `CHIUSA`»), e `docs/it/backend/catalogo/manual/api_catalogo.md`, `stato_versione` fra i campi dei prezzi del legame.
* `listini_repository.py`: i commenti sullo stato; `test_listini_service.py`: le finte risposte con CHIUSA.
* La lista 112 ordina e filtra la colonna dello stato su `stato_visibile`, già ammesso dal repository.
* Nessuna urgenza: nessun codice applicativo legge CHIUSA o `stato_versione` (§14.1).

### 16.6 Le ricadute BE/FE del giro 1b (team BE/FE, 2026-12-17)

Fatto, punto per punto del §16.5:

* `error_policies_generated.py` rigenerato: cambiano le sette note, nessuna classe.
* Il ripiego di `E_VERSIONE_STATO_TRANSIZIONE_INVALIDA` dice il passaggio unico e rimanda a «Chiudi»; corretto anche il commento
  gemello in `error_ui_overrides.py`, che il §16.5 non nominava.
* `api_listini`: `stato` è `BOZZA` o `ATTIVA`, e una finita resta `ATTIVA`. `api_catalogo`: via `stato_versione`.
* Commenti di `listini_repository.py` e finte risposte di `test_listini_service.py` senza lo stato CHIUSA. I codici
  `VERSIONE_CHIUSA` e `E_RIGA_LISTINO_VERSIONE_CHIUSA` restano (D-5).
* Ritirata la chiave d'ordinamento `stato` della lista versioni: serviva finché il catalogo la mandava. Ora manda
  `stato_visibile`, e le preferenze non salvano l'ordinamento. Chi chiama l'API con `order_by=stato` riceve un 400.

Prove: 108 test sul DB vero e gli unitari del perimetro verdi, ruff pulito, `smoke-test-listini-v5.sh` 48 su 48 col backend ricaricato.
Nessun file frontend toccato. **Non provato**: il giro a video (§14.3).

**Guide verificate**: `gestione-listini` e `distinta-dei-kit` coerenti, già aggiornate dal giro 1b; le altre trovate dallo script
condividono solo oggetti che queste modifiche non cambiano.

---

## 17. Il giro 2, scritto e applicato il 2026-12-17

### 17.1 I changeSet

| Numero | Fase | Che cosa fa |
| --- | --- | --- |
| `-01` | `00_schema` | `listino_versione_bloccata` su `vendite.contratti` e `vendite.offerte_commerciali`, default «no»; sul contratto vuole un listino |
| `-02` | `20_code` | `vendite.fn_listino_versione_alla_data`: la fissata, altrimenti quella in vigore a una data. La sede della regola |
| `-03` … `-06` | `20_code` | L'attivazione e le righe guardano la più tarda fra oggi e l'inizio del contratto (§12.2, punto 4): versione operativa, risolutore delle righe, check del listino, capability |
| `-07`, `-08` | `20_code` | Un contratto non bloccato non porta una versione; l'attivazione la fissa solo a chi blocca i prezzi |
| `-09` … `-11` | `20_code` | I componenti dei kit e il controllo dell'esclusione alla stessa data del resto |
| `-12` | `20_code` | `vendite.fn_listino_quote_fisse`: le quote fisse di una versione, riga o kit |
| `-13` | `20_code` | `vendite.fn_contratto_canone_pezzi`: cammina i periodi non coperti, e per ognuno legge versione, quota e periodicità |
| `-14` | `20_code` | `vendite.fn_contratto_prezzo_scarto`: listino mancante, articolo non più a listino, senza prezzo |
| `-15` | `20_code` | Il lister degli addebiti sulle tre funzioni nuove; gli storni dalle attività addebitate, misurate col loro `meta` |
| `-16` … `-18` | `20_code` | Push dell'offerta, revisione e creazione del contratto portano la scelta |
| `-19` | `20_code` | I lock di testata di contratto e offerta fermano la scelta fuori bozza |
| `-20`, `-21` | `20_code` | La colonna in coda a `vw_contratti_lista` e `vw_offerte_commerciali_lista` |
| `-22`, `-23` | `20_code` | P-3: `vendite.fn_listino_contratti_senza_prezzi`, e una bozza non spegne più l'avviso di scadenza |
| `-24` | `80_data` | Via la versione dai contratti non bloccati |
| `-25` | `90_end` | Il CHECK: versione solo a prezzi bloccati |
| `-26` | `20_code` | Il COMMENT di `fn_list_contratti_da_pushare` |

CSV: `messaggi_errore` e `codici_errore`, il testo di `E_CONTRATTO_ATTIVAZIONE_SENZA_VERSIONE_LISTINO` (diceva «oggi»).

### 17.2 Definito qui

* **Un cambio di periodicità** a metà di un periodo: il periodo cominciato finisce col suo prezzo, poi i periodi nuovi si contano dal
  giorno dopo.
* **Un vuoto che finisce a metà periodo**: il periodo intero resta scoperto finché una versione non ne copre il primo giorno.
* **Un pezzo a cavallo dell'anno** prende la versione del suo primo giorno, quindi i due pezzi possono avere prezzi diversi.
* **Trovato e corretto**: lo storno di un pezzo già tagliato dalla fine del contratto si misurava contro il periodo intero.

### 17.3 Prove sullo scratch, da proprietario, in `ROLLBACK`

* **I 26 changeSet** girano insieme, e i rollback in ordine inverso riportano il catalogo identico (funzioni, commenti, permessi, viste,
  trigger, vincoli di `vendite` e `script`).
* **La bonifica** su un contratto attivato col codice di prima: la versione si toglie, il rollback la rimette, il lock resta acceso.
* **pgTAP nuovi**: `vendite/test-contratto-segue-listino-v1` (22) e `vendite/test-contratto-prezzi-bloccati-v1` (18), verdi.
* **Regressione**: 164 file che toccano contratti, offerte e listini, senza e con i changeSet. Nessun rosso nuovo dopo l'adeguamento di
  nove test alla regola nuova (§17.4).
* **Tempi del lister**: 40 contratti con 23 mesi di arretrati, 2,3 s contro 1,6; a regime 0,32 s contro 0,28. Stesse righe.
* **Non provato**: il caricamento dei CSV da Liquibase, i test come applicazione, la ricostruzione da zero, il backend.

### 17.4 Che cosa toccava a Tid: fatto il 2026-12-17

1. L'apply, e la doc rigenerata: le guide rimandano già alle pagine delle funzioni nuove.
2. I pgTAP: i due nuovi, e i nove cambiati: `vendite/test-testata-dopo-emissione-v1`, `-dopo-emissione-rdb-v1`, `test-contratti-step23-v1`,
   `test-listino-versione-in-vigore-v1`, `test-listini-in-scadenza-senza-successore-v1`, `test-fn-elimina-versione-listino-v1`,
   `vendite/offerte_commerciali/test-offerta-emissione-congela-listino-v1`, `dbops/test-fn-apply-chiusura-scadenze-v1`,
   `dbops/test-fn-pgtap-crea-contratto-v1`.

⚠️ **Che cosa succede ai dati** (dbdev, 2026-12-17: 540 contratti attivi o cessati con una versione, e una bozza):

* dal primo giro dopo l'apply tutti seguono il listino. Escono anche gli **arretrati**: le quote entrate nel listino con una versione già
  cominciata, dal primo periodo di quella versione, e i mesi persi dalla regola di prima (§12.2, punto 3). Quanti siano non è stato misurato;
* la versione tolta **non si conserva** sul contratto: resta sulle righe di commessa. Il rollback la ricostruisce dalla data d'inizio, quindi in
  modo approssimato.

### 17.5 Al team BE/FE: si può partire

Nessuna urgenza: le firme cambiate hanno il parametro nuovo in coda con un default, e il backend di oggi continua a girare. Finché la metà
BE/FE non c'è, nessuno può scegliere i prezzi bloccati e tutti i contratti seguono il listino.

1. **Il campo** `listino_versione_bloccata` nelle API di contratto e offerta, in lettura, creazione e modifica. Mai `null`. Fuori bozza il DB
   risponde `E_DOC_CONDIZIONI_FUORI_BOZZA`; su un contratto senza listino il CHECK dà un 23514 senza frase, quindi va fermato prima.
2. **La spunta «Prezzi bloccati»** in `OffertaDrawer.vue` e nel drawer del contratto, solo in bozza e solo con un listino. Togliendola, o
   cambiando listino, il DB svuota la versione: dopo il salvataggio si rilegge.
3. **Il contesto dei prezzi** (`contratti_repository.resolve_contesto_pricing_contratto`): passare `valido_dal` come terzo argomento di
   `vendite.fn_listino_versione_operativa`. «Fissata» e drift valgono solo per i prezzi bloccati (§14.2 a).
4. **L'avviso P-3**: `vendite.fn_listino_contratti_senza_prezzi(versione, fine)` nell'anteprima dell'attivazione e in «Chiudi»: quanti contratti e
   da quale giorno. Non vieta.
5. **La colonna nelle liste**: prima la whitelist dei due repository, poi una richiesta al DB per la riga di `lista_colonna`. La colonna della versione nella
   lista contratti resta piena solo per i bloccati.
6. **Il prezzo suggerito e i controlli di riga** (§14.2 d): nessuna modifica, restano sul listino (D-10, §17.6).
7. **I testi** che dicono «oggi»: le due chiavi `listino_senza_versione_in_vigore` di `it.json` (quella del contratto), il ripiego in
   `error_messages_fallback.py`. Rigenerare `error_policies_generated.py`: cambia una nota.
8. **L'offerta stampata** (P-4): una frase che dice se i prezzi seguono il listino o sono bloccati.
9. **La doc**: `api_contratti.md` e `modello-contratti.md` descrivono la versione fissata all'attivazione. I motivi nuovi di scarto
   (`LISTINO_MANCANTE`, `ARTICOLO_NON_A_LISTINO`) se qualche vista li mostra per nome.

### 17.6 D-10, decisa da Tid

* **D-10. Con quale prezzo si confronta un'eccezione di riga del contratto** (§14.2 d). **Decisa il 2026-12-17: per il momento resta il
  listino, come oggi.** Il prezzo suggerito e le soglie di approvazione usano il prezzo di listino, senza la variazione globale e senza la
  conversione alla periodicità della riga. Con uno sconto globale del 10% su una voce da 100 €, un'eccezione a 88 € vale uno sconto di 12 €.
  Nessuna modifica, né al DB né al BE/FE.
* **Non scelta**: il prezzo che il contratto darebbe senza l'eccezione, cioè con variazione e periodicità (2 € nello stesso esempio). Se si
  riapre, si riparte da qui.
* ⚠️ **Conseguenza da tenere presente**: su una riga con periodicità diversa da quella del listino il confronto mette insieme importi di periodi
  diversi. Letto dal §14.2 d, non provato.

### 17.7 Garanzie ritirate

| Che cosa si toglie | Chi ci contava | Esito |
| --- | --- | --- |
| «Un contratto attivo con un listino ha una versione, ed è quella dei suoi prezzi» | lato DB: il lister, i kit, il risolutore delle righe e dei prezzi, la capability | si adeguano: chiedono la versione a una data (`-02`) |
| | lato applicativo: i lettori del §14.2 a | nel §17.5; senza la versione leggono quella in vigore oggi |
| «Una bozza successiva copre la scadenza di un listino» | `fn_listini_in_scadenza_senza_successore` e chi la mostra | ritirata di proposito (P-3): l'avviso resta acceso |

### 17.8 Un limite di prima, non corretto

La chiave di un pezzo è a mese. Se un contratto finisce a metà mese, quel mezzo mese è addebitato, e poi la fine si sposta in avanti, il resto del mese avrebbe la
stessa chiave e non esce. Letto dal corpo, non provato. Non nasce da questo giro.
➡️ Alla chiusura (2026-12-18) passa a [brief-db-canone-due-pezzi-nello-stesso-mese](../../work-in-progress/brief-db-canone-due-pezzi-nello-stesso-mese.md),
per decisione di Tid. Rilette lì le funzioni: l'upsert su una chiave che c'è già fa `DO UPDATE`, quindi il secondo pezzo sovrascrive il primo, o
il giro si ferma se il primo è emesso.

### 17.9 La metà BE/FE, fatta il 2026-12-17

1. **Il campo** (§17.5, 1): `listino_versione_bloccata` in lettura, creazione e modifica di contratto e offerta. Booleano JSON stretto; `null`
   si omette. Il CHECK `chk_contratti_versione_bloccata_con_listino` arriva tradotto sul campo (`E_VENDITE_VALIDATION`, 400): la regola resta del DB.
2. **La spunta** (2): un componente solo, `PrezziBloccatiCampo`, nei due drawer. Si accende solo con un listino; tolto il listino si spegne da
   sola. Fuori bozza la spegne la capability.
3. **Il contesto dei prezzi** (3): passa `valido_dal` a `fn_listino_versione_operativa`, e porta anche `listino_versione_bloccata`. Provato: un
   contratto che comincia fra 40 giorni mostra la versione che sarà in vigore allora, non quella di oggi.
4. **L'avviso P-3** (4): `contratti_senza_prezzi` (`contratti`, `dal`) nell'anteprima di «Attiva» e in quella nuova di «Chiudi» (`dry_run` sulla
   rotta `chiusura/`). Il conto si legge dopo il verbo, nel savepoint che si annulla, quindi sulle date che il verbo scrive davvero. «Chiudi» lo
   richiede a ogni cambio di data. Non vieta. Se l'anteprima cade per la rete o un 5xx, il dialogo dice «conteggio non disponibile» (Tid, 2026-12-17).
5. **Le liste** (5): `listino_versione_bloccata` è ordinabile in contratti e offerte. La colonna aspetta il DB (§17.10).
6. **I testi** (7): la chiave del contratto in `it.json` e `en.json`, il ripiego, le policy rigenerate (una nota, nessuna classe).
7. **L'offerta stampata** (8): il contesto di stampa porta `offerta.listino.prezzi_bloccati`. La frase aspetta il DB (§17.10). La forma del
   contesto resta la 3: una chiave aggiunta non la cambia. ⚠️ Superato dal §17.12 (D-11 a) e fatto nel §17.15: la forma è la 4.
8. **La doc** (9): `api_contratti`, `modello-contratti`, `api_offerte`, `api_listini`, `template_offerta_iniziale`. I motivi nuovi di scarto
   compaiono per nome solo nel preventivo: nessuna vista da cambiare.

**Le prove**: 5560 test di `vendite`, `core` e `documenti` sul DB vero, con un solo rosso, estraneo (sotto); 1973 del frontend, lint, guardie, build e mypy
puliti; lo smoke dei listini verde. Nuovo `test_contratto_prezzi_bloccati_db`. Adeguati i due test delle scadenze: una bozza successiva non spegne più l'avviso,
una versione attivata sì.

⚠️ **Il rosso estraneo**: `test_il_file_generato_e_allineato_al_catalogo`. Durante la prova il catalogo di dbdev è cambiato: la nota di
`E_TOTP_CONFIGURAZIONE_RICHIESTA` ora dice «o accesso per un'azienda», e nel repo quel testo non c'è. Le policy non si rigenerano con il DB
avanti a git: lo fa chi porta quel changeSet.

**Guide verificate**: `gestione-contratti` (§4.2), `gestione-offerte-commerciali` (§8.3) e `gestione-listini`: coerenti, le aveva già aggiornate il giro DB.

**La revisione, lo stesso giorno** (`/verifica`): un difetto, corretto. Il drift confrontava la versione fissata con quella in vigore **oggi**: un contratto
a prezzi bloccati che deve ancora cominciare fissa la versione del suo primo giorno, e il banner diceva «Listino aggiornato a» una versione più
vecchia. Ora `listino_versione_corrente_*` è la versione che il contratto avrebbe se seguisse il listino, alla stessa data della fissata
(`fn_listino_versione_operativa` senza la fissata). Due prove nuove in `test_contratto_prezzi_bloccati_db`. Corretti anche l'avviso «nessun prezzo da
mostrare», che diceva «oggi», e i commenti rimasti alla versione fissata all'attivazione.
Dopo la revisione sono stati rilanciati i soli test dei moduli toccati, backend (anche sul DB vero) e frontend, con ruff, mypy, guardie e i18n: verdi. Le suite
intere e la build qui sopra sono di prima della revisione. La doc dell'API è riletta sul codice: il campo negli esempi e nelle risposte di contratto
e offerta, l'errore sul campo, la bozza che non spegne la scadenza.

### 17.10 Due richieste alla sessione DB

* **R-G2-1, la colonna nelle liste.** Una riga di `ui.lista_colonna` per «Prezzi bloccati» nelle liste dei contratti (`vendite.contratti`) e delle
  offerte (`vendite.offerte`), `campo_sorgente` = `listino_versione_bloccata`, booleana e ordinabile. Le viste la portano già e la whitelist del
  backend la accetta. Se sia visibile di partenza lo decide chi scrive il changeSet.
* **R-G2-2, la frase nell'offerta stampata** (P-4). Il template standard (`20261020-15`) mostra la versione senza dire che cosa succede ai prezzi. Con
  `offerta.listino.prezzi_bloccati` si scrive una frase per caso. Proposta: «I prezzi restano quelli di questa versione del listino per tutta la durata del
  contratto.» se vero; «I prezzi seguono il listino: una versione nuova li cambia dal suo primo giorno.» se falso. Il testo va al cliente: lo
  conferma Tid.

### 17.11 Il giro a video di Tid, per il giro 2

* contratto in bozza: «Prezzi bloccati» spento senza listino; acceso, salvato e riaperto resta acceso; tolto il listino si spegne;
* lo stesso sull'offerta, poi il passaggio a contratto: la scelta arriva;
* contratto attivo: la spunta è ferma; nelle righe, «Versione fissata» compare solo a prezzi bloccati;
* «Chiudi» di un listino con contratti attivi: l'avviso dice quanti e da quando, e cambia con la data;
* «Attiva» di una versione con una fine: lo stesso avviso;
* contratto a prezzi bloccati che comincia più avanti, con una versione nuova del listino già attivata da prima di quel giorno: da attivo, nelle righe c'è
  «Versione fissata» e non «Listino aggiornato a …».

### 17.12 Le due richieste del §17.10 (sessione DB, 2026-12-18)

**R-G2-1, la colonna nelle liste: scritta e provata, da applicare.** Nessun changeSet: due righe nei CSV del catalogo, che i
loro mirror (`20260806-15` e il caricatore di `lista_preset_colonna`) portano al primo migrate.

| CSV | Riga | Che cosa |
| --- | --- | --- |
| `ui/lista_colonna.csv` | `1283` | lista 4 (`vendite.contratti`), «Prezzi bloccati», `listino_versione_bloccata`, `boolean` con formato `yesno`, gruppo Pricing accanto al listino; filtrabile, ordinabile, esportabile |
| | `1284` | lista 6 (`vendite.offerte`), lo stesso |
| | `51` | la descrizione di «Versione listino» dei contratti: «Versione di listino fissata: solo per i contratti a prezzi bloccati» (era «Codice della versione di listino»: dal giro 2 è vuota sugli altri) |
| `ui/lista_preset_colonna.csv` | `4,1283` e `6,1284` | nei due preset di sistema, **non visibili di partenza**: si accendono dalla scelta delle colonne. La lista standard non cambia aspetto |

Le chiavi i18n sono `vendite.contratti.col_listino_versione_bloccata` e `vendite.offerte.col_listino_versione_bloccata`, nella
forma delle altre colonne delle due liste.

Prova sullo scratch, da proprietario, in `ROLLBACK`: i due CSV interi caricati e riscritti con un upsert sulle tabelle vere (1279 e
1197 righe), coi trigger e i guard accesi; nessun errore. Le due viste portano la colonna, di tipo `boolean`.
**Non provato**: il caricamento da Liquibase, la lista a video.

**Guide**: `configurazione-liste` **coerente** (non elenca le colonne delle singole liste); `gestione-contratti` e
`gestione-offerte-commerciali` **coerenti** (descrivono la scelta, non la lista).

**Al team BE/FE, dopo l'apply** (R-G2-1-BE): le due chiavi i18n in `it.json` ed `en.json`; poi la colonna a video, nelle due liste.

**R-G2-2, la frase nell'offerta stampata: ferma su due decisioni di Tid.** Il punto in cui va è chiaro: lo standard dell'offerta
oggi in vigore (versione 3, forma dei dati 3, pubblicata il 2026-12-09) ha una sola `<section class="conditions">`, con la frase
sulla validità; la frase nuova le va accanto, e solo quando l'offerta ha un listino. Il changeSet è un'evoluzione dello standard
nella forma del `20261208-59`: copia della pubblicata, sostituzione a testo esatto, pubblicazione dalla data operativa, solo sullo
standard (le copie degli emittenti non si toccano).

* **D-11. La forma dei dati.** Il BE ha portato `offerta.listino.prezzi_bloccati` lasciando la forma 3 (§17.9, 7: «una chiave
  aggiunta non la cambia»). La regola scritta dice il contrario: **una chiave che si aggiunge è una forma nuova** (Q-LD-5, decisa
  il 2026-12-09, in `work-done/2026/brief-db-righe-documento-posizione-descrizione-note.md`; prima di lei l'ordine, forma 3, il
  2026-10-20, e le annotazioni della fattura, forma 4, il 2026-10-02). Il patto serve a non far girare una versione che legge la
  chiave su dati che non la portano: qui il danno sarebbe peggio di una frase mancante, perché una chiave assente si legge come
  «no» e la carta direbbe «i prezzi seguono il listino» a un cliente con i prezzi bloccati.
  * (a) **Forma 4, come la regola.** Lo standard nuovo dichiara la forma 4; il BE porta il builder dell'offerta a 4. Fra l'apply e
    il passo BE lo standard dell'offerta non stampa (409 `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`). Dopo il passo BE le copie
    degli emittenti in forma 3 non stampano più, finché non le ripubblica chi amministra i modelli o uno script una tantum
    (come Q-LD-6). Su dbdev, il 2026-12-18, sono due (emittenti 32 e 44): un fatto datato, non un motivo.
  * (b) **Forma 3, la frase che non mente.** Lo standard resta alla forma 3 e scrive la frase solo quando la chiave è
    davvero `true` o `false` (`is sameas true` / `is sameas false`): una chiave assente non stampa niente. Nessun lavoro BE, le
    copie continuano a stampare. È un'eccezione a Q-LD-5: la regola si legge «una chiave nuova è una forma nuova, salvo che la
    versione sappia fare a meno della chiave senza dire il falso».
  * **Proposta: (a).** È la regola scritta, e i tre precedenti hanno accettato lo stesso costo. (b) è più comoda ma apre
    un'eccezione che il prossimo changeSet di evoluzione dovrà giudicare caso per caso. Se Tid sceglie (a), la frase del §17.9, 7
    nel brief e nella doc del BE va corretta.
* **D-12. Il testo e il posto.** Il testo va al cliente. Proposta, dal §17.10, nella sezione delle condizioni, dopo la frase sulla
  validità, solo se l'offerta ha un listino:
  * prezzi bloccati: «I prezzi restano quelli di questa versione del listino per tutta la durata del contratto.»
  * altrimenti: «I prezzi seguono il listino: una versione nuova li cambia dal suo primo giorno.»

  Coerenti con B-1 e B-2 (§12.5): il blocco dura quanto il contratto, anche allungato. Alternativa scartata: una riga «Prezzi»
  nel riquadro «Listino e condizioni», accanto alla versione. Dice lo stesso in due parole, ma non spiega al cliente che cosa
  succede dopo, che è ciò che P-4 chiede.

Con le due risposte, il changeSet si scrive nello stesso giro; `gestione-offerte-commerciali` §8.3 è **guida indietro** (non dice
che la carta lo riporta) e si aggiorna con lui.

### 17.13 R-G2-2 scritta: la frase nell'offerta stampata (sessione DB, 2026-12-18)

**Decise da Tid il 2026-12-18**: D-11 (a), la forma 4; D-12, i due testi come proposti nel §17.12.

**Il changeSet** `20261217-32` (`80_data/changelog`), nella forma del `20261208-59`: copia la versione dello standard dell'offerta che
si stampa oggi (deve essere in forma 3), aggiunge la frase nella sezione delle condizioni dopo quella sulla validità, la dichiara in
**forma 4** e la pubblica dalla data operativa. La frase c'è solo se l'offerta ha un listino. Si ferma se il testo da sostituire non
compare una volta sola, o se c'è una bozza; non fa niente se la versione di oggi legge già `prezzi_bloccati`. Le copie degli
emittenti non le tocca.

**pgTAP**: nuovo `documenti/test-template-standard-offerta-prezzi-bloccati-v1` (4); `documenti/test-template-standard-note-di-stampa-v1`
porta l'offerta alla forma 4 (la forma esatta dei sei standard sta lì).

**Prove sullo scratch, da proprietario, in `ROLLBACK`**: il changeSet gira per intero e il catalogo resta identico; i due pgTAP sono
rossi senza (4 e 1) e verdi con. Il frammento delle condizioni della versione nuova, reso con Jinja nei tre casi (prezzi bloccati, col
listino, senza listino), dà le due frasi e, senza listino, nessuna. **Non provato**: il caricamento da Liquibase, la stampa dal backend.

**Guide**: `gestione-offerte-commerciali` §8.3 aggiornata (la carta lo dice; un modello personalizzato solo se lo riporta chi lo
amministra). `documenti-e-stampe` **coerente**: descrive la forma dei dati e lo scarto, non le forme di ogni tipo.

⚠️ **L'ordine dei passi**, come Q-LD-6:
1. **Tid**: l'apply di `20261217-32` (con i due CSV del §17.12). Da qui lo standard dell'offerta non stampa (409
   `E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`) finché il backend produce la forma 3.
2. **Team BE/FE** (R-G2-2-BE): il builder dell'offerta in **forma 4**, perché porta `offerta.listino.prezzi_bloccati`; si corregge
   la frase del §17.9, 7 («la forma resta la 3») nella doc del BE (`template_offerta_iniziale`) e nei test che asseriscono la forma.
   Insieme, le due chiavi i18n della colonna (§17.12).
3. **Tid**: dopo il riavvio del backend, l'SQL una tantum delle copie degli emittenti, dato in chat il 2026-12-18 e non salvato nel
   repo (decisione di Tid). Stessa sostituzione, forma 4, pubblicata dalla data operativa; salta una copia con una bozza, con le
   condizioni ritoccate o con la versione che comincia oggi. Provato su dbdev in `ROLLBACK` il 2026-12-18: due copie (emittenti 32 e
   44) pubblicate, una versione resa obsoleta ciascuna. Una copia saltata resta `CONTESTO_SUPERATO` nello scarto.

**Fatto da Tid il 2026-12-18**: l'apply di `20261217-32` (passi 1 e 3 insieme, prima del passo 2), i pgTAP verdi, la doc
rigenerata, l'SQL delle copie. Su dbdev, alla data operativa, si stampano in **forma 4** con la frase: lo standard (template 2730,
versione 9108) e le copie degli emittenti 32 (template 74, versione 9109) e 44 (template 2530, versione 9110); nessuna copia
resta in forma 3.

⚠️ **Fino al passo 2 l'offerta non si stampa** su dbdev, né con lo standard né con le copie: il builder
(`offerta_document_context_builder.py`, `CONTEXT_VERSION = 3`) è indietro di una forma, e la stampa si ferma col 409, non con un PDF
sbagliato. Il builder porta già `offerta.listino.prezzi_bloccati` (§17.9): al BE resta la forma, la doc e i test
(`test_offerta_document_context_builder.py`).

### 17.14 Al team BE/FE: R-G2-2-BE, per completare (sessione DB, 2026-12-18)

**Lo stato del DB** (dbdev, 2026-12-18): `20261217-32` è applicato, e anche le copie degli emittenti sono passate alla forma 4 con
l'SQL una tantum (§17.13). Tutte le versioni dell'offerta che si stampano oggi leggono `offerta.listino.prezzi_bloccati` e sono in
**forma 4**. Il builder dichiara ancora la 3: ⚠️ **finché non cambia, l'offerta non si stampa** (409
`E_DOCUMENTI_VERSIONE_CONTESTO_DIVERSA`). Il passo è urgente.

**Perché la forma cambia**: il §17.9, 7 diceva «una chiave aggiunta non la cambia». È vero per i dati, ma la regola Q-LD-5 (2026-12-09)
lega la forma a ciò che il modello *legge*: un modello che legge `prezzi_bloccati` non va stampato da un builder che può non darla.
D-11 (a), decisa da Tid il 2026-12-18, sceglie la forma 4. Il DB non tocca il contenuto del contesto: la chiave c'è già.

**L'elenco chiuso**:

| # | Dove | Che cosa |
| --- | --- | --- |
| 1 | `backend/apps/vendite/services/offerta_document_context_builder.py` | `CONTEXT_VERSION = 4`. Il commento accanto dice perché: dalla 4 il contesto porta `offerta.listino.prezzi_bloccati` (D-11) |
| 2 | `backend/apps/vendite/tests/services/test_offerta_document_context_builder.py` | L'asserzione `context_version == 3` (riga 127) diventa 4 |
| 3 | Gli altri test che asseriscono la forma dell'offerta | Si cercano con `grep -rn "context_version\|versione_contesto" backend/apps`. Il 2026-12-18 non ce n'è un altro: `test_note_di_stampa.py` asserisce la 3 per preventivo e contratto, non per l'offerta, e resta così. `apps/documenti/tests/db/test_template_standard_db.py` legge la forma da `CONTEXT_VERSION`, e segue da solo |
| 4 | `docs/it/backend/vendite/manual/template_offerta_iniziale.md` | `_meta.context_version` vale **4**, e si spiega perché. Il modello iniziale riporta la frase dei prezzi nella sezione delle condizioni, come lo standard (§17.13) |
| 5 | La doc del BE che ripete il §17.9, 7 («la forma resta la 3»), se c'è: `api_offerte`, `offerte_service` | Si corregge |
| 6 | `frontend/src/locales/it.json` e `en.json` | `vendite.contratti.col_listino_versione_bloccata` e `vendite.offerte.col_listino_versione_bloccata`. Testo italiano «Prezzi bloccati» (in inglese, per esempio «Locked prices»). Sono le chiavi delle due colonne nuove (§17.12), che oggi mostrano la chiave nuda |
| 7 | Il riavvio del backend su dbdev | Da qui l'offerta si stampa di nuovo |

**Non serve**:
* un dato nuovo nel contesto: `prezzi_bloccati` c'è già dal §17.9;
* un passo sulle copie degli emittenti: le ha portate Tid (§17.13);
* un codice d'errore nuovo.

**Come si prova che è completo**:
* la suite del BE è verde;
* stampa su dbdev di tre offerte (con lo standard e con la copia di un emittente): a prezzi bloccati esce la prima frase, col listino
  la seconda, senza listino nessuna. Ci vuole anche il giro a video di Tid (§17.11);
* nelle liste di contratti e offerte, la colonna «Prezzi bloccati», da scegliere dal selettore, mostra l'etichetta tradotta.

**Dopo**: il BE segna 7n ✅ in questo brief, e la sessione DB chiude il brief (passo 8) quando c'è anche 7g.

### 17.15 R-G2-2-BE fatta (team BE/FE, 2026-12-18)

L'elenco del §17.14, riga per riga:

| # | Esito |
| --- | --- |
| 1 | `OffertaDocumentContextBuilder.CONTEXT_VERSION = 4`, col perché accanto (Q-LD-5, D-11) e la riga `v4` nella storia delle forme di `_meta` |
| 2 | `test_offerta_document_context_builder`: l'asserzione passa a 4 |
| 3 | Nessun altro test asserisce la forma dell'offerta (`grep` rifatto): `test_note_di_stampa` resta sulla 3 di preventivo e contratto, `test_template_standard_db` la legge da `CONTEXT_VERSION` |
| 4 | `template_offerta_iniziale.md`: `_meta.context_version` è la 4, col perché e con la conseguenza per una copia in forma 3 (409); il modello HTML riporta la frase dei prezzi nelle condizioni, lo stesso frammento di `20261217-32` |
| 5 | Né `api_offerte` né `offerte_service` ripetono «la forma resta la 3»: niente da correggere. La frase del §17.9, 7 è marcata superata |
| 6 | `vendite.contratti.col_listino_versione_bloccata` e `vendite.offerte.col_listino_versione_bloccata` in `it.json` («Prezzi bloccati») ed `en.json` («Locked prices»); `scripts/check_i18n_keys.py` pulito |
| 7 | Il backend su dbdev ricaricato (`kill -HUP` sul master gunicorn, worker nuovi alle 17:27) |

**Prove**: `test_offerta_document_context_builder` e `test_note_di_stampa` verdi; `test_template_standard_db` e
`test_versione_contesto_db` verdi sul DB reale (`ZEROERP_TEST_DB_E2E=1`, 13 test, in transazione annullata). Su dbdev
`documenti.fn_guard_versione_contesto(<versione>, 4)` passa sulle tre versioni che si stampano (9108 lo standard, 9109 e 9110 le
copie degli emittenti 32 e 44). **Non provato**: la stampa delle tre offerte dall'applicazione (con prezzi bloccati, col listino,
senza listino) e la colonna tradotta nelle due liste: restano al giro a video di Tid.

**Guide**: `gestione-offerte-commerciali` e `documenti-e-stampe` già esitate dalla sessione DB nel §17.13; il passo BE porta solo la
forma, che le guide non elencano tipo per tipo: **coerenti**.

**Revisione** (`/verifica`, 2026-12-18): il builder leggeva la colonna con `testata.get("listino_versione_bloccata")`, così una
testata senza la chiave dava `False` e la carta avrebbe detto «i prezzi seguono il listino» a un cliente con i prezzi bloccati, il
caso che la forma 4 esclude. Ora la legge per indice (la colonna è NOT NULL): una chiave mancante ferma la stampa. Due test nuovi in
`BuildContextOffertaPrezziBloccatiTests`: col listino e senza blocco esce `False` (il ramo mai provato), senza la chiave la stampa si
ferma. Il secondo è rosso col codice di prima, provato.

