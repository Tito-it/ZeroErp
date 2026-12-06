# Brief DB — Gli accessi e l'area clienti: la porta dell'azienda, l'iscrizione da sé, la veste cliente unica

## ⏭️ Chi riparte — aggiornato al 2026-12-06

**Riparte: la sessione DB, con L7.** L5 e L6 sono committati il 2026-12-06. L6, il token in una sede sola, è applicato il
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
[brief-db-accessi-area-clienti-storia](../work-done/2026/brief-db-accessi-area-clienti-storia.md), con la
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
| 7-quater-quindecies | sessione DB | L7, la madre della credenziale del cliente | §5.6.5 punto 7, §5.15.1 | 7-quater-quaterdecies |
| 8 | sessione DB | Il ritiro di `activate-shop` (BE) e la chiusura dell'`INSERT` dell'app | storia §5.3.6 | 7 |
| 9 | Tid | S-T5-a: in quale giro (proposta: con quello della veste cliente per azienda, che rilegge la strada della credenziale) | §5.7 | — |

**Decisioni aperte di Tid:** se coprire i clienti della veste per azienda in «Altri accessi» (un progressivo in più,
`dbops.fn_pgtap_crea_cliente` col quarto parametro: §5.13, «Il G6», in fondo); il giro di S-T5-a (§5.7); D-M6, che aspetta il cantiere del negozio
([analisi-modello-area-clienti](analisi-modello-area-clienti.md) §7).
**Da committare:** nulla. **Committati il 2026-12-06:** i lotti L5 (§5.15.10) e L6 (§5.15.11), applicati, verdi col
runner, con la doc auto-generata.
**Committato il 2026-12-04:** tutto il giro «la veste cliente per azienda» fino al G6, insieme (Tid, 2026-12-03: la documentazione si
committa con il giro). I changeSet `20261203-21` … `-62`, `20261204-04`, `20261204-05`; i CSV di `80_data` e il loop
dei grant (`20260205-41`); il provisioning; i pgTAP dei lotti G1 … G6; la doc auto-generata; le guide corrette
(`pgtap-come-si-scrive-un-test`, `soggetti-e-ruoli-anagrafici`, la nota `_sincronizzazione-accesso`); questo brief
con le analisi e le decisioni dal 2026-12-03. ⚠️ I `20261204-01` … `-03` sono di un altro brief
(`brief-db-tx-id-dei-guard`), e l'altra sessione li committa col suo.

---

## 0. Il piano da percorrere

Il piano dei giri chiusi, tutto spuntato, è nell'archivio.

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
  - [ ] L7, la madre della credenziale del cliente (punto 7)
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

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25; riorganizzato il 2026-12-03. **A chi:** Tid; il team BE/FE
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
> **Guide verificate:** gli esiti dei giri chiusi sono nell'archivio (§3.3); quelli dell'iscrizione al §5.6.5;
> quelli di D-VA-1 al §5.9; quelli del giro «la veste cliente per azienda» ai §5.10.4, §5.12 e nei paragrafi «lascia
> al lotto H» del §5.13, più le quattro trovate dalla `/verifica-db` del 2026-12-04 (§5.13, in fondo); quelli del giro
> delle porte al §5.14.3 e §5.14.5, più le cinque trovate dalla sua `/verifica-db` (§5.14.5, «La verifica»); quelli
> dei lotti L5 e L6 al §5.15.10 e §5.15.11, più quelle trovate dalla `/verifica-db` del 2026-12-06 (§5.15.11, «La
> verifica»).

---

## 5. I giri aperti

§1-§5.5, i giri chiusi, sono nell'[archivio](../work-done/2026/brief-db-accessi-area-clienti-storia.md) con la
stessa numerazione.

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

**La richiesta al team BE/FE** (si dettaglia dopo l'apply; l'elenco è il punto di partenza, non il confine)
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
  dell'operatore, [contratto-guc-app](../../guide/contratto-guc-app.md)). Riusare la stessa GUC per il cliente va
  verificato contro le policy dello scope emittente, che la leggono pensando a un operatore. Con D-VA-1 (a) la GUC
  nuova non serve: l'azienda arriva dalla veste (§5.9);
