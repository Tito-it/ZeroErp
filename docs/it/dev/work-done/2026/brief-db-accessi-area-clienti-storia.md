# Brief DB — Gli accessi e l'area clienti: archivio dei giri chiusi

> **Ultima revisione: 2026-12-06** (Tid). Archivio dei giri chiusi del brief degli accessi e dell'area clienti,
> aperto il 2026-11-25. Il documento vivo, con chi riparte, il piano a spunta, l'iscrizione da sé (§5.6), S-T5-a
> (§5.7) e i lotti dell'iscrizione ancora da fare (§5.15), è
> [brief-db-accessi-area-clienti.md](../../work-in-progress/brief-db-accessi-area-clienti.md).
> Qui, con la **numerazione originale**, perché le testate dei changeSet, i pgTAP, il codice BE e gli altri
> documenti citano i paragrafi: le decisioni e il giro 1, la veste revocata (§1-§2), il censimento (§3), il passo 3b
> col BE/FE (§4), il giro 2 (§5.1-§5.2), il passo 3c (§5.3), il giro 3 (§5.4), il giro 4 col piano BE/FE e B5
> (§5.5); le parti superate del §5.6 (§5.6-bis, spostate il 2026-12-03 con C1); in testa la tabella di «Chi riparte» e il piano a spunta com'erano il giorno dello spostamento.
> Spostato dal documento vivo il 2026-12-03 (Tid), senza riscrivere il contenuto: i numeri dentro sono fatti datati.
> I link relativi sono ricalcolati sulla cartella nuova.
> **Secondo spostamento, 2026-12-06** (Tid): l'analisi critica del 2026-12-03 (§5.8), la veste per soggetto o per
> azienda (§5.9), il giro «la veste cliente per azienda» con le due analisi critiche e la costruzione
> (§5.10-§5.13), il giro delle porte (§5.14) e i lotti chiusi dell'iscrizione, L1 … L6 (§5.15.2-§5.15.11), con la
> tabella di «Chi riparte» e il piano a spunta di quel giorno. Le richieste al team BE/FE dei lotti L1 … L6 e i due
> debiti del lotto L6 sono rimasti nel documento vivo (§5.15.13), dove si consolidano con L9.
> Restano nel documento vivo, e i rimandi lì vanno: §5.6, §5.6.5 («Che cosa si costruisce»), §5.6.6, §5.7, §5.15,
> §5.15.1 e dal §5.15.12 in poi.

## La tabella di «Chi riparte» com'era al 2026-12-03

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-3c-1 … D-3c-6, e il via al 3c-1~~: decise come proposto, 2026-11-27 | §5.3.3 | — |
| 2 | ~~team BE/FE~~ | ~~R-3c-1~~ risposta del 2026-11-27, letta dal DB: §5.3.4 | §5.3.4 | — |
| 3 | ~~Tid~~ | ~~apply del 3c-1~~ (`-01` … `-08`), 2026-11-27 | §5.3.7 | — |
| 4 | ~~Tid~~ | ~~apply di `-09`, `-10` e `ci_apply`, pgTAP col runner, doc auto-generata~~: fatto, verde, 2026-11-27 | §5.3.9 | — |
| 5 | ~~Tid~~ | ~~Il commit del giro DB~~: `1405f8ce4` (PR #268) | — | — |
| 6 | ~~team BE/FE~~ | ~~La richiesta unica: il verbo di `invito_inviato_at`, i test Django sulle fixture, `REVOCATA` nel filtro~~: fatta e committata il 2026-11-27 | §5.3.10 | — |
| 7 | ~~Tid~~ | ~~D-G3-1 e il via al giro 3~~: (a), 2026-11-27 | §5.4 | — |
| 8 | ~~sessione DB~~ | ~~Giro 3 (S64): i due changeSet, il pgTAP, la doc, provati sullo scratch~~: 2026-11-27 | §5.4.1 | — |
| 9 | ~~Tid~~ | ~~Apply di `20261127-43`, `-44`; `anagrafiche/test-accessi-altri-veste-utilizzabile-v1` col runner; doc auto-generata~~: fatto, verde, 2026-11-28 | §5.4.1 | — |
| 10 | ~~Tid~~ | ~~Il commit del giro 3, col cancello del testo di catalogo~~: `9be82d42c` | — | — |
| 11 | ~~team BE/FE~~ | ~~La richiesta del giro 3: `utilizzabile` nella lista e nella scheda~~: B1, B3, 2026-11-28 | §5.4.2, §5.5.7 | — |
| 12 | ~~Tid~~ | ~~Il via al giro 4, l'indice per credenziale e soggetto~~: 2026-11-28 | §5.5 | — |
| 13 | ~~Tid~~ | ~~D-G4-1, D-G4-2~~: sì, 2026-11-28 | §5.5.4 | — |
| 14 | ~~sessione DB~~ | ~~Giro 4: changeSet, pgTAP, doc, prova sullo scratch~~: 2026-11-28 | §5.5.6 | — |
| 16 | ~~Tid~~ | ~~Apply di `20261127-48` … `-50` e dei CSV; i pgTAP del §5.5.6 col runner app; doc auto-generata~~: 2026-11-28 | §5.5.6 | — |
| 17 | ~~Tid~~ | ~~Il commit dei giri 3 e 4~~: `9be82d42c` | — | — |
| 18 | ~~Tid~~ | ~~D-BE4-1 (il login «per chi»), D-BE4-2 (l'ordine)~~: come proposto, 2026-11-28 | §5.5.7 | — |
| 19 | ~~team BE/FE~~ | ~~B1-B4, B6, B7: lista, policy, scheda dei referenti, invito, doc, test~~: 2026-11-28 | §5.5.7 | — |
| 20 | ~~Tid~~ | ~~Il commit di B1-B4~~: `529e4d05d`, 2026-11-28 | — | — |
| 15 | ~~team BE/FE~~ | ~~B5: il login «per chi» (D-BE4-1), con la sua doc e i suoi test~~: fatto e verde, 2026-11-28 | §5.5.8 | — |
| 21 | ~~Tid~~ | ~~Il commit di B5, con la sua `/verifica`~~: 2026-11-28 | §5.5.8 | — |
| 22 | ~~sessione DB~~ | ~~La proposta sull'azienda e sull'utility del cliente iscritto da sé~~: 2026-11-28 | §5.6 | — |
| 23 | ~~Tid~~ | ~~D-IS-1-bis, D-IS-2-bis~~: (a) e come proposto, 2026-11-28 | §5.6.4 | — |
| 23-bis | ~~Tid~~ | ~~Il via all'analisi del giro dell'iscrizione~~: 2026-11-28 | §5.6.4 | — |
| 23-ter | ~~sessione DB~~ | ~~L'analisi del giro~~: 2026-11-28 | §5.6.5 | — |
| 23-quater | ~~Tid~~ | ~~D-IS-3 … D-IS-6~~: sì, 2026-12-03 | §5.6.5 | — |
| 23-quinquies | Tid | Il via al giro della porta che filtra (D-IS-4), poi alla costruzione dell'iscrizione | §5.6.5 | — |
| 24 | sessione DB | Il giro della porta che filtra (D-IS-4), poi la costruzione del giro dell'iscrizione | §5.6.5 | 23-quinquies |
| 24-bis | sessione DB, poi Tid | Q-BE-3, la credenziale dell'invito del portale (arrivata dal brief anagrafiche il 2026-11-29): l'analisi sul catalogo e D-QBE3, insieme al giro dell'iscrizione; poi la risposta al BE (R-BE6) | §5.6.6 | 23-quater |
| 25 | Tid | Il via al giro della veste cliente unica col ritiro dei rami shop (D-3c-6) | §5.3.6 | 24 |
| 26 | Tid | S-T5-a, arrivata dalla revisione di `anagrafiche` il 2026-12-01: in quale giro (proposta: con quello della veste cliente, che rilegge la strada della credenziale) | §5.7 | — |

## Il piano a spunta com'era al 2026-12-03


- **Fase 0 — Decisioni** (Tid)
  - [x] D-R1, D-R2, D-R4, D-R5 (brief BE accessi §1.3) — 2026-11-25
  - [x] Il brief DB è unico con il modello dell'area clienti, R-4 come primo giro — 2026-11-25
  - [x] D-R7: gli utenti tecnici lasciano il segno, e `fn_riattiva_utente_tecnico` lo toglie (b) — 2026-11-25
  - [x] D-R8: il segno vale per la coppia, non per la riga — 2026-11-25
  - [x] D-R9: il passaggio col BE in tre passi (3a, 3b, 3c) — 2026-11-25
- **Fase 1 — Analisi** (sessione DB)
  - [x] Le sezioni di linee-guida-sql del giro (§5-§5g, §2, §7f, §11.8); linee-guida-trigger per intero — 2026-11-25
  - [x] Le guide del §3.3, con l'esito — 2026-11-25
  - [x] Il censimento di chi scrive e chi legge `identita_digitali.attivo` (§3) — 2026-11-25
  - [x] La forma del controllo del permesso nei verbi (§2.3) — 2026-11-25
- **Fase 2 — Costruzione DB, giro 1**
  - [x] Le colonne del segno e il `CHECK` (`20261125-51`) — 2026-11-25
  - [x] Il guard della tabella e i codici nuovi (`-52`, CSV) — 2026-11-25
  - [x] Il permesso (`-53`), il verbo della revoca (`-54`) e quello del nuovo invito (`-55`) — 2026-11-25
  - [x] `fn_riattiva_utente_tecnico` col super admin e il segno tolto (`-56`, D-R7) — 2026-11-25
  - [x] `script.fn_stato_veste` con `REVOCATA` (`-57`) — 2026-11-25
  - [x] pgTAP che costruisce ogni caso, e il test della riattivazione adeguato (§2.6) — 2026-11-25
  - [x] Apply e corsa dei pgTAP (Tid): verdi — 2026-11-26
- **Fase 3 — Il passaggio col BE**
  - [x] 3a — DB consegna i verbi e la richiesta al BE (§4) — 2026-11-25
  - [x] 3b — BE passa dai verbi (§4.1; committato in `53420a057`) — 2026-11-26
  - [x] 3c — analisi critica sul catalogo vivo e piano (§5.3) — 2026-11-27
  - [x] 3c — R-3c-1, la risposta del BE e la lettura del DB (§5.3.4) — 2026-11-27
  - [x] 3c — D-3c-1 … D-3c-6 (Tid: come proposto) e il via al 3c-1 — 2026-11-27
  - [x] 3c-1 — DB: le aggiunte, scritte e provate sullo scratch (§5.3.7) — 2026-11-27
  - [x] 3c-1 — apply (Tid) — 2026-11-27
  - [x] 3c-3 — DB: l'app perde `UPDATE` e `DELETE`, anticipato nel giro (Tid), scritto e provato sullo scratch (§5.3.9) — 2026-11-27
  - [x] 3c-3 — apply di `-09`, `-10` (Tid), pgTAP verdi col runner — 2026-11-27
  - [x] 3c-2 — BE: la richiesta unica del §5.3.8 (§5.3.10, committato) — 2026-11-27
- **Fase 4 — Doc**
  - [x] Guida `risorse-umane-e-accessi` (§«La revoca»), guida dei processi automatici, `manual/identita_digitali` — 2026-11-25
  - [x] Doc auto-generata rigenerata dopo l'apply (le quattro funzioni nuove, la tabella, `fn_stato_veste`, `fn_riattiva_utente_tecnico`) — 2026-11-26
  - [x] A-6 chiuso nel brief BE accessi; riga «Accessi» di `PROJECT_CONTEXT` — 2026-11-26
- **Giro 2 — Le regole della veste e della sincronizzazione** (§5.1, T9: S5, S6, S22, S59-S63, S65, S66)
  - [x] Il via di Tid — 2026-11-26
  - [x] L'analisi sui corpi vivi (dbdev) — 2026-11-26
  - [x] D-G2-1 … D-G2-3 (Tid: sì alle tre proposte) e il primo numero libero — 2026-11-26
  - [x] 2a la sincronizzazione (S59, S5, S60): `-58`, `-59`, `-60` — 2026-11-26
  - [x] 2b i guard (S61, S62, S63): `-61` … `-66` — 2026-11-26
  - [x] 2c i verbi di creazione (S6, S65, S66) e 2d i nomi (S22): `-67` … `-70` — 2026-11-26
  - [x] La fixture dell'operatore persona (`-71`) e i pgTAP adeguati (§5.2) — 2026-11-26
  - [x] La correzione della fixture col runner app (`-73`) e i due test RLS del giro 10-ter (§5.2) — 2026-11-26
  - [x] Apply e corsa dei pgTAP (Tid): verdi; doc auto-generata rigenerata — 2026-11-26
  - [x] Il ritiro di `fn_crea_operatore_v2` (`90_end/20261127-06`, §5.3.7) — 2026-11-27
- **Giri 3-6** (§5)
  - [x] Giro 3, S64: analisi e proposta (§5.4) — 2026-11-27
  - [x] Giro 3, S64: D-G3-1 (a) e il via (Tid) — 2026-11-27
  - [x] Giro 3: `-43` la vista, `-44` il COMMENT, il pgTAP, la doc, la prova sullo scratch (§5.4.1) — 2026-11-27
  - [x] Giro 3: apply, pgTAP col runner (Tid), doc auto-generata — 2026-11-28
  - [x] Giro 3: la richiesta al BE/FE (§5.4.2, B1 e B3 del §5.5.7) — 2026-11-28
  - [x] Giro 4, l'indice per credenziale e soggetto: il via (Tid) — 2026-11-28
  - [x] Giro 4: il censimento e la proposta (§5.5) — 2026-11-28
  - [x] Giro 4: D-G4-1, D-G4-2 (Tid: sì) — 2026-11-28
  - [x] Giro 4: `-48` gli indici, `-49` e `-50` i due guard, il codice, i pgTAP (due nuovi o riscritti, quattro riportati sull'operatore), la doc, la prova sullo scratch (§5.5.6) — 2026-11-28
  - [x] Giro 4: apply, pgTAP verdi col runner app, doc auto-generata (Tid) — 2026-11-28
  - [x] Giri 3 e 4: il commit del DB (`9be82d42c`) — 2026-11-28
  - [x] Giri 3 e 4, lato BE/FE: il censimento e il piano unico (§5.5.7) — 2026-11-28
  - [x] Giri 3 e 4, lato BE/FE: D-BE4-1, D-BE4-2 (Tid: come proposto) — 2026-11-28
  - [x] Giro 4, BE/FE: B1-B4, B6, B7 (§5.5.7) — 2026-11-28
  - [x] Giro 4, BE/FE: B5, il login «per chi» (§5.5.5 punto 2, §5.5.8) — 2026-11-28
- **Giro dell'iscrizione da sé** (§5.6)
  - [x] La proposta sull'azienda e sull'utility del cliente iscritto da sé (§5.6) — 2026-11-28
  - [x] D-IS-1-bis (a), D-IS-2-bis come proposto (Tid, §5.6.4) — 2026-11-28
  - [x] Il via all'analisi del giro (Tid) — 2026-11-28
  - [x] Analisi del giro: il verbo sopra `fn_crea_cliente`, il token della conferma (D-3c-1), R-2, il freno, la pulizia (§5.6.5) — 2026-11-28
  - [x] D-IS-4, D-IS-5, D-IS-6: sì (Tid) — 2026-12-03
  - [x] D-IS-3: sì (Tid) — 2026-12-03
  - [ ] Il via (Tid) e il giro della porta che filtra (D-IS-4), prima dell'apertura
  - [ ] La costruzione del giro dell'iscrizione (§5.6.5, «Che cosa si costruisce»)
- **Giro della veste cliente unica**, col ritiro dei rami shop (D-3c-6): dopo l'iscrizione
  - [ ] il via di Tid
- **S-T5-a**, il confronto di `E_CREDENZIALE_ALTRA_PERSONA` (§5.7)
  - [x] Arrivata dalla revisione di `anagrafiche` §32 (Tid, 2026-12-01)
  - [ ] In quale giro (Tid)

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25. **A chi:** Tid; il team BE/FE per il §4.
> **Origine:** T9 di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §17.1 e R-4 di
> [brief-be-accessi-credenziale-e-vesti](brief-be-accessi-credenziale-e-vesti.md); il modello dei giri successivi
> sta in [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md). Un brief solo per decisione di Tid
> (2026-11-25).
> **Brief vicini verificati:** i tre dell'origine, che rimandano qui per il lavoro DB;
> [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md) §3.6 (la registrazione da sé: il giro
> dell'iscrizione la costruisce qui); [sviluppo-portale-shop](sviluppo-portale-shop.md) §1.4 e §3.2 (superati
> dall'analisi, si marcano al giro dell'iscrizione).
> **Guide verificate:** gli esiti di partenza al §3.3; la Fase 1 li completa.

---

## La tabella di «Chi riparte» com'era al 2026-12-06

**Riparte: Tid, con Q-CR-1 … Q-CR-4** (§5.15.12): l'analisi di L7, la madre della credenziale del cliente, è fatta il 2026-12-06 sul catalogo di dbdev; dopo le decisioni e il range, la sessione DB la costruisce. Con Q-CR-2 entra in L7 anche S-T5-a. L5 e L6 sono committati il 2026-12-06. L6, il token in una sede sola, è applicato il
2026-12-06 (§5.15.11: `20261206-18` … `-26` e il CSV; `-19` al secondo tentativo, dopo la correzione dell'operatore
`?` che il driver JDBC leggeva come segnaposto), verde col runner, con la doc auto-generata rigenerata. Q-TK-1 … Q-TK-3
decise il 2026-12-06 come proposto: la pulizia dei token col framework CLEANUP, il ponte del JSON nel DB, il verbo del
link dell'invito in L6. L5, la domanda d'iscrizione, è applicato e verde col runner il 2026-12-06 (§5.15.10: `20261206-11` … `-17` e tre CSV,
doc auto-generata); il termine delle domande decise è di 30 giorni. Q-IS-1 decisa il 2026-12-06: la pulizia delle
domande è il framework CLEANUP. L4, la finestra di correzione
dell'identificativo, è chiuso il 2026-12-06: `20261205-16` … `-24`, i due CSV e la correzione della verifica
`20261206-07` … `-10` sono applicati, verdi col runner, documentati e committati (§5.15.7 … §5.15.9). V-L4-3 (il
«secondo padre») è un limite dichiarato, col suo debito (§5.15.8); l'analisi e Q-FI-1 … Q-FI-4 (come proposto) sono del 2026-12-06 (§5.15.6). I lotti L1, L2 e L3 sono applicati, verdi col runner, documentati e committati: L2 e L3 il 2026-12-05
(§5.15.3, §5.15.4), L1, il codice fiscale coerente con la persona, il 2026-12-06 (§5.15.5). Il team BE/FE ha già
richieste di L1 … L3 nei loro paragrafi, ma si consolidano al lotto L9.** Il formato `predefinito` della colonna `principale` della lista
116, con le quattro righe della voce del registro dei residui, è applicato (Tid, 2026-12-04). Il BE/FE del §5.14.6 è fatto, verificato e
committato il 2026-12-04 sulla sessione `dev/backend-tid` (nove punti su nove, più le due correzioni della verifica:
§5.14.6, «Avanzamento BE/FE»). Il giro delle porte (`20261204-23` … `-35` e i CSV; D-PO-1 … D-PO-6, V-PO-1, V-PO-2) è applicato, verde col
runner, documentato e committato, 2026-12-04 (§5.14.5). Il BE/FE del §5.10.5 (punti 1 … 11) è committato
(`cc3e6b64f`, 2026-12-04). D2 non era scritta nel brief: la
proposta D-PO-5 la chiude con la guida. Il giro DB «la veste cliente per azienda» è chiuso e committato: lotti A …
H, 2026-12-04. Dopo le porte, l'iscrizione, col via di Tid (usa la funzione nuova della porta, §5.14.2 punto 3).
Il giro «la veste cliente per azienda» (§5.10.2, corretto dai §5.11.1 e §5.12) è costruito: lotti A … F applicati
da Tid il 2026-12-03 e 04, doc auto-generata rigenerata; lotto G: le fixture (`-59` … `-62`), D-VC-10 (a)
(`20261204-04`) e il builder del cliente con un conto in più (`20261204-05`) applicati il 2026-12-04; G1 … G6 fatti
il 2026-12-04 (G5: 15 file adeguati; G6: cinque file nuovi e due adeguati). La corsa di Tid sul G5 e sul G6 è
chiusa il 2026-12-04, tutto verde: tre file del G6 erano rossi come app per un difetto del test, corretti (§5.13,
«La corsa di Tid»). Il giro fin qui è committato (2026-12-04). La richiesta
al team BE/FE è consolidata al §5.10.5 (2026-12-04, punto 10 aggiunto col G5). Dopo il giro, l'iscrizione: «Che cosa
si costruisce» riscritta per intero (§5.6.5, C1, 2026-12-03); D-IC-1 … D-IC-4 decise (2026-12-03); aspetta il via
di Tid.

I giri chiusi (1, 2, 3b, 3c, 3, 4 e i passaggi BE/FE fino a B5, 2026-11-25 … 2026-11-28) sono nell'archivio
[brief-db-accessi-area-clienti-storia](brief-db-accessi-area-clienti-storia.md), con la
numerazione originale (§1-§5.5), insieme alla tabella di questa testata e al piano a spunta com'erano il 2026-12-03.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | ~~Tid~~ | ~~D-VA-1: la veste per soggetto o per azienda~~: (a), l'azienda sulla veste, 2026-12-03 | §5.9 | — |
| 2 | ~~sessione DB~~ | ~~L'analisi concreta di P-1 … P-7 sul catalogo, alla luce di D-VA-1~~: 2026-12-03 | §5.8.1 | — |
| 3 | ~~Tid~~ | ~~D-P1 … D-P8~~: come proposto, 2026-12-03 (con R-3-bis e D-P9) | §5.8.3, §5.8.4 | — |
| 4 | ~~Tid~~ | ~~Il via all'analisi del giro «la veste cliente per azienda»~~: 2026-12-03 | — | — |
| 5 | ~~sessione DB~~ | ~~L'analisi del giro, con le garanzie ritirate e la richiesta al BE/FE~~: 2026-12-03 | §5.10 | — |
| 6 | Tid | ~~D-VC-1 … D-VC-6~~ (come proposto, 2026-12-03); il via alla costruzione | §5.10.6 | — |
| 6-bis | Tid | ~~D-VC-7, D-VC-8 (il giro)~~: (b) e sì, 2026-12-03; ~~D-P10, D-P11 (l'iscrizione)~~: come proposto, 2026-12-03 | §5.11.5 | — |
| 6-ter | ~~Tid~~ | ~~D-VC-9 e le proposte E-2 … E-7~~: (a) e come proposto, 2026-12-03 | §5.12 | — |
| 6-quater | ~~Tid~~ | ~~D-IC-1 … D-IC-4~~: come proposto, 2026-12-03 | §5.6.5 | — |
| 7 | sessione DB | La costruzione del giro (§5.10.2 corretto da §5.11.1 e §5.12): lotti A … F e G1 … G6 fatti, 2026-12-04 | §5.13 | — |
| 7-bis | ~~Tid~~ | ~~La corsa dei pgTAP del G5 e del G6~~: verdi, tre file corretti, 2026-12-04 | §5.13, «La corsa di Tid» | — |
| 7-ter | ~~sessione DB~~ | ~~G7 (i presidi trasversali)~~: un presidio indietro, corretto; ~~lotto H (le guide)~~: 2026-12-04 | §5.13, «Il G7», «Il lotto H» | — |
| 7-ter-bis | ~~Tid~~ | ~~La corsa del presidio corretto~~: verde; ~~il presidio `prosecdef` di GR-8~~: sì, scritto (test 16-17), verde, 2026-12-04 | §5.13, «Il G7» | — |
| 7-ter-ter | ~~Tid~~ | ~~Lo storico delle vesti senza azienda~~: come proposto; ~~la doc rigenerata~~; commit, 2026-12-04 | §5.13, «Il lotto H» | — |
| 7-ter-quater | ~~Tid~~ | D1 del BE: ~~l'apply di `20261204-17` e `-18`, la corsa del pgTAP~~ (verde), commit, doc rigenerata, 2026-12-04 | §5.13, «La veste della sessione» | — |
| 7-ter-quinquies | ~~team BE/FE~~ | ~~Il commit del §5.10.5 (punti 1 … 11, P-PERCORSO)~~: `cc3e6b64f`, 2026-12-04 | §5.10.5, «Avanzamento BE/FE» | — |
| 7-ter-sexies | ~~sessione DB~~ | ~~L'analisi critica di R-PORTE-1, -2, -3~~: 2026-12-04 | §5.14 | — |
| 7-ter-septies | ~~Tid~~ | ~~D-PO-1 … D-PO-6, il via al giro delle porte~~: come proposto, 2026-12-04 | §5.14.4 | — |
| 7-ter-octies | ~~sessione DB~~ | ~~Il giro delle porte: `url`, principale, `fn_porta_dell_indirizzo`, il link, la lista; la richiesta al BE/FE~~: scritto e provato, 2026-12-04 | §5.14.5, §5.14.6 | — |
| 7-ter-octies-bis | ~~Tid~~ | ~~L'apply di `20261204-23` … `-33` e dei CSV, la doc rigenerata, la corsa dei pgTAP col runner~~ (verdi); ~~il commit~~, 2026-12-04 | §5.14.5, «Per Tid» e «La verifica» | — |
| 7-ter-octies-ter | ~~sessione DB~~ / Tid | ~~V-PO-1 e V-PO-2: `20261204-34`, `-35`, il test 14, la prova, l'apply e la doc rigenerata~~ (2026-12-04) | §5.14.5, «La verifica» | — |
| 7-ter-nonies | ~~team BE/FE~~ | ~~Il drawer sulla lista, il link dell'invito, i link al cliente (K-4), P-PERCORSO-2, le chiavi i18n della lista~~: fatto, verificato e committato, 2026-12-04 | §5.14.6, «Avanzamento BE/FE» | — |
| 7-quater | sessione DB | La costruzione dell'iscrizione (§5.6.5, «Che cosa si costruisce», riscritta il 2026-12-03), a lotti L1 … L9 | §5.15 | ~~il via di Tid~~ (2026-12-04) |
| 7-quater-bis | ~~Tid~~ | ~~Q-CF-1 … Q-CF-3, la coerenza del codice fiscale (il lotto L1)~~: come proposto, 2026-12-05 | §5.15.2 | — |
| 7-quater-ter | ~~Tid~~ | ~~Q-FI-1 … Q-FI-4, la finestra di correzione dell'identificativo (il lotto L4)~~: come proposto, 2026-12-06 | §5.15.6 | — |
| 7-quater-quater | ~~sessione DB~~ | ~~La costruzione di L4~~: scritto e provato, 2026-12-06 | §5.15.7 | — |
| 7-quater-quinquies | ~~Tid~~ | ~~L'apply di L4, la doc auto-generata, il runner, il commit~~: 2026-12-06 | §5.15.7 | — |
| 7-quater-sexies | ~~sessione DB nuova~~ | ~~`/verifica-db` su L4~~: fatto, 2026-12-06 | §5.15.8 | — |
| 7-quater-septies | ~~sessione DB~~ | ~~V-L4-1 e V-L4-2: la correzione~~ (`20261206-07` … `-10`), scritta e provata, 2026-12-06 | §5.15.9 | — |
| 7-quater-nonies | ~~Tid~~ | ~~L'apply di `20261206-07` … `-10`, il runner, la doc auto-generata, il commit di L4~~: 2026-12-06 | §5.15.9 | — |
| 7-quater-octies | ~~Tid~~ | ~~V-L4-3, il «secondo padre»~~: (b) limite dichiarato, scritto in guida e nota, 2026-12-06 | §5.15.8 | — |
| 7-quater-decies | ~~Tid~~ | ~~Q-IS-1, la pulizia delle domande~~: il framework CLEANUP, 2026-12-06 | §5.15.10 | — |
| 7-quater-undecies | ~~sessione DB~~ | ~~L5, la domanda d'iscrizione~~: scritto e provato, 2026-12-06 | §5.15.10 | — |
| 7-quater-duodecies | Tid | ~~L'apply di L5, il runner, la doc auto-generata~~ (verdi, 30 giorni confermati), ~~il commit~~ (con L6), 2026-12-06 | §5.15.10, «Per Tid» | — |
| 7-quater-terdecies | ~~sessione DB~~ | ~~L6, il token in una sede sola~~: Q-TK-1 … Q-TK-3 (Tid), scritto e provato, 2026-12-06 | §5.15.11 | — |
| 7-quater-quaterdecies | Tid | ~~L'apply di L6, il runner, la doc auto-generata, il commit (con L5)~~: 2026-12-06 | §5.15.11, «Per Tid» | — |
| 7-quater-quindecies | ~~sessione DB~~ | ~~L7, l'analisi sul catalogo~~: Q-CR-1 … Q-CR-4, 2026-12-06 | §5.15.12 | — |
| 7-quater-sexdecies | Tid | Q-CR-1 … Q-CR-4 (con Q-CR-2, S-T5-a); il range di L7 | §5.15.12 | 7-quater-quindecies |
| 7-quater-septdecies | sessione DB | La costruzione di L7, la madre della credenziale del cliente | §5.15.12 | 7-quater-sexdecies |
| 8 | sessione DB | Il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app | storia §5.3.6 | 7 |
| 9 | Tid | S-T5-a: in quale giro (proposta del 2026-12-06: in L7, Q-CR-2, dove il confronto passa nella madre della credenziale) | §5.7, §5.15.12 | — |

**Decisioni aperte di Tid:** Q-CR-1 … Q-CR-4, la madre della credenziale (§5.15.12); se coprire i clienti della veste per azienda in «Altri accessi» (un progressivo in più,
`dbops.fn_pgtap_crea_cliente` col quarto parametro: §5.13, «Il G6», in fondo); il giro di S-T5-a (§5.7; proposta: L7, Q-CR-2); D-M6, che aspetta il cantiere del negozio
([analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §7).
**Da committare:** l'analisi di L7 in questo brief (§5.15.12, solo documento). **Committati il 2026-12-06:** i lotti L5 (§5.15.10) e L6 (§5.15.11), applicati, verdi col
runner, con la doc auto-generata.
**Committato il 2026-12-04:** tutto il giro «la veste cliente per azienda» fino al G6, insieme (Tid, 2026-12-03: la documentazione si
committa con il giro). I changeSet `20261203-21` … `-62`, `20261204-04`, `20261204-05`; i CSV di `80_data` e il loop
dei grant (`20260205-41`); il provisioning; i pgTAP dei lotti G1 … G6; la doc auto-generata; le guide corrette
(`pgtap-come-si-scrive-un-test`, `soggetti-e-ruoli-anagrafici`, la nota `_sincronizzazione-accesso`); questo brief
con le analisi e le decisioni dal 2026-12-03. ⚠️ I `20261204-01` … `-03` sono di un altro brief
(`brief-db-tx-id-dei-guard`), e l'altra sessione li committa col suo.

## Il piano a spunta com'era al 2026-12-06

- **Giro dell'iscrizione da sé** (§5.6)
  - [x] La proposta sull'azienda e sull'utility del cliente iscritto da sé; D-IS-1-bis, D-IS-2-bis (Tid) — 2026-11-28
  - [x] L'analisi del giro (§5.6.5) — 2026-11-28
  - [x] D-IS-3 … D-IS-6 (Tid) — 2026-12-03
  - [x] L'analisi critica, la separazione dell'archivio, la riorganizzazione del brief (§5.8, §5.9) — 2026-12-03
  - [x] D-VA-1, la veste per soggetto o per azienda: (a), l'azienda sulla veste (Tid, §5.9) — 2026-12-03
  - [x] L'analisi concreta di P-1 … P-7 sul catalogo (§5.8.1) — 2026-12-03
  - [x] R-3-bis (l'ordine prima della verifica) e D-P9 (l'estero) (Tid, §5.8.4) — 2026-12-03
  - [x] D-P1 … D-P8, come proposto (Tid, §5.8.3) — 2026-12-03
  - [x] D-QBE3 (b) e il token unico, con D-P4 (§5.6.6) — 2026-12-03
- **Giro «la veste cliente per azienda»** (D-VA-1 a, D-P3: la porta e la veste cliente unica in un giro)
  - [x] Il censimento dei perimetri della controparte e la risposta sulla GUC (§5.8.1, P-3) — 2026-12-03
  - [x] Il via all'analisi (Tid) — 2026-12-03
  - [x] L'analisi del giro, le garanzie ritirate, le guide, la richiesta al BE/FE (§5.10) — 2026-12-03
  - [x] D-VC-1 … D-VC-6, come proposto (Tid, §5.10.6) — 2026-12-03
  - [x] L'analisi critica prima del via (§5.11.1): A1, A3, A4 accettati (Tid) — 2026-12-03
  - [x] D-VC-7 (b), D-VC-8 sì (Tid, §5.11.5) — 2026-12-03
  - [x] La seconda analisi critica, sul catalogo (§5.12) — 2026-12-03
  - [x] D-VC-9 (a), E-2 … E-7 come proposto (Tid, §5.12) — 2026-12-03
  - [x] Il via alla costruzione (Tid), dal `20261203-21` — 2026-12-03
  - [x] Lotti A … F: costruzione, prova, apply (Tid), doc auto-generata (§5.13) — 2026-12-04
  - [x] Lotto G, le fixture e D-VC-10 (a): `-59` … `-62`, `20261204-04`, apply (Tid) — 2026-12-04
  - [x] G1 … G4 (la corsa di partenza, i ritiri, le vesti, la RLS del cliente) e la `/verifica-db` — 2026-12-04
  - [x] G5, i permessi e le liste (Tid: prima del G6) — 2026-12-04
  - [x] G6, i test nuovi, col `20261204-05` (applicato da Tid) — 2026-12-04
  - [x] La corsa dei pgTAP del G5 e del G6 (Tid), i rossi corretti (§5.13, «La corsa di Tid») — 2026-12-04
  - [x] G7, i presidi trasversali: uno indietro, corretto (§5.13, «Il G7») — 2026-12-04
  - [x] La corsa di Tid sul presidio corretto (`script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`): verde — 2026-12-04
  - [x] Il presidio del `DEFINER` di GR-8 (Tid: sì), test 16-17 di `rls/test-rls-vesti-scope-emittente-v1` — 2026-12-04
  - [x] La corsa di Tid su `rls/test-rls-vesti-scope-emittente-v1` (17): verde — 2026-12-04
  - [x] Lotto H, le guide del §5.10.4, §5.12 e dei paragrafi «lascia al lotto H» (§5.13, «Il lotto H») — 2026-12-04
  - [x] La decisione sullo storico delle vesti senza azienda: come proposto (Tid, §5.13, «Il lotto H») — 2026-12-04
  - [x] La doc rigenerata (Tid) e il commit del G7 e del lotto H — 2026-12-04
  - [x] D1 del BE, la veste della sessione: `20261204-17`, `-18`, il pgTAP, le guide, il punto 11 del §5.10.5 — 2026-12-04
  - [x] L'apply di `20261204-17` e `-18`, la corsa di `script/test-fn-veste-della-sessione-v1` (verde), il commit — 2026-12-04
  - [x] Le pagine auto-generate di `fn_veste_della_sessione` e `fn_denominazione_della_credenziale` — 2026-12-04
  - [x] La richiesta al team BE/FE (§5.10.5), consolidata dopo i lotti A–F — 2026-12-04
- **Giro delle porte** (R-PORTE-1, -2, -3 del BE; §5.14)
  - [x] L'analisi critica sul catalogo e sulla guida: K-1 … K-5, la proposta, le guide (§5.14) — 2026-12-04
  - [x] D-PO-1 … D-PO-6 come proposto, e il via (Tid) — 2026-12-04
  - [x] Costruzione (`20261204-23` … `-33`, CSV), prova sullo scratch, pgTAP, guide (§5.14.5) — 2026-12-04
  - [x] La richiesta al team BE/FE (§5.14.6) — 2026-12-04
  - [x] L'apply (Tid) e la doc auto-generata — 2026-12-04
  - [x] La `/verifica-db` (§5.14.5, «La verifica») — 2026-12-04
  - [x] V-PO-1 e V-PO-2 decise come proposto (Tid) — 2026-12-04
  - [x] V-PO-1 e V-PO-2: `20261204-34` (il COMMENT) e `-35` (il percorso dall'url), il test 14 adeguato, la prova — 2026-12-04
  - [x] L'apply di `-34` e `-35`, la doc rigenerata (Tid) — 2026-12-04
  - [x] La corsa dei cinque pgTAP col runner dell'app: verdi (Tid) — 2026-12-04
  - [x] Il commit (col catalogo BB del backend allineato sulla funzione ritirata) — 2026-12-04
  - [x] Il BE/FE del §5.14.6, nove punti (sessione `dev/backend-tid`) — 2026-12-04
  - [x] Il commit del BE/FE del §5.14.6, dopo la verifica (Tid) — 2026-12-04
- **Costruzione dell'iscrizione** (§5.6.5, «Che cosa si costruisce», riscritta il 2026-12-03)
  - [x] L'analisi critica (§5.11.2): B1 ristretto al furto d'identità, B4 accettato, D-P12 (c), il nome
    `anagrafiche.iscrizioni` (Tid) — 2026-12-03
  - [x] D-P10, D-P11 come proposto (Tid, §5.11.5) — 2026-12-03
  - [x] «Che cosa si costruisce» riscritta per intero, i paragrafi superati del §5.6 nell'archivio (C1) — 2026-12-03
  - [x] D-IC-1 … D-IC-4 come proposto (Tid, §5.6.5) — 2026-12-03
  - [x] Il via di Tid — 2026-12-04
  - [x] Il piano a lotti e le domande del lotto L1 (§5.15) — 2026-12-04
  - [x] Q-CF-1 … Q-CF-3 come proposto (Tid, §5.15.2) — 2026-12-05
  - [x] L1, la coerenza del codice fiscale (punto 1): scritto e provato (§5.15.5) — 2026-12-05
  - [x] L1: apply (Tid), pgTAP verdi col runner, doc auto-generata, commit — 2026-12-06
  - [x] L2, le utility aperte all'iscrizione (punto 2): scritto e provato (§5.15.3) — 2026-12-04
  - [x] L2: apply (Tid) — 2026-12-05
  - [x] L2: doc auto-generata, pgTAP verdi col runner (Tid) — 2026-12-05
  - [x] L3, il soggetto da verificare, la verifica, il freno della fattura e della ricevuta (punto 3): scritto e provato (§5.15.4) — 2026-12-05
  - [x] L3: apply (Tid), pgTAP verdi col runner, doc auto-generata, commit — 2026-12-05
  - [x] L4: l'analisi sul catalogo, il censimento di GR-I-1, le domande Q-FI-1 … Q-FI-4 (§5.15.6) — 2026-12-06
  - [x] L4: Q-FI-1 … Q-FI-4 come proposto (Tid) — 2026-12-06
  - [x] L4, la finestra di correzione dell'identificativo (punto 4): scritto e provato (§5.15.7) — 2026-12-06
  - [x] L4: applicato, doc auto-generata (Tid) — 2026-12-06
  - [x] L4: `/verifica-db` (§5.15.8) — 2026-12-06
  - [x] L4: V-L4-3 limite dichiarato, in guida e nota (§5.15.8) — 2026-12-06
  - [x] L4: V-L4-1 e V-L4-2, la correzione scritta e provata (§5.15.9) — 2026-12-06
  - [x] L4: apply della correzione, verde col runner, doc auto-generata, verifica, committato (Tid) — 2026-12-06
  - [x] L5: Q-IS-1, la pulizia col framework CLEANUP (Tid, §5.15.10) — 2026-12-06
  - [x] L5, la tabella delle domande e la sua scadenza (punto 5): scritto e provato (§5.15.10) — 2026-12-06
  - [x] L5: apply (Tid), pgTAP col runner, doc auto-generata — 2026-12-06
  - [x] L5: commit (con L6) — 2026-12-06
  - [x] L6: Q-TK-1 … Q-TK-3 come proposto (Tid, §5.15.11) — 2026-12-06
  - [x] L6, il token in una sede sola e il verbo che lo consuma (punto 6): scritto e provato (§5.15.11) — 2026-12-06
  - [x] L6: apply (Tid), pgTAP col runner, doc auto-generata — 2026-12-06
  - [x] L6: commit (con L5) — 2026-12-06
  - [x] L7: l'analisi sul catalogo, Q-CR-1 … Q-CR-4 (§5.15.12) — 2026-12-06
  - [ ] L7: Q-CR-1 … Q-CR-4 e il range (Tid)
  - [ ] L7, la madre della credenziale del cliente (punto 7): scritta e provata
  - [ ] L8, i verbi dell'iscrizione e il freno per provenienza (punto 8)
  - [ ] L9, i codici, i pgTAP trasversali, le guide (punto 9)
  - [ ] Apply di ogni lotto (Tid), pgTAP col runner, doc auto-generata
  - [ ] La richiesta al team BE/FE
- **Dopo l'iscrizione**: il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app (storia §5.3.6; la
  fusione è passata nel giro «la veste cliente per azienda», D-P3)
  - [ ] Il via di Tid
- **S-T5-a**, il confronto di `E_CREDENZIALE_ALTRA_PERSONA` (§5.7)
  - [x] Arrivata dalla revisione di `anagrafiche` §32 (Tid) — 2026-12-01
  - [ ] In quale giro (Tid)

## 1. Le decisioni del giro 1

Quelle del 2026-11-25 nel brief BE (§1.3): D-R1 il segno lo toglie il nuovo invito e il blocco sta in un guard
della tabella; D-R2 vale per tutte le vesti; D-R4 l'app perde la scrittura diretta; D-R5 R-4 è il primo giro. In
più, lo stesso giorno:

| # | Decisione |
| --- | --- |
| D-R7 | **Gli utenti tecnici lasciano il segno anche loro**, e `script.fn_riattiva_utente_tecnico` è il verbo dell'amministratore che lo toglie. La regola resta una, senza eccezioni nel guard |
| D-R8 | **Il segno vale per la coppia** (credenziale, ruolo anagrafico, veste): una riga nuova sulla stessa coppia non lo aggira |
| D-R9 | **Il passaggio col BE in tre passi**: il DB consegna i verbi, il BE li usa, il DB ritira le scritture dell'app. Fra il primo e il terzo uno spegnimento fatto con l'`UPDATE` del BE non lascia il segno: si accetta, il sistema non è in produzione |

## 2. Il giro 1 — R-4, la veste revocata (costruito il 2026-11-25)

Il perché di ogni punto sta nel brief BE accessi §1.4; qui ciò che è stato costruito.

| ChangeSet | Che cosa |
| --- | --- |
| `20261125-51` (00_schema) | `revocata_at timestamptz`, `revocata_da_user_id integer` su `anagrafiche.identita_digitali`; `chk_identita_digitali_revoca_coerente`: i due insieme, e revocata ⇒ spenta |
| `-52` | `anagrafiche.trgfn_identita_digitali_guard_revoca`, trigger `trg_identita_digitali_a10_guard_revoca_ins_upd_dlt` |
| `-53` | `anagrafiche.fn_guard_gestione_veste(utente, tipo di veste)`: il permesso, per tipo |
| `-54` | `anagrafiche.fn_revoca_veste(identita_id) → era accesa`: spegne e mette il segno |
| `-55` | `anagrafiche.fn_togli_revoca_veste(identita_id) → ha tolto`: il nuovo invito toglie il segno dalla coppia |
| `-56` | `script.fn_riattiva_utente_tecnico`: `fn_guard_super_admin` in testa, il segno tolto con `-55` prima di riaccendere |
| `-57` | `script.fn_stato_veste`: `REVOCATA` subito dopo `ATTIVO` |
| CSV | `E_VESTE_REVOCATA` (CONFLITTO_STATO), `E_VESTE_REVOCA_SOLO_DAL_VERBO` (TECNICO), `E_VESTE_NON_TROVATA` (NON_TROVATO); messaggi 1544-1546 |

### 2.1 Il segno

«Chi» è la credenziale della sessione (`script.fn_utente_di_sessione`): lo storico non basta, `user_update` porta il
ruolo del database. Senza FK verso `django.auth_user` (§11.9). Una veste già revocata tiene il segno della prima
revoca: il verbo è idempotente.

### 2.2 Il guard

Tre regole, in quest'ordine: (1) il segno si scrive e si toglie solo dal **proprietario della tabella**
(`script.fn_is_proprietario_tabella`, senza GUC: l'app non può aprire la porta da sé), e una veste revocata non si
cancella; (2) una veste revocata non cambia coppia; (3) nessuna veste accesa su una coppia revocata, che arrivi da
`fn_accendi_veste`, da un `UPDATE` o da una riga nuova. La (3) vale anche per il proprietario: chi riapre toglie
prima il segno. La tabella non ha RLS, quindi il guard rilegge le altre righe della coppia da invocante.

### 2.3 Il permesso

Lo decide `anagrafiche.fn_guard_gestione_veste`, con i permessi che il backend chiede oggi alle stesse porte (letti
sul codice il 2026-11-25): `OPERATORE` → `script.fn_guard_super_admin` (amm_software); `CLIENTE_PORTALE` e
`SHOP_CUSTOMER` → `script.fn_guard_livello(…, 'anagrafiche', 'cliente', 'TUTTO')`; `FORNITORE_PORTALE` → lo stesso su
`fornitore`; ogni altro tipo → super admin. I verbi sono `SECURITY DEFINER` col `search_path` fissato, come i verbi
di magazzino. `fn_togli_revoca_veste` chiede il permesso anche quando non c'è niente da togliere.

⚠️ Il perimetro: i verbi ricevono l'id che il backend ha risolto dal cliente o dall'operatore sotto il suo scope,
come l'`UPDATE` di oggi; nessun controllo di perimetro in più a DB.

### 2.4 Le scritture che l'app perde (passo 3c)

`zeroerp_app` ha oggi `INSERT`, `UPDATE` su ogni colonna e `DELETE` su `identita_digitali`. Al passo 3c perde
l'`UPDATE` di `attivo` e delle colonne del segno, e il `DELETE`; si ritira dal loop dei grant (§11.8). Tre cose da
fare nello stesso giro, trovate costruendo il giro 1:

- `anagrafiche.fn_accendi_veste` e `script.fn_riattiva_utente_tecnico` sono INVOKER e scrivono `attivo` da app:
  diventano `SECURITY DEFINER`;
- `attivo` ha `DEFAULT true`: un'`INSERT` dell'app che non lo nomina nasce accesa. Con l'`INSERT` lasciato all'app,
  il default va a `false`, oppure anche la nascita passa dai verbi (`fn_crea_veste_portale` e le fabbriche);
- censire ogni scrittura diretta rimasta nel backend (la richiesta del §4).

⚠️ **I verbi di creazione li porta a DEFINER il giro 10-bis** di
[brief-db-porte-aperte-dalla-sola-guc](brief-db-porte-aperte-dalla-sola-guc.md) §14 (D-AD **b**, Tid, 2026-11-26):
`fn_crea_operatore` (e l'involucro `_v2`), `fn_crea_risorsa_umana`, `fn_crea_utente_tecnico`, i verbi dei legami di
profilo, con le fixture pgTAP. Una funzione si riscrive una volta sola: il 3c non li riscrive, li trova già DEFINER.
Qui restano `identita_digitali` (il grant, il default di `attivo`), `fn_accendi_veste`, `fn_riattiva_utente_tecnico`,
`fn_crea_veste_portale` e il ritiro del `_v2`. Se il 3c parte prima del 10-bis, l'ordine lo decide Tid.

### Garanzie ritirate

Nessuna in questo giro: si aggiungono rifiuti, non si tolgono garanzie. Lettori del segno lato DB: il guard e
`script.fn_stato_veste`. Si compila al passo 3c.

### 2.5 Che cosa cambia per chi c'era già

- **`script.fn_riattiva_utente_tecnico` chiede `SUPER_ADMIN` a DB.** Prima lo chiedeva solo il backend (la porta di
  amm_software). Un chiamante che la usava da un operatore qualunque ora riceve `E_PERMESSO_NEGATO`.
- **Lo stato `REVOCATA` è un valore nuovo** di `script.fn_stato_veste`, e quindi di `anagrafiche.vw_accessi_altri`.

### 2.6 La prova (2026-11-25, scratch `zeroerp_ruoli`)

- `scripts/prova_changeset.py` sui sette changeSet: estratto eseguito per intero, catalogo identico dopo il
  `ROLLBACK`. La precondition del `-56` (esiste `fn_togli_revoca_veste`) è falsa sullo scratch perché il `-55` non è
  applicato: all'apply gira dopo il `-55`.
- **`anagrafiche/test-veste-revocata-v1`**: 24/24. ⚠️ **Limite della prova:** sullo scratch l'owner non è membro di
  `zeroerp_app`, e `prova_changeset.py` lancia il pgTAP da owner, dove il guard lo riconosce proprietario: i test 4,
  5 e 16 («l'app scrive il segno da sé») lì sono rossi per costruzione. La corsa da 24/24 è una copia nello
  scratchpad che ridefinisce `fn_is_proprietario_tabella` dentro la transazione annullata e dice «non proprietario»
  solo intorno alle scritture dirette dell'app; i verbi DEFINER restano proprietario. La corsa vera è quella del
  runner di Tid, che il test lo lancia come app.
- **`script/test-fn-riattiva-utente-tecnico`** (runner owner), adeguato: il contesto è un super admin costruito dal
  test; nuovi i casi 7 (senza super admin), 7-bis, 8 (l'utente tecnico revocato), 9 (la riattivazione toglie il
  segno). 10/10.
- **Regressione**, senza e con l'estratto, nessun rosso nuovo: i presidi del catalogo errori
  (`test-catalogo-messaggi-errore-completo`, `test-vw-codici-errore-motivo-nominato`,
  `test-rubinetto-primo-motivo-v1`), `test-comment-al-presente-v1`, `test-riferimenti-morti-v1`,
  `test-security-definer-search-path-v1` e diciotto pgTAP che scrivono le vesti (area accessi, operatore, super
  admin, sync, roster, riattivazione, scope di processo…). Tre hanno un rosso già presente prima dei changeSet, uguale
  dopo: `test-identita-digitali-unique-multi-veste` (rosso in baseline, lo dice la sua pagina), 
  `test-sync-auth-user-is-active-multi-role`, `test-elimina-credenziale-v1`. Tutti e tre girano come app e la prova
  li lancia da owner; la causa del rosso non è indagata, ma è lo stesso test prima e dopo.
- Guardrail statici sui sette file: forme, COMMENT al presente, runOnChange, precondition, trigger generati, grant
  batch, letterali, timestamp: verdi.
- **Apply di Tid su dbdev il 2026-11-26**: i sette changeSet e i CSV; `test-veste-revocata-v1` e
  `test-fn-riattiva-utente-tecnico` verdi dal runner, cioè il primo come app: il limite della prova dello scratch è
  chiuso dalla corsa vera.

## 3. Il censimento (2026-11-25)

### 3.1 Chi scrive `attivo`

| Dove | Chi | Che cosa fa | Dopo il giro 1 |
| --- | --- | --- | --- |
| DB | `anagrafiche.fn_accendi_veste` | accende (invito, pulsante) | il guard la ferma su una coppia revocata |
| DB | `script.fn_riattiva_utente_tecnico` | accende l'utente tecnico | toglie prima il segno, col super admin |
| DB | `anagrafiche.fn_revoca_veste` | spegne e segna | nuovo |
| DB | `fn_crea_veste_portale`, `fn_crea_risorsa_umana_v2`, `fn_crea_utente_tecnico`, `fn_provisiona_dati_di_sviluppo`, le fabbriche pgTAP | inseriscono vesti | il guard rifiuta una veste accesa su una coppia revocata |
| BE | `AmmSoftwareRepository.disabilita_operatore` | spegne l'operatore con un `UPDATE` | passo 3b: `fn_revoca_veste` |
| BE | `PortaleRepository.disattiva_identita` (da `_disattiva_veste_common`) | spegne la veste portale o shop con un `UPDATE`, **solo se era accesa** | passo 3b: `fn_revoca_veste` sempre, anche sulla spenta |
| BE | `AuthRepository.attiva_identita` | accende, via `fn_accendi_veste` | invariato |

Nessun `DELETE` di vesti nel backend (il model `IdentitaDigitale` è `managed=False`, in sola lettura); a DB solo il
backfill di `80_data` del 2026-04-19, da owner.

### 3.2 Chi legge il segno

Il guard e `script.fn_stato_veste` (e da lei `anagrafiche.vw_accessi_altri`).

### 3.3 Le guide

| Guida / nota | Esito |
| --- | --- |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **guida indietro, aggiornata nel giro**: sezione «La revoca», stato `REVOCATA`, cessazione, rientro, tabelle di funzioni e guard; dice che il backend non passa ancora dai verbi |
| [processi-automatici-classe-e-identita](../../../guide/processi-automatici-classe-e-identita.md) | **guida indietro, aggiornata**: la riattivazione è del super admin e toglie la revoca |
| [contratto-guc-app](../../../guide/contratto-guc-app.md) | coerente: i verbi leggono l'utente da `script.fn_utente_di_sessione` (§4.4) |
| [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) | coerente: verbi col guard di permesso in prima riga |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) | contraddetta dal modello dell'area clienti: si riscrive coi giri successivi (analisi §6) |
| `pgtap-come-si-scrive-un-test`, `soggetti-e-ruoli-anagrafici`, `processi-pgagent-funzionali`, `automazione-db`, `Messaggi-di-Errore-e-Generazione-Log`, `_sincronizzazione-accesso`, `_ultimo-super-admin` | coerenti: oggetti in comune (la tabella, le fixture, il catalogo), regole che il giro non cambia |
| `manual/identita_digitali` | aggiornata: «La veste revocata non si riaccende», codici, test |

Orfano segnalato dallo script: `dbops.processi_identita`, che nessuna guida cita per nome. Non nasce da questo giro.

## 4. La richiesta al team BE/FE (passo 3b)

I verbi sono consegnati (`20261125-54`, `-55`) e aspettano l'apply. Lato BE:

1. **Lo spegnimento dell'amministratore passa da `anagrafiche.fn_revoca_veste(identita_id)`**, che ritorna se la
   veste era accesa:
   - `AmmSoftwareRepository.disabilita_operatore`, passo 1: al posto dell'`UPDATE … SET attivo = false`;
   - `InvitoPortaleService._disattiva_veste_common`: **sempre**, anche sulla veste già spenta con l'invito pendente
     (oggi spegne solo `if was_active`): è il caso che la revoca deve coprire. `was_active` si legge dal ritorno.
     `PortaleRepository.disattiva_identita` si ritira.
2. **Ogni invito e reinvito dell'amministratore chiama `anagrafiche.fn_togli_revoca_veste(identita_id)`** nella
   transazione in cui scrive il token: operatore (`InvitoOperatoreService.invia_invito`, `reinvia_invito`), cliente,
   fornitore e shop (`InvitoPortaleService`, dopo `_ensure_identita`). Il verbo è idempotente.
3. **I codici nuovi** nelle policy generate: `E_VESTE_REVOCATA` (CONFLITTO_STATO; arriva dal link di un invito
   vecchio, dal pulsante «Attiva shop» finché esiste, e da ogni accensione), `E_VESTE_REVOCA_SOLO_DAL_VERBO`
   (TECNICO), `E_VESTE_NON_TROVATA` (NON_TROVATO).
4. **Lo stato `REVOCATA`** di `script.fn_stato_veste` e di `anagrafiche.vw_accessi_altri`: chi mappa gli stati (lo
   stato accessi di `PortaleRepository`, la lista «Altri accessi», le costanti FE) lo riconosce; il pannello mostra
   «revocato».
5. **`script.fn_riattiva_utente_tecnico` chiede `SUPER_ADMIN` a DB**: la porta di amm_software lo chiede già; i test
   Django che la chiamano girano con un super admin.
6. ⛔ **Censisci chi scrive `anagrafiche.identita_digitali.attivo` e chi cancella vesti**, a partire dal §3.1:
   l'elenco non è chiuso. Ogni scrittura diretta rimasta si porta su un verbo prima del passo 3c, quando l'app
   perde il privilegio; se ne serve uno che non c'è, la richiesta torna al DB tutta insieme.
7. Nel [brief BE accessi](brief-be-accessi-credenziale-e-vesti.md) A-6 si chiude col guard (il pulsante passa da
   `fn_accendi_veste`, che ora rifiuta una veste revocata), e poi sparisce col ritiro del pulsante.

Dal giro 2 (2026-11-26, dopo l'apply di `20261125-58` … `-71`):

8. **`anagrafiche.fn_crea_operatore`** è il nome del verbo; `fn_crea_operatore_v2` resta un involucro con la stessa
   firma finché `AmmSoftwareRepository` non passa al nome nuovo. Poi il DB lo ritira: dite quando.
9. **Una credenziale senza nessuna veste si spegne**: il job e il trigger la portano a `is_active = false`. Il
   management command `sync_auth_user_active` (anche in `--dry-run`) la conta fra le riallineate; la sua doc e i
   test Django che si aspettano una credenziale senza vesti accesa vanno riletti. ⛔ Censite chi crea una
   credenziale senza darle subito una veste (`PortaleRepository.create_auth_user_portale` è la domanda R-BE6): se la
   veste arriva in un'altra transazione, la credenziale si spegne nel mezzo e la riaccende la veste.
10. **I codici nuovi**: `E_VESTE_TECNICA_SOLO_OPERATORE` (TECNICO) e `E_SUPER_ADMIN_SU_VESTE_TECNICA`
    (CONFLITTO_STATO: arriva se dall'amministrazione si dà il profilo SUPER_ADMIN all'utente di un processo).
11. **Le policy generate** nominano ancora `fn_crea_operatore_v2` e `fn_crea_risorsa_umana_v2` nei commenti: si
    rigenerano dal catalogo, che porta i nomi nuovi.

### 4.1 Il piano del BE/FE per il passo 3b (sessione BE, 2026-11-26)

**Regola del 2, ok di Tid il 2026-11-26:**

- **R2-a**: lo spegnimento ha una sede sola, `AuthRepository.revoca_veste(identita_id) → bool` (accanto ad
  `attiva_identita`), che chiama `fn_revoca_veste`; la usano `AmmSoftwareRepository.disabilita_operatore` e
  `InvitoPortaleService._disattiva_veste_common`. `PortaleRepository.disattiva_identita` si ritira.
- **R2-b**: il segno lo toglie `InvitoVeste.emetti`, nella transazione del token: è già il punto unico di ogni
  invito e reinvito (operatore, cliente, fornitore, shop). Le attivazioni dal lato cliente (`ProfileActivateShopView`)
  non lo toglono: è la chiusura di A-6.

| Blocco | Punti §4 | Che cosa |
| --- | --- | --- |
| B0 | — | Indici BB backend e frontend per intero; api.md §Tassonomia errori |
| B1 | 1 | La revoca da R2-a; `_disattiva_veste_common` revoca sempre, `was_active` dal ritorno. Il sync esplicito di `disabilita_operatore` si verifica sul corpo vivo prima di toccarlo |
| B2 | 2 | R2-b |
| B3 | 3, 10, 11 | Policy rigenerate dal catalogo (`genera_error_policies`), ripiego senza `%s` per i codici nuovi |
| B4 | 4 | `REVOCATA`: `STATI_ACCESSO`, filtro e OpenAPI della lista «Altri accessi», mappa di `PortaleRepository`; FE `STATO_VESTE`, severity, i18n, `PortaleAccessoPanel` (su `REVOCATA` «Invia», non «Disattiva»); catalogo FE e indice |
| B5 | 8 | `AmmSoftwareRepository` su `fn_crea_operatore`; poi il DB ritira il `_v2` |
| B6 | 5 | Test Django di `fn_riattiva_utente_tecnico` con un super admin |
| B7 | 9 | `sync_auth_user_active` (doc, test); `create_auth_user_portale` (R-BE6): la veste nasce nella stessa transazione? |
| B8 | 6 | Il censimento di chi scrive `attivo` e cancella vesti, con gli `INSERT` (il `DEFAULT true`, §2.4); verbi mancanti tornano al DB tutti insieme |
| B9 | 7 | A-6 nel brief BE accessi, con il test della veste revocata dal pulsante shop |
| B10 | — | Guide: `risorse-umane-e-accessi` (il BE passa dai verbi); catalogo BB backend (L801, L811) |
| B11 | — | Test dei soli moduli toccati |

**Esiti (sessione BE, 2026-11-26, da committare):**

| Blocco | Esito |
| --- | --- |
| B0 | Letti i due indici; aperte le voci BE L801, L804, L809, L811-L813, L861 e FE L338, L445 |
| B1 | `AuthRepository.revoca_veste` / `togli_revoca_veste` (nuovi, accanto ad `attiva_identita`). `disabilita_operatore`: il passo 1 revoca la veste di `get_veste_operatore_id`; passi 2-3 (rapporto, sync esplicito) invariati. `_disattiva_veste_common` revoca sempre, `disattivato` dal ritorno del verbo, `stato: REVOCATA` in risposta. `PortaleRepository.disattiva_identita` ritirato |
| B2 | `InvitoVeste.emetti` toglie il segno per primo, nella transazione del token. Gli altri inviti non chiamano il verbo da sé |
| B3 | `error_policies_generated.py` rigenerato (DB allineato a git: i sei codici nuovi sono nei CSV committati; uno è `E_OPERATORE_SCOPE_GLOBALE_SOLO_SUPER_ADMIN` del giro 10-ter, entrato con la stessa rigenerazione); ripiego senza `%s` per i sei; i commenti portano i nomi senza `_v2` |
| B4 | `REVOCATA` nella mappa di `PortaleRepository`, in `STATO_VESTE` (FE), rosso in `STATO_VESTE_MAP`, i18n it/en («Revocato»), `PortaleAccessoPanel`: su `REVOCATA` «Invia invito» e niente «Disattiva». ⛔ **Non** nel filtro di «Altri accessi» (Tid, 2026-11-26, dalla revisione): né in `STATI_ACCESSO` né in `STATI_FILTRO` di `AccessiAltriTab`, perché la vista non lo produce ancora (R-3b-1 qui sotto) e il filtro risponderebbe la lista vuota |
| B5 | `AmmSoftwareRepository.crea_operatore` chiama `fn_crea_operatore`; i manuali BE coi nomi nuovi. Nel BE nessuno nomina più `fn_crea_operatore_v2`: il DB lo può ritirare |
| B6 | Niente da adeguare: la porta è un'`AdminAPIView` (SUPER_ADMIN), e nessun test Django chiama la funzione sul DB vero |
| B7 | `sync_auth_user_active`: la testata dice che spegne anche la credenziale senza vesti; i test sono a mock e non ne dipendono. R-BE6: `create_auth_user_portale` gira nella stessa transazione di `_ensure_identita` (`InvitoPortaleService._invia_invito_common`), quindi la credenziale non resta mai senza veste. `AuthRepository.crea_auth_user` non aveva chiamanti fuori dal suo test: ritirato col test (Tid, 2026-11-26) |
| B8 | Il censimento qui sotto, R-3b-2 |
| B9 | A-6 chiuso dal guard nel brief BE accessi; la view «Attiva shop» lo dice nel commento |
| B10 | Guide e cataloghi: §4.3 |
| B11 | Test dei moduli toccati: 380 Django (uno `skip`, R-3b-1; ritirato dalla revisione, vedi R-3b-1) col DB vero acceso, 211 vitest, ruff verde, mypy pulito sui file di codice (i 6 rilievi stanno nei test, che `mypy.ini` esclude, e c'erano già). Nuovo `apps/core/tests/db/test_revoca_veste_db.py` (6 casi costruiti). Adeguati: `test_token_veste_db` (l'emissione vuole una veste vera), `test_operatore_altre_vesti_db` (dopo «Disabilita» l'attivazione passa dal nuovo invito; il contesto dei gesti di spegnimento è un SUPER_ADMIN dichiarato, non «il primo operatore attivo»), `test_accessi_db` (il presidio degli stati legge anche la vista), `test_invito_portale_service`. Dalla revisione: `PortaleAccessoPanel.spec.js` prova i pulsanti su `REVOCATA` e `PENDING` |

### 4.2 Le richieste del BE al DB per il passo 3c (2026-11-26)

- **R-3b-1, `anagrafiche.vw_accessi_altri.stato_accesso` non conosce `REVOCATA`.** Le vesti nel jsonb `vesti` portano
  lo stato giusto, ma l'aggregato «il migliore fra le vesti» ha `ATTIVO`, `PENDING`, `NON_SPEDITO` e poi `ELSE
  'DISATTIVO'`: una credenziale con tutte le vesti revocate risulta `DISATTIVO`, e un filtro `stato_accesso=REVOCATA`
  risponderebbe **la lista vuota, senza errore**. Il presidio BE non lo vedeva, perché leggeva il corpo di
  `fn_stato_veste` e non la vista. Ora la legge. Fino al changeSet `REVOCATA` **resta fuori dal filtro** (Tid,
  2026-11-26): il BE lo rifiuta con un 400, il FE non lo offre. `test_uno_stato_che_la_vista_impara_entra_nel_filtro`
  diventa rosso quando la vista lo produce: allora si aggiunge a `STATI_ACCESSO` (BE) e a `STATI_FILTRO`
  (`AccessiAltriTab`) nello stesso giro, nell'ordine scelto dal DB. La posizione nell'ordine la decide il DB. Proposta: dopo `NON_SPEDITO` e prima di `DISATTIVO`, perché
  una veste spenta senza segno si riapre con un invito come una revocata, ma la revocata dice di più.
- **R-3b-2, il censimento di chi scrive le vesti dal BE** (§4 punto 6). La ricerca copre SQL su più righe e ORM in
  `backend/apps`, fuori dai test. Dopo il 3b:
  - `attivo` e il segno si scrivono **solo dai verbi**: `fn_revoca_veste`, `fn_togli_revoca_veste`,
    `fn_accendi_veste`, `fn_crea_veste_portale`, `fn_crea_operatore`, `fn_riattiva_utente_tecnico`;
  - **nessun `DELETE`** e nessun `INSERT` diretto: la nascita passa da `fn_crea_veste_portale` (invito spento, shop
    acceso) e da `fn_crea_operatore`. Il `DEFAULT true` di `attivo` non tocca il codice applicativo;
  - **resta un `UPDATE` diretto**: `AuthRepository.set_invito_inviato_at`, `SET invito_inviato_at = now()`, che
    filtra su `id` e `auth_user_id`. Non tocca `attivo` né il segno. Se il 3c toglie all'app l'`UPDATE` della
    tabella intera e non per colonna, serve un verbo (`fn_segna_invito_inviato`?);
  - fuori dalla tabella: `disabilita_operatore` scrive ancora `risorse_umane.attivo` e `valido_al` con un `UPDATE`
    diretto, dopo la revoca;
  - ⚠️ **I test Django sul DB vero scrivono `attivo` direttamente** per costruire i casi: `test_accessi_db`,
    `test_operatore_valido_al_db`, `test_login_credenziale_db`, `test_revoca_veste_db`, `test_commessa_testata_db`
    (e `tecnica` in `test_operatori_senza_utenti_tecnici`); con un `INSERT` diretto della veste, spenta,
    `test_token_veste_db` e `test_operatore_altre_vesti_db` (revisione del 2026-11-26). Al 3c si rompono. La strada va decisa insieme: una
    fixture `dbops.fn_pgtap_*` per spegnere e accendere una veste, come per i pgTAP, oppure i verbi.
- **Il ritiro di `fn_crea_operatore_v2`**: il BE è passato (B5). Restano i due chiamanti DB del §5.2.

### 4.3 Guide e cataloghi del passo 3b

`scripts/guide_coinvolte.py` sui file del diff, senza i due file generati dal catalogo errori e senza le traduzioni,
che nominano tutto:

- [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md): **guida indietro, aggiornata**. Il «⚠️ il
  backend non passa ancora dai due verbi» del §«La revoca» ora descrive i punti che passano dai verbi e il pulsante
  shop che si ferma;
- `architettura-multi-face-auth`: resta contraddetta dal modello dell'area clienti, si riscrive coi giri 3-6. Le
  sue righe sulla disattivazione (§8.1) restano vere;
- `architettura-permessi-e-autorizzazioni`, `processi-automatici-classe-e-identita`, `contratto-guc-app`,
  `_sincronizzazione-accesso`, `_ultimo-super-admin`: **coerenti** (i verbi col guard in testa, l'utente dalla
  sessione, la sync dai trigger);
- le altre trenta: oggetti in comune coi repository toccati, che nominano altri domini (clienti, fatturazione,
  pratiche…). Regole invariate, **coerenti**;
- manuali BE aggiornati: `api_invito_portale_shop` (stato `REVOCATA`, la risposta della disattivazione),
  `api_amm_software` (§1.5 «Disabilita» è una revoca, il filtro `stato_accesso`), `api_invito_operatore` (il nome
  nuovo);
- cataloghi BB: BE L801 (`emetti` toglie il segno), L809 (`revoca_veste`, `togli_revoca_veste`), L811, L812
  (`disattiva_identita` ritirato); FE L338, L445 (`REVOCATA`). Indici rigenerati.

## 5. I giri successivi

Il tema T9 di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) (§17.1) porta qui, oltre a R-4,
le segnalazioni S5, S6, S22, S59-S67 e R-BE6; il modello dei giri 3-6 sta in
[analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §5.1 e §8. Ogni giro si dettaglia qui quando parte.

### 5.1 Giro 2 — Le regole della veste e della sincronizzazione (analisi del 2026-11-26)

Letto sui corpi vivi di dbdev (`pg_get_functiondef`, `pg_trigger`). Il dettaglio di partenza di ogni voce è nel brief
anagrafiche §16.2-§16.3. Non aspetta il BE, salvo 2d.

**2a — La sincronizzazione di `is_active`**

| # | Fatto sul vivo | Proposta |
| --- | --- | --- |
| S59 | Il trigger di sync della veste è `AFTER INSERT` e `AFTER UPDATE OF attivo, valido_dal, valido_al, ruolo_applicativo, auth_user_id`, e chiama la sync solo su `NEW.auth_user_id`: una veste cancellata, o spostata su un'altra credenziale, lascia la credenziale di prima com'era. `fn_sync_auth_user_is_active` su una credenziale senza vesti la spegne, ma nessuno la chiama; il job guarda solo le credenziali che hanno vesti | il trigger scatta anche sul `DELETE` e, quando la credenziale cambia, sincronizza **tutte e due**; per il job vedi D-G2-1 |
| S60, S5 | Il cambio di `soggetto_ruolo_id` e di `tecnica` della veste non è fra le colonne del trigger; il trigger del rapporto scatta solo su `UPDATE OF attivo, valido_dal, valido_al`, non sull'`INSERT` né sul cambio di `soggetto_ruolo_id` | le colonne entrano; il rapporto sincronizza anche all'`INSERT` e al cambio di ruolo, su tutte e due le credenziali. Il terzo caso di S5 (il soggetto spento) non si raggiunge per costruzione: lo spegnimento del soggetto è bloccato dai suoi `soggetti_ruoli`, e una veste ha sempre un ruolo; si dichiara, non si costruisce |

Il pgTAP `test-sync-auth-user-is-active-multi-role`, rosso in baseline, ha il caso 3 scritto sulla scelta di oggi
(«nessuna modifica» su una credenziale senza vesti): si riscrive con D-G2-1.

**2b — I guard**

| # | Fatto sul vivo | Proposta |
| --- | --- | --- |
| S61 | Il guard dell'ultimo SUPER_ADMIN sulla veste scatta `WHEN` cambiano `attivo` o le date, e dentro esce se non è uno spegnimento o una scadenza. L'invariante che rilegge (`fn_check_almeno_un_super_admin_attivo`, da `fn_identita_super_admin_senza_scadenza`) conosce già veste, rapporto e credenziale bloccata: è il cancello a essere stretto | il trigger scatta anche sul cambio di `auth_user_id`, `soggetto_ruolo_id`, `ruolo_applicativo`, `tecnica`; dentro, se la veste di prima era SUPER_ADMIN, rilegge l'invariante senza filtrare la forma del cambio. Il rapporto: il guard scatta anche sul `DELETE` (la porta di manutenzione) |
| S62 | `trgfn_risorse_umane_guard_identita_attiva` cerca la veste accesa su `NEW.soggetto_ruolo_id` | cerca su `OLD` e `NEW` |
| S63 | Il guard di coerenza legge `tecnica` solo nel ramo `OPERATORE`; nessun controllo sul SUPER_ADMIN di un'identità tecnica; `fn_is_super_admin_account` non esclude `tecnica`. Fatto datato: su dbdev zero vesti tecniche fuori dall'operatore e zero SUPER_ADMIN su una tecnica | D-G2-3 |

**2c — I verbi di creazione**

| # | Fatto sul vivo | Proposta |
| --- | --- | --- |
| S6 | `fn_crea_risorsa_umana_v2(…, p_is_super_admin boolean DEFAULT false, p_attivo boolean DEFAULT true)`: la veste nasce accesa per default, contro la regola «nasce spenta»; `p_is_super_admin` senza credenziale si ignora in silenzio | `p_attivo DEFAULT false` (cambio di default: `CREATE OR REPLACE`, firma invariata; il solo chiamante, `fn_crea_operatore_v2`, lo passa); super admin senza credenziale: un codice |
| S65 | `p_valido_dal` passato `NULL` muore sul NOT NULL del rapporto (23502); chiamata da sola non controlla una veste `OPERATORE` spenta già sulla credenziale | `NULL` ripiega sul giorno operativo, come per la veste; la veste spenta esistente: un codice |
| S66 | `fn_provisiona_dati_di_sviluppo` al rilancio riaccende le vesti ma non rimette il SUPER_ADMIN di `dev.smoke`, le date, il rapporto | il rilancio riallinea anche questi |

**2d — I nomi `_v2` (S22)**: `fn_crea_operatore_v2` e `fn_crea_risorsa_umana_v2` non hanno una versione accanto.
Chiamanti: nel BE `AmmSoftwareRepository` (una chiamata) e le policy generate; nel DB `fn_provisiona_dati_di_sviluppo`
e la fixture `dbops.fn_pgtap_crea_operatore_umano`; i pgTAP (17 file fra BE e pgTAP nominano i due nomi). D-G2-2.

| # | Decisione | Proposta |
| --- | --- | --- |
| D-G2-1 | Una credenziale **senza nessuna veste** resta accesa? Oggi il modello non la ammette (il presidio `vw_credenziali_da_sanare` la dice `NESSUNA_VESTE`) ma il job la lascia accesa | **sì, si spegne**: il trigger quando se ne va l'ultima veste, il job per quelle nate senza (`fn_crea_auth_user` senza veste). Da verificare prima: le credenziali senza veste che servono (un superuser Django, gli account di sviluppo) |
| D-G2-2 | I nomi senza `_v2`, e come si passa | `fn_crea_operatore`, `fn_crea_risorsa_umana`. Il DB crea i nomi nuovi e tiene i `_v2` come involucro sottile finché il BE non passa (lo stesso schema in tre passi di D-R9), poi li ritira |
| D-G2-3 | `tecnica = true` fuori dalla veste `OPERATORE`, e il SUPER_ADMIN su un'identità tecnica | **si rifiutano tutti e due**: il guard di coerenza per il primo, il guard dei binding per il secondo; `fn_is_super_admin_account` esclude `tecnica` |

### 5.2 Giro 2 costruito (2026-11-26)

| ChangeSet | Che cosa |
| --- | --- |
| `20261125-58` | sync della veste: anche sul `DELETE` e sulla credenziale di prima; colonne `soggetto_ruolo_id`, `tecnica` |
| `-59` | sync del rapporto: `INSERT`, `DELETE`, cambio di ruolo, su ogni credenziale con una veste OPERATORE sul ruolo nuovo e di prima |
| `-60` | `fn_sync_auth_user_expired`: anche la credenziale senza vesti (si spegne) |
| `-61` | guard dell'ultimo SUPER_ADMIN sulla veste: anche credenziale, ruolo, tipo, `tecnica` |
| `-62` | guard dell'ultimo SUPER_ADMIN sul rapporto: anche il `DELETE` |
| `-63` | guard del rapporto acceso: anche il ruolo di prima |
| `-64` | guard di coerenza della veste: `tecnica` solo sull'operatore; la veste che diventa tecnica col SUPER_ADMIN |
| `-65` | guard dei binding: il SUPER_ADMIN non si lega a un'identità tecnica |
| `-66` | `fn_is_super_admin_account` esclude `tecnica` |
| `-67` | `fn_crea_risorsa_umana` (nuova): veste spenta per default, SUPER_ADMIN senza credenziale e veste OPERATORE già presente rifiutati, `valido_dal` vuoto ripiega |
| `-68` | `fn_crea_operatore` (nuova, il corpo del `_v2`); `fn_crea_operatore_v2` diventa un involucro `LANGUAGE sql` |
| `-69` | `fn_provisiona_dati_di_sviluppo`: il rilancio rimette soggetto, rapporto, date, revoca e SUPER_ADMIN; chiama `fn_crea_operatore` |
| `-70` | `fn_crea_risorsa_umana_v2` ritirata (nessun chiamante dopo il `-69`) |
| `-71` | `dbops.fn_pgtap_crea_emittente_operatore(…, p_persona)`: l'operatore dell'azienda può essere una persona |
| `-73` | La stessa fixture: con `p_persona` l'azienda entra nel perimetro da `dbops.fn_pgtap_sposta_scope_operatore` (il verbo), non da `script.fn_applica_user_emittenti_scope`, che l'app non esegue. Il `-71` si fermava col runner app con «permesso negato» (corsa di Tid, 2026-11-26); la prova sullo scratch gira da owner e non lo vedeva |
| CSV | `E_VESTE_TECNICA_SOLO_OPERATORE` (TECNICO), `E_SUPER_ADMIN_SU_VESTE_TECNICA` (CONFLITTO_STATO); le note del catalogo coi nomi nuovi |

**Scostamenti dall'analisi.**

- S6 e S65 non si scrivono sul `_v2` e poi si ricopiano: nascono direttamente in `fn_crea_risorsa_umana`, e il `_v2`
  si ritira nello stesso giro, perché i suoi chiamanti sono solo nel database.
- `fn_crea_operatore_v2` resta come involucro: lo chiamano il backend, `fn_crea_primo_amministratore` e la fixture
  `dbops.fn_pgtap_crea_operatore_umano`. I due chiamanti DB passano al nome nuovo nel giro che ritira il `_v2`.
- S61 sull'identità guarda anche `tecnica`: con D-G2-3 una veste SUPER_ADMIN non diventa tecnica, ma il guard
  dell'ultimo amministratore resta la rete.
- **D-G2-3 ha trovato nove pgTAP** che legavano il SUPER_ADMIN all'utente tecnico della fixture
  `fn_pgtap_crea_emittente_operatore`, contro il COMMENT della fixture stessa («non usarlo dove il soggetto è
  l'operatore umano»). La fixture si estende con `p_persona` (`-71`), e in quei test l'operatore che diventa
  SUPER_ADMIN nasce persona. Due test costruivano a mano i casi che ora si rifiutano (un SUPER_ADMIN su un utente
  tecnico, una veste tecnica trasformata in `API_CLIENT`): corretti tenendo il caso che provano.

**La prova** (scratch `zeroerp_ruoli`, 2026-11-26):

- estratto dei quattordici changeSet eseguito per intero; dopo l'estratto la precondition del `-70` vale, ogni nome
  ha una sola firma e i trigger sono montati come previsto;
- `anagrafiche/test-vesti-sync-e-guard-v1` (nuovo): 14/14. I casi 1-9 costruiscono il comportamento; 10-14 sono
  **presidi di forma** (S61, S62, S60, l'esclusione di `tecnica`), perché il caso vero chiede di spegnere ogni altro
  amministratore o di fabbricare una seconda persona col suo ruolo e senza rapporto;
- adeguati: `test-sync-auth-user-is-active-multi-role` (il caso 3 era scritto sulla scelta di prima: era il rosso in
  baseline), i sei test che chiamavano `fn_crea_risorsa_umana_v2`, `test-character-n-v1` (il nome nuovo nel
  registro), `test-fn-get-credenziale-per-email-v1`, `test-profili-accesso-guard-ultimo-super-admin`,
  `test-vw-processi-roster` e i nove della fixture;
- regressione senza e con l'estratto su 52 pgTAP (i 37 del primo elenco, più i test che legano il SUPER_ADMIN o
  usano la fixture): 49 verdi. I tre rossi sono gli stessi prima e dopo: `test-veste-revocata-v1` (il limite della
  prova da owner, §2.6), `test-guard-attivo-occhi-del-proprietario-v1` e `test-rls-listini-ef-whitelist-write`
  (i casi di perimetro, rossi da owner per costruzione: 4 e 2 rossi anche prima delle modifiche);
- guardrail statici sui quattordici file: verdi.

**Guide del giro 2** (`scripts/guide_coinvolte.py` sui quattordici changeSet): `risorse-umane-e-accessi` **guida
indietro, aggiornata** (trigger di sync, job, la sync che non vede solo il tempo, R6 con `tecnica` e SUPER_ADMIN, i
nomi nuovi); `pgtap-come-si-scrive-un-test` e `manual/fn_pgtap_crea_emittente_operatore` **aggiornate**
(`p_persona`); `architettura-permessi-e-autorizzazioni` **aggiornata** (il SUPER_ADMIN è di una persona);
`architettura-multi-face-auth` solo i nomi (resta contraddetta dal modello, si riscrive coi giri 3-6);
`soggetti-e-ruoli-anagrafici`, `gestione-degli-indirizzi` coerenti (oggetti in comune col provisioning, regole
invariate). Le pagine `manual/` di `fn_crea_risorsa_umana` e `fn_crea_operatore` prendono il nome nuovo.
- ⚠️ Rischio dichiarato: su un database nato da zero `script.fn_pgtap_set_contesto_operatore()` costruisce un utente
  tecnico come operatore di contesto. Un test che lo fa SUPER_ADMIN si ferma con `E_SUPER_ADMIN_SU_VESTE_TECNICA`. I
  test che lo fanno li ho cercati per nome; la corsa intera di Tid è la prova.

**L'apply** (Tid, dbdev, 2026-11-26): verde dopo due correzioni che la prova da owner non poteva vedere.

- **L'ordine delle preCondition.** Il provisioning chiedeva `fn_crea_operatore`, che nasceva nel numero dopo:
  l'apply si è fermato. I due file, non ancora applicati, si sono scambiati di numero (`-68` la funzione, `-69` il
  provisioning).
- **Il runner app.** Il ramo `p_persona` del `-71` chiamava `script.fn_applica_user_emittenti_scope`, che l'app non
  esegue: ogni test con `p_persona` si fermava con «permesso negato». Il `-73` passa dal verbo, con
  `dbops.fn_pgtap_sposta_scope_operatore`.
- **Due test RLS del giro 10-ter** (`brief-db-porte-aperte-dalla-sola-guc` §10-ter, sessione parallela):
  `rls/test-rls-fatture-satelliti-functional` e `rls/test-rls-fondi-fattura-source-functional` toglievano l'azienda
  all'operatore per il caso «whitelist vuota», che dal `20261125-74` si rifiuta. Il caso ora è di un secondo operatore
  nato senza azienda, come negli altri tredici file di quel giro.
- Suite pgTAP di Tid: verde. Doc auto-generata rigenerata da Tid.

### 5.3 Il passo 3c — analisi critica del 2026-11-27

Letto sul catalogo di dbdev il 2026-11-27 (`pg_proc`, `pg_trigger`, `information_schema`), dopo il giro 10-bis di
[brief-db-porte-aperte-dalla-sola-guc](brief-db-porte-aperte-dalla-sola-guc.md) (archiviato il
2026-11-27) e dopo il 3b.

#### 5.3.1 Che cosa c'è oggi

| Oggetto | Sul vivo | Che cosa vuol dire per il 3c |
| --- | --- | --- |
| `identita_digitali`, grant di `zeroerp_app` | `SELECT`, `INSERT`, `UPDATE`, `DELETE` su ogni colonna; nessuna voce nel loop `20260205-41` | la postura è ancora tutta da scrivere |
| `attivo` | `DEFAULT true` | contro «la veste nasce spenta» (S67, analisi §4) |
| `fn_accendi_veste` | INVOKER, senza guard, `EXECUTE` all'app; `UPDATE` di `attivo` | senza l'`UPDATE` dell'app si ferma: deve diventare DEFINER |
| `script.fn_riattiva_utente_tecnico` | INVOKER, guard del super admin già in testa (`-56`) | DEFINER, senza altro |
| `fn_crea_veste_portale` | INVOKER, senza guard; scrive con `script.fn_scrivi_riga_da_jsonb` | senza l'`INSERT` dell'app si ferma |
| `fn_crea_operatore`, `fn_crea_utente_tecnico`, `fn_revoca_veste`, `fn_togli_revoca_veste`, `fn_crea_primo_amministratore`, il provisioning | DEFINER | già a posto (10-bis, giro 1) |
| `fn_crea_risorsa_umana`, `script.fn_applica_crea_utente_tecnico` | INVOKER, in `v_fn_riservate` | primitive chiamate solo da DEFINER: a posto |
| `fn_crea_operatore_v2` | in `v_fn_riservate`; `pg_depend` senza dipendenti; ne parla solo un commento nel corpo di `fn_crea_auth_user` | si ritira: nessun chiamante, DB o BE (B5) |
| `vw_accessi_altri.stato_accesso` | `ATTIVO` › `PENDING` › `NON_SPEDITO` › `ELSE 'DISATTIVO'` | R-3b-1 |
| trigger della tabella | solo il guard della revoca legge il proprietario; audit e storico registrano `current_user` | coi verbi DEFINER, `user_update` e lo storico portano `zeroerp_owner` invece di `zeroerp_app` (§5.3.2) |
| pgTAP che scrivono la tabella direttamente | 28 file con `UPDATE` (`attivo`, `valido_al`, `valido_dal`, `invito_inviato_at`, `auth_user_id`), 10 con `INSERT`, 4 con `DELETE` (conteggio del 2026-11-27: dà il costo, non decide la forma) | da separare: chi gira come app si rompe al 3c-3, chi gira da owner no |

#### 5.3.2 Analisi critica

1. **`fn_accendi_veste` è chiamata da una richiesta anonima.** Il link dell'invito arriva senza JWT, e lì le GUC
   d'identità non si toccano ([contratto-guc-app](../../../guide/contratto-guc-app.md), «Request anonime»). Un guard
   di permesso come quello della revoca non si può mettere. Portata a DEFINER così com'è, la funzione accende
   qualunque veste spenta e non revocata della credenziale che il BE le passa: è la stessa porta dell'`UPDATE` di
   oggi, spostata dentro un verbo. Il controllo vero è il token, e il token oggi vive tutto nel BE: l'app scrive
   `config.token_monouso` direttamente (`arwd`), e nessuna funzione DB lo consuma. Il modello giusto è un verbo che
   **consuma il token e accende nella stessa riga**. Lo stesso verbo servirebbe alla conferma dell'iscrizione
   (analisi §3.3, passo 5: «l'iscrizione e l'invito sono la stessa cosa vista da due lati»). → D-3c-1.
2. **Il loop dei grant non sa «UPDATE solo di una colonna».** Le forme sono di tabella: sola lettura,
   append-only (`SELECT, INSERT`), senza `DELETE` (§11.8). Togliere `attivo` e lasciare `invito_inviato_at` non si
   scrive nel loop. Le strade sono due: tabella chiusa con un verbo per `invito_inviato_at`, oppure una regola nel
   guard («`attivo` cambia solo dal proprietario»), come per il segno. → D-3c-3, D-3c-4.
3. **Chiudere l'`INSERT` adesso fa riscrivere `fn_crea_veste_portale` due volte.** Il giro della veste cliente
   unica la riscrive comunque (i tipi ammessi cambiano, `SHOP_CUSTOMER` sparisce). Portarla a DEFINER col guard
   adesso, e poi di nuovo, contraddice «una funzione si riscrive una volta sola» (D-AD). C'è anche un dubbio da
   sciogliere: la veste shop «nasce accesa» (R-3b-2) da un'iscrizione dello shop anonima? Se è così il guard di
   gestione la ferma. → D-3c-3, R-3c-1.
4. **R-3b-1: la posizione di `REVOCATA` cambia il significato dell'aggregato.** Il COMMENT della vista dice «il
   migliore fra le vesti». Con la proposta del BE (prima di `DISATTIVO`), una credenziale con una veste revocata e
   una spenta senza segno risulta `REVOCATA`, anche se la seconda si riapre con un invito qualunque: l'aggregato
   smette di dire «il migliore». Messo per ultimo, `REVOCATA` vuol dire «tutte le vesti sono revocate», che è la
   domanda utile al filtro: «chi è stato chiuso dall'amministratore». → D-3c-2.
5. **I test, BE e pgTAP, scrivono la veste per costruire i casi.** Sono la stessa necessità due volte: una fixture
   sola, `dbops`, DEFINER, dietro il cancello dei dati di sviluppo, come la primitiva di D-AE **a**. La usano pgTAP e
   test Django (regola del 2). I test che provano proprio «l'app non scrive» (`test-veste-revocata-v1` 4, 5, 16)
   restano diretti. → D-3c-5.
6. **I verbi DEFINER cambiano chi risulta nell'audit.** `user_update` e lo storico della veste portano
   `zeroerp_owner` dopo un'accensione o una riattivazione. È lo stesso effetto dei verbi del giro 1 e del 10-bis;
   l'utente vero lo dice la GUC. Si censiscono i lettori DB di `identita_digitali.user_update` e dello storico della
   veste nella sezione «Garanzie ritirate».
7. **L'ordine in tre passi resta quello di D-R9**: il DB aggiunge (3c-1), il BE passa (3c-2), il DB chiude (3c-3).
   Una chiusura prima del BE fa rossa la CI: i test Django sul DB vero scrivono `attivo` (R-3b-2).

#### 5.3.3 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-3c-1 | Come si protegge l'accensione dal link? (a) `fn_accendi_veste` DEFINER coi controlli di oggi, limite dichiarato, e il verbo che consuma il token nasce col giro dell'iscrizione; (b) DEFINER, e in più accende solo se la credenziale ha un token d'invito valido e non usato (chiede al BE di accendere prima di segnare il token come usato); (c) adesso il verbo `fn_accetta_invito_veste(token)`, che consuma il token e accende, col BE che riscrive l'accettazione | **(a)**. Il verbo del token si progetta una volta sola, con la conferma dell'iscrizione: il tipo di token, la credenziale che nasce alla conferma, il freno, D-M9 (con un provider la conferma via email non c'è). Il cambio di adesso è la sola testata della funzione |
| D-3c-2 | Dove sta `REVOCATA` nell'aggregato di `vw_accessi_altri`? | **Per ultimo**, dopo `DISATTIVO`: «tutte le vesti sono revocate». La proposta del BE (prima di `DISATTIVO`) toglie all'aggregato il senso di «il migliore» |
| D-3c-3 | La postura della tabella al 3c-3: (a) sola lettura, ogni scrittura da un verbo, `fn_crea_veste_portale` DEFINER col guard già adesso; (b) append-only (`SELECT, INSERT`): l'app perde `UPDATE` e `DELETE` adesso, l'`INSERT` si chiude col giro della veste cliente unica, che riscrive `fn_crea_veste_portale` una volta sola | **(b)**, con `attivo DEFAULT false` subito: un `INSERT` diretto che non lo nomina nasce spento, e uno acceso su una coppia revocata lo ferma già il guard. Resta, dichiarato, l'`INSERT` diretto di una veste accesa su una coppia non revocata, fino al giro della veste cliente |
| D-3c-4 | `invito_inviato_at`: un verbo o una regola nel guard? | **Un verbo**, `anagrafiche.fn_segna_invito_inviato(identita_id)`, DEFINER, con `fn_guard_gestione_veste` sul tipo della veste. Una regola nel guard su `attivo` lascerebbe aperta ogni altra colonna. R-3c-1: copre le quattro vesti, operatore compreso, senza toccare il guard (§5.3.4) |
| D-3c-5 | Come costruiscono le vesti i test, dopo il 3c-3? | **Una fixture `dbops`** (nome da fissare nel giro, per esempio `fn_pgtap_imposta_veste`), DEFINER, col cancello dei dati di sviluppo: stato, date, `invito_inviato_at`. La usano pgTAP e Django. In PRODUZIONE si rifiuta |

#### 5.3.4 La domanda al team BE/FE prima del 3c-1

**R-3c-1.** Per ogni chiamata di `AuthRepository.set_invito_inviato_at` e di `anagrafiche.fn_crea_veste_portale`:
in quale richiesta gira (porta, endpoint), e se c'è un utente in sessione con il permesso di gestire quel tipo di
veste. In particolare: la veste shop che «nasce accesa» (R-3b-2) nasce da un'iscrizione anonima? E il reinvio di un
invito esiste anche dal lato del cliente, senza un amministratore? L'elenco di R-3b-2 è il punto di partenza, non il
confine: se ci sono altri chiamanti, vanno nella risposta.

**La risposta del BE (2026-11-27).** Il censimento copre `backend/apps`, i test sul DB vero, i management command e
i task. Nessun command, task o job chiama i due nomi.

| Chiamata | Da dove | Chi è in sessione | Transazione |
| --- | --- | --- | --- |
| `set_invito_inviato_at` (solo da `InvitoVeste.spedisci`, se la mail è partita) | le porte d'invito e reinvio: cliente portale, shop, fornitore, e **operatore** (`InvitaOperatoreView`, `ReinviaInvitoView`), che R-3b-2 non elencava | un operatore autenticato, con le GUC | dopo il commit del token e dopo la mail, in autocommit |
| `fn_crea_veste_portale`, invito (`_ensure_identita`, `p_attivo = false`) | le tre porte d'invito esterne | un operatore | la stessa del token |
| `fn_crea_veste_portale`, veste shop accesa (`p_attivo = true`) | `ProfileActivateShopView` | **la persona stessa**, con le GUC della sua veste `CLIENTE_PORTALE`; nessun token | — |
| `fn_accendi_veste` dal link (`attiva_veste`) | `AttivazioneView`, `AttivazionePortaleView`, `AttivazioneShopView`, tutte `AllowAny` | nessuno | un solo atomic: prima il token si consuma, poi la password (solo l'invito), poi il verbo; se il verbo torna `false`, il rollback annulla tutto |
| `fn_accendi_veste` senza token | `ProfileActivateShopView`, che riaccende una veste shop spenta | la persona stessa | — |

- Il reinvio dal lato del cliente non esiste. L'iscrizione allo shop senza login (`shop/register/check-email/`) è oggi
  uno stub che risponde 501, in attesa di PR-C. Il BE chiede di prevederla.
- Test sul DB vero che R-3b-2 non elencava: `VestePortaleDbTests` (`test_creazioni_dalle_madri_db.py`) chiama
  `fn_crea_veste_portale` senza contesto operatore. `test_revoca_veste_db` e `test_operatore_altre_vesti_db` chiamano
  `attiva_identita`, con un contesto GUC non verificato.
- Lato DB: `fn_provisiona_dati_di_sviluppo` chiama tutte e due le funzioni. È DEFINER, quindi non le serve niente.

**La lettura del DB.**

1. **Il guard copre già l'operatore.** Per il tipo `OPERATORE`, `fn_guard_gestione_veste` chiama
   `fn_guard_super_admin` dal `-53` (§2.3). È lo stesso controllo dell'`AdminAPIView`. Il verbo di
   `invito_inviato_at` copre le quattro vesti senza toccare il guard. L'autocommit non cambia niente: in sessione c'è
   l'operatore. **D-3c-4 regge.**
2. **D-3c-1 (a) è l'unica delle tre che non rompe niente.** Con la (b) e con la (c), `activate-shop` si fermerebbe,
   perché riaccende senza token. La (a) tiene i due percorsi, il link anonimo e la persona stessa, e la revoca la
   ferma già il guard. L'ordine dell'atomic (il token si consuma, poi si accende, e il `false` annulla tutto) è già la
   forma del verbo che consuma il token: il giro dell'iscrizione lo porta a DB così.
3. **Il ramo «la persona stessa» non si costruisce.** Servirebbe a `activate-shop`, che il modello ritira (analisi
   §3.3: il pulsante lo sostituisce l'iscrizione). Con D-3c-3 (b), `fn_crea_veste_portale` resta INVOKER e l'`INSERT`
   resta all'app fino al giro della veste cliente. `activate-shop` e `VestePortaleDbTests` continuano a funzionare, e
   il `DEFAULT false` non li tocca: tutte e due passano `p_attivo`. **D-3c-3 (b) regge**, con un vincolo
   sull'ordine: l'`INSERT` si chiude **dopo** il ritiro di `activate-shop`, cioè dopo l'iscrizione (D-3c-6).
4. **L'iscrizione anonima la prevede il giro dell'iscrizione**, col verbo che consuma il token (D-3c-1). Il 3c non le
   chiude nessuna strada: l'`INSERT` resta aperto, e `fn_accendi_veste` non chiede un utente.
5. **`test_revoca_veste_db` e `test_operatore_altre_vesti_db`** non si rompono al 3c: con la (a)
   `fn_accendi_veste` non legge il contesto. Si rompono al 3c-3 solo i test che scrivono la tabella direttamente
   (R-3b-2), che passano alla fixture di D-3c-5.

#### 5.3.5 Il piano del 3c, a decisioni prese

**3c-1, DB (aggiunge, non toglie):**

- [x] `vw_accessi_altri`: `REVOCATA` nell'aggregato (D-3c-2), e il COMMENT (`20261127-04`) — 2026-11-27
- [x] `fn_accendi_veste` e `script.fn_riattiva_utente_tecnico` `SECURITY DEFINER`, col `search_path` fissato
      (D-3c-1); `fn_accendi_veste` dichiara nel COMMENT il limite del link anonimo (`-01`, `-02`) — 2026-11-27
- [x] `anagrafiche.fn_segna_invito_inviato` (D-3c-4), senza codici nuovi (`-03`) — 2026-11-27
- [x] la fixture delle vesti, `dbops.fn_pgtap_imposta_veste` (D-3c-5, `-05`) — 2026-11-27
- [x] `attivo DEFAULT false` (D-3c-3, `90_end/-08`), dopo il censimento: il solo scrittore senza `attivo` era
      `script.fn_applica_crea_utente_tecnico`, che lo nomina (`-07`) — 2026-11-27
- [x] il ritiro di `fn_crea_operatore_v2` (`90_end/-06`), la voce di `v_fn_riservate` e del provisioning; il
      commento in `fn_crea_auth_user` resta (`test-riferimenti-morti-v1` non lo vede) — 2026-11-27
- [x] i pgTAP (§5.3.7) — 2026-11-27
- [x] guide e pagine `manual/` (§5.3.7) — 2026-11-27
- [x] la richiesta al BE del 3c-2 (§5.3.8) — 2026-11-27
- [x] apply (Tid) — 2026-11-27; pgTAP verdi col runner, insieme al 3c-3 (§5.3.9); doc auto-generata rigenerata — 2026-11-27

**3c-2, BE/FE:** `set_invito_inviato_at` sul verbo; i test Django sul DB vero (§4.2, R-3b-2) sulla fixture;
`REVOCATA` in `STATI_ACCESSO` e in `STATI_FILTRO` di `AccessiAltriTab`, nell'ordine di D-3c-2 (il presidio
`test_uno_stato_che_la_vista_impara_entra_nel_filtro` diventa rosso all'apply del 3c-1, ed è voluto).

**3c-3, DB (chiude)** — anticipato prima del BE (Tid, 2026-11-27), §5.3.9:

- [x] `identita_digitali` nel loop dei grant, nelle tre sedi di §11.8, con la forma di D-3c-3, e il suo pgTAP di
      postura — 2026-11-27
- [x] i pgTAP che girano come app e scrivono la veste passano alle fixture; restano diretti quelli che provano il
      rifiuto — 2026-11-27
- [x] la sezione «Garanzie ritirate» (§5.3.7, §5.3.9) — 2026-11-27
- [x] `scripts/guide_coinvolte.py` sul diff, con gli esiti — 2026-11-27

#### 5.3.7 Il 3c-1 costruito (2026-11-27)

| ChangeSet | Che cosa |
| --- | --- |
| `20261127-01` (20_code) | `anagrafiche.fn_accendi_veste` SECURITY DEFINER, `search_path` fissato; corpo identico al vivo, COMMENT al presente col limite del link anonimo |
| `-02` (20_code) | `script.fn_riattiva_utente_tecnico` SECURITY DEFINER; corpo identico al vivo |
| `-03` (20_code) | `anagrafiche.fn_segna_invito_inviato(identita_id) → invito_inviato_at`: DEFINER, `fn_guard_gestione_veste` sul tipo |
| `-04` (20_code) | `anagrafiche.vw_accessi_altri`: `… NON_SPEDITO, DISATTIVO, REVOCATA`, l'`ELSE` resta `DISATTIVO`; `security_invoker` ripetuto |
| `-05` (20_code) | `dbops.fn_pgtap_imposta_veste(identita_id, campi jsonb)`: DEFINER col cancello dei dati di sviluppo; `attivo`, `valido_dal`, `valido_al`, `invito_inviato_at` |
| `-06` (90_end) | `DROP` di `fn_crea_operatore_v2`, in 90_end perché il `20261126-25` (HALT) lo conta fra le sette riservate |
| `-07` (20_code) | `script.fn_applica_crea_utente_tecnico`: la veste tecnica nomina `attivo = true` |
| `-08` (90_end) | `identita_digitali.attivo SET DEFAULT false`, in 90_end: da zero i seed di 80_data nascono col default di prima |
| loop `20260205-41`, `provision_zeroerp.sql` | la voce `fn_crea_operatore_v2` tolta da `v_fn_riservate` |

**Scostamenti dal piano.**

- Il censimento del default ha trovato `script.fn_applica_crea_utente_tecnico`, che inseriva la veste tecnica senza
  nominare `attivo`: col solo `SET DEFAULT` gli utenti tecnici nuovi sarebbero nati spenti. Si riscrive (`-07`).
- `p_vesti` di `fn_accendi_veste` resta `config.ruolo_applicativo[]`: `%TYPE[]` è sintassi nel `DECLARE`, non nella
  firma (PG 19, provato il 2026-11-27).

**Garanzie ritirate.**

| Oggetto | Che cosa i lettori davano per scontato | Lettori lato DB |
| --- | --- | --- |
| `identita_digitali.attivo DEFAULT true` | una veste inserita senza nominare `attivo` nasce accesa | `fn_applica_crea_utente_tecnico`: adeguata (`-07`). `fn_crea_risorsa_umana`, `fn_crea_veste_portale`, il provisioning, il backfill `20260419-80` e gli `INSERT` dei pgTAP nominano `attivo`: non ne dipendono |
| `fn_accendi_veste`, `fn_riattiva_utente_tecnico` INVOKER | `user_update` e lo storico della veste, dopo un'accensione, portano il ruolo dell'app | nessuna funzione né vista legge `identita_digitali.user_update` o `user_insert` (catalogo di dbdev, 2026-11-27) |

**La prova** (scratch `zeroerp_ruoli`, 2026-11-27):

- estratto degli otto changeSet eseguito per intero, catalogo identico dopo il `ROLLBACK`; i tre corpi riscritti
  confrontati col `prosrc` vivo: identici, salvo la `INSERT` del `-07`;
- `anagrafiche/test-veste-accensione-invito-fixture-v1` (nuovo): 20/20, da owner. Come per il giro 1, la corsa vera è
  quella del runner di Tid, come app;
- adeguati: `config/test-porta-tabelle-accesso-v1` (sei funzioni riservate, non più sette),
  `anagrafiche/test-vesti-sync-e-guard-v1` (caso 9: i due `_v2` non ci sono più), `dbops/test-character-n-v1` (il
  registro senza il `_v2`);
- regressione senza e con l'estratto su 29 pgTAP (gli oggetti del giro per nome, più i presidi di forma): nessun
  rosso nuovo. Rossi uguali prima e dopo, tutti della corsa da owner: `test-veste-revocata-v1`,
  `test-elimina-credenziale-v1`, `test-porta-tabelle-accesso-v1`, `test-riferimenti-morti-v1`,
  `test-viste-app-solo-select-v1`;
- guardrail statici sui nove file: verdi.

**Guide** (`scripts/guide_coinvolte.py` sui file del giro): `risorse-umane-e-accessi` **guida indietro,
aggiornata** (la veste nasce spenta, l'invito spedito, l'accensione senza permesso, l'ordine dello stato
aggregato); `pgtap-come-si-scrive-un-test` **aggiornata** (la fixture); `manual/identita_digitali`,
`manual/vw_accessi_altri`, `manual/fn_crea_operatore` **aggiornate**; `architettura-multi-face-auth` resta
contraddetta dal modello, si riscrive coi giri successivi; `contratto-guc-app` coerente (l'accensione anonima è
il caso «Request anonime»); `architettura-permessi-e-autorizzazioni`, `processi-automatici-classe-e-identita` coerenti
(verbi col guard, la riattivazione resta del super admin); le altre ventuno hanno in comune oggetti che i corpi
attraversano (emittenti, contatti, processi), con regole invariate: **coerenti**.

#### 5.3.8 La richiesta unica al team BE/FE (dopo l'apply di `-09` e `-10`)

**Chi cambia per primo**: il DB, che aggiunge (3c-1) e chiude (3c-3, anticipato: Tid, 2026-11-27, non c'è produzione). Il BE passa una volta sola, dopo l'apply. ⚠️ Fino ad allora `set_invito_inviato_at` si ferma con `42501` (permesso negato) dopo l'invio della mail, e i test Django che aggiornano o cancellano una veste sono rossi.

1. **`AuthRepository.set_invito_inviato_at` passa da `anagrafiche.fn_segna_invito_inviato(identita_id)`**, che
   ritorna il momento scritto. Permesso per tipo di veste, dall'utente della sessione (`E_PERMESSO_NEGATO`); veste
   assente `E_VESTE_NON_TROVATA`. Nessun codice nuovo.
2. **I test Django sul DB vero che scrivono una veste** con `UPDATE` (lo stato, le date, `invito_inviato_at`)
   passano a `dbops.fn_pgtap_imposta_veste(identita_id, '{"attivo": false}'::jsonb)`: solo le chiavi nominate, una
   chiave a `null` porta la colonna a `NULL`. Colonne ammesse: `attivo`, `valido_dal`, `valido_al`,
   `invito_inviato_at`, `ruolo_applicativo`, `soggetto_ruolo_id`. Per togliere una veste:
   `dbops.fn_pgtap_cancella_veste(identita_id)`. Il segno della revoca passa dai suoi verbi, e una veste revocata le
   fixture non la spostano né la cancellano. L'elenco di R-3b-2 è il punto di partenza: ⛔ **censisci ogni test che
   scrive `anagrafiche.identita_digitali` con `UPDATE` o `DELETE`**: l'app li ha persi tutti e due (`-09`), e
   l'`INSERT` resta. Se a un test serve un'altra colonna, la richiesta torna al DB tutta insieme.
3. **`REVOCATA` in `STATI_ACCESSO` e in `STATI_FILTRO` di `AccessiAltriTab`**, dopo `DISATTIVO`: la vista lo
   produce quando tutte le vesti della credenziale sono revocate. `test_uno_stato_che_la_vista_impara_entra_nel_filtro`
   diventa rosso all'apply, ed è il segnale voluto.
4. **`attivo` nasce `false`**: un `INSERT` di una veste che non nomina `attivo` nasce spento. Il codice BE non ne
   fa (R-3b-2); censisci i test che contano su una veste nata accesa senza dirlo.
5. **`fn_crea_operatore_v2` non c'è più.** Il BE non lo nomina (B5); se le policy generate lo citano ancora, si
   rigenerano.
6. **`user_update` della veste**, dopo un'accensione o una riattivazione, porta il proprietario della tabella e non
   più il ruolo dell'app. ⛔ Censisci chi legge `identita_digitali.user_update` contando sul ruolo dell'app. Lato DB
   non lo legge nessuno.

#### 5.3.9 Il 3c-3 anticipato (2026-11-27)

Tid, 2026-11-27: il 3c-3 non aspetta il BE, il sistema non è in produzione. Il BE passa una volta sola (§5.3.8).

| ChangeSet / sede | Che cosa |
| --- | --- |
| `20261127-09` (90_end) | `zeroerp_app`: `SELECT, INSERT` su `identita_digitali`, `REVOKE UPDATE, DELETE` |
| loop `20260205-41` (ci_apply) | lista nuova `v_tabelle_app_solo_insert`, con lo stesso ramo dei registri append-only: stessa postura, significato diverso (un registro non si cambia mai, le vesti dai verbi) |
| `provision_zeroerp.sql` | blocco «LE VESTI SI CAMBIANO DAI VERBI», `REVOKE UPDATE, DELETE`: l'ultima parola in CI |
| `-10` (20_code) | `dbops.fn_pgtap_imposta_veste` ammette anche `ruolo_applicativo` e `soggetto_ruolo_id`; nasce `dbops.fn_pgtap_cancella_veste`. Tutte e due rifiutano di spostare o cancellare una veste revocata (`E_VESTE_REVOCA_SOLO_DAL_VERBO`): il guard della tabella lo lascia al proprietario, e le fixture lo sono |

**Scostamento da D-3c-5**: la fixture doveva cambiare solo lo stato. Il porting ha trovato quattro casi che
provano i guard della coerenza cambiando la forma della veste (il tipo `DISABILITATO`, la veste `OPERATORE` su un
ruolo non `RIS_UMANA`, il riuso di una credenziale con la veste spostata) e due che tolgono una veste per
costruire il caso dopo. Si allarga la fixture invece di portare quei test al runner owner, che perderebbe le
altre asserzioni fatte come app.

**Garanzie ritirate.**

| Oggetto | Che cosa i lettori davano per scontato | Lettori lato DB |
| --- | --- | --- |
| `UPDATE`, `DELETE` di `zeroerp_app` su `identita_digitali` | l'app scrive la veste direttamente | funzioni: nessuna INVOKER aggiorna o cancella la tabella (catalogo di dbdev, 2026-11-27: chi la aggiorna è DEFINER; le cascate delle FK girano col proprietario). pgTAP che girano come app: 15 file, adeguati (sotto). Lato BE: §5.3.8 |
| la risposta di un `UPDATE` o `DELETE` diretto dell'app | arriva al guard col suo codice (`E_VESTE_REVOCA_SOLO_DAL_VERBO`, `E_VESTE_REVOCATA`) | ora è `42501`; il guard resta la rete del proprietario. `test-veste-revocata-v1` 4, 13, 16 adeguati |

**I pgTAP adeguati** (girano come app): `test-crea-operatore-riusa-credenziale-v1`,
`test-identita-digitali-unique-multi-veste`, `test-risorse-umane-guard-identita-attiva-v1`,
`test-super-admin-senza-scadenza-v1`, `test-sync-auth-user-is-active-multi-role`, `test-veste-operatore-spenta-v1`,
`test-veste-revocata-v1`, `config/test-elimina-credenziale-v1`, `dbops/test-automazione-attivo-eccezioni-v1`,
`script/test-fn-check-operatore-invitabile`, `script/test-fn-get-user-profile-guc-aware`,
`script/test-fn-scope-ef-whitelist`, `script/test-fn-scope-fornitore-ownership`, `script/test-fn-veste-utilizzabile-v1`,
`script/test-trgfn-guard-date-validita-v1`. Le scritture dirette restano solo dove il test prova il rifiuto. Nuovo
`anagrafiche/test-vesti-postura-app-v1` (le tre sedi); `test-veste-accensione-invito-fixture-v1` da 20 a 24 casi
(le fixture del `-10`).

**La prova** (scratch, da owner, i dieci changeSet nell'ordine di fase): estratto eseguito per intero, catalogo
identico dopo il `ROLLBACK`. Su 21 pgTAP nessun rosso nuovo dovuto ai changeSet. Due differenze, della corsa da owner
e attese: in `test-vesti-postura-app-v1` i casi 3 e 4 (da owner l'`UPDATE` passa), in `test-veste-revocata-v1` il
caso 13 (da owner l'`UPDATE` arriva al guard e non al permesso). La corsa vera è quella del runner di Tid, come app.
`test-veste-accensione-invito-fixture-v1` 24/24. Guardrail statici verdi.

**L'apply** (Tid, dbdev, 2026-11-27): `-01` … `-10` e la passata `ci_apply`; l'app ha `SELECT, INSERT` sulle vesti
e nient'altro. **pgTAP verdi col runner di Tid**, cioè come app: i casi che da owner erano rossi per costruzione
(`test-vesti-postura-app-v1` 3-4, `test-veste-revocata-v1` 4, 13, 16) sono provati davvero. Doc auto-generata
rigenerata: le pagine di `fn_segna_invito_inviato`, `fn_pgtap_imposta_veste`, `fn_pgtap_cancella_veste` ci sono, e i
link delle guide risolvono.

**Guide**: `architettura-permessi-e-autorizzazioni` **guida indietro, aggiornata** (`fn_accendi_veste` è un verbo
senza guard dichiarato, le due fixture delle vesti, la lista `v_tabelle_app_solo_insert`); `risorse-umane-e-accessi`,
`pgtap-come-si-scrive-un-test`, `manual/identita_digitali` **aggiornate**; le altre del loop dei grant (che nomina
tutte le tabelle chiuse) hanno regole invariate: **coerenti**.

#### 5.3.10 Il 3c-2 fatto dal BE/FE (sessione BE, 2026-11-27, committato)

| # §5.3.8 | Esito |
| --- | --- |
| 1 | `AuthRepository.segna_invito_inviato(identita_id) → momento scritto`, sul verbo; `set_invito_inviato_at` ritirato. In `InvitoVeste.spedisci` il rifiuto del verbo **non si ingoia**: prima un `UPDATE` senza riga finiva in un warning, ora il verbo scrive o solleva, e il permesso l'ha già chiesto `emetti` (`fn_togli_revoca_veste`) nella stessa richiesta. Mock e test adeguati, uno nuovo («il rifiuto sale») |
| 2 | Censimento in `backend/apps` (SQL su più righe e ORM): nessun `DELETE` di vesti, nessun ORM che scrive (`IdentitaDigitale` è in sola lettura). Sei test passano a `dbops.fn_pgtap_imposta_veste`: `test_login_credenziale_db` (le date), `test_revoca_veste_db` (due), `test_accessi_db`, `test_operatore_valido_al_db` (più righe, con `SELECT … FROM`), `test_commessa_testata_db`. Resta diretto `test_operatori_senza_utenti_tecnici`, che prova il rifiuto: ora pretende `42501`, perché un `DatabaseError` qualsiasi lo renderebbe verde per il privilegio e non per ciò che dice; il guard di `tecnica` lo prova `anagrafiche/test-identita-tecnica`. Nessuna colonna in più chiesta alla fixture |
| 3 | `REVOCATA` in `STATI_ACCESSO` (BE) e in `STATI_FILTRO` di `AccessiAltriTab` (FE), dopo `DISATTIVO` e prima di `NESSUNO`. `STATI_FILTRO` è scritto nell'ordine dell'aggregato e non preso da `STATO_VESTE`, che segue la singola veste (`REVOCATA` subito dopo `ATTIVO`). Il presidio a tempo `test_uno_stato_che_la_vista_impara_entra_nel_filtro` è sostituito da `test_ogni_stato_della_veste_entra_nel_filtro`, che legge gli stati dai rami del `CASE` di `fn_stato_veste` e li confronta con l'elenco; il presidio nell'altro verso (ogni stato del filtro sta nella funzione e nella vista) resta |
| 4 | Ogni `INSERT` diretto di una veste nei test nomina `attivo`: nessuno conta sul default |
| 5 | Nessun nome `_v2` nel BE, nel FE o nelle policy generate |
| 6 | Nessun lettore di `identita_digitali.user_update` nel BE: il campo è solo nel model ORM, che nessuno serializza |

Doc BE: `api_amm_software` (il filtro `stato_accesso` con `REVOCATA`), `api_invito_portale_shop` (chi scrive
`invito_inviato_at`), `api_invito_operatore`; catalogo BB L804 e L812, indice rigenerato.

**Test** (2026-11-27): i moduli toccati, quelli che importano i BB di contesto e `test_token_veste_db`,
`test_operatore_altre_vesti_db`, lanciati insieme col DB vero: 623, un rosso. Il rosso,
`IndirizziSoggettoPluraleDbTests.test_gli_obbligatori_copiati_dal_primo` (manca `FATT`), è rosso anche sul codice
di partenza (`git stash`, stessa corsa): non nasce da qui, e la causa non è indagata. Vitest di `amministrazione` e
`PortaleAccessoPanel`: 109 verdi; ruff verde.

**Guide** (`scripts/guide_coinvolte.py --base HEAD`): `risorse-umane-e-accessi` **coerente** (dice già che
`invito_inviato_at` lo scrive il verbo, e l'ordine dell'aggregato con `REVOCATA` per ultimo);
`architettura-permessi-e-autorizzazioni` e `pgtap-come-si-scrive-un-test` **coerenti** (le fixture delle vesti
«le usano anche i test Django»); le altre 45 hanno in comune solo gli oggetti che i test toccati attraversano
(documenti, magazzino, pagamenti, mail), con regole invariate: **coerenti**. mypy a cricchetto: nessun rilievo nuovo.

#### 5.3.6 I giri 3-6, riletti

- **S64** è piccolo e non aspetta niente: si può fare insieme al 3c-1, se Tid vuole.
- ⚠️ **La veste cliente unica e il ritiro dei rami shop sono lo stesso lavoro.** Fondere `SHOP_CUSTOMER` in
  `CLIENTE` toglie alle vesti shop il filtro del canale (`canale_origine = 'SHOP'` nelle policy, i perimetri
  `fn_scope_note_shop_perimetro`, il modo `ordine_shop`): fatto prima del ritiro, il privato vedrebbe ciò che
  vede il cliente del portale, cioè cambierebbe la visibilità senza volerlo. Il tipo si fonde **insieme** al
  ritiro dei rami, oppure dopo. → **D-3c-6** (proposta: un giro solo, «la veste cliente», che fonde il tipo, ritira
  i rami shop e riscrive `fn_crea_veste_portale` una volta; la ricevuta resta fuori finché D-M6 non è decisa).
  ⚠️ Dalla risposta a R-3c-1: quel giro chiude anche l'`INSERT` dell'app, e lo può fare solo dopo il ritiro di
  `activate-shop`, che scrive la veste dalla persona stessa. L'ordine è quindi: l'iscrizione, poi la veste cliente.
- **L'indice per credenziale e soggetto** (D-M7, D-M8) non dipende dalla fusione: si può fare da solo, prima. Cambia
  il login del BE, che oggi sceglie la veste dal solo tipo («per chi», analisi §9).
- **L'iscrizione da sé** aspetta l'emittente del cliente iscritto da sé e, per la conferma, D-M9. Porta il verbo
  che consuma il token (D-3c-1).

### 5.4 Giro 3 — S64, che cosa vuol dire `ATTIVO` (analisi del 2026-11-27)

Letto sulla doc auto-generata, rigenerata il 2026-11-27 dopo l'ultimo changeSet sui tre oggetti (`20261125-57`,
`20261127-04`).

**Il fatto.** `script.fn_stato_veste` dice `ATTIVO` quando `attivo = true`, e basta. Una veste accesa ma fuori
dalle sue date, col soggetto spento o, per l'operatore umano, col rapporto chiuso è `ATTIVO` nella lista «Altri
accessi» e nello stato accessi della scheda di cliente e fornitore, anche se non apre la porta. La porta la decide
`script.fn_veste_utilizzabile`. Il COMMENT di `fn_stato_veste` («ATTIVO (accesa)») e la guida
[risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) §«Lo stato della veste» (⚠️ «`ATTIVO` legge solo
`attivo`») lo dichiarano già come scelta. Quello che manca è altrove: la lista **non ha modo di mostrare** che la veste
non apre la porta. Il jsonb `vesti` di `vw_accessi_altri` porta `attivo` e le date, ma non l'utilizzabilità. Il
soggetto spento e il rapporto chiuso non si vedono da nessuna parte. La colonna `is_active` dice solo se si apre la
**credenziale**, cioè se almeno una veste è utilizzabile, e arriva con il ritardo del job orario per le date.

**Le strade.**

| | Che cosa | Che cosa cambia per chi legge |
| --- | --- | --- |
| (a) | `ATTIVO` resta «accesa». Il jsonb `vesti` di `vw_accessi_altri` prende `utilizzabile`, letto da `fn_veste_utilizzabile`. L'aggregato `stato_accesso` non cambia | si aggiunge una chiave, non cambia nessun valore. Il FE mostra «accesa, ma oggi non apre la porta» accanto allo stato |
| (b) | uno stato nuovo in `fn_stato_veste` (per esempio `SOSPESA`): la veste accesa che non è utilizzabile. `ATTIVO` vuol dire «apre la porta» | cambia il significato di `ATTIVO` per ogni lettore (lo stato accessi di `PortaleRepository`, il filtro, `STATO_VESTE` del FE, il presidio che confronta i rami del `CASE` col filtro). Lo stato diventa una funzione del tempo, mentre oggi cambia solo con una scrittura |
| (c) | niente: la scelta è già dichiarata, S64 si chiude così | la lista continua a non dire perché una veste accesa non entra |

**Proposta: (a).** Lo stato e l'utilizzabilità rispondono a due domande diverse, e la guida le tiene già separate:
*a che punto è questa veste* e *questa veste apre la porta oggi*. Fonderle, cioè la (b), fa dipendere lo stato
anche dal soggetto, dal rapporto e dal giorno. Non sarebbe più la fotografia del ciclo di vita dell'invito e della
revoca. Con la (a) ognuna resta nella sua sede: `fn_stato_veste` per il ciclo di vita, `fn_veste_utilizzabile` per
la porta. La vista le mette una accanto all'altra.

Il costo è un changeSet `20_code`: `CREATE OR REPLACE VIEW`, con le colonne invariate e una chiave in più nel
jsonb. Poi il COMMENT della vista, la pagina `manual/vw_accessi_altri` e il ⚠️ della guida, che diventa «la lista
lo mostra con `utilizzabile`». Il pgTAP costruisce i tre casi: la veste accesa e scaduta, il soggetto spento, il
rapporto chiuso. Per la scheda di cliente e fornitore, `PortaleRepository` legge `fn_stato_veste` per veste: o il BE
chiama anche `fn_veste_utilizzabile`, oppure il DB espone le due cose insieme. Lo decide la richiesta al BE, quando
il giro parte.

⚠️ Trovato leggendo, senza legame con S64: il COMMENT di `fn_veste_utilizzabile` dice «`CURRENT_DATE` sta nella sua
finestra», ma il corpo confronta con `script.fn_data_operativa()`. Il COMMENT è indietro rispetto al corpo e si
corregge nello stesso giro, col solo `COMMENT ON`.

**Guide** (`scripts/guide_coinvolte.py --oggetti script.fn_stato_veste anagrafiche.vw_accessi_altri
script.fn_veste_utilizzabile`):

- `risorse-umane-e-accessi`: coerente con la (a). Il ⚠️ di §«Lo stato della veste» si aggiorna nel giro;
- `architettura-multi-face-auth`: resta contraddetta dal modello dell'area clienti e si riscrive coi giri della veste
  cliente; S64 non la tocca;
- `_sincronizzazione-accesso`, `_ultimo-super-admin`: coerenti, perché leggono `fn_veste_utilizzabile` e la (a) non
  la cambia.

**D-G3-1 (Tid, 2026-11-27): (a)**, e il COMMENT di `fn_veste_utilizzabile` si corregge nel giro.

#### 5.4.1 Il giro 3 costruito (2026-11-27)

| ChangeSet | Che cosa |
| --- | --- |
| `20261127-43` (20_code) | `anagrafiche.vw_accessi_altri`: ogni voce di `vesti` prende `utilizzabile`, da `script.fn_veste_utilizzabile(idg.id)`. Il corpo è quello del `-04` (uguale al vivo) con la sola chiave nuova. Colonne e aggregato invariati, `security_invoker` ripetuto, COMMENT al presente |
| `-44` (20_code) | `COMMENT ON FUNCTION script.fn_veste_utilizzabile`: la data operativa (`script.fn_data_operativa`) al posto di `CURRENT_DATE`, come nel corpo dal `20261009-49`; via il nome del brief; i lettori riletti sul catalogo, con la vista e `ui.fn_lista_colonne_livello`, che il testo vecchio non nominava. Nessuna fase tardiva scrive questo COMMENT |

**Garanzie ritirate:** nessuna. Si aggiunge una chiave al jsonb, e nessun valore cambia. Per i lettori che
confrontano le chiavi della voce con un elenco chiuso, la richiesta è al §5.4.2.

**La prova** (scratch `zeroerp_ruoli`, 2026-11-27):

- estratto dei due changeSet eseguito per intero, catalogo identico dopo il `ROLLBACK`;
- `anagrafiche/test-accessi-altri-veste-utilizzabile-v1` (nuovo, runner app): 6/6 con l'estratto. Senza, 1/6: passa
  solo il caso 6, cioè il riassunto, che non cambia. I casi sono costruiti: veste accesa e nelle date, scaduta ieri,
  valida da domani, spenta. Non si costruiscono, e il test lo dichiara, il soggetto spento (bloccato dal guard «figli
  prima») e il rapporto chiuso, perché una credenziale con una veste `OPERATORE` non sta in questa vista. La regola
  intera resta di `script/test-fn-veste-utilizzabile-v1`;
- ⚠️ alla corsa di Tid col runner app (2026-11-27), dopo l'apply, il caso 1 è rosso e gli altri verdi. Il caso 1
  cercava `script.fn_veste_utilizzabile(idg.id)` nel testo di `pg_get_viewdef`, che però toglie lo schema se sta
  nel search_path di chi legge. L'app ha `script` nel search_path, l'owner no: la prova, che gira da owner, lo
  vedeva verde. Ora il caso 1 legge `pg_depend`, dalla regola della vista all'OID della funzione. Provato sul dbdev
  da owner e da app, `t` in tutti e due; la stessa query con una funzione che la vista non usa dà `f`;
- ⭐ dallo stesso rosso nasce `scripts/guardrail_pgtap_testo_catalogo.py` (2026-11-28, in CI dopo il preambolo). Il
  difetto era tornato almeno nove volte con la regola scritta nella guida. Il cancello prende tutte le ricadute
  registrate (14 controesempi ricostruiti) e nessuno dei 10 casi giusti: plpgsql verbatim, la tabella di
  `pg_get_triggerdef`, lo schema facoltativo, la descrizione, `pg_catalog`, il nome composto dal catalogo.
  Alla prima corsa su 1172 file ha trovato un difetto vero: il test 21 di `config/test-credenziale-login-v1`
  confrontava `oid::regprocedure::text` con le firme qualificate, e come app non poteva fallire. Ora risolve le firme con
  `to_regprocedure`, col gemello «le nuove esistono», `0 vecchie, 2 nuove` da owner e da app su dbdev. Da
  rilanciare col runner: `config/test-credenziale-login-v1`;
- regressione senza e con l'estratto, senza rossi nuovi: `test-area-accessi-v1` 17/17,
  `test-veste-accensione-invito-fixture-v1` 24/24, `test-fn-veste-utilizzabile-v1` 28/28,
  `test-comment-al-presente-v1` 8/8, `rls/test-rls-viste-security-invoker` 7/7. Restano rossi, uguali prima e dopo,
  i tre già noti della corsa da owner (§5.3.7): `test-elimina-credenziale-v1`, `test-riferimenti-morti-v1`,
  `test-viste-app-solo-select-v1`;
- guardrail statici sui due file: verdi.

**Guide** (`scripts/guide_coinvolte.py` sui tre file):

- `risorse-umane-e-accessi`: **guida indietro, aggiornata**. Il ⚠️ di §«Lo stato della veste» ora dice che la lista
  mostra `utilizzabile` accanto allo stato;
- `manual/vw_accessi_altri` e `manual/fn_veste_utilizzabile`: **aggiornate**. La chiave nuova, il test, «oggi» è la
  data operativa. Nella pagina della vista è stata tolta anche la riga «I permessi», che dava all'app `INSERT`,
  `UPDATE`, `DELETE` sulla vista: era indietro, perché il loop dei grant dà alle viste solo `SELECT`, per tipo
  (linee-guida-sql §6);
- `architettura-multi-face-auth`: resta contraddetta dal modello dell'area clienti e si riscrive coi giri della
  veste cliente. Il giro 3 non la tocca;
- `_sincronizzazione-accesso`, `_ultimo-super-admin`, `pgtap-come-si-scrive-un-test`,
  `architettura-permessi-e-autorizzazioni`: **coerenti**. Leggono `fn_veste_utilizzabile` e le fixture, che non
  cambiano;
- le altre tredici guide e cinque note hanno in comune solo gli oggetti che la fixture e la vista attraversano
  (clienti, soggetti, data operativa), con regole invariate: **coerenti**.
- Orfani dello script: `fn_credenziali`, `fn_credenziale_ha_vesti`, `fn_check_credenziale_eliminabile`,
  `fn_get_totp_device`, `fn_totp_obbligatorio`, nomi del corpo della vista che nessuna guida cita. Non nascono da
  questo giro; segnalati a Tid.

#### 5.4.2 La richiesta al team BE/FE (dopo l'apply di `-43`)

1. **Ogni voce di `vesti` in `anagrafiche.vw_accessi_altri` porta `utilizzabile`** (boolean). La lista «Altri
   accessi» lo mostra accanto allo stato: una veste `ATTIVO` con `utilizzabile = false` è accesa, ma oggi non lascia
   entrare. Il motivo (le date) sta già nella voce, in `valido_dal` e `valido_al`. Lo stato e il filtro
   `stato_accesso` non cambiano.
2. **Lo stato accessi della scheda di cliente e fornitore** (`PortaleRepository`, che legge `script.fn_stato_veste`
   per veste) prende la stessa informazione da `script.fn_veste_utilizzabile(identita_id)`, il BB che il BE chiama già
   al login. Non serve un oggetto DB nuovo. Se al BE ne serve uno, la richiesta torna al DB.
3. ⛔ **Censisci chi legge la voce di `vesti` contando su un elenco chiuso di chiavi**: serializer, OpenAPI, test che
   confrontano la voce intera, il tipo FE della voce. L'elenco qui sopra è il punto di partenza, non il confine.
4. Doc BE: `api_amm_software`, dove descrive la voce della lista; il catalogo BB FE, se la badge dello stato vive in
   un BB.

### 5.5 Giro 4 — L'indice per credenziale e soggetto (analisi del 2026-11-28)

Via di Tid il 2026-11-28. Le decisioni del modello sono già prese il 2026-11-25
([analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §7):

- **D-M7**: un'azienda può avere più referenti con l'accesso;
- **D-M8**: un referente può entrare per più soggetti, e la porta dei fornitori segue la stessa regola.

Questo giro le rende possibili nel DB. Non fonde i tipi di veste e non tocca i rami shop: quelli sono il giro della
veste cliente (§5.3.6).

#### 5.5.1 Che cosa c'è oggi (catalogo di dbdev, 2026-11-28)

Gli indici unici sulle vesti accese sono **due**, non uno come dice il §3.2 dell'analisi:

| Indice | Colonne, `WHERE attivo` | Che cosa vieta | Decisione che lo supera |
| --- | --- | --- | --- |
| `uq_identita_digitali_auth_user_ruolo_attivo` | credenziale, tipo | una persona referente di due aziende | D-M8 |
| `uq_identita_digitali_sr_ruolo_attivo` | ruolo anagrafico, tipo | due referenti della stessa azienda | D-M7 |

Tutti e due nascono in `00_schema/anagrafiche/20260420-01`.

#### 5.5.2 Il censimento

**La sessione porta già la veste.** Il claim `identita_id` del token diventa `app.current_identita_id`
([contratto GUC](../../../guide/contratto-guc-app.md) §2). Policy, perimetri (`fn_get_identita_sr_perimetro`) e
`fn_veste_utilizzabile` leggono la singola veste: con più vesti dello stesso tipo non cambiano.

**Il segno della revoca segue già la chiave nuova.** `trgfn_identita_digitali_guard_revoca` e
`fn_togli_revoca_veste` usano la terna (credenziale, ruolo anagrafico, tipo), quella che l'indice nuovo rende
unica. Il punto 2 dell'elenco dei giri («il segno della revoca segue la coppia nuova») è quindi già vero.

Le 69 funzioni che leggono `identita_digitali` si dividono così:

| Gruppo | Funzioni | Esito |
| --- | --- | --- |
| Cercano per credenziale con `OPERATORE` scritto (risorse umane, super admin, permessi, scope dei processi, `fn_veste_di_riferimento` coi suoi due chiamanti DB e quello BE) | 24 | non cambiano: l'operatore resta uno per credenziale |
| Cercano per id della veste (`fn_accendi_veste`, `fn_revoca_veste`, `fn_segna_invito_inviato`, `fn_stato_veste`, `fn_veste_utilizzabile`, i perimetri) | — | non cambiano |
| Aggregano tutte le vesti della credenziale (`fn_categoria_accesso`, `fn_credenziale_ha_vesti`, `fn_get_credenziale_per_email`, i sync, `fn_has_identita_attiva`) | — | reggono più vesti: l'esistenza o l'elenco non dipendono dall'unicità |
| Le fixture pgTAP (`dbops.fn_pgtap_*`) | 19 | cercano l'`OPERATORE`, o la veste per id |
| **`script.fn_get_profili_accesso_applicabili`**, e chi la chiama (`ui.fn_lista_colonne_livello`, le mappe dei permessi) | 1 + lettori | ⚠️ **il punto del giro** |

⚠️ **I profili personali e le vesti dei portali.** `fn_get_profili_accesso_applicabili` raccoglie i profili per
(credenziale, tipo). I profili `AD_HOC` e `SUPER_ADMIN` sono però legati alla singola veste. Finché c'è una veste
accesa per tipo, «per credenziale e tipo» e «per veste» coincidono. Con D-M8 smettono di coincidere: un profilo
`AD_HOC` dato alla veste di Rossi Srl varrebbe anche quando la stessa persona entra come privato. Si rompe inoltre
la premessa che `script/test-fn-get-permessi-ereditati-v1` presidia: sotto una veste c'è al più un profilo per
priorità, altrimenti il `DISTINCT ON` sceglie a caso fra due profili alla pari. La guida dei legami
(`config.trgfn_profili_accesso_bindings_guard_coerenza`) oggi non vieta un `AD_HOC` su una veste dei portali.
Fatto datato: i 4 `AD_HOC` e gli 11 `SUPER_ADMIN` di dbdev stanno tutti su vesti `OPERATORE`.

**Il BE** conta sull'unicità in due percorsi:

- **la scheda del cliente o del fornitore e l'invito** (`PortaleRepository.find_identita_portale`,
  `get_stato_identita`): cercano la veste di un ruolo anagrafico per tipo, con `LIMIT 1`. Con D-M7 diventa un
  elenco di referenti;
- **il login** (`AuthRepository.find_veste_utilizzabile_per_ruoli`, `find_identita_per_ruolo`): sceglie la veste
  per credenziale e tipo con `ORDER BY id LIMIT 1`. Con D-M8 serve la scelta «per chi» (analisi §3.2 e §9).

**Chi cambia per primo: il DB.** Togliere i due divieti non rompe il BE di oggi. Una seconda veste accesa dello
stesso tipo la crea solo l'invito, e l'invito controlla prima con `find_identita_portale`. Finché il BE non passa
all'elenco, il comportamento resta quello di oggi.

#### 5.5.3 La proposta

1. **Un indice nuovo, `uq_identita_digitali_credenziale_sr_ruolo_attivo`**, su (credenziale, ruolo anagrafico,
   tipo) `WHERE attivo`: una veste accesa per persona, soggetto e tipo. Vale per ogni tipo. Le tre colonne sono
   `NOT NULL`, quindi `NULLS NOT DISTINCT` non serve (§8.4-bis). Il tipo resta nella chiave finché i tipi cliente
   non sono fusi: oggi la stessa persona ha `CLIENTE_PORTALE` e `SHOP_CUSTOMER` sullo stesso cliente (D-R6). La
   fusione dovrà unire quelle righe prima di nascere.
2. **I due indici di oggi restano, ristretti a `OPERATORE` e `API_CLIENT`** (`AND ruolo_applicativo IN
   ('OPERATORE', 'API_CLIENT')`). Un operatore resta uno per credenziale e uno per persona, e restano veri i 24
   lettori che lo danno per scontato. Il predicato elenca i tipi che **non** cambiano: la fusione dei tipi cliente
   non lo tocca, e un tipo nuovo deve comunque scrivere il suo ramo in `trgfn_identita_digitali_guard_coerenza`
   (`E_RUOLO_APPLICATIVO_NON_GESTITO`). I nomi restano, perché le colonne non cambiano. Il `COMMENT ON INDEX`
   dice la regola nuova.
3. **La guida dei legami rifiuta un profilo personale (`AD_HOC`, `SUPER_ADMIN`) su una veste che non è
   `OPERATORE`**, con un codice nuovo. Così il risolutore dei permessi resta corretto per costruzione. Il profilo
   dei portali è il `PORTALE`, legato al tipo, e la riga «non vede i dati di un altro soggetto» la decide la RLS
   sulla veste della sessione, non il profilo.
4. **I pgTAP:**
   - `anagrafiche/test-identita-digitali-unique-multi-veste` riscritto sui casi del modello: due referenti dello
     stesso cliente, una persona su due clienti, la stessa terna due volte (rifiutata), l'operatore ancora uno per
     credenziale e uno per persona;
   - `script/test-fn-get-permessi-ereditati-v1` con l'indice ristretto e la guida dei legami;
   - un test della guida dei legami.
5. **La doc:** la pagina `manual/` di `identita_digitali`, la guida `architettura-multi-face-auth` (§«Regole di
   dominio», indietro), e il presidio nel `manual/` della guida dei legami.

Nessun dato da bonificare: le vesti accese di oggi rispettano sia gli indici vecchi sia quello nuovo.

**Garanzie ritirate:** «un cliente ha al più un referente per tipo» e «una persona è referente di un solo cliente
per tipo», per i tipi dei portali. Le ritirano D-M7 e D-M8. Chi le dava per scontate è il BE, e la richiesta sta
qui sotto.

#### 5.5.4 Le decisioni del giro (Tid)

| # | Decisione | Proposta |
| --- | --- | --- |
| D-G4-1 | Il perimetro: la regola nuova vale per i portali (`CLIENTE_PORTALE`, `FORNITORE_PORTALE`, `SHOP_CUSTOMER`), mentre `OPERATORE` e `API_CLIENT` restano uno per credenziale e uno per persona? | sì (punti 1-2). ✅ **Tid, 2026-11-28: sì** |
| D-G4-2 | Un profilo personale (`AD_HOC`, `SUPER_ADMIN`) si lega solo a una veste `OPERATORE`? | sì (punto 3). L'alternativa è un risolutore dei permessi per veste invece che per (credenziale, tipo), ma tocca le mappe dei permessi del BE e non serve a nessun caso del modello. ✅ **Tid, 2026-11-28: sì** |

#### 5.5.6 Il giro costruito (2026-11-28)

| ChangeSet | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261127-48` | nasce `uq_identita_digitali_credenziale_sr_ruolo_attivo` (credenziale, ruolo anagrafico, tipo `WHERE attivo`); `uq_identita_digitali_auth_user_ruolo_attivo` e `uq_identita_digitali_sr_ruolo_attivo` restano coi loro nomi e colonne, ristretti a `OPERATORE` e `API_CLIENT`. `COMMENT ON INDEX` sui tre |
| `20_code/config/20261127-49` | `config.trgfn_profili_accesso_bindings_guard_coerenza`: un profilo `AD_HOC` o `SUPER_ADMIN` su una veste che non è `OPERATORE` → `E_PROFILO_PERSONALE_SOLO_OPERATORE`, anche per un legame spento (il trigger non scatta su `attivo`) |
| `20_code/anagrafiche/20261127-50` | `anagrafiche.trgfn_identita_digitali_guard_coerenza`, ramo 0-quater: la veste `OPERATORE` che cambia tipo con un profilo personale legato, anche spento → lo stesso codice |
| `80_data/sql/config/codici_errore.csv`, `messaggi_errore.csv` | `E_PROFILO_PERSONALE_SOLO_OPERATORE`, `CONFLITTO_STATO`, messaggio `1571` («Un profilo %s si assegna solo a un operatore, non a una veste %s.») |

⚠️ I numeri sono `20261127-48` … `-50` e non la serie del 28. Lo script dei numeri continua dall'ultima data
usata, senza salti «di cortesia», e l'altra sessione DB aveva occupato fino a `-47`. I corpi di `-49` e `-50`
partono dall'ultima versione del changelog (`20261125-65`, `-64`), confrontata col corpo vivo di dbdev il
2026-11-28: identica. `%TYPE` su ogni variabile nuova (`v_ruolo_veste`, `v_tipo_personale`).

**Garanzie ritirate:** «un cliente ha al più un referente per tipo» e «una persona è referente di un solo cliente
per tipo», per i tipi dei portali (D-M7, D-M8). Nessuna per l'operatore. Una garanzia **nuova**: un profilo
personale sta solo su una veste `OPERATORE` (D-G4-2).

**I pgTAP:**

- `anagrafiche/test-identita-digitali-unique-multi-veste` riscritto sui casi costruiti (plan 9). Prima pescava
  clienti liberi dalla popolazione e saltava i casi se non ne trovava. Ogni caso asserisce l'indice che rifiuta,
  con `dbops.fn_pgtap_codice_errore`;
- `config/test-profilo-personale-solo-operatore-v1`, nuovo (plan 6): i due versi, la frase, il caso ammesso. Gira
  come app coi verbi veri (`fn_scrivi_profilo_accesso`, `fn_lega_profilo_identita`) dal contesto di un super admin
  costruito. Il legame spento non si costruisce (il verbo lo crea acceso), e il test lo dichiara;
- ⚠️ **quattro test erano scritti sul contratto ritirato.** Legavano un profilo `AD_HOC` a una veste
  `CLIENTE_PORTALE`, scelta per non dover costruire una persona fisica. La prova li ha trovati tutti fermati dal
  guard nuovo, e sono riportati su una veste `OPERATORE` della fixture `dbops.fn_pgtap_crea_operatore_umano`, con
  la ragione scritta in testa a ciascuno:
  - `script/test-fn-get-profili-accesso-applicabili`: «il dipendente che è anche cliente», cioè la veste cliente
    col `PORTALE` del seed e la veste operatore con l'`AD_HOC`;
  - `ui/test-ui-catalogo-liste-v1` (casi 27-28): le due vesti si scambiano il posto, e la proprietà provata («la
    veste NULL non allarga») è la stessa;
  - `ui/test-fn-resolve-lista-config` e `ui/test-fn-resolve-dashboard-config`: l'utente è l'operatore, il
    `PORTALE` della cascata è legato al tipo `OPERATORE`, il caso «nessun profilo» indossa una veste che la
    credenziale non ha. Nella dashboard l'area del widget legato ai permessi è una su cui l'operatore risulta
    `BLOCCATO` per il risolutore, non la prima che capita;
- `script/test-fn-get-permessi-ereditati-v1`: il commento della premessa dello spareggio dice ora perché regge.

**La prova** (`scripts/prova_changeset.py`, scratch `zeroerp_ruoli` da owner, `ROLLBACK`, con le due righe di
catalogo inserite da un changeSet di sola prova perché lo script non carica i CSV):

- estratto eseguito per intero; catalogo identico dopo il `ROLLBACK`;
- `test-identita-digitali-unique-multi-veste` 4/9 → **9/9**; `test-profilo-personale-solo-operatore-v1` 1/6 →
  **6/6**;
- i quattro riscritti, con l'estratto: `test-fn-get-profili-accesso-applicabili` 5/5,
  `test-fn-resolve-lista-config` 13/13, `test-fn-resolve-dashboard-config` 12/12, `test-ui-catalogo-liste-v1`
  26/34 come senza. Gli 8 rossi (9, 10, 17, 18, 20, 23, 25, 26) sono i suoi casi «come app», rossi da owner per
  costruzione; i 27-28 toccati sono verdi;
- 24 vicini senza rossi nuovi, fra cui `test-fn-get-permessi-ereditati-v1` 27/27,
  `test-profili-accesso-bindings-guard-coerenza` 9/9, `test-legami-profilo-lega-e-slega-v1` 11/11,
  `test-fn-veste-utilizzabile-v1` 28/28, `test-veste-accensione-invito-fixture-v1` 24/24,
  `test-accessi-altri-veste-utilizzabile-v1` 6/6, `test-area-accessi-v1` 17/17. `test-veste-revocata-v1` si
  interrompe uguale prima e dopo: da owner non vede la veste che il verbo cerca;
- i guardrail statici verdi, compreso quello del testo di catalogo sui due test nuovi.

**Dopo l'apply** (Tid, 2026-11-28): i due test nuovi e i quattro riscritti verdi col runner app; la doc auto-generata rigenerata.

**Le guide** (`scripts/guide_coinvolte.py` sui tre changeSet):

| Guida o nota | Esito |
| --- | --- |
| `architettura-multi-face-auth` | **indietro, aggiornata**: le regole di dominio (una veste per soggetto e tipo; l'operatore uno per credenziale e per persona) e il §4.2 (il profilo personale solo sull'operatore) |
| `architettura-permessi-e-autorizzazioni` | **indietro, aggiornata**: la risoluzione del profilo, il legame `AD_HOC` solo su `OPERATORE` |
| `risorse-umane-e-accessi`, `contratto-guc-app`, `soggetti-e-ruoli-anagrafici`, `_ultimo-super-admin`, `_sincronizzazione-accesso`, `_guard-di-ruolo` | coerenti: parlano della veste per id, del `SUPER_ADMIN` sull'operatore, del ruolo anagrafico |
| le altre dieci | coerenti: citano solo `fn_log_and_raise_error` o `soggetti_ruoli` |

Le pagine `manual/`: `identita_digitali` (gli indici, i test, la nota di migrazione), `profili_accesso_bindings`
e `trgfn_profili_accesso_bindings_guard_coerenza`. Quest'ultima era indietro anche dal giro 2: non nominava il
`SUPER_ADMIN`, la veste tecnica e il codice del profilo assente.

#### 5.5.5 La richiesta al team BE/FE (dopo l'apply)

1. **La scheda del cliente e del fornitore mostra i referenti**, non un referente. `find_identita_portale` e
   `get_stato_identita` passano da «la veste di questo ruolo e tipo» a un elenco, ciascuna voce col suo stato.
   L'invito di un secondo referente non è più un duplicato: lo è solo se la stessa credenziale ha già una veste di
   quel tipo su quel soggetto.
2. **Il login fa scegliere «per chi»** quando le vesti utilizzabili dello stesso tipo sono più d'una
   (`find_veste_utilizzabile_per_ruoli`, `find_identita_per_ruolo`). La veste scelta va nel token come oggi, una
   per volta, e il cambio di soggetto è una sessione nuova o un cambio esplicito di veste (analisi §9).
3. **Censimento chiuso** dei punti del BE e del FE che cercano una veste con (ruolo anagrafico, tipo) o con
   (credenziale, tipo) e prendono la prima riga: i due sopra sono quelli trovati dal DB, ma l'elenco completo lo fa
   il team.
4. **Il codice nuovo `E_PROFILO_PERSONALE_SOLO_OPERATORE`** (`CONFLITTO_STATO`) entra nel generato delle policy
   degli errori (`error_policies_generated.py`).
5. **Il pannello dei profili** (amministrazione software): un profilo `AD_HOC` o `SUPER_ADMIN` si propone solo per
   le vesti `OPERATORE`. Il DB rifiuta le altre con il codice del punto 4.
6. La doc BE dei percorsi toccati.

#### 5.5.7 Il piano del BE/FE per i giri 3 e 4 (sessione BE, 2026-11-28)

Letti gli indici BB backend e frontend per intero; `scripts/guide_coinvolte.py` sui file del piano. Le richieste del
§5.4.2 e del §5.5.5 si fanno in un piano solo, perché il punto 2 del §5.4.2 (l'utilizzabilità nella scheda) e il
punto 1 del §5.5.5 (la scheda con i referenti) riscrivono la stessa lettura, `PortaleRepository.get_stato_identita`:
scritta una volta sola, nasce già come elenco con `utilizzabile` per voce.

**Il censimento (§5.5.5 punto 3, §5.4.2 punto 3), sul codice del 2026-11-28.** La ricerca copre SQL e ORM in
`backend/apps` fuori dai test, e il FE.

| Punto | Che cosa cerca | Esito |
| --- | --- | --- |
| `PortaleRepository.find_identita_portale` | (ruolo anagrafico, tipo), `LIMIT 1` | **cambia**: la usano `_ensure_identita`, `_disattiva_veste_common`, `ProfileActivateShopView` |
| `PortaleRepository.get_stato_identita` | (ruolo anagrafico, tipo), `LIMIT 1` | **cambia**: diventa l'elenco dei referenti (B4) |
| `InvitoPortaleService._ensure_identita` | la veste del ruolo; una veste di un'altra credenziale è un errore («collegata a un altro utente») | **cambia**: è il divieto che D-M7 ritira. Si cerca per (credenziale, ruolo anagrafico, tipo) |
| `InvitoPortaleService._disattiva_veste_common` | la veste del ruolo e tipo | **cambia**: si spegne la veste di **un** referente, per `identita_id` |
| `ProfileActivateShopView` | la veste shop del ruolo della sessione | **cambia**: con due referenti, il secondo troverebbe la veste del primo e si fermerebbe. Si cerca per (credenziale della sessione, ruolo, tipo). Si ritira col giro della veste cliente |
| `AuthRepository.find_veste_utilizzabile_per_ruoli` | (credenziale, tipi della porta), `ORDER BY id LIMIT 1` | **cambia**: il login «per chi» (B5) |
| `AuthRepository.find_identita_per_ruolo` | (credenziale, tipo) | non ne dipende: è già un elenco, e la chiama solo l'invito dell'operatore col tipo `OPERATORE` |
| `PermissionResolver.get_ruolo_applicativo`, ripiego senza GUC | (credenziale), `ORDER BY id LIMIT 1` | non ne dipende: ritorna il **tipo**, che fra due vesti dello stesso tipo è lo stesso |
| `AuthRepository.get_nomi_credenziale` (saluto delle email, firma «invitato da») | (credenziale), l'operatore prima, poi la veste accesa più vecchia | non ne dipende: è il nome della credenziale, non della veste. Il saluto di un referente col nome di un'azienda c'era già con una veste sola |
| `endpoint_helpers`, `amm_software_repository` (`_VESTE_OPERATORE`), `permissions_cache` | la veste `OPERATORE` | non ne dipendono: l'operatore resta uno per credenziale (D-G4-1) |
| FE `PortaleAccessoPanel`, `WebAccessiBadge`, `portaleAdminApi` | una veste per tipo (`portale`, `shop`) | **cambiano** con B4 |
| La voce di `vesti` in `vw_accessi_altri` | BE: `v.*` passato com'è; OpenAPI: un `DictField`; test: nessuno confronta la voce intera; FE: nessun tipo della voce | nessun elenco chiuso di chiavi. `utilizzabile` arriva al FE senza toccare il BE |

**Il punto 5 del §5.5.5 non chiede codice.** Nessun pannello dell'applicazione lega un `AD_HOC`; il `SUPER_ADMIN` lo
lega solo `AmmSoftwareRepository._set_super_admin_binding`, sulla veste `OPERATORE` (`_VESTE_OPERATORE`).

**Regola del 2.** La veste per (credenziale, ruolo anagrafico, tipo) serve a tre punti (`_ensure_identita`,
`ProfileActivateShopView`, e il riuso al reinvio): nasce come metodo unico di `PortaleRepository`, al posto di
`find_identita_portale`, che si ritira. Non c'è una prima copia da estrarre: è la stessa lettura detta una volta.

| Blocco | Punti | Che cosa |
| --- | --- | --- |
| B1 | §5.4.2 1, 4 | «Altri accessi»: la veste accesa con `utilizzabile = false` porta nel badge l'icona e il tooltip «accesa, oggi non lascia entrare»; il drawer lo dice sotto la veste, con le date. OpenAPI e `api_amm_software` nominano `utilizzabile` |
| B2 | §5.5.5 4 | Policy rigenerate dal catalogo, ripiego senza `%s` per `E_PROFILO_PERSONALE_SOLO_OPERATORE` |
| B3 | §5.5.5 1, §5.4.2 2 | `PortaleRepository`: l'elenco dei referenti per (ruolo, tipo), ogni voce con stato (`fn_stato_veste`), `utilizzabile` (`fn_veste_utilizzabile`), credenziale ed email; la veste per (credenziale, ruolo, tipo); `find_identita_portale` ritirato |
| B4 | §5.5.5 1 | `InvitoPortaleService`: `get_stato_accessi_*` rende per tipo l'elenco dei referenti; l'invito di un'email nuova sullo stesso cliente è un referente in più, la stessa credenziale è un reinvio, la veste accesa della stessa credenziale resta l'errore di oggi; la disattivazione prende `identita_id`. FE: `PortaleAccessoPanel` con l'elenco per tipo, le azioni per referente, «Invita un referente»; `WebAccessiBadge`. `ProfileActivateShopView` sulla veste della sessione |
| B5 | §5.5.5 2 | Il login «per chi»: D-BE4-1 |
| B6 | §5.5.5 6 | Guide: `architettura-multi-face-auth` §7.3 («la veste la sceglie l'endpoint» è **indietro**: con D-M8 la sceglie anche la persona) e §8.1 (i referenti, la disattivazione per veste); `risorse-umane-e-accessi` §«Lo stato della veste». Manuali BE: `api_invito_portale_shop`, `api_multi_veste_token`, `api_amm_software`. Catalogo BB BE L326, L814, L816, L817, L818; FE L338 se serve; indici rigenerati |
| B7 | — | Test dei soli moduli toccati, col DB vero per i casi costruiti: due referenti sullo stesso cliente, una persona su due clienti, la veste accesa ma scaduta nella scheda |

**Le decisioni di Tid per il piano:**

| # | Decisione | Proposta |
| --- | --- | --- |
| D-BE4-1 | Come si sceglie «per chi» al login | **dopo la password e dopo il secondo fattore**: se le vesti utilizzabili della porta sono più d'una, la risposta non porta i token ma la scelta, con una sfida firmata (lo stesso BB del secondo fattore) e l'elenco dei soggetti; un secondo passo con la sfida e l'`identita_id` apre la sessione. L'elenco dei soggetti non si mostra a chi ha solo la password. In sessione, «Entra per un altro soggetto» apre una sessione nuova (`sid` nuovo), come il cambio di emittente dell'operatore |
| D-BE4-2 | L'ordine | due commit: **prima B1-B4** (lista, policy, scheda, invito), **poi B5** (il login), che tocca l'ingresso di tutte e due le porte esterne |

✅ **Tid, 2026-11-28: D-BE4-1 e D-BE4-2 come proposto.**

**Esiti di B1-B4, B6, B7 (sessione BE, 2026-11-28, committati).** B5, il login «per chi», è il secondo commit.

| Blocco | Esito |
| --- | --- |
| B1 | `vesteFermaOggi` (FE, `core/utils/veste.js`, nuovo, con lo spec): vero solo per una veste `ATTIVO` con `utilizzabile = false`, e una chiave assente non è un rifiuto. Nato con tre consumatori (il badge di «Altri accessi», `AccessoAltroDrawer`, il pannello della scheda): la veste ferma tiene il colore del suo stato e prende `STATUS_ICONS.BLOCCATO`, il tooltip e la frase `amministrazione.accessi.veste_ferma_oggi`, con le date. OpenAPI della lista e `api_amm_software` nominano `utilizzabile`. Il BE non cambia: passa `v.*` com'è |
| B2 | `error_policies_generated.py` rigenerato: il diff è il solo `E_PROFILO_PERSONALE_SOLO_OPERATORE`, già nel CSV committato (DB allineato a git); ripiego senza `%s` |
| B3 | `PortaleRepository.list_referenti` (l'elenco, con `identita_id` facoltativo per il perimetro) e `find_veste_credenziale` (la terna); `find_identita_portale` e `get_stato_identita` ritirati |
| B4 | `get_stato_accessi_*` rende `{portale: [voce], shop: [voce], email_suggerita}`: elenco vuoto al posto di `NESSUNO`. `_ensure_identita` cerca per credenziale: il guard «collegata a un altro utente» si ritira, perché era il divieto di D-M7. Le tre disattivazioni vogliono `identita_id` nel corpo (`require_positive_int`, 400 `E_VALIDATION_INPUT`); una veste di un altro soggetto o tipo è 404 `E_VESTE_NON_TROVATA` (codice del giro 1). `ProfileActivateShopView` cerca la veste della credenziale della sessione: il suo guard anti-tampering si ritira per la stessa ragione. FE: `PortaleAccessoPanel` riscritto, una sezione ripetuta sui tipi al posto delle due copiate nel template; per referente lo stato, il fermo, «Invia invito» (spenta o revocata), «Reinvia» (invito in volo), «Disattiva»; sotto, «Invita un referente» con l'email del campo. `WebAccessiBadge` conta i referenti accesi. Chiavi i18n nuove (`portale.referenti_nessuno`, `*.btn_invita_referente`); la conferma della disattivazione nomina il referente |
| B6 | Manuale `api_invito_portale_shop` (elenco, corpo della disattivazione, secondo referente, errori); guida `architettura-multi-face-auth` §8.1 (**indietro, aggiornata**: i referenti, la disattivazione per veste); `risorse-umane-e-accessi` §«Lo stato della veste» (**indietro, aggiornata**: la scheda mostra `utilizzabile` per referente); cataloghi BB BE (`PortaleRepository`, `InvitoPortaleService`, `ProfileActivateShopView`) e FE (`vesteFermaOggi`), indici rigenerati. Il §7.3 della multi-face («la veste la sceglie l'endpoint») resta **indietro** fino a B5. Le altre guide di `guide_coinvolte.py` sui file del piano: coerenti (citano gli stessi oggetti con regole che il giro non cambia) |
| B7 | 67 test Django dei moduli toccati, col DB vero (`ZEROERP_TEST_DB_E2E=1`): `test_invito_portale_service` (nuovo: il secondo referente nasce con la sua veste; la disattivazione fuori perimetro è 404), `test_attivazione_portale_view` (la veste shop della persona della sessione; il falso utente diventa un `User` non salvato, perché il BB `utente_autenticato` vuole il tipo vero), `test_accessi_db` (costruiti due referenti accesi sullo stesso cliente, uno valido da domani: `ATTIVO` e `utilizzabile = false`), `test_revoca_veste_db`, `test_accessi_views`, `test_invito_portale_views` (nuovo, dalla `/verifica` del 2026-11-28: le tre view di disattivazione passano `identita_id` dal corpo al service col tipo dell'endpoint, e senza la chiave rispondono 400 senza toccarlo; rosso con la chiave sbagliata in una view); i presidi delle policy (`test_error_policies_classi`, `test_error_policies_divergenza_db`). Vitest: 117 su `amministrazione`, `veste.spec`, e `PortaleAccessoPanel.spec` 10/10 (nuovi: due referenti e «Disattiva» su quello della riga, la veste ferma, l'elenco vuoto). ruff, eslint, mypy (cricchetto: 0 rilievi nuovi) puliti |

#### 5.5.8 B5 — il login «per chi»: il piano (sessione BE, 2026-11-28)

Letti per intero gli indici BB backend e frontend; aperte le righe L326, L333-L335, L348, L349, L948 (BE) e L380,
L386, L424, L726 (FE). `scripts/guide_coinvolte.py` sui file del login: le guide con l'esito sono in fondo.

**Il percorso di oggi.** `MultiVesteTokenSerializer.validate` prende la prima veste utilizzabile della porta
(`find_veste_utilizzabile_per_ruoli`, `ORDER BY id LIMIT 1`) e la mette nel token. Col secondo fattore attivo
`AuditTokenObtainPairView` risponde con una sfida firmata che porta quella veste, e il secondo passo
(`AuditSecondoFattoreTokenView`) apre la sessione su quella veste. Con due referenti, o un referente di due
clienti, la persona entra sempre per il soggetto della veste più vecchia.

**Il percorso nuovo (D-BE4-1).**

| Passo | Una veste utilizzabile | Più vesti utilizzabili | Nessuna |
| --- | --- | --- | --- |
| Password, senza secondo fattore | la sessione, come oggi | la **scelta**: sfida di scelta + elenco | 403 `E_VESTE_NON_ATTIVA`, come oggi |
| Password, col secondo fattore | sfida del codice con la veste, come oggi | sfida del codice **senza veste**: l'elenco non esce | 403, come oggi |
| Codice del secondo fattore | la sessione (veste della sfida, se vale ancora) | la **scelta**: le vesti si rileggono adesso, e se ne resta una sola si entra | sfida superata, come oggi |
| Scelta: `POST /api/v1/{porta}/token/veste/` con `sfida` e `identita_id` | — | la sessione sulla veste scelta, se è della credenziale, della porta e utilizzabile adesso | sfida superata |

- **Due sfide di specie diversa.** La sfida della scelta ha un sale suo: una sfida del codice non apre la
  scelta, e una sfida della scelta non vale come codice. È lo stesso BB (`emetti_sfida` / `leggi_sfida`),
  con la specie nel sale, e la sfida del codice porta la veste **facoltativa** (`identita_id` assente =
  scelta da fare dopo il codice).
- **L'elenco** dice per ogni veste `identita_id`, il tipo (`CLIENTE_PORTALE`, `FORNITORE_PORTALE`,
  `SHOP_CUSTOMER`) e la denominazione del soggetto, in ordine di denominazione. Lo legge un metodo solo di
  `AuthRepository` (`list_vesti_utilizzabili_per_ruoli`), che prende il posto di
  `find_veste_utilizzabile_per_ruoli` (regola del 2: la stessa lettura detta una volta, come elenco).
  ⚠️ Le tabelle lette (`identita_digitali`, `soggetti_ruoli`, `soggetti`) non hanno RLS: si leggono anche
  prima che la sessione esista, come già fa `get_nomi_credenziale`.
- **L'accesso si chiude dove si apre la sessione.** `chiudi_accesso_riuscito` (successo sul freno, ultimo
  accesso, riga `LOGIN`) la chiama il passo che emette i token: la scelta, quando c'è. La riga `LOGIN` della
  scelta porta il secondo fattore usato (lo eredita dalla sfida della scelta), e la risposta della scelta porta
  `password_change_required` e `codici_recupero_rimasti` come oggi il secondo passo.
- **Una sede per «sessione o scelta».** Login e secondo passo decidono la stessa cosa con le stesse vesti:
  la decisione sta in una funzione sola, accanto a `chiudi_accesso_riuscito` (regola del 2 alla nascita, due
  consumatori; ✅ ok Tid, 2026-11-28).
- **`handle_post_json_con_refresh`** (L20) ammette un handler che non emette il refresh: il secondo passo
  che risponde con la scelta non scrive il cookie.
- **In sessione, «Entra per un altro soggetto».** `/core/me/` porta le altre vesti utilizzabili della stessa
  porta (vuoto per l'operatore: è uno per credenziale). `POST /api/v1/{portale|shop}/token/cambia-veste/` con
  `identita_id`: il refresh nel cookie dev'essere dell'utente autenticato (lo stesso guard del cambio
  emittente), la veste della credenziale, della porta e utilizzabile; emette una sessione **nuova** con
  `emetti_refresh_veste` (`sid` nuovo). Il FE lo offre nella scheda dell'utente (`SchedaUtentePopover`) quando
  le altre vesti ci sono, e riparte dal boot come dopo il login.
- **FE.** `LoginView` ha un terzo passo, la scelta: un elenco di pulsanti, uno per soggetto, con il tipo
  accanto. Lo store `auth` lo riceve da `login` e da `completaSecondoPasso` (`{ sceltaVeste: true, sfida,
  vesti }`) e lo chiude con `scegliVeste(sfida, identitaId)`. Una sfida scaduta riporta alla password, come
  quella del codice.

**I file.** BE: `sfida_secondo_fattore.py`, `multi_veste_token_serializer.py`, `auth_views.py`,
`secondo_fattore_token_views.py`, una view nuova della scelta e del cambio (con le rotte delle tre porte),
`auth_repository.py`, `refresh_cookie.py`, `me_view.py`, `throttling.py` se la scelta vuole il suo contatore.
FE: `stores/auth.js`, `core/views/LoginView.vue`, `core/api/` (scelta e cambio), `SchedaUtentePopover`,
`constants.js` (i percorsi del canale), le chiavi i18n. Doc: `api_multi_veste_token`, guida
`architettura-multi-face-auth` §7.3 (**indietro**: «la veste la sceglie l'endpoint»), cataloghi BB e indici.
Test: i moduli toccati, e sul DB vero il login di una persona referente di due clienti, con e senza secondo
fattore.

**Le decisioni di Tid per B5:**

| # | Decisione | Proposta |
| --- | --- | --- |
| D-B5-1 | La sfida della scelta è **monouso**? Ripresentata entro i 5 minuti aprirebbe un'altra sessione senza ridigitare niente | **no**, e si scrive: è legata a porta e provenienza, dura 5 minuti e la riceve solo chi ha finito l'autenticazione, quindi vale quanto l'access che sta per ricevere. Monouso vorrebbe un token a DB (`TokenService`) con un tipo nuovo, cioè un giro DB prima di B5. ✅ **Tid, 2026-11-28: no, e si scrive** |
| D-B5-2 | Il cambio di soggetto in sessione **chiude** la sessione di prima? | **sì**: si mettono in blacklist i token del `sid` vecchio e si scrive la riga `LOGOUT`, poi la riga `LOGIN` della nuova. Una sessione per volta su un soggetto, come chiede il §9 dell'analisi. ✅ **Tid, 2026-11-28: sì** |

**Esiti di B5 (sessione BE, 2026-11-28, committati).** Il piano è stato seguito, con tre aggiustamenti:

- ⚠️ **Superato:** `/core/me/` non porta le altre vesti. C'è un endpoint suo, `GET|POST /api/v1/core/me/veste/`
  (`VesteDiSessioneView`, gemello di `/core/me/emittente-attivo/`): la scheda dell'utente lo legge quando si
  apre. Il cambio usa il `sid` dell'access della sessione (`sid_corrente`), non il refresh del cookie.
- Il serializer non emette più token (`TokenObtainSerializer.validate`, la sola autenticazione): la sessione la
  emette un punto solo, `apri_sessione`. Col secondo fattore la coppia di SimpleJWT che non usciva dalla view
  non nasce più. Tre aiuti del login diventati codice morto sono ritirati (`_decode_refresh_payload`,
  `_extract_identita_id_from_refresh`, `_extract_claims` della view di login), con i loro test.
- Le vesti di ogni porta stanno in `RUOLI_DELLA_PORTA` (regola del 2). Prima i tre serializer e i tre refresh
  ne avevano ciascuno una copia.

| Pezzo | Che cosa |
| --- | --- |
| Sfide | `sfida_secondo_fattore`: specie `CODICE` (sale di sempre: le sfide aperte al rilascio valgono) e `SCELTA`, specie obbligatoria in `emetti_sfida` e `leggi_sfida`; `identita_id` facoltativo; `secondo_fattore` nella sfida della scelta |
| Repository | `list_vesti_utilizzabili_per_ruoli` al posto di `find_veste_utilizzabile_per_ruoli`: l'elenco con la denominazione del soggetto, in ordine di denominazione |
| Sessione o scelta | `auth_views.apri_sessione`, `apri_sessione_o_scelta`, `voce_scelta_veste`; il login senza secondo fattore e il secondo passo li usano |
| Passo della scelta | `scelta_veste_views.AuditSceltaVesteTokenView` (+ Admin, Portale, Shop), `POST /api/v1/{porta}/token/veste/`, throttle `SceltaVesteRateThrottle` |
| In sessione | `VesteDiSessioneView`, `/core/me/veste/`, in `_SU_SE_STESSI` di `test_skip_area_check_registro` |
| Cookie | `handle_post_json_con_refresh` ammette un refresh `None` (nessuna sessione aperta) |
| Codici | nessuno nuovo: `E_TOTP_SFIDA_NON_VALIDA`, `E_VESTE_NON_TROVATA`, `E_JWT_SENZA_SID`, `E_VALIDATION_INPUT` |
| FE | `core/api/veste.js`; lo store (`login` e `completaSecondoPasso` riconoscono la scelta, `scegliVeste`, `cambiaVeste`); `LoginView` col passo della scelta; `SchedaUtentePopover` con «Entra per …» (non per l'operatore); `CANALE_LOGIN.*.sceltaVestePath`; `MANAGE_ICONS.ENTRA_PER_ALTRO_SOGGETTO`; chiavi `auth.scelta_veste.*`, `auth.account.entra_per*` |
| Doc | manuali `api_multi_veste_token`, `auth_views_audit`, `api_throttling`; cataloghi BB BE (L20, L118, L327, L334-L338, L951, L955) e FE (`useAuthStore`, `secondoPassoLogin`, `veste.js`, `SchedaUtentePopover`), indici rigenerati |

⚠️ **A video non si vede ancora.** `LoginView` entra solo dalla porta ADMIN (il canale è forzato, il selettore è
nascosto), e lì la scelta non nasce: l'operatore è uno per credenziale. Lo store e la vista sanno già fare la
scelta, e la useranno le pagine di login del portale e dello shop quando ci saranno. La scheda dell'utente offre
«Entra per …» a chi ha una sessione del portale.

**I test** (moduli toccati, col DB vero dove il caso si costruisce): `apps.core.tests.api` intero (597, 5 saltati),
`test_auth_repository` (riscritto sull'elenco), `test_skip_area_check_registro`, `test_login_credenziale_db` con
`ZEROERP_TEST_DB_E2E=1` (23, nuovo il n. 17: una persona con due vesti `CLIENTE_PORTALE` su due clienti costruiti;
la password dà la scelta e non la sessione, la scelta apre la sessione sulla veste scelta, `/core/me/veste/` offre
l'altra, il cambio apre un `sid` nuovo, e il refresh della sessione di prima risponde 401), `apps.portale`,
`apps.shop`, `apps.amm_software.tests.api` (195). Nuovi: `test_scelta_veste_views` (13), i casi 17-20 di
`test_secondo_fattore_token_views`, 9j e 9k di `test_auth_views`. Vitest: `stores/auth.spec` (12, nuovi 9-12),
`LoginView.spec` (4, nuovo), `SchedaUtentePopover.spec` (3, nuovo), gli spec dei file di lingua. ruff, mypy (a
cricchetto: 0 nuovi), eslint, oxlint, i guard FE, `check_i18n_keys` (parità it/en), `gen_indice_bb --check`: puliti.

**Le guide** (`scripts/guide_coinvolte.py` sui file di codice del giro, 24 guide e 5 note):

| Guida o nota | Esito |
| --- | --- |
| `architettura-multi-face-auth` | **indietro, aggiornata**: il §7.3 («la veste la sceglie l'endpoint»), la scelta, una veste per sessione, il cambio in sessione, l'header |
| `risorse-umane-e-accessi` | **indietro, aggiornata**: diceva ancora gli indici di prima del giro 4 («una sola veste attiva per credenziale e tipo») |
| `audit-e-tracciabilita` | **indietro, aggiornata**: gli eventi `LOGIN` e `LOGOUT` (anche il cambio di veste) e i percorsi del refresh |
| `architettura-permessi-e-autorizzazioni`, `soggetti-e-ruoli-anagrafici`, `contratto-guc-app`, `emittenti-fiscali`, `_sincronizzazione-accesso`, `_ultimo-super-admin` | coerenti: la veste per soggetto, la GUC dalla veste della sessione e l'emittente al login restano come scritti |
| le altre (`gestione-pratiche`, `generazione-cliente`, `fatturazione`, …) | coerenti per assenza: arrivano dal commento toccato in `permissions_resolver` o da nomi comuni |

I 7 nomi senza guida dello script (`fn_get_totp_device`, `fn_totp_obbligatorio`, `fn_azzera_tentativi_credenziale`,
…) c'erano già prima di B5: nessun oggetto nuovo.

**La `/verifica` di B5 (2026-11-28, committata con B5).** Corretti:

- **Il cambio di veste partiva anche da una sessione chiusa.** L'access di una sessione chiusa vale fino alla sua
  scadenza, e `POST /core/me/veste/` non chiedeva se la sessione fosse ancora aperta: un secondo invio (doppio
  click, ripresa) apriva una terza sessione e lasciava aperta la seconda (contro D-B5-2), e l'access rimasto dopo
  un logout apriva una sessione nuova, cioè un refresh lungo da un access breve. Il commento diceva che lo
  impediva la `Idempotency-Key`: la base ne controlla solo la presenza, e il client ne genera una per chiamata.
  Ora `sessione_aperta(user_id, sid)` (`revoca_token`, accanto a `blocca_token_sessioni`: i refresh dell'utente
  `FOR UPDATE`, i bloccati letti dopo il lock) dentro la transazione del cambio; una sessione chiusa è 404
  `E_SESSIONE_NOT_FOUND` (codice esistente, nessuna policy nuova). Test: `test_cambio_da_una_sessione_chiusa_404`
  e il passo 3-bis del n. 17 di `test_login_credenziale_db` (DB vero: il secondo cambio dall'access vecchio),
  tutti e due rossi col codice di prima. Manuale `api_multi_veste_token`, catalogo BB (L338, L352) e indice.
- **«Entra per» con un soggetto senza denominazione** (`ragione_sociale_completa` è nullable) mostrava un nome
  vuoto; `LoginView` diceva già «Soggetto senza nome». `SchedaUtentePopover` ha lo stesso ripiego; test 4 dello
  spec, rosso senza.

⚠️ ~~Dichiarati a Tid, in attesa (regola del 2)~~: autorizzati da Tid e fatti lo stesso giorno (2026-11-28):

- `sfida_superata(motivo)` in `sfida_secondo_fattore`: il rifiuto unico della sfida, che era scritto uguale tre
  volte (`leggi_sfida`, il secondo passo, il passo della scelta);
- `chiudi_sessione(user_id, sid, *, request, dettaglio)` in `revoca_token`: i refresh del `sid` in blacklist e la
  riga `LOGOUT`, che erano scritti uguali nel logout, nel freno della password in sessione e nel cambio di veste. Un
  `sid` vuoto non chiude niente. I test del logout e del freno ora guardano il BB; il BB ha i suoi (`test_revoca_token`
  n. 5-9, con `sessione_aperta`);
- `adottaSessioneRiscritta` nello store `auth`: il corpo comune di `cambiaEmittenteAttivo` e `cambiaVeste`
  (`auth.spec` n. 13: senza access è un errore e non si riparte);
- `nomeDellaVeste(t, veste)` in `core/utils/i18nLabel`: il ripiego «senza nome» di `LoginView` e `SchedaUtentePopover`
  (`i18nLabel.spec`).

E il ritmo di `SceltaVesteRateThrottle` dalle impostazioni, come login e secondo passo:
`API_SCELTA_VESTE_THROTTLE_RATE` (env `DJANGO_API_SCELTA_VESTE_THROTTLE_RATE`, default `5/5m`), con il presidio di
`test_request_context` n. 17-18; manuali `api_throttling` (la tabella diceva «fisso nella classe» anche per login e
secondo passo, che dal 2026-10-13 leggono le impostazioni) e `configurazione-django`. Cataloghi BB e indici rigenerati.

## 5.6-bis Le parti superate del §5.6 (spostate il 2026-12-03, C1)

Dal documento vivo, senza riscrivere il contenuto, quando «Che cosa si costruisce» del §5.6.5 è stata riscritta per intero (C1 del §5.11.3). I rimandi interni (§5.6.4, §5.6.5, §5.8 …) sono al documento vivo.

### Il §5.6.2 e il §5.6.3 (2026-11-28)

#### 5.6.2 La proposta

⚠️ **Superata dal §5.6.4** (Tid, 2026-11-28): la premessa «l'area clienti non è di un'azienda» è sbagliata. Chi si
iscrive lo fa dalla porta di un'azienda, e da lì viene l'azienda; l'utility la sceglie il cliente fra quelle
dell'azienda, o è l'unica.

| # | Domanda | Proposta | Perché, sul modello |
| --- | --- | --- | --- |
| D-IS-1 | Sotto **quale azienda** nasce il cliente che si iscrive da sé? | **Il gestore globale.** Nessun meccanismo nuovo: è già l'azienda di un billing account che nasce «quando non c'è un operatore che lavora», e l'iscrizione è esattamente quel caso. Se l'azienda è sbagliata, l'operatore la corregge finché il cliente non ha documenti; per la partita IVA, che resta «da completare» (R-3), il momento naturale è la verifica | La persona non conosce le aziende del gruppo e non deve sceglierle: con «una porta sola» (M-3) l'area clienti non è di un'azienda. Scartate: far scegliere l'azienda a chi si iscrive (espone la struttura del gruppo, e la scelta non è sua); un'«azienda dell'area clienti» configurata a parte (un secondo «predefinito» accanto al gestore globale, che dice la stessa cosa) |
| D-IS-2 | Con **quale utility** nasce il suo billing account? | **Un'utility dichiarata per l'iscrizione da sé**, una per installazione, che il gestore globale deve gestire. Se non è dichiarata, o il gestore globale non la gestisce, l'iscrizione **si ferma con un codice chiaro** e non nasce niente (nessun cliente a metà) | Il billing account non esiste senza utility, e scegliere «la prima utility» sarebbe un comportamento che dipende da un id. Dove si dichiara (un parametro di installazione o un segno sulla riga di `emittenti_fiscali_utilities` del gestore globale) si decide nel giro, non cambia la regola |

**Il cliente già in anagrafica (R-2)** non pone la domanda: si aggancia al soggetto che esiste, e i suoi billing
account hanno già la loro azienda. Nessun billing account nuovo.

⚠️ **Che cosa cambia nel significato del gestore globale**: oggi la guida lo descrive come l'azienda «di un
processo notturno, una migrazione». Con D-IS-1 diventa anche l'azienda di chi arriva da fuori. Spostarlo continua
a decidere solo i clienti che **nasceranno**: è la regola già scritta, non una nuova.

#### 5.6.3 Le guide (`scripts/guide_coinvolte.py`, 2026-11-28)

⚠️ Gli esiti qui sotto sono quelli della proposta del §5.6.2, superata dal §5.6.4 (l'azienda viene dalla porta, non dal gestore globale): quelli che valgono sono nel §5.6.5.

Sugli oggetti `fn_crea_cliente`, `billing_account`, `emittenti_fiscali`, `emittenti_fiscali_billing_account`,
`trgfn_emittenti_fiscali_default_guard`: 11 guide e 2 note.

| Guida o nota | Esito |
| --- | --- |
| `_emittente-del-billing-account` | **coerente**: senza operatore il billing account nasce sul gestore globale, e la finestra di correzione resta |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md) §«Il gestore globale» | **indietro, al giro che costruisce**: va aggiunta l'iscrizione da sé fra i casi in cui nasce un cliente sul gestore globale |
| `generazione-cliente`, `gestione-delle-istanze-utility` | coerenti: l'iscrizione passa da `fn_crea_cliente`, con l'istanza fittizia generata in trasparenza |
| `architettura-multi-face-auth` §8.2 | **indietro, già dichiarata** (§3.6 di sviluppo-multi-face): si riscrive col giro dell'iscrizione |
| `soggetti-e-ruoli-anagrafici`, `automazione-db`, `configurazione-e-gestione-parametri`, `contratto-guc-app`, `gestione-commesse`, `iva-risolutore-di-riga`, `pgtap-come-si-scrive-un-test`, `_chiave-unica-cliente` | coerenti: nominano gli stessi oggetti con regole che la proposta non tocca |

Nessun cambio di modello: D-IS-1 usa una regola esistente, D-IS-2 aggiunge un dato che oggi manca.

### L'«Analisi critica» del §5.6.5 (2026-11-28)

**Analisi critica**

1. **R-1 alla lettera non si può pulire.** R-1 fa nascere soggetto, cliente, billing account e veste spenta
   **prima** della conferma. Il billing account non si cancella, quindi le iscrizioni mai confermate (un errore di
   battitura, un robot) restano in anagrafica per sempre, e la «pulizia» del §3.5 dell'analisi non ha niente che possa
   togliere. Peggio: il codice fiscale scritto da un estraneo **occupa** l'indice unico, e il vero titolare che si
   iscrive dopo finisce in «esiste già», cioè in una richiesta all'operatore. → **D-IS-3**.
2. **Il token dell'iscrizione non ha una credenziale.** `token_monouso` vuole una credenziale; per un'email nuova
   non ce n'è ancora. Crearla al primo passo vuol dire avere credenziali per email mai provate. Con D-IS-3 il token
   vive sulla riga dell'iscrizione, e la credenziale nasce alla conferma (era già la direzione di D-3c-1: «la
   credenziale che nasce alla conferma»).
3. **«Esiste già» si giudica alla conferma, non alla domanda.** Fra la domanda e il clic l'anagrafica può cambiare
   (l'operatore crea il cliente, un'altra iscrizione si conferma). E la risposta alla domanda è sempre la stessa
   («ti abbiamo scritto», §3.3), quindi non c'è niente da dire prima.
4. **La richiesta all'operatore di R-2 non è un oggetto nuovo**: è la stessa iscrizione, ferma in uno stato
   «richiesta». L'operatore la approva con l'invito di oggi, o la rifiuta.
5. **⚠️ D-IS-1-bis tocca la visibilità.** Con una porta per azienda, il perimetro del cliente oggi è il soggetto:
   sul portale di X un cliente che compra anche da Y vede i documenti di Y, e al login gli si offrono anche le vesti
   di clienti che di X non sono clienti. → **D-IS-4**. È la domanda più grande del giro: se la risposta è «la porta
   filtra», le policy della controparte prendono l'azienda della porta, e quello è un giro a sé, prima dell'apertura
   dell'iscrizione.
6. **Il tipo di veste, prima della fusione.** L'iscrizione viene prima della veste cliente unica (D-3c-6), quindi
   nasce coi tipi di oggi. → **D-IS-5**.
7. **Il provider (D-M9)**: con Google o Apple l'email è già provata e la conferma non c'è. Il verbo tiene separati
   «registra la domanda» e «conferma», così il provider chiama direttamente la conferma. Il provider in sé (la
   dipendenza `django-allauth`) non è di questo giro.
8. **L'indirizzo è una dichiarazione del BE.** Il DB riceve l'indirizzo e risolve l'azienda; che l'indirizzo sia
   davvero quello da cui arriva la richiesta lo garantisce il BE (gli host ammessi). È il limite già scritto del
   modello dei permessi: il DB protegge da un backend che sbaglia, non da uno manomesso.

### «Che cosa si costruisce», «Le guide» e la richiesta al BE/FE del §5.6.5, come erano il 2026-11-28

**Che cosa si costruisce** (a decisioni prese, numeri da `scripts/prossimo_changeset.py`)

- `anagrafiche.emittenti_fiscali_porte`: l'indirizzo della porta di un'azienda (una o più righe per azienda, un
  indirizzo una sola azienda, unico senza distinzione di maiuscole), acceso o spento; la funzione che risolve
  l'azienda da un indirizzo. Nel pannello di configurazione, se Tid vuole.
- `emittenti_fiscali_utilities.aperta_iscrizione boolean NOT NULL DEFAULT false`: solo su una riga accesa (`CHECK`),
  mai su un'utility che chiede il PDP (guard); la funzione «le utility aperte di un'azienda».
- `anagrafiche.iscrizioni` (D-IS-3), con un'email in attesa al massimo per porta, e il job di pulizia (registro
  del job, dei processi e dello storico: le tabelle nuove hanno due registri).
- I verbi, `SECURITY DEFINER`: `fn_registra_iscrizione` (la domanda anonima: risolve l'azienda, controlla l'utility,
  scrive la riga e rende il token in chiaro una volta sola) e `fn_conferma_iscrizione(token)` (consuma il token;
  R-1 crea soggetto, cliente con `fn_crea_cliente` sotto l'azienda della porta, credenziale e veste; R-2 aggancia;
  senza contatto diventa `RICHIESTA`; una veste revocata ferma tutto). Poi `fn_approva_iscrizione`,
  `fn_rifiuta_iscrizione` per l'operatore, col guard di gestione del cliente.
- I codici nuovi a catalogo; pgTAP che costruiscono ogni caso (porta spenta, utility chiusa o col PDP, token
  scaduto o già usato, R-1 privato e partita IVA, R-2 con e senza contatto, veste revocata, due conferme insieme).
- Le guide: `architettura-multi-face-auth` §8.2 e §12 (indietro, si riscrivono), `emittenti-fiscali` (la porta e le
  utility aperte), `risorse-umane-e-accessi` (il token dell'iscrizione non sta in `token_monouso`).

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro, 2026-11-28: 14 guide, 4 note)

| Guida o nota | Esito |
| --- | --- |
| `architettura-multi-face-auth` | **indietro, già dichiarata** (§8.2: la registrazione come stub e solo shop). E con D-IS-4 a sì, il §5.2 (il perimetro della controparte è il solo soggetto) **è contraddetto**: è il cambio di modello di D-IS-4 |
| `risorse-umane-e-accessi` | **indietro, al giro**: i token stanno tutti in `token_monouso`, e `fn_accendi_veste` è «il gesto dell'attivazione dell'invito»; l'iscrizione ha il suo token e il suo verbo |
| `emittenti-fiscali` | **indietro, al giro**: la porta dell'azienda e le utility aperte all'iscrizione |
| `generazione-cliente` | **indietro, al giro**: un cliente può nascere dalla conferma di un'iscrizione, in `PR` se ha la partita IVA |
| `contratto-guc-app` | **indietro se D-IS-4 a sì**: la sessione del cliente porterebbe l'azienda della porta |
| `soggetti-e-ruoli-anagrafici`, `gestione-dei-contatti`, `_contatto-predefinito`, `_sincronizzazione-accesso`, `_ultimo-super-admin`, `_emittente-del-billing-account` | coerenti: il soggetto, i contatti, la sync della credenziale e l'azienda del conto restano come scritti |
| `pgtap-come-si-scrive-un-test`, `architettura-permessi-e-autorizzazioni`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `gestione-dei-pagamenti`, `processi-pgagent-funzionali` | coerenti: nominano gli stessi oggetti con regole che il giro non cambia (il job di pulizia seguirà i processi pgAgent come sono scritti) |

**La richiesta al team BE/FE (dopo le decisioni, si dettaglia col giro):** riconoscere la porta dall'indirizzo
della richiesta (host ammessi) e passarlo ai verbi; le pagine di iscrizione e di conferma, anonime, col freno
(throttle per IP ed email) e con la risposta sempre uguale; la scelta dell'utility se ce n'è più d'una; il ritiro di
`activate-shop` e dello stub `shop/register/check-email/`; la lista delle richieste per l'operatore.

## I giri chiusi fra il 2026-12-03 e il 2026-12-06 (§5.8-§5.15.11, spostati il 2026-12-06)

### 5.8 L'analisi critica del 2026-12-03 — i problemi da analizzare prima di costruire

Rilettura critica del §5.6 dopo le decisioni del 2026-12-03, sulla doc auto-generata (tabelle di `anagrafiche`,
`fn_crea_veste_portale`, `script.fn_scope_ba_ownership`) e sulle guide. Ogni punto è un **problema da analizzare
sul catalogo**, non ancora una proposta: l'analisi concreta è il passo 2 della testata, e chiude ciascuno con una
domanda per Tid o con «non serve, perché…». Il punto sulla veste, il più grande, ha una sezione sua (§5.9).

| # | Problema | Dove nasce | Stato |
| --- | --- | --- | --- |
| P-1 | Il codice fiscale occupato da chi conferma la propria email | D-IS-3, D-IS-6 | analizzato: D-P1 |
| P-2 | R-2 sulla porta di un'azienda di cui il soggetto non è cliente | D-IS-4, §5.6.2 | analizzato: D-P2 |
| P-3 | Il giro della porta non ha un'analisi | D-IS-4 | analizzato: D-P3 |
| P-4 | Due meccanismi di token, e la promessa di D-3c-1 | D-IS-3, D-3c-1 | analizzato: D-P4, con D-QBE3 |
| P-5 | La domanda d'iscrizione «non lascia niente», ma lo storico la copia | D-IS-3 | ⚠️ premessa sbagliata (§5.8.1); resta la conservazione: D-P5 |
| P-6 | Lo stato `PR`: un fatto non verificato sotto una decisione presa | D-IS-6 | analizzato, il fatto è falso: D-P6 |
| P-7 | Tre buchi nella lista «Che cosa si costruisce» | §5.6.5 | analizzato: D-P7 |

**P-1 — Il codice fiscale occupato.** D-IS-3 è stata decisa anche con l'esempio «un estraneo che iscrive il codice
fiscale di un altro lo occupa; con la domanda in attesa scade senza lasciare niente». La conferma, però, prova che
l'email è di chi la scrive, non che il codice fiscale sia suo. Il controesempio: un estraneo scrive il codice fiscale
di Mario con la **propria** email e conferma; nasce il soggetto con quel codice, che occupa
`uq_soggetto_idstato_id_fiscale_univoco`. Quando Mario si iscrive finisce in «esiste già», e la sua email non è fra i
contatti (se c'è un contatto, è quello dell'estraneo): diventa una `RICHIESTA`. Il privato nasce `AT` (D-IS-6), quindi
nessuno lo verifica. D-IS-3 resta giusta per l'errore di battitura e per il robot; il motivo del codice fiscale
occupato non è chiuso. Da analizzare: che cosa può fare il vero titolare, e che cosa vede l'operatore (per esempio un
segno «nato da un'iscrizione, non verificato» sul soggetto, che l'operatore toglie o contesta), oppure il limite
dichiarato.

**P-2 — R-2 sulla porta di un'altra azienda.** Il §5.6.2 dice che R-2 «si aggancia al soggetto, nessun billing
account nuovo». Con la porta che filtra (D-IS-4), un cliente di Y che si iscrive dalla porta di X riceve una veste
che il login di X non gli offre, perché non ha un conto con X: un vicolo cieco. La domanda: R-2 sulla porta di X apre
un conto sotto X, con un'utility aperta all'iscrizione (D-IS-2-bis)? Oppure diventa una richiesta all'operatore di
X? La risposta cambia con D-VA-1.

**P-3 — Il giro della porta non ha un'analisi.** D-IS-4 è decisa, ma il giro esiste solo come riga di decisione. Mancano:

- il censimento dei rami del perimetro della controparte che devono prendere l'azienda:
  `script.fn_get_identita_sr_perimetro`, `script.fn_resolve_controparte_sr_id` con tutti i suoi modi,
  `script.fn_scope_note_cliente_perimetro`, `script.fn_scope_note_shop_perimetro`, `script.fn_scope_ba_ownership`,
  le policy che li compongono, il login «per chi»;
- la forma del contratto GUC. La sessione del cliente oggi non porta un'azienda (`app.current_emittente_id` è
  dell'operatore, [contratto-guc-app](../../../guide/contratto-guc-app.md)). Riusare la stessa GUC per il cliente va
  verificato contro le policy dello scope emittente, che la leggono pensando a un operatore. Con D-VA-1 (a) la GUC
  nuova non serve: l'azienda arriva dalla veste (§5.9);
- il segno sul modello scritto: l'[analisi del modello](../../work-in-progress/analisi-modello-area-clienti.md) §3.2 dice ancora «la
  visibilità la decide il soggetto: tutto ciò che è suo, da qualunque parte sia nato». D-IS-4 la corregge, e dal
  2026-12-03 c'è il ⚠️ che rimanda qui.

**P-4 — Due meccanismi di token.** D-3c-1 (a), 2026-11-27, ha accettato `fn_accendi_veste` senza il controllo del
token come limite dichiarato, perché «il verbo del token si progetta una volta sola, con la conferma
dell'iscrizione». Il §5.6.5 invece mette il token dell'iscrizione in `anagrafiche.iscrizioni`, lascia quello
dell'invito in `config.token_monouso`, scritto e consumato dal BE, e non chiude il limite di `fn_accendi_veste`.
Restano due sedi che decidono come nasce un token, come si conserva (l'hash), quanto vale e chi lo consuma, contro
«l'iscrizione e l'invito sono la stessa cosa vista da due lati» (analisi §3.3) e contro la regola del 2. Da
analizzare con D-QBE3 (§5.6.6), che pone la stessa domanda per la credenziale: un verbo del token unico per invito e
conferma, oppure due sedi con il motivo scritto.

**P-5 — Lo storico e la conservazione.** ⚠️ *Premessa sbagliata, corretta al §5.8.1: lo storico è un registro
dichiarato, non automatico.* `ci_apply` monta lo storico su ogni tabella nuova (e la tabella entra nel
registro `dbops.storico_scope_policy`). Così `anagrafiche.iscrizioni`, con codice fiscale, email e dati dichiarati,
lascerebbe una copia anche dopo il job di pulizia, contro «scade senza lasciare niente». E il job, come è scritto,
cancella solo le domande scadute: le righe `RIFIUTATA` e `RICHIESTA` restano senza un termine, e sono dati personali
di chi non è cliente. Da analizzare: l'esenzione dallo storico (o una pulizia che tocca anche lo storico) e un termine
per ogni stato.

**P-6 — `PR` sotto una decisione presa.** D-IS-6 si regge su «nel giro si verifica che `PR` non vada in
fatturazione»: la verifica va fatta prima, perché se è falsa la decisione cambia. Mancano anche il verbo che porta
`PR → AT` (la verifica dell'operatore) e che cosa può fare un cliente in `PR`: se non può ordinare, l'iscrizione della
partita IVA non serve fino alla verifica; se può, R-3 va scritto sull'ordine e non solo sulla fattura. E `PR` oggi vuol
dire «pre-contrattuale» (anche per le istanze, `test-istanze-dati-precontrattuali`), non «partita IVA da verificare»:
due significati sullo stesso stato.

**P-7 — Tre buchi nella lista «Che cosa si costruisce».**

- **L'email della conferma diventa un contatto del soggetto?** R-2 si regge sui contatti, e la lista non lo dice. Se
  sì, è anche il contatto che P-1 dà all'estraneo.
- **«Un'email in attesa al massimo per porta».** Mario che si iscrive da privato e subito dopo per Rossi Srl urta il
  limite, e con la risposta sempre uguale non lo sa. Da decidere: la domanda nuova sostituisce la vecchia (il token
  vecchio muore), oppure il limite è per email e soggetto.
- **`fn_registra_iscrizione` è un verbo anonimo**, senza un guard in prima riga: è un'eccezione al modello «una
  scrittura = un verbo col guard» (guida dei permessi §7.4), e va dichiarata come tale. Da decidere anche se il DB ha un
  freno suo (domande per porta in un intervallo) o si affida solo al throttle del BE.

#### 5.8.1 L'analisi sul catalogo (2026-12-03, dopo D-VA-1 a)

Letta su dbdev (`zeroerp`, catalogo: `pg_proc`, `pg_policies`, `pg_index`, il seed di `config`) e sulle guide
restituite da `scripts/guide_coinvolte.py` sugli oggetti nuovi del punto (`stati_cliente`, `token_monouso`,
`contatti`, `soggetti`, `storico_set_storicizza`, `credenziali_provenienze`, `fn_resolve_emittente_fiscale_id`). Sono
fatti di **struttura**: i conteggi di policy e funzioni dicono il perimetro del lavoro, non decidono niente.

**P-1 — Il codice fiscale occupato.**
- Il privato nasce **col codice fiscale obbligatorio** (`config.tipi_soggetto_dettaglio`, natura `PR`:
  `cf_obbligatorio = true`), e l'identificativo è unico per stato (`uq_soggetto_idstato_id_fiscale_univoco`).
- Codice fiscale, partita IVA e stato **li corregge solo il super admin**
  (`trgfn_soggetti_guard_id_fiscale_immutabile` → `fn_id_fiscale_bloccato`, `E_SOGGETTO_ID_FISCALE_IMMUTABILE`).
- Il soggetto **nasce con almeno un contatto** (`trgfn_soggetti_guard_soggetto_contatti`, differito): alla conferma
  l'email dell'iscrizione diventa per forza un contatto del soggetto (risponde anche al primo punto di P-7).
- Il controllo del codice fiscale è di forma (`fn_valida_codice_fiscale`); la coerenza con nome, data e sesso ha una
  sede sola e parziale (residuo aperto in `PROJECT_CONTEXT`). Un codice vero di un altro passa.

Il danno non si ferma all'indice occupato, ed è qui il punto: l'estraneo **non vede** i dati di un soggetto che esiste
già (lì R-2 lo manda in `RICHIESTA`), ma **crea** il soggetto di un codice che non c'è ancora. Quando poi il vero
titolare diventa cliente (l'operatore di un'altra azienda lo crea, e trova il soggetto già lì), i suoi documenti
nascono sotto un soggetto il cui contatto è l'email dell'estraneo. Con R-2, l'estraneo si aggancia da sé dalla porta di
quell'azienda e li vede. P-1 da solo occupa un codice; **P-1 con R-2 espone dati**.

Proposta: un **segno «da verificare»** sul soggetto nato da un'iscrizione, privato o partita IVA; **R-2 si aggancia da
sé solo a un soggetto verificato**, e su uno da verificare diventa `RICHIESTA`; la verifica è un verbo dell'operatore
(guard di gestione del cliente), e il codice fiscale sbagliato resta del super admin. La creazione di un cliente su un
soggetto da verificare, da parte di un operatore, è il momento naturale della verifica (il BE lo dice). → **D-P1**.

**P-2 — R-2 sulla porta di un'altra azienda**, con D-VA-1 (a). Sulla porta di X, con l'email fra i contatti di un
soggetto verificato:

| Il soggetto | Che cosa nasce |
| --- | --- |
| è già cliente di X (la chiave «soggetto, servizio, azienda» è occupata) | solo la veste su X |
| è cliente solo di Y | un cliente e un conto sotto X, con l'utility aperta scelta, e la veste su X |
| non esiste | R-1 |
| l'email non è fra i contatti, o il soggetto è da verificare (D-P1) | `RICHIESTA` all'operatore di X |

Il verbo c'è già: `anagrafiche.fn_crea_cliente` accetta un soggetto esistente e l'azienda
(`p_emittente_soggetto_ruolo_id`), e la chiave del cliente manuale (`_chiave-unica-cliente`) rifiuta il doppione sullo
stesso servizio e azienda. Il secondo caso è R-1 per un soggetto già noto: nasce un rapporto nuovo con X, dimostrato
dalla casella che il soggetto ha dichiarato. Il contatto scritto dall'operatore di Y vale anche su X: i contatti sono
del soggetto, non dell'azienda. → **D-P2**.

**P-3 — Il giro della porta.**
- **Le policy della controparte sono 34, su 25 tabelle** (22 del cliente, 10 dello shop, 2 del fornitore) (`anagrafiche.billing_account`, `clienti`, `shop.ricevute`,
  `vendite.fatture*`, `ordini*`, `note*`, `acquisti.ddt`, `acquisti.ordini`; dbdev, 2026-12-03), e passano da sette
  funzioni (`fn_get_identita_sr_perimetro`, `fn_scope_sr_perimetro`, `fn_resolve_controparte_sr_id`,
  `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership`, `fn_scope_note_cliente_perimetro`,
  `fn_scope_note_shop_perimetro`). Tutte confrontano solo il soggetto-ruolo della riga con quello della veste.
- **L'azienda della riga ha già il suo risolutore**: `script.fn_resolve_emittente_fiscale_id(p_modo, p_valore)`, con la
  stessa forma di `fn_resolve_controparte_sr_id`, è quello del perimetro dell'operatore. La policy della controparte
  aggiunge il confronto con l'azienda della veste usando quello: nessun risolutore nuovo (regola del 2).
- **Nessuna GUC nuova.** La sessione porta già la veste (`app.current_identita_id`), e con (a) la veste porta
  l'azienda. Il rischio scritto al punto P-3 non c'è comunque: le 177 policy dello scope emittente chiedono tutte la
  veste `OPERATORE`.
- **La veste**: una colonna con l'azienda (il soggetto-ruolo dell'emittente, come nel collegamento del conto e come
  `fn_crea_cliente`), obbligatoria per le vesti esterne e vuota per l'`OPERATORE` (`CHECK` sul tipo); gli indici
  delle vesti accese e il segno della revoca per credenziale, soggetto **e azienda**; `fn_guard_gestione_veste`
  chiede in più che l'operatore abbia quell'azienda nel suo perimetro; `vw_accessi_altri` la mostra; il login
  «per chi» offre le vesti dell'azienda della porta (BE). Le vesti di oggi prendono l'azienda dei conti del loro
  soggetto, una per azienda (dati di sviluppo).
- **Le 34 policy si riscrivono una volta sola, se il giro della porta e quello della veste cliente unica sono uno.**
  Dieci sono rami shop (`rls_*_shop`, `shop.ricevute`, `fn_scope_note_shop_perimetro`) che la fusione ritira o
  rifonde (D-3c-6; la ricevuta con D-M6): riscriverli
  adesso per l'azienda e toglierli al giro dopo è lavoro buttato. L'ordine «prima l'iscrizione, poi la veste cliente»
  (storia §5.3.6) veniva dalla chiusura dell'`INSERT` dell'app, che aspetta il ritiro di `activate-shop`: quella resta
  dopo l'iscrizione, come passo piccolo a sé. → **D-P3**.

**P-4 — Il token.** `config.token_monouso` ha `tipo`, `meta` e `auth_user_id NOT NULL`; l'app ha tutto il DML; il DB
non lo consuma (la sola funzione che lo nomina è `config.fn_cleanup_token_scaduti`, la pulizia con 30 giorni di
conservazione). `fn_crea_auth_user` non ha `EXECUTE` per l'app (Q-BE-3). Proposta: **una sede sola dei token**,
`token_monouso`, con la credenziale **oppure** la domanda d'iscrizione (`CHECK`: una delle due), e un verbo del DB che
consuma il token, per l'invito come per la conferma. Così il limite accettato con D-3c-1 (a) si chiude dove era
promesso, la pulizia è una (il job esistente), e D-QBE3 va in (b), la madre della credenziale chiamata da invito e
conferma. → **D-P4**.

**P-5 — Lo storico.** ⚠️ **La premessa di P-5 era sbagliata** (correzione del 2026-12-03): lo storico **non** si monta
su ogni tabella nuova. È un registro dichiarato (`config.storico_set_storicizza`), e la classe la decide il
significato del dato ([storicizzazione-tabelle](../../../guide/storicizzazione-tabelle.md) §«La classe la decide il
significato del dato»): una domanda d'iscrizione in attesa è un **dato di lavoro**, classe «nessuno», fuori dal
registro e dalla mappa dello scope. L'anagrafica che nasce alla conferma è classe `C` come ogni anagrafica, ed è
giusto. Resta la conservazione per stato: proposta, la domanda in attesa scade col suo token; quella confermata o
rifiutata si cancella dopo N giorni, col parametro della pulizia dei token; quella in `RICHIESTA` resta finché
l'operatore decide, poi segue la confermata o la rifiutata. → **D-P5**.

**P-6 — `PR`.** Il controesempio c'è, ed è sul seed: **`PR` ha `abilita_fattura = 'S'`**, e **nessuna funzione e
nessuna vista del DB legge `abilita_fattura`** né lo stato del cliente per decidere la fatturazione (le funzioni che
leggono lo stato sono di anagrafica: la chiave, le date, la catena, disdetta e subentro). Non c'è nemmeno una
transizione da o verso `PR` in `config.transizioni_stati_cliente`. E `PR` vuol dire un'altra cosa: il flusso
pre-contrattuale, «il contratto arriva dopo» ([generazione-cliente](../../../guide/generazione-cliente.md)), che non
occupa la chiave del cliente e si prepara anche accanto a un attivo. La premessa di D-IS-6 non regge: con `PR`, R-3
non è garantito da niente.

Proposta: il cliente iscritto nasce `AT` come il privato (una fornitura vera, che occupa la chiave e ferma i doppioni),
e «da completare» di R-3 è **il segno «da verificare» di D-P1**, lo stesso per privato e partita IVA. Il freno di R-3
ha bisogno di una sede che oggi non esiste: proposta, l'emissione della fattura rifiuta un soggetto con partita IVA
ancora da verificare (l'ordine si accetta; la fattura aspetta l'operatore). Al BE si chiede chi legge `abilita_fattura`
e lo stato del cliente prima di fatturare: lato DB nessuno. → **D-P6** (revoca D-IS-6).

**P-7 — I tre buchi.**
- **Il contatto**: obbligatorio, quindi sì (P-1). Alla conferma `fn_crea_cliente` lo crea sul ruolo (`p_contatto`):
  il nominativo è il privato, o il referente che l'azienda indica nel modulo, e l'email è quella confermata.
- **Una domanda in attesa**: per porta, email **e identificativo dichiarato**, non per porta ed email. Una domanda
  nuova sulla stessa chiave sostituisce la vecchia (il token vecchio muore); Mario che si iscrive da privato e per
  Rossi Srl ha due domande, ognuna col suo link.
- **Il verbo anonimo ha un precedente**: il login. `anagrafiche`/`config` hanno già verbi `SECURITY DEFINER` chiamati
  prima di sapere chi è l'utente (`fn_registra_tentativo_login`, `fn_check_blocco_login`), col freno per provenienza
  scritto nel DB (`config.credenziali_provenienze`, `config.nomi_tentati_provenienze`, `fn_login_freno_passo`,
  `fn_login_parametri`; [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §3.2).
  Proposta: `fn_registra_iscrizione` si dichiara come quei verbi, e il freno per provenienza **riusa** quei pezzi
  (regola del 2), oltre al throttle del BE. → **D-P7**.

#### 5.8.2 Le guide dell'analisi (`scripts/guide_coinvolte.py`, 2026-12-03)

Oltre a quelle del §5.9.5: 15 guide e 2 note sugli oggetti nuovi del punto.

| Guida o nota | Esito |
| --- | --- |
| [generazione-cliente](../../../guide/generazione-cliente.md) | coerente: `fn_crea_cliente` col soggetto esistente e l'azienda; con D-P6 il cliente iscritto nasce attivo come dice la guida. **Indietro al giro**: un cliente può nascere da una conferma, sotto un soggetto da verificare |
| [storicizzazione-tabelle](../../../guide/storicizzazione-tabelle.md) | coerente: la domanda d'iscrizione è un dato di lavoro, fuori dal registro |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | coerente sull'identificativo che corregge solo il super admin. **Indietro con D-P1**: il segno «da verificare» |
| [gestione-dei-contatti](../../../guide/gestione-dei-contatti.md), `_contatto-predefinito` | coerenti: il contatto del ruolo con nominativo ed email; R-2 legge i contatti del soggetto |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **indietro con D-P4**: i token stanno in `token_monouso`, ma non tutti di una credenziale; l'accettazione dell'invito diventa un verbo |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) | contraddetta, come già al §5.9.5; §3.2 coerente (il freno del login, che l'iscrizione riusa) |
| `automazione-db`, `audit-e-tracciabilita`, `catasto-delle-istanze`, `gestione-degli-indirizzi`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`, `presidi-e-registri-del-debito`, `_tabelle-storico` | coerenti: nominano gli stessi oggetti (soggetti, stati, contatti) con regole che l'analisi non cambia |

#### 5.8.3 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-P1 | Il soggetto nato da un'iscrizione: come si ferma l'estraneo che conferma la sua email col codice di un altro? | **Un segno «da verificare»** sul soggetto nato da un'iscrizione; R-2 si aggancia da sé solo a un soggetto verificato, altrimenti `RICHIESTA`; la verifica è un verbo dell'operatore; il codice sbagliato lo corregge il super admin, come oggi ✅ **Tid, 2026-12-03: come proposto.** |
| D-P2 | R-2 sulla porta di X, per un soggetto verificato che di X non è cliente | **Nasce il cliente sotto X** con l'utility aperta scelta (`fn_crea_cliente` col soggetto esistente e l'azienda), e la veste su X. Un contatto scritto dall'operatore di Y vale anche su X ✅ **Tid, 2026-12-03: come proposto.** ⚠️ *Ristretta da D-P11 (§5.11.5): vale per il privato; per la partita IVA diventa `RICHIESTA` all'operatore di X.* |
| D-P3 | Il giro della porta e quello della veste cliente unica: due giri o uno? | **Uno**, «la veste cliente per azienda»: l'azienda sulla veste, la fusione in `CLIENTE`, il ritiro dei rami shop delle policy; le policy della controparte si riscrivono una volta. Restano dopo l'iscrizione il ritiro di `activate-shop` e la chiusura dell'`INSERT` dell'app. Rivede l'ordine della storia §5.3.6 ✅ **Tid, 2026-12-03: come proposto.** |
| D-P4 | I token: una sede o due? | **Una**, `token_monouso`, con la credenziale o la domanda d'iscrizione; un verbo del DB che consuma il token, per invito e conferma (chiude D-3c-1 a); D-QBE3 **(b)** ✅ **Tid, 2026-12-03: come proposto.** |
| D-P5 | Quanto resta una domanda d'iscrizione? | Fuori dallo storico (dato di lavoro); in attesa fino alla scadenza del token; confermata o rifiutata N giorni, col parametro della pulizia dei token; in richiesta finché l'operatore decide ✅ **Tid, 2026-12-03: come proposto.** |
| D-P6 | Lo stato del cliente con partita IVA iscritto da sé | **Revoca D-IS-6**: nasce `AT`, e «da verificare» è il segno di D-P1. La fattura non si emette per una partita IVA da verificare (sede da costruire); al BE la domanda su chi legge `abilita_fattura` ✅ **Tid, 2026-12-03: come proposto.** ⚠️ *Estesa da D-P10 (§5.11.5): la fattura si ferma per ogni soggetto da verificare, privato o partita IVA.* |
| D-P7 | La domanda in attesa e il verbo anonimo | Una domanda per porta, email e identificativo dichiarato, la nuova sostituisce la vecchia; `fn_registra_iscrizione` anonimo come i verbi del login, col freno per provenienza riusato da quelli ✅ **Tid, 2026-12-03: come proposto.** |
| D-P8 | La finestra di correzione dell'identificativo (proposta di Tid, §5.8.4) | **Sì**, chiusa dal primo documento fiscale emesso di qualunque ruolo del soggetto; corregge l'operatore col livello `TUTTO`, dopo resta il SUPER_ADMIN. Revoca in parte la regola dell'identificativo (2026-11-09, D-T5-3 a) ✅ **Tid, 2026-12-03: come proposto.** |

#### 5.8.4 L'ordine prima della verifica, l'estero, la finestra di correzione (Tid, 2026-12-03)

Domanda di Tid sulla tabella delle domande (D-IS-3): non bastava a tenere fuori dall'anagrafica i soggetti non validi?
No: la conferma prova la casella email, non l'identità. Ferma l'email sbagliata, il robot e chi scrive l'email di un
altro; non ferma chi scrive il codice fiscale di un altro con la propria email. La strada «mista» discussa in chat
(il privato nasce alla conferma, la partita IVA resta nella tabella finché l'operatore la verifica) è caduta subito,
con le decisioni qui sotto.

| # | Decisione o fatto | Esito |
| --- | --- | --- |
| R-3-bis | **L'ordine è ammesso prima della verifica**, anche per la partita IVA (Tid, 2026-12-03) | ✅ decisa. La strada mista non è praticabile: una domanda nella tabella non ha cliente né conto, e non ordina. Tutti nascono alla conferma; la verifica ferma solo la fattura (D-P6) |
| D-P9 | **L'iscrizione dall'estero**: il modulo chiede lo stato; fuori dall'Italia codice fiscale e partita IVA si accettano come scritti, per ora (Tid, 2026-12-03) | ✅ decisa. Sul catalogo è già così: `trgfn_soggetti_valida_cf_piva_dispatch` valida solo `IT`, «uno stato senza validatore passa» (scelta dichiarata, S43-4 della revisione di `anagrafiche`). Ma la presenza la chiede la **natura**, non lo stato: il privato estero scrive comunque un identificativo (il suo codice fiscale nazionale) nel campo del codice fiscale. La chiave resta (stato, identificativo): un errore di battitura fa un doppione, accettato per ora |
| D-P8 | **Codice fiscale, partita IVA e stato si correggono finché il soggetto non ha un documento fiscale** (proposta di Tid, 2026-12-03) | ✅ decisa come proposto (§5.8.3), con i tre punti qui sotto |

**D-P8, sul modello.** È un **cambio di modello**: revoca in parte la regola «un identificativo scritto non si cambia;
l'errore di battitura lo corregge solo il SUPER_ADMIN» (`_identificativo-fiscale`, nata il 2026-11-09 con
`brief-db-revisione-dbops`, estesa allo stato con D-T5-3 a il 2026-11-23). Che cosa porta:

- **chiude il danno di P-1**: un operatore libera il codice occupato dall'estraneo prima che diventi un fatto fiscale;
- **ha un precedente**: la «finestra di correzione» dell'azienda del conto (`fn_ba_ha_storia_emittente`). Si chiude però
  al primo documento di qualunque famiglia, anche in bozza, e qui non funziona: con l'ordine ammesso (R-3-bis), il
  primo ordine dell'iscritto chiuderebbe la finestra prima della verifica. Serve una finestra che si chiude al primo
  documento **fiscale**: in `vendite.famiglie_documento` la sola famiglia con `ammette_regole_fiscali` è `FATTURA`;
- **combacia con D-P6**: la fattura di una partita IVA aspetta la verifica, quindi l'ordine è «verifica, poi prima
  fattura, poi identità ferma».

Da chiudere nella decisione:

1. **Che cosa chiude la finestra**: la fattura (anche in bozza o solo emessa?), e la ricevuta del privato
   (`shop.ricevute`, che non è in `famiglie_documento`). E i documenti passivi, se il soggetto è anche fornitore.
   Proposta: un documento fiscale emesso, di qualunque ruolo del soggetto, con un BB nuovo accanto a quello del conto,
   oppure lo stesso BB con un filtro sulle famiglie (regola del 2: una sede sola per «il soggetto ha storia»).
2. **Chi corregge**: l'operatore col livello `TUTTO` sul soggetto, non il cliente dal portale (chi ha occupato un codice
   potrebbe occuparne un altro). Dopo la finestra resta il SUPER_ADMIN, come oggi.
3. **Le vesti del soggetto corretto**: chi ha occupato il codice ha una veste sul soggetto. Correggere il codice non la
   tocca; la revoca resta un gesto a parte.

### 5.9 La veste del cliente è per soggetto o per azienda? (D-VA-1, 2026-12-03)

Domanda di Tid, leggendo l'analisi critica: «la veste è per soggetto e non per emittente, ho un dubbio che sia
corretto». Letto sulla doc auto-generata (`identita_digitali`, `soggetti_ruoli`, `clienti`, `billing_account`,
`emittenti_fiscali_billing_account`, `fn_crea_veste_portale`, `script.fn_scope_ba_ownership`), sulla guida
[architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §5 e sulla nota
[_emittente-del-billing-account](../../../dbzero/anagrafiche/_emittente-del-billing-account.md), 2026-12-03.

#### 5.9.1 Che cosa dice il modello oggi

| Oggetto | Fatto (struttura) | Che cosa vuol dire |
| --- | --- | --- |
| `identita_digitali` | `soggetto_ruolo_id NOT NULL`, nessuna colonna d'azienda; unicità per credenziale, soggetto-ruolo e tipo | la veste lega la credenziale al **ruolo cliente del soggetto** |
| `soggetti_ruoli` | `uq_soggetto_ruolo (soggetto_id, tipo_ruolo_id)` | il ruolo cliente è **uno per soggetto in tutta l'installazione**, di nessuna azienda |
| `billing_account`, `emittenti_fiscali_billing_account`, `clienti` | una riga di collegamento per conto (`uq_emittenti_fiscali_ba`); un cliente per conto (`uq_clienti_billing_account`) | l'azienda sta **sul conto**, sotto il ruolo |
| perimetro della controparte | `fn_get_identita_sr_perimetro`: il soggetto-ruolo della veste | il cliente vede i conti del soggetto **di tutte le aziende** |
| perimetro dell'operatore | `config.user_emittenti_fiscali`, fuori dalla veste | l'operatore è già **per azienda** |
| `config.identita_scope_bindings` + regola `EF_WHITELIST` | lega un'identità a regole di scope con parametri; le policy oggi non lo usano | uno strumento per legare una veste a delle aziende **esiste già** |
| gestione della veste | `anagrafiche.fn_guard_gestione_veste`: livello `TUTTO` sul cliente; nessun controllo di perimetro d'azienda (storia §2.3) | qualunque operatore con quel livello concede e revoca, di qualunque azienda |

Il modello tiene già **per azienda** gli altri rapporti del cliente che dipendono da chi vende: i titoli IVA
(`soggetti_titoli_iva`, uno per emittente), la chiave del cliente manuale
(`fn_guard_clienti_chiave_unica_di`), il padre del conto («un solo padre per cliente e per azienda»,
`fn_check_ba_padre`). La veste è l'unico rapporto d'accesso del cliente che sta sopra l'azienda.

#### 5.9.2 Che cosa ne segue con una porta per azienda (D-IS-1-bis)

1. **La porta filtra quello che mostra, non quello che autorizza.** Mario è referente di Rossi Srl, invitato
   dall'operatore di X. Apre la porta di Y ed entra: la sua veste vale per il soggetto, e Rossi Srl ha un conto con Y.
   D-IS-4 («al login gli si offrono solo le vesti dei clienti che hanno un conto con X») non lo ferma, perché Rossi
   ha un conto anche con Y.
2. **Chi concede.** L'operatore di X, invitando Mario, gli apre anche i documenti di Y. X e Y sono soggetti giuridici
   distinti, e ciascuno risponde dei dati dei suoi clienti.
3. **Chi revoca.** L'operatore di Y spegne un accesso che X ha concesso, perché il segno vale per la coppia
   credenziale-soggetto (D-R8).
4. **Referenti diversi per azienda.** Rossi Srl compra da X tramite Mario e da Y tramite Luca: oggi non si può dire.
   Mario e Luca, con la veste su Rossi Srl, vedono tutti e due tutto.

Con un'azienda sola nell'installazione i quattro punti non si vedono, ma il modello ammette più aziende e la porta
per azienda le presuppone.

#### 5.9.3 Le strade

| Strada | Che cosa è | Pro | Contro |
| --- | --- | --- | --- |
| **(a) L'azienda sulla veste** | le vesti dei clienti (e dei fornitori, D-M8) portano l'azienda, obbligatoria; unicità e segno della revoca per credenziale, soggetto **e azienda** | la porta offre le vesti della sua azienda e il perimetro è «i conti del soggetto con l'azienda della veste»: D-IS-4 diventa una regola del dato e non un filtro del login. La sessione porta già la veste, quindi l'azienda arriva da lì, senza una GUC nuova (P-3). Il guard di gestione può chiedere che l'operatore abbia quell'azienda nel suo perimetro. Referenti diversi per azienda | riapre il segno per coppia (D-R8), l'indice del giro 4, `vw_accessi_altri`, il login «per chi» (B5) e il BE degli inviti. Il referente di tutto il gruppo ha una veste per azienda |
| **(b) Una veste per soggetto, e le aziende a parte** | la veste resta una; un legame «questa veste vale per queste aziende», come il perimetro dell'operatore o con `identita_scope_bindings` / `EF_WHITELIST` | una veste sola per il referente di tutto il gruppo; il segno e l'indice restano | due oggetti da tenere coerenti; concedere e revocare per azienda vivono sul legame, la revoca della veste intera altrove; la regola d'accesso si scrive in due posti |
| **(c) Come oggi** | la veste per soggetto, D-IS-4 come deciso | niente da rifare | i quattro punti del §5.9.2 restano, come limite dichiarato |

**Proposta: (a).** Il motivo, sul modello: la veste è un accesso **concesso da qualcuno**, e chi concede è sempre
un'azienda. L'invito parte da un operatore, che lavora per un'azienda; l'iscrizione parte dalla porta di un'azienda
(D-IS-1-bis). Gli altri rapporti del cliente che dipendono da chi vende sono già per azienda (§5.9.1), e la credenziale
resta una per persona, come oggi: Mario usa la stessa email e la stessa password sulle porte di X e di Y, con due vesti,
e se entra per più clienti sceglie «per chi» come già fa. Contro (b): una sola regola d'accesso in una sede sola. Il
costo di (a) si paga adesso, che il sistema non è in produzione e il negozio non è costruito (analisi §9, «il tempo»).

**Da chiudere dentro (a), nell'analisi:**

- il conto che cambia azienda nella finestra di correzione (storia nella nota del billing account): la veste resta
  sull'azienda di partenza, e il cliente non vede più quel conto da lì. Va detto chi lo segnala;
- il nome e il tipo della colonna (il soggetto-ruolo dell'emittente, come nel collegamento del conto, o
  l'emittente);
- le vesti di oggi: ricevono l'azienda dei conti del soggetto, una veste per azienda se le aziende sono più d'una;
- la veste `OPERATORE` resta com'è: il suo perimetro d'azienda è già in `config.user_emittenti_fiscali`.

#### 5.9.4 La storia della decisione

La veste sul soggetto-ruolo c'è dalla nascita del modello multi-veste (2026-04-20,
[pr-b-shop-b2c-cambio-modello](pr-b-shop-b2c-cambio-modello.md), decisione 2: «una credenziale,
più vesti»). L'hanno confermata, senza porsi la domanda dell'azienda, l'analisi del modello (§3.1, 2026-11-25: «la
veste lega credenziale e cliente»), D-R8 (2026-11-25, il segno per la coppia) e il giro 4 (D-G4-1, 2026-11-28, l'indice
per credenziale e soggetto). Nei documenti letti (l'analisi del modello, la guida multi-face, il pr-b-shop) non c'è una
decisione che abbia scelto il soggetto **contro** l'azienda: quando quelle decisioni sono state prese, la porta non
era ancora per azienda. È un **cambio di modello**: completa D-IS-1-bis (2026-11-28), revoca in parte D-R8 e D-G4-1 e
riscrive D-IS-4 (2026-12-03), da filtro del login a regola del dato.

#### 5.9.5 Le guide (`scripts/guide_coinvolte.py`, 2026-12-03)

Sugli oggetti `identita_digitali`, `fn_get_identita_sr_perimetro`, `fn_resolve_controparte_sr_id`,
`identita_scope_bindings`, `emittenti_fiscali_billing_account`: 11 guide e 4 note. Esiti di partenza. L'analisi di
(a), se Tid la sceglie, legge ogni guida per intero e completa la tabella.

| Guida o nota | Esito |
| --- | --- |
| `architettura-multi-face-auth` | **contraddetta** (§5.1-§5.2: il perimetro della controparte è il solo soggetto; «il cliente vede tutto il suo rapporto con l'azienda», al singolare). Era già indietro (storia §3.3) |
| `risorse-umane-e-accessi` | **indietro con (a)**: la revoca e il segno per coppia |
| `architettura-permessi-e-autorizzazioni` | **da leggere**: `identita_scope_bindings` e il guard di gestione della veste |
| `contratto-guc-app` | **coerente con (a)**: la sessione porta la veste, non serve una GUC d'azienda per il cliente; **indietro con (c)** se si riusa `app.current_emittente_id` |
| `_emittente-del-billing-account` | coerente: l'azienda del conto non cambia; con (a) si aggiunge «la veste guarda i conti della sua azienda» |
| `soggetti-e-ruoli-anagrafici`, `emittenti-fiscali`, `generazione-cliente`, `gestione-delle-istanze-utility`, `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `uso-di-obsoleto`, `_chiave-unica-cliente`, `_sincronizzazione-accesso`, `_ultimo-super-admin` | da leggere nell'analisi di (a): nominano gli stessi oggetti |

**D-VA-1 (Tid):** la veste del cliente (e del fornitore) porta l'azienda? (a) sì, sulla veste; (b) su un legame a
parte; (c) no, come oggi. **Proposta: (a).** ✅ **Tid, 2026-12-03: (a).** Vale anche per la veste del fornitore
(D-M8). Revoca in parte D-R8 e D-G4-1 (il segno e l'indice prendono l'azienda) e riscrive D-IS-4: la porta offre le
vesti della sua azienda, e il perimetro è quello dei conti del soggetto con l'azienda della veste.

### 5.10 Il giro «la veste cliente per azienda» — analisi (2026-12-03)

Il via di Tid il 2026-12-03, dopo D-VA-1 (a) e D-P3. Il giro mette insieme tre cose: l'azienda sulla veste (D-VA-1),
la porta dell'azienda (D-IS-1-bis, D-IS-4) e la veste cliente unica col ritiro dei rami shop (D-M4, D-3c-6). Letta sul
catalogo di dbdev (`pg_proc`, `pg_policies`, `pg_constraint`, `pg_index`, `pg_enum`) e sul seed di `config`. I numeri
di file e di policy dicono il perimetro del lavoro, non decidono niente.

#### 5.10.1 Che cosa c'è oggi

| Oggetto | Fatto (struttura) |
| --- | --- |
| `config.ruolo_applicativo` | enum: `OPERATORE`, `CLIENTE_PORTALE`, `FORNITORE_PORTALE`, `SHOP_CUSTOMER`, `API_CLIENT`, `DISABILITATO`. **`DISABILITATO` è già un valore ritirato**: lo rifiutano `chk_identita_digitali_ruolo_non_ritirato` e il guard di coerenza (`E_RUOLO_APPLICATIVO_RITIRATO`). Lo usano due colonne: `identita_digitali.ruolo_applicativo` e `config.profili_accesso_bindings.ruolo_applicativo` |
| `identita_digitali` | nessuna colonna d'azienda; vesti accese uniche per (credenziale, soggetto-ruolo, tipo) (`uq_identita_digitali_credenziale_sr_ruolo_attivo`); l'`OPERATORE` e l'`API_CLIENT` hanno i loro due indici |
| segno della revoca | `trgfn_identita_digitali_guard_revoca`: la «coppia» è (credenziale, soggetto-ruolo, tipo), in tre punti del corpo |
| permesso di gestione | `anagrafiche.fn_guard_gestione_veste(utente, tipo)`: livello `TUTTO` su `cliente` o `fornitore`, senza azienda; lo chiamano `fn_revoca_veste`, `fn_togli_revoca_veste`, `fn_segna_invito_inviato` |
| funzioni che nominano i tipi esterni | dieci: `fn_crea_veste_portale`, `fn_guard_gestione_veste`, `fn_provisiona_dati_di_sviluppo`, `trgfn_identita_digitali_guard_coerenza`, `fn_guard_soggetto_pf_pura`, `fn_resolve_controparte_sr_id`, `fn_scope_ba_ownership`, `fn_scope_fornitore_ownership`, `fn_scope_note_cliente_perimetro`, `fn_scope_note_shop_perimetro` |
| policy della controparte | 34, tutte `SELECT`, su 25 tabelle: 22 del cliente, 10 dello shop (col filtro `canale_origine = 'SHOP'` o i modi `*_shop` del risolutore), 2 del fornitore. Il cancello è la GUC `app.ruolo_applicativo` confrontata come **testo** |
| il cliente della riga | `fn_resolve_controparte_sr_id`: modi `billing_account`, `fattura`, `fattura_sdi`, `ordine`, `ordine_riga` e i tre `*_shop`. Ordini e fatture usano anche la loro colonna `soggetto_ruolo_id` |
| l'azienda della riga | ogni riga del cliente arriva a un conto: `billing_account_id` su `clienti`, `ordini`, `fatture`, `shop.ricevute`; le figlie della fattura passano dalla fattura. Il documento è dell'azienda del suo conto (`script.trgfn_doc_guard_emittente_ba`). L'azienda del conto: `script.fn_get_ba_emittente_sr_id_installazione`. `fn_resolve_emittente_fiscale_id` non ha il modo `billing_account`, e i documenti portano l'azienda con due chiavi diverse (`ordini.emittente_fiscale_id`, `fatture.emittente_soggetto_ruolo_id`) |
| profili preset | `CLIENTE_PORTALE_STANDARD` e `SHOP_CUSTOMER_STANDARD` sono **identici**: `vendite` e `pagamenti` in `LETTURA`, nessuna azione (bindings 9001, 9003) |
| `shop.ricevute` | una sola policy, della veste shop; `chk_shop_ricevute_canale_shop`; la ricevuta vuole un conto del canale shop (D-M6, aperta) |
| fornitore | `acquisti.ordini` **non ha l'azienda** e ha la RLS spenta (le due policy del fornitore non agiscono); è il §4.1 di [analisi-simmetria-acquisti-vendite](../../work-in-progress/analisi-simmetria-acquisti-vendite.md) |
| la porta | nessuna tabella; da costruire (§5.6.5, «Che cosa si costruisce»): `emittenti_fiscali_porte` e la funzione che risolve l'azienda da un indirizzo |
| perimetro del lavoro (2026-12-03) | 54 pgTAP nominano i tipi dei clienti, 10 quello del fornitore; 3 CSV di `80_data` (`profili_accesso`, `profili_accesso_bindings`, `scope_policy`); lato applicativo 16 file BE e 14 FE fuori dai test |

#### 5.10.2 La proposta

⚠️ **Corretta dal §5.11.1** (2026-12-03): `fn_crea_veste_portale` col guard già in questo giro (A1), il ritiro anche
su `profili_accesso_bindings` (A3), la forma della porta (A4). ⚠️ **E da D-VC-7 (b) e D-VC-8 sì** (Tid, 2026-12-03): al punto 2 la veste `CLIENTE`
chiede un conto del soggetto con la sua azienda, con un controllo differito alla fine della transazione (nella madre
della veste, E-3); al punto 8 un soggetto-ruolo senza conti **non** prende l'azienda predefinita, la sua veste si
cancella (dati di sviluppo), e il conto spostato nella finestra di correzione è un limite scritto nella guida;
`activate-shop` è spento dall'apply fino all'iscrizione. ⚠️ **E dal §5.12** (Tid, 2026-12-03): le vesti `CLIENTE` sotto la RLS dello scope emittente (D-VC-9 a, GR-8);
`script.fn_vesti_della_porta` (E-2); la madre della veste e il verbo dell'invito col guard (E-3, al posto della sola
`fn_crea_veste_portale` col guard di A1); i token delle vesti fuse (E-4, GR-7); il fornitore sulla porta (E-6).

1. **Il tipo `CLIENTE`** (D-M4). `ALTER TYPE … ADD VALUE 'CLIENTE'` in un changeSet a sé (un valore aggiunto non si
   usa nella transazione che lo aggiunge); le vesti `CLIENTE_PORTALE` e `SHOP_CUSTOMER` portate a `CLIENTE`; i due
   valori **ritirati come `DISABILITATO`**, con lo stesso `CHECK` e lo stesso codice. Un backend che manda ancora un
   nome vecchio riceve `E_RUOLO_APPLICATIVO_RITIRATO`, non un errore di input dell'enum. Il preset diventa uno,
   `CLIENTE_STANDARD`, con le stesse due aree. → D-VC-1.
2. **L'azienda sulla veste.** `identita_digitali.emittente_soggetto_ruolo_id`, con la FK verso `emittenti_fiscali` come
   il collegamento del conto; obbligatoria per `CLIENTE`, vuota per gli altri tipi (`CHECK`). Non chiede che il
   soggetto abbia già un conto con quell'azienda: nell'iscrizione il conto e la veste nascono nella stessa
   transazione. Il fornitore resta fuori (D-VC-2).
3. **Unicità e segno per azienda.** L'indice delle vesti accese diventa (credenziale, soggetto-ruolo, tipo, azienda),
   `NULLS NOT DISTINCT`; il guard della revoca confronta la stessa quaterna nei suoi tre punti. Una revoca su X non
   ferma la veste su Y.
4. **Il perimetro sul conto.** Il perimetro di una veste `CLIENTE` è **l'insieme dei conti del suo soggetto con la sua
   azienda**, calcolato una volta per istruzione come oggi (sottoquery non correlata); la riga si risolve al suo
   **conto**, e la policy chiede che il conto sia nell'insieme. Una regola sola per tutte le 22 policy del cliente,
   perché ogni riga arriva a un conto e il documento è dell'azienda del conto. Ne viene, senza nessuno che lo
   segnali, il caso aperto al §5.9.3: un conto che cambia azienda nella finestra di correzione esce dal perimetro
   della vecchia veste ed entra in quello della nuova. → D-VC-3.
   - Nascono: il perimetro dei conti della veste e il risolutore della riga verso il conto (i modi di oggi, che già
     passano dal conto).
   - Si ritirano nello stesso giro (regola del 2): i modi cliente di `fn_resolve_controparte_sr_id` (restano quelli
     che servono al fornitore), i tre modi `*_shop`, `fn_scope_note_shop_perimetro`, le 10 policy shop.
     `fn_scope_ba_ownership` e `fn_scope_note_cliente_perimetro` si riscrivono sui pezzi nuovi.
   - Le 22 policy del cliente si riscrivono una volta, con il cancello `app.ruolo_applicativo = 'CLIENTE'`.
5. **La porta.** `anagrafiche.emittenti_fiscali_porte` (un indirizzo, una sola azienda, unico senza distinzione di
   maiuscole, acceso o spento) e la funzione che risolve l'azienda da un indirizzo: entrano in questo giro, perché il
   login «per chi» deve sapere a quale azienda appartiene la porta da cui si entra. La parte dell'iscrizione (le
   utility aperte, la domanda) resta al giro dopo.
6. **Il permesso.** `fn_guard_gestione_veste` prende la veste, non il tipo: per `CLIENTE` chiede `TUTTO` sul cliente
   **e** l'azienda della veste nel perimetro dell'operatore (il controllo canonico dello scope emittente). Si
   riscrivono i tre verbi che lo chiamano. → D-VC-5.
7. **I verbi di creazione.** `fn_crea_veste_portale` prende l'azienda (obbligatoria per `CLIENTE`); l'invito la prende
   dall'azienda attiva dell'operatore; `fn_provisiona_dati_di_sviluppo` e le fixture pgTAP la passano.
8. **Le vesti di oggi** (dati di sviluppo, una regola scritta, non un conteggio): ogni veste esterna del cliente
   diventa una veste `CLIENTE` per **ciascuna azienda dei conti del suo soggetto**; un soggetto-ruolo senza conti prende
   l'azienda predefinita (`is_default`). Due vesti che si fondono sulla stessa (credenziale, soggetto, azienda), una
   del portale e una dello shop, diventano una: revocata se una delle due lo era (la revoca tiene, R-4), accesa se una
   delle due lo era, altrimenti spenta. Il dove (un changeSet di dati, con il §11 delle linee guida) si fissa in
   costruzione. → D-VC-4.
9. **`vw_accessi_altri`** porta l'azienda della veste, e `cliente_ids` diventa quello dei clienti dell'azienda della
   veste.
10. **La ricevuta** (`shop.ricevute`): la sua policy passa a `CLIENTE` sul perimetro dei conti; la ricevuta resta
    legata al conto del canale shop finché D-M6 non decide. → D-VC-6.

#### 5.10.3 Garanzie ritirate

| # | Oggetto | La proprietà che i lettori davano per scontata | Lettori lato DB, con l'esito |
| --- | --- | --- | --- |
| GR-1 | le 10 policy shop, i modi `*_shop`, `fn_scope_note_shop_perimetro` | «la veste dello shop vede solo ciò che è nato dal negozio» (`canale_origine = 'SHOP'`) | tutti **si ritirano** nel giro (M-3: la visibilità la decide il soggetto, non il canale). `canale_origine` resta come dato, col suo guard d'immutabilità |
| GR-2 | `identita_digitali.ruolo_applicativo` | «i clienti hanno due tipi di veste» | le dieci funzioni del §5.10.1 e le 34 policy: **si adeguano** nel giro; il guard di coerenza tiene `CLIENTE` sul ruolo `CL` |
| GR-3 | il perimetro della controparte | «la veste di un cliente vede il suo soggetto in tutte le aziende» | le 22 policy del cliente, `fn_scope_ba_ownership`, `fn_scope_note_cliente_perimetro`, `vw_accessi_altri`: **si adeguano**. `fn_veste_utilizzabile` e la sincronizzazione della credenziale (`fn_sync_auth_user_*`): **non ne dipendono**, guardano se la veste è utilizzabile, non che cosa vede |
| GR-4 | il segno della revoca | «una veste revocata blocca la coppia in ogni azienda» | `trgfn_identita_digitali_guard_revoca`, `fn_togli_revoca_veste`: **si adeguano**. `fn_stato_veste`: **non ne dipende**, legge il segno sulla riga |
| GR-5 | `fn_guard_gestione_veste` | «gestisce la veste chi ha `TUTTO` sul cliente, di qualunque azienda» (si restringe) | `fn_revoca_veste`, `fn_togli_revoca_veste`, `fn_segna_invito_inviato`: **si adeguano**; `fn_crea_veste_portale` lo chiama da questo giro (A1, §5.11.1) |
| GR-6 | `config.profili_accesso_bindings.ruolo_applicativo` (§5.11.1, A3) | «un binding accetta ogni valore dell'enum» | il `CHECK` dei ritirati; i binding 9001 e 9003 passano a `CLIENTE_STANDARD`; il guard di coerenza dei bindings e `_ultimo-super-admin` (solo profili `SUPER_ADMIN`): **non ne dipendono** |
| GR-7 | `config.token_monouso.meta` (§5.12, E-4) | «il token dell'invito punta a una veste che esiste, del tipo scritto nel token» | `fn_stato_veste` (l'invito pendente) e `fn_accendi_veste` (il filtro dei tipi che passa il BE): **si adeguano** col changeSet di D-VC-4, che porta i token delle vesti fuse sulla superstite e il tipo a `CLIENTE`, oppure li segna usati. `config.fn_cleanup_token_scaduti`: **non ne dipende**, guarda la scadenza |
| GR-8 | `anagrafiche.identita_digitali` sotto RLS (§5.12, D-VC-9 a) | «chi legge le vesti le vede tutte» | **da censire in costruzione, uno per uno**, i lettori che girano col ruolo dell'app e con i diritti di chi chiama (le funzioni `INVOKER` e le funzioni di trigger: l'elenco di partenza è quello di `pg_proc` del §5.12). Il caso che il censimento deve chiudere: la sincronizzazione della credenziale (`trgfn_identita_digitali_sync_auth_user_active`, `fn_sync_auth_user_is_active`) fa l'«OR fra le vesti»; se l'operatore di X spegne una veste e il trigger vede solo le vesti di X, la credenziale si spegne anche per Y. Le regole che decidono su **tutte** le vesti (la sincronizzazione, l'unicità, il segno della revoca, `fn_veste_utilizzabile`, `fn_categoria_accesso`) non dipendono dalla visibilità: leggono dalla madre `SECURITY DEFINER` o la policy non li tocca. Le letture per l'operatore (`vw_accessi_altri`, la scheda accessi del cliente) **si adeguano**. `dbops.storico_scope_policy` dichiara il modo per `identita_digitali` |

Lato BE/FE il censimento lo fa il team (§5.10.5): le richieste nominano la proprietà, non solo i file.

#### 5.10.4 Le guide (`scripts/guide_coinvolte.py`, 2026-12-03)

Sugli oggetti propri del giro (il tipo, i preset, la ricevuta, il permesso, il guard della revoca, la vista, i due
perimetri), più quelle del §5.9.5.

| Guida o nota | Esito |
| --- | --- |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) | **contraddetta** (§2.1, §3, §4.3, §5.1-§5.2, §6.4, §7): è il cambio di modello deciso (D-VA-1, M-3, D-M4). Si riscrive col giro |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **indietro al giro**: le vesti esterne (le tabelle dei tipi, l'unicità «per credenziale, soggetto e tipo», `fn_crea_veste_portale`), la revoca per azienda |
| [contratto-guc-app](../../../guide/contratto-guc-app.md) | **indietro al giro**: `app.ruolo_applicativo` vale `CLIENTE`; nessuna GUC nuova (l'azienda arriva dalla veste) |
| [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro al giro**: «cinque vesti applicative» e il preset «per portale e shop» |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md) | **indietro al giro**: la porta dell'azienda |
| `automazione-db`, `_ultimo-super-admin` | coerenti: nominano gli oggetti per regole che il giro non tocca (i codici per chi entra da un portale; il super admin è un operatore) |

#### 5.10.5 La richiesta al team BE/FE (consolidata il 2026-12-04, dopo l'apply dei lotti A–F)

⚠️ **Il DB è già cambiato.** I lotti A–F del §5.13 sono applicati su dbdev (2026-12-03 e 04). Finché il BE non si
adegua, su dbdev: una sessione cliente non vede niente (punto 1), il login per porta non c'è (punto 4), la
creazione dell'accesso dal portale si ferma (punto 5). Chi cambia per primo: il DB, fatto; il BE subito dopo, in un
passaggio solo. Non siamo in produzione.

Ogni punto dice **la proprietà** che il BE dava per scontata e che non vale più, **che cosa offre il DB** e **i file
già noti** (grep sui nomi, 2026-12-04). I file sono il punto di partenza del censimento, non il suo confine: chi
conta sulla proprietà va trovato anche dove il nome non compare. Il censimento si fa all'arrivo, prima di
cominciare (`/arrivi-db`); se un lettore chiede qualcosa al DB, la richiesta torna tutta insieme.

**1. La sessione del cliente** — proprietà ritirata: «il cliente entra con `CLIENTE_PORTALE` o `SHOP_CUSTOMER`».
- Il tipo di veste del cliente è uno: `CLIENTE`. I due tipi vecchi sono ritirati: una scrittura che li usa riceve
  `E_RUOLO_APPLICATIVO_RITIRATO`; un binding che li usa viola `chk_profili_accesso_bindings_ruolo_non_ritirato`.
- Il middleware imposta `app.ruolo_applicativo = 'CLIENTE'` per la sessione del cliente, con `app.current_user_id`
  e `app.current_identita_id` (la veste scelta) come oggi. Le 23 policy del cliente confrontano il testo `'CLIENTE'`:
  con un altro valore la sessione non vede niente.
- Chi passa un tipo di veste a una funzione del DB passa `CLIENTE`: `anagrafiche.fn_accendi_veste`,
  `script.fn_has_identita_attiva`, `script.fn_veste_di_riferimento`, `script.fn_get_profili_accesso_applicabili`.
- I token dell'invito (`ATTIVAZIONE_PORTALE_CROSS`, `ATTIVAZIONE_SHOP_CROSS`): `meta.ruolo_applicativo` dei token di
  oggi è stato portato a `CLIENTE`, e i token nuovi lo scrivono così. I due tipi di token restano, coi loro nomi.
- Il preset è uno: `CLIENTE_STANDARD` (id 9001, prima `CLIENTE_PORTALE_STANDARD`); `SHOP_CUSTOMER_STANDARD` (9003) non
  c'è più.
- **Censite** chi conta su «due tipi di veste del cliente»: costanti, porte di login, serializer, permessi per porta,
  `InvitoVeste`, template, policy degli errori, i18n, lo store FE.
- File noti: `core/services/auth_constants.py`, `core/api/auth_views.py`, `core/api/jwt_audit_authentication.py`,
  `core/api/endpoint_helpers.py`, `core/db/auth_repository.py`, `core/services/permissions_resolver.py`,
  `core/services/permissions_cache.py`, `portale/db/portale_repository.py`,
  `ui/tests/services/test_lista_colonna_permesso_admin_service.py` (il codice del preset).

**2. Che cosa vede il cliente** — proprietà ritirate: «la veste di un cliente vede il suo soggetto in tutte le
aziende» e «il negozio vede solo ciò che è nato dallo shop» (`canale_origine = 'SHOP'`).
- La veste `CLIENTE` è per azienda (`identita_digitali.emittente_soggetto_ruolo_id`) e vede **i conti del suo
  cliente con la sua azienda**, da qualunque canale. Il canale resta un dato della nascita del conto e non filtra più.
- **Censite** chi conta sulle due proprietà: liste, schede e conteggi del portale; chi filtra per canale.
- File noti: i commenti che nominano `fn_resolve_controparte_sr_id` (ritirata) e `fn_scope_ba_ownership` coi tipi
  vecchi in `vendite_service.py` e `config/models.py`.

**3. Le porte delle aziende (nuovo)**
- `anagrafiche.emittenti_fiscali_porte`: gli indirizzi (host, o host più percorso) da cui entrano i clienti di
  un'azienda. L'applicazione la **legge**; la scrivono solo i verbi del super admin:
  `anagrafiche.fn_crea_porta_emittente(azienda, indirizzo) → id` e
  `anagrafiche.fn_modifica_porta_emittente(id, indirizzo, attivo)`. Una porta non si cancella: si spegne.
  Codici: `E_PORTA_INDIRIZZO_NON_VALIDO`, `E_PORTA_INDIRIZZO_OCCUPATO` (campo `indirizzo`), `E_PERMESSO_NEGATO`.
- La forma dell'indirizzo la decide il DB (`script.fn_porta_indirizzo_canonico`): il BE passa l'indirizzo com'è,
  e lo schema, `www.`, la porta TCP e la barra finale li toglie il DB.
- Serve la pagina del super admin delle porte, nella pagina degli emittenti (Amm. Software): elenco, nuova,
  modifica, accendi e spegni.

**4. Il login per porta (nuovo)** — proprietà ritirata: «il login offre tutte le vesti della credenziale».
- `script.fn_vesti_della_porta(auth_user_id, indirizzo)` rende le vesti utilizzabili che quella porta apre: le vesti
  `CLIENTE` dell'azienda della porta, e le vesti `FORNITORE_PORTALE` su ogni porta (il fornitore non ha ancora
  un'azienda: limite dichiarato). Colonne: `identita_id`, `ruolo_applicativo`, `soggetto_ruolo_id`,
  `emittente_soggetto_ruolo_id`. Porta sconosciuta o spenta: `E_PORTA_NON_TROVATA`.
- Il login «per chi» la chiama con l'indirizzo della richiesta (host e percorso) per l'elenco, e la richiama per
  controllare la veste scelta. Il BE non filtra le vesti da sé.
- Una sessione **senza utente** non vede le vesti `CLIENTE` (punto 6): il login del cliente non passa da
  `fn_has_identita_attiva(…, 'CLIENTE')` né da una lettura della tabella prima dell'autenticazione.
- Gli host ammessi li decide il BE (il DB si fida dell'indirizzo che riceve).

**5. L'invito e la gestione della veste** — proprietà ritirata: «gestisce la veste chi ha `TUTTO` sul cliente, di
qualunque azienda».
- `anagrafiche.fn_crea_veste_portale` non c'è più. L'invito chiama
  `anagrafiche.fn_invita_veste(auth_user_id, soggetto_ruolo_id, ruolo_applicativo, emittente_soggetto_ruolo_id) → id`:
  la veste nasce spenta (la accende il link, `fn_accendi_veste`). L'azienda è quella di lavoro dell'operatore;
  `NULL` per il fornitore.
- Revoca, nuovo invito e invito segnato (`fn_revoca_veste`, `fn_togli_revoca_veste`, `fn_segna_invito_inviato`)
  hanno la firma di prima, ma il permesso guarda anche l'azienda: fuori perimetro `E_SCOPE_EMITTENTE` (campo
  `emittente_soggetto_ruolo_id`). Il nuovo invito toglie la revoca solo dall'azienda della veste.
- Una veste `CLIENTE` vuole un conto del cliente con la sua azienda, alla fine della transazione:
  `E_VESTE_AZIENDA_SENZA_CONTO`. L'azienda mancante o messa su un altro tipo: `E_VESTE_AZIENDA_INCOERENTE`.
- L'indice delle vesti accese ha un nome nuovo: `uq_identita_digitali_credenziale_sr_ruolo_azienda_attivo` (era
  `uq_identita_digitali_credenziale_sr_ruolo_attivo`).
- File noti: `portale/db/portale_repository.py` (`create_identita_portale`, l'indice), `core/db/auth_repository.py`
  (revoca, nuovo invito, invito segnato).

**6. Le vesti sotto la row level security** — proprietà ritirata: «chi legge le vesti le vede tutte».
- Le vesti `CLIENTE` le vede l'operatore della loro azienda (il SUPER_ADMIN tutte; con l'azienda di lavoro, quella)
  e la credenziale stessa. Le altre vesti (operatore, API, fornitore) come prima. L'`INSERT` diretto dell'app vale
  anche lui solo nell'azienda dell'operatore.
- `anagrafiche.vw_accessi_altri`: mostra le credenziali con almeno una veste visibile; quelle senza nessuna veste solo al
  SUPER_ADMIN (Tid, 2026-12-04: all'operatore non si distinguerebbero da quelle con vesti di un'altra azienda); ogni voce
  di `vesti` porta `emittente_soggetto_ruolo_id` e `azienda` (il codice dell'emittente); `cliente_ids` sono i
  clienti dell'azienda della veste; `stato_accesso` si calcola sulle vesti visibili. `script.fn_get_credenziale_per_email`
  rende le vesti visibili a chi chiede.
- **Censite** chi conta su «l'operatore vede le vesti di tutte le aziende»: la lista «Altri accessi», la scheda accessi
  del cliente, i conteggi, la ricerca della credenziale per email nell'invito.
- File noti: `amm_software/api/accessi_views.py`, `amm_software/db/accessi_repository.py`,
  `amm_software/db/amm_software_repository.py`, `amm_software/services/amm_software_service.py`,
  `anagrafiche/db/anagrafiche_repository.py`, `ai_assistant/services/ai_assistant_service.py`,
  `core/db/risorse_umane_core_repository.py`, `core/db/permissions_audit_repository.py`.
- **I legami della veste seguono la veste** (`20261204-04`, D-VC-10 a, aggiunto il 2026-12-04): `config.identita_scope_bindings`
  e `config.profili_accesso_bindings` sono sotto row level security. Il legame di una veste si legge e si scrive se si
  vede la veste; quello di un reparto o di un ruolo applicativo resta per tutti. Un `INSERT` dell'app in
  `identita_scope_bindings` per una veste `CLIENTE` di un'altra azienda riceve `42501`. In `profili_accesso_bindings`
  le vesti `CLIENTE` non compaiono (il profilo personale va solo a una veste `OPERATORE`), quindi lì non cambia niente
  di ciò che si vede oggi. **Censite** chi legge o scrive i due legami contando su «vedo i legami di tutte le vesti»;
  nessun file noto (il grep va fatto all'arrivo).

**7. `activate-shop`** — spento dall'apply (D-VC-7 b): crea una veste di un tipo ritirato. La pagina sparisce o
risponde «registrazione chiusa» fino all'iscrizione; il ritiro del codice è del passo dopo l'iscrizione.

**8. I codici d'errore** da portare nella policy degli errori e nell'i18n (la rigenerazione di
`core/services/error_policies_generated.py`): `E_PORTA_INDIRIZZO_NON_VALIDO`, `E_PORTA_INDIRIZZO_OCCUPATO`,
`E_PORTA_NON_TROVATA`, `E_VESTE_AZIENDA_INCOERENTE`, `E_VESTE_AZIENDA_SENZA_CONTO`; `E_SCOPE_EMITTENTE` sui verbi della
veste. Il messaggio di `E_RUOLO_APPLICATIVO_RITIRATO` è cambiato (dice anche che la veste del cliente è `CLIENTE`): va
riportato in `core/services/error_messages_fallback.py`. I test Django che fanno nascere una veste usano
`dbops.fn_pgtap_crea_veste` (la madre non è eseguibile dall'app).

**9. Le funzioni ritirate**, che il BE non deve più nominare: `anagrafiche.fn_crea_veste_portale`,
`script.fn_resolve_controparte_sr_id`, `script.fn_scope_note_shop_perimetro`, la firma per tipo di
`anagrafiche.fn_guard_gestione_veste`.

**10. Il pgTAP diagnostico di `backend/`** (aggiunto il 2026-12-04, chiudendo il G5):
`backend/pgtap/anagrafiche/test-fn-sync-auth-user-is-active-or-transizione.sql` scrive a mano due vesti
`CLIENTE_PORTALE` e `SHOP_CUSTOMER`, che il guard di coerenza dal `-23` rifiuta (`E_RUOLO_APPLICATIVO_RITIRATO`): il
file è rosso dal setup. Le due vesti diventano due vesti `CLIENTE` di due clienti, nate da
`dbops.fn_pgtap_crea_veste` (il cliente con un conto su un'azienda: la fixture prende quella). La prova resta la
stessa: spenta una veste, la credenziale resta accesa finché l'altra la apre. Sta in `backend/`, e la sessione DB
non lo tocca.

**11. La veste della sessione e il nome della credenziale, letti prima delle GUC** (D1 del BE, aggiunto il
2026-12-04; §5.13, «La veste della sessione»). Prima delle GUC, e nella stessa istruzione che le scrive, la RLS
delle vesti non mostra la veste del cliente. Il DB dà due funzioni coi diritti del proprietario
(`20261204-17`, `-18`). L'elenco chiuso dei punti BE, letto dal codice il 2026-12-04:

| Punto BE | Oggi | Diventa |
| --- | --- | --- |
| `set_jwt_gucs` (`core/api/jwt_audit_authentication.py`), ogni richiesta | la CTE `id_row` legge `anagrafiche.identita_digitali` | `FROM script.fn_veste_della_sessione(%s, %s)`, che rende `identita_id`, `ruolo_applicativo`, `soggetto_ruolo_id`, `emittente_soggetto_ruolo_id` |
| `AuthRepository.get_veste_utilizzabile` (`core/db/auth_repository.py`): refresh (`auth_views.py`), secondo fattore (`secondo_fattore_token_views.py`), cambio password (`change_password_view.py`) | legge la tabella | `script.fn_veste_della_sessione`; i chiamanti guardano solo se la riga c'è e i tre campi della veste. Le colonne di `_SELECT_VESTE` che la funzione non rende (`attivo`, `valido_dal`, `valido_al`, `invito_inviato_at`) nessuno di questi chiamanti le usa |
| `AuthRepository.list_vesti_utilizzabili_per_ruoli`: login, scelta della veste, secondo fattore senza veste | legge la tabella | `script.fn_vesti_della_porta` (punto 4) |
| `AuthRepository.get_nomi_credenziale`: le email, anche dal reset della password (anonimo) e dall'invito dell'operatore | la sottoquery legge la tabella; il commento dice «tabelle senza RLS», non più vero | la ragione sociale da `script.fn_denominazione_della_credenziale(auth_user_id)`; nome, cognome e username restano da `django.auth_user`, che non ha RLS |

Restano come sono, perché leggono dopo le GUC o leggono vesti `OPERATORE`, che tutti vedono:
`get_identita_dettaglio` (`/me/`) e `find_identita_per_ruolo` (l'invito dell'operatore, il provisioning).

#### Avanzamento BE/FE (sessione `dev/backend-tid`, 2026-12-04) — committato (`cc3e6b64f`)

| Punto | Esito |
| --- | --- |
| 1 | `CLIENTE` al posto dei due tipi: costanti, porte di login (`RUOLI_DELLA_PORTA`), serializer, permessi, `InvitoVeste`, policy degli errori, i18n, store FE (`isCliente`). ⏸️ `RUOLI_SHOP` vuoto (D2) |
| 2 | Commenti aggiornati (`vendite_service`, `config/models`, `amm_software_repository`); nessun filtro per canale nel BE |
| 3 | `GET/POST /anagrafiche/emittenti-fiscali/<id>/porte/`, `PATCH …/porte/<porta_id>/` (SUPER_ADMIN, verbi del DB). FE: drawer «Porte del portale» dal kebab della lista emittenti. ⚠️ Lint rosso finché la lista non è a catalogo: decisione (c), richiesta R-PORTE-1 |
| 4 | `indirizzo_della_richiesta` + `AuthRepository.list_vesti_della_porta` (porta portale → `script.fn_vesti_della_porta`); login, scelta, secondo passo, cambio di veste |
| 5 | `PortaleRepository.invita_veste` (→ `fn_invita_veste`), l'azienda di lavoro dell'operatore (`emittente_per_scrivere`); `find_veste_credenziale` con l'azienda; inviti e disattivazione dello shop ritirati (BE, FE) |
| 6 | `list_referenti` e la lista «Altri accessi» portano l'azienda (FE: tag accanto alla veste); i test girano nel contesto dell'operatore dell'azienda |
| 7 | `activate-shop` risponde 501 `E_SHOP_NON_DISPONIBILE` «registrazione chiusa»; riga e pulsante tolti dal profilo |
| 8 | Codici nella policy generata e nei ripieghi |
| 9 | Nessun nome ritirato nel BE (grep) |
| 10 | Il pgTAP riscritto: due vesti `CLIENTE` da `fn_pgtap_crea_veste`, verde (4/4, owner) |
| 11 | `set_jwt_gucs` e `get_veste_utilizzabile` → `fn_veste_della_sessione`; `get_nomi_credenziale` → `fn_denominazione_della_credenziale` |

Verifiche: test Django dei blocchi toccati verdi (DB compresi, `ZEROERP_TEST_DB_E2E=1`: 123 nei moduli DB adeguati,
5 nuovi sulle porte); vitest dei blocchi FE toccati 319/319; ruff, mypy (0 rilievi) verdi. Cataloghi BB e indici
rigenerati; aggiornati `api_multi_veste_token`, `architettura-multi-face-auth` (§7.1, §8.1, §8.2), `emittenti-fiscali`
(dove sta il gesto a video).

**Le quattro domande, decise da Tid il 2026-12-04:**
- (a) **`PermissionResolver.get_ruolo_applicativo` senza GUC: il ripiego è ritirato** (scelta proposta dalla sessione,
  Tid: «aiutami con la scelta migliore»). Senza GUC torna `None`, fail-closed. Il ripiego leggeva «la veste
  utilizzabile più vecchia» dalla tabella delle vesti: indovinava (una credenziale ha più vesti, e quale vale la sceglie
  la persona al login, B5), sotto RLS non vedeva la veste `CLIENTE`, e in produzione non si raggiungeva (i tre
  chiamanti sono classi di permesso HTTP: una richiesta autenticata ha la GUC, oppure `IdentitaNonAttivaError` la
  ferma con 401). **Nessuna richiesta al DB.** Aggiornati il test del resolver, il catalogo BB,
  `permissions_resolver.md` e `api.md` (che elencava ancora i tipi ritirati).
- (b) **Cancellati** `portale/components/AttivaAccessoShopButton.vue` e `portale/api/portaleProfileApi.js` (conteneva
  la sola `attivaAccessoShop`), con le chiavi i18n rimaste orfane (`portale.profile.activate_shop_*`,
  `portale.profile.accesso_shop`). L'icona `MANAGE_ICONS.ACCESSO_SHOP` resta: è dello shop, cioè di D2.
- (c) **Lista a catalogo, via brief DB** → richiesta **R-PORTE-1** qui sotto. Fino ad allora il drawer resta sulla
  `DataTable` grezza e `guard:datatable` è rosso su quel file: non si registra un'eccezione.
- (d) **Regola del 2, estratti** (ok Tid):
  - `crea_veste_cliente` in `apps/core/tests/db_e2e.py` (mondo + veste `CLIENTE` sull'azienda del mondo), usato da
    `test_operatore_altre_vesti_db`, `test_accessi_db`, `test_revoca_veste_db`, `test_token_veste_db` (36 test verdi
    sul DB vero). Le chiamate isolate a `fn_pgtap_crea_mondo_cliente` degli altri domini restano: sono già il
    building block del DB, non una copia.
  - `etichettaVeste(t, te, veste)` in `core/utils/i18nLabel.js` («Cliente · AZ1»), usato da `AccessiAltriTab` e
    `AccessoAltroDrawer` (che mostrava tipo e azienda in due tag). `PortaleAccessoPanel` resta col solo tag
    dell'azienda: il tipo è il titolo della sezione.

Verifiche del giro delle decisioni (2026-12-04): BE `core`, `portale`, `shop`, `ai_assistant`, `ui`, `amm_software`
sul DB vero, 2905 test; corretti i tre rossi della sessione (copertura doc: le porte in `api_emittenti_fiscali.md` §8,
le rotte shop ritirate come lapidi; un segnaposto `object()` → `sentinel`). Resta rosso
`test_ui_action_e_canale_campi` (`E_ANAG_FK`, `E_CONFIG_MATRICE_FK`, `E_NOTA_FK`: promesse highlight vuote), estraneo a
questo lavoro: nessuno dei tre codici è nel diff. FE: vitest dei blocchi toccati 179/179, ESLint pulito, guard verdi
tranne `guard:datatable` (decisione (c)).

`/verifica` del 2026-12-04, su questo giro non committato:
- **Test aggiunto**: `test_login_credenziale_db` n. 18. Sul login vero, la porta di A apre la veste CLIENTE di A;
  la porta di B risponde 403 `E_VESTE_NON_ATTIVA`; un indirizzo che non è una porta risponde 404
  `E_PORTA_NON_TROVATA`, tradotto e non un 500. Prima nessun test provava che il BE passa l'host della richiesta.
  Con l'host fisso il test diventa rosso: provato.
- **Doc `manual/` allineata al codice**: `auth_views_audit.md` (la `porta` al posto di
  `expected_ruoli_applicativi`, lo shop senza vesti), `api_multi_veste_token.md` (`list_vesti_della_porta`),
  `api_invito_portale_shop.md` (l'invito sull'azienda di lavoro coi suoi codici, stato-accessi con un solo elenco e
  l'azienda, `activate-shop` 501, i token shop, l'invalidazione su ogni porta della veste).
- **Due rossi BE, estranei al giro**: `test_error_policies_divergenza_db` e `test_ui_action_e_canale_campi`. Hanno
  la stessa causa: dbdev è avanti rispetto a git, perché `brief-db-padre-inesistente-prima-della-fk` ha ritirato
  `E_CONFIG_MATRICE_FK` ed `E_NOTA_FK`. La policy **non** si rigenera finché quel lavoro DB non è in git.
- ⚠️ Superato dalla decisione P-PERCORSO qui sotto. **Da guardare**: `indirizzo_della_richiesta` passa host e
  percorso **della chiamata API** (`/api/v1/portale/token/`), non della pagina del portale. Una porta solo host
  funziona. Una porta host più percorso (`x.it/clienti`) combacia solo se l'API sta sotto quel prefisso. Se le
  porte con percorso devono indicare la pagina del portale, serve una decisione di Tid.

**P-PERCORSO — la porta con un percorso (decisa da Tid il 2026-12-04, come proposto dalla `/verifica`).**
- **Il difetto.** La guida `emittenti-fiscali` ammette porte come `portale.it/rossi`, cioè l'indirizzo che il
  cliente scrive nel browser. Il BE confrontava host e percorso della chiamata API, che `/rossi` non lo
  contiene: le porte con percorso non combaciavano mai.
- **La regola.** L'host viene dalla **richiesta** (Django lo controlla con `ALLOWED_HOSTS`). Il percorso viene
  dalla **pagina**: il FE lo manda nell'header `X-Pagina-Percorso` (`location.pathname`) su ogni chiamata, e il
  BB `indirizzo_della_richiesta` li ricompone. Senza header si usa il solo host, e la porta che combacia è quella
  senza percorso. Un header che non comincia con `/` è un 400 `E_AUTH_CHIAMATA_NON_VALIDA`: concatenato all'host
  lo cambierebbe (`a.it` + `.b.it/` = `a.it.b.it/`).
- **Perché un percorso dichiarato dal client va bene.** La porta non apre niente: sceglie fra le vesti che la
  credenziale ha già, dopo la password, e ciò che una veste vede lo decide la row level security. Un percorso
  falso porta solo a un'altra porta accesa dello stesso host, cioè a una pagina che chiunque apre scrivendo
  l'indirizzo. La porta spenta la ferma il DB.
- **Scartate.** (1) L'API sotto il prefisso della porta (`portale.it/rossi/api/…`): una regola di proxy per ogni
  porta con percorso, fuori dal codice. (2) Le porte solo host: ritira ciò che la guida ammette, quindi è un
  cambio di modello.
- ⚠️ **Limite dichiarato.** L'host è quello della chiamata API. Se il FE chiama l'API su un altro host
  (`VITE_API_URL` assoluto), la porta che combacia è quella dell'host dell'API. L'installazione di oggi passa da
  un ingresso Nginx unico (`FRONTEND_URL`).
- **Fatto il 2026-12-04 (BE/FE, non committato):** il BB, l'header nell'intercettore di `core/api.js`, i test
  (BB, intercettore, login vero con la porta che ha un percorso), le guide e il catalogo.
- **Resta, in due passi:**
  - **P-PERCORSO-2 (FE e installazione):** il FE deve poter girare sotto un prefisso. Proposta qui sotto
    («P-PERCORSO-2 — proposta»), approvata da Tid il 2026-12-04: aspetta la richiesta **R-PORTE-3** al team DB.
  - **R-PORTE-2 — richiesta al team DB: il link dell'invito sulla porta dell'azienda.** Il link parte da
    `FRONTEND_URL` (`InvitoVeste.spedisci`), unico per tutti: il cliente invitato dall'azienda Rossi riceve un
    link che, dopo l'attivazione, lo fa entrare da una porta che non apre la sua veste. Serve sapere **quale
    porta** dell'azienda va nel link. Oggi `anagrafiche.emittenti_fiscali_porte` non dice quale porta è quella
    principale, e un'azienda può averne più d'una accesa. Si chiede: la porta principale dell'azienda (una
    colonna, o una regola dichiarata) e una funzione che la renda, comprensiva di schema (`https://`). Il BE poi
    compone il link dalla porta della veste `CLIENTE` (il fornitore resta su `FRONTEND_URL`). **Nessun ripiego
    BE nell'attesa.**

**P-PERCORSO-2 — proposta (sessione `dev/backend-tid`, 2026-12-04) ✅ approvata da Tid il 2026-12-04.**
- **Il difetto.** Il router nasce con `createWebHistory(import.meta.env.BASE_URL)` (`frontend/src/router/index.js`),
  e la base è `/` perché `vite.config.js` non dichiara `base`. Su `portale.it/rossi/login` il router cerca la rotta
  `/rossi/login`, che non esiste. La porta con percorso, che la guida `emittenti-fiscali` ammette e il login accetta
  (P-PERCORSO), oggi non ha una pagina da aprire.
- **La regola proposta.** Il prefisso è il percorso della **porta** da cui si entra, e lo dice il DB. Le porte sono
  dati: il super admin le apre e le spegne a programma acceso. Perciò il prefisso non si fissa né alla build né
  nella configurazione di Nginx: la pagina lo chiede al boot.
  1. **DB (R-PORTE-3, qui sotto):** la porta che combacia con un indirizzo, con la regola di
     `script.fn_azienda_della_porta` (forma canonica, prefisso a una barra, vince la più lunga). La regola resta
     **una**: il BE non la riscrive, anche se la tabella non ha RLS e potrebbe leggerla.
  2. **BE:** `GET /api/v1/core/porta/`, anonimo e frenato come le altre chiamate anonime. Legge
     `indirizzo_della_richiesta` (l'host della richiesta più `X-Pagina-Percorso`, cioè lo stesso BB del login) e
     rende `{"base": "/rossi/"}`. Senza porta, o con una porta solo host, rende `{"base": "/"}`: è la pagina
     dell'operatore, che non entra da una porta, e qui non è un errore.
  3. **FE:** il router diventa una factory (`creaRouter(base)`); `main.js` chiede la base prima di montare l'app e
     la passa alla factory. Le ripartenze assolute passano dalla base del router e non da `/` scritto a mano:
     `ripartiDalBoot('/')` e il default di `ripartiDalBoot` (`stores/auth.js`, cambio di emittente e di veste).
     Il cliente di Rossi che cambia veste resta sulla porta di Rossi.
  4. **Build e Nginx: niente di nuovo.** Gli asset restano sotto `/assets/` dalla radice dell'host, raggiungibili da
     ogni prefisso dello stesso host. Il `try_files $uri $uri/ /index.html` documentato in `configurazione-django.md`
     serve già `index.html` su `/rossi/…`, e il server di sviluppo di Vite fa lo stesso. Nessuna regola per porta.
- **Perché una chiamata anonima va bene.** Rivela soltanto che un percorso è una porta accesa, cioè ciò che vede
  chiunque apra quell'indirizzo. Non rivela l'azienda né le vesti. Una base sbagliata non apre niente: la porta la
  ricontrolla il DB al login (`script.fn_vesti_della_porta`), e ciò che si vede lo decide la RLS.
- **Il costo.** Una chiamata in più a ogni boot, prima del primo disegno. Niente cache: una scheda che passa a un'altra
  porta ricarica comunque la pagina.
- **Scartate.**
  - Una build per prefisso: una porta nuova chiederebbe un rilascio, cioè un dato che vuole un deploy.
  - Il prefisso iniettato da Nginx (`sub_filter`, un header per `location`): una regola per porta fuori dal codice,
    lo stesso motivo per cui P-PERCORSO ha scartato l'API sotto il prefisso.
  - Il FE che deduce il prefisso dalle rotte che non riconosce (`/rossi/login` → `/rossi` + `/login`): indovina, e
    una rotta sconosciuta diventerebbe un prefisso. Sarebbe anche una seconda copia della regola della porta.
  - Il BE che legge `emittenti_fiscali_porte` con la regola scritta in Python: seconda copia della regola del DB.
- **Limite dichiarato** (quello di P-PERCORSO): la base vale per le porte dello stesso host da cui si serve il FE.
- **Guide** (`scripts/guide_coinvolte.py`, 2026-12-04, sui file del router, di `api.js`, dello store auth, di
  `main.js`, di `request_context.py` e sulle porte):
  - `emittenti-fiscali`: coerente. La porta `portale.it/rossi` e la regola «vince la più precisa» restano quelle;
    la proposta le rende usabili.
  - `architettura-multi-face-auth`: coerente; alla costruzione va aggiunto un paragrafo sulla base presa al boot.
  - `configurazione-django.md` (Nginx): coerente, senza modifiche.
  - Le altre guide dell'elenco citano `emittenti_fiscali`, `soggetti` o `soggetti_ruoli` per ragioni loro: non
    toccate.
- **L'ordine.** Prima il DB (R-PORTE-3), poi BE e FE in un passaggio solo. Nell'attesa non c'è nessun ripiego BE.

**R-PORTE-3 — richiesta al team DB: la porta di un indirizzo.**
- **Cosa si chiede.** Una funzione che dato un indirizzo (host più percorso, com'è arrivato) renda la porta accesa
  che combacia, con la regola di `script.fn_azienda_della_porta`, oppure niente. Basta il **percorso** della porta
  (`/rossi`; `/` per una porta solo host); va bene anche l'indirizzo canonico, se il DB preferisce rendere quello.
  Va chiamata da una sessione senza utente.
- **Una regola sola.** Proposta: `script.fn_azienda_della_porta` legge dalla funzione nuova (o tutte e due da un
  pezzo comune), perché il confronto resti scritto in un posto solo.
- **Cosa fa il BE/FE dopo:** i punti 2 e 3 della proposta qui sopra.
- **Guide da verificare** lato DB: `docs/it/guide/emittenti-fiscali.md` (§ le porte).

**R-PORTE-1 — richiesta al team DB: la lista a catalogo delle porte di un'azienda.**
- **Perché.** Il drawer «Porte del portale» (`frontend/src/amministrazione/components/EmittenteFiscalePorteDrawer.vue`)
  è una lista dentro un drawer, figlia dell'emittente: lo standard è `<ListaConfigurabile>` attraverso la shell
  `ListaConFormInline` + `useDrawerListaConForm`, come `NoteDrawer` e `ArticoloUomDrawer`. Senza una lista a catalogo
  la shell non si può usare, e il registro delle `DataTable` grezze la rifiuta.
- **Cosa si chiede.** Una definizione in `ui.lista_definizione`, codice proposto **`anagrafiche.emittenti_fiscali_porte`**
  (vince la convenzione del catalogo: il codice scelto si riporta qui, è quello che il FE scrive nel `.vue`), con le
  sue colonne in `ui.lista_colonna`:
  - `indirizzo` (la forma canonica, ricercabile, ordinamento di default);
  - `attivo` (stato: il kebab porta «Disattiva/Riattiva»);
  - il campo padre per il filtro dell'azienda, `emittente_soggetto_ruolo_id` (oppure la PK dell'emittente, se il
    catalogo preferisce quella: oggi l'endpoint riceve la PK e risolve il soggetto-ruolo);
  - `id` come chiave di riga.
  La vista o la tabella sorgente la sceglie il DB. Il perimetro emittente e la RLS della tabella restano quelli del
  lotto C; dire nel brief se la lista è `perimetro_emittente` o globale col padre (oggi la legge solo il SUPER_ADMIN).
- **Cosa fa il BE/FE dopo** (non prima: il lato DB resta allineato a ciò che il BE emette oggi):
  - BE: `GET …/emittenti-fiscali/<id>/porte/` diventa la pagina della lista (ricerca e ordinamento dalla whitelist
    del catalogo), come `list_uom_operative_pagina`; POST e PATCH non cambiano;
  - FE: il drawer passa a `ListaConFormInline` + `useDrawerListaConForm`, il form dell'indirizzo in un componente suo,
    uno store di lista col padre; la `DataTable` grezza esce, e `guard:datatable` torna verde.
- **Guide da verificare** lato DB: `docs/it/guide/emittenti-fiscali.md` (dove stanno le porte a video).
- Nota: `test_login_credenziale_db` ha perso `test_operatore_disabilitato_entra_ancora_come_cliente_shop`: con
  `RUOLI_SHOP` vuoto la proprietà non c'è più (torna con D2).

#### 5.10.6 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-VC-1 | Il tipo unico: aggiungere `CLIENTE` e ritirare i due vecchi come `DISABILITATO`, oppure rinominare `CLIENTE_PORTALE` | **Aggiungere e ritirare**: chi manda un nome vecchio riceve un codice che dice perché; un preset solo, `CLIENTE_STANDARD` ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-2 | Il fornitore (D-M8): la sua veste prende l'azienda adesso? | **No, non in questo giro**: `acquisti` non porta l'azienda e ha la RLS spenta, quindi un'azienda sulla veste del fornitore non avrebbe niente con cui confrontarsi. Entra come ricaduta nel §4.1 di `analisi-simmetria-acquisti-vendite`, con l'azienda dei documenti d'acquisto ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-3 | Il perimetro del cliente: «i conti del soggetto con l'azienda della veste», una regola per tutte le policy | **Sì**, col risolutore della riga verso il conto e il ritiro dei modi cliente e shop del risolutore di oggi ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-4 | Le vesti di oggi: una per azienda dei conti del soggetto, l'azienda predefinita senza conti; nella fusione vince la revoca, poi l'accensione | **Sì** ✅ **Tid, 2026-12-03: come proposto.** ⚠️ *Corretta da D-VC-8 (§5.11.5): senza conti la veste non prende l'azienda predefinita, si cancella.* |
| D-VC-5 | Il permesso di gestire una veste cliente chiede anche l'azienda nel perimetro dell'operatore | **Sì**, col guard che prende la veste ✅ **Tid, 2026-12-03: come proposto.** |
| D-VC-6 | La ricevuta in questo giro | **Solo la policy** (sul perimetro dei conti, veste `CLIENTE`); il legame col conto del canale shop resta finché D-M6 non decide ✅ **Tid, 2026-12-03: come proposto.** |

### 5.11 L'analisi critica prima del via (2026-12-03)

Rilettura critica dei §5.8 e §5.10 dopo le decisioni del 2026-12-03, sulla doc auto-generata (`fn_crea_veste_portale`,
`fn_resolve_controparte_sr_id`, `identita_digitali`, `profili_accesso_bindings`, `billing_account`, `ordini`,
`fatture`), sull'archivio (§5.3.6, D-3c-3) e su `PROJECT_CONTEXT`. Tid ha accettato i punti il 2026-12-03 (con la
correzione su B1 e la strada (c) su B3); le proposte con più strade restano domande.

**Verificato e coerente.** Il perimetro sul conto (D-VC-3) non cambia chi vede che cosa: gli ordini portano sia il
soggetto sia il conto, ma `fk_ordini_ba_cliente` (conto, soggetto-ruolo, utility) li tiene coerenti; la fattura
risolve già il cliente dal conto; il subentro crea un conto nuovo (`fn_subentro_cliente` chiude soltanto il
precedente), quindi il subentrante non vede le fatture del cedente.

#### 5.11.1 Il giro «la veste cliente per azienda» (§5.10)

| # | Problema | Proposta | Stato |
| --- | --- | --- | --- |
| A1 | **D-VC-5 chiude la revoca, non la creazione.** Il guard per azienda lo chiamano revoca, togli-revoca e segna-invito; `fn_crea_veste_portale` resta INVOKER e senza guard, e l'`INSERT` dell'app su `identita_digitali` resta aperto fino a dopo l'iscrizione (D-3c-3 b, storia §5.3.6). Dopo il giro l'operatore di X non revoca una veste su Y, ma può crearla, anche accesa: il limite di D-3c-3 diventa trasversale alle aziende | `fn_crea_veste_portale` passa `SECURITY DEFINER` **in questo giro**, col guard che prende la veste (per `CLIENTE`: `TUTTO` sul cliente e l'azienda nel perimetro dell'operatore). L'`INSERT` diretto dell'app resta, dichiarato, fino al passo 3, con la frase del limite riscritta: «anche su un'azienda fuori dal perimetro» | ✅ accettato |
| A2 | **`activate-shop` si rompe nel mezzo.** D-VC-1 ritira `SHOP_CUSTOMER`, che `activate-shop` crea oggi: dall'apply riceve `E_RUOLO_APPLICATIVO_RITIRATO`. E se si adeguasse, la veste prenderebbe l'azienda della porta mentre il conto nato senza operatore va sul gestore globale (`is_default`): perimetro vuoto | **D-VC-7** | ✅ (b), Tid 2026-12-03 |
| A3 | **Il ritiro copre una colonna su due.** L'enum lo usano `identita_digitali.ruolo_applicativo` e `config.profili_accesso_bindings.ruolo_applicativo`; il `CHECK` dei ritirati c'è solo sulla prima (sui bindings c'è solo `chk_profili_accesso_bindings_xor`). Dopo D-VC-1 un binding su `CLIENTE_PORTALE` si inserisce ancora | Il `CHECK` dei ritirati anche su `profili_accesso_bindings`, coi binding 9001 e 9003 portati al preset `CLIENTE_STANDARD`. Entra come **GR-6**: «i bindings accettano ogni valore dell'enum» | ✅ accettato |
| A4 | **La tabella delle porte non ha una forma.** «Un indirizzo, unico senza maiuscole» non basta: D-IS-1-bis ammette «un dominio o un percorso» | Da fissare in costruzione, prima del changeSet: la **forma canonica** (host, host più percorso; porta, `www.`, barra finale) e chi la normalizza (la funzione del DB, una sede sola); chi scrive le righe (un verbo col guard: livello e area); RLS e grant; la classe di storico; i due registri della tabella nuova | ✅ accettato |
| A5 | **Una veste su un'azienda di cui il soggetto non è cliente.** Il §5.10.2 punto 2 toglie il controllo «il soggetto ha un conto con l'azienda» perché nell'iscrizione conto e veste nascono nella stessa transazione: è il caso di un controllo **differito**, non un motivo per toglierlo. Senza, una veste che non vede niente è un dato muto (l'invito sbagliato, D-VC-4 con l'azienda predefinita, il conto spostato nella finestra di correzione) | **D-VC-8** | ✅ sì, Tid 2026-12-03 |

#### 5.11.2 Le decisioni dell'iscrizione (§5.8)

**B1 — il codice fiscale di un altro, corretto da Tid.** Il modulo chiede i dati anagrafici completi (nome, cognome,
data e luogo di nascita, sesso) e il codice fiscale si valida contro quelli: l'errore di battitura e il codice
inventato si fermano lì. Resta il furto d'identità: tutto ciò che il controllo confronta **si ricava dal codice
fiscale stesso**, quindi chi ha il codice di Mario ha anche i dati che lo validano. Il controllo prova la coerenza dei
dati, non che siano di chi scrive. Due fatti per la costruzione:

- la coerenza fra codice fiscale e dati anagrafici oggi ha **una sede sola, e parziale** (residuo in
  `PROJECT_CONTEXT`, «La coerenza tra codice fiscale e sesso ha una sede sola, e parziale»): il modulo dell'iscrizione
  ci si appoggia, quindi entra fra le cose da costruire, prima;
- il danno che resta: un privato «da verificare» riceve una fattura o una ricevuta prima della verifica (D-P6 ferma
  solo la partita IVA), e la finestra di D-P8 si chiude sul soggetto dell'estraneo. → **D-P10**, decisa come proposto (2026-12-03).

**B2 — D-P2 contro il §5.9.2.** D-VA-1 si regge su «X e Y sono soggetti giuridici distinti, ciascuno risponde dei dati
dei suoi clienti»; D-P2 usa un contatto scritto dall'operatore di Y per aprire, senza operatore, un rapporto con X. E
un contatto non è un potere di firma: l'impiegato dell'amministrazione di Rossi Srl, la cui email è fra i contatti,
aprirebbe un conto di Rossi con X. → **D-P11**, decisa come proposto (2026-12-03).

**B3 — verifica e correzione: chi le fa, ora che le vesti sono per azienda.** Il soggetto è uno per l'installazione;
D-P1 (la verifica) e D-P8 (la correzione dell'identificativo) agiscono su di lui senza dire di quale operatore. I due
controesempi: l'operatore di X verifica un soggetto nato dalla porta di Y, e R-2 aggancia da sé anche sulla porta di
Y; l'operatore di X corregge il codice fiscale di un soggetto che è anche cliente di Y, e i conti e gli ordini di Y
cambiano senza che Y lo sappia. → **D-P12**, decisa: **(c)**.

- **La verifica** dice un fatto sulla persona («è lei»), che vale per tutte le aziende: la fa un operatore che ha
  il soggetto in **una** delle sue aziende (un conto del soggetto con un'azienda del suo perimetro).
- **La correzione** dell'identificativo cambia un dato che usano tutte le aziende del soggetto: dentro la finestra di
  D-P8 la fa l'operatore col livello `TUTTO` che ha nel perimetro **ogni** azienda in cui il soggetto ha un conto;
  altrimenti il SUPER_ADMIN, come fuori dalla finestra.
- Scartate: (a) basta una delle aziende per tutti e due i gesti (X corregge l'identificativo che Y stampa); (b)
  servono tutte per tutti e due (la verifica di un cliente condiviso finisce sempre al SUPER_ADMIN).

**B4 — un parametro per due significati (D-P5).** La conservazione delle domande confermate o rifiutate (dati
personali di chi non è, o non è ancora, cliente) era legata al parametro tecnico della pulizia dei token: due
decisioni con due motivi. Proposta: un parametro suo. ✅ accettato.

**Il nome della tabella delle domande** resta `anagrafiche.iscrizioni` (Tid, 2026-12-03): la domanda in attesa, lo
stato, i dati dichiarati; il token sta in `token_monouso` (D-P4).

#### 5.11.3 Il documento

- **C1 — «Che cosa si costruisce» del §5.6.5 è superata in cinque punti** e resta il riferimento della costruzione:
  il token in `iscrizioni` (D-P4: `token_monouso`), le porte (passate al §5.10), «una domanda per porta ed email»
  (D-P7: porta, email, identificativo), R-2 senza D-P1 e D-P2, i pgTAP senza il caso «da verificare». Si riscrive per
  intero prima del via dell'iscrizione; §5.6.2, §5.6.3 e l'«Analisi critica» del §5.6.5, superati, vanno
  nell'archivio. ✅ accettato. ✅ **Fatto il 2026-12-03**: la lista nuova è nel §5.6.5, le parti superate nell'archivio al §5.6-bis.
- **C2 — il lavoro di documentazione del 2026-12-03 si committa prima della costruzione**, così il diff del giro
  resta leggibile. ✅ accettato.

#### 5.11.4 Le guide (`scripts/guide_coinvolte.py`, 2026-12-03)

Sugli oggetti nuovi del punto (`profili_accesso_bindings`, `fn_crea_veste_portale`, `soggetti`), oltre a quelle dei
§5.8.2 e §5.10.4: 11 guide e una nota.

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«L'identificativo fiscale, una volta scritto, non si cambia» | **indietro**, già dichiarata con D-P8; con D-P12 si aggiunge chi corregge dentro la finestra (tutte le aziende del soggetto) e chi verifica |
| [risorse-umane-e-accessi](../../../guide/risorse-umane-e-accessi.md) | **indietro al giro**, già dichiarata (§5.10.4); con A1 la tabella dei verbi dice che `fn_crea_veste_portale` controlla il permesso |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) | contraddetta, come già al §5.10.4 |
| [architettura-permessi-e-autorizzazioni](../../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro al giro**, già dichiarata (§5.10.4); con A3 i bindings rifiutano i valori ritirati |
| `_ultimo-super-admin` | coerente: il guard guarda i bindings di profilo `SUPER_ADMIN`, che il ritiro dei tipi esterni non tocca |
| `automazione-db`, `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test` | coerenti: nominano gli stessi oggetti con regole che il punto non cambia (per `generazione-cliente` e `gestione-dei-contatti` gli esiti del §5.8.2 restano) |

#### 5.11.5 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-VC-7 | `activate-shop` fra l'apply del giro e l'iscrizione: (a) si adegua nel giro (veste `CLIENTE` e conto sull'azienda della porta, senza operatore); (b) si dichiara spento fino all'iscrizione | **(b)**: non siamo in produzione, e (a) costruirebbe adesso, in piccolo, la nascita del cliente senza operatore che l'iscrizione progetta per intero. Il BE toglie la pagina o risponde «registrazione chiusa» ✅ **Tid, 2026-12-03: (b).** |
| D-VC-8 | La veste `CLIENTE` chiede che il soggetto abbia un conto con l'azienda della veste? | **Sì, con un controllo differito** alla fine della transazione (l'iscrizione crea conto e veste insieme). D-VC-4 cambia di conseguenza: un soggetto-ruolo senza conti non riceve una veste sull'azienda predefinita; la sua veste di oggi si cancella (dati di sviluppo). Il conto spostato nella finestra di correzione lascia la veste vecchia senza conti: il controllo guarda la nascita della veste, non il dopo; il caso si scrive come limite nella guida ✅ **Tid, 2026-12-03: sì.** |
| D-P10 | La fattura di un **privato** da verificare | **Si ferma come quella della partita IVA**: la stessa sede di D-P6, senza distinzione di natura. La ricevuta dello shop segue la risposta al punto 1 di D-P8. Altrimenti il limite si dichiara: il codice occupato da un estraneo, dopo la prima fattura, lo libera solo il SUPER_ADMIN ✅ **Tid, 2026-12-03: come proposto.** |
| D-P11 | R-2 sulla porta di X per un soggetto cliente solo di Y | **Il privato** si aggancia da sé, come in D-P2 (contatto e titolare coincidono); **la partita IVA** diventa `RICHIESTA` all'operatore di X: un contatto non prova il potere di aprire un rapporto per la società ✅ **Tid, 2026-12-03: come proposto.** |
| D-P12 | Chi verifica e chi corregge l'identificativo | **(c)**: la verifica un operatore con il soggetto in una delle sue aziende; la correzione nella finestra chi ha `TUTTO` e tutte le aziende del soggetto, altrimenti il SUPER_ADMIN ✅ **Tid, 2026-12-03: (c).** |

### 5.12 La seconda analisi critica prima del via (2026-12-03)

Rilettura del §5.10 corretto dal §5.11, fatta sul catalogo di dbdev e non sul testo del brief: i lettori di
`identita_digitali` (`pg_proc.prosrc`), le sue FK entranti, trigger e indici, le 34 policy della controparte
(`pg_policies`), `vw_accessi_altri`, `fn_stato_veste`, `fn_accendi_veste`, `fn_veste_di_riferimento`,
`fn_has_identita_attiva`, `fn_get_profili_accesso_applicabili`, la forma di `config.token_monouso`, il registro
`dbops.storico_scope_policy`, le tabelle col conto e la RLS spenta. `scripts/guide_coinvolte.py` sugli oggetti nuovi
della rilettura (`vw_accessi_altri`, `fn_stato_veste`, `fn_accendi_veste`, `token_monouso`, `fn_crea_veste_portale`):
le tre guide già nei §5.10.4 e §5.11.4, esiti alla fine.

**Verificato e coerente.** Le 34 policy sono 22 del cliente, 10 dello shop e 2 del fornitore, come scritto, e ogni
riga del cliente arriva a un conto (le note solo per `FATTURA` e `ORDINE_VENDITA`: le altre famiglie oggi il cliente
non le vede, `ELSE false`). Le vesti esterne non portano profili personali (`E_PROFILO_PERSONALE_SOLO_OPERATORE`),
quindi i permessi del cliente vengono solo dal preset per tipo: la fusione in `CLIENTE_STANDARD` non li mescola fra
aziende. La credenziale la toccano solo verbi del SUPER_ADMIN (`fn_blocca_credenziale`, `fn_sblocca_credenziale`,
`fn_elimina_credenziale`, il secondo fattore) o della persona stessa: «una credenziale per persona, più vesti» regge
senza un'azienda. Il cambio di tipo di una veste revocata e la sua cancellazione passano al proprietario della
tabella (`trgfn_identita_digitali_guard_revoca`): il changeSet di D-VC-4 li può fare.

| # | Problema | Proposta | Stato |
| --- | --- | --- | --- |
| E-1 | **D-VC-5 chiude il gesto, non la lettura.** `identita_digitali` non ha la RLS, e il registro dello storico lo dice («nessun perimetro da congelare; quando entrerà in RLS il modo andrà dichiarato»). `vw_accessi_altri` è una riga per credenziale con le vesti di **tutte** le aziende, e lo stato della credenziale è il migliore fra tutte (Mario acceso su Y è «attivo» anche per X). La scheda accessi del cliente legge la tabella. Dopo il giro l'operatore di X non revoca la veste su Y, ma la vede, col suo stato e la scadenza dell'invito: contro il motivo di D-VA-1, «ciascuno risponde dei dati dei suoi clienti» | **D-VC-9** | ✅ (a), Tid 2026-12-03 |
| E-2 | **La regola «quali vesti apre questa porta» finirebbe nel BE.** Il §5.10.5 chiede al BE di offrire al login le vesti `CLIENTE` dell'azienda della porta, ma il DB non ha una funzione che le dica: `fn_has_identita_attiva` e `fn_veste_di_riferimento` vanno per credenziale e tipo, senza azienda. La tabella delle porte, in questo giro, avrebbe come solo lettore il BE | Un building block del DB, `script.fn_vesti_della_porta(auth_user_id, indirizzo)`: risolve l'azienda dalla porta (A4) e rende le vesti utilizzabili di quell'azienda. Il login «per chi» e il controllo della veste scelta lo chiamano; il BE non filtra da sé. `fn_has_identita_attiva(…, 'CLIENTE')` resta «ha una veste cliente da qualche parte» e lo si scrive | ✅ accettato, Tid 2026-12-03 |
| E-3 | **A1 senza una madre.** A1 mette il guard dell'operatore dentro `fn_crea_veste_portale`. Ma una veste nasce anche **senza operatore**: la conferma dell'iscrizione (anonima, D-IS-3) e `fn_provisiona_dati_di_sviluppo`. Col guard nell'unica funzione, il giro dell'iscrizione dovrebbe riscriverla subito dopo: due giri sulla stessa funzione, a pochi giorni | Nello stesso giro, la forma di D-QBE3 (b) per la credenziale: una **madre** della veste, senza `EXECUTE` per l'app e senza guard (controlla gli argomenti; D-VC-8 sta nel suo trigger), e il **verbo dell'invito** `SECURITY DEFINER` che chiama il guard e poi la madre. La conferma dell'iscrizione e i dati di sviluppo chiameranno la madre | ✅ accettato, Tid 2026-12-03 |
| E-4 | **Una garanzia ritirata non censita: il token dell'invito punta alla veste nel JSON.** `token_monouso.meta` porta `identita_id` e `ruolo_applicativo` (tipi `ATTIVAZIONE_PORTALE_CROSS`, `ATTIVAZIONE_SHOP_CROSS`), senza FK. Lo leggono `fn_stato_veste` (l'invito pendente) e il BE, che passa il tipo a `fn_accendi_veste(…, p_vesti)`. Con D-VC-4 una veste fusa scompare e il suo token pendente punta al nulla; con D-VC-1 un token che dice `SHOP_CUSTOMER`, passato come filtro, fa rendere `false` a `fn_accendi_veste`: l'invito non si accetta più | **GR-7** nel §5.10.3: «il token dell'invito punta a una veste che esiste, del tipo scritto nel token». Il changeSet di D-VC-4 porta i token della veste fusa sulla superstite e il tipo a `CLIENTE`, oppure li segna usati (dati di sviluppo; si sceglie in costruzione). Alla richiesta BE/FE: i due tipi di token e chi legge `meta.ruolo_applicativo`. Il legame nel JSON lo chiude D-P4, nel giro dell'iscrizione: `identita_id` diventa una colonna con la FK | ✅ accettato, Tid 2026-12-03 |
| E-5 | **Il censimento dei tipi conta chi li scrive, non chi li riceve.** Le dieci funzioni del §5.10.1 nominano i tipi nel corpo; `fn_accendi_veste`, `fn_has_identita_attiva`, `fn_veste_di_riferimento`, `fn_get_profili_accesso_applicabili` li ricevono dal chiamante, che è il BE | Lato DB non cambiano. La richiesta al BE/FE (§5.10.5) nomina le quattro funzioni: ogni chiamata che passa un tipo di veste del cliente passa `CLIENTE` | ✅ accettato, Tid 2026-12-03 |
| E-6 | **Il fornitore sulla porta di un'azienda.** D-VC-2 lascia la veste del fornitore senza azienda, mentre la porta diventa per azienda: il giro non dice quali vesti del fornitore la porta offre | `fn_vesti_della_porta` (E-2) rende anche le vesti `FORNITORE_PORTALE`, senza filtro d'azienda, come limite dichiarato di D-VC-2 fino al §4.1 di `analisi-simmetria-acquisti-vendite` | ✅ accettato, Tid 2026-12-03 |
| E-7 | **D-P12 parla delle «aziende» di un operatore, che il modello non ammette.** `config.user_emittenti_fiscali` ha `UNIQUE (auth_user_id)`: un operatore lavora per un'azienda sola, il SUPER_ADMIN passa da `fn_is_super_admin`. D-P12 (c) resta giusta, ma il guard va scritto sul modello vero | Il testo di D-P12 nella costruzione: la verifica la fa un operatore la cui azienda ha un conto del soggetto; la correzione nella finestra la fa l'operatore col `TUTTO` solo se **tutti** i conti del soggetto sono della sua azienda, altrimenti il SUPER_ADMIN. Il controllo d'azienda è quello canonico dello scope emittente, come in D-VC-5 | ✅ accettato, Tid 2026-12-03 |

**Fuori dal giro, segnalato a Tid.** Le tabelle col conto che l'app legge con la RLS spenta sono tre:
`emittenti_fiscali_billing_account` e `resellers_billing_account` (legami), e `pagamenti.sepa_mandati`, che porta
`iban_snapshot` e `intestatario_snapshot`. Il perimetro del cliente per azienda (D-VC-3) vale sulle tabelle con la RLS:
quella dei mandati, oggi, la leggerebbe qualunque sessione dell'app, di cliente o di operatore di qualunque azienda. È
già un «pezzo di modello orfano» in `brief-incassi-riconciliazione-rate-promemoria` §3.5: non entra in questo giro.

**D-VC-9 (Tid):** chi vede le vesti `CLIENTE` di un'azienda?

| Strada | Che cosa è | Contro |
| --- | --- | --- |
| **(a) La RLS dello scope emittente sulle vesti `CLIENTE`** | l'operatore vede le vesti della sua azienda; `OPERATORE` e `API_CLIENT` restano visibili come oggi; il SUPER_ADMIN tutto. `vw_accessi_altri` mostra solo le vesti visibili, e lo stato della credenziale si calcola su quelle; la riga del registro dello storico dichiara il modo, sulla colonna dell'azienda | una tabella in più nella RLS, e la vista per credenziale che cambia forma per chi non è SUPER_ADMIN |
| **(b) Limite dichiarato** | la lettura resta aperta, solo il gesto è per azienda | X vede gli accessi che Y ha concesso ai suoi clienti |

**Proposta: (a).** Il motivo, sul modello: con D-VA-1 la veste è un accesso concesso da un'azienda, cioè un dato
dell'azienda come il conto, e il conto è già nel perimetro dell'operatore. La riga del registro dello storico è stata
scritta proprio per questo momento. ✅ **Tid, 2026-12-03: (a).** Le garanzie che ritira sono la GR-8 del §5.10.3.

✅ **Tid, 2026-12-03: E-2 … E-7 come proposto.** Entrano nel §5.10.2 (la nota in testa) e, per E-7, nella costruzione
dell'iscrizione (D-P12); E-5 nella richiesta al BE/FE.

**Le guide** (`scripts/guide_coinvolte.py`, 2026-12-03): `risorse-umane-e-accessi` (**indietro al giro**, già
dichiarata; in più con E-1 la lista «Altri accessi» per azienda, con E-4 l'invito pendente), `architettura-multi-face-auth`
(contraddetta, già dichiarata; con E-2 il login per porta passa da una funzione del DB),
`architettura-permessi-e-autorizzazioni` (**indietro al giro**, già dichiarata; con E-1 la veste entra nello scope
emittente).

### 5.13 La costruzione del giro «la veste cliente per azienda» (via di Tid, 2026-12-03)

Range dato da Tid: da `20261203-21` (il `-07 … -18` è del giro dei metadati di `anagrafiche`, scheletri
dell'altra sessione). ⚠️ Quel giro ha uno scheletro `20261203-15-replace-funzioni-veste-commenti-al-presente`: le
funzioni della veste che questo giro riscrive (`trgfn_identita_digitali_guard_coerenza`,
`trgfn_identita_digitali_guard_revoca`, poi `fn_crea_veste_portale`, `fn_guard_gestione_veste` e i tre verbi) hanno
qui il loro `COMMENT` al presente, e su un database nuovo il nostro numero viene dopo e vince. L'altra sessione non
li riscrive, o li riscrive partendo dal nostro testo: va detto prima del suo `-15`.

I lotti, in ordine di changeSet. Il giro si applica **tutto insieme**: fra un lotto e l'altro il database è a metà
(i pgTAP dei tipi vecchi sono rossi finché il lotto G non li porta).

| Lotto | Che cosa | ChangeSet | Stato |
| --- | --- | --- | --- |
| A | Il tipo `CLIENTE`; l'azienda sulla veste; il guard di coerenza (ritirati, azienda solo e sempre per `CLIENTE`); il segno della revoca per quaterna; la conversione delle vesti di oggi (D-VC-4 corretta da D-VC-8, coi token, E-4); l'indice per quaterna e i `CHECK`; il BB «i conti di un soggetto-ruolo con un'azienda»; il controllo differito di D-VC-8; i due codici nuovi | `-21` … `-27` | ✅ applicato da Tid su dbdev il 2026-12-03 (sotto) |
| B | Il perimetro sul conto (D-VC-3): il perimetro della veste dal BB del lotto A, il risolutore della riga verso il conto, le 22 policy del cliente riscritte, il ritiro delle 10 shop, dei modi cliente e `*_shop` del risolutore e di `fn_scope_note_shop_perimetro`; `fn_scope_ba_ownership` e `fn_scope_note_cliente_perimetro` sui pezzi nuovi; la ricevuta (D-VC-6) | `-28` … `-35` | ✅ applicato da Tid su dbdev il 2026-12-04 |
| C | La porta (A4: forma canonica, chi scrive, RLS, storico, registri) e `script.fn_vesti_della_porta` (E-2, E-6) | `-36` … `-42` | ✅ applicato da Tid su dbdev il 2026-12-04 |
| D | Il permesso (D-VC-5): `fn_guard_gestione_veste` sulla veste, i tre verbi; la madre della veste e il verbo dell'invito (E-3, A1); `fn_provisiona_dati_di_sviluppo` | `-43` … `-52` | ✅ applicato da Tid su dbdev il 2026-12-04, doc auto-generata rigenerata |
| E | Le vesti sotto la RLS dello scope emittente (D-VC-9 a), col censimento di GR-8; `vw_accessi_altri`; il registro dello storico | `-53` … `-56` | ✅ applicato da Tid su dbdev il 2026-12-04 |
| F | Il preset `CLIENTE_STANDARD` e i binding (A3, GR-6), coi CSV; il `CHECK` dei ritirati sui binding in `90_end` | `-57`, `-58` | ✅ applicato da Tid su dbdev il 2026-12-04 |
| G | I pgTAP: i 54 dei tipi del cliente e i 10 del fornitore censiti, e quelli nuovi; prova sullo scratch, poi l'apply di Tid | `-59`, `-60`, `-61`, `-62`, `20261204-04`, `20261204-05` (fixture e correzioni), poi i pgTAP | G1 … G6 fatti il 2026-12-04 (sotto), tutto applicato; restano la corsa di Tid sul G5 e G6, e il G7 |
| H | Le guide del §5.10.4 e del §5.12, la richiesta al team BE/FE del §5.10.5 | — | la richiesta: ✅ consolidata il 2026-12-04, anticipata (Tid); le guide da scrivere |

**Lotto A, la prova (2026-12-03, scratch `zeroerp_ruoli`, in `ROLLBACK`).** `-22`, `-23`, `-24`, `-26`, `-27` insieme:
eseguiti per intero, catalogo identico dopo. `-21` da solo: eseguito. `-25` (la conversione, l'indice e i `CHECK`)
**non si prova nella stessa transazione di `-21`**: PostgreSQL non lascia usare un valore d'enum aggiunto nella
transazione che lo aggiunge (in Liquibase `-21` si chiude da solo prima). Serve `CLIENTE` già confermato sul database
della prova: o Tid applica il solo `-21` (su dbdev la conversione si prova sui dati di sviluppo, in `ROLLBACK`), o un
clone usa-e-getta dello scratch, che chiede l'utente `postgres`. Decide Tid. ✅ **Tid, 2026-12-03: applica il solo `-21` su dbdev**; poi la
sessione DB prova `-22 … -27` su dbdev in `ROLLBACK`, sulle vesti di sviluppo. Il commit della documentazione (C2) si fa
insieme al giro, non prima (Tid, 2026-12-03).

Trovato provando: `%TYPE[]` non è sintassi in firma, né nel `RETURNS` né negli argomenti (solo nel `DECLARE`): `-26`
ritorna `bigint[]`, e i perimetri del lotto B prendono `bigint[]` con la ragione accanto.

**Lotto A, l'apply (Tid, 2026-12-03, dbdev).** Applicati `-21 … -27`. Le vesti dopo la conversione: 80 `OPERATORE`, 1
`FORNITORE_PORTALE`, 5 `CLIENTE`, tutte con l'azienda; nessun tipo ritirato; l'indice per quaterna e i due `CHECK` ci
sono. Restano i due indici dell'`OPERATORE` e dell'`API_CLIENT` (`uq_identita_digitali_auth_user_ruolo_attivo`,
`uq_identita_digitali_sr_ruolo_attivo`): non toccano il cliente, ma il loro COMMENT nomina ancora l'indice vecchio →
lotto E, coi COMMENT della tabella.

**Lotto B, che cosa è (2026-12-03).**

| ChangeSet | Che cosa |
| --- | --- |
| `-28` | `script.fn_get_identita_ba_perimetro(identità)`: i conti della veste `CLIENTE` utilizzabile, dal BB del `-26`; `NULL` = nessuno. `SECURITY DEFINER`, così il perimetro non dipende dalla RLS delle vesti (lotto E) |
| `-29` | `script.fn_scope_ba_perimetro(perimetro, conto)`: il confronto per riga, puro e incorporato |
| `-30` | `script.fn_resolve_controparte_ba_id(modo, chiave)`: il conto della riga dalla testata (`fattura`, `fattura_sdi`, `ordine`, `ordine_riga`), `DEFINER` come il predecessore |
| `-31` | `fn_scope_note_cliente_perimetro` con la firma sui conti (`bigint[]`), accanto alla vecchia |
| `-32` | 23 policy (le 22 del cliente e la ricevuta, D-VC-6) col cancello `'CLIENTE'` e il perimetro dei conti, ognuna col COMMENT al presente; le 9 policy `SHOP_CUSTOMER` rimaste tolte (GR-1). Generato dal testo vivo, con una mappa policy per policy e il controllo del secondo argomento di oggi |
| `-33` | `fn_scope_ba_ownership` sui pezzi nuovi; la descrizione di `BA_OWNERSHIP` nel CSV di `scope_policy` |
| `-34` | il ritiro di `fn_resolve_controparte_sr_id` (nessun chiamante: il fornitore passa le colonne), della firma vecchia delle note e di `fn_scope_note_shop_perimetro`; le preCondition guardano policy e corpi, perché un corpo a stringa non lascia dipendenze |
| `-35` | i COMMENT rimasti indietro: `canale_origine` del conto (lo scrive anche il `-07` dell'altra sessione, qui viene dopo), il soggetto della ricevuta, `vw_fatture_scadenze_lista` (riscritto per intero al presente), due policy dell'operatore che spiegano perché il cliente non le ha, il perimetro del fornitore |

**La prova del lotto B (dbdev, in `ROLLBACK`, coi `-21 … -27` applicati).** `-28 … -35` eseguiti per intero, catalogo
identico dopo; una firma sola per nome; 23 policy col cancello `CLIENTE`, nessuna coi tipi vecchi. Il comportamento:
su dbdev il proprietario non entra nel ruolo dell'app, e `FORCE` farebbe girare sotto la policy del conto anche le
`DEFINER` che lo leggono. Si è provato il **predicato vivo** di ogni policy (`pg_policies.qual`, dopo il `-32`) come
`WHERE`, con le GUC di ciascuna delle 5 vesti `CLIENTE`, contro l'atteso scritto a parte coi join (i conti del soggetto
con l'azienda, senza i building block): 125 confronti uguali, 34 con righe; la GUC col tipo vecchio e un'identità
`OPERATORE` col cancello `CLIENTE` non vedono niente. È un controesempio sui dati di sviluppo, non la prova della
regola: quella è dei pgTAP del lotto G. Guardrail (forme, COMMENT al presente, letterali, `runOnChange`, preCondition
sul seed) verdi sui file dei lotti A e B.

**Il lotto B lascia agli altri lotti:**

- **G (pgTAP):** i presidi `script/test-policy-funzioni-cost-v1` (`fn_scope_ba_perimetro` nell'elenco delle misurate
  economiche, con la sua misura) e `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` (la regex del perimetro
  prende `ba`; il test 4 guarda `fn_get_identita_ba_perimetro`); i pgTAP che esercitano i pezzi ritirati o i tipi vecchi
  nelle policy: `script/test-fn-resolve-controparte-sr-id-v1` (si ritira, con `hasnt_function`),
  `script/test-fn-scope-ba-ownership`, `script/test-fn-get-identita-sr-perimetro-v1`, `script/test-fn-veste-utilizzabile-v1`,
  `rls/test-fn-scope-ba-ownership-ruolo-aware`, `rls/test-rls-policies-20260420-structure`, `rls/test-rls-policies-structure`,
  `rls/test-rls-clienti`, `rls/test-rls-cliente-perimetro-ordini-v1`, `rls/test-rls-fatture-residuo`,
  `rls/test-rls-commesse-satelliti`; i nuovi: il perimetro per azienda (il conto di X non si vede dalla veste su Y; il
  conto spostato nella finestra di correzione passa da una veste all'altra), il risolutore del conto, la ricevuta.
- **H (guide):** `contratto-guc-app` è **indietro** (i tipi vecchi alle righe del cancello e la tabella dei perimetri);
  `architettura-multi-face-auth` (già dichiarata contraddetta) per il perimetro sui conti; `gestione-dei-pagamenti`
  coerente (nomina la vista, non le vesti).
- **Richiesta BE/FE (§5.10.5):** il middleware imposta `app.ruolo_applicativo = 'CLIENTE'` (fino ad allora una sessione
  cliente non vede niente, ed è il motivo per applicare il giro tutto insieme); i commenti che nominano
  `fn_resolve_controparte_sr_id` e `fn_scope_ba_ownership` coi tipi vecchi (`vendite_service.py`, `config/models.py`).

**Lotto C, la forma fissata in costruzione (A4, 2026-12-04).**

| Punto di A4 | Come è costruito | Perché |
| --- | --- | --- |
| la forma canonica | un host, o un host più un percorso: minuscolo; senza schema, query e frammento; host senza porta TCP, senza punto finale e senza `www.`; percorso senza barre doppie, barra finale e segmenti `.` `..`; al massimo 255 caratteri. Un nome internazionale arriva in punycode, come nell'intestazione `Host` | `www.x.it` e `x.it` sono la stessa porta per chi la scrive; la porta TCP cambia fra sviluppo e produzione, non l'azienda |
| chi normalizza | `script.fn_porta_indirizzo_canonico`, una sede: la usano il `CHECK` della tabella («già canonico»), i verbi e il risolutore | chi scrive e chi cerca confrontano nella stessa forma; la forma minuscola rende l'unicità senza maiuscole senza un indice su `lower()` (linee-guida-sql §8.5) |
| chi scrive | due verbi `SECURITY DEFINER` del **super admin** (`script.fn_guard_super_admin`): `anagrafiche.fn_crea_porta_emittente`, `anagrafiche.fn_modifica_porta_emittente` (indirizzo e accensione). Nessun verbo cancella: la porta si spegne e tiene il suo indirizzo. L'azienda non cambia (lucchetto del framework) | A4 diceva «livello e area»: la porta è un dato dell'azienda come le utilities e gli operatori, che scrive il super admin (guida `emittenti-fiscali`, «Chi fa che cosa»); un livello su un'area darebbe la porta a un operatore |
| RLS e grant | nessuna RLS; all'applicazione solo `SELECT` (le tre sedi di §11.8: `90_end/20261203-42`, il loop dei grant, il provisioning) | un indirizzo non è un dato del cliente, e la madre `emittenti_fiscali` non è in RLS (§10.1) |
| storico | classe `C` (`storico_set_storicizza.csv`), mappa dello scope `NESSUNO` (`storico_scope_policy.csv`, id 183) | la porta è un dato deciso: chi l'ha spostata e quando conta |
| il risolutore | `script.fn_azienda_della_porta(indirizzo)`: la porta accesa uguale all'indirizzo della richiesta o suo prefisso fino a una barra, la più lunga | il BE passa l'indirizzo della richiesta com'è; una porta per percorso (`x.it/rossi`) e una per host (`x.it`) convivono |
| la porta sconosciuta | `fn_vesti_della_porta` solleva `E_PORTA_NON_TROVATA` (porta sconosciuta, spenta o senza forma); nessuna veste è un elenco vuoto | il login distingue «questo indirizzo non è una porta» da «non hai accesso» |

**Lotto C, che cosa è.**

| ChangeSet | Che cosa |
| --- | --- |
| `-36` | `script.fn_porta_indirizzo_canonico(text)`: la forma canonica, `IMMUTABLE` |
| `-37` | `anagrafiche.emittenti_fiscali_porte`: azienda (`emittente_soggetto_ruolo_id`, FK verso `emittenti_fiscali`), indirizzo unico e canonico, `attivo`, `tx_id` e audit; indice sulla FK |
| `-38` | `script.fn_azienda_della_porta(indirizzo)`: l'azienda della porta accesa che combacia, `BEGIN ATOMIC` |
| `-39`, `-40` | i due verbi del super admin; codici `E_PORTA_INDIRIZZO_NON_VALIDO`, `E_PORTA_INDIRIZZO_OCCUPATO` |
| `-41` | `script.fn_vesti_della_porta(auth_user_id, indirizzo)`: le vesti utilizzabili `CLIENTE` sull'azienda della porta e `FORNITORE_PORTALE` (E-6); `SECURITY DEFINER`, perché chi entra non ha una veste e le vesti del cliente andranno sotto RLS (lotto E); codice `E_PORTA_NON_TROVATA` |
| `-42` | `90_end`: all'applicazione solo `SELECT` sulla tabella; con le altre due sedi (elenco `v_tabelle_sola_lettura_app` del loop `20260205-41`, blocco del provisioning) |
| CSV | i tre codici e i messaggi (1594-1596), lo storico in classe `C`, la mappa dello scope `NESSUNO`, il lucchetto sull'azienda della porta |

**La prova del lotto C (dbdev, in `ROLLBACK`).** `-36 … -42` eseguiti per intero, catalogo identico dopo. La forma
canonica su 19 casi (forme buone, schema, `www.`, porta TCP, barre, query; spazi, credenziali, trattini, `..`,
caratteri non ASCII, vuoto): nessuno sbagliato, e la forma è idempotente. Il `CHECK` rifiuta un indirizzo non
canonico scritto dal proprietario. I verbi: rifiutati senza super admin (`E_PERMESSO_NEGATO`), con l'indirizzo
occupato da una porta accesa o spenta, senza forma, con l'azienda mancante o inesistente (la FK); la modifica spegne
e cambia indirizzo. Il risolutore: uguale, prefisso a una barra, la più lunga, `x/devbx` che non va su `x/devb`, la
spenta che lascia la più corta. Le vesti della porta, contro le vesti di dbdev lette a parte: il cliente vede la sua
veste solo dalla porta della sua azienda, il fornitore da ogni porta, l'operatore e la credenziale `NULL` niente, la
porta sconosciuta `E_PORTA_NON_TROVATA`. La postura: `SELECT` sì, `INSERT`, `UPDATE`, `DELETE` no. Il lucchetto
sull'azienda non si prova qui: lo monta la convergenza del framework. Guardrail (forme, COMMENT al presente,
letterali, `runOnChange`, preCondition sul seed, timestamp, DDL sui trigger, grant ai ruoli batch) verdi;
`plpgsql_check` pulito dopo aver tolto `STABLE` da `fn_vesti_della_porta`, che solleva.

**Il lotto C lascia agli altri lotti:**

- **G (pgTAP):** la postura della tabella (lo stampo di §11.8: `has_table_privilege` e `UPDATE … WHERE false` come
  app); la forma canonica (i casi della prova); i verbi (super admin, occupato anche da spenta, lucchetto
  sull'azienda); il risolutore (la più lunga, la spenta); `fn_vesti_della_porta` costruendo vesti su due aziende,
  un fornitore e un operatore (regola zero: nessun dato di sviluppo); `test-storico-scope-policy-v1` e
  `test-definer-senza-public-v1` fra i presidi della prova.
- **H (guide):** `emittenti-fiscali` (già dichiarata indietro, §5.10.4): una sezione sulle porte, «Chi fa che
  cosa» e il modello in sintesi; `architettura-multi-face-auth`: il login per porta.
- **Richiesta BE/FE (§5.10.5):** il login passa l'indirizzo della richiesta a `fn_vesti_della_porta` e traduce
  `E_PORTA_NON_TROVATA`; la pagina del super admin delle porte, coi due verbi e i due codici; nessun DML diretto
  sulla tabella.

**Lotto D, che cosa è (2026-12-04).**

| ChangeSet | Che cosa |
| --- | --- |
| `-43` | `anagrafiche.fn_guard_gestione_veste(utente, tipo, azienda)`: per la veste `CLIENTE` livello `TUTTO` sul cliente **e** l'azienda nel perimetro di chi agisce (`script.fn_scope_ef_whitelist_via_sr`, il controllo canonico; fuori: `E_SCOPE_EMITTENTE`); fornitore e operatore come prima. Prende la terna e non l'id della veste: l'invito lo chiama prima che la veste nasca |
| `-44`, `-46` | `fn_revoca_veste`, `fn_segna_invito_inviato`: leggono l'azienda della veste e la passano al guard |
| `-45` | `fn_togli_revoca_veste`: il guard per azienda, e il segno si toglie per **quaterna** (con l'azienda), come il guard della revoca lo legge dal `-24`. Prima la terna: il nuovo invito su X toglieva la revoca anche su Y (GR-4, trovato costruendo) |
| `-47` | il ritiro della firma per tipo del guard; la preCondition guarda i corpi |
| `-48` | la madre `anagrafiche.fn_crea_veste(credenziale, ruolo, tipo, azienda, attivo)`: `CLIENTE` o `FORNITORE_PORTALE`, controlla solo gli argomenti; il resto i guard della tabella (D-VC-8 a fine transazione). INVOKER |
| `-49` | il verbo dell'invito `anagrafiche.fn_invita_veste(credenziale, ruolo, tipo, azienda)`: il guard, poi la madre con la veste spenta. DEFINER. L'azienda la passa il BE (l'azienda di lavoro dell'operatore) |
| `-50` | `fn_provisiona_dati_di_sviluppo`: le vesti `CLIENTE` di `dev.portale1`, `dev.portale2`, `dev.multiveste` sull'azienda DEVA, ritrovate per quaterna, nate dalla madre |
| `-51` | il ritiro di `fn_crea_veste_portale` (regola del 2: madre più verbo) |
| `-52` | `90_end`: la madre senza `EXECUTE` per l'app e `PUBLIC`; con le altre due sedi (`v_fn_riservate` del loop `20260205-41`, il blocco «la porta sulle funzioni» del provisioning) |

**La prova del lotto D (dbdev, in `ROLLBACK`).** `-43 … -52` eseguiti per intero, catalogo identico dopo; una firma
per nome; le preCondition di `-47` e `-51` rilette dopo i changeSet che le soddisfano: 0. La madre: `EXECUTE` no
all'app e a `PUBLIC`, il verbo sì. L'invito: `dev.emittente` (`TUTTO`, whitelist su DEVA) invita su DEVA e la veste
nasce spenta; su DEVB `E_SCOPE_EMITTENTE`; senza azienda e con `dev.lettura` rifiutato. La revoca e l'invito segnato
di una veste su DEVB da `dev.emittente`: `E_SCOPE_EMITTENTE`; su DEVA passa. Il super admin con l'azienda di lavoro
DEVB non tocca la veste su DEVA (la regola dell'azienda attiva della canonica). La quaterna: con due vesti dello stesso
cliente revocate su DEVA e DEVB, il nuovo invito su DEVA toglie solo il segno di DEVA. Il fornitore resta al livello
sul fornitore. `fn_provisiona_dati_di_sviluppo` riallinea tutto senza vesti nuove (8 prima, 8 dopo). I trigger
differiti non scattano in una prova che finisce in `ROLLBACK`: il conto con l'azienda (D-VC-8) lo provano i pgTAP.
Guardrail verdi (le forme dopo la ragione di `radice_id`, come nel `20261127-40`); `plpgsql_check`: solo i sei
avvisi che `fn_provisiona_dati_di_sviluppo` ha già.

⚠️ **Per l'altra sessione** (giro dei metadati di `anagrafiche`): lo scheletro `20261203-11` scrive il COMMENT di
`fn_crea_veste_portale` e ne pretende l'esistenza nella preCondition. Da zero gira prima del `-51` e passa; su dbdev è applicato dal
2026-12-03, prima del `-51`: nessun conflitto (letto in `databasechangelog` il 2026-12-04). Resta da dire all'altra
sessione che il COMMENT di una funzione ritirata non va riscritto se il file si rigenera.

**Il lotto D lascia agli altri lotti:**

- **G (pgTAP):** il guard per azienda (operatore di X su una veste di Y, super admin con l'azienda di lavoro, fornitore);
  la quaterna di `fn_togli_revoca_veste`; la madre (argomenti, D-VC-8 al `COMMIT`, postura come
  `fn_crea_auth_user`); il verbo dell'invito; i 16 pgTAP che chiamano `fn_crea_veste_portale` passano alla madre
  (o a `dbops.fn_pgtap_imposta_veste`).
- **H (guide):** `risorse-umane-e-accessi` (l'invito per azienda, la revoca per quaterna), `architettura-permessi-e-autorizzazioni`
  (il permesso sulla veste guarda l'azienda).
- **Richiesta BE/FE (§5.10.5):** `portale_repository.create_identita_portale` chiama `anagrafiche.fn_invita_veste`
  con l'azienda di lavoro dell'operatore (non più `fn_crea_veste_portale`, ritirata; il ramo «lo shop la crea accesa»
  è `activate-shop`, spento); il BE traduce `E_SCOPE_EMITTENTE` sulla revoca, sul nuovo invito e sull'invito segnato.

**Lotto E, il censimento di GR-8 (2026-12-04, `pg_get_functiondef` su dbdev).** 45 funzioni INVOKER nominano le
vesti, più 6 viste; le DEFINER non passano dalla policy (nessun `FORCE`).

| Esito | Oggetti | Perché |
| --- | --- | --- |
| **non ne dipendono**: leggono solo vesti `OPERATORE` o `API_CLIENT`, che restano visibili | `fn_applica_crea_operatore`, `fn_crea_risorsa_umana`, `fn_applica_crea_utente_tecnico`, `fn_check_operatore_invitabile`, `fn_get_auth_user_id_for_risorsa_umana`, `fn_get_uo_id_for_user`, `fn_get_setup_status`, `fn_get_operatore_detail`, `fn_get_user_profile`, `fn_is_super_admin_account`, `fn_identita_super_admin_senza_scadenza`, `fn_check_ultimo_super_admin_attivo`, `fn_scope_identita_processo`, i guard dell'ultimo super admin (vesti, risorse umane, credenziali), `trgfn_risorse_umane_guard_identita_attiva`, `trgfn_risorse_umane_sync_auth_user_active`, `trgfn_profili_accesso_bindings_guard_coerenza`, `vw_accessi_sistema`, le viste `dbops` senza `security_invoker` | la policy `rls_identita_digitali_non_cliente` |
| **non ne dipendono**: leggono la veste di chi agisce | `fn_get_profili_accesso_applicabili`, `fn_veste_di_riferimento`, `fn_has_identita_attiva`, `ui.fn_lista_colonne_livello` | la policy `rls_identita_digitali_self_ownership` |
| **non ne dipendono**: leggono vesti con l'azienda della riga che passa | `trgfn_identita_digitali_guard_revoca` (la quaterna), `trgfn_identita_digitali_guard_coerenza` | chi scrive la riga l'ha nel perimetro (`WITH CHECK`); la revoca resta INVOKER perché distingue il proprietario |
| **decidono su tutte le vesti: `SECURITY DEFINER`** (`-53`) | `fn_sync_auth_user_is_active` (e con lei i tre trigger di sincronizzazione e `fn_sync_auth_user_expired`), `trgfn_soggetti_sync_auth_user_active`, `trgfn_identita_digitali_guard_natura_credenziale`, `trgfn_identita_digitali_guard_conto_azienda` (differito: al `COMMIT` di una sessione anonima tacerebbe), `fn_categoria_accesso`, `fn_credenziale_ha_vesti` | il caso di GR-8: l'operatore di X che spegne un soggetto spegnerebbe la credenziale che apre Y |
| **il perimetro dell'operatore: `SECURITY DEFINER`** (`-54`) | `fn_get_emittenti_scope_pk_ids` (e con lei `_sr_ids` e la canonica) | legge le vesti, e chiesto dalla policy delle vesti le rileggerebbe sotto la stessa policy: una ricorsione appena chi agisce ha anche una veste `CLIENTE` (`dev.multiveste`). Trovato costruendo |
| **si adeguano** (le letture per l'operatore) | `vw_accessi_altri` (`-56`), `fn_get_credenziale_per_email`, `fn_stato_veste`, `fn_veste_utilizzabile` per id | D-VC-9 (a): X vede le vesti di X |
| già DEFINER | `fn_accendi_veste`, `fn_crea_primo_amministratore`, `fn_provisiona_dati_di_sviluppo`, i verbi della veste, `fn_check_credenziale_eliminabile`, `fn_get_identita_ba_perimetro`, `fn_riattiva_utente_tecnico`, `fn_vesti_della_porta` | — |

**Lotto E, che cosa è.**

| ChangeSet | Che cosa |
| --- | --- |
| `-53` | le sei regole su tutte le vesti `SECURITY DEFINER` (`ALTER FUNCTION`, corpo invariato), fuori da `PUBLIC`, COMMENT al presente |
| `-54` | il perimetro dell'operatore `SECURITY DEFINER`, COMMENT riscritto al presente |
| `-55` | la RLS sulle vesti, tre policy in OR: `non_cliente` (`FOR ALL`, come oggi), `ef_whitelist` (`FOR ALL`, sessione `OPERATORE` e azienda nel perimetro, una volta per istruzione: vale anche per l'`INSERT` diretto dell'app, e chiude il limite di A1), `self_ownership` (`FOR SELECT`, la credenziale di chi agisce); il COMMENT della tabella |
| `-56` | `vw_accessi_altri`: l'azienda su ogni veste, `cliente_ids` dei clienti dell'azienda della veste (punto 9), solo le credenziali con una veste visibile o senza vesti: altrimenti X vedrebbe nome ed email dei clienti di Y con le vesti vuote |
| CSV | `storico_scope_policy` riga 15: `SR` su `emittente_soggetto_ruolo_id`. Le versioni delle vesti senza azienda (operatore, fornitore) e quelle di prima hanno lo scope `NULL`: le vede solo il super admin (la regola di `dbops.fn_storico_arma_scope`) |

I due COMMENT degli indici dell'operatore erano già al presente (l'altra sessione, `20261203-11`): fuori dal lotto.

**La prova del lotto E (dbdev, in `ROLLBACK`).** `-53 … -56` eseguiti per intero, catalogo identico dopo; le sette
funzioni `DEFINER`, col `search_path` fissato e senza `PUBLIC`. Il comportamento: su dbdev il proprietario non entra nel
ruolo dell'app, quindi il predicato vivo delle tre policy (in OR) eseguito come `WHERE` con le GUC di nove sessioni,
contro l'atteso scritto a parte, con una veste `CLIENTE` in più su DEVB: l'operatore di DEVA (`dev.emittente`,
`dev.lettura`) vede le vesti cliente di DEVA e non quella di DEVB; il super admin tutte, e con l'azienda di lavoro DEVB
solo quella; `dev.multiveste` operatore le sue anche su DEVB; il cliente le sue; la sessione senza utente e la GUC
`OPERATORE` senza utente nessuna veste cliente. 9 su 9 uguali. La vista porta l'azienda e i clienti per azienda; le
regole su tutte le vesti rispondono come prima. Che il perimetro non ricorra lo dice il modello di PostgreSQL (una
`DEFINER` del proprietario non passa dalla policy senza `FORCE`): lo prova come app il pgTAP del lotto G. Guardrail
verdi.

**Il lotto E lascia agli altri lotti:**

- **G (pgTAP):** come app, la RLS delle vesti nelle nove sessioni della prova e l'`INSERT` diretto fuori perimetro;
  la ricorsione assente con una credenziale operatore e cliente; la sincronizzazione della credenziale con vesti su
  due aziende (l'operatore di X spegne il soggetto, la credenziale resta accesa se Y la apre); `vw_accessi_altri` per
  X e per Y; i presidi `dbops/test-storico-scope-policy-v1` (riga 15 `SR`), `dbops/test-definer-senza-public-v1` (sette
  funzioni nuove), `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` (la policy nuova),
  `anagrafiche/test-vesti-postura-app-v1`.
- **H (guide):** `risorse-umane-e-accessi` («Altri accessi» per azienda, l'invito pendente), `architettura-permessi-e-autorizzazioni`
  (la veste entra nello scope emittente), `contratto-guc-app` (le vesti si vedono con `app.current_user_id`),
  `storicizzazione-tabelle` (le vesti in `SR`).
- **Richiesta BE/FE (§5.10.5):** una sessione senza utente non vede le vesti `CLIENTE`: il login del cliente passa da
  `script.fn_vesti_della_porta` (E-2), non da `fn_has_identita_attiva` o da una lettura della tabella prima
  dell'autenticazione; la lista «Altri accessi», la scheda accessi del cliente e i conteggi mostrano le vesti
  dell'azienda dell'operatore (D-VC-9 a); le voci di `vesti` portano `emittente_soggetto_ruolo_id` e `azienda`. File
  che leggono le vesti (grep, 2026-12-04): `amm_software` (`accessi_views`, `accessi_repository`,
  `amm_software_repository`), `anagrafiche_repository`, `ai_assistant_service`, `portale_repository`, `core`
  (`jwt_audit_authentication`, `auth_views`, `endpoint_helpers`, `auth_repository`, `risorse_umane_core_repository`,
  `permissions_resolver`, `permissions_audit_repository`, `permissions_cache`).
- ⚠️ **Per chi riscrive una di queste funzioni**: `CREATE OR REPLACE` senza `SECURITY DEFINER` la riporta INVOKER
  (linee-guida-sql §13.7). Lo scheletro `20261203-15` dell'altra sessione riscrive `fn_sync_auth_user_is_active`: è
  applicato prima, nessun conflitto oggi; un suo rifacimento deve tenere `SECURITY DEFINER`.

**Lotto F, che cosa è (2026-12-04).**

| Pezzo | Che cosa |
| --- | --- |
| CSV `profili_accesso`, `_aree`, `_bindings` | il preset 9001 diventa `CLIENTE_STANDARD` («Profilo standard della veste cliente», le stesse due aree in `LETTURA`) e il suo binding passa a `CLIENTE`; il 9003 `SHOP_CUSTOMER_STANDARD`, identico, esce coi suoi binding e aree (9003; 9005, 9006). Il mirror runOnChange `80_data/20260418-43` porta i cambi |
| `-57` | `80_data`: il `DELETE` forward-only del 9003, dalle figlie alla madre (`loadUpdateData` non cancella). Nessun altro riferimento al 9003 su dbdev (azioni, legami, preset di lista e di dashboard: zero); la preCondition lo richiede |
| `-58` | `90_end`: `chk_profili_accesso_bindings_ruolo_non_ritirato`, gli stessi tre valori del `CHECK` delle vesti (GR-6); dopo il mirror e il `-57`. Il COMMENT di `profili_accesso.codice` con l'esempio nuovo |

Il codice d'errore: sulle vesti parla prima il guard di coerenza (`E_RUOLO_APPLICATIVO_RITIRATO`); sui binding no, perché li
scrivono solo il seed e i verbi del super admin, che non passano un tipo ritirato: resta la violazione del `CHECK`,
come per gli altri vincoli dei binding.

**La prova del lotto F (dbdev, in `ROLLBACK`).** Il mirror simulato (le due modifiche del CSV), poi `-57` e `-58`:
restano 9001 `CLIENTE_STANDARD` col binding `CLIENTE` e 9002 del fornitore, due aree ciascuno; il `CHECK` rifiuta un
binding su `SHOP_CUSTOMER`; `script.fn_get_profili_accesso_applicabili(dev.portale1, 'CLIENTE')` rende il 9001 con
priorità 3. Catalogo identico dopo; guardrail verdi.

**Il lotto F lascia agli altri lotti:**

- **G (pgTAP):** `config/test-profili-accesso-bindings-guard-coerenza` e
  `script/test-fn-get-profili-accesso-applicabili` (nominano `CLIENTE_PORTALE_STANDARD`); il `CHECK` nuovo.
- **H (guide):** `architettura-permessi-e-autorizzazioni` («il preset per portale e shop» diventa uno).
- **Richiesta BE/FE:** il codice `CLIENTE_PORTALE_STANDARD` lo nomina solo un test
  (`ui/tests/services/test_lista_colonna_permesso_admin_service.py`).

**Lotto G, il piano (2026-12-04).**

Due changeSet di fixture, poi i file. I pgTAP li lancia Tid; la sessione DB li rilancia solo sui rossi che Tid le
riporta (`scripts/testpgtap.sh <file>`).

| ChangeSet | Che cosa |
| --- | --- |
| `-59` | `dbops.fn_pgtap_imposta_veste` ammette `emittente_soggetto_ruolo_id`, e una veste revocata non cambia nemmeno l'azienda (la chiave della revoca è per quaterna) |
| `-60` | `dbops.fn_pgtap_crea_veste(credenziale, ruolo, tipo, azienda, attivo)`: la nascita della veste per i test, dalla madre, con la porta dei dati di sviluppo; eseguibile dall'app, perché i test Django sul database vero non vedono la madre riservata. Prende il posto di `fn_crea_veste_portale` nei test |

Provati su dbdev in `ROLLBACK`: la veste nasce `CLIENTE` su DEVA, si sposta su DEVB, revocata non si sposta più
(`E_VESTE_REVOCA_SOLO_DAL_VERBO`); l'app esegue la fixture.

L'inventario (grep, 2026-12-04): **56 file** nominano i tipi vecchi o i pezzi ritirati, **10** il fornitore.

| Sottolotto | File | Che cosa si fa |
| --- | --- | --- |
| G1 — la corsa di partenza | tutta la suite su dbdev, dopo l'apply di `-59`, `-60` | Tid la lancia e riporta i rossi: dopo A–F l'elenco vero dei rotti, non quello del grep |
| G2 — si ritira | `script/test-fn-resolve-controparte-sr-id-v1`, `anagrafiche/test-fn-crea-veste-portale-v1` | il primo diventa la prova del ritiro (`hasnt_function`); il secondo passa alla madre e al verbo dell'invito (test nuovi) |
| G3 — le vesti | i 11 di `anagrafiche/` sulle vesti, `config/test-credenziale-blocco-admin-v1`, `config/test-profilo-personale-solo-operatore-v1`, `config/test-totp-obbligo-v1`, `config/test-profili-accesso-bindings-guard-coerenza` | le fixture creano `CLIENTE` con l'azienda (`dbops.fn_pgtap_crea_veste`); il guard di coerenza e la revoca per quaterna; il preset `CLIENTE_STANDARD` |
| G4 — la RLS del cliente | i 17 di `rls/`, `script/test-fn-scope-ba-ownership`, `script/test-fn-get-identita-sr-perimetro-v1`, `script/test-fn-scope-fornitore-ownership`, i presidi di struttura delle policy | il cancello `'CLIENTE'`, il perimetro sui conti; le policy shop non ci sono più |
| G5 — i permessi e le liste | `script/` sui profili e sui permessi (8), `ui/` (4), `magazzino/test-verbi-permesso-v1`, `dbops/test-fn-accoda-lavoro-porta-v1`, `vendite/test-esito-gruppi-giro-v1` | quasi tutti fixture con un tipo vecchio: si passa a `CLIENTE`. ✅ Chiuso il 2026-12-04 (in fondo al §5.13, «Il G5 chiuso»): da far girare a Tid |
| G6 — i test nuovi | ✅ scritti il 2026-12-04 (in fondo al §5.13, «Il G6»), col `20261204-05` applicato; la corsa di Tid in corso | quelli elencati nei paragrafi «lascia al lotto G» dei lotti B–F: il perimetro per azienda, le porte, il guard per azienda e la quaterna, la madre e l'invito, la RLS delle vesti come app (nove sessioni, nessuna ricorsione, la sincronizzazione su due aziende), `vw_accessi_altri`, le posture, il `CHECK` dei binding |
| G7 — i presidi trasversali | `dbops/test-storico-scope-policy-v1`, `dbops/test-definer-senza-public-v1`, `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`, `script/test-policy-funzioni-cost-v1`, `anagrafiche/test-vesti-postura-app-v1`, `dbops/test-registri-append-only-postura-v1` | allineati agli oggetti nuovi |

**Lotto G, l'avanzamento (2026-12-04, dopo la corsa di Tid: 33 regressioni su 585).**

Le cause, in quattro: 16 fixture chiamavano `fn_crea_veste_portale`; 9 scrivevano un tipo ritirato; un binding violava il
`CHECK` nuovo; 9 asserzioni guardavano la forma di prima. Il legame comune (Tid): quasi ogni test fa nascere una veste
cliente su un cliente appena nato dai builder, col suo conto. La regola sta quindi nella fixture, non in ogni test.

| ChangeSet | Che cosa |
| --- | --- |
| `-61` | `dbops.fn_pgtap_crea_veste`: una veste `CLIENTE` senza azienda prende quella dei conti del ruolo, se è una sola; altrimenti `E_SCRIPT_CHIAMATA_NON_VALIDA` e il test la dice |
| `-62` | il presidio delle viste (`rls/test-rls-viste-security-invoker`) chiedeva di togliere il proprietario dalle letture delle vesti. `fn_categoria_accesso` torna INVOKER (il `-53` l'aveva fatta `DEFINER` per eccesso: le vesti `CLIENTE` portano solo ad ALTRO); `fn_credenziale_ha_vesti` torna INVOKER e «Altri accessi» mostra le credenziali orfane solo al SUPER_ADMIN (Tid, 2026-12-04); `cliente_ids` chiede l'azienda del conto senza `fn_conti_soggetto_ruolo_azienda` (DEFINER); `security_invoker = true` sulla vista (il `-56` aveva scritto `on`) e sulle tre viste di `dbops` che leggono solo vesti dell'operatore (Tid, 2026-12-04) |
| CSV | il messaggio di `E_RUOLO_APPLICATIVO_RITIRATO` copriva solo `DISABILITATO`: ora dice anche che la veste del cliente è `CLIENTE` |

Verdi in `ROLLBACK` su dbdev col `-61` e il `-62` davanti (prova da proprietario): `anagrafiche/` test-accessi-altri-veste-utilizzabile,
test-area-accessi (le asserzioni 7-14 dal SUPER_ADMIN, più il 14-bis: l'operatore non vede l'orfana), test-fn-sync-auth-user-is-active-or
(i clienti dai builder, non pescati dai dati), test-sync-auth-user-is-active-multi-role (resta il 3a, in baseline),
test-identita-digitali-guard-coerenza, test-identita-digitali-unique-multi-veste (il caso 7 diventa «un'altra azienda»),
test-veste-accensione-invito-fixture, test-vesti-sync-e-guard, test-crea-operatore-riusa-credenziale; `config/`
test-profilo-personale-solo-operatore, test-elimina-credenziale (il presidio dal SUPER_ADMIN); `script/` test-fn-get-identita-sr-perimetro
(ora sul fornitore, l'unico che la usa), test-fn-get-permessi-ereditati, test-fn-get-profili-accesso-applicabili,
test-fn-scope-fornitore-ownership, test-fn-veste-utilizzabile (il 21 sul perimetro dei conti; il 26 conosce le due sedi nuove),
test-policy-funzioni-cost (la misura di `fn_scope_ba_perimetro`), test-fn-scope-ba-ownership, test-fn-get-user-profile-guc-aware,
test-fn-is-super-admin-operatore-only; `rls/` test-fn-scope-ba-ownership-ruolo-aware, test-rls-policies-structure,
test-rls-policies-20260420-structure (riscritto: il ritiro dello shop, i cancelli `CLIENTE`), test-rls-viste-security-invoker.
Convertiti ma con asserzioni «come app» che solo il runner prova: `anagrafiche/test-veste-revocata`, `ui/test-ui-catalogo-liste`,
il 18 di `config/test-elimina-credenziale`.

**Dopo l'apply di `-61` e `-62` (Tid, 2026-12-04)** la corsa ha lasciato quattro rossi, rilanciati con
`scripts/testpgtap.sh` come app e ora verdi: `anagrafiche/test-veste-accensione-invito-fixture` (la veste accesa dal
link senza utente si rilegge dal contesto dell'operatore: una sessione senza utente non vede le vesti `CLIENTE`);
`rls/test-rls-fatture-residuo` (la GUC `'CLIENTE'`); `rls/test-rls-clienti` (riscritto: due policy, la policy del
cliente sui conti senza canale, e il test 9 rovesciato — la veste vede il suo cliente anche sul conto nato da ADMIN,
GR-1 provata nel verso positivo; il 12 è il perimetro dei due conti); `rls/test-rls-cliente-perimetro-ordini-v1`
(riscritto sul risolutore del conto e sul perimetro dei conti).

**La corsa successiva (Tid, 2026-12-04): quattro rossi.**

| File | Causa | Esito |
| --- | --- | --- |
| `script/test-fn-resolve-controparte-sr-id-v1` | il file tolto (vedi sotto) | nessuno: nell'albero non c'è più, al suo posto `test-fn-resolve-controparte-ba-id-v1` |
| `rls/test-rls-note-padre` | il test 1 contava tre policy sul padre, con `rls_note_shop` ritirata dal `-32` | due (operatore, cliente); verde col runner |
| `rls/test-rls-ordini-satelliti` | il test 1 contava 15 policy sui cinque satelliti; il test 8 provava la veste `SHOP_CUSTOMER` sul canale, e passava a vuoto | 10 policy; il test 8 riscritto sulla veste `CLIENTE` (dalla fixture `-61`): vede la riga del suo ordine nato da ADMIN, non quella di B, nessuna riga il cui ordine non vede (`1/0/0`); verde col runner |
| `rls/test-rls-perimetro-scoperto` | il test 2: `config.identita_scope_bindings` e `config.profili_accesso_bindings` escono `NON_DICHIARATO`, figlie di `identita_digitali`, che dal `-55` è protetta | **decisione di Tid, D-VC-10** (sotto) |

**D-VC-10 — le due tabelle di legame della veste, sotto la RLS o nel registro del debito.** Dal `-55` la veste
`CLIENTE` è un dato dell'azienda (D-VC-9 a), ma i suoi legami a un profilo e a una regola di scope si leggono e si
scrivono senza perimetro: l'operatore di X vede i profili della veste di un cliente su Y. Il criterio del presidio è
proprio questo.
- **(a) proposta:** armarle come satelliti della veste: una policy per tabella, `EXISTS` sulla veste del legame,
  che passa dalla RLS di `identita_digitali` (il cliente vede i suoi legami per `self_ownership`, l'operatore quelli
  delle vesti che vede). Prima di scriverla: il censimento dei lettori dei due legami (quelli che girano in una sessione
  senza utente, o con la veste del cliente, come `fn_get_profili_accesso_applicabili`) e la misura del costo per
  istruzione, come per `fn_scope_ba_perimetro`.
- **(b)** due righe in `dbops.rls_perimetro_debito`, con la ragione: il buco resta aperto e dichiarato.

✅ **Tid, 2026-12-04: (a).** Costruito il 2026-12-04:

| Dove | Che cosa |
| --- | --- |
| `20261204-04` | una policy `FOR ALL` per tabella (`rls_identita_scope_bindings_via_veste`, `rls_profili_accesso_bindings_via_veste`): `num_nulls(identita_digitale_id) = 1 OR EXISTS` sulla veste, che passa dalla RLS di `identita_digitali` (la forma «via padre» di `config.email_allegato`); RLS accesa; i `COMMENT` delle due tabelle dicono la regola |
| CSV `storico_scope_policy` | le righe 36 e 49 da `NESSUNO` a `PADRE` su `identita_digitale_id` → `anagrafiche.identita_digitali`: lo storico dei legami congela l'azienda della veste |
| pgTAP `rls/test-rls-legami-della-veste-v1` (8) | struttura; l'operatore di A vede il legame della veste del suo cliente, quello di B no; la veste vede il proprio; senza veste niente; `WITH CHECK` per B rifiuta, per A passa; il legame per ruolo (`CLIENTE_STANDARD`) e quello AD_HOC di una veste OPERATORE restano per tutti |

Il censimento dei lettori (`pg_get_functiondef`, 2026-12-04). Di `identita_scope_bindings` non legge nessuna funzione
(la scrive l'app, che ha `INSERT`/`UPDATE`/`DELETE`). Di `profili_accesso_bindings` leggono 18 funzioni: le DEFINER
(i verbi di lega e slega, `fn_crea_primo_amministratore`, `fn_provisiona_dati_di_sviluppo`) passano da proprietario;
le INVOKER leggono legami di vesti OPERATORE (il SUPER_ADMIN e i suoi guard), che la policy della veste lascia a
tutti, oppure i legami della veste di chi agisce (`fn_get_profili_accesso_applicabili`, per `self_ownership`).
Nessuna ricorsione: la policy della veste chiede il perimetro a `fn_get_emittenti_scope_pk_ids`, `DEFINER` dal `-54`,
che legge i legami da proprietario. ⚠️ Vale **senza `FORCE`**: con il `FORCE` anche il proprietario passa dalla
policy, e la catena ricorre (correzione del 2026-12-04, sotto).
**Trovato qui:** in `profili_accesso_bindings` una veste `CLIENTE` non può comparire (dal `20261127-49` il profilo
personale va solo a una veste OPERATORE): lì la policy è una rete, il caso vivo è `identita_scope_bindings`.

Provato su dbdev in `ROLLBACK`, col CSV simulato (lo storico armato dalla funzione): il test nuovo 8 su 8 (senza il
changeSet 4 rossi); `rls/test-rls-perimetro-scoperto` 8 su 8; verdi e invariati `dbops/test-storico-scope-policy-v1`,
`script/test-policy-funzioni-cost-v1`, `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1`,
`script/test-fn-get-profili-accesso-applicabili`, `script/test-fn-is-super-admin-operatore-only`,
`config/test-profili-accesso-bindings-guard-coerenza`. Guardrail verdi. ⚠️ Superato dalla correzione qui sotto: nel
test, il caso 6 rinviava il trigger del padre attivo (`a10`, differibile), che da proprietario sotto `FORCE` rifiutava
di leggere la veste dopo che la policy aveva già lasciato passare la riga.

**Correzione del 2026-12-04: il test gira come applicazione.** La corsa di Tid sullo scratch (`zeroerp_ruoli`) ha
dato `rls/test-rls-legami-della-veste-v1` rosso, regressione nuova: «superato il limite di profondità dello stack»,
1 test su 8. La catena: la policy del legame chiede la veste, la RLS della veste (`rls_identita_digitali_ef_whitelist`)
chiede `fn_get_emittenti_scope_pk_ids`, che chiede `fn_is_super_admin_account`, che legge vesti e legami. Il `DEFINER`
la ferma solo se il proprietario salta la RLS; il test girava da proprietario con il `FORCE` sulle tre tabelle, e la
catena ricominciava. Su dbdev era verde per il piano: lì il ramo `rls_identita_digitali_non_cliente` chiudeva l'OR prima
di valutare il ramo che ricorre. È la trappola già scritta in `rls/test-rls-pagamenti-perimetro`. In produzione la
catena si ferma (nessun `FORCE` sulle tre tabelle). Il file ora gira come applicazione, senza `FORCE` e senza il rinvio
dell'`a10`; le fixture passano dai builder `dbops.fn_pgtap_*`, e il cliente nasce nel contesto dell'operatore di A.
Verde 8 su 8 sullo scratch e su dbdev (`testpgtap.sh`, le regressioni che Tid riporta).

Guide (`scripts/guide_coinvolte.py` sulle due tabelle): `architettura-permessi-e-autorizzazioni`, `risorse-umane-e-accessi`,
`automazione-db`, la nota `anagrafiche/_ultimo-super-admin` **coerenti** (i legami di cui parlano sono di vesti
OPERATORE); `architettura-multi-face-auth` §5.2 **indietro** (non dice che il legame segue la veste): lotto H.
Richiesta al BE/FE: §5.10.5, punto 6.

**I due test delle funzioni ritirate (2026-12-04).** Tolti, e al loro posto i test dei successori, che non ne avevano
uno (nessuna baseline li nominava):

| Tolto | Al suo posto | Che cosa prova |
| --- | --- | --- |
| `script/test-fn-resolve-controparte-sr-id-v1` | `script/test-fn-resolve-controparte-ba-id-v1` (12) | i quattro modi del conto (`fattura`, `fattura_sdi`, `ordine`, `ordine_riga`); l'ordine nato dallo shop dà lo stesso conto (il canale non conta, GR-1); chiave `NULL` o assente: `NULL`; un modo sconosciuto e i modi del soggetto e dello shop sollevano `E_PARAMETRO_INVALIDO`; il ritiro del `-34` (`hasnt_function` di `fn_resolve_controparte_sr_id` e `fn_scope_note_shop_perimetro`, una firma sola, sui conti, per `fn_scope_note_cliente_perimetro`) |
| `anagrafiche/test-fn-crea-veste-portale-v1` | `anagrafiche/test-fn-crea-veste-e-invito-v1` (15) | la forma (la madre INVOKER e riservata, il verbo `DEFINER` dell'app, `fn_crea_veste_portale` assente); la madre attraverso la fixture (cliente con l'azienda del conto, fornitore senza, i suoi rifiuti, i guard della tabella, il fornitore con un'azienda: `E_VESTE_AZIENDA_INCOERENTE`); il verbo dell'invito (con il livello e l'azienda nel perimetro passa e la veste nasce spenta; fuori perimetro `E_SCOPE_EMITTENTE`; senza livello o senza utente `E_PERMESSO_NEGATO`; un ruolo senza conto con l'azienda `E_VESTE_AZIENDA_SENZA_CONTO`); nessuna funzione scrive a mano una veste esterna |

Provati su dbdev in `ROLLBACK` col `-61` in testa: 12 su 12, 15 su 15 (la prova aspetta che il database sia libero:
non si lancia mentre girano le corse di Tid). Guardrail dei pgTAP verdi. Coprono una parte del G6 (il risolutore del
conto, la madre e l'invito).

Restano: i test nuovi (G6) delle porte, del perimetro per azienda come app, della quaterna, della RLS delle vesti
come app e della sincronizzazione su due aziende; i presidi (G7).

**Per il lotto H, trovato qui:** le pagine scritte a mano delle funzioni ritirate
(`dbzero/anagrafiche/manual/fn_crea_veste_portale.md`, `dbzero/script/manual/fn_resolve_controparte_sr_id.md`) si
tolgono, come le precedenti; le linkano `dbzero/script/manual/fn_get_identita_sr_perimetro.md`,
`fn_scope_ba_ownership.md`, `fn_scope_ef_whitelist_via_fattura.md` e le linee guida SQL, che descrivono ancora il
perimetro per soggetto: `linee-guida-sql` §10.1 (le vesti `CLIENTE_PORTALE` e `SHOP_CUSTOMER`) e §10.3 (l'esempio
della policy del cliente) vanno riscritti sul perimetro dei conti.

**Il censimento rifatto con `pg_get_functiondef`** (linee-guida-sql §5c: le funzioni `BEGIN ATOMIC` hanno `prosrc`
vuoto, e i conteggi del §5.10.1 e del §5.12 erano su `prosrc`). Leggono `identita_digitali` anche
`script.fn_veste_utilizzabile`, `fn_stato_veste`, `fn_credenziale_ha_vesti`, `fn_categoria_accesso`,
`fn_veste_di_riferimento`, `fn_identita_super_admin_senza_scadenza`: entrano nel censimento di GR-8 (lotto E). Nominano
i tipi vecchi: `fn_crea_veste_portale`, `fn_provisiona_dati_di_sviluppo`, il guard di coerenza (fatto, `-23`),
`fn_resolve_controparte_sr_id`, `fn_scope_ba_ownership`, `fn_scope_note_cliente_perimetro`,
`fn_scope_note_shop_perimetro`, `fn_guard_gestione_veste` (lotti B e D). Il nome dell'indice che cambia
(`uq_identita_digitali_credenziale_sr_ruolo_attivo`) lo nominano il BE (`portale_repository`) e
`anagrafiche/test-identita-digitali-unique-multi-veste`: lotto G e richiesta al BE/FE.

**La `/verifica-db` del 2026-12-04** (sessione nuova, sul lavoro non committato: i changeSet `20261203-21 … -62` e
`20261204-04`, tutti applicati su dbdev, pgTAP, CSV, doc).

- **Verificato, senza difetti.** Nessun numero doppio; nessun changelog già pushato modificato, fuori dai CSV del
  mirror e dal loop `runAlways` dei grant; i corpi riscritti (`-23`, `-24`, `-33`, `-44 … -46`, `-50`, `-59`)
  confrontati con la doc auto-generata di prima del giro: cambiano solo le righe del giro, nessuna revisione
  intermedia persa; le tre sedi di §11.8 (il `90_end`, il loop `20260205-41`, il provisioning) allineate per la porta
  e per la madre; le policy delle vesti e dei legami lette dal catalogo; `pre-commit` verde sui file del perimetro.
- **Corretti (pgTAP verdi a vuoto).** Sette file; cinque impostavano la GUC `CLIENTE_PORTALE`, che dal `-32` nessuna policy
  apre: il caso «la veste cliente non proprietaria non vede» passava senza arrivare alla policy del cliente. Ora
  `CLIENTE`, con la stessa identità e lo stesso atteso: `rls/test-rls-ordini-multipolicy` (e la testata: due
  policy, lo shop non c'è più), `rls/test-rls-fatture-satelliti-functional`, `rls/test-rls-fondi-fattura-source-functional`,
  `rls/test-rls-fatture-stampa-coda`, `rls/test-rls-magazzino-perimetro-v1`. `script/test-fn-get-uo-id-for-user`
  cercava nei dati una veste `CLIENTE_PORTALE`, che dal `-25` non esiste più: lo skip sarebbe stato perpetuo.
  `script/test-fn-get-user-profile-guc-aware`: il caso 3 toglieva le vesti `CLIENTE_PORTALE` per lasciare la sola
  veste operatore, ma la fixture le crea `CLIENTE`, e non toglieva niente. Da far girare a Tid.
- ⚠️ *Chiuso il 2026-12-04: vedi «Il G5 chiuso», qui sotto.* **Restano al lotto G (G5), non toccati — da chiudere prima del G6 (Tid, 2026-12-04): la GUC o il filtro col tipo vecchio**, verdi perché il tipo vecchio è solo
  «una veste che non è OPERATORE»; col valore vero, `CLIENTE`, il preset `CLIENTE_STANDARD` dà la `LETTURA` su due
  aree, e l'esito va riletto caso per caso: `script/test-fn-guard-livello-v1`, `script/test-fn-guard-azione-v1`,
  `script/test-permessi-tetto-area-v1`, `script/test-fn-current-identita-context`,
  `script/test-fn-get-profili-accesso-applicabili-overload`, `config/test-totp-obbligo-v1`,
  `config/test-credenziale-blocco-admin-v1`, `ui/test-fn-lista-colonne-ricerca-full-v1`,
  `vendite/test-esito-gruppi-giro-v1`, `dbops/test-fn-accoda-lavoro-porta-v1`. I file che scrivono un
  tipo ritirato per provarne il rifiuto (`anagrafiche/test-identita-digitali-guard-coerenza`,
  `config/test-profili-accesso-bindings-guard-coerenza`) sono giusti così.
- **Guide che il brief non nominava** (`scripts/guide_coinvolte.py --oggetti` sugli oggetti del giro):
  `pgtap-come-si-scrive-un-test` **indietro**, corretta (la fixture `dbops.fn_pgtap_crea_veste`, l'azienda fra le
  colonne di `fn_pgtap_imposta_veste`, la veste `CLIENTE`); `soggetti-e-ruoli-anagrafici` **indietro**, corretta (la
  veste del cliente porta l'azienda, niente shop); la nota `anagrafiche/_sincronizzazione-accesso` **indietro**,
  corretta (l'elenco delle vesti); `processi-pgagent-funzionali` **coerente** (la regola «almeno una veste
  utilizzabile» non cambia: `fn_veste_utilizzabile` non legge l'azienda).
- **Fatto, per chi riparte.** `brief-db-be-fe-permessi-sotto-oggetti` dice ancora «le vesti del portale e dello
  shop» (riga 28): è un altro brief, lo allinea chi lo riprende.

**Il G5 chiuso (2026-12-04).** I dieci file della `/verifica-db` riletti caso per caso, più uno che l'elenco non
aveva (`magazzino/test-verbi-permesso-v1`, la stessa GUC). In tutti la GUC vecchia stava a dire «una sessione che non
è OPERATORE», e la regola che provano è un cancello sulla GUC, non sulla veste: `fn_resolve_livello_oggetto` e
le mappe dei permessi (GUC diversa da `OPERATORE` → `BLOCCATO`), `fn_is_super_admin` (il bypass solo in veste
`OPERATORE`), la policy di `fatturazione_lotti` (solo operatore: il `-32` non le ha dato un ramo del cliente), la
porta della coda (un lavoro `OPERATORE` solo dalla veste `OPERATORE`), la veste corrente delle liste. Col valore vero
l'esito non cambia: `CLIENTE_STANDARD` dà la `LETTURA` su vendite e pagamenti alla veste del cliente, ma nessuno di
questi resolver la legge sotto un'altra veste. Il valore è passato a `CLIENTE` nel codice, nelle descrizioni e nelle
testate; `script/test-fn-current-identita-context` (la sola lettura delle GUC) e
`script/test-fn-get-profili-accesso-applicabili-overload` (il filtro per tipo su una credenziale orfana) prendono
`CLIENTE` come valore vivo del dominio. `config/test-totp-obbligo-v1` (10): l'obbligo del secondo fattore resta della
credenziale anche sotto `CLIENTE`.

Allineati nello stesso giro, perché dicevano ancora i tipi vecchi con la fixture già su `CLIENTE`: le etichette e la
testata di `rls/test-fn-scope-ba-ownership-ruolo-aware` (il 3 non è più «lo shop accanto al portale» ma due persone
dello stesso cliente), `script/test-fn-scope-ba-ownership`, `script/test-fn-is-super-admin-operatore-only`; il
presidio 4 di `rls/test-rls-commesse-satelliti` cercava `CLIENTE_PORTALE` e `SHOP_CUSTOMER` nel predicato del
satellite, e da solo non avrebbe più visto un ramo del cliente: ora cerca il letterale `'CLIENTE'`. Restano coi tipi
vecchi, giusti così: i presidi di struttura che ne provano l'assenza (`rls/test-rls-policies-structure`,
`rls/test-rls-policies-20260420-structure`), i due file che ne provano il rifiuto, le note storiche delle testate.

Provati su dbdev in `ROLLBACK` (`scripts/prova_changeset.py` col `-61` in testa, da proprietario): verdi tutti e 15,
tranne `vendite/test-esito-gruppi-giro-v1` 11 su 12. Il rosso è il test 11, il fail-closed della RLS di
`fatturazione_lotti`: da proprietario la RLS non scatta, ed era rosso uguale col valore vecchio. Il file gira come
app: lo prova la corsa di Tid.

Trovato qui:

- `backend/pgtap/anagrafiche/test-fn-sync-auth-user-is-active-or-transizione.sql` scrive vesti dei tipi ritirati: è
  `backend/`, va al team BE/FE (§5.10.5, punto 10).
- `script/test-fn-is-super-admin-operatore-only` (test 3 e 4) **cerca** nei dati un operatore senza super admin e un
  cliente senza vesti, e salta se non li trova: su un database vuoto passa per `skip()`. È il «si costruisce, non si
  cerca» della regola zero, preesistente al giro (`anagrafiche/test-fn-crea-veste-e-invito-v1` prova la madre, non
  il binding del profilo personale: non lo copre). Proposta: nel G6, costruire i soggetti coi builder. ✅ *Tid,
  2026-12-04: accettata; fatto nel G6, sotto.*

**Il G6, i test nuovi (2026-12-04, via di Tid; proposte del G5 accettate).**

| Dove | Che cosa |
| --- | --- |
| `20261204-05` (numero dato da Tid) | `dbops.fn_pgtap_crea_cliente_ba` con un quarto parametro facoltativo, `p_soggetto_ruolo_id`: un conto in più su un ruolo cliente che esiste. Le regole per azienda (il perimetro, la quaterna della revoca) si provano solo con un cliente che ha un conto su due aziende, e nessun builder lo faceva: il builder si estende, non si ricopia nel test (regola del 2). La firma cambia: `DROP` e `CREATE`, le chiamate di oggi restano valide; i due `regprocedure` di `anagrafiche/test-fn-crea-cliente-v1` passano alla firma nuova; la guida `pgtap-come-si-scrive-un-test` (tabella dei builder) **indietro**, corretta |
| `anagrafiche/test-porte-emittente-v1` (22) | la forma canonica (buone, senza forma, idempotente); la tabella (`CHECK`, unico, niente RLS) e la postura (l'app solo `SELECT`); i verbi `DEFINER` e la forma `IMMUTABLE`; i verbi del SUPER_ADMIN (operatore e sessione vuota rifiutati, indirizzo senza forma, occupato anche in un'altra forma e da una porta spenta, la modifica); il risolutore (prefisso fino a una barra, la più lunga, la spenta, la sconosciuta); le vesti della porta (A, B, il fornitore da ogni porta, la veste spenta, l'operatore, la credenziale `NULL`, porta sconosciuta e spenta: `E_PORTA_NON_TROVATA`) |
| `anagrafiche/test-veste-guard-per-azienda-v1` (12) | il guard per azienda sui tre verbi (l'operatore di A sulla veste su B: `E_SCOPE_EMITTENTE`); ⭐ la quaterna (tolta la revoca su A, resta quella su B: GR-4); il SUPER_ADMIN con l'azienda di lavoro B e senza; l'operatore senza livello; il fornitore senza azienda; la sessione vuota |
| `rls/test-rls-vesti-scope-emittente-v1` (15) | come app: la struttura; le vesti CLIENTE viste dall'operatore di A e di B, dal SUPER_ADMIN con e senza azienda di lavoro, dall'operatore che ha anche una veste CLIENTE (senza ricorsione), dal cliente, dalla sessione vuota e dalla GUC `OPERATORE` senza utente; la veste OPERATORE vista da tutti; l'`INSERT` diretto fuori perimetro rifiutato e dentro ammesso; «Altri accessi» per A e per B; ⭐ GR-8: spenta la veste su A, la credenziale resta accesa se la veste su B la apre, e si spegne se era la sola |
| `rls/test-rls-cliente-perimetro-azienda-v1` (5) | lo stesso cliente con un conto su A e uno su B: il perimetro di ciascuna veste è il conto della sua azienda; dalla veste su A non si vede il conto su B, e viceversa; la veste spenta non ha perimetro e non vede niente |
| `config/test-profili-accesso-bindings-guard-coerenza` (10) | ⚠️ il 5 (il `CHECK` xor) scriveva `CLIENTE_PORTALE`: dal `-58` lo rifiuta anche il `CHECK` dei ritirati con lo stesso 23514, e il test sarebbe stato verde per l'altro vincolo. Ora il ruolo è `CLIENTE` e l'asserzione chiede il nome del vincolo; il 7 su `CLIENTE`; nuovo il 10: `SHOP_CUSTOMER` su un binding → `chk_profili_accesso_bindings_ruolo_non_ritirato` |
| `script/test-fn-is-super-admin-operatore-only` (4) | il SUPER_ADMIN, l'operatore e il cliente costruiti dai builder, nessuno `skip()`: anche il test 2 pescava il SUPER_ADMIN dai dati |

Provati su dbdev in `ROLLBACK`, da proprietario, col `-05` in testa: porte 22/22, guard 12/12, binding 10/10,
super admin 4/4, `test-fn-crea-cliente-v1` 25/25. I due file `rls/` girano come app: da proprietario passano le
asserzioni che non chiedono la RLS (vesti 6 su 15, perimetro 2 su 5: la struttura, la scrittura ammessa, la
sincronizzazione, il perimetro `DEFINER`), e le altre sono rosse per costruzione. **Le prova la corsa di Tid**, dopo
l'apply del `-05` (applicato da Tid il 2026-12-04). Pre-commit verde sui file.

**La corsa di Tid (2026-12-04, `-05` applicato).** `anagrafiche/test-veste-guard-per-azienda-v1` rosso come app sui
test 2, 6, 7: la lettura di controllo della revoca (`pg_temp.revocate`) girava nel contesto dell'operatore di A o di
B, e la RLS delle vesti (`-55`) gli nascondeva, giustamente, la veste dell'altra azienda. Da proprietario non si
vedeva. Il difetto era del test, non dei verbi: la lettura ora si fa dal SUPER_ADMIN di fixture senza azienda di
lavoro, e il contesto torna com'era. Verde 12 su 12 col runner (`scripts/testpgtap.sh`).

Poi due file `rls/`, rossi come app; il difetto, anche qui, era dei test:

- `rls/test-rls-cliente-perimetro-azienda-v1`: il 4 spegneva la veste con un `UPDATE` diretto, che l'app non ha
  dal 2026-11-27 (`v_tabelle_app_solo_insert`). Ora lo fa la fixture `dbops.fn_pgtap_imposta_veste`. Verde 5 su 5;
- `rls/test-rls-vesti-scope-emittente-v1`, tre difetti. Il 6: l'azienda di lavoro B del 5 restava nella sessione,
  perché `fn_pgtap_rimetti_contesto` rimette utente e ruolo ma non `app.current_emittente_id`. L'operatore M, con
  il perimetro su A, lavorava su B e non vedeva niente: la RLS era giusta, e l'azienda ora si azzera a mano. Il 7:
  `pg_temp.come_cliente` leggeva l'utente della veste da `identita_digitali` nella stessa `SELECT` che aveva già
  messo il ruolo `CLIENTE`, e la RLS del cliente rispondeva `NULL`. L'utente ora viene dalla fixture (`_vesti.cred`).
  Il 14 e il 15 (GR-8): l'`UPDATE` diretto è sostituito dalla strada vera dell'operatore, `fn_revoca_veste`, col
  livello `TUTTO` su anagrafiche dato da `dbops.fn_pgtap_concedi_livello_area`. Verde 15 su 15.
  ⚠️ Il verbo è `DEFINER`, quindi il trigger di sincronizzazione gira da proprietario comunque. Il 14 e il 15
  provano la regola (la credenziale resta accesa finché un'altra azienda la apre), non più il `DEFINER` del
  trigger, che dall'app non ha più una strada sotto la RLS. Il presidio di catalogo l'ha chiesto Tid il
  2026-12-04: test 16 e 17 dello stesso file (§5.13, «Il G7»).

La corsa del G5 e del G6 è chiusa il 2026-12-04: tutti verdi col runner (Tid).

**Il G7, i presidi trasversali (2026-12-04).** I sei file riletti contro gli oggetti del giro:

| Presidio | Esito |
| --- | --- |
| `script/test-scope-ef-perimetro-una-volta-per-istruzione-v1` | ⚠️ **indietro, corretto.** La regex delle funzioni di scope col perimetro era scritta a mano e non conosceva `ba`: le 22 policy del cliente sui conti (`fn_scope_ba_perimetro` con `fn_get_identita_ba_perimetro` in sottoquery) stavano fuori dai test 1, 3 e 4, e il presidio era verde senza guardarle. Ora la regex ha `ba` e vede 206 policy invece di 184. Il test 4 cerca per riga nel Filter anche `fn_get_identita_ba_perimetro`. `note_shop` esce dalla regex perché la funzione è ritirata (`-34`), mentre il test 6 continua a rifiutarne il nome. Provato su dbdev in `ROLLBACK` (`prova_changeset.py`, da proprietario, col FORCE del test): 6 su 6 |
| `script/test-policy-funzioni-cost-v1` | coerente: l'insieme si ricava dalle policy, e `fn_scope_ba_perimetro` è già fra le economiche misurate (aggiunta nel lotto B). Nel catalogo ogni funzione di policy con COST < 1000 è nell'elenco |
| `dbops/test-definer-senza-public-v1` | coerente: si ricava dal catalogo. Nessuna DEFINER di un proprietario non superuser è aperta a PUBLIC, comprese le nuove (le porte, l'invito, il perimetro per azienda, le fixture) |
| `dbops/test-storico-scope-policy-v1` | coerente: si ricava dal catalogo. `emittenti_fiscali_porte` ha la sua riga (CSV `storico_scope_policy`, lotto C), e `dbops.vw_storico_scope_da_dichiarare` è vuota |
| `anagrafiche/test-vesti-postura-app-v1` | coerente: la postura delle vesti (`SELECT` e `INSERT`, niente `UPDATE` e `DELETE`) non cambia col giro. La postura nuova delle porte e della madre la provano i test del G6 (`test-porte-emittente-v1`, `test-fn-crea-veste-e-invito-v1`) |
| `dbops/test-registri-append-only-postura-v1` | coerente: guarda `audit_log` ed `error_log`, che il giro non tocca. Il loop dei grant cambia solo in due elenchi che questo file non legge |

I presidi che leggono il catalogo hanno preso gli oggetti nuovi da soli. L'unico indietro aveva un elenco scritto a mano,
cioè la forma che la regola «l'insieme si ricava, non si elenca» vuole evitare. Tid ha fatto girare il presidio
corretto: verde (2026-12-04).

**Il presidio del `DEFINER` di GR-8 (Tid, 2026-12-04: sì).** In `rls/test-rls-vesti-scope-emittente-v1`, il plan
passa da 15 a 17:

- **16:** le regole su tutte le vesti sono SECURITY DEFINER, hanno il search_path fissato e PUBLIC non le esegue.
  Sono `fn_sync_auth_user_is_active`, `trgfn_soggetti_sync_auth_user_active`,
  `trgfn_identita_digitali_guard_natura_credenziale` e `trgfn_identita_digitali_guard_conto_azienda`. Le
  funzioni si confrontano per OID e i nomi si compongono dal catalogo.
- **17:** il trigger della veste (`trgfn_identita_digitali_sync_auth_user_active`, INVOKER) è montato su
  `identita_digitali` e chiama `fn_sync_auth_user_is_active`.

⚠️ La prima stesura li prendeva tutti e sei dal `-53`, e su dbdev era rossa su `fn_categoria_accesso` e
`fn_credenziale_ha_vesti`. Non è una regressione: il `-62` le ha riportate a INVOKER per decisione di Tid (la
categoria la decidono vesti che tutti vedono, le orfane le vede solo il SUPER_ADMIN). Il presidio ne tiene quattro,
e la testata dice perché le altre due restano fuori. Provato su dbdev in `ROLLBACK`, da proprietario: il 16 e il 17
sono verdi, mentre gli altri test di perimetro restano rossi per costruzione (8 su 17). Il guardrail del testo di
catalogo e il pre-commit sono verdi. Lo fa girare Tid come app. `scripts/guide_coinvolte.py`
sui sei file non trova guide nuove rispetto a quelle già esaminate nel giro: le esamina il lotto H.

**Il lotto H, le guide (2026-12-04).** Le guide dichiarate indietro o contraddette nei §5.10.4 e §5.12 e nei
paragrafi «lascia al lotto H», riscritte sul modello deciso. I fatti sono verificati sul catalogo di dbdev in sola
lettura, il pre-commit è verde su tutti i file e nelle guide toccate non resta nessun rimando ai brief.

| Documento | Che cosa dice ora |
| --- | --- |
| `guide/architettura-multi-face-auth` (era **contraddetta**) | §1, §2.1: le facce; la veste `CLIENTE` è una sola per qualunque canale, ed è per azienda. §3.1: i quattro tipi, i ritirati, l'azienda sulla veste, l'unicità per quaterna, il conto con l'azienda (`E_VESTE_AZIENDA_SENZA_CONTO`), la madre riservata e l'invito, la revoca per azienda. §4.2-§4.3: i due preset. §5.1-§5.2: il perimetro sui conti per azienda, il limite di D-VC-8. §6.1: le policy del cliente; le vesti e i legami sotto lo scope emittente; le regole DEFINER. §6.4: il canale racconta la nascita, non decide chi vede. §7.3: la porta dell'azienda e `fn_vesti_della_porta`. §8.1: l'invito per azienda. §9: la sincronizzazione su tutte le vesti (GR-8). §10.1 e §12 |
| `guide/risorse-umane-e-accessi` | i tipi di veste, l'unicità per quaterna, l'azienda della veste e i suoi rifiuti, «Altri accessi» per azienda (le orfane solo al SUPER_ADMIN), la revoca per quaterna, il guard per azienda su invito, revoca e invito segnato, il guard del conto differito |
| `guide/contratto-guc-app` | i valori vivi di `app.ruolo_applicativo`; nessuna GUC dell'azienda per il cliente; la tabella dei perimetri per veste; la RLS delle vesti (`self_ownership` e scope emittente); il fail-closed sui conti |
| `guide/architettura-permessi-e-autorizzazioni` | §6: le quattro vesti, i due preset e il `CHECK` dei ritirati; `BA_OWNERSHIP` sul perimetro dei conti; le vesti nello scope emittente. §7.4: il permesso sulla veste guarda l'azienda. §9.2, §11, §12. Tolto anche il rimando a un brief del §12, che c'era già prima del giro |
| `guide/emittenti-fiscali` | la porta nel modello in sintesi e in «Chi fa che cosa»; la sezione nuova «Le porte: da dove entrano i clienti dell'azienda»; i quattro codici; il test |
| `guide/storicizzazione-tabelle` | l'esempio delle vesti (`SR` sull'azienda), dei loro legami (risalgono alla veste) e delle porte (classe `C`, modo nessuno) |
| `linee-guida-sql` §10.1, §10.3, §10.4 | la veste `CLIENTE` sui conti della sua azienda; le due forme di controparte lette dalle policy vere (il cliente coi conti, il fornitore col soggetto); i valori della GUC |
| pagine manuali | tolte `anagrafiche/manual/fn_crea_veste_portale` e `script/manual/fn_resolve_controparte_sr_id`; corrette `fn_get_identita_sr_perimetro` (ora il perimetro del fornitore), `fn_scope_ba_ownership` (riscritta sul corpo vivo), `fn_scope_ef_whitelist_via_fattura`, `identita_digitali`, `fn_accendi_veste`, `fn_provisiona_dati_di_sviluppo`, `fn_crea_risorsa_umana`; lato BE `backend/vendite/manual/api_fattura_dettaglio` (il risolutore ritirato nel vincolo dei satelliti) |

**Restano, fuori dal lotto H:**

- **Tre punti di `architettura-multi-face-auth` lasciati com'erano.** La riga `/api/v1/shop/token/` della §7.3 dice
  ancora `SHOP_CUSTOMER`. Gli endpoint e i token di invito e attivazione dello shop (§7.1, §8.1) sono quelli di oggi
  del BE. Il self-service dello shop (§8.2) lo sostituisce il giro dell'iscrizione. Si riscrivono quando il BE
  allinea lo shop (§5.10.5) e col giro dell'iscrizione.
- ⚠️ **Decisione per Tid: lo storico delle vesti mostra meno della tabella viva.** La mappa dello storico (lotto E)
  mette le vesti in `SR` sull'azienda della veste, e i legami risalgono alla veste. Per le vesti senza azienda
  (operatore, fornitore, processi) e per i legami senza veste (di reparto o di ruolo applicativo) lo scope congelato
  è vuoto. La policy dello storico (`fn_scope_ef_perimetro`) mostra le righe senza azienda solo a chi vede tutte le
  aziende. Nella tabella viva, invece, quelle vesti le vedono tutti gli operatori
  (`rls_identita_digitali_non_cliente`). Proposta: va bene così, perché lo storico degli accessi interni è materia
  da SUPER_ADMIN e si legge da chi vede tutto. L'alternativa è un ramo nella policy dello storico per le righe
  senza azienda. ✅ *Tid, 2026-12-04: come proposto, resta così. La guida `storicizzazione-tabelle` lo descrive già.*
- ~~Due link morti negli indici auto-generati~~: ✅ doc rigenerata da Tid il 2026-12-04, i link non ci sono più.

**La veste della sessione (D1 del BE, 2026-12-04; Tid: (a), il nome `fn_veste_della_sessione`).** Il BE chiede
come si legge la veste prima delle GUC: a ogni richiesta autenticata, nel refresh, nel secondo fattore, nel cambio
password. Dal `-55` la RLS delle vesti mostra a una sessione senza utente solo le vesti che non sono `CLIENTE`, e
`set_jwt_gucs` legge la veste nella stessa istruzione che scrive le GUC: la veste del cliente non si trova. Scelta
(a): una funzione coi diritti del proprietario, nella forma di `fn_vesti_della_porta` (E-2) e delle regole su tutte
le vesti (GR-8). La (b), il BE che scrive `app.current_user_id` prima di leggere, apriva un terzo autore delle GUC e
non copriva il refresh. Il censimento dei punti BE ne ha trovato uno che la domanda non nominava:
`get_nomi_credenziale` legge la tabella anche dalle richieste anonime.

| ChangeSet | Che cosa |
| --- | --- |
| `20261204-17` | `script.fn_veste_della_sessione(identita_id, auth_user_id)`: una riga (le colonne di `fn_vesti_della_porta`) se la veste è della credenziale ed è utilizzabile oggi (`fn_veste_utilizzabile`), nessuna altrimenti. `LANGUAGE sql STABLE`, `BEGIN ATOMIC`, `SECURITY DEFINER` col search_path fissato; `REVOKE` da PUBLIC subito, come il `-53` (la funzione nasce eseguibile da PUBLIC, e il loop dei grant lo rifà a ogni `ci_apply`) |
| `20261204-18` | `script.fn_denominazione_della_credenziale(auth_user_id)`: la ragione sociale del soggetto, con la regola che il BE scriveva da sé (la veste `OPERATORE`, poi le accese, poi la più vecchia). Stessa forma |

pgTAP `script/test-fn-veste-della-sessione-v1` (12), come app:
- la forma delle due funzioni;
- il gemello: la tabella letta dalla sessione vuota non mostra la veste del cliente;
- la veste `CLIENTE` e la `OPERATORE` lette dalla sessione vuota;
- i casi senza risposta: la veste di un'altra credenziale, gli argomenti `NULL`, la veste spenta;
- le GUC di un operatore di un'altra azienda rimaste sulla connessione;
- il nome: della sola veste cliente, della persona con veste operatore e cliente, `NULL` senza vesti.

Provato su dbdev in `ROLLBACK` coi due changeSet in testa (`prova_changeset.py`, da proprietario): 11 su 12. Il 3
è il gemello della RLS, rosso per costruzione da proprietario: lo prova la corsa di Tid come app. La prima prova
era rossa anche sull'1 e sul 2, perché la funzione nasce aperta a PUBLIC: da lì il `REVOKE` nei changeSet.
Guardrail dei changeSet e dei pgTAP e pre-commit verdi.

Le guide (`scripts/guide_coinvolte.py` su `identita_digitali`, `fn_veste_utilizzabile`, `fn_vesti_della_porta`):
- `contratto-guc-app`: **indietro**, corretta. §3 passo 4: la coppia si valida con la funzione nuova, e c'è un
  riquadro sul perché la veste non si legge dalla tabella prima delle GUC; le richieste anonime; §5.3; i «Vedi
  anche»;
- `risorse-umane-e-accessi` (R1, chi chiede se la veste vale) e `architettura-multi-face-auth` (il JWT e il
  refresh): **indietro**, corrette con una frase e il rimando al contratto;
- le altre sei guide e le due note di dominio: **coerenti**, perché parlano della regola «la veste vale», che non
  cambia, o di vesti che la sessione vede già.

La richiesta al BE/FE è il punto 11 del §5.10.5. I link alle pagine auto-generate delle due funzioni aspettano la
rigenerazione della doc.

**Non coperti dal G6, e perché:**

- i clienti della veste per azienda in «Altri accessi» (`cliente_ids`, punto 9 del lotto E): servono le righe di
  `anagrafiche.clienti` di un cliente su due aziende, e `dbops.fn_pgtap_crea_cliente` (che le scrive) non ha il quarto
  parametro. Si chiude con un'estensione gemella del `-05`, un progressivo in più: decide Tid;
- il conto spostato nella finestra di correzione: il perimetro si calcola dal collegamento vivo del conto, e lo
  spostamento è il limite scritto nella guida (§5.10.2, D-VC-8); provarlo chiede il verbo che sposta l'azienda del
  conto, fuori dal perimetro di questo giro.

### 5.14 Le porte dopo il giro: analisi critica di R-PORTE-1, -2, -3 (2026-12-04)

Le tre richieste del team BE/FE (§5.10.5, «Avanzamento BE/FE») rilette sulla doc auto-generata di
`anagrafiche.emittenti_fiscali_porte`, `script.fn_porta_indirizzo_canonico`, `script.fn_azienda_della_porta`,
`script.fn_vesti_della_porta` e sulla guida `emittenti-fiscali` (§«Le porte»). Le tre richieste toccano la stessa
tabella e le stesse funzioni: **sono un giro solo**, e la lista (R-PORTE-1) viene per ultima, perché R-PORTE-2 aggiunge
colonne che la lista deve mostrare.

#### 5.14.1 Che cosa non regge nelle richieste così come sono scritte

**K-1. La porta salva una chiave di confronto, non un indirizzo da dare a qualcuno.** R-PORTE-2 chiede la porta
principale «comprensiva di schema (`https://`)». Il DB non lo sa: `fn_porta_indirizzo_canonico` toglie lo schema, la
porta TCP e `www.` in testa, ed è quella forma che si salva in `indirizzo`. Lo scopo era giusto (il confronto non deve
guardare quei pezzi, guida §«Le porte»), ma la forma canonica non si rimonta in un link:

- la porta scritta `https://www.rossi.it` si salva `rossi.it`: il link va su un nome che il sito può non servire;
- la porta `http://localhost:5173` si salva `localhost`: il link perde la porta TCP. Non è un caso di produzione, ma
  è un controesempio, e il modello lo ammette (la funzione toglie la porta TCP a ogni indirizzo);
- lo schema: se lo si prende dall'installazione (un solo schema per tutte le porte) si dichiara che tutte le porte
  sono servite allo stesso modo, che il modello non dice.

Il difetto non è solo di R-PORTE-2: anche l'iscrizione (§5.6.5) manda una mail con il link di conferma, e la domanda
porta «la porta e l'azienda della porta». Lì il link nasce da una richiesta e il BE ha l'host vero; ma la mail di
promemoria o il rinvio dall'operatore no. **Il modello ha bisogno dell'indirizzo pubblico della porta**, non solo della
sua chiave.

**K-2. R-PORTE-3 e il risolutore dell'azienda sono la stessa regola.** R-PORTE-3 chiede «la porta di un indirizzo»;
`fn_azienda_della_porta` fa lo stesso confronto e ne rende un pezzo solo. Anche l'iscrizione vuole la porta (la salva
sulla domanda), non la sola azienda. Tre consumatori della stessa regola: una funzione sola che rende **la riga della
porta**, e il risolutore dell'azienda si ritira (oggi lo chiama solo `fn_vesti_della_porta`; nel BE lo nomina un
commento di `request_context.py`, da correggere dal team BE/FE). Tenere `fn_azienda_della_porta` come involucro
sarebbe un secondo nome per la stessa regola.

**K-3. «La porta principale» senza le sue regole è un'ambiguità rinviata.** Scegliere «la più vecchia accesa» sarebbe
un comportamento che dipende da un id (regola zero). Ma anche una colonna sola non basta: va detto che cosa succede
quando la principale si spegne, se un'azienda può avere porte accese e nessuna principale, e che cosa fa l'invito di
una veste `CLIENTE` su un'azienda senza porta principale. Una veste `CLIENTE` su un'azienda senza porte accese **non
si usa** (`fn_vesti_della_porta` è l'unica strada del login): oggi l'invito la fa nascere lo stesso.

**K-4. Il link non è solo quello dell'invito** (percorso intero, non il caso che ha portato la richiesta). Grep sui
nomi del 2026-12-04, da completare dal team BE/FE all'arrivo: `FRONTEND_URL` lo usano anche
`core/api/password_reset_views.py` e `core/services/invito_veste.py`. Il reset della password di un cliente manda un
link a `FRONTEND_URL`, che non è una porta: il cliente reimposta la password e poi il login risponde
`E_PORTA_NON_TROVATA`. Lì il link nasce da una richiesta, quindi la porta è quella della richiesta, non la
principale. ⛔ Ma il link si scrive con l'`url` **della porta registrata** che combacia (`fn_porta_dell_indirizzo`,
§5.14.2 punto 3), mai con l'host grezzo della richiesta: l'host lo sceglie il client, e un link di reset costruito
da lui è il caso classico dell'avvelenamento dell'header `Host` (il token arriva a un sito dell'attaccante). Senza
porta che combaci, niente link. È lavoro BE, ma va nella stessa richiesta, con la consegna
**«censisci ogni link mandato a un cliente e da dove prende l'indirizzo»**.

**K-5. D2 non è scritta da nessuna parte.** La testata e l'avanzamento BE/FE dicono «resta aperta D2 (che cosa
diventa la porta dello shop)», ma nel brief non c'è una sezione D2. La guida `emittenti-fiscali` la risponde già: «il
portale e il negozio passano dalla stessa porta», con la veste `CLIENTE` unica (D-M4, D-VC-1). Ciò che resta aperto è
del negozio (D-M6, la ricevuta), non della porta. Proposta: D2 si chiude così, e `RUOLI_SHOP` vuoto diventa «il
negozio entra dalla porta come il portale, con `CLIENTE`» quando il cantiere del negozio riparte.

#### 5.14.2 La proposta

1. **L'indirizzo pubblico della porta** (K-1). Una colonna `url` in `anagrafiche.emittenti_fiscali_porte`: l'indirizzo
   come lo scrive il super admin, con lo schema (`http`/`https`) e, se c'è, la porta TCP; validato dal DB. La colonna
   `indirizzo` resta la chiave di confronto e l'indice unico, ma diventa **generata** da `url` con
   `fn_porta_indirizzo_canonico` (che è `IMMUTABLE`): due forme della stessa porta non possono divergere. I verbi del
   super admin ricevono l'`url`. Le porte già scritte ricevono `https://` davanti alla forma canonica (non siamo in
   produzione); chi le ha aperte con un'altra forma le corregge dal verbo.
2. **La porta principale** (K-3). Una colonna `principale boolean NOT NULL DEFAULT false`; un indice unico parziale per
   azienda `WHERE principale`; un `CHECK (NOT principale OR attivo)`. La prima porta di un'azienda nasce principale; il
   verbo di modifica sposta il titolo (la nuova lo prende, la vecchia lo perde, in un'istruzione). Spegnere la
   principale le toglie anche «principale»: l'azienda resta senza, finché il super admin ne indica un'altra (rifiutare
   lo spegnimento bloccherebbe la chiusura dell'ultima porta).
3. **Una funzione per la porta di un indirizzo** (K-2, R-PORTE-3): `script.fn_porta_dell_indirizzo(p_indirizzo text)`
   → `porta_id`, `indirizzo`, `percorso` (`/rossi`, `''` per una porta solo host), `emittente_soggetto_ruolo_id`;
   nessuna riga se non combacia. Il confronto è quello di oggi (forma canonica, prefisso a una barra, vince la più
   lunga). Chiamabile da una sessione senza utente (la tabella non ha RLS). `fn_vesti_della_porta` la legge;
   `fn_azienda_della_porta` si ritira nello stesso giro.
4. **Il link di una veste** (R-PORTE-2): `script.fn_url_porta_principale(p_emittente_soggetto_ruolo_id)` → l'`url`
   della porta principale accesa; senza porta principale, un codice nuovo (`E_AZIENDA_SENZA_PORTA`, campo
   `emittente_soggetto_ruolo_id`). `anagrafiche.fn_invita_veste` la chiama per una veste `CLIENTE` prima di farla
   nascere: un invito che non può avere un link non parte (D-PO-3).
5. ⚠️ Costruita con `perimetro_emittente = t`, come `anagrafiche.emittente_billing_account`: le righe sono di
   un'azienda (§5.14.5, il paragrafo «CSV»). **La lista** (R-PORTE-1): `anagrafiche.emittenti_fiscali_porte` in `ui.lista_definizione`, figlia dell'emittente
   come `catalogo.articolo_uom` (`perimetro_emittente = false`: la legge solo il super admin, e le porte non hanno
   perimetro, guida §«Le porte»); colonne `url`, `indirizzo`, `principale`, `attivo`, il padre
   `emittente_soggetto_ruolo_id`, `id`.

**La richiesta al team BE/FE, dopo il giro:** i verbi ricevono l'`url`; il drawer sulla lista; il link dell'invito da
`fn_url_porta_principale` e il nuovo codice; il reset della password (e ogni altro link al cliente, K-4) dalla porta
della richiesta; `GET /api/v1/core/porta/` da `fn_porta_dell_indirizzo` (P-PERCORSO-2); il commento di
`request_context.py`.

#### 5.14.3 Le guide (`scripts/guide_coinvolte.py`, 2026-12-04, sugli otto oggetti delle porte e del catalogo liste)

- `emittenti-fiscali`: **guida indietro** al giro (§«Le porte»: l'indirizzo pubblico, la principale, il nuovo codice
  nella tabella dei rifiuti, la funzione nuova al posto del risolutore). Non la contraddice: il confronto continua a
  non guardare schema, `www.` e porta TCP.
- `architettura-multi-face-auth`: **guida indietro** al giro (il link dell'invito dalla porta principale; la base presa
  al boot la aggiunge il BE con P-PERCORSO-2).
- `configurazione-liste`: coerente, una lista figlia come le altre.
- `contratto-guc-app`: coerente (la funzione nuova si chiama senza GUC, come `fn_vesti_della_porta`).
- `storicizzazione-tabelle`: coerente (le colonne nuove entrano nello storico della tabella).
- `gestione-commesse`: cita solo `ui.lista_definizione`, non toccata.

#### 5.14.4 Decisioni per Tid

| # | Domanda | Proposta |
| --- | --- | --- |
| D-PO-1 | L'indirizzo pubblico: (a) una colonna `url` per porta, `indirizzo` generato da lei; (b) schema dall'installazione e link sulla forma canonica | **(a)**: (b) rompe sui siti solo `www.` e sulle porte TCP, e lega tutte le porte a uno schema ✅ **Tid, 2026-12-04: come proposto.** |
| D-PO-2 | La porta principale: colonna con indice parziale, `principale ⇒ attivo`, la prima nasce principale, spegnerla le toglie il titolo | **Sì** ✅ **Tid, 2026-12-04: come proposto.** |
| D-PO-3 | L'invito di una veste `CLIENTE` su un'azienda senza porta principale | **Rifiutato** (`E_AZIENDA_SENZA_PORTA`): la veste non avrebbe da dove entrare ✅ **Tid, 2026-12-04: come proposto.** |
| D-PO-4 | Una funzione sola per la porta di un indirizzo, `fn_azienda_della_porta` ritirata | **Sì** ✅ **Tid, 2026-12-04: come proposto.** |
| D-PO-5 | D2 si chiude con la guida: negozio e portale dalla stessa porta, veste `CLIENTE`; il resto è D-M6 | **Sì** ✅ **Tid, 2026-12-04: come proposto.** |
| D-PO-6 | R-PORTE-1, -2, -3 in un giro solo, la lista per ultima | **Sì** ✅ **Tid, 2026-12-04: come proposto.** |

#### 5.14.5 La costruzione (via di Tid, 2026-12-04) — scritta, provata e applicata, da committare

**I changeSet** (`20261204-23` … `-33`, nell'ordine dell'apply):

| # | File | Che cosa |
| --- | --- | --- |
| -23 | `20_code/script/…-create-fn-porta-url-canonico` | la forma dell'url pubblico (schema http/https, https di default, `www.` e porta TCP restano, quella dello schema no, percorso con le maiuscole); la validità la dice `fn_porta_indirizzo_canonico` sul risultato, una regola sola |
| -24 | `00_schema/anagrafiche/…-alter-emittenti-fiscali-porte-url-e-principale` | `url` e `principale`; tre CHECK (url nella sua forma, la chiave che deriva dall'url, principale ⇒ accesa), l'indice unico parziale `ix_emittenti_fiscali_porte_emittente_principale`; le righe di dbdev: `https://` + chiave, principale dove l'azienda ha una porta accesa sola |
| -25 | `20_code/script/…-create-fn-porta-dell-indirizzo` | la porta di un indirizzo (R-PORTE-3): id, azienda, chiave, url, percorso |
| -26 | `20_code/script/…-update-fn-vesti-della-porta-dalla-porta` | legge la funzione nuova |
| -27 | `20_code/script/…-drop-fn-azienda-della-porta` | il ritiro (D-PO-4); la preCondition ferma se un corpo la chiama ancora |
| -28 | `20_code/script/…-create-fn-url-porta-principale` | il link dell'azienda (R-PORTE-2), `E_AZIENDA_SENZA_PORTA` |
| -29, -30 | `20_code/anagrafiche/…-fn-crea-porta-emittente…`, `…-fn-modifica-porta-emittente-principale` | l'url e la principale; la modifica prende `p_principale` in coda (`DEFAULT NULL`: le chiamate di oggi restano valide) |
| -31, -32 | `20_code/anagrafiche/…-fn-invita-veste…`, `…-fn-togli-revoca-veste…` | senza porta principale l'invito e il nuovo invito non partono (D-PO-3), dopo il permesso |
| -33 | `20_code/dbops/…-create-fn-pgtap-crea-porta` | la fixture: apre la porta dal verbo, come SUPER_ADMIN di fixture, e rimette il contesto |

CSV: `E_AZIENDA_SENZA_PORTA` in `codici_errore` e `messaggi_errore` (id **1597**); note e messaggio di
`E_PORTA_INDIRIZZO_NON_VALIDO` e la nota di `E_PORTA_NON_TROVATA` aggiornati. La lista (R-PORTE-1): `ui.lista_definizione`
id **116**, codice `anagrafiche.emittenti_fiscali_porte`, sulla tabella, `perimetro_emittente = t` (le righe sono di
un'azienda, come la lista figlia `anagrafiche.emittente_billing_account`), `uso_misura = COMPATTA` (sta in un drawer);
colonne **1191 … 1195** (`url` identificatore, `indirizzo` nascosta nel preset, `principale`, `attivo`, `azioni`); preset
**116** ordinato per `indirizzo`.

**Scelte di costruzione, da sapere:**

- ⚠️ **D-PO-1 con un CHECK, non con una colonna generata.** La decisione diceva «`indirizzo` generato da `url`». Una
  colonna `GENERATED` è vuota nella riga nuova dei trigger `BEFORE` (lo stesso difetto di
  `brief-db-guard-confronto-riga-colonne-generate`), e la tabella ne ha cinque; trasformare la colonna esistente
  vorrebbe `DROP` e `ADD`, coi vincoli e i lettori. Il CHECK `chk_emittenti_fiscali_porte_indirizzo_dall_url` dà la
  stessa garanzia (le due forme non divergono), e i verbi le scrivono insieme.
- **La porta nasce principale se l'azienda non ne ha una**: la prima, e anche la prima dopo che la principale è stata
  spenta. **Riaccendere una porta non le ridà il titolo**: lo si chiede (`p_principale = true`). Chiedere «spenta» e
  «principale» insieme è `E_SCRIPT_CHIAMATA_NON_VALIDA`: il modulo non lo deve mandare.
- **I lucchetti**: la riga dell'emittente `FOR NO KEY UPDATE`, poi la porta. Due aperture insieme non fanno due
  principali, e due modifiche della stessa azienda non si incrociano.
- **Il messaggio di `E_AZIENDA_SENZA_PORTA`** porta il codice dell'azienda (l'id solo se il codice non si vede).
- **Nessuna garanzia ritirata**: la chiave resta canonica e unica (ora derivata), l'invito rifiuta un caso in più.
  L'unico lettore del risolutore ritirato è adeguato (-26).

**Le prove (sullo scratch, in `ROLLBACK`, 2026-12-04):** il lotto passa per intero; `guardrail_forme_changeset` verde
(un `BEGIN ATOMIC` col `COMMENT` nello stesso `sql:` corretto); i pgTAP `anagrafiche/test-porte-url-principale-v1`
(nuovo, 22), `test-porte-emittente-v1` (22, adeguato: il risolutore e la firma nuova), `test-fn-crea-veste-e-invito-v1`
(15) e `test-veste-guard-per-azienda-v1` (12), questi due con la porta della fixture, sono verdi. Il seed simulato (le
14 righe dei CSV) passa i guard del catalogo `ui`.
⚠️ `test-veste-revocata-v1` (adeguato con la fixture) dà sullo scratch 11 ok e 5 not ok, poi si interrompe,
**identico sulla versione di prima del giro**: la prova gira come proprietario, che cancella la veste che il test 16
si aspetta l'app non possa cancellare. I suoi test sul nuovo invito (19-22) la prova non li raggiunge: li vede solo
la corsa col runner dell'app.

**Le guide** (`scripts/guide_coinvolte.py` sui file del giro, 2026-12-04): `emittenti-fiscali` aggiornata (§«Le porte»:
le due forme, la principale, la porta di un indirizzo e i link; i rifiuti; i test; il «Vedi anche» con le tre funzioni
nuove e senza la ritirata); `architettura-multi-face-auth` §8.1 (l'invito vuole la porta principale);
`risorse-umane-e-accessi` (l'invito e il nuovo invito nella tabella dei verbi); `pgtap-come-si-scrive-un-test` (la
fixture). Coerenti: `configurazione-liste`, `contratto-guc-app`, `storicizzazione-tabelle` (lo storico è uno snapshot,
le colonne nuove ci entrano da sole), `architettura-permessi-e-autorizzazioni` (il permesso dell'invito non cambia).
Le altre dell'elenco le porta il CSV delle liste, che nomina tutte le liste: non toccate. I link alle pagine
auto-generate delle funzioni nuove sono nella guida; le pagine ci sono dalla rigenerazione (2026-12-04).

**Per Tid:** ~~l'apply dei `20261204-23` … `-35` e dei CSV; la doc rigenerata; la corsa col runner dei cinque pgTAP
qui sopra (verdi); V-PO-1 e V-PO-2 qui sotto; il commit~~ (2026-12-04).

**La verifica (`/verifica-db`, 2026-12-04, dopo l'apply).** I file del giro coincidono con ciò che è entrato (i
`COMMENT` vivi delle nove funzioni uguali a quelli dei file); GRANT, proprietario, volatilità e `search_path` come le
funzioni sorelle; i CSV hanno il numero giusto di campi e nessun id doppio.

- **Censimenti fatti in più.** `script.fn_riattiva_utente_tecnico` chiama `anagrafiche.fn_togli_revoca_veste`, e ora
  il verbo chiede la porta principale a una veste con l'azienda: **non ne dipende**, perché la veste tecnica è sempre
  `OPERATORE` (`anagrafiche.trgfn_identita_digitali_guard_coerenza`) e solo `CLIENTE` ha l'azienda
  (`chk_identita_digitali_azienda_del_cliente`). Il `CHECK` «principale ⇒ accesa» non si scontra con lo spegnimento
  dell'azienda: quello è bloccato finché l'azienda ha porte accese (`trgfn_prevent_deactivate_if_children`), non le
  spegne a cascata. Nessun pgTAP né seed scrive la tabella fuori dai verbi.
- **Guide che lo script trova e il §5.14.3 non nominava**, tutte **coerenti** (nominano solo oggetti che il giro non
  cambia: `identita_digitali`, `emittenti_fiscali`, `fn_veste_utilizzabile`): `soggetti-e-ruoli-anagrafici` (§«Il
  ponte verso l'account utente»), `processi-pgagent-funzionali`, e le note `anagrafiche/_sincronizzazione-accesso`,
  `_ultimo-super-admin`, `_emittente-del-billing-account`.
- ⚠️ **Il pre-commit `check-i18n-keys` è rosso** sulle quattro chiavi delle colonne della lista 116, finché il FE non
  le aggiunge ai locales (§5.14.6 punto 2). È lo stesso passaggio del giro T13 (lista PSP, 2026-11-30): non è un
  difetto del giro, ma il commit DB va fatto sapendolo.
- **V-PO-1, per Tid: un `COMMENT` rimasto indietro.** Quello di `script.fn_porta_indirizzo_canonico` dice ancora «la
  usano il CHECK …, i verbi che la scrivono e script.fn_azienda_della_porta»: la funzione è ritirata (`-27`), e oggi la
  usano anche `script.fn_porta_url_canonico` e `script.fn_porta_dell_indirizzo`. Il changeSet `-23` è applicato:
  serve un changeSet nuovo, solo `COMMENT ON FUNCTION`. **Proposta: sì**, nel commit del giro. ✅ **Tid, 2026-12-04: come proposto.**
- **V-PO-2, per Tid: il percorso della base è minuscolo.** `script.fn_porta_dell_indirizzo` rende `percorso` dalla
  chiave (`/rossi`), mentre l'`url` tiene le maiuscole scritte dal super admin (`https://…/Rossi`): la base della
  pagina (§5.14.6 punto 5) e i link al cliente prenderebbero due grafie dello stesso percorso. Se il server che serve
  il sito distingue le maiuscole, una delle due non risponde. **Proposta: il percorso si legge dall'`url`** (ciò che
  segue l'host), con un changeSet nuovo sulla funzione; il confronto resta sulla chiave. Prima del punto 5 del BE. ✅ **Tid, 2026-12-04: come proposto.** Fatto:
  `20261204-35` (il percorso è ciò che segue l'host nell'`url`), e il test 14 di `test-porte-url-principale-v1`
  chiede la porta `/Rossi` da `/rossi` e vuole `/Rossi`. V-PO-1: `20261204-34`. Prova sullo scratch, 2026-12-04: i
  due in `ROLLBACK`, `test-porte-url-principale-v1` 21/22 senza (il 14 aspetta il nuovo) e 22/22 con,
  `test-porte-emittente-v1` 22/22 senza e con; guardrail verdi. La guida `emittenti-fiscali` dice la grafia del percorso.

#### 5.14.6 La richiesta al team BE/FE (dopo l'apply del §5.14.5)

Chi cambia per primo: il DB. Fino all'adeguamento del BE: la creazione e la modifica delle porte funzionano come
prima (stessa chiamata; l'indirizzo senza schema diventa `https://…`); **l'invito di un cliente su un'azienda senza
porta principale risponde `E_AZIENDA_SENZA_PORTA`**, che il BE non conosce ancora (punto 6).

1. **Le porte, i verbi.** `fn_crea_porta_emittente(azienda, indirizzo)` non cambia firma: l'indirizzo che scrive il
   super admin diventa l'url pubblico. `fn_modifica_porta_emittente(id, indirizzo, attivo, principale)`: il quarto
   argomento è nuovo, `NULL` lascia il titolo, `true` lo dà alla porta (e lo toglie alla principale di prima), `false`
   lo toglie. Il `PATCH …/porte/<porta_id>/` riceve `principale`; il modulo non manda «spenta» e «principale» insieme.
2. **La lista** (R-PORTE-1): codice `anagrafiche.emittenti_fiscali_porte` (id 116). Il `GET …/porte/` diventa la pagina
   della lista, filtrata sul padre `emittente_soggetto_ruolo_id` (colonna della tabella, non a catalogo); il drawer
   passa a `ListaConFormInline` + `useDrawerListaConForm`. Chiavi i18n da aggiungere:
   `anagrafiche.emittenti_fiscali_porte.col_url`, `.col_indirizzo`, `.col_principale`, `.col_attivo`. La lista ha
   `perimetro_emittente = t`: verificare che, col SUPER_ADMIN su «tutti gli emittenti», il drawer aperto dalla riga
   dell'emittente non chieda di scegliere l'emittente (come fa oggi `anagrafiche.emittente_billing_account`).
3. **Il link dell'invito** (R-PORTE-2): per la veste `CLIENTE`, `InvitoVeste.spedisci` compone il link da
   `script.fn_url_porta_principale(<azienda della veste>)`; il fornitore resta su `FRONTEND_URL`. Vale anche per il
   nuovo invito.
4. **Ogni link mandato a un cliente** (K-4, censimento all'arrivo, non solo i file noti): il link che nasce da una
   richiesta (il reset della password, `core/api/password_reset_views.py`; ogni altro trovato) si scrive con l'`url`
   della porta che `script.fn_porta_dell_indirizzo(indirizzo_della_richiesta)` rende, **mai con l'host della
   richiesta**; nessuna porta, nessun link. Un link che non nasce da una richiesta usa la porta principale (punto 3).
   Si chiede: **«censisci ogni link mandato a un cliente e da dove prende l'indirizzo»**.
5. **La base della pagina** (P-PERCORSO-2): `GET /api/v1/core/porta/` legge `percorso` da
   `script.fn_porta_dell_indirizzo` (`/rossi`; vuoto per una porta solo host, e nessuna riga fuori dalle porte): la
   base è il percorso più `/`, oppure `/`. ⚠️ Con V-PO-2 (`20261204-35`) il `percorso` tiene le maiuscole
   dell'`url` (`/Rossi`, anche quando la richiesta arriva da `/rossi`): applicato il 2026-12-04.
6. **I codici**: `E_AZIENDA_SENZA_PORTA` nuovo (da `fn_invita_veste`, `fn_togli_revoca_veste`,
   `fn_url_porta_principale`; campo `emittente_soggetto_ruolo_id`) nella policy generata e nell'i18n; il messaggio e la
   soluzione di `E_PORTA_INDIRIZZO_NON_VALIDO` sono cambiati (`error_messages_fallback.py`).
7. **Il ritiro**: `script.fn_azienda_della_porta` non c'è più; la nominano un commento di
   `core/services/request_context.py`. La voce `indirizzo_della_richiesta` del catalogo BB backend l'ha corretta la
   sessione DB nel commit del giro (2026-12-04; l'indice generato non cambia).
8. **I test Django** che invitano o reinvitano una veste `CLIENTE` su un'azienda di fixture aprono prima la sua porta
   con `dbops.fn_pgtap_crea_porta(<emittente_soggetto_ruolo_id>)` (`fn_pgtap_crea_mondo_cliente` non la apre). Le
   vesti nate da `dbops.fn_pgtap_crea_veste` (come `crea_veste_cliente` di `db_e2e.py`) non passano dall'invito e non
   cambiano.
9. **Le guide del BE**: `architettura-multi-face-auth` §8.1, il passo 3 (il link dalla porta principale), quando il
   punto 3 è fatto.

#### Avanzamento BE/FE (sessione `dev/backend-tid`, 2026-12-04) — committato

Tutti e nove i punti. ⭐ Le scelte che Tid può voler rivedere sono in fondo.

1. **I verbi.** `EmittentiFiscaliPorteRepository.modifica_porta` chiama il verbo a quattro argomenti; il `PATCH`
   riceve `principale`. ⛔ Una modifica senza `indirizzo` rimanda al verbo l'**`url`** della porta, non la chiave:
   la chiave avrebbe riscritto l'url senza `www.` e senza porta TCP (test 6 di `test_emittente_porte_db`).
   `principale: true` su una porta spenta è 400 `E_ANAG_VALIDAZIONE` sul campo `principale`, prima del verbo (che
   lo rifiuterebbe come chiamata sbagliata).
2. **La lista.** `GET …/porte/` è la pagina della lista 116 (`lista_codice`, `RicercaFull` su `url` e `indirizzo`,
   ordine sulle quattro colonne, `pagina_con_totale`). Drawer su `ListaConFormInline` + `useDrawerListaConForm`,
   form nuovo `EmittenteFiscalePortaForm` (scrive l'`url`), store `emittentiFiscaliPorte` (`storePerIstanza`,
   `emittenteParam`). Il perimetro: `con-emittente` + `emittente-fiscale-id` = l'azienda del drawer, quindi il
   SUPER_ADMIN su «tutti» non deve scegliere. Azione di riga «Rendi principale» (accese non principali). Le quattro
   chiavi i18n ci sono: `check-i18n-keys` verde.
3. **Il link dell'invito.** `InvitoVeste.spedisci(…, emittente_soggetto_ruolo_id=)`: con l'azienda,
   `PorteRepository.url_porta_principale`; senza (il fornitore), `FRONTEND_URL`. La base si calcola prima della mail
   e fuori dal `try`: `E_AZIENDA_SENZA_PORTA` sale col suo codice e non diventa «mail non partita». Il reinvio passa
   dalla stessa strada (`_invia_invito_common`).
4. **K-4, il censimento.** I link mandati fuori sono **due**: l'invito (punto 3) e il reset della password. Le
   approvazioni dei prezzi vanno a un operatore e non portano link; i template email a catalogo non hanno indirizzi
   cablati. Il reset: `porta_della_richiesta(request)` (BB nuovo, `core/services/porta_della_richiesta.py`) → l'`url`
   della porta; senza porta, nessun link, tranne per l'operatore (veste `OPERATORE` utilizzabile), che non entra da
   una porta e lo riceve da `FRONTEND_URL` (configurazione, non l'host del client; corretto dopo la verifica). La
   porta si legge prima di cercare la credenziale: un percorso sbagliato non dipende da chi esiste.
5. **La base della pagina.** `GET /api/v1/core/porta/` (`PortaDellaPaginaView`: anonima, `PortaRateThrottle`
   60/1m, contatore suo) rende `{"base": "/Rossi/"}` o `/`. FE: `main.js` chiede la base (`leggiBaseDellaPorta`)
   prima del mount e crea il router con `creaRouter(base)`; `export default router` ritirato (chi sta in `core` usa
   `routerApp()`). `ripartiDalBoot()` riparte dalla radice del router, cioè dalla porta.
6. **I codici.** Policy rigenerata (DB non avanti rispetto a git: tre righe di differenza, tutte attese);
   `E_AZIENDA_SENZA_PORTA` nel ripiego, senza `%s`; il ripiego di `E_PORTA_INDIRIZZO_NON_VALIDO` allineato. Il FE
   non ha uno spazio i18n per i codici: il messaggio è quello del BE.
7. **Il commento** di `request_context.py` nomina `fn_porta_dell_indirizzo` e i suoi lettori.
8. **I test Django.** Aprono la porta prima dell'invito: `test_creazioni_dalle_madri_db` (e il caso nuovo «senza
   porta principale → `E_AZIENDA_SENZA_PORTA`»), `test_revoca_veste_db` (idem al nuovo invito). Gli altri test che
   invitano fingono il repository (`PorteRepository` finto nei test di service).
9. **Le guide.** `architettura-multi-face-auth`: §7.3 la base della pagina, §8.1 passo 3 il link dell'invito, §8.3 il
   link del reset. `emittenti-fiscali`: la lista a video e la base della pagina. Manuali: `api_emittenti_fiscali` §8,
   `api_password_reset`, `api_throttling`, `api_routing_core`, `api_invito_portale_shop`. Cataloghi BB (BE e FE)
   e indici rigenerati.

**Test** (solo dei moduli toccati): DB e2e `test_emittente_porte_db` (9, quattro nuovi), `test_creazioni_dalle_madri_db`,
`test_revoca_veste_db` (un caso nuovo), `test_login_credenziale_db`, `test_lista_proiezione_campo_sorgente`, presidi
di rotte e perimetro; unit `test_porta_views` (nuovo, 7), `test_invito_veste` (due nuovi), `test_password_reset` (due
nuovi), `test_invito_portale_service`, `test_emittenti_fiscali_api` (uno nuovo), OpenAPI e partenza delle liste;
vitest `EmittenteFiscalePorteDrawer.spec` (riscritto, 5), `porta.spec` (nuovo), `auth.spec` (il 12 sulla base). Ruff,
mypy, ESLint, i guard FE e gli hook del pre-commit: verdi.

**Le scelte da rivedere (Tid):** ~~la colonna «principale» il catalogo la rende sì/no, e potrebbe voler essere un
`predefinito` (sarebbe una richiesta al DB, `formato`)~~: sì, deciso da Tid il 2026-12-04; la riga 1193 di
`ui.lista_colonna` passa a `formato = predefinito`, insieme alle quattro della voce del registro dei residui
«Le colonne predefinito delle liste»; l'icona di «Rendi principale» è `MANAGE_ICONS.PREDEFINITO`;
il ritmo di `/core/porta/` è 60 al minuto per IP; se `/core/porta/` non risponde la pagina parte da `/`;
~~il reset della password chiesto fuori dalle porte manda il link da `FRONTEND_URL` a chiunque~~: risolto il
2026-12-04 (Tid, dopo la verifica), «nessuna porta, nessun link» tranne per l'operatore. Fuori dalle porte il link
parte da `FRONTEND_URL` solo se la credenziale ha una veste `OPERATORE` utilizzabile
(`list_vesti_della_porta` sulla porta admin); altrimenti né token né mail, stessa risposta. Test 1c e 1d di
`test_password_reset` (rossi col comportamento di prima).

**Verifica (2026-12-04, sessione di revisione).** Il limite di ciò che il super admin scrive era rimasto 255, la
misura della chiave `indirizzo`, mentre il campo è diventato l'`url` (`varchar(300)`): un url valido più lungo
della sua chiave (schema, `www.`, porta TCP) era rifiutato prima del DB. Ora `PORTA_URL_MAX_LEN = 300` nel service
(POST e PATCH) e nell'OpenAPI, `FIELD_LENGTH.PORTA_URL_MAX` nel form; test 10 di `test_emittente_porte_db`
(rosso col 255).

### 5.15 La costruzione dell'iscrizione: i lotti chiusi

Il piano dei lotti (§5.15.1) e i lotti da fare restano nel documento vivo.

#### 5.15.2 Il lotto L1: che cosa dice il catalogo (letto su dbdev il 2026-12-04)

- Il comune di nascita è `soggetti.comune_id` → `config.comuni` («comuni italiani ed esteri»: provincia → regione →
  stato). Il codice catastale sta nel JSON `extra_country ->> 'codice_catastale'` del comune; quello di uno stato
  estero (il codice `Z…` del codice fiscale di chi è nato fuori dall'Italia) nello stesso JSON di `config.stati`.
- `config.comuni` non ha un segno «soppresso» né una storia dei codici: è il catalogo dei comuni come sono oggi.
- Il soggetto non ha uno «stato di nascita»: `stato_id` è lo stato dell'identificativo fiscale (sceglie il
  validatore e fa la chiave), non il luogo di nascita.
- `sesso = 'X'` è un valore ammesso («serve ma non si può stabilire»).
- Il BE (`cf_validator_it.valida_cf_congruenza_it`) confronta data, sesso e codice catastale, con l'omocodia; il
  cognome e il nome non li confronta. La forma (carattere di controllo, omocodia) la valida già il DB
  (`script.fn_valida_codice_fiscale`).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-CF-1 | **Il luogo di nascita all'estero.** Il codice fiscale di chi è nato fuori dall'Italia porta il codice `Z…` dello stato. Il soggetto ha solo il comune di nascita | Il codice atteso è quello del comune se il comune è italiano, quello del **suo stato** se il comune è estero; senza comune di nascita il luogo non si confronta (il resto sì). Niente colonna nuova «stato di nascita»: il comune estero porta già il suo stato ✅ **Tid, 2026-12-05: come proposto.** |
| Q-CF-2 | **I comuni soppressi o fusi.** Chi è nato in un comune che oggi non esiste ha un codice fiscale col codice catastale di allora, e il catalogo non lo conosce: col comune di oggi il confronto lo rifiuta | Il luogo si confronta **solo se il codice del codice fiscale è un codice del catalogo** (un comune o uno stato): un codice che il catalogo non conosce non si giudica. Il limite si scrive nella guida: un codice inventato col luogo sconosciuto passa il confronto del luogo, ma resta fermo da data, sesso, nome e cognome e dal carattere di controllo. La storia dei codici catastali (un seed ISTAT delle variazioni) è il passo che chiude il limite, fuori da questo giro ✅ **Tid, 2026-12-05: come proposto.** |
| Q-CF-3 | **Il codice fiscale vero e incoerente.** L'Agenzia delle entrate ha assegnato codici che non seguono la regola (omocodie, errori d'ufficio): il codice è giusto perché è quello scritto sulla tessera. Il guard dei soggetti (D-IC-1) lo fermerebbe per sempre | Il guard ferma l'operatore; il **SUPER_ADMIN** scrive un codice incoerente, come oggi corregge l'identificativo fuori dalla finestra. L'iscrizione anonima lo rifiuta sempre: chi ha un codice così passa dall'operatore. Cognome e nome si confrontano con la regola delle consonanti e delle vocali, tolti accenti, apostrofi e spazi ✅ **Tid, 2026-12-05: come proposto.** |

#### 5.15.3 Il lotto L2: le utility aperte all'iscrizione (2026-12-04) — applicato da Tid il 2026-12-05

| ChangeSet | Che cosa |
| --- | --- |
| `20261204-36` | `emittenti_fiscali_utilities.aperta_iscrizione boolean NOT NULL DEFAULT false`, i COMMENT della colonna e della tabella |
| `20261204-37` | Il guard della riga (`a10_aperta_senza_pdp`, `BEFORE INSERT OR UPDATE … WHEN (NEW.aperta_iscrizione)`): un'utility col PDP non si apre, `E_UTILITY_PDP_NON_APRIBILE` |
| `20261204-38` | Il guard di `config.utilities` (`a10_pdp_su_aperta`, `BEFORE UPDATE … WHEN` il PDP che si accende): un'utility aperta in qualche azienda non passa a chiedere il PDP, `E_UTILITY_APERTA_ISCRIZIONE` |
| `20261204-39` | `anagrafiche.fn_utility_aperte_iscrizione(azienda)`: le utility aperte, `STABLE`, `INVOKER` (le due tabelle non hanno RLS); il PDP non si filtra, lo garantiscono i due guard |
| CSV | I due codici in `codici_errore.csv` e `messaggi_errore.csv` (id 1598, 1599) |
| pgTAP | `anagrafiche/test-utility-aperte-iscrizione-v1` (11) |

**Scelte di costruzione.** La colonna si scrive dalla strada della riga, il DML dell'app (§5.6.5, punto 2): nessun
verbo nuovo. «L'azienda NULL» risponde `E_SCRIPT_CHIAMATA_NON_VALIDA`, come le funzioni delle porte.

**La prova** (`scripts/prova_changeset.py`, sullo scratch, 2026-12-04): estratto per intero; il pgTAP nuovo 11 su 11;
con i due codici simulati (lo YAML nello scratchpad al posto del mirror) verdi
`script/test-catalogo-messaggi-errore-completo`, `dbops/test-comment-al-presente-v1`, `dbops/test-riferimenti-morti-v1`,
`script/test-colonne-fuori-confronto-v1`, `script/test-rubinetto-primo-motivo-v1`,
`dbops/test-vw-codici-errore-motivo-nominato`. Nessun pgTAP esistente cambia `richiede_pdp` né scrive righe aperte.

**Le guide** (`scripts/guide_coinvolte.py` sui due oggetti, 2026-12-04)

| Guida o nota | Esito |
| --- | --- |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md) §«Le utilities che l'azienda gestisce» | **indietro, aggiornata nel lotto**: le utility aperte, i due codici, la funzione nel «Vedi anche» |
| [generazione-cliente](../../../guide/generazione-cliente.md), `_emittente-del-billing-account` | **indietro al lotto L8**: il cliente che nasce dall'iscrizione, sull'utility aperta e sull'azienda della porta |
| [gestione-delle-istanze-utility](../../../guide/gestione-delle-istanze-utility.md), [gestione-dei-pagamenti](../../../guide/gestione-dei-pagamenti.md) | coerenti: il PDP e le utility gestite restano come li descrivono |

**Per la richiesta al team BE/FE:** spostata il 2026-12-06 nel documento vivo, §5.15.13 («Ciò che i lotti chiusi lasciano a L8 e L9»), dove si consolida con L9.

**Per Tid:** l'apply di `20261204-36` … `-39` e dei due CSV; la doc auto-generata; la corsa del pgTAP nuovo col runner.

#### 5.15.4 Il lotto L3: il soggetto da verificare (2026-12-05) — applicato, verde, committato

| ChangeSet | Che cosa |
| --- | --- |
| `20261204-40` | `soggetti.da_verificare boolean NOT NULL DEFAULT false`, col COMMENT |
| `20261204-41` | Il guard `trg_soggetti_a05_guard_da_verificare_ins_upd`: il segno lo scrive solo il proprietario della tabella, cioè i verbi (`E_SOGGETTO_VERIFICA_SOLO_DAL_VERBO`, la forma del segno della revoca); il salvataggio che lo riscrive com'era passa |
| `20261204-42` | `anagrafiche.fn_soggetto_da_verificare_del_billing_account(conto)`: il soggetto del conto se è da verificare, altrimenti `NULL`. `STABLE`, `DEFINER` (il conto è sotto RLS), forma di `fn_utility_del_billing_account`. La strada conto → soggetto dei due freni, scritta una volta |
| `20261204-43` | `script.fn_check_fattura_emettibile`: il motivo nuovo `E_FATTURA_SOGGETTO_DA_VERIFICARE`, **primo**, prima della riga senza aliquota; valori: la fattura e il nome del cliente |
| `20261204-44` | Il guard della ricevuta `trg_ricevute_a10_guard_soggetto_da_verificare_ins` (`BEFORE INSERT`): la ricevuta è emessa quando nasce, e il cliente da verificare non la riceve (`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`) |
| `20261204-45` | `anagrafiche.fn_check_verifica_soggetto(soggetto)`: la check pura (§12.5) di «un conto del soggetto con l'azienda dell'utente di sessione», `E_SOGGETTO_VERIFICA_FUORI_AZIENDA`; `DEFINER`, per vedere i conti sotto RLS |
| `20261204-46` | `anagrafiche.fn_verifica_soggetto(soggetto)`, `DEFINER`: livello `TUTTO` sul cliente (`script.fn_guard_livello`), poi il primo motivo della check (`script.fn_raise_primo_motivo_se_presente`); spegne il segno e rende se era acceso |
| `20261204-47` | La fixture `dbops.fn_pgtap_segna_da_verificare(soggetto)`: accende il segno come farà la conferma (lotto L8), solo dove sono ammessi i dati di sviluppo |
| CSV | I quattro codici in `codici_errore.csv` e `messaggi_errore.csv` (id 1600 … 1603) |
| pgTAP | `anagrafiche/test-soggetto-da-verificare-v1` (19); `script/test-rubinetto-primo-motivo-v1`, il conto da 63 a 64 (il verbo è un sito nuovo dell'helper) |

**Scelte di costruzione.**
- **La verifica è idempotente**: su un soggetto già verificato il verbo passa i controlli e rende `false`, come
  la revoca di una veste già revocata. Nessun codice «non è da verificare».
- **Il perimetro è una check, non un guard nel verbo** (linee-guida-sql §5, §12): il backend la legge per
  proporre o nascondere la verifica, e il verbo la solleva. Il livello resta nel verbo: è un permesso, e il
  pulsante lo nasconde dalla mappa dei permessi.
- **Il motivo del soggetto viene prima della riga senza aliquota**: dice se la fattura può andare a quel cliente;
  la riga si corregge dopo.
- **La ricevuta solo all'`INSERT`**: lo spostamento di una ricevuta già emessa su un altro conto non è
  un'emissione, e lo giudica il guard del canale.
- **Nessun bersaglio** negli errori: `config.tipi_entita` non ha il soggetto.

**La prova** (`scripts/prova_changeset.py`, sullo scratch, 2026-12-05): estratto per intero. Il pgTAP nuovo è 16 su
18: i test 4 e 7 (l'app scrive il segno da sé) sono rossi **solo** nella prova, che gira da `zeroerp_owner`, cioè
da proprietario, e il proprietario passa per costruzione. Li decide il runner `app`. Il test riaccende il segno
dopo il 7, così gli altri non dipendono dal runner. Verdi, con i codici simulati (YAML nello scratchpad):
`vendite/test-fattura-cancello-iva-v1`, `script/test-catalogo-messaggi-errore-completo`,
`dbops/test-comment-al-presente-v1`, `dbops/test-riferimenti-morti-v1`, `script/test-colonne-fuori-confronto-v1`,
`script/test-rubinetto-primo-motivo-v1` (col 64), `dbops/test-vw-codici-errore-motivo-nominato`,
`shop/test-ricevute-nella-grammatica-documenti-v1`. `dbops/test-definer-senza-public-v1` è verde col loop dei grant
in coda all'estratto (`90_end/ci_apply/20260205-41`).

⛔ **Non provato, e dichiarato nel pgTAP**: la ricevuta vera rifiutata. La ricevuta vuole un conto del canale shop,
e nessuna strada del database ne crea uno (`fn_crea_billing_account` non ammette `canale_origine`, immutabile dopo
la nascita): è il limite già dichiarato da `shop/test-ricevute-nella-grammatica-documenti-v1`. Sono provati il
montaggio del guard, il suo ordine dopo il guard del canale e il BB che legge, lo stesso del freno della fattura.

**Le garanzie ritirate.** GR-I-3 (§5.6.5) è in atto: l'emissione dipende anche dal soggetto. Lato DB
`trgfn_fatture_guard_stato` rende i motivi che riceve, e `fn_ricalcola_riepilogo_iva_fattura` nomina la check
solo in un commento. Nessuna funzione copia le righe dei soggetti (le due porte di creazione e
`fn_applica_crea_utente_tecnico` li fanno nascere col default).

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del lotto, 2026-12-05)

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro, aggiornata nel lotto**: §«Il soggetto da verificare», il verbo e la check nel «Vedi anche» |
| [fatturazione](../../../guide/fatturazione.md) | **indietro, aggiornata nel lotto**: il cancello all'emissione coi due motivi, e sul lotto una fattura rifiutata ferma l'allineamento |
| [architettura-multi-face-auth](../../../guide/architettura-multi-face-auth.md) §6 | **indietro, aggiornata nel lotto**: la ricevuta del cliente da verificare |
| [iva-risolutore-di-riga](../../../guide/iva-risolutore-di-riga.md) | coerente: descrive il motivo dell'aliquota, che non cambia |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `risorse-umane-e-accessi` | coerenti per L3: nominano i soggetti con regole che il lotto non cambia (il cliente nato dall'iscrizione è del lotto L8) |

`vendite.trgfn_fatture_guard_stato` non lo cita nessuna guida: la `fatturazione` ora descrive il cancello e
nomina la check, che è il concetto; il trigger resta un dettaglio.

**Per la richiesta al team BE/FE:** spostata il 2026-12-06 nel documento vivo, §5.15.13 («Ciò che i lotti chiusi lasciano a L8 e L9»), dove si consolida con L9.

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-05, insieme al giro 1 di
[brief-db-immutabilita-parla-per-prima](../../work-in-progress/brief-db-immutabilita-parla-per-prima.md) §8.10):
- **Il guard del segno in `a05`, non in `a10`.** La norma delle fasi, scritta lo stesso giorno da quel giro
  (D-IM-1-bis, `linee-guida-trigger`), mette «solo dal verbo, solo dal proprietario» in `a05`, come i
  `*_a05_stato_solo_dal_verbo_upd`. `20261204-41` corretto: `trg_soggetti_a05_guard_da_verificare_ins_upd`; parla
  prima dei guard di valore dei soggetti.
- **Il ramo `INSERT` del guard non era costruito**: il test 19, l'app crea un soggetto col segno acceso (la riga del
  cliente copiata, tranne `id` e colonne generate). Da owner riceve `uq_soggetto_codice`, perché il guard passa per
  costruzione: lo decide il runner `app`, come il 4 e il 7.
- I corpi confrontati col vivo (`-43` con `pg_get_functiondef`): solo il motivo nuovo; le 12 guide di
  `guide_coinvolte.py` sono quelle della tabella sopra, con l'esito.
- La prova congiunta col giro 1 (scratch, ordine del migrate, codici e registro simulati): estratto intero, catalogo
  identico; il pgTAP nuovo 16 su 19 da owner (4, 7, 19, attesi); `script/test-rubinetto-primo-motivo-v1` e
  `vendite/test-fattura-cancello-iva-v1` verdi.

**L'esito** (Tid, 2026-12-05): `20261204-40` … `-47` e i due CSV applicati, i pgTAP verdi col runner (anche i test
4, 7 e 19, che la prova da proprietario non poteva vedere), la doc auto-generata rigenerata. Committato insieme al
lotto L2 e al formato `predefinito` delle liste.

#### 5.15.5 Il lotto L1: il codice fiscale coerente con la persona (2026-12-05) — applicato, verde, committato

| ChangeSet | Che cosa |
| --- | --- |
| `20261205-08` | Le quattro parti del codice fiscale, building block di dominio: `script.fn_codice_fiscale_cognome`, `_nome` (consonanti e vocali, tolti accenti con `unaccent`, apostrofi e spazi), `_data` (anno, lettera del mese, giorno +40 per `F`), `_luogo` (il codice catastale del comune se italiano, quello del suo stato se estero, Q-CF-1) |
| `20261205-09` | La check pura `script.fn_check_codice_fiscale_coerente(cf, cognome, nome, data, sesso, comune)`: i motivi `E_CF_INCOERENTE_COGNOME`, `_NOME`, `_DATA_NASCITA`, `_SESSO`, `_LUOGO_NASCITA`, ciascuno col suo `campo`. Scioglie l'omocodia; un codice non di forma rende `[]` (la forma la giudica `a10_valida_cf_piva`); sesso `X` o assente e data o comune assenti non si confrontano; il luogo solo se il codice letto è nel catalogo (Q-CF-2) |
| `20261205-10` | Il guard `trg_soggetti_a11_guard_cf_coerente_ins` / `_upd`: dopo i guard di forma e di sesso (`a10`); solo stato `IT` e formato `ALFANUM_16` (PR, DI); all'`UPDATE` solo se cambia uno degli otto campi che compongono o scelgono la regola; il SUPER_ADMIN passa (Q-CF-3), senza utente di sessione (migrate, iscrizione anonima) giudica |
| `20261205-11` | La fixture `dbops.fn_pgtap_cf_libero(cognome, nome, sesso, data, comune)`: un codice libero e coerente, composto con le stesse quattro parti (varia la data se non è data, l'omocodia se lo è) |
| `20261205-12` … `-14` | I tre chiamanti del database passano i dati della persona: `dbops.fn_pgtap_crea_soggetto_pf`, `dbops.fn_pgtap_crea_operatore_umano`, `anagrafiche.fn_provisiona_dati_di_sviluppo` (corpi dal changeSet precedente, verificati uguali al vivo) |
| `20261205-15` | Si ritira `dbops.fn_pgtap_cf_libero()` senza argomenti: rendeva sempre `TST?P?80A01H501`, che il guard rifiuta. Precondizione: nessun corpo vivo la chiama |
| CSV | I cinque codici in `codici_errore.csv` (DATO_ERRATO) e `messaggi_errore.csv` (id 1604 … 1608) |
| pgTAP | Nuovo `anagrafiche/test-soggetti-cf-coerente-v1` (22). `dbops/test-character-n-v1`: tre funzioni nuove col `sesso` (bpchar) in firma nel registro. Adeguati 23 file che scrivono persone: 13 dalla fixture senza argomenti, 3 coi codici precalcolati in una tabella temporanea, 7 coi codici scritti a mano (sotto) |

**Scelte di costruzione.**
- **La fase `a11`**, non `a10`: la coerenza presuppone la forma (`a10_valida_cf_piva`) e il sesso ammesso
  (`a10_guard_sesso_policy`); l'ordine alfabetico dei nomi la mette dopo, e il messaggio che arriva è quello più
  vicino all'errore.
- **Le parti sono di dominio, non della fixture** (regola del 2): la check e la fixture compongono il codice con
  le stesse quattro funzioni, e un test non può avere una regola diversa da quella che il guard applica.
- **Il primo motivo**, nell'ordine cognome, nome, data, sesso, luogo, con `dettaglio.campo` che porta il BE sulla
  colonna giusta (`script.fn_raise_primo_motivo_se_presente`).
- **La data senza giorno-di-donna**: il giorno si confronta modulo 40; il sesso lo giudica il suo motivo, così
  una donna col sesso `M` riceve «sesso», non «data».
- **La fixture vecchia si ritira, non resta accanto**: un test che la chiama ancora fallisce con «la funzione non
  esiste», invece di un rifiuto del guard da decifrare.

**I pgTAP adeguati.** Tre schemi di rottura, tutti nel test, nessuno nella regola:
- la fixture senza argomenti (13 file): la chiamata coi dati della persona che il test scrive;
- i codici precalcolati nella tabella del suffisso (`test-soggetti-ruoli-guard-natura-ammessa`,
  `test-soggetti-guard-cf-piva-obbligatori`, `test-dati-societari-policy`): coerenti col soggetto, e in
  `cf-piva-obbligatori` uno per `INSERT`, perché i tre soggetti hanno nomi diversi;
- i codici scritti a mano di un'altra persona (`test-identita-digitali-guard-coerenza`,
  `test-risorse-umane-guard-identita-attiva-v1`, `script/test-fn-guard-soggetto-pf-pura`,
  `test-fn-crea-indirizzo-soggetto`, `test-fn-crea-risorsa-umana`, `test-fn-crea-soggetto-pf`,
  `test-soggetti-indirizzi-required`): la fixture coi dati. In `test-fn-crea-soggetto-pf` il test 5 (codice
  duplicato) ora ripete **la stessa persona** del test 1: il guard della coerenza parla prima dell'indice, e il
  codice di Ponzi su Bianchi Anna sarebbe «incoerente», non «duplicato».

Restano scritti a mano i codici dei test che si fermano prima del guard (cognome vuoto, email assente, unità
organizzativa assente): non arrivano alla riga.

**La prova** (`scripts/prova_changeset.py`, sullo scratch, 2026-12-05): estratto per intero, catalogo identico
prima e dopo; i cinque codici simulati (YAML nello scratchpad). 56 pgTAP: i 54 file che scrivono soggetti o leggono
le funzioni toccate, più i presidi. Verdi: il pgTAP nuovo (22 su 22), `dbops/test-character-n-v1`,
`script/test-rubinetto-primo-motivo-v1` (da 64 a 65: il guard è un sito nuovo dell'helper),
`script/test-catalogo-messaggi-errore-completo`, `dbops/test-comment-al-presente-v1`, `dbops/test-riferimenti-morti-v1`,
`script/test-colonne-fuori-confronto-v1`, `dbops/test-vw-codici-errore-motivo-nominato`,
`dbops/test-definer-senza-public-v1` e tutti i file adeguati. Restano rossi, **uguali** con la versione di `HEAD` e
senza il lotto: `config/test-porta-tabelle-accesso-v1` 5, 6, 7 (la porta delle tabelle, da proprietario) e 12
(`E_UTENTE_TECNICO_GIA_ESISTE`, i dati dello scratch); `anagrafiche/test-identita-digitali-guard-coerenza` 1 e 9
(le fixture dello scratch); i rossi già presenti di `test-billing-account-guard-cf-confrontabile-v1`,
`test-soggetti-titoli-iva-tipo-soggetto-v1`, `test-soggetto-natura-identificativo-ruoli-v1`;
`test-clienti-garanzia-tipo-catalogo-v1` si interrompe anche senza il lotto. ⛔ **Non provato**:
`anagrafiche/test-soggetti-indirizzi-required` apre quattro transazioni sue (il guard `DEFERRABLE`) e la prova non lo
lancia: lo decide il runner. Cancelli: `guardrail_forme_changeset`, `_comment_al_presente`, `_sql_letterali`,
`_timestamp_senza_fuso`, `_pgtap_preambolo`, `_pgtap_testo_catalogo` verdi.

**Le garanzie ritirate.** Dal lotto **ogni** scrittore di una persona italiana col codice fiscale passa il
confronto: il BE, le madri, le fixture, il provisioning, il migrate. Un codice incoerente già scritto resta: il
guard dell'`UPDATE` lo giudica solo quando cambia uno dei campi che lo compongono, e allora va corretto insieme.
I test Django e le fixture del BE che creano o modificano persone con codici di un'altra persona si rompono
(richiesta sotto).

**Le guide** (`scripts/guide_coinvolte.py` sugli oggetti del lotto, 2026-12-05)

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro, aggiornata nel lotto**: il terzo punto di controllo, «Il codice fiscale corrisponde alla persona», l'ordine dei controlli, la check, il guard e le quattro parti nel «Vedi anche» |
| [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md) | **indietro, aggiornata nel lotto**: la firma della fixture, §«Il codice fiscale di una persona è coerente coi suoi dati» |
| `_identificativo-fiscale` | coerente: la forma e la chiave dell'identificativo non cambiano |
| `gestione-degli-indirizzi`, `configurazione-e-gestione-parametri`, `gestione-conti-bancari`, `riclassificazione-vie`, `_indirizzo-libero`, `risorse-umane-e-accessi` | coerenti: nominano i soggetti o i comuni con regole che il lotto non cambia |

`script.fn_valida_codice_fiscale` e il dispatch della forma restano interni: la guida descrive la forma.

**Per la richiesta al team BE/FE:** spostata il 2026-12-06 nel documento vivo, §5.15.13 («Ciò che i lotti chiusi lasciano a L8 e L9»), dove si consolida con L9.

**L'esito** (Tid, 2026-12-06): `20261205-08` … `-15` e i due CSV applicati, i pgTAP verdi col runner (anche
`anagrafiche/test-soggetti-indirizzi-required`, che la prova non lanciava), la doc auto-generata rigenerata.
Prima della corsa, Tid ha riportato rosso il test 1 di `anagrafiche/test-soggetto-natura-identificativo-ruoli-v1`:
non era del lotto (lo stesso rosso c'era senza), ma del montaggio `a01` di CODICE_MAIUSCOLO del giro 1
dell'immutabilità. È corretto lì, insieme al test 7 di `script/test-trgfn-doc-stato-iniziale-v1`
([brief-db-immutabilita-parla-per-prima](../../work-in-progress/brief-db-immutabilita-parla-per-prima.md) §8.11). Il `/verifica-db` del lotto
non è stato fatto in una sessione a parte. Committato il 2026-12-06.

#### 5.15.6 Il lotto L4: la finestra di correzione dell'identificativo — che cosa dice il catalogo (letto su dbdev il 2026-12-06)

`scripts/guide_coinvolte.py` sugli oggetti del lotto (`fn_id_fiscale_bloccato`, `fn_soggetto_id_fiscale_bloccato`,
`fn_ba_ha_storia_emittente`, `dbops.lock_columns_conditional`, `soggetti`) prima dell'analisi: 11 guide, 2 note,
nessun orfano. Gli esiti sono in fondo.

**La regola oggi.** `anagrafiche.fn_id_fiscale_bloccato(p_valore)` risponde sul valore e su chi agisce («scritto e
non SUPER_ADMIN»), non sul soggetto. La leggono in due e basta (corpi letti con `prosrc`): il guard
`trg_soggetti_a05_guard_id_fiscale_immutabile_upd`, sul valore `OLD`, e `fn_soggetto_id_fiscale_bloccato`, cioè le
tre righe di `dbops.lock_columns_conditional` (788, 789, 802) con cui il form spegne i campi. Il pgTAP che la prova
è `anagrafiche/test-soggetti-id-fiscale-immutabile-v1` (11); la nominano anche `test-cambio-natura-soggetto-v1` e
`test-soggetto-natura-identificativo-ruoli-v1`.

**Quando una fattura è emessa per sempre.** «La fattura entrata in `EMESSA`» del §5.6.5 non regge come scritta:
la matrice ammette `EMESSA → DRAFT`, e `EMESSA` non ha `congela_fiscale` (ce l'hanno `DEFINITIVA` e i successivi).
Il fatto irreversibile è il **numero**: assegnato all'emissione, poi la fattura non si cancella, non cambia numero e
non si annulla (`trgfn_fatture_guard_numero_fiscale`, `trgfn_fatture_numerata_non_annulabile`: «il discriminante è
`OLD.numero`, non lo stato»).

**L'identità si copia prima del numero.** `vendite.fn_snapshot_intestazione_fattura` scrive sulla testata
l'identità delle due parti (`cliente_snapshot`, `emittente_snapshot`: codice fiscale e identificativo) al passo
DRAFT del lotto, e la bozza non esce senza (`trgfn_fatture_guard_uscita_draft`). Se l'anagrafica è cambiata, il
passo DRAFT, quando gira di nuovo, la riscrive; l'uscita dalla bozza invece non la rilegge. Quindi una bozza
nata prima della correzione, se poi viene numerata, stampa il codice vecchio. È l'**unica copia** dell'identificativo
nel database: censite le colonne `*snapshot*` (gli altri sono indirizzi, prezzi, flag) e i corpi che leggono le tre
colonne.

**Chi porta l'identità su un documento fiscale.** La fattura porta due soggetti: il cliente (billing account di testata →
ruolo → soggetto; in una gerarchia è il billing account padre) e l'azienda (`emittente_soggetto_ruolo_id`). La ricevuta dello
shop nasce emessa (`numero NOT NULL`), è del billing account del cliente e non stampa la partita IVA dell'azienda (COMMENT di
`shop.ricevute`). Documenti fiscali d'acquisto non ce ne sono: `acquisti` ha ordini e DDT.
`vendite.famiglie_documento.ammette_regole_fiscali` è vero solo per `FATTURA` ed è legato al letterale da un
`CHECK`; non porta né la colonna del numero né quella dell'azienda, quindi non può guidare una lettura generica.

**Regola del 2.**
- `fn_ba_ha_storia_emittente` risponde a un'altra domanda (un billing account, ogni famiglia, anche in bozza, per il cambio
  d'azienda del billing account): il BB nuovo le sta accanto, non è una sua copia.
- Il percorso «i billing account del soggetto e la loro azienda» (soggetto → ruoli → billing account →
  `emittenti_fiscali_billing_account` → `fn_scope_ef_whitelist_via_sr`) è scritto in `fn_check_verifica_soggetto`
  (L3) con un «esiste», e L4 lo vuole con un «per tutti»: è la seconda occorrenza, e si estrae. Ogni billing account nasce con
  la sua riga d'azienda, che non si cancella e non si sposta; il «per tutti» tratta comunque un billing account senza riga come
  fuori azienda, così un billing account fuori dal modello non apre la finestra.

**Il livello.** `config.area_model_overrides` ha l'oggetto `anagrafiche.soggetto`, e
`script.fn_resolve_livello_oggetto` lo legge senza sollevare: serve al form, che non può ricevere un'eccezione. La
verifica di L3 chiede `TUTTO` sul `cliente`; la correzione chiede `TUTTO` sul **soggetto** (D-P8), che è l'oggetto
che si scrive.

**Chi conta sull'identificativo fermo (GR-I-1, lato DB)**

| Lettore | Che cosa ci conta | Esito |
| --- | --- | --- |
| `vendite.fn_snapshot_intestazione_fattura`, l'uscita dalla bozza | l'identità copiata nella bozza è quella che si numera | **ne dipende**: Q-FI-1 |
| `anagrafiche.fn_check_ba_padre`, `trgfn_billing_account_guard_normalize` | padre e figlio di una gerarchia di billing account sono lo stesso soggetto **o hanno lo stesso identificativo**; si controlla quando si scrive il billing account, non quando cambia il soggetto | **ne dipende**: la correzione lascerebbe legati due identificativi diversi. Q-FI-4 |
| `anagrafiche.trgfn_gestori_guard` | il soggetto del gestore ha la partita IVA; si controlla alla nascita del gestore | **ne dipende** se la finestra lascia svuotare: Q-FI-3 |
| `script.fn_esigibilita_iva_documento`, `vendite.fn_resolve_iva_riga_it` | la partita IVA del cliente, letta viva | non ne dipendono: ricalcolano finché la fattura non è congelata, e la finestra si chiude prima |
| le viste di liste e dettagli (`vw_clienti_lista`, `vw_fatture_lista`, `vw_soggetti_ruoli_dettaglio`, …), `fn_search_soggetti_universale`, `fn_get_soggetto_dati_by_ruolo` | mostrano il valore vivo | non ne dipendono |
| i guard del soggetto (normalizzazione, forma, presenza, coerenza del codice fiscale, cambio di natura) | giudicano la riga che si scrive | non ne dipendono: la correzione passa da loro come ogni scrittura |

**La proposta** (la forma di L1: una check pura che rende i motivi, il guard che solleva il primo)

1. `anagrafiche.fn_soggetto_ha_documento_fiscale(soggetto)`, `STABLE`, `DEFINER` (fatture e ricevute stanno sotto la
   RLS, e il documento di un'altra azienda deve contare, come in `fn_ba_ha_storia_emittente`): una fattura che porta
   l'identità del soggetto, dal lato del cliente o dell'azienda, nel senso che decide Q-FI-1, oppure una ricevuta di
   un suo billing account. Un presidio pgTAP vuole `ammette_regole_fiscali` vero solo su `FATTURA`: quando nasce una famiglia
   fiscale nuova (gli acquisti), il presidio diventa rosso e chi lo legge viene mandato a questa funzione.
2. `anagrafiche.fn_aziende_dei_conti_del_soggetto(soggetto)`, `DEFINER`: l'azienda di ogni billing account del soggetto, di
   qualunque ruolo. `fn_check_verifica_soggetto` la usa al posto del suo percorso, nello stesso giro.
3. La check pura `anagrafiche.fn_check_correzione_id_fiscale(soggetto)` sull'utente di sessione, coi motivi: la
   finestra è chiusa (un documento fiscale), un billing account di un'altra azienda (con l'azienda di Q-FI-2), la gerarchia di
   billing account con un altro soggetto (Q-FI-4). Il gestionale la legge per dire **perché** il campo è spento.
4. `anagrafiche.fn_id_fiscale_bloccato(soggetto, valore)` al posto di quella col solo valore, che si ritira (due
   chiamanti, riscritti nello stesso giro): bloccato se il valore è scritto, chi agisce non è SUPER_ADMIN, e il livello
   sul soggetto non è `TUTTO` oppure la check ha un motivo. Senza utente di sessione resta bloccato, come oggi.
5. Il guard: sotto il livello, `E_SOGGETTO_ID_FISCALE_IMMUTABILE` come oggi, col messaggio riscritto (non dice più
   «solo un amministratore»); con il livello, il primo motivo della check, col `campo`. Il form resta lo specchio del
   guard: la stessa funzione.
6. I pgTAP: quelli del §5.6.5 punto 9 (operatore con tutti i billing account nella sua azienda corregge; con un billing account altrove
   no; dopo il primo documento fiscale solo il SUPER_ADMIN), più ogni ramo delle quattro domande;
   `test-soggetti-id-fiscale-immutabile-v1` si adegua (oggi l'operatore non corregge mai).

⚠️ **Il limite che resta, comunque si decida**: la correzione e il passo DRAFT del lotto sullo stesso soggetto, in
due transazioni concorrenti. Il passo legge il soggetto com'era prima del COMMIT della correzione e scrive
l'istantanea vecchia. Si riallinea rifacendo girare il passo DRAFT; si scrive nella guida.

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-FI-1 | **Che cosa chiude la finestra.** Il numero è il fatto irreversibile, ma l'identità si copia prima, nella bozza | **(b)**: la chiude una fattura **non annullata che ha già copiato l'identità** del soggetto (l'istantanea), numerata o ancora in bozza, e ogni ricevuta. Nessun documento stampa il codice vecchio. Se una bozza blocca la correzione, l'operatore la annulla o rigenera il lotto, e la finestra si riapre. Scartate: (a) la sola fattura numerata, col limite della bozza che stampa il codice vecchio; (c) l'uscita dalla bozza che confronta l'istantanea con l'anagrafica: toccherebbe `vendite` e varrebbe anche per la ragione sociale, quindi cambierebbe il modello dell'istantanea, ed è fuori da L4 ✅ **Tid, 2026-12-06: come proposto.** |
| Q-FI-2 | **Le aziende del soggetto, quando non sono solo quelle dei billing account.** Un soggetto senza billing account rende vero «tutti i billing account sono della mia azienda» per qualunque operatore, anche quando il soggetto è un'**azienda** (il ruolo emittente fiscale) di un altro perimetro | Le aziende del soggetto sono quelle dei suoi billing account **più quella che il soggetto è**: un'azienda la corregge chi la ha nel perimetro. Un soggetto che non ha billing account e non è un'azienda (fornitore, vettore, risorsa umana) lo corregge l'operatore col `TUTTO`, perché il modello non lo lega a nessuna azienda. Il fornitore che compare negli ordini d'acquisto di un'altra azienda è un limite che si dichiara: gli ordini lo leggono vivo e non lo copiano ✅ **Tid, 2026-12-06: come proposto.** |
| Q-FI-3 | **Correggere vuol dire anche svuotare?** Oggi un valore scritto non si cambia e non si svuota | Nella finestra si **cambia**, non si svuota: svuotare resta del SUPER_ADMIN. Così il gestore non perde la partita IVA, e un'identità completa non torna incompleta ✅ **Tid, 2026-12-06: come proposto.** |
| Q-FI-4 | **La gerarchia di billing account fra due soggetti con lo stesso identificativo.** Il legame padre-figlio fra soggetti diversi regge solo sull'identificativo uguale, e lo si controlla solo quando si scrive il billing account | La correzione si rifiuta, con un motivo suo, se un billing account del soggetto è padre o figlio di un billing account di **un altro** soggetto. Il SUPER_ADMIN resta libero, come oggi (oggi può già rompere quel legame: è un limite che c'è già, e si dichiara) ✅ **Tid, 2026-12-06: come proposto.** |

**Le guide** (`scripts/guide_coinvolte.py`, 2026-12-06)

| Guida o nota | Esito |
| --- | --- |
| [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) §«L'identificativo fiscale, una volta scritto, non si cambia», `_identificativo-fiscale` §«Un identificativo scritto non si cambia» | **contraddette: è un cambio di modello già deciso** (D-P8 e D-P12 c, 2026-12-03, che revocano in parte la regola del 2026-11-09 e D-T5-3 a). Si riscrivono nel lotto, insieme al limite della corsa e a quelli di Q-FI-2 e Q-FI-4 |
| [emittenti-fiscali](../../../guide/emittenti-fiscali.md), `_emittente-del-billing-account` | coerenti: la finestra del billing account (`fn_ba_ha_storia_emittente`) non cambia; si aggiunge un rimando se Q-FI-2 fa contare l'azienda come soggetto |
| [fatturazione](../../../guide/fatturazione.md) | coerente con Q-FI-1 (b): l'istantanea resta quella che si prende al passo DRAFT. Con (a) diventa **indietro** (il limite della bozza) |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `processi-pgagent-funzionali`, `risorse-umane-e-accessi` | coerenti: nominano i soggetti con regole che il lotto non cambia |
| [pgtap-come-si-scrive-un-test](../../../guide/pgtap-come-si-scrive-un-test.md) | coerente; si rilegge in costruzione, se serve una fixture per la fattura con l'istantanea |

**Per la richiesta al team BE/FE:** spostata il 2026-12-06 nel documento vivo, §5.15.13 («Ciò che i lotti chiusi lasciano a L8 e L9»), dove si consolida con L9.

#### 5.15.7 Il lotto L4: la finestra di correzione dell'identificativo — scritto e provato (2026-12-06)

Q-FI-1 … Q-FI-4 come proposto (§5.15.6). Si costruisce sul modello: la regola, la sua check, il guard e il form
leggono una sola funzione; il percorso «billing account del soggetto e loro azienda», che L3 leggeva con un «esiste» e L4 con
un «per tutti», è estratto in un building block (la regola del 2), e la check di L3 passa a usarlo.

| ChangeSet | Che cosa |
| --- | --- |
| `20261205-16` | `anagrafiche.fn_aziende_dei_conti_del_soggetto(soggetto)`: per ogni billing account del soggetto il collegamento all'azienda, senza riserve (un billing account senza collegamento risponde senza azienda). SQL, STABLE, DEFINER |
| `-17` | `anagrafiche.fn_check_verifica_soggetto` legge i billing account dal BB; comportamento invariato |
| `-18` | `anagrafiche.fn_soggetto_ha_documento_fiscale(soggetto)` (Q-FI-1): una fattura non in uno stato abortivo con l'istantanea o il numero, dal lato del cliente (billing account di testata) o dell'azienda che la emette; oppure una ricevuta su un billing account del soggetto |
| `-19` | `anagrafiche.fn_check_correzione_id_fiscale(soggetto)`: i motivi nell'ordine `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`, `_ALTRA_AZIENDA` (Q-FI-2: i billing account fuori perimetro o senza azienda, il soggetto che è un'azienda fuori perimetro), `_GERARCHIA_CONTI` (Q-FI-4). Vuota per il SUPER_ADMIN e per un soggetto inesistente; id NULL: `E_SCRIPT_CHIAMATA_NON_VALIDA` |
| `-20` | `anagrafiche.fn_id_fiscale_bloccato(soggetto, valore)`: bloccato se il valore è scritto, chi agisce non è SUPER_ADMIN, e non ha il livello `TUTTO` su `anagrafiche.soggetto` o la check ha un motivo. Senza soggetto risponde come fuori dalla finestra |
| `-21` | `anagrafiche.fn_soggetto_id_fiscale_bloccato` passa il soggetto alla regola: il form accende i campi dentro la finestra. Firma invariata |
| `-22` | il guard `trgfn_soggetti_guard_id_fiscale_immutabile`: per ogni colonna, svuotare passa il soggetto NULL (Q-FI-3); quando blocca la finestra chiusa parla il suo primo motivo (`script.fn_raise_primo_motivo_se_presente`, col campo), altrimenti `E_SOGGETTO_ID_FISCALE_IMMUTABILE` |
| `-23` | si ritira `fn_id_fiscale_bloccato(valore)`: una regola, una firma. Precondizione: nessun corpo la chiama più col solo valore |
| `80_data -24` | le tre descrizioni di `dbops.lock_columns_conditional` dicono la finestra |
| CSV | `codici_errore`: i tre codici nuovi, la nota di `E_SOGGETTO_ID_FISCALE_IMMUTABILE` riscritta; `messaggi_errore`: 1609 … 1611 nuovi, 1465 riscritto («Il dato fiscale (%s) è già scritto: non puoi cambiarlo né cancellarlo.») |
| pgTAP | `anagrafiche/test-soggetti-finestra-id-fiscale-v1` (22 casi, nuovo); `script/test-rubinetto-primo-motivo-v1` da 65 a 66 siti (il guard è un sito nuovo dell'helper) |

**Una correzione al testo di Q-FI-1.** La proposta diceva «l'operatore annulla la bozza»: la fattura non ha uno
stato abortivo (`ANNULLATA` non vale per la fattura), e la bozza esce col reset del lotto. I testi del lotto lo
dicono così; il filtro sullo stato abortivo resta, perché è il modello del vocabolario e non una misura di oggi.

**La prova** (`scripts/prova_changeset.py`, sullo scratch, i CSV simulati con uno YAML nello scratchpad e il giro
dei grant di `ci_apply` in coda), 2026-12-06:

* `anagrafiche/test-soggetti-finestra-id-fiscale-v1`: 22 ok. Prova del rosso: con la check mutante che rende
  sempre `[]` cadono i casi 8, 9, 10 e la corsa si interrompe (la correzione di B passa);
* invariati: `test-soggetto-da-verificare-v1` (16 ok / 3 not ok prima e dopo: i casi di perimetro, rossi da
  owner per costruzione), `test-soggetti-id-fiscale-immutabile-v1` (11), `test-cambio-natura-soggetto-v1`
  (19), `test-soggetto-natura-identificativo-ruoli-v1` (32), `test-catalogo-messaggi-errore-completo` (7),
  `test-comment-al-presente-v1` (8), `test-riferimenti-morti-v1` (12), `test-definer-senza-public-v1` (5),
  `test-vw-codici-errore-motivo-nominato` (10); `test-rubinetto-primo-motivo-v1` verde col numero nuovo;
* i cancelli `guardrail_forme_changeset`, `_comment_al_presente`, `_sql_letterali`, `_run_on_change`,
  `_precondition_seed`, `_timestamp_senza_fuso`, `_v1_congelato`, `_pgtap_preambolo`, `_pgtap_testo_catalogo`:
  verdi.

Non provato, e dichiarato nel test: la fattura numerata (ha sempre l'istantanea: la prova il ramo
dell'istantanea), la ricevuta (nessuna strada del database crea un billing account del canale SHOP), la finestra che si
riapre quando la bozza esce (`vendite.fn_cleanup_fatture_by_ids` è del solo proprietario, e il test resta sul
runner dell'app; che la bozza senza istantanea non chiuda la finestra lo prova il caso 5). La prova gira da
owner: la corsa col runner dell'app la fa Tid.

**Le garanzie (GR-I-1).** «Solo il SUPER_ADMIN cambia l'identificativo» è ritirata e diventa «il SUPER_ADMIN, e
dentro la finestra l'operatore col livello `TUTTO`». Lato DB i lettori sono i due chiamanti della regola, passati
nello stesso giro, e i tre test dell'immutabilità, che restano veri (il loro operatore non ha il livello, o il caso
è uno svuotamento). Lato BE il censimento è nella richiesta.

**Limiti dichiarati** (nella guida e nella nota): la corsa fra la correzione e il passo DRAFT del lotto che copia
l'intestazione; i documenti fiscali del fornitore, che il database non ha; il legame fra billing account di due soggetti, che
il SUPER_ADMIN può spezzare correggendo (già oggi).

**Le guide**, nello stesso giro: [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md)
§«L'identificativo fiscale, una volta scritto, non si cambia» riscritta (la finestra, i tre motivi, i limiti);
`_identificativo-fiscale` riscritta (§«Un identificativo scritto non si cambia», §«La finestra di correzione»,
§«Dove sta la regola»); `_emittente-del-billing-account`: il BB nuovo e chi lo legge;
[emittenti-fiscali](../../../guide/emittenti-fiscali.md) §«Il soggetto: un'azienda con partita IVA»: il rimando
(Q-FI-2 fa contare l'azienda come soggetto). Le altre del §5.15.6: coerenti.

**Per la richiesta al team BE/FE:** spostata il 2026-12-06 nel documento vivo, §5.15.13 («Ciò che i lotti chiusi lasciano a L8 e L9»), dove si consolida con L9.

**A Tid:** l'apply (`20261205-16` … `-24` e i due CSV), il runner sui pgTAP del lotto e i vicini, la doc
auto-generata, il commit.

✅ 2026-12-06: applicato su dbdev e sullo scratch (`databasechangelog`, 12:33), `liquibase validate` pulito (i file
sono quelli applicati), doc auto-generata rigenerata.

#### 5.15.8 Il lotto L4: la verifica (`/verifica-db`, 2026-12-06)

Sessione nuova, sul lavoro non committato (L4 e il giro 2 dell'immutabilità). Tutti i changeSet risultano già
applicati: ogni correzione a un `.yaml` è un changeSet nuovo.

**Corretto nello stesso giro** (file non applicati):

* `anagrafiche/manual/trgfn_soggetti_valida_cf_piva_dispatch`: diceva «il codice scritto lo corregge solo il
  SUPER_ADMIN»; ora nomina la finestra e rimanda alla nota.
* `dbops/test-immutabilita-parla-per-prima-v1`: l'elenco chiuso del test 6 ha anche
  `anagrafiche.trgfn_soggetti_guard_id_fiscale_immutabile` (`a05`, il guard che L4 riscrive). Verde sullo scratch, 9/9.

**Da decidere (Tid): un changeSet nuovo, col suo numero.**

* **V-L4-1, il guard parla col motivo della finestra anche a chi non ha il livello.** Il §5.15.6 punto 5 e i
  `COMMENT` del guard e della regola dicono: sotto il livello `TUTTO`, e senza utente di sessione,
  `E_SOGGETTO_ID_FISCALE_IMMUTABILE`; il motivo della finestra solo a chi ha il livello. Il corpo del `-22` solleva
  il primo motivo di `fn_check_correzione_id_fiscale` **ogni volta** che blocca un valore non svuotato, chiunque
  sia. Provato sullo scratch (transazione annullata, fixture del test di L4 più l'istantanea): l'operatore senza
  `TUTTO`, e la sessione senza utente, ricevono `E_SOGGETTO_ID_FISCALE_DOCUMENTO_FISCALE`. Il test 4 non lo vede
  perché lì la finestra è aperta. Proposta: il guard chiede il motivo solo se chi agisce ha il livello (la stessa
  lettura di `fn_id_fiscale_bloccato`, senza copiarla: per esempio un BB «l'utente ha `TUTTO` sul soggetto» che
  le due funzioni leggono), e un caso pgTAP in più (senza `TUTTO`, finestra chiusa → `_IMMUTABILE`).
* **V-L4-2, due `COMMENT` vivi dicono ancora la regola di prima** (§5d): la tabella `anagrafiche.soggetti`
  («una volta scritto, cambia solo per il SUPER_ADMIN») e `anagrafiche.trgfn_soggetti_guard_forma_giuridica_natura`
  («lo stato lo cambia solo il SUPER_ADMIN»). Si riscrivono nello stesso changeSet di V-L4-1.

  ✅ **Tid, 2026-12-06: V-L4-1 e V-L4-2 come proposto.** Scritte nella stessa sessione, col via di Tid (§5.15.9).
* **V-L4-3, un lettore di GR-I-1 non censito: il «secondo padre».** `anagrafiche.fn_check_ba_padre`
  (`E_PARENT_SECONDO_PADRE`) vuole un solo billing account padre per cliente e azienda, e «stesso cliente» vuol
  dire anche **stesso identificativo** fra due soggetti diversi. Come il legame padre-figlio di Q-FI-4, si giudica
  solo quando si scrive il billing account: una correzione che porta l'identificativo di S uguale a quello di un
  soggetto T di un altro stato (l'unicità è per stato, e lo stato è nella finestra), quando S e T hanno ciascuno
  un billing account padre sulla stessa azienda, lascia due padri dello stesso cliente. Q-FI-4 non lo copre,
  perché i due padri non sono legati. Non può essere un quarto motivo della check: la check guarda il soggetto,
  e il caso dipende dal valore nuovo.

  ✅ **Tid, 2026-12-06: (b), limite dichiarato.** Scritto nello stesso giro in
  [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md) («Limiti dichiarati») e in
  `_identificativo-fiscale` (§«La finestra di correzione»); nelle due, e in questo paragrafo, «conto» è diventato
  «billing account», per non confonderlo coi conti bancari. Resta **debito**: la forma che lo chiude è un
  controllo sul valore nuovo nel guard, per chiunque corregga (anche il SUPER_ADMIN), che legge la stessa regola
  di `fn_check_ba_padre` estratta in un BB (regola del 2). Non è di L4: si apre quando un lavoro riprende la
  gerarchia dei billing account.

**Verificato, nessun difetto:** numeri senza doppi; nessun changelog pushato modificato; le `preConditions` reggono
da zero (i seed `80_data` `20261110-97` e `20261123-52`, che girano dopo il `-23`, trovano il corpo nuovo); il
ritiro del `-23` nella fase giusta (§11.14: nessun changeSet successivo pretende la firma col solo valore); i due
CSV (campi contati, niente CRLF, 1609 … 1611 liberi); `pre-commit` sul perimetro: verdi i cancelli DB, rosso solo
`check-i18n-keys` (le `reason_key` di L3 e L4, richiesta BE/FE punto 1); guide: `soggetti-e-ruoli-anagrafici`,
`_identificativo-fiscale`, `_emittente-del-billing-account` coerenti, salvo un punto: `_identificativo-fiscale`
§«Dove sta la regola» descrive il guard come lo vuole il §5.15.6, non come lo fa oggi il `-22` (V-L4-1, la nota
resta com'è e si allinea il codice); `_cambio-di-natura` coerente (lo svuotamento resta del SUPER_ADMIN). Sullo scratch: `test-soggetti-finestra-id-fiscale-v1` 22/22,
`test-soggetti-id-fiscale-immutabile-v1` 11/11.


#### 5.15.9 Il lotto L4: la correzione di V-L4-1 e V-L4-2 (2026-12-06)

Via di Tid il 2026-12-06 («parti con lo sviluppo, primo numero disponibile»).

| ChangeSet | Che cosa |
| --- | --- |
| `20261206-07` | `anagrafiche.fn_ha_livello_correzione_id_fiscale(utente)`: chi agisce ha `TUTTO` sull'oggetto `anagrafiche.soggetto`. BB nuovo (regola del 2: lo leggono la regola e il guard); SQL `BEGIN ATOMIC`, STABLE, INVOKER; utente NULL: falso |
| `-08` | `anagrafiche.fn_id_fiscale_bloccato` legge il livello dal BB; comportamento invariato; il COMMENT dice «billing account» |
| `-09` | il guard `trgfn_soggetti_guard_id_fiscale_immutabile` dice il primo motivo della finestra solo a chi ha il livello; agli altri, e senza utente di sessione, `E_SOGGETTO_ID_FISCALE_IMMUTABILE` (V-L4-1). Corpo dal vivo, solo la condizione in più |
| `-10` | i `COMMENT` della tabella `anagrafiche.soggetti` e di `trgfn_soggetti_guard_forma_giuridica_natura` dicono la finestra (V-L4-2), riscritti per intero dal testo vivo |
| pgTAP | `anagrafiche/test-soggetti-finestra-id-fiscale-v1` da 22 a 24: 16-bis (l'operatore portato a `LETTURA`, finestra chiusa → `_IMMUTABILE`), 16-ter (sessione senza utente → `_IMMUTABILE`); il test 1 vuole anche il BB STABLE INVOKER |

Nessun codice d'errore nuovo: la nota di `E_SOGGETTO_ID_FISCALE_IMMUTABILE` in `codici_errore.csv` diceva già così.

**La prova** (`scripts/prova_changeset.py`, i quattro insieme, sullo scratch): estratto per intero, catalogo identico
dopo il `ROLLBACK`. `test-soggetti-finestra-id-fiscale-v1` 24/24 con l'estratto (senza si ferma: il BB non c'è
ancora). Invariati con e senza: `test-soggetti-id-fiscale-immutabile-v1` (11), `test-rubinetto-primo-motivo-v1`
(7), `test-cambio-natura-soggetto-v1` (19), `test-soggetto-natura-identificativo-ruoli-v1` (32),
`test-immutabilita-parla-per-prima-v1` (9), `test-soggetti-sesso-policy-v1` (20), `test-comment-al-presente-v1` (8),
`test-riferimenti-morti-v1` (12), `test-definer-senza-public-v1` (5), `test-catalogo-messaggi-errore-completo` (7);
`test-billing-account-guard-cf-confrontabile-v1` 6 ok / 1 not ok prima e dopo (il caso 5, rosso da owner per
costruzione). Le due `sqlCheck` sul BB di `-08` e `-09` sono lette prima del `-07`: in sequenza reggono.
`pre-commit` sui file nuovi: verde.

**Guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro): il giro porta il codice a ciò che dicevano già
`soggetti-e-ruoli-anagrafici` e `_identificativo-fiscale` (coerenti; la nota ora nomina il BB, la guida lo ha nel
«Vedi anche»); `_dati-societari` era **indietro** («quando il SUPER_ADMIN cambia lo stato»): aggiornata;
`_cambio-di-natura` coerente (lo svuotamento resta del SUPER_ADMIN); le altre (`generazione-cliente`,
`gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`,
`pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `risorse-umane-e-accessi`) nominano solo
`anagrafiche.soggetti`, con regole che il giro non cambia: coerenti.

**Per la richiesta al team BE/FE** (si aggiunge al punto 2 del §5.15.7): chi non ha il livello `TUTTO` sui
soggetti riceve sempre `E_SOGGETTO_ID_FISCALE_IMMUTABILE`, mai i tre motivi della finestra.

**A Tid:** l'apply di `20261206-07` … `-10`, il runner su `test-soggetti-finestra-id-fiscale-v1` e i vicini, la doc
auto-generata, il commit di L4.

**Esito (Tid, 2026-12-06).** Applicati `20261205-16` … `-24`, i due CSV e `20261206-07` … `-10`; i pgTAP verdi col
runner; la doc auto-generata rigenerata; la verifica eseguita; L4 committato. Restano aperti, fuori da L4: la
richiesta BE/FE (§5.15.7 e il punto in più qui sopra, consolidata al lotto L9; `check-i18n-keys` resta rosso finché
il BE non scrive le `reason_key` di L3 e L4) e il debito di V-L4-3 (§5.15.8).

#### 5.15.10 Il lotto L5: la domanda d'iscrizione (2026-12-06) — applicato e verde

Il punto 5 del §5.6.5: la tabella delle domande, la sua scadenza, la lettura dell'operatore. Letto sul catalogo di
dbdev il 2026-12-06.

**Che cosa dice il catalogo, e che cosa ne segue**

- **La pulizia c'è già, ed è comune.** Il framework CLEANUP (`automazione-db` §4.5) porta la scadenza di una riga in
  una colonna `cleanup_at`, il termine in una regola `CLEANUP_AT` per tabella (`ttl_days`, `base_ts_column`) e la
  cancellazione nel giro settimanale `automations_cleanup_weekly`, già nel registro dei processi e `SECURITY DEFINER`
  del proprietario (quindi sopra la RLS). Lo usano già il freno del login e i giornali. Il punto 5 chiedeva un
  parametro in `config.parameters` e un job suo: sarebbe stata una seconda sede per «quando scade una riga».
  → **Q-IS-1**, decisa da Tid il 2026-12-06: **il framework CLEANUP**. Corregge la *forma* di D-P5 e B4, non la
  sostanza: il termine resta della tabella, e non quello dei token. Diventa una regola del seed, e cambia con una
  migrazione, non dal pannello.
- **La pulizia dei token non la chiama nessuno.** `config.fn_cleanup_token_scaduti` esiste, ma nessun job e nessuna
  funzione la chiamano (letto il 2026-12-06): i token scaduti restano. Il «parametro della pulizia dei token» di D-P5
  non esiste: è un default di 30 giorni scritto nell'argomento. È un fatto per L6, che rifà la sede del token (sotto,
  «Per L6»).
- **La normalizzazione dell'identificativo era scritta una volta sola**, dentro `trgfn_soggetti_normalize`. La domanda
  la usa per la seconda volta (regola del 2): diventa il building block `script.fn_identificativo_fiscale_forma`, e il
  trigger del soggetto lo chiama nello stesso lotto.
- **La regola ATTIVO lega ogni FK monocolonna** verso un padre con `attivo`. Una tabella senza `attivo` conta ogni sua
  riga, quindi una porta, una forma giuridica o un soggetto con una domanda non si spegnerebbero più. Le FK
  multicolonna il motore le esclude (`fn_run_automations_attivo`): porta e azienda, azienda e utility vanno su FK
  composite e non creano blocchi. Le due FK semplici verso padri con `attivo` (`soggetto_id`, `forma_giuridica_id`)
  sono eccezioni «solo blocco»: il require resta.
- ⚠️ **L'id 29 di `automation_rules_tbl` non è libero dappertutto.** `PADRI_ESISTENTI` nasce in `90_end/20261202-16`
  dall'identity: sullo scratch, costruito da zero dopo il 2026-12-02, ha preso il 29 (su dbdev il 1468). La regola
  nuova col 29 l'avrebbe sovrascritta al mirror del CSV, e la prova l'ha trovato. La regola nuova ha l'id 30.

**Che cosa si è scritto**

| ChangeSet / file | Che cosa |
| --- | --- |
| `20_code/script/20261206-11` | `script.fn_identificativo_fiscale_forma(text)`: maiuscole, senza spazi, vuoto → `NULL`; `IMMUTABLE` |
| `20_code/anagrafiche/20261206-12` | `trgfn_soggetti_normalize` chiama il building block (corpo e COMMENT dal catalogo; comportamento uguale) |
| `00_schema/anagrafiche/20261206-13` | `emittenti_fiscali_porte`: `UNIQUE (id, emittente_soggetto_ruolo_id)`, la chiave della FK composita |
| `00_schema/anagrafiche/20261206-14` | `anagrafiche.iscrizioni` (sotto) |
| `00_schema/anagrafiche/20261206-15` | RLS: `rls_iscrizioni_ef_whitelist`, `FOR SELECT`, il predicato della veste CLIENTE |
| `90_end/20261206-16` | FK `esito_da_user_id` → `django.auth_user`, ponte con `onFail: CONTINUE` (§11.13) |
| `90_end/20261206-17` | all'app solo `SELECT`; le altre due sedi: il loop `20260205-41` e il provisioning |
| CSV `automation_rules_tbl` | id 30: `CLEANUP_AT` della tabella, 30 giorni, base `esito_at` |
| CSV `automazione_attivo_eccezioni` | `soggetto_id`, `forma_giuridica_id`: solo blocco |
| CSV `stati_check_dichiarazioni` | `RICHIESTA`, `CONFERMATA`, `RIFIUTATA` `ESENTE`: li scrivono i verbi di L8, e allora le righe si tolgono (CSV più `DELETE` in avanti) |
| `db/pgtap/anagrafiche/test-iscrizioni-tabella-v1.sql` | 15 test, runner owner con `FORCE` locale |
| guide | `automazione-db` §4.5 (la tabella di lavoro che scade per stato); nota `_identificativo-fiscale` (il building block) |

**La tabella.** La porta e la sua azienda (FK composita); l'utility gestita dall'azienda (FK composita verso
`emittenti_fiscali_utilities`; che sia **aperta** lo controlla il verbo, perché un'utility che si chiude non deve
invalidare le domande già scritte); l'email minuscola e senza spazi; natura, stato e identificativo (almeno uno fra
codice fiscale e partita IVA, nella forma del building block); gli altri dati coi nomi degli argomenti di
`fn_crea_soggetto_pf` / `_pg`, più `referente`, il nominativo del contatto per la società (P-7); lo stato, con
`IN_ATTESA` di default; l'esito (`soggetto_id`, `cliente_id`, `esito_at`, `esito_da_user_id`, `motivo`);
`cleanup_at`. I `CHECK` legano stato ed esito (la data dell'esito c'è se e solo se la domanda è decisa; la
confermata ha il soggetto; la rifiutata il motivo) e stato e scadenza (la domanda in attesa scade sempre, quella in
richiesta mai). Una domanda in attesa per porta, email e identificativo: `uq_iscrizioni_in_attesa`, parziale e
`NULLS NOT DISTINCT`. Fuori dallo storico (classe «nessuno»).

**La scadenza, per stato.** In attesa: la scadenza del suo token, scritta dal verbo (L8). Confermata o rifiutata:
`esito_at` + 30 giorni, scritta dal verbo o, sul pregresso, dal giro. In richiesta: nessuna. Niente trigger alla
nascita, che sovrascriverebbe la scadenza della domanda in attesa.

**La prova** (scratch, 2026-12-06). L'estratto gira intero. Il test nuovo è verde, 15 su 15, con la regola del CSV
simulata. Sono verdi anche `test-numerici-finiti-v1`, `test-postura-proprietario-rls-v1`,
`test-marcatori-automazione-senza-esecutore-v1`, `test-definer-senza-public-v1`,
`anagrafiche/test-soggetto-natura-identificativo-ruoli-v1` (32 su 32, la normalizzazione col building block). Tre
presidi sono rossi senza i pezzi che la prova non estrae, e verdi con quei pezzi simulati da uno YAML: le righe dei
CSV (`test-stati-check-scrittori-v1` test 2, `test-automazione-attivo-senza-filtro-nome-v1` test 1) e la FK verso
Django (`config/test-fk-auth-user-ponte-django-v1` test 1, `addForeignKeyConstraint`). Il runner su dbdev resta di
Tid, dopo l'apply.

**Le guide** (`scripts/guide_coinvolte.py`, 2026-12-06)

| Guida o nota | Esito |
| --- | --- |
| `automazione-db` | **indietro, aggiornata**: §4.5, la tabella di lavoro che scade per stato, senza trigger alla nascita |
| `_identificativo-fiscale` | **indietro, aggiornata**: la forma nel building block, e la domanda che la pretende |
| `storicizzazione-tabelle` | coerente: la domanda è un dato di lavoro, classe «nessuno», fuori dal registro |
| `audit-e-tracciabilita`, `messaggi-audit`, `tx_id_implementation_guide`, `presidi-e-registri-del-debito` | coerenti: la regola e il registro degli stati si usano come descrivono |
| `architettura-multi-face-auth`, `emittenti-fiscali`, `risorse-umane-e-accessi` | indietro al giro, già dichiarate (§5.6.5): si riscrivono con L9 |
| `_note-partizioni` | coerente: non riguarda la tabella |

**Per L6** (il token in una sede sola). La FK `token_monouso.iscrizione_id` deve lasciar cadere il token con la
domanda (`ON DELETE CASCADE`): una FK che rifiuta la cancellazione ferma il giro CLEANUP sull'intera tabella
(`automazione-db` §4.5, «Un guard che rifiuta una riga…»). E la pulizia dei token che nessuno chiama si decide lì.

**Per Tid**
- ~~l'apply di `20261206-11` … `-17` e dei tre CSV; la doc auto-generata (la pagina nuova di `iscrizioni` e del building
  block; il link della guida `automazione-db` la aspetta); il runner su `anagrafiche/test-iscrizioni-tabella-v1` e
  sui tre presidi sopra~~: applicato, doc rigenerata, verdi col runner (Tid, 2026-12-06). Su dbdev la regola 30
  porta `ttl_days` 30, e i changeSet `20261206-11` … `-17` sono nel registro;
- ~~il termine di 30 giorni per le domande decise è una proposta~~: confermato con l'apply del CSV così com'era
  (2026-12-06);
- il commit del lotto.

#### 5.15.11 Il lotto L6: il token in una sede sola (2026-12-06) — applicato e verde

Letto sul catalogo di dbdev il 2026-12-06.

Il punto 6 del §5.6.5, con D-P4, E-4, D-QBE3 (b) e la nota «Per L6» del §5.15.10.

**Che cosa c'è**

| Oggetto | Fatto | Che cosa vuol dire per L6 |
| --- | --- | --- |
| `config.token_monouso` | `token_hash` unico, `tipo` libero, `auth_user_id NOT NULL` (FK Django `ON DELETE CASCADE`), `scadenza`, `utilizzato`/`utilizzato_at`/`ip_utilizzo`, `meta`; niente RLS; l'app ha tutto il DML | la tabella resta la sede; cambia chi la possiede |
| `meta ->> 'identita_id'` | lo scrive il BE per gli inviti delle vesti (`InvitoVesteService`), lo leggono `script.fn_stato_veste` (l'invito pendente) e il BE (`invalidate_for_identita`, `attiva_veste`). Sulle righe di dbdev la credenziale del token e quella della veste coincidono sempre (fatto datato) | la colonna `identita_id` prende il posto della chiave del JSON (E-4) |
| `script.fn_stato_veste` | `BEGIN ATOMIC`; il join al token è su credenziale **e** `meta ->> 'identita_id'` | si adegua: legge la colonna |
| `anagrafiche.fn_accendi_veste` | `DEFINER`, accende la veste che il BE le passa, senza token: il limite di D-3c-1 (a). Il solo chiamante BE è `attiva_veste`, che valida il token, lo consuma con un `UPDATE` suo e poi accende | il verbo che consuma il token e accende in un'istruzione chiude il limite (era l'opzione (c) di D-3c-1, rimandata «al giro dell'iscrizione») |
| `config.fn_cleanup_token_scaduti` | nessun job e nessuna funzione la chiamano; il termine è un default di 30 giorni nell'argomento. La guida `risorse-umane-e-accessi` dice «job pgAgent periodico»: **non è vero** | i token non si cancellano mai: si decide qui (Q-TK-1) |
| `E_TOKEN` | a catalogo: «Token non valido, scaduto o gia' utilizzato.» | il codice unico del punto 9 c'è già: si riusa |
| `anagrafiche.identita_digitali` | ha `attivo`; nessun vincolo d'unicità su `(id, auth_user_id)` | una FK semplice verso la veste la legherebbe sull'ATTIVO: la veste dell'invito nasce spenta, e il *require* rifiuterebbe il token (il caso di `profili_accesso_bindings`, eccezione del 2026-09-25) |

**Che cosa ne segue, senza decisioni nuove**
- `auth_user_id` facoltativo; `iscrizione_id` → `anagrafiche.iscrizioni` `ON DELETE CASCADE` (§5.15.10, «Per L6»: altrimenti
  una domanda con un token ferma il giro CLEANUP dell'intera tabella).
- `identita_id` con una **FK composita** `(identita_id, auth_user_id)` → `identita_digitali (id, auth_user_id)` (un `UNIQUE`
  nuovo sulla veste, come la porta in L5): il token di una veste è della credenziale di quella veste, e il motore
  ATTIVO non lega le FK multicolonna, quindi niente eccezione. `ON DELETE CASCADE`: un token senza la sua veste non
  vale niente, come senza la sua credenziale.
- `CHECK`: il token è di una credenziale **o** di una domanda (`num_nonnulls(auth_user_id, iscrizione_id) = 1`); la
  veste solo col token di una credenziale.
- Un building block interno che consuma: per hash e tipi ammessi, non usato e non scaduto, lo segna usato in un
  `UPDATE … RETURNING` (due conferme insieme: una sola vince) e rende la riga; nessuna riga se non vale, e il verbo
  che lo chiama risponde `E_TOKEN`, la stessa risposta per scaduto, usato e inesistente. Senza `EXECUTE` per l'app:
  lo chiamano i verbi (questo lotto e L8).

**Decisioni per Tid**

| # | Domanda | Proposta |
| --- | --- | --- |
| Q-TK-1 | **La pulizia dei token.** Oggi non la fa nessuno | **Il framework CLEANUP**, come Q-IS-1: `cleanup_at`, una regola `CLEANUP_AT` della tabella (base `scadenza`, 30 giorni), il trigger alla nascita (la scadenza è nota all'`INSERT`); `config.fn_cleanup_token_scaduti` e il suo pgTAP si ritirano (regola del 2). Un token usato o invalidato si cancella 30 giorni dopo la **scadenza** e non dopo l'uso: si conserva un po' di più, mai di meno ✅ **Tid, 2026-12-06: come proposto.** |
| Q-TK-2 | **Il ponte del JSON.** Il BE scrive oggi `meta.identita_id`, non la colonna | Un trigger di normalizzazione (fase `a01`) riempie `identita_id` dal JSON quando la colonna è vuota, e rifiuta i due valori diversi; le righe di oggi si riportano nel changeSet. È un debito dichiarato, con la richiesta al BE (scrivere la colonna): quando il BE la scrive, il trigger si ritira e la chiave sparisce dal JSON. Così `fn_stato_veste` legge solo la colonna da subito ✅ **Tid, 2026-12-06: come proposto.** |
| Q-TK-3 | **L'accettazione dell'invito.** Il punto 6 la vuole sul verbo del token | **In L6**: `anagrafiche.fn_accetta_invito_veste(hash, tipi, ip)`, `DEFINER`, anonimo come `fn_accendi_veste`: consuma il token e accende la sua veste (credenziale e veste dalle colonne del token) in una transazione. Chiude D-3c-1. Al BE: `attiva_veste` lo chiama al posto di `consume` + `attiva_identita`; dopo, l'`EXECUTE` di `fn_accendi_veste` all'app si ritira. La password resta del BE, nella stessa transazione, come oggi ✅ **Tid, 2026-12-06: come proposto.** |

**Che cosa si è scritto** (2026-12-06; scritto e provato, non applicato)

| ChangeSet / file | Che cosa |
| --- | --- |
| `00_schema/anagrafiche/20261206-18` | `identita_digitali`: `UNIQUE (id, auth_user_id)`, la chiave della FK composita |
| `00_schema/config/20261206-19` | `token_monouso`: `auth_user_id` facoltativo; `iscrizione_id` (FK `ON DELETE CASCADE`), `identita_id` (FK composita con la credenziale, in cascata), `cleanup_at`; i tre `CHECK` (di chi, la veste con la credenziale, il ponte); due indici parziali; le righe di oggi riportate dal JSON (quelle che puntano a una veste non della credenziale si invalidano, col conteggio nel `NOTICE`) |
| `20_code/config/20261206-20` | il ponte, `trgfn_token_monouso_veste_dal_meta` in `a01`: la veste dal JSON alla colonna, senza sollevare |
| `20_code/config/20261206-21` | il trigger alla nascita `m50`: `cleanup_at` = scadenza + 30 giorni |
| `20_code/script/20261206-22` | `fn_stato_veste`: il token pendente per `identita_id` |
| `20_code/config/20261206-23` | `config.fn_consuma_token(hash, tipi, ip)`: un `UPDATE … RETURNING`, zero righe se il token non vale |
| `20_code/anagrafiche/20261206-24` | `anagrafiche.fn_accetta_invito_veste(hash, tipi, vesti, ip)`, `DEFINER`, senza PUBLIC: consuma e accende; `E_TOKEN`, la stessa risposta per ogni rifiuto |
| `20_code/config/20261206-25` | ritiro di `config.fn_cleanup_token_scaduti`; il suo pgTAP `config/test-fn-cleanup-token-scaduti.sql` è cancellato |
| `90_end/20261206-26` | `fn_consuma_token` riservata; le altre due sedi: `v_fn_riservate` nel loop `20260205-41` e il provisioning |
| CSV `automation_rules_tbl` | id 31: `CLEANUP_AT` di `config.token_monouso`, 30 giorni, base `scadenza` (31 è libero su scratch e dbdev, letto il 2026-12-06) |
| `db/pgtap/config/test-token-sede-unica-v1.sql` | 18 test (il 18 dalla verifica), runner owner |
| `db/pgtap/anagrafiche/test-area-accessi-v1.sql` | la fixture del test 9 riscritta: il token con la veste di un'altra credenziale non si scrive più (la FK composita); il caso resta, con un token della credenziale che non è della veste |
| guide e manuali | `risorse-umane-e-accessi`, `architettura-permessi-e-autorizzazioni`, `architettura-multi-face-auth`; il manuale di `token_monouso` riscritto, quello di `fn_cleanup_token_scaduti` cancellato; i manuali BE `api_token_cambio_password` e `api_email` (la pulizia) |

**Senza eccezione ATTIVO.** La veste è legata dalla FK composita, che il motore ATTIVO non tratta: niente
riga in `automazione_attivo_eccezioni`, e `test-automazione-attivo-senza-filtro-nome-v1` resta verde.

**La prova** (scratch, 2026-12-06). L'estratto dei nove changeSet gira intero, con la regola 31 simulata da uno YAML.
`config/test-token-sede-unica-v1` è verde, 17 su 17, anche col `search_path` del runner; il cancello
`guardrail_pgtap_testo_catalogo.py` passa. Verdi anche `anagrafiche/test-area-accessi-v1` (18, con la fixture
riscritta), `anagrafiche/test-veste-accensione-invito-fixture-v1` (24), `config/test-fk-auth-user-ponte-django-v1`,
`dbops/test-definer-senza-public-v1` (rosso alla prima corsa: mancava il `REVOKE … FROM PUBLIC` del verbo, aggiunto),
`test-security-definer-search-path-v1`, `test-riferimenti-morti-v1`, `test-postura-proprietario-rls-v1`,
`test-numerici-finiti-v1`, `test-marcatori-automazione-senza-esecutore-v1`,
`test-automazione-attivo-senza-filtro-nome-v1`. ⚠️ `anagrafiche/test-veste-revocata-v1` gira come app, e da
proprietario si ferma allo stesso punto con e senza l'estratto: la prova non lo giudica, lo giudica il runner.

**Le guide** (`scripts/guide_coinvolte.py`, 2026-12-06)

| Guida o nota | Esito |
| --- | --- |
| `risorse-umane-e-accessi` | **indietro, aggiornata**: la sede unica, il verbo del link, il consumo, la pulizia (diceva «job pgAgent periodico», che non c'era) |
| `architettura-permessi-e-autorizzazioni` | **indietro, aggiornata**: il verbo senza guard dell'accensione, col verbo del link e il limite che resta finché il BE non passa da lì |
| `architettura-multi-face-auth` | **indietro, aggiornata**: l'attivazione dal verbo del link; il resto (§8.2) si riscrive con L9 |
| `automazione-db` | coerente: il token è un registro che scade coi quattro pezzi di §4.5 |
| `contratto-guc-app` | coerente: la richiesta anonima chiede al DB, e il verbo non legge GUC d'identità |
| `soggetti-e-ruoli-anagrafici`, `storicizzazione-tabelle`, `processi-pgagent-funzionali`, `pgtap-come-si-scrive-un-test`, `_sincronizzazione-accesso`, `_ultimo-super-admin`, `_identificativo-fiscale` | coerenti: nominano la veste o la domanda per regole che il lotto non tocca |
| `audit-e-tracciabilita` (dalla verifica) | coerente: nomina `trgfn_cleanup_at_alla_nascita` e `fn_cleanup_at_regola` per il framework CLEANUP, che il token usa come descritto |
| `emittenti-fiscali`, `gestione-commesse`, `generazione-cliente`, `gestione-delle-istanze-utility`, `gestione-dei-pagamenti`, `configurazione-e-gestione-parametri`, `Messaggi-di-Errore-e-Generazione-Log`, `analisi-tracciamento-processi-e-job`, `fatturazione`, `presidi-e-registri-del-debito`, `_emittente-del-billing-account`, `_chiave-unica-cliente`, `_dati-societari` (dalla verifica) | non riguardate: le trova la fixture del pgTAP (`billing_account`, `emittenti_fiscali_utilities`, `tipi_soggetto_dettaglio`, `fn_get_ba_emittente_sr_id_installazione`) o `script.fn_log_and_raise_error` |



**Per la richiesta al team BE/FE:** spostata il 2026-12-06 nel documento vivo, §5.15.13 («Ciò che i lotti chiusi lasciano a L8 e L9»), dove si consolida con L9.

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-06). I nove changeSet riletti sul catalogo di dbdev: il
corpo di `fn_stato_veste` è quello vivo salvo il join, le proprietà ripetute; l'ordine del migrate regge le
`preConditions` (`-24` dopo `-23`: conta `YYYYMMDD-NN`, non la cartella); i lettori di `token_monouso` lato DB sono
`fn_stato_veste` e la pulizia ritirata, nient'altro (`pg_depend`, `prosrc`, viewdef). Corretto:
- **un pgTAP mancante**: il `COMMENT` del verbo promette che la veste revocata risponde `E_VESTE_REVOCATA` e lascia
  il token da usare, e nessun test lo costruiva (`test-veste-revocata-v1` prova `fn_accendi_veste`, non il verbo
  del link). È il caso 18 di `config/test-token-sede-unica-v1`;
- **un manuale indietro**: `script/manual/fn_stato_veste.md` cercava l'invito pendente in `meta.identita_id`; ora la
  colonna, con lo stato `REVOCATA` che mancava nella tabella;
- la data di revisione sul manuale di `token_monouso`; due paragrafi doppi in `PROJECT_CONTEXT` (da un merge).
- **l'apply di `-19` fallito** (Tid, 2026-12-06): l'operatore jsonb `?` nel `CHECK` del ponte, fuori da un blocco
  `$…$`, il driver JDBC di Liquibase lo legge come segnaposto e lo manda come `$1` (errore di sintassi). `-19` è
  tornato indietro per intero (`-18` resta applicato); il `CHECK` e il riporto ora usano `meta -> 'identita_id' IS
  NULL` / `IS NOT NULL`, lo stesso test. La prova con psql non lo vede: lo vede solo il migrate.

La prova (scratch): l'estratto dei nove changeSet, con la regola 31 simulata, gira intero;
`config/test-token-sede-unica-v1` 18 su 18 (e il cancello `guardrail_pgtap_testo_catalogo.py` passa);
`anagrafiche/test-area-accessi-v1` 18, `anagrafiche/test-veste-accensione-invito-fixture-v1` 24 e
`dbops/test-definer-senza-public-v1` 5, uguali con e senza l'estratto.

Fatto datato, per Tid: le dieci FK di `anagrafiche.iscrizioni` (L5) sono senza decisione in `dbops.fk_index_policy`
(letto su dbdev il 2026-12-06): nove `DA_DECIDERE`, come circa cinquecento altre della politica, e quella verso
Django senza riga. Nessuna ha una riga nel CSV. Le due FK nuove del
token sono coperte dai loro indici parziali (§8.7: predicato `IS NOT NULL` sulle colonne della FK).

**Per Tid**
- ~~l'apply di `20261206-18` … `-26` e del CSV; la doc auto-generata (le pagine di `fn_consuma_token` e
  `fn_accetta_invito_veste`; quella di `fn_cleanup_token_scaduti` deve sparire); il runner su
  `config/test-token-sede-unica-v1`, `anagrafiche/test-area-accessi-v1`, `anagrafiche/test-veste-revocata-v1`,
  `anagrafiche/test-veste-accensione-invito-fixture-v1` e `dbops/test-definer-senza-public-v1`~~: applicato (`-18`
  alle 15:52, `-19` … `-26` alle 15:54, dopo la correzione del `?`), verdi col runner, doc rigenerata (Tid,
  2026-12-06). Su dbdev la regola 31 porta `ttl_days` 30 e base `scadenza`;
- il `NOTICE` del `-19`: letto dopo l'apply, `config.token_monouso` su dbdev ha **zero righe** (2026-12-06), mentre
  l'analisi ne contava 3 da riportare. Fatto datato, senza conseguenze sul lotto (nessuna riga col JSON resta fuori
  dalla colonna); quante ne ha riportate il `NOTICE` lo sa solo il log dell'apply;
- ~~il commit di L5 e di L6~~: 2026-12-06.

---
{% include-markdown "signature-core.md" %}