- il segno sul modello scritto: l'[analisi del modello](analisi-modello-area-clienti.md) §3.2 dice ancora «la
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
significato del dato ([storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md) §«La classe la decide il
significato del dato»): una domanda d'iscrizione in attesa è un **dato di lavoro**, classe «nessuno», fuori dal
registro e dalla mappa dello scope. L'anagrafica che nasce alla conferma è classe `C` come ogni anagrafica, ed è
giusto. Resta la conservazione per stato: proposta, la domanda in attesa scade col suo token; quella confermata o
rifiutata si cancella dopo N giorni, col parametro della pulizia dei token; quella in `RICHIESTA` resta finché
l'operatore decide, poi segue la confermata o la rifiutata. → **D-P5**.

**P-6 — `PR`.** Il controesempio c'è, ed è sul seed: **`PR` ha `abilita_fattura = 'S'`**, e **nessuna funzione e
nessuna vista del DB legge `abilita_fattura`** né lo stato del cliente per decidere la fatturazione (le funzioni che
leggono lo stato sono di anagrafica: la chiave, le date, la catena, disdetta e subentro). Non c'è nemmeno una
transizione da o verso `PR` in `config.transizioni_stati_cliente`. E `PR` vuol dire un'altra cosa: il flusso
pre-contrattuale, «il contratto arriva dopo» ([generazione-cliente](../../guide/generazione-cliente.md)), che non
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
  `fn_login_parametri`; [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §3.2).
  Proposta: `fn_registra_iscrizione` si dichiara come quei verbi, e il freno per provenienza **riusa** quei pezzi
  (regola del 2), oltre al throttle del BE. → **D-P7**.

#### 5.8.2 Le guide dell'analisi (`scripts/guide_coinvolte.py`, 2026-12-03)

Oltre a quelle del §5.9.5: 15 guide e 2 note sugli oggetti nuovi del punto.

| Guida o nota | Esito |
| --- | --- |
| [generazione-cliente](../../guide/generazione-cliente.md) | coerente: `fn_crea_cliente` col soggetto esistente e l'azienda; con D-P6 il cliente iscritto nasce attivo come dice la guida. **Indietro al giro**: un cliente può nascere da una conferma, sotto un soggetto da verificare |
| [storicizzazione-tabelle](../../guide/storicizzazione-tabelle.md) | coerente: la domanda d'iscrizione è un dato di lavoro, fuori dal registro |
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | coerente sull'identificativo che corregge solo il super admin. **Indietro con D-P1**: il segno «da verificare» |
| [gestione-dei-contatti](../../guide/gestione-dei-contatti.md), `_contatto-predefinito` | coerenti: il contatto del ruolo con nominativo ed email; R-2 legge i contatti del soggetto |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro con D-P4**: i token stanno in `token_monouso`, ma non tutti di una credenziale; l'accettazione dell'invito diventa un verbo |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | contraddetta, come già al §5.9.5; §3.2 coerente (il freno del login, che l'iscrizione riusa) |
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
[architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §5 e sulla nota
[_emittente-del-billing-account](../../dbzero/anagrafiche/_emittente-del-billing-account.md), 2026-12-03.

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
[pr-b-shop-b2c-cambio-modello](../work-done/2026/pr-b-shop-b2c-cambio-modello.md), decisione 2: «una credenziale,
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
| fornitore | `acquisti.ordini` **non ha l'azienda** e ha la RLS spenta (le due policy del fornitore non agiscono); è il §4.1 di [analisi-simmetria-acquisti-vendite](analisi-simmetria-acquisti-vendite.md) |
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
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | **contraddetta** (§2.1, §3, §4.3, §5.1-§5.2, §6.4, §7): è il cambio di modello deciso (D-VA-1, M-3, D-M4). Si riscrive col giro |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al giro**: le vesti esterne (le tabelle dei tipi, l'unicità «per credenziale, soggetto e tipo», `fn_crea_veste_portale`), la revoca per azienda |
| [contratto-guc-app](../../guide/contratto-guc-app.md) | **indietro al giro**: `app.ruolo_applicativo` vale `CLIENTE`; nessuna GUC nuova (l'azienda arriva dalla veste) |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro al giro**: «cinque vesti applicative» e il preset «per portale e shop» |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) | **indietro al giro**: la porta dell'azienda |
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
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) §«L'identificativo fiscale, una volta scritto, non si cambia» | **indietro**, già dichiarata con D-P8; con D-P12 si aggiunge chi corregge dentro la finestra (tutte le aziende del soggetto) e chi verifica |
| [risorse-umane-e-accessi](../../guide/risorse-umane-e-accessi.md) | **indietro al giro**, già dichiarata (§5.10.4); con A1 la tabella dei verbi dice che `fn_crea_veste_portale` controlla il permesso |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) | contraddetta, come già al §5.10.4 |
| [architettura-permessi-e-autorizzazioni](../../guide/architettura-permessi-e-autorizzazioni.md) | **indietro al giro**, già dichiarata (§5.10.4); con A3 i bindings rifiutano i valori ritirati |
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
| [emittenti-fiscali](../../guide/emittenti-fiscali.md) §«Le utilities che l'azienda gestisce» | **indietro, aggiornata nel lotto**: le utility aperte, i due codici, la funzione nel «Vedi anche» |
| [generazione-cliente](../../guide/generazione-cliente.md), `_emittente-del-billing-account` | **indietro al lotto L8**: il cliente che nasce dall'iscrizione, sull'utility aperta e sull'azienda della porta |
| [gestione-delle-istanze-utility](../../guide/gestione-delle-istanze-utility.md), [gestione-dei-pagamenti](../../guide/gestione-dei-pagamenti.md) | coerenti: il PDP e le utility gestite restano come li descrivono |

**Per la richiesta al team BE/FE** (si consolida al lotto L9): il segno «aperta all'iscrizione» nella riga
dell'utility gestita dell'emittente (lettura e scrittura) e i due codici nuovi; il modulo d'iscrizione legge
`fn_utility_aperte_iscrizione` dopo `fn_porta_dell_indirizzo`.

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
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro, aggiornata nel lotto**: §«Il soggetto da verificare», il verbo e la check nel «Vedi anche» |
| [fatturazione](../../guide/fatturazione.md) | **indietro, aggiornata nel lotto**: il cancello all'emissione coi due motivi, e sul lotto una fattura rifiutata ferma l'allineamento |
| [architettura-multi-face-auth](../../guide/architettura-multi-face-auth.md) §6 | **indietro, aggiornata nel lotto**: la ricevuta del cliente da verificare |
| [iva-risolutore-di-riga](../../guide/iva-risolutore-di-riga.md) | coerente: descrive il motivo dell'aliquota, che non cambia |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `pgtap-come-si-scrive-un-test`, `processi-pgagent-funzionali`, `risorse-umane-e-accessi` | coerenti per L3: nominano i soggetti con regole che il lotto non cambia (il cliente nato dall'iscrizione è del lotto L8) |

`vendite.trgfn_fatture_guard_stato` non lo cita nessuna guida: la `fatturazione` ora descrive il cancello e
nomina la check, che è il concetto; il trigger resta un dettaglio.

**Per la richiesta al team BE/FE** (si consolida al lotto L9): il segno «da verificare» dove il soggetto si mostra
(scheda, liste, la scelta del cliente); il gesto «Verifica» sulla scheda del soggetto, proposto da
`fn_check_verifica_soggetto` e nascosto senza il livello `TUTTO`, che chiama `fn_verifica_soggetto`; la proposta
della verifica quando l'operatore crea un cliente su un soggetto da verificare; i quattro codici nuovi; la pipeline
del lotto, che regge il rifiuto di una fattura (GR-I-3); chi scrive `shop.ricevute`, quando ci sarà, riceve
`E_RICEVUTA_SOGGETTO_DA_VERIFICARE`. ⚠️ (2026-12-06, dal pre-commit del lotto L1): la chiave
`anagrafiche.soggetti.verifica_reason.senza_conto_azienda`, che `fn_check_verifica_soggetto` emette, manca dai
locales `it.json`/`en.json`: `check-i18n-keys` è rosso finché il FE non la aggiunge.

**La verifica** (`/verifica-db`, sessione nuova, 2026-12-05, insieme al giro 1 di
[brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md) §8.10):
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
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) | **indietro, aggiornata nel lotto**: il terzo punto di controllo, «Il codice fiscale corrisponde alla persona», l'ordine dei controlli, la check, il guard e le quattro parti nel «Vedi anche» |
| [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | **indietro, aggiornata nel lotto**: la firma della fixture, §«Il codice fiscale di una persona è coerente coi suoi dati» |
| `_identificativo-fiscale` | coerente: la forma e la chiave dell'identificativo non cambiano |
| `gestione-degli-indirizzi`, `configurazione-e-gestione-parametri`, `gestione-conti-bancari`, `riclassificazione-vie`, `_indirizzo-libero`, `risorse-umane-e-accessi` | coerenti: nominano i soggetti o i comuni con regole che il lotto non cambia |

`script.fn_valida_codice_fiscale` e il dispatch della forma restano interni: la guida descrive la forma.

**Per la richiesta al team BE/FE** (si consolida al lotto L9):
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

**L'esito** (Tid, 2026-12-06): `20261205-08` … `-15` e i due CSV applicati, i pgTAP verdi col runner (anche
`anagrafiche/test-soggetti-indirizzi-required`, che la prova non lanciava), la doc auto-generata rigenerata.
Prima della corsa, Tid ha riportato rosso il test 1 di `anagrafiche/test-soggetto-natura-identificativo-ruoli-v1`:
non era del lotto (lo stesso rosso c'era senza), ma del montaggio `a01` di CODICE_MAIUSCOLO del giro 1
dell'immutabilità. È corretto lì, insieme al test 7 di `script/test-trgfn-doc-stato-iniziale-v1`
([brief-db-immutabilita-parla-per-prima](brief-db-immutabilita-parla-per-prima.md) §8.11). Il `/verifica-db` del lotto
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
| [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) §«L'identificativo fiscale, una volta scritto, non si cambia», `_identificativo-fiscale` §«Un identificativo scritto non si cambia» | **contraddette: è un cambio di modello già deciso** (D-P8 e D-P12 c, 2026-12-03, che revocano in parte la regola del 2026-11-09 e D-T5-3 a). Si riscrivono nel lotto, insieme al limite della corsa e a quelli di Q-FI-2 e Q-FI-4 |
| [emittenti-fiscali](../../guide/emittenti-fiscali.md), `_emittente-del-billing-account` | coerenti: la finestra del billing account (`fn_ba_ha_storia_emittente`) non cambia; si aggiunge un rimando se Q-FI-2 fa contare l'azienda come soggetto |
| [fatturazione](../../guide/fatturazione.md) | coerente con Q-FI-1 (b): l'istantanea resta quella che si prende al passo DRAFT. Con (a) diventa **indietro** (il limite della bozza) |
| `generazione-cliente`, `gestione-dei-contatti`, `gestione-delle-istanze-utility`, `gestione-pratiche`, `messaggi-audit`, `processi-pgagent-funzionali`, `risorse-umane-e-accessi` | coerenti: nominano i soggetti con regole che il lotto non cambia |
| [pgtap-come-si-scrive-un-test](../../guide/pgtap-come-si-scrive-un-test.md) | coerente; si rilegge in costruzione, se serve una fixture per la fattura con l'istantanea |

**Per la richiesta al team BE/FE** (si consolida al lotto L9): il form spegne i tre campi per la stessa regola,
che ora dipende dal soggetto, e chiede la check per spiegare il motivo; il messaggio di
`E_SOGGETTO_ID_FISCALE_IMMUTABILE` cambia; i codici nuovi dei motivi; censire nel BE chi legge codice fiscale,
partita IVA o stato del soggetto contando sul fatto che **solo il SUPER_ADMIN li cambia** (GR-I-1).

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

**Le guide**, nello stesso giro: [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md)
§«L'identificativo fiscale, una volta scritto, non si cambia» riscritta (la finestra, i tre motivi, i limiti);
`_identificativo-fiscale` riscritta (§«Un identificativo scritto non si cambia», §«La finestra di correzione»,
§«Dove sta la regola»); `_emittente-del-billing-account`: il BB nuovo e chi lo legge;
[emittenti-fiscali](../../guide/emittenti-fiscali.md) §«Il soggetto: un'azienda con partita IVA»: il rimando
(Q-FI-2 fa contare l'azienda come soggetto). Le altre del §5.15.6: coerenti.

**Per la richiesta al team BE/FE** (si consolida al lotto L9):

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
  [soggetti-e-ruoli-anagrafici](../../guide/soggetti-e-ruoli-anagrafici.md) («Limiti dichiarati») e in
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

**Debito dichiarato: il ponte del JSON** (Q-TK-2). Il trigger `a01`, la funzione e
`chk_token_monouso_veste_come_meta` si ritirano in un changeSet quando il backend scrive `identita_id` e smette di
scrivere la chiave nel JSON; nello stesso changeSet la chiave esce dalle righe.

**Debito residuo: chi consuma ancora da sé.** Il reset della password consuma il token con l'`UPDATE` del
backend, e l'app ha ancora tutto il DML della tabella. Il consumo in un punto solo vale per l'invito (con la
richiesta qui sotto) e per la conferma della domanda (L8); il reset ha bisogno di un suo verbo, che decide Tid
quando chiudere il DML dell'app.

**Richiesta al team BE/FE** (L6; si consolida con L9, come L1 … L3)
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
4. **S-T5-a**, nel giro che Tid sceglie (§5.7).

---
{% include-markdown "signature-core.md" %}
