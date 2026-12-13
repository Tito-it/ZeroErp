# Brief DB — Gli accessi e l'area clienti: la porta dell'azienda, l'iscrizione da sé, la veste cliente unica

## ✅ Chiuso il 2026-12-12 — archiviato in `work-done/2026/`

**Riparte: nessuno.** La suite pgTAP intera è verde (Tid, 2026-12-12) e il brief è archiviato lo stesso giorno. Ciò che
resta va avanti altrove: i debiti residui nel brief
[brief-db-accessi-area-clienti-residui](../../work-in-progress/brief-db-accessi-area-clienti-residui.md) (aperto, non
iniziato); il collaudo a video nel copione
[collaudo-in-app-accessi-clienti-invito-e-porta](../../work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md),
§5-bis compreso; D-M6 e la riscrittura della guida multi-face nell'analisi
[analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md), che resta aperta. Il link
«Iscriviti» dal login della porta, nato dal passaggio del collaudo (2026-12-12), è lavoro FE fuori da questo brief.

⚠️ Fino alla chiusura qui c'era «Riparte: la sessione DB con la chiusura (riga 9): la suite pgTAP intera (Tid), poi l'archiviazione.» L'occhio sulle pagine dell'iscrizione è passato il 2026-12-12 nel copione [collaudo-in-app-accessi-clienti-invito-e-porta](../../work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md) §5-bis: è un collaudo a video, non tiene aperto il brief. Il BE/FE di R-PROFILO-1 e Q-PROFILO-1 è verificato e committato il 2026-12-12 (§5.15.16, A, «Il BE/FE di R-PROFILO-1» e «Q-PROFILO-1, la costruzione»): il cliente entra dal browser e legge il suo nome, e le rotte senza area sono della sola veste `OPERATORE`. Il lato DB (`20261211-10`) è chiuso il 2026-12-11: verificato, applicato su dbdev, pgTAP verdi, doc rigenerata, committato. Il nome dell'azienda nelle email e il form di login dalla porta sono verificati e committati il 2026-12-11 (§5.15.16, A, «Da provare a mano»). Intanto Tid, con l'occhio sulle pagine dell'iscrizione; poi la sessione DB con la chiusura (riga 9).** La prova a mano dalla porta vera (riga 4) è fatta sulle API il 2026-12-11. I due cambi nella query della lista «Altri accessi» sono verificati e committati il 2026-12-11 (§5.15.16, F, «R-P26-2, il passaggio BE»). R-P26-2 lato DB (il costo per riga di `anagrafiche.vw_accessi_altri`: `20261211-05` … `-07` e una riga di `fk_index_policy.csv`) è chiuso il 2026-12-11: verificato, applicato su dbdev, pgTAP verdi, doc rigenerata, committato. La misura della lista come `zeroerp_app` è fatta il 2026-12-12, senza difetti (§5.15.16, F, «R-P26-2, la misura come app»). Il giro 2 del punto 26 (`20261210-56` … `-60`, R-P26-1 compresa) è chiuso il 2026-12-11: verificato, applicato su dbdev con `ci_apply`, pgTAP verdi, doc rigenerata, committato (§5.15.16, F, «Il giro 2, la costruzione»).

⚠️ Il 2026-12-12, fino al passaggio nel copione, qui c'era «Riparte: Tid, con l'occhio sulle pagine dell'iscrizione; poi la sessione DB con la chiusura (riga 9)». ⚠️ Il 2026-12-12, fino al commit, qui c'era «Riparte: `/verifica` in una sessione nuova, poi il commit, del BE/FE di R-PROFILO-1 e di Q-PROFILO-1 …»: fatti. ⚠️ Il 2026-12-12, fino alla decisione, qui c'era «Riparte: Tid, con la decisione Q-PROFILO-1 …»: decisa (a) e costruita. ⚠️ Il 2026-12-11, fino al BE/FE, qui c'era «Riparte: il team BE/FE, con le quattro voci di R-PROFILO-1 …»: fatte. ⚠️ Il 2026-12-11, fino all'apply, qui c'era «Riparte: Tid, con l'apply di R-PROFILO-1 …»: fatto. ⚠️ Il 2026-12-11, fino alla verifica, qui c'era «Riparte: `/verifica-db` in una sessione nuova su R-PROFILO-1 …»: fatta. ⚠️ Il 2026-12-11, fino alla costruzione, qui c'era «Riparte: la sessione DB, con R-PROFILO-1 …»: scritto. ⚠️ Il 2026-12-11, fino alla prova, qui c'era «Riparte: il team BE/FE, con la prova a mano dalla porta vera (riga 4), che vuole prima una porta accesa»: fatta. ⚠️ Il 2026-12-11, fino al passaggio del BE, qui c'era «Riparte: il team BE/FE, con i due cambi nella query della lista «Altri accessi» …»: fatti. ⚠️ Il 2026-12-11, fino all'apply, qui c'era «Riparte: Tid, con R-P26-2 …: apply, pgTAP, doc rigenerata, commit»: fatti. ⚠️ Il 2026-12-11, fino alla verifica, qui c'era «Riparte: `/verifica-db` in una sessione nuova su R-P26-2»: fatta. ⚠️ Il 2026-12-11, fino alla costruzione, qui c'era «Riparte: Tid, con Q-P26-4 (il via a R-P26-2 …)»: dato. ⚠️ Il 2026-12-11, fino all'apply, qui c'era «Riparte: Tid, con l'apply del giro 2 del punto 26 …, `ci_apply`, i pgTAP su dbdev, la doc rigenerata e il commit»: fatti. ⚠️ Il 2026-12-11, fino alla verifica, qui c'era «Riparte: `/verifica-db` in una sessione nuova, sul giro 2 del punto 26»: fatta. ⚠️ Fino al 2026-12-11 qui c'era: **Riparte: la sessione DB, col giro 2 del punto 26 e con le due richieste nate dal passaggio BE (R-P26-1, R-P26-2, la seconda dopo il parere di Tid). Il passaggio BE è verificato e committato il 2026-12-10 (§5.15.16, F, «Il passaggio BE del giro 1»): nessuna istruzione del backend tocca più la tabella. Il team BE/FE ha ancora la prova a mano dalla porta vera (riga 4), che vuole prima una porta accesa.** ⚠️ Il 2026-12-10, fino al passaggio del BE, qui c'era «Riparte: il team BE/FE, coi verbi nuovi del giro 1 del punto 26 e le altre richieste (riga 7) …; dopo di lui la sessione DB col giro 2»: fatto, non committato. ⚠️ Il 2026-12-10, fino all'apply, qui c'era «Riparte: Tid, con l'apply del giro 1 …, i pgTAP su dbdev, la doc rigenerata e il commit»: fatti. ⚠️ Il 2026-12-10, fino alla verifica, qui c'era «Riparte: `/verifica-db` in una sessione nuova del giro 1 …»: fatta. ⚠️ Il 2026-12-10, fino alla costruzione, qui c'era «Riparte: la sessione DB, col giro 1 del punto 26 e dei ritiri». ⚠️ Il 2026-12-10, fino al disegno del giro, qui c'era «Riparte: la sessione DB, con i verbi del punto 26 … e i suoi ritiri …». ⚠️ Il 2026-12-10, fino alle decisioni di Tid, qui c'era «Riparte: Tid, con due decisioni: Q-P26-1 e Q-RT-2». ⚠️ Fino al 2026-12-10 qui c'era «Riparte: il team BE/FE, con la prova a mano dalla porta vera (riga 4)». **Il passaggio BE/FE di R-A-2 è verificato il 2026-12-09 e committato il 2026-12-10 (§5.15.16, «Il passaggio BE/FE di R-A-2»).** ⚠️ Fino al 2026-12-10 qui c'era «Riparte: Tid, `/verifica` e il commit del passaggio BE/FE di R-A-2 …»: fatti. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: il team BE/FE. Il resolver … e il lookup delle nature … leggono l'elenco da `anagrafiche.fn_nature_ammesse_per_ruolo` e ritirano le loro due query; il rifiuto della domanda col campo `tipo_soggetto_dettaglio_id` arriva al modulo; i manuali …»: fatto il 2026-12-09, da verificare e committare. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid, l'apply del giro di R-A-2 (`20261208-82` … `-84`, il CSV dei template), i pgTAP, la doc rigenerata e il commit …»: fatto il 2026-12-09. ⚠️ Fino al 2026-12-09 qui c'era anche «… e Tid l'`EXPLAIN` del cruscotto come app»: fatto dal team BE/FE il 2026-12-09 (§«Il nucleo INVOKER, la costruzione», «Prestazioni»). ⚠️ Fino al 2026-12-09 qui c'era «Riparte: `/verifica-db` in una sessione nuova del giro di R-A-2 …, poi Tid (apply, pgTAP, doc rigenerata, commit)»: la verifica è fatta il 2026-12-09. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: la sessione DB, con un giro solo: R-A-2 …, la variabile `scadenza` … e le righe `INVITO_SHOP`/`INVITO_SHOP_CROSS` ad `attivo = false` …»: il giro è scritto e provato sullo scratch il 2026-12-09. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: la sessione DB con R-A-2 …, `scadenza` …, `INVITO_SHOP` …; il team BE/FE con la prova a mano dalla porta vera (riga 4); Tid, l'`EXPLAIN` del cruscotto come app, e il commit della risposta BE»: la risposta BE è committata il 2026-12-09. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: il team BE/FE con la prova a mano dalla porta vera (riga 4); Tid, l'`EXPLAIN` del cruscotto come app; la sessione DB con R-A-2, dopo Q-A2-a». ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid, il commit del BE/FE del giro DB del 2026-12-09 …»: il BE/FE è verificato e committato il 2026-12-09. ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid, le decisioni V-1 e V-2 della `/verifica` …» (decise da Tid il 2026-12-09: V-1 (b), V-2 come proposto; fatte). ⚠️ Fino al 2026-12-09 qui c'era «Riparte: Tid, `/verifica` e il commit del BE/FE del giro DB del 2026-12-09 …». ⚠️ Fino al 2026-12-09 qui c'era «Riparte: il team BE/FE, prima le tre chiavi i18n che il DB emette (richiesta 5 …); poi il team BE/FE con le richieste 1-4 dello stesso paragrafo e il bersaglio del soggetto; Tid, l'`EXPLAIN` del cruscotto come app; la sessione DB con R-A-2, dopo Q-A2-a». ⚠️ Fino al 2026-12-09 qui c'era «Riparte: il team BE/FE, le tre chiavi i18n …; poi Tid (apply, pgTAP, commit) del giro DB del 2026-12-09 … e l'`EXPLAIN` del cruscotto come app».  R-A-1, R-A-3, R-B6-2 e 8-bis sono scritti e provati sullo scratch il 2026-12-09; R-A-4 è riprodotto in un pgTAP e corretto lo stesso giorno (Q-RA4-1 ✅ (a), `20261208-71`). ⚠️ Fino al 2026-12-09 qui c'era anche «Riparte: Tid, la decisione Q-RA4-1 (R-A-4)», e «R-A-4 è riprodotto in un pgTAP che resta rosso finché Tid non decide la correzione». ⚠️ Fino al 2026-12-09 qui c'era «Riparte: `/verifica-db` di R-F-3 in una sessione nuova, poi Tid (apply, pgTAP, commit) e l'`EXPLAIN` del cruscotto come app; poi la sessione DB con R-A-3, R-A-1, R-B6-2. Il team BE/FE riparte dopo l'apply di R-F-3, col bersaglio del soggetto». R-F-3 è scritto e provato sullo scratch il 2026-12-09 (§5.15.16, «R-F-3, la costruzione»). ⚠️ Fino al 2026-12-09 qui c'era «Riparte: la sessione DB con R-F-3 (la riga `SOGGETTO` di `config.tipi_entita`), poi R-A-1, R-A-3, R-B6-2; Tid, l'`EXPLAIN` del cruscotto come app. Il team BE/FE riparte dopo l'apply di R-F-3, col bersaglio del soggetto». Il BE/FE di R-F-2 è fatto, verificato (`/verifica`) e committato il 2026-12-09, tranne il bersaglio del soggetto (§5.15.16, «R-F-2 a video, il BE/FE»). ⚠️ Fino al 2026-12-09 qui c'era «Riparte: la sessione DB con R-F-3, R-A-1, R-A-3, R-B6-2; Tid, l'`EXPLAIN` del cruscotto come app e il commit del BE/FE di R-F-2», e prima «Riparte: Tid, l'`EXPLAIN` del cruscotto come app; il team BE/FE con la riga 2». Il nucleo INVOKER (`20261208-51`, `-52`) è verificato, applicato su dbdev il 2026-12-09, pgTAP verdi, doc rigenerata, committato lo stesso giorno (§5.15.16, «Il nucleo INVOKER, la costruzione»). ⚠️
Fino al 2026-12-09 qui c'era «Riparte: Tid, il commit del nucleo INVOKER; l'`EXPLAIN` del cruscotto come app», «Riparte: Tid, l'apply del nucleo INVOKER», e prima «Riparte: `/verifica-db` in una
sessione nuova del nucleo INVOKER». Poi la sessione DB prende R-A-1, R-A-3 e R-B6-2 (Q-B6-2-a ✅ (a)); R-A-2 aspetta Q-A2-a dal BE/FE.
Q-CH-1 ✅: tutto resta in questo brief, 8-bis, punto 26 e ritiri compresi. R-A-4 prima si riproduce in
un pgTAP: l'analisi critica del 2026-12-08 ne smentisce la diagnosi (§5.15.16, «L'analisi critica di ciò che resta»).

Il 2026-12-08 il lavoro chiuso (§5.6, §5.7, §5.15.1-§5.15.15, le parti chiuse del §5.15.16, §5.15.18 tranne R-B6-2,
§5.15.19, «Giri successivi») è passato nell'archivio
[brief-db-accessi-area-clienti-storia](brief-db-accessi-area-clienti-storia.md), con la numerazione
originale e con la tabella e il piano a spunta com'erano quel giorno. I rimandi a quei paragrafi vanno all'archivio.
Qui resta solo ciò che serve per chiudere.

| # | Chi | Che cosa | Dove | Aspetta |
| --- | --- | --- | --- | --- |
| 1 | sessione DB, poi Tid | **R-F-2 e R-F-1**: il nucleo INVOKER è scritto e provato (`20261208-51` il nucleo e la porta, `-52` la vista). `/verifica-db` ✅ 2026-12-09 (`-51`, `-52`, i due pgTAP, le pagine: nessun difetto; `-18`, già committato, fuori dal suo perimetro). ✅ 2026-12-09 apply, pgTAP verdi, doc auto-generata, commit. ✅ 2026-12-09 l'`EXPLAIN` come app (team BE/FE): il nucleo non pesa | §5.15.16, «Il nucleo INVOKER, la costruzione» | — |
| 2 | team BE/FE, poi sessione DB, poi team BE/FE | R-F-2 a video: ✅ 2026-12-09 il secondo motivo, la chiave, i segni, i totali (Q-RF-3), le tre guide e il manuale API, verificati e committati. Resta il bersaglio del soggetto: prima **R-F-3** (sessione DB, la riga `SOGGETTO` in `config.tipi_entita`, Q-RF-2), poi la destinazione nel FE | §5.15.16, «R-F-2 a video, il BE/FE» | R-F-3 per il bersaglio: scritto e provato 2026-12-09 (Q-RF3-1 ✅ `anagrafiche.soggetti`), ✅ applicato e committato 2026-12-09; ✅ 2026-12-09 le chiavi i18n e la destinazione `SOGGETTO` nel FE, col gesto accanto al segno del soggetto (committato il 2026-12-09) |
| 3 | sessione DB, poi team BE/FE | ✅ 2026-12-09 scritti e provati: **R-A-1** (il template `ISCRIZIONE_CONFERMA`, `azienda` e `link`; `scadenza` aspetta Q-RA1-1), **R-A-3** (`E_ISCRIZIONE_PASSWORD_NON_VALIDA`), **R-A-4** riprodotto (caso 43: domanda e conferma nella stessa transazione; caso 44: il verbo faceva scattare i controlli differiti di chi chiama) e corretto (Q-RA4-1 ✅ (a), `20261208-71`); ✅ 2026-12-09 applicati, pgTAP verdi, doc rigenerata, committati. ✅ 2026-12-09 scritti e provati sullo scratch **R-A-2** (il BB `anagrafiche.fn_nature_ammesse_per_ruolo`, `20261208-82`; il guard che lo legge, `-83`; la domanda che giudica la natura dichiarata, `-84`) e `scadenza` nella riga 10 del CSV (Q-RA1-1). ✅ 2026-12-09 verificati, applicati, pgTAP verdi, doc rigenerata, committati. ✅ 2026-12-09 il passaggio BE/FE: il resolver e il lookup delle nature leggono l'elenco dal BB e le due query sono ritirate; il rifiuto della domanda accende il campo della natura; zero nature = iscrizione chiusa (Q-RA2-BE-1, Tid). ✅ 2026-12-09 `/verifica`, 2026-12-10 commit | §5.15.16, «Il giro DB del 2026-12-09, la costruzione»; «Il giro DB di R-A-2, la costruzione»; «La verifica del giro di R-A-2»; «Il passaggio BE/FE di R-A-2» | — |
| 4 | sessione DB, poi team BE/FE | **R-PROFILO-1** (2026-12-11): il profilo rifiutava chi non è operatore, e il cliente non entrava. ✅ 2026-12-11 lato DB verificato, applicato, pgTAP verdi e committato (`20261211-10`); ✅ 2026-12-11 il BE/FE con le sue quattro voci; ✅ 2026-12-12 Q-PROFILO-1 decisa (a) e costruita; ✅ 2026-12-12 tutti e due verificati e committati. La parte A (le pagine anonime dell'iscrizione): ✅ committata in `3b15ecd74`; ✅ 2026-12-11 la prova dalla porta vera sulle API (l'email, il link, la conferma); l'occhio sulle pagine ✅ 2026-12-12 passato al copione `collaudo-in-app-accessi-clienti-invito-e-porta` §5-bis; il codice della password (R-A-3) ✅ 2026-12-09, committato | §5.15.16, A e «L'analisi BE/FE di A1-A5» | — (per guardare le pagine, la porta di prova 1627 su `DEVA` si riaccende: lo dice il copione). R-A-1 applicato il 2026-12-09 |
| 5 | sessione DB, poi team BE/FE | **R-B6-2**: ✅ 2026-12-09 scritta e provata la check `fn_check_decisione_iscrizione` (azienda di lavoro e stato; il livello resta al verbo, come per la verifica del soggetto), chiamata dai due verbi dopo il lucchetto, e la vista `vw_iscrizioni_azioni` registrata in `config.azioni_riga`; ✅ 2026-12-09 applicata e committata; ✅ 2026-12-09 il BE ne legge i motivi nella coda e nel dettaglio, il FE li mostra col registro (`useAzioneRiga`), committato il 2026-12-09 | §5.15.18, «R-B6-2, la costruzione»; §5.15.16, «Il BE/FE del giro DB del 2026-12-09» | — |
| 6 | sessione DB, poi team BE/FE | **8-bis**: ✅ 2026-12-09 scritti e provati il carattere di controllo (`script.fn_codice_fiscale_controllo`), il calcolo intero (`script.fn_codice_fiscale_calcolato`) e i pgTAP; ✅ 2026-12-09 applicati e committati; ✅ 2026-12-09 il BE calcola dal DB (`genera_cf`), committato il 2026-12-09; ✅ 2026-12-09 cancellato `cf_validator_it.py` (ok di Tid) | §5.15.17, «8-bis, la costruzione»; §5.15.16, «Il BE/FE del giro DB del 2026-12-09» | — |
| 7 | Tid, poi sessione DB e team BE/FE | **Il punto 26**: il verbo del reset della password e la chiusura del DML dell'app su `config.token_monouso`; nello stesso giro la RLS del token e il `DELETE` della riga 93 del registro del debito | §5.15.16, punto 26 | — (Q-P26-1 ✅ (a), Tid 2026-12-10: tutti i gesti sul token passano dai verbi, l'app perde ogni privilegio; §5.15.16, F, «L'analisi BE del punto 26»). Poi il BE passa, poi il DB toglie i grant. ✅ 2026-12-10 il giro 1 è verificato e applicato, pgTAP verdi. ✅ 2026-12-10 il BE è passato, committato: §5.15.16, F, «Il passaggio BE del giro 1». ✅ 2026-12-11 il giro 2 scritto e provato in locale («Il giro 2, la costruzione»), verificato, applicato, pgTAP verdi e committato. Resta R-P26-2: ✅ 2026-12-11 analisi, via di Tid (Q-P26-4) costruzione e verifica; ✅ 2026-12-11 applicata, pgTAP verdi e committata. ✅ 2026-12-11 i due cambi del BE, verificati e committati |
| 8 | team BE/FE, poi sessione DB | **I ritiri**: la firma vecchia di `fn_invita_veste`, il ponte del JSON del token, l'`EXECUTE` dell'app su `fn_accendi_veste`; poi `activate-shop`, lo stub `shop/register/check-email/` e la chiusura dell'`INSERT` dell'app sulle vesti; i template email delle porte ritirate: ✅ 2026-12-09 `INVITO_SHOP` e `INVITO_SHOP_CROSS` ad `attivo = f` nel CSV, scritto e provato con la simulazione del mirror, nel giro di R-A-2 | §5.15.16, G; «Il giro DB di R-A-2, la costruzione»; archivio §5.3.6, §5.15.15 | ✅ 2026-12-10 il passaggio del BE, censito (§5.15.16, G, «Il BE è passato»); ✅ il via di Tid (Q-RT-2) e il ritiro lato BE; ✅ 2026-12-10 il lato DB, verificato e applicato nel giro 1 del punto 26; ✅ 2026-12-10 i ripieghi degli errori rigenerati dal BE, committati (Q-RT-1 ✅ 2026-12-09: `INVITO_PORTALE*` restano; §5.15.16, G) |
| 9 | sessione DB | La chiusura: la suite pgTAP intera una volta, i debiti residui in un brief nuovo, l'archiviazione in `work-done/`. ✅ 2026-12-12 la suite pgTAP verde (Tid) e l'archiviazione (sessione BE/FE, su richiesta di Tid). Preparata lo stesso giorno: la bozza [dei residui](../../work-in-progress/brief-db-accessi-area-clienti-residui.md) e i passi dell'archiviazione (§0, «La chiusura») | §0, «La chiusura» | — |

**Decise da Tid il 2026-12-10:** Q-P26-1 (a), Q-P26-2 e Q-P26-3 come proposto, il via al giro 1 (§5.15.16, F); Q-RT-2, il via ai ritiri (§5.15.16, G).
**Decise da Tid il 2026-12-11:** Q-A-EMAIL-1, il nome dell'azienda nelle email di accesso (§5.15.16, A); Q-P26-4, il via a R-P26-2 nella forma dell'analisi (§5.15.16, F).
**Decise da Tid il 2026-12-12:** Q-PROFILO-1 (a), le rotte senza area della sola veste `OPERATORE` (§5.15.16, A); D-RS-1 … D-RS-3 del brief dei residui, come proposto; `analisi-modello-area-clienti` resta aperta alla chiusura (§0, «La chiusura»).
**Decisioni aperte di Tid:** se coprire i
clienti della veste per azienda in «Altri accessi» (un progressivo in più, `dbops.fn_pgtap_crea_cliente` col quarto
parametro: archivio §5.13, «Il G6», in fondo). D-M6 aspetta il cantiere del negozio
([analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md) §7): non blocca la chiusura, resta un residuo.
**Decise da Tid il 2026-12-09:** Q-RA4-1 (a) (la prova della nascita fa scattare per nome solo i vincoli delle tabelle che scrive); Q-RF-2 (il bersaglio del soggetto: la riga a catalogo, poi il FE); Q-RF-3 (i totali
della lista tolgono solo i trattenuti); **Q-A2-a ok** (una sede sola: R-A-2 dà l'elenco delle nature ammesse oggi per
un ruolo, lo leggono trigger, verbo e resolver del BE, e la query del BE si ritira; §5.15.16, R-A-2); il ritiro dei
template `INVITO_SHOP` e `INVITO_SHOP_CROSS` (Q-RT-1).
**Decise da Tid il 2026-12-08 sera:** Q-RF-1 sì (il nucleo INVOKER, la porta DEFINER); Q-B6-2-a (a) (i verbi
chiedono alla check livello e azienda, lo stato resta alla madre sotto il lucchetto); Q-CH-1: l'8-bis, il punto 26 e
i ritiri **restano in questo brief e si fanno qui**, e la chiusura (passo 9) li aspetta. La proposta di farli uscire
è scartata.
**Domande al team BE/FE:** nessuna aperta. ✅ Risposte dal BE il 2026-12-09 (dettaglio nelle voci): **Q-A2-a**
(§5.15.16, R-A-2): **non** è la stessa regola, il resolver del BE è una seconda copia già divergente dalla guida; la
proposta vale, e decide la guida, non Tid. **Q-RT-1** (§5.15.16, G): `INVITO_SHOP` e `INVITO_SHOP_CROSS` non li compone
nessuno, `INVITO_PORTALE` e `INVITO_PORTALE_CROSS` sì. **Q-RA1-1** (R-A-1): sì, il BE passa `scadenza` dal
2026-12-09 (data e ora locali); la riga del CSV la aggiunge.
**Sviluppo collegato:** [brief-db-policy-test-di-ruolo-una-volta-per-istruzione](brief-db-policy-test-di-ruolo-una-volta-per-istruzione.md)
(aperto il 2026-12-09, costruito e applicato lo stesso giorno): il test di ruolo di tutte le
policy calcolato una volta per istruzione. È nato dall'`EXPLAIN` del cruscotto di questo brief (§«Il nucleo
INVOKER, la costruzione», «Prestazioni»): cura la rilettura di `attivita_fatturabili` a ogni gruppo. Non blocca
nessun passo di questo brief; l'`EXPLAIN` del cruscotto come app è rifatto il 2026-12-10 (§6-sexies di quel brief).
**Da committare:** dal 2026-12-12, l'archiviazione (questo brief spostato, i link riscritti, il brief dei residui, `analisi-modello-area-clienti`, le tre righe del debito RLS, `PROJECT_CONTEXT`); il passaggio dell'occhio sulle pagine nel copione (il copione e questo brief); la misura di R-P26-2 come app e la preparazione della chiusura (questo brief), e la bozza [brief-db-accessi-area-clienti-residui](../../work-in-progress/brief-db-accessi-area-clienti-residui.md). Committati il 2026-12-12, dopo `/verifica`, il BE/FE di R-PROFILO-1 e Q-PROFILO-1 (§5.15.16, A, «Il BE/FE di R-PROFILO-1» e «Q-PROFILO-1, la costruzione», «I file» di ognuno; dalla verifica anche `stores/ui.js`, `ui.spec.js`, `frontend-standards`). Committato il 2026-12-11, dopo `/verifica-db`, l'apply, i pgTAP verdi e la doc rigenerata, R-PROFILO-1 (§5.15.16, A, «R-PROFILO-1, la costruzione», «I file»). Committati il 2026-12-11, dopo `/verifica`, il nome dell'azienda nelle email (Q-A-EMAIL-1: service, repository, view, test, manuali, guida `gestione-mail`, catalogo BB e indice, il copione di collaudo, questo brief) e il form di login dalla porta (`porta_views`, `core/portaDellaPagina.js`, `core/api/porta.js`, `main.js`, le viste di login e di reset coi loro spec, il ritiro di `ChannelSelector`, il guard del router col profilo non letto, l'escape nelle email, la guida `architettura-multi-face-auth`, il catalogo BB FE). Committati il 2026-12-11, dopo `/verifica`, i due cambi BE di R-P26-2 (§5.15.16, F, «R-P26-2, il passaggio BE», «I file»). Committato il 2026-12-11, dopo `/verifica-db`, l'apply, i pgTAP verdi e la doc rigenerata, R-P26-2 (§5.15.16, F, «R-P26-2, la costruzione», «I file»). Committato il 2026-12-11, dopo `/verifica-db`, l'apply, i pgTAP verdi e la doc rigenerata, il giro 2 del punto 26 (§5.15.16, F, «Il giro 2, la costruzione», «I file»). Committato il 2026-12-10, dopo `/verifica`, il passaggio BE del punto 26 (§5.15.16, F, «Il passaggio BE del giro 1», «I file»). Committato il 2026-12-10, dopo `/verifica-db`, l'apply, i pgTAP verdi e la doc rigenerata, il giro 1 del punto 26 (§5.15.16, F, «Il giro 1, la costruzione», «I file»). Committato il 2026-12-10, dopo `/verifica`, il passaggio e i ritiri lato BE (§5.15.16, G): `test_operatore_altre_vesti_db`, i due stub cancellati con rotte e test (`portale/api`, `shop/api`), la proposta SQL cancellata, la guida `architettura-multi-face-auth`, il manuale `api_invito_portale_shop`, il catalogo BB e l'indice, `sviluppo-multi-face-da-completare`, il collaudo `accessi-clienti-invito-e-porta`, questo brief; dalla `/verifica` del 2026-12-10 anche i commenti di `shop/__init__`, `error_ui_overrides` e `portale/api/views`, e `PROJECT_CONTEXT`. Committato il 2026-12-10, dopo `/verifica`, il passaggio BE/FE di R-A-2 (§5.15.16, «Il passaggio BE/FE di R-A-2»). Committato il 2026-12-09, dopo `/verifica-db`, l'apply, i pgTAP verdi e la doc rigenerata, il giro DB di R-A-2: `20261208-82`, `-83`, `-84`; `80_data/sql/config/email_template.csv` (righe 6, 9 e 10); il pgTAP nuovo `anagrafiche/test-nature-ammesse-per-ruolo-v1` e i casi 50-52 di `anagrafiche/test-iscrizione-v1`; le pagine manuali `anagrafiche/manual/fn_nature_ammesse_per_ruolo` (nuova) e `trgfn_soggetti_ruoli_guard_natura_ammessa`; le guide `soggetti-e-ruoli-anagrafici` e `architettura-multi-face-auth`; questo brief. Committati il 2026-12-09 la risposta BE alle tre domande (`iscrizione_service` passa `scadenza`, il suo test DB, il manuale `api_iscrizione`, la guida `gestione-mail`) e il ritiro BE dei template shop (Q-RT-1: `invito_veste.py`, `shop/api/views_attivazione.py`, `test_invito_veste`, `test_template_invito_db` col test 3 rafforzato dalla `/verifica`, il manuale `api_invito_portale_shop`, il catalogo BB, le guide `gestione-mail` e `architettura-multi-face-auth`), con questo brief. Committato il 2026-12-09 il BE/FE del giro DB del 2026-12-09 (§5.15.16, «Il BE/FE del giro DB del 2026-12-09»: i locales, la policy e i ripieghi, `auth_helpers`, l'iscrizione, il repository delle domande, `genera_cf` e il suo repository, i test BE e DB, le due view Vue e i loro spec, `core/constants.js`, `core/bersagli.js` e lo spec, il cruscotto di competenza, il `SoggettoForm` e il suo spec, il BB `campi_db_sul_corpo` coi suoi test e le tre scritture che lo montano (da `/verifica`, V-1 e V-2), i tre manuali API, le guide `cruscotti-fatturazione` e `soggetti-e-ruoli-anagrafici`, i cataloghi BB e l'indice, `frontend-standards`, la cancellazione di `cf_validator_it.py`, questo brief). Del DB, niente del giro DB del 2026-12-09, committato il 2026-12-09 dopo la verifica, l'apply, i pgTAP verdi e la doc rigenerata (le tre chiavi i18n del FE, richiesta 5, sono nel commit del BE/FE: il push non aspetta più). Il giro: R-F-3 (la riga `SOGGETTO` del CSV, la testata del caricatore `20260822-55` che non la dice più speculativa, il caso 22 di `dbops/test-bersaglio-guard-attivo-v1`); R-A-1 (la riga 10 di `email_template.csv`); R-A-3 (il codice e il messaggio 1631); R-B6-2 (`20261208-61` … `-65`, le righe 13 e 14 di `azioni_riga.csv`, le note dei due codici, la pagina manuale di `vw_iscrizioni_azioni`); 8-bis (`20261208-66` … `-70`, i sei codici `E_CF_CALCOLO_*` e i messaggi 1632-1637, `script/test-codice-fiscale-calcolato-v1`, il caso 2 di `anagrafiche/test-soggetti-cf-coerente-v1`); R-A-4 (`20261208-71`, la regola nelle `linee-guida-trigger` §«Trigger differiti»); i casi 41-49 di `anagrafiche/test-iscrizione-v1`; le pagine manuali di `dbops.fn_pgtap_cf_libero`, `script.fn_valida_codice_fiscale`, `script.fn_get_ba_nuovo_emittente_sr_id` (dalla verifica); la riga di `script.fn_codice_fiscale_calcolato` nel registro di `dbops/test-character-n-v1`; le guide `architettura-multi-face-auth`, `soggetti-e-ruoli-anagrafici`, `gestione-mail`; questo brief. Il BE/FE di R-F-2 è committato il 2026-12-09 (repository, tipi, la vista Vue, i locales, i due test, le tre guide, il manuale API, questo brief); il nucleo INVOKER in `69cfaaac9`; la doc auto-generata del giro DB del 2026-12-09 nello stesso commit. ⚠️ (analisi critica, 2026-12-08 sera) R-F-2 e R-F-1 **non aspettano più**
l'apply né il commit: `20261208-18` è applicato su dbdev (`databasechangelog`, 2026-12-08), ed è committato con il
pgTAP, le pagine manuali, la doc auto-generata, questo brief e l'archivio in `09d427daf`, mergiato in `Tito-dev`
(PR #397). Quindi `-18` non si rinumera più, e il rosso di `rls/test-rls-viste-security-invoker` 2 è sul vivo: la
correzione di Q-RF-1 è un changeSet nuovo dopo `-18`. Lato BE/FE la parte A non è committata.

---

## 0. Il piano da percorrere

Il piano dei giri e dei lotti chiusi, tutto spuntato, è nell'archivio (com'era il 2026-12-03, il 2026-12-06 e il
2026-12-08).

- **R-F-2, il cruscotto dell'emissione, e R-F-1, la pagina di `fn_check_fattura_emettibile`** (§5.15.16)
  - [x] Analisi sul catalogo, la costruzione (`20261208-18`), il pgTAP, la prova sullo scratch, l'`EXPLAIN` come app,
    R-F-1 e la pagina della vista — 2026-12-08
  - [x] Q-RF-0 (a) (Tid): il conto di fatturazione letto dalla vista base, non ricalcolato; il gruppo fatturato su due
    conti su due righe; costruito e provato (10/10, il mutante rosso) — 2026-12-08
  - [x] Q-RF-1 (Tid): il nucleo INVOKER del soggetto da verificare (`rls/test-rls-viste-security-invoker` 2 rosso),
    sì — 2026-12-08
  - [x] Il nucleo e i numeri: `20261208-51` (il nucleo e la porta), `-52` (la vista); la prova coi vicini, il
    presidio RLS verde con l'estratto — 2026-12-09. Il testo qui sotto è della stesura del 2026-12-08:
    ⚠️ `/verifica-db` del 2026-12-08: `-19` è ormai del giro 2 delle righe del documento (il guard `pending`); le
    viste vogliono un altro numero da Tid. Lo stesso giorno `id` e `logicalFilePath` di `-18` allineati al nome del
    file (`…-conto-fatturazione-e-soggetto-da-verificare`), e la testata alla scelta Q-RF-0 (a).
    Il nucleo deve venire prima delle viste nell'ordine dei numeri: o il file di `-18` si rinumera dopo il nucleo, o
    nucleo e viste prendono due numeri nuovi (`prossimo_changeset.py`, alle 2026-12-08: libero dal `-33`).
    ⚠️ (2026-12-08 sera) `-18` è applicato e mergiato in `Tito-dev`: la prima strada è chiusa. Nucleo e viste
    prendono numeri nuovi dopo `-18`
  - [x] Prima della costruzione: il nucleo INVOKER vede ciò che vede il cancello, per le righe che l'operatore vede
    (le policy di `billing_account`, `soggetti_ruoli` e `soggetti` contro quelle della vista base), oppure un pgTAP come
    `zeroerp_app` con un operatore di perimetro ristretto; `anagrafiche/test-soggetto-da-verificare-v1` 3 verde o
    spiegato col runner — 2026-12-09: lo vede, escluso sul modello dai guard dell'azienda (§«Il nucleo INVOKER, la
    costruzione», «Il perimetro, sul modello»); «3» erano i tre rossi del runner owner, già dichiarati nel file, non il
    test 3
  - [x] Dopo l'apply: l'`EXPLAIN` come app rifatto (la misura del 2026-12-08 è della chiamata DEFINER; la sessione DB
    non ha le credenziali dell'app su dbdev) — 2026-12-09, team BE/FE, §«Prestazioni»
  - [x] `/verifica-db` in una sessione nuova: `-51`, `-52`, i due pgTAP e le pagine, nessun difetto; prova con
    l'estratto del lotto C delle righe davanti, stessi esiti — 2026-12-09
  - [x] Apply (Tid), pgTAP verdi, doc rigenerata, commit — 2026-12-09
  - [x] L'`EXPLAIN` del cruscotto come app (Tid; fatto dal team BE/FE) — 2026-12-09
  - [x] Il BE/FE: il secondo motivo a video, la chiave, i segni, i totali (Q-RF-3); le tre guide e il manuale
    API — 2026-12-09, verificato e committato
  - [x] Q-RF-2 e Q-RF-3 (Tid) — 2026-12-09
  - [x] R-F-3: la riga `SOGGETTO` in `config.tipi_entita`, scritta e provata sullo scratch (sessione DB) — 2026-12-09
  - [x] `/verifica-db` (sessione nuova) di tutto il giro DB del 2026-12-09 — 2026-12-09
  - [x] apply, pgTAP, doc rigenerata (Tid), commit del giro DB del 2026-12-09 — 2026-12-09
  - [x] Il bersaglio del soggetto nel FE, dopo l'apply di R-F-3 (team BE/FE) — 2026-12-09, committato
- **Le richieste nate dalla parte A** (§5.15.16)
  - [x] R-A-1, R-A-3, scritti e provati sullo scratch (sessione DB) — 2026-12-09
  - [x] R-A-2 e `scadenza` nel template (Q-RA1-1), scritti e provati sullo scratch (sessione DB): `20261208-82` …
    `-84`, il CSV, i pgTAP — 2026-12-09
  - [x] `/verifica-db` (sessione nuova) del giro di R-A-2: un difetto nel pgTAP, corretto — 2026-12-09
  - [x] apply, pgTAP, doc rigenerata (Tid), commit del giro di R-A-2 — 2026-12-09
  - [x] Il resolver e il lookup delle nature del BE leggono l'elenco dal BB di R-A-2 e ritirano le loro query; il
    rifiuto della domanda sul campo della natura (team BE/FE, dopo l'apply) — 2026-12-09, «Il passaggio BE/FE di R-A-2»
  - [x] `/verifica` (2026-12-09) e commit del passaggio BE/FE di R-A-2 — 2026-12-10
  - [x] R-A-4: riprodotto in un pgTAP (casi 43 e 44 di `test-iscrizione-v1`): domanda e conferma insieme reggono; il
    verbo fa scattare i controlli differiti di chi chiama (sessione DB) — 2026-12-09
  - [x] R-A-4: Q-RA4-1 (a) (Tid), la correzione `20261208-71`, scritta e provata (sessione DB) — 2026-12-09
  - [x] Il commit della parte A (team BE/FE) — `3b15ecd74`
  - [x] La prova a mano dalla porta vera, sulle API (team BE/FE) — 2026-12-11
  - [x] Q-A-EMAIL-1 (Tid), il nome dell'azienda nelle email: costruito — 2026-12-11
  - [x] Q-A-EMAIL-1 e il form di login dalla porta: `/verifica` — 2026-12-11
  - [x] Q-A-EMAIL-1 e il form di login dalla porta: commit — 2026-12-11
  - [x] R-PROFILO-1, la costruzione e le prove (sessione DB): `20261211-10`, il pgTAP, la pagina manuale, le tre
    guide — 2026-12-11
  - [x] R-PROFILO-1: `/verifica-db` in una sessione nuova, col confronto fra la veste e il suo tipo — 2026-12-11
  - [x] R-PROFILO-1: apply, pgTAP su dbdev, doc rigenerata e commit — 2026-12-11
  - [x] R-PROFILO-1, il BE/FE: le quattro voci di «R-PROFILO-1, la costruzione», e il cliente che entra dal browser
    — 2026-12-11
  - [x] Q-PROFILO-1 (Tid): (a) — 2026-12-12
  - [x] Q-PROFILO-1, la costruzione (team BE/FE) — 2026-12-12
  - [x] R-PROFILO-1 e Q-PROFILO-1, il BE/FE: `/verifica` in una sessione nuova e commit — 2026-12-12
  - [x] L'occhio sulle pagine dell'iscrizione (Tid): passato al copione
    [collaudo-in-app-accessi-clienti-invito-e-porta](../../work-in-progress/collaudo-in-app-accessi-clienti-invito-e-porta.md) §5-bis — 2026-12-12
- **R-B6-2**: quali domande della coda sono decidibili (§5.15.18)
  - [x] La check, chiamata anche dai due verbi, la vista e il registro, scritti e provati (sessione DB) — 2026-12-09
  - [x] Il BE/FE legge la vista e spegne i gesti — 2026-12-09, committato
- **8-bis**: il calcolo del codice fiscale (§5.15.17)
  - [x] Il DB, coi pgTAP, scritto e provato sullo scratch (sessione DB) — 2026-12-09
  - [x] Il BE chiama `fn_codice_fiscale_calcolato` e ritira `genera_cf_it` (il modulo `cf_validator_it.py` cancellato, ok di Tid) — 2026-12-09, committato
- **Il punto 26**: il verbo del reset della password (§5.15.16)
  - [x] L'analisi BE: chi scrive il token oltre al reset — 2026-12-10
  - [x] Q-P26-1 (Tid): (a) — 2026-12-10
  - [x] Il disegno del giro DB, con il censimento dei lettori del token — 2026-12-10
  - [x] Q-P26-2 e Q-P26-3, come proposto, e il via al giro 1 (Tid) — 2026-12-10
  - [x] Giro 1: i verbi, la lettura dell'invito pendente per `fn_stato_veste`, i ritiri di G, scritti e provati in
    locale (sessione DB): `20261210-01` … `-19` — 2026-12-10
  - [x] `/verifica-db` del giro 1 (sessione nuova): il test dell'ordine dei lucchetti, che mancava — 2026-12-10
  - [x] Apply, pgTAP verdi, doc rigenerata del giro 1 (Tid) — 2026-12-10
  - [x] Commit del giro 1 — 2026-12-10
  - [x] L'`EXPLAIN` di `anagrafiche.vw_accessi_altri` come app (team BE/FE, richiesta 5) — 2026-12-10
  - [x] Il BE chiama i verbi e ritira le scritture di `TokenRepository` (team BE/FE) — 2026-12-10
  - [x] `/verifica` del passaggio BE (sessione nuova) — 2026-12-10
  - [x] Commit del passaggio BE — 2026-12-10
  - [x] Giro 2, scritto e provato in locale (sessione DB): l'app perde ogni privilegio su `config.token_monouso`,
    esce la riga 93, due funzioni riservate ai verbi: `20261210-56`, `-58`, `-59`, `-60` — 2026-12-11
  - [x] R-P26-1, nel giro 2: `20261210-57` — 2026-12-11
  - [x] `/verifica-db` del giro 2 (sessione nuova) — 2026-12-11
  - [x] Apply, `ci_apply`, pgTAP su dbdev, doc rigenerata del giro 2 (Tid) — 2026-12-11
  - [x] Commit del giro 2 — 2026-12-11
  - [x] R-P26-2, l'analisi e le misure sullo scratch (sessione DB) — 2026-12-11
  - [x] Q-P26-4 (Tid): il via a R-P26-2 — 2026-12-11
  - [x] R-P26-2, la costruzione e le prove sullo scratch (sessione DB) — 2026-12-11
  - [x] R-P26-2: `/verifica-db` in una sessione nuova — 2026-12-11
  - [x] R-P26-2: apply, pgTAP, doc rigenerata e commit — 2026-12-11
  - [x] R-P26-2: la misura della lista come `zeroerp_app` su dbdev (sessione DB): nessun difetto, «R-P26-2, la
    misura come app» — 2026-12-12
  - [x] R-P26-2, il BE: la capability dell'eliminazione sulla sola pagina, e il filtro sulla veste da `vesti_elenco`
    (team BE/FE) — 2026-12-11
  - [x] R-P26-2, il BE: `/verifica` — 2026-12-11
  - [x] R-P26-2, il BE: commit — 2026-12-11
- **I ritiri dopo il passaggio del BE** (§5.15.16, G; archivio §5.3.6)
  - [x] I template `INVITO_SHOP` e `INVITO_SHOP_CROSS` ad `attivo = f` (Q-RT-1), nel giro di R-A-2 — 2026-12-09
  - [x] Il passaggio del BE sui tre oggetti, censito coi test — 2026-12-10
  - [x] Q-RT-2, il via di Tid — 2026-12-10
  - [x] `activate-shop`, `check-email` e la proposta SQL dell'invito shop, cancellati (team BE/FE) — 2026-12-10
  - [x] La firma vecchia di `fn_invita_veste`, il ponte del JSON del token, l'`EXECUTE` su `fn_accendi_veste`,
    l'`INSERT` dell'app sulle vesti, `E_SHOP_NON_DISPONIBILE` dal CSV, scritti e provati in locale nel giro 1
    del punto 26 (sessione DB) — 2026-12-10
  - [x] I ripieghi degli errori rigenerati senza `E_SHOP_NON_DISPONIBILE` (team BE/FE) — 2026-12-10
- **La seconda analisi critica** (2026-12-08 sera; §5.15.16, «La seconda analisi critica»)
  - [x] `-18` trovato applicato e mergiato; testata e piano allineati; Q-B6-2-a, Q-A2-a, Q-RT-1, Q-RA1-1 scritte con
    le proposte — 2026-12-08
  - [x] Q-B6-2-a (Tid): (a) — 2026-12-08
  - [x] Q-A2-a e Q-RT-1, Q-RA1-1 (team BE/FE) — 2026-12-09, risposte; il BE passa `scadenza`
- **La chiusura**
  - [x] Q-CH-1 (Tid): l'8-bis, il punto 26 e i ritiri restano qui, e la chiusura li aspetta — 2026-12-08
  - [x] I debiti residui in un brief nuovo, in bozza:
    [brief-db-accessi-area-clienti-residui](../../work-in-progress/brief-db-accessi-area-clienti-residui.md) (i builder del soggetto estero,
    «Altri accessi» sui clienti di due aziende, la categoria per riga nelle altre due liste, il bersaglio di due
    codici; D-RS-1 … D-RS-3 decise da Tid il 2026-12-12, come proposto). Si rilegge alla chiusura — 2026-12-12
  - [x] La suite pgTAP intera (Tid) — 2026-12-12, verde
  - [x] L'archiviazione, coi passi preparati il 2026-12-12 — fatta il 2026-12-12 (i link per percorso riscritti in 18 documenti, non solo quelli censiti: anche `collaudo-in-app-accessi-clienti-invito-e-porta`, `brief-db-revisione-pagamenti`, la `-storia` di `brief-db-revisione-anagrafiche`):
    - il brief in `work-done/2026/`, e la bozza dei residui diventa «aperto, non iniziato»;
    - i link per percorso da riscrivere, censiti il 2026-12-12 (`grep` su `brief-db-accessi-area-clienti.md`):
      `PROJECT_CONTEXT` (2), `mappa-concentrica`, `mappa-concentrica-changelog` (2), `analisi-modello-area-clienti`
      (3), `sviluppo-multi-face-da-completare` (4), i due collaudi degli accessi (2 e 1), l'archivio `-storia`, e sette
      brief di `work-done/2026/` (`brief-be-accessi-credenziale-e-vesti`, `brief-db-be-fe-permessi-sotto-oggetti`,
      `brief-db-immutabilita-parla-per-prima-storia`, `brief-db-policy-test-di-ruolo-una-volta-per-istruzione`,
      `brief-db-porte-aperte-dalla-sola-guc`, `brief-db-revisione-anagrafiche` e la sua `-storia`,
      `brief-db-spegnimento-del-soggetto`). I commenti nel codice citano il **nome** del brief, non il percorso: non
      cambiano;
    - `analisi-modello-area-clienti` **resta aperta** (Tid, 2026-12-12) per D-M6 e per la riscrittura della guida
      multi-face: alla chiusura si aggiornano solo i suoi link e la sua testata;
    - le righe del debito RLS a 6 in `mappa-concentrica`, `qualita-db-indicatori` e
      `migliorie-generali-da-test-valutazione` (§5.15.16, F, «Il giro 2, la costruzione»: il seed ne ha cinque) si
      riscrivono nello stesso giro;
    - la voce del cantiere si toglie da `PROJECT_CONTEXT`, e il residuo nuovo entra in «Aperto — Media priorità» e nel
      registro dei residui

> **Chi scrive:** sessione DB (`dev/db-tid`), 2026-11-25; riorganizzato il 2026-12-03, il 2026-12-06 e il 2026-12-08 (il lavoro chiuso nell'archivio); analisi critica di ciò che resta il 2026-12-08, la seconda la sera dello stesso giorno. **A chi:** Tid; il team BE/FE
> per le richieste dei giri.
> **Origine:** T9 di [brief-db-revisione-anagrafiche](brief-db-revisione-anagrafiche.md) §17.1 e R-4 di
> [brief-be-accessi-credenziale-e-vesti](brief-be-accessi-credenziale-e-vesti.md); il modello dei
> giri sta in [analisi-modello-area-clienti](../../work-in-progress/analisi-modello-area-clienti.md). Un brief solo per decisione di Tid
> (2026-11-25).
> **Brief vicini verificati:** i tre dell'origine, che rimandano qui per il lavoro DB;
> [sviluppo-multi-face-da-completare](../../work-in-progress/sviluppo-multi-face-da-completare.md) §3.6 (la registrazione da sé: il giro
> dell'iscrizione la costruisce qui); [sviluppo-portale-shop](sviluppo-portale-shop.md) §1.4 e §3.2 (superati
> dall'analisi, si marcano al giro dell'iscrizione);
> [brief-db-be-fe-permessi-sotto-oggetti](brief-db-be-fe-permessi-sotto-oggetti.md) (verificato il 2026-12-03: il
> permesso dell'operatore sul sotto-oggetto; le vesti dei portali le dichiara «altro tema»; si rilegge se D-VA-1
> tocca il guard di gestione della veste);
> [brief-db-policy-test-di-ruolo-una-volta-per-istruzione](brief-db-policy-test-di-ruolo-una-volta-per-istruzione.md)
> (aperto il 2026-12-09 da qui: la forma del cancello della veste in tutte le policy, comprese quelle della veste
> `CLIENTE`; nessun oggetto di questo brief cambia di significato).
> **Guide verificate:** quelle di R-PROFILO-1 al §5.15.16, A, «R-PROFILO-1, la costruzione»; quelle del giro di R-A-2 al §5.15.16, «Il giro DB di R-A-2, la costruzione»; quelle del giro DB del 2026-12-09 al §5.15.16, «Il giro DB del 2026-12-09, la costruzione»; quelle di R-F-2 al §5.15.16 («R-F-2 e R-F-1, la costruzione»; a video: `cruscotti-fatturazione`, `fatturazione`, `soggetti-e-ruoli-anagrafici`, coerenti dopo l'aggiornamento, «R-F-2 a video, il BE/FE»); quelle dell'8-bis al §5.15.17. Nell'archivio: l'iscrizione (§5.6.5), L7 (§5.15.12), L8 (§5.15.14), L9 (§5.15.15), le liste (§5.15.18), i giri chiusi
> (§3.3), D-VA-1 (§5.9), il giro «la veste cliente per azienda» (§5.10.4, §5.12, §5.13), il giro delle porte (§5.14.3,
> §5.14.5) e i lotti L1 … L6 (§5.15.2-§5.15.11), ciascuno con le guide trovate dalla sua `/verifica-db`.

---

## 5. I giri aperti

§1-§5.15.15, le parti chiuse del §5.15.16, il §5.15.18 tranne R-B6-2 e il §5.15.19 sono nell'[archivio](brief-db-accessi-area-clienti-storia.md) con la stessa numerazione: i rimandi a quei paragrafi, qui sotto, vanno lì.

### 5.15 La costruzione dell'iscrizione — ciò che resta

#### 5.15.16 La richiesta al team BE/FE, consolidata (2026-12-07) — ciò che resta aperto

Le parti chiuse (l'introduzione, B, C, le analisi di C11-C13 e B6-B10, D, E, i punti 21-25 e il censimento F) sono nell'archivio, nello stesso paragrafo. **Chi va per primo:** il DB, voce per voce come scritto sotto.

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
[api_iscrizione](../../../backend/anagrafiche/manual/api_iscrizione.md), throttle in `api_throttling`, guida §8.2.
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
- ✅ **Da provare a mano dalla porta vera:** la pagina da un host che è una porta accesa, l'email (dopo
  R-A-1), il link, la conferma.
  - ✅ **Fatta il 2026-12-11** sulle API vere, dall'ingresso Nginx di sviluppo (via di Tid), con la porta
    `https://backend-dev.tail4644ef.ts.net/ProvaX` e l'utility `BASE` aperte su `DEVA` da `dev.smoke`. Esiti: base
    `/ProvaX/`; il modulo con un'utility e cinque nature; CF sbagliato → `E_CF_NON_VALIDO` sul campo; domanda → la
    frase di sempre e l'email col link della porta; password debole → `E_ISCRIZIONE_PASSWORD_NON_VALIDA`, e il link
    resta buono; conferma → `CONFERMATA`, soggetto `SGT-0462693` da verificare; riuso del link → `E_TOKEN`; ingresso
    da `/api/v1/portale/token/` → veste `CLIENTE`. Alla fine porta spenta (id 1627) e utility richiusa; il cliente
    di prova resta. ➡️ L'occhio di Tid sulle pagine è passato il 2026-12-12 nel copione
    `collaudo-in-app-accessi-clienti-invito-e-porta` §5-bis (si riaccende la porta e si riapre l'utility da
    *Emittenti fiscali*).
  - ✅ **Q-A-EMAIL-1** (Tid, 2026-12-11): la variabile `azienda` è la ragione sociale dell'azienda della porta
    nell'iscrizione, nell'invito del cliente e nelle due email del reset; resta il nome del prodotto per l'operatore e
    il fornitore. BB `nome_azienda_nelle_email` (`invito_veste`), `PorteRepository.nome_azienda`. La conferma del
    reset legge la porta prima di consumare il link. Guide: `gestione-mail` aggiornata; `architettura-multi-face-auth`,
    `risorse-umane-e-accessi`, `architettura-permessi-e-autorizzazioni`, `emittenti-fiscali` coerenti. 143 test verdi
    sui moduli toccati. Verificato (`/verifica`) e committato il 2026-12-11: un nome non letto ora è una mail non
    partita, non un errore dopo l'emissione del token; il percorso di pagina sbagliato è dichiarato 500, com'è.
    ✅ Deciso da Tid lo stesso giorno: nel corpo HTML ogni variabile passa dall'escape (`render_html`), `corpo_custom`
    di `NOTIFICA_GENERICA` compresa; oggetto e corpo testo restano com'erano.
  - ✅ **Il form di login segue la porta** (Tid, 2026-12-11; alla prova dell'iscrizione il form chiamava la porta
    dell'amministrazione, `E_VESTE_NON_ATTIVA`). `GET /core/porta/` dice anche se la pagina è di una porta (`porta`), e
    il form ne ricava il canale (`canaleDellaPagina`): email e portale da una porta, nome utente e amministrazione
    senza. Su una porta solo host, che è anche la pagina dell'operatore, il link «Accesso operatori» passa all'altro
    accesso. L'etichetta del reset segue la stessa regola. Guide: `architettura-multi-face-auth` §7.3 aggiornata;
    `emittenti-fiscali`, `risorse-umane-e-accessi` coerenti. Test verdi sui moduli toccati. Verificato (`/verifica`) e committato il 2026-12-11.
  - 🔴 **Provato dalla porta vera il 2026-12-11, nel browser** (cliente `SGT-0462693`, porta 1627 riaccesa e poi
    rispenta): il reset della password dalla pagina della porta funziona fino in fondo (etichetta «email», link sotto
    `/ProvaX/`, password nuova); il login dal form chiama `/api/v1/portale/token/` e prende il token (200). Poi
    `GET /api/v1/core/me/` risponde **400** `E_ADMIN_VALIDAZIONE` («Nessuna identita OPERATORE per auth_user_id=…») e
    il cliente resta sul login con «Accesso non autorizzato». La prova del mattino sulle API si era fermata al token.
  - 🔴 **R-PROFILO-1, richiesta alla sessione DB (2026-12-11): il profilo è della veste della sessione.**
    `script.fn_get_user_profile(p_auth_user_id)` parte dalla veste `OPERATORE` della credenziale
    (`fn_veste_di_riferimento(…, 'OPERATORE')`) e pretende la risorsa umana. Due effetti:
    1. chi ha **solo** vesti `CLIENTE` o `FORNITORE_PORTALE` è rifiutato, e non entra;
    2. chi è operatore **e** cliente, entrato dal portale, riceve `ruolo_applicativo = CLIENTE` ma `soggetto`,
       `risorse_umane` ed `emittente` dell'operatore: il nome a video non è quello del soggetto per cui è entrato. Se
       poi la sua veste di operatore è spenta, non entra nemmeno come cliente (`E_UTENTE_DISABILITATO`). Letto nel
       codice, non provato.
    - **Che cosa serve al BE/FE:** il profilo della veste della sessione, quella del token (`identita_id`), con le
      stesse chiavi di oggi. Per una veste del portale: `soggetto` dal suo `soggetto_ruolo_id`, `risorse_umane` ed
      `emittente` a `NULL`; il resto invariato. Per l'operatore non cambia niente. Una veste non utilizzabile resta
      `E_UTENTE_DISABILITATO`.
    - **La forma la sceglie il DB** (la veste come parametro, o letta dal contesto della sessione). ⚠️ Se cambia la
      firma, il chiamante è uno, `CoreRepository.get_user_profile` (`backend/apps/core/db/core_repository.py`), e il
      dato ce l'ha già `UserProfileView` nel claim del token: passa prima il DB con la firma vecchia ancora viva, poi
      il BE.
    - **Provato in sola lettura col contesto della veste CLIENTE:** `fn_is_super_admin` (falso),
      `fn_get_user_permissions_map`, `fn_get_user_actions_map`, `fn_get_user_object_permissions_map`,
      `fn_get_deve_cambiare_password` e `fn_get_soggetto_dati_by_ruolo` rispondono. Si ferma solo la funzione che li
      compone. ⚠️ La prova è col ruolo del backend di sviluppo: va rifatta come `zeroerp_app`, sotto RLS.
    - **pgTAP:** `test-fn-get-user-profile-guc-aware.sql`, caso 4, oggi **pretende** il rifiuto di un cliente puro: va
      rovesciato, e il caso 1 va esteso al `soggetto`.
    - **Documenti:** il commento della funzione, `docs/it/backend/core/manual/api_user_profile.md` (lo aggiorna il BE).
  - ✅ **R-PROFILO-1, la costruzione** (sessione DB, 2026-12-11; applicata e committata lo stesso giorno).
    - **La forma.** La veste si legge dal contesto della sessione, non da un parametro: `app.current_identita_id` il
      backend l'ha già validata con `script.fn_veste_della_sessione` quando la scrive, e dal contesto leggono già i
      permessi dello stesso profilo. Un parametro sarebbe una seconda fonte che può dissentire. **La firma non
      cambia**: `CoreRepository.get_user_profile` resta com'è, e non c'è un ordine fra DB e BE.
    - **La regola.** Sessione della credenziale chiesta: la sua veste. Nessuna identità di sessione, o sessione di un
      altro operatore: la veste `OPERATORE` di riferimento, come prima. Sessione di portale senza la sua identità, o
      che chiede un'altra credenziale: rifiutata (`E_ADMIN_VALIDAZIONE`), senza ripiegare sull'operatore. Veste in
      sessione e `app.ruolo_applicativo` che non concordano: rifiutata (dalla verifica, qui sotto).
    - **Il payload.** Le stesse dieci chiavi. `ruolo_applicativo` e `soggetto` vengono dalla stessa riga (il primo
      veniva dalla GUC); `risorse_umane` ed `emittente` sono `null` fuori dalla veste `OPERATORE`.
    - **I due effetti della richiesta** sono chiusi tutti e due: chi è solo cliente o fornitore entra; chi è anche
      operatore riceve dal portale il soggetto del cliente, ed entra anche con la veste di operatore spenta.
    - **Garanzie ritirate.** «`risorse_umane` non è mai `null`» e «il profilo c'è solo per chi ha una veste di
      operatore». Lettori lato DB: nessuno, la funzione non ha chiamanti nel database. Lato BE/FE: voce 1 qui sotto.
    - **Le prove** (2026-12-11). pgTAP `script/test-fn-get-user-profile-guc-aware` riscritto, 16 casi (20 dopo la verifica): verdi con
      l'estratto sullo scratch, anche con la RLS forzata sulle vesti; senza l'estratto il file è rosso. I cinque
      pgTAP vicini (`test-fn-get-soggetto-dati-and-user-profile`, `test-veste-operatore-spenta-v1`,
      `test-fn-veste-utilizzabile-v1`, `test-credenziale-login-v1`, `test-emittente-denominazione-da-soggetto-v1`)
      verdi prima e dopo. Su dbdev, come `zeroerp_app` e in transazione annullata: il profilo di ogni operatore
      persona è identico a quello di prima, e ogni veste di portale utilizzabile legge il suo. Dalla sessione
      cliente rispondono anche le altre letture di `/core/me/` (la veste del token, gli obblighi, l'emittente di
      permesso): il DB non ha altro da fare su quella rotta.
    - **Guide verificate** (`guide_coinvolte.py`): `architettura-multi-face-auth`, guida indietro (il profilo della
      veste non c'era), aggiornata al §7.3; `contratto-guc-app`, guida indietro: diceva in quattro punti che
      `fn_current_identita_context` rende tre `NULL` se ne manca uno, mentre corpo e pgTAP dicono campo per campo;
      corretta, e con lei la stessa frase in `architettura-multi-face-auth` §6.2 e in
      `architettura-permessi-e-autorizzazioni`. `risorse-umane-e-accessi`, `processi-pgagent-funzionali`, le note
      `_sincronizzazione-accesso` e `_ultimo-super-admin`: coerenti.
    - **I file.** `20_code/script/20261211-10-update-fn-get-user-profile-veste-della-sessione`; il pgTAP; le pagine
      manuali `script/manual/fn_get_user_profile` e `fn_current_identita_context`; le tre guide; questo brief;
      `PROJECT_CONTEXT`; la scheda auto-generata di `fn_get_user_profile`.
    - ✅ **La verifica di R-PROFILO-1** (`/verifica-db`, 2026-12-11). Un difetto nel corpo, corretto nello stesso
      changeSet, prima dell'apply:
      - **La veste della sessione senza il suo tipo.** `fn_is_super_admin` e le tre mappe dei permessi leggono
        `app.ruolo_applicativo`, non la veste. Con una veste `CLIENTE` in `app.current_identita_id` e il tipo assente, o
        `OPERATORE`, il profilo diceva `CLIENTE` con `is_super_admin` vero, aree `TUTTO` e tutte le azioni; senza
        nemmeno l'utente ripiegava sull'operatore. Ora la sessione è rifiutata (`E_ADMIN_VALIDAZIONE`). Il middleware
        scrive le GUC insieme, quindi le richieste del backend non cambiano.
      - **Il caso 4 del pgTAP era verde a vuoto:** l'operatore della fixture non aveva nessun potere da perdere. Ora è
        `SUPER_ADMIN`, e un gemello prova che dalla sessione di operatore i poteri ci sono. Casi da 16 a 20.
      - **Le prove:** 20 su 20 da owner con l'estratto, con la RLS forzata sulle vesti, e come `zeroerp_app` su
        scratch e dbdev (corpo in `pg_temp`, transazione annullata); senza il confronto i casi 9-11 sono rossi. I pgTAP
        vicini e `test-fn-current-identita-context` verdi prima e dopo.
      - **Guide:** `contratto-guc-app` §4.2 e la pagina manuale aggiornate col confronto. Non erano nell'elenco
        `emittenti-fiscali` e `soggetti-e-ruoli-anagrafici`: coerenti.
    - **Richiesta al team BE/FE** (✅ 2026-12-11, tutte e quattro: «Il BE/FE di R-PROFILO-1», qui sotto):
      1. Censite i lettori del profilo che contano su `risorse_umane` valorizzato, o sul fatto che chi ha un profilo
         sia un operatore.
      2. `UserProfileView` (`backend/apps/core/api/me_view.py`): nello schema `risorse_umane` ammette `null`, come
         `emittente`; l'aiuto di `ruolo_applicativo` dice ancora «GUC-first».
      3. `docs/it/backend/core/manual/api_user_profile.md`, e il copione
         `collaudo-in-app-accessi-clienti-invito-e-porta` (§4.1 e §6, dove il profilo rifiuta il cliente); la stessa
         frase in `sviluppo-multi-face-da-completare`, voce «Il cliente entra dal form di login».
      4. La prova nel browser: il cliente `SGT-0462693` entra dalla porta e legge il suo nome in testata.
  - ✅ **Il BE/FE di R-PROFILO-1** (2026-12-11; verificato e committato il 2026-12-12).
    - **1. Il censimento.** Nessuno, nel FE e nel BE, legge `risorse_umane` dal profilo. Contavano su «chi ha un
      profilo è un operatore»:
      - il **nome** e le **iniziali** in testata (`stores/auth.js`, `AppTopbar`): leggevano solo nome e cognome, e un
        cliente società non li ha. Ora vengono da un posto solo, `nominativo`: per l'operatore la persona prima della
        ragione sociale, per le altre vesti il contrario;
      - la **ricerca universale** (lente, voce del menu, Ctrl+K): è uno strumento dell'operatore, e per un cliente si
        apriva e falliva. Ora c'è solo per la veste `OPERATORE`. La regola sta in una sede, `ui.ricercaDisponibile`
        (`stores/ui.js`): la leggono la lente e la voce del menu, e `openSearchDrawer` la rispetta, così il Ctrl+K e
        ogni ingresso futuro (dalla `/verifica` del 2026-12-12: era scritta in tre punti, senza test).
    - **2. Lo schema** di `UserProfileView`: `risorse_umane` ammette `null`, gli aiuti parlano della veste della
      sessione. Nessuna logica cambiata.
    - **3. I documenti:** il manuale `api_user_profile`, il copione di collaudo, `sviluppo-multi-face-da-completare`.
      Nel manuale corretto anche l'emittente: diceva ancora il ripiego sul gestore globale, ritirato il 2026-11-25.
    - **4. Nel browser**, dalla porta vera: reset della password, login dal form, `/ProvaX/portale`, iniziali e scheda
      col nome del cliente, pagina del profilo, ricaricamento, indirizzo di una pagina dell'operatore (riporta al
      portale), uscita. La porta 1627 è di nuovo spenta. La password del cliente di prova è cambiata: per rientrare
      serve un reset.
    - **Trovato dalla prova e corretto:** menu, linguetta e briciole del portale mostravano la chiave grezza
      (`nav.portale`). Mancavano le voci di `portale` e `shop` nei due locales. Presidio su tutte le rotte:
      `router/etichetteRotte.spec.js`. Le etichette nuove non sono state riviste a video: il freno dei reset ha fermato
      il secondo giro.
    - **Le prove:** `test_me_veste_cliente_db` (nuovo: chi è solo cliente; la stessa credenziale operatore e cliente,
      due sessioni e due profili), `test_me_view`, `auth.spec.js` (casi 14 e 14-bis), gli spec del router, `ui.spec.js` (la
      ricerca per veste: rosso se `openSearchDrawer` non rispetta la regola). Lente e voce nascoste sono provate a video.
    - **Guide verificate:** `architettura-multi-face-auth` (§7.3) e `contratto-guc-app` (§4.2), coerenti: dicono già il
      profilo della veste. `risorse-umane-e-accessi`, `emittenti-fiscali`, `architettura-permessi-e-autorizzazioni`,
      `soggetti-e-ruoli-anagrafici`: lette solo dove nominano il profilo, coerenti. `api.md`, tabella delle classi
      base: nomina ancora `CLIENTE_PORTALE` e `SHOP_CUSTOMER`, ritirati; non corretta, va con Q-PROFILO-1.
    - **I file:** `core/api/me_view.py`, `core/tests/db/test_me_veste_cliente_db.py`; `stores/auth.js` e il suo spec,
      `AppTopbar.vue`, `AppLayout.vue`, `stores/ui.js` e il suo spec (nuovo), i due locales,
      `router/etichetteRotte.spec.js`; i tre documenti; dalla `/verifica`, il catalogo BB backend
      (`super_admin_di_prova`) e `frontend-standards` (lente e Ctrl+K solo per l'operatore); questo brief;
      `PROJECT_CONTEXT`.
    - ✅ **Q-PROFILO-1 (Tid): che cosa può leggere un cliente dalle rotte senza area?** Decisa (a) il 2026-12-12,
      costruita lo stesso giorno: «Q-PROFILO-1, la costruzione», qui sotto. Le rotte con
      `skip_area_check = True` (`ZeroERPPermission`) sono aperte a **ogni** veste autenticata. Quando solo l'operatore
      aveva un token era la stessa cosa; col cliente che entra non più. Il registro
      `test_skip_area_check_registro` guarda solo le scritture. Provato il 2026-12-11 con una veste `CLIENTE`, come
      `zeroerp_app`, in transazione annullata. Il cliente riceve 200 con dati da:
      - `anagrafiche/risorse-umane/lookup/`: i dipendenti, con qualifica e reparto;
      - `core/parameters/settings/`: i parametri coi loro valori;
      - `core/search/<id>/detail/`: la scheda di fornitori, banche e PSP, se ne conosce l'identificativo;
      - `core/lookup/conti-contabili/`, `catalogo/articoli/lookup/`, `core/lookup/codici/`.

      Vuoti per lui, li ferma il DB: la ricerca universale, i lookup di soggetti-ruoli, billing account e istanze
      utility, il registro delle email. Non è un elenco completo: sono le rotte provate.
      - **(a), raccomandata:** lo skip vale per la sola veste `OPERATORE`; le rotte su sé stessi (profilo, password,
        sessioni, secondo fattore, uscita, cambio di veste) dichiarano in modo esplicito di valere per ogni veste, e un
        registro le elenca. Una rotta nuova nasce chiusa al cliente.
      - **(b):** si chiudono una a una le rotte trovate. Meno lavoro, ma una rotta nuova nasce aperta.

      È un cambio della catena dei permessi, quindi decide Tid.
  - ✅ **Q-PROFILO-1, la costruzione** (2026-12-12, team BE/FE; verificata e committata lo stesso giorno).
    - **La regola.** In `ZeroERPPermission._valuta_porta` lo skip d'area consente alla sola veste `OPERATORE`, o
      alla view che dichiara `ogni_veste = True`. Il confronto è con `is True`: un attributo che non è il booleano non
      apre niente, e un `MagicMock` (i test) nemmeno. Le altre vesti escono con 403 e `MotivoDiniego.VESTE_NON_AMMESSA`,
      col suo log di sicurezza. Senza veste in sessione (ruolo `None`) si nega.
    - **Le rotte per ogni veste** (12, registro 4 `_OGNI_VESTE` di `test_skip_area_check_registro`): il profilo, la
      password, l'uscita, le vesti della sessione, le cinque del secondo fattore, le tre delle sessioni. Sono le
      rotte che il FE chiama in una sessione cliente. Il registro è a cricchetto, e `ogni_veste` senza lo skip attivo
      è rosso (sarebbe muto). Restano chiuse al cliente, fra le altre, l'emittente attivo (il FE lo chiama solo per
      chi può scegliere), le preferenze di lista e di dashboard, gli override personali dei parametri: il portale
      oggi non ha pagine che le usino, e la prima che servirà si aprirà con la sua riga nel registro.
    - **Fuori dalla catena:** `ai/status/` usa `IsAuthenticated`, non `ZeroERPPermission`. Al cliente dice
      `utilizzabile: false`, e anche se l'assistente è acceso, il fornitore e quanti strumenti ha. Non è un dato
      dell'azienda; lasciata com'è, si segnala.
    - **Le prove.** `test_permissions` (11 con la veste dichiarata, 11-bis nuovo: cliente e veste assente negati,
      `ogni_veste` non booleano negato, `True` ammesso); `test_permissions_decisione_skip_area` (6 nuovo, le view
      vere col resolver finto); `test_me_veste_cliente_db` (3 nuovo, col Bearer vero di un cliente: 403 su
      dipendenti, parametri, piano dei conti e articoli; 200 su profilo, sessioni, secondo fattore). Il 3 è rosso con
      la catena di prima e verde con la nuova. Verdi anche i test di `core`, `ui`, `pagamenti`, `catalogo`,
      `anagrafiche`, compresi quelli sul DB vero (3942, uno saltato), e i 98 moduli di test che toccano la catena;
      mypy pulito. Su backend-dev, dopo il ricaricamento di gunicorn, l'operatore apre le stesse rotte. L'utente
      della prova è super admin, quindi passa dal bypass e il ramo nuovo lì non si vede.
    - **Guide verificate** (`guide_coinvolte.py` su `permissions.py`): `architettura-permessi-e-autorizzazioni` §6.2 e
      `architettura-multi-face-auth` §7.1, guida indietro (non dicevano che il token del cliente arriva alle rotte di
      dominio), aggiornate. Le altre dell'elenco nominano `vendite.ddt` o le funzioni dei livelli, che la modifica non
      tocca: coerenti. `api.md` (l'attributo `skip_area_check`, e i nomi `CLIENTE_PORTALE` e `SHOP_CUSTOMER` delle
      classi base, già ritirati) e il catalogo BB (`ZeroERPPermission`) aggiornati; indice BB invariato.
    - **I file:** `core/api/permissions.py`; `ogni_veste` in `me_view`, `change_password_view`, `logout_view`,
      `scelta_veste_views`, `secondo_fattore_views`, `sessioni_view`; i test `test_skip_area_check_registro`,
      `api/test_permissions`, `api/test_permissions_decisione_skip_area`, `db/test_me_veste_cliente_db`; `api.md`, il
      catalogo BB, le due guide, il copione di collaudo (§4.3-bis), questo brief, `PROJECT_CONTEXT`. Dopo la `/verifica` (2026-12-12): i manuali API `zeroerp_permission` (la
      regola, l'attributo, il log; tolto anche il passo `is_superuser`, ritirato il 2026-11-24), `api_user_profile`,
      `api_logout`, `api_secondo_fattore`, `api_multi_veste_token`, `api_sessioni_attive`, `api_token_cambio_password`
      (le rotte per ogni veste), `api_ai_status` (fuori dalla catena). ⚠️ Il catalogo BB
      porta anche una modifica di un'altra sessione (la riga di `super_admin_di_prova`).
  - ✅ **Difetto FE trovato nella stessa prova, corretto il 2026-12-11** (ok Tid): con la sessione viva e `/core/me/` che fallisce, il
    guard va al login senza un motivo, il login ritrova la sessione dal cookie e rimanda alla home, e il giro
    ricomincia finché il freno risponde 429. Vale anche per l'operatore. È in `guardiaNavigazione`
    (`frontend/src/router/index.js`, il `catch` di `fetchProfile`): mancava un
    `MOTIVO_USCITA`. Ora è `PROFILO_NON_LETTO`, con la sua frase al login; presidio `router/guardiaNavigazione.spec.js`.
  - **Da sapere.** Su `backend-dev` `DEBUG` è spento e l'account SMTP è vero: le email partono. La password corta
    dice una frase in inglese: Django 6.1 ha cambiato il testo e il suo catalogo italiano non lo contiene ancora.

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
  La riga nasce nel CSV di `config.email_template` (riga mista del seed di primo impianto: il software scrive
  codice e variabili, l'installazione adatta i testi), con l'id esplicito letto contro il massimo su scratch e dbdev.
  **Q-RA1-1** (al team BE/FE, 2026-12-08 sera): la variabile `scadenza` accanto ad `azienda` e `link`? **Proposta:**
  sì, il verbo la rende già.
  ✅ **Risposta del BE (2026-12-09): sì, e la passa già.** `IscrizioneService.registra` tiene la `scadenza` che
  `fn_registra_iscrizione` rende e la manda al template come **data e ora locali** (`format_datetime`, il BB di
  `data_cambio` della conferma del reset), col nome `scadenza`. Non `scadenza_ore` come inviti e reset: lì la durata
  è una costante del BE, qui la decide il verbo, e il BE passa ciò che il verbo ha reso. Prova:
  `test_iscrizione_da_se_db` (13 verdi sul DB vero) controlla che la variabile arrivi. **Al team DB:** la riga 10 di
  `email_template.csv` aggiunge `scadenza` alle variabili e al testo («il link vale fino al {{scadenza}}»). Finché
  manca, il motore ignora la chiave in più: nessun ordine fra i due lati. ✅ **Fatto** il 2026-12-09, nel giro di
  R-A-2 («Il giro DB di R-A-2, la costruzione», sotto).
- **R-A-2** (Q-BE-A-2 (a)): `fn_registra_iscrizione` prova la nascita del **soggetto**, non del **ruolo
  cliente**: una natura fuori da `config.tipi_ruoli_nature_ammesse` per `CL` passa la domanda e si ferma solo
  alla conferma. La si giudica alla domanda, col campo `tipo_soggetto_dettaglio_id`.
  ⚠️ Precisazioni dell'analisi critica del 2026-12-08:
  - alla domanda si giudica solo la natura **dichiarata**. Quella di un soggetto che c'è già non si giudica lì,
    perché un rifiuto direbbe che il soggetto esiste. Lo stop alla conferma resta il secondo cancello, e resta voluto;
  - la regola «matrice assente = libero» oggi sta in `anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa`. Il verbo
    chiama la **stessa** regola, estratta in un BB che anche il trigger chiama (regola del 2), non una seconda copia.
  - **Q-A2-a** (seconda analisi critica, 2026-12-08 sera): il modulo della porta propone le nature col config-resolver
    del ruolo `CL` per azienda, il DB le giudica con la matrice globale. Al team BE/FE: da dove legge il resolver, e
    può proporre una natura fuori dalla matrice, o tacerne una dentro? Se la risposta è «è un filtro dentro la
    matrice» (un default, una scelta di presentazione), R-A-2 si costruisce com'è. Se è una seconda regola, decide Tid
    quale vale. **Proposta:** il BB estratto per R-A-2 è la sede unica della regola «questa natura può diventare
    cliente oggi»; il modulo lo legge per l'elenco che propone, e il resolver dà solo il default.
  - ✅ **Risposta del BE (2026-12-09): è una seconda regola, ed è già divergente.** Il modulo
    (`IscrizioneService.modulo`) chiama `SoggettiRepository.get_config_resolver('CL', contesto_cascata=<emittente>)`.
    L'**elenco** delle nature lo legge dalla **stessa matrice globale** `config.tipi_ruoli_nature_ammesse`, con
    una query sua (`attivo`, `valido_dal`/`valido_al` contro `fn_data_operativa()`). La cascata per azienda decide
    **solo il default** (`DEFAULT_TIPO_SOGGETTO_DETTAGLIO_CL`, override per emittente): quello è presentazione. Ma
    «matrice assente» la query del BE la intende come «**nessuna riga attiva e valida oggi**», e allora propone
    **tutte** le nature. Il trigger la intende come «**nessuna riga**, in qualunque stato», e allora rifiuta tutte le
    nature. Il controesempio, dal modello: il ruolo `CL` con le righe della matrice tutte spente, o tutte scadute.
    Il modulo propone ogni natura, il trigger le rifiuta tutte, e la domanda si ferma alla conferma, o, con R-A-2,
    alla domanda. Il caso vale anche per l'operatore, perché `get_config_resolver` alimenta pure
    `ruoli/<codice>/config-resolver/` (`SoggettoResolver.vue`).
    **Quale vale non lo decide Tid, lo dice la guida**: [soggetti-e-ruoli-anagrafici](../../../guide/soggetti-e-ruoli-anagrafici.md)
    §«La compatibilità natura ↔ ruolo»: «Basta una riga, anche spenta, perché il ruolo sia vincolato». Il trigger è
    coerente con la guida, la query del BE la contraddice: è un difetto del BE, non un cambio di modello.
    **La proposta vale, con una precisione per R-A-2:** il BB non può essere solo un booleano «questa natura è
    ammessa?». Al BE serve l'**elenco** delle nature ammesse oggi per un ruolo, con la «matrice assente = libero»
    detta dal BB, per esempio una funzione che rende le `tipo_soggetto_id` ammesse, o tutte quando il ruolo è
    libero. Così trigger, verbo e resolver leggono una sede sola. **Al team BE/FE, dopo R-A-2:**
    `get_config_resolver` legge l'elenco dal BB e ritira la sua query su `tipi_ruoli_nature_ammesse`. È il
    resolver intero, quindi anche la creazione da operatore; la cascata resta, per il default. Il difetto non si
    tampona nel BE prima: due copie corrette restano due copie.
    Guide: `soggetti-e-ruoli-anagrafici` **coerente** col trigger e con R-A-2; il BE la contraddice fino al ritiro
    della sua query.
  - ✅ **Ok di Tid (2026-12-09)**: «non è corretto avere due copie». R-A-2 si costruisce con la precisione sopra.
    Il BB rende l'**elenco** delle nature ammesse oggi per un ruolo, con la «matrice assente = libero» della
    guida («basta una riga, anche spenta»). Il trigger e `fn_registra_iscrizione` lo chiamano. ✅ Scritto e
    provato il 2026-12-09 («Il giro DB di R-A-2, la costruzione», sotto). Dopo l'apply, il
    team BE/FE fa leggere a `get_config_resolver` l'elenco dal BB e cancella la sua query su
    `tipi_ruoli_nature_ammesse`, nello stesso giro. La cascata per emittente resta solo per il default.
- **R-A-3**: un codice per «la password non va» (vuota, diversa dalla conferma, rifiutata dalle regole), col
  campo `password`. Oggi il BE usa `E_ISCRIZIONE_PASSWORD_MANCANTE`, che dice solo il primo caso.
  ⚠️ È **solo catalogo** (codice e messaggio): il DB non vede mai la password in chiaro, quindi i tre casi li giudica
  il BE e li emette lui. Nessuna regola nuova nel verbo (analisi critica, 2026-12-08).
- ⚠️ **R-A-4, la diagnosi qui sotto è smentita** dalla prova minima del 2026-12-08 (§«L'analisi critica di ciò che
  resta», sotto): la si riproduce prima di correggere.
  **R-A-4** (difetto, come scritto il 2026-12-08): `fn_registra_iscrizione` lascia i vincoli **IMMEDIATE** a chi la chiama. Il
  `SET CONSTRAINTS ALL IMMEDIATE` della prova della nascita sopravvive al blocco annullato, contro il suo
  commento («l'annullamento della sottotransazione rimette il modo di prima»): provato il 2026-12-08, una
  conferma nella stessa transazione si ferma sull'indirizzo obbligatorio che la nascita scrive un attimo
  dopo. Oggi domanda e conferma sono due richieste, quindi non si rompe niente; ma chiunque scriva dopo il
  verbo nella stessa transazione eredita il modo. Il test BE segna il confine (`_richiesta_nuova`).

**L'analisi critica di ciò che resta** (sessione DB, 2026-12-08). Rilegge le richieste aperte sul catalogo e sullo
scratch, e corregge il piano (§0) e la testata.
- **R-A-4, la prova minima smentisce la diagnosi.** PostgreSQL salva il modo dei vincoli all'apertura di una
  sottotransazione e lo rimette quando la annulla. Provato sullo scratch (`zeroerp_ruoli`, in `ROLLBACK`, nessun dato
  toccato) con la forma del verbo: `SET CONSTRAINTS ALL DEFERRED`, `SET CONSTRAINTS ALL IMMEDIATE`, `RAISE` con
  `ZL801` dentro un `BEGIN … EXCEPTION`, sia in un `DO` sia dentro una funzione `SECURITY DEFINER` con
  `SET search_path`. Dopo il blocco, una FK `DEFERRABLE INITIALLY DEFERRED` verso una riga che non c'è non ferma
  l'`INSERT`: il modo di prima è tornato. Il commento del verbo è giusto, e nessun verbo della conferma
  (`fn_conferma_iscrizione`, `fn_applica_conferma_iscrizione`, `fn_crea_soggetto_da_iscrizione`) usa
  `SET CONSTRAINTS`. Il rosso del BE ha un'altra causa: il contorno del test, oppure il modo in cui la conferma scrive
  l'indirizzo obbligatorio. **Prossimo passo:** un pgTAP con domanda e conferma nella stessa transazione. Se è rosso,
  la causa si cerca lì. Se è verde, la richiesta torna al BE/FE («la conferma dopo la domanda nella stessa transazione
  passa nel DB: il confine `_richiesta_nuova` viene dal test»). Non si costruisce una correzione del modo dei vincoli.
- **Q-RF-1: il nucleo INVOKER cambia anche che cosa la regola vede.** Il BB DEFINER «legge anche il conto fuori dal
  perimetro di chi chiama». Il nucleo, chiamato dalla vista, legge `billing_account`, `soggetti_ruoli` e `soggetti`
  con la RLS dell'operatore. Se una riga del cruscotto è visibile e il suo conto di fatturazione o il suo soggetto non
  lo è, l'avviso tace mentre il cancello ferma lo step: due regole. Prima della costruzione lo si esclude sul modello
  (le policy delle tre tabelle contro quelle della vista base) e lo si scrive nella decisione; altrimenti un pgTAP
  come `zeroerp_app` con un operatore di perimetro ristretto.
- **L'`EXPLAIN` del 2026-12-08 scade con Q-RF-1.** È stato preso con la chiamata DEFINER, che non si incorpora nella
  query della vista (nemmeno una funzione con `SET search_path` si incorpora). Il nucleo cambia il piano: la misura
  si rifà come app dopo la costruzione.
- ⚠️ (2026-12-09) **Lettura sbagliata, corretta al §«Il nucleo INVOKER, la costruzione»: «3» è il numero dei rossi
  (4, 7, 19, dichiarati nel file come rossi del runner owner), non il test 3, che è verde.**
  **Un rosso preesistente sull'oggetto del cantiere.** `anagrafiche/test-soggetto-da-verificare-v1` 3 è il test del
  BB che R-F-2 tocca (il `COMMENT`) e che Q-RF-1 riscrive (diventa la porta del nucleo). Finché è rosso copre ogni
  regressione del BB: va reso verde o spiegato col runner prima della `/verifica-db`.
- **I numeri.** Il nucleo viene prima delle viste. `-19` è del cantiere delle righe del documento (lo ha già segnato
  la `/verifica-db`, §0). Né `-18` né il nucleo sono applicati o committati: o `-18` si rinumera dopo il nucleo, o
  nucleo e viste prendono due numeri nuovi. Lo decide Tid, e il numero si rilegge con `prossimo_changeset.py` subito
  prima di salvare.
- **Debito dei builder** (dal limite dichiarato del test 8): `dbops.fn_pgtap_crea_soggetto_pg` e
  `dbops.fn_pgtap_crea_soggetto_pf` non costruiscono un soggetto estero. Per questo il caso padre/figlio con due
  soggetti diversi non è provato. Va fra i debiti residui alla chiusura, non si perde con l'archiviazione.
- **R-A-2, R-A-3, R-B6-2**: le precisioni stanno nelle loro voci.
- **Q-CH-1**, la chiusura: ✅ decisa da Tid il 2026-12-08 sera, tutto resta in questo brief (testata).

**La seconda analisi critica** (sessione DB, 2026-12-08 sera). Rilegge il brief sul catalogo di dbdev e su git.
- **`-18` è già applicato e mergiato.** `20261208-18` è in `databasechangelog` di dbdev (2026-12-08) ed è committato in
  `09d427daf`, mergiato in `Tito-dev` (PR #397), col pgTAP, le pagine manuali e la doc auto-generata. Su dbdev
  `vendite.vw_dash_competenza_gruppi` chiama `anagrafiche.fn_soggetto_da_verificare_del_billing_account`, che è
  `SECURITY DEFINER`: il rosso di `rls/test-rls-viste-security-invoker` 2 è sul vivo, e in CI. Conseguenze:
  - `-18` non si rinumera (un changelog pushato non si tocca). Il nucleo INVOKER e il `CREATE OR REPLACE` delle due
    viste vanno in changeSet nuovi dopo `-18`, col numero letto da `prossimo_changeset.py` subito prima di salvare;
  - `/verifica-db` copre anche `-18`, già sul vivo;
  - il passo BE/FE del cruscotto non aspetta più l'apply: le colonne ci sono, e Q-RF-1 non le cambia.
- **Q-RF-1, che cosa si decide** (✅ sì, Tid, 2026-12-08 sera). Il BB è una join sola: conto, ruolo, soggetto, `da_verificare`. La proposta resta
  quella scritta: un nucleo `SECURITY INVOKER` `BEGIN ATOMIC` col corpo del BB, che la vista chiama; il BB DEFINER
  diventa la porta che chiama il nucleo, e per il cancello e lo step non cambia niente (la DEFINER legge come
  proprietario anche dentro il nucleo). La sola differenza è sul cruscotto: il nucleo legge con la RLS
  dell'operatore. La costruzione parte dal controllo già scritto (le policy di `billing_account`, `soggetti_ruoli` e
  `soggetti` contro quelle della vista base). Le alternative scartate: lasciare la vista DEFINER sul cammino (spegne
  la catena `security_invoker`, il presidio resta rosso); ricopiare la join nella vista (seconda sede della regola).
- **R-B6-2, lo stato sotto il lucchetto (Q-B6-2-a, ✅ (a), Tid, 2026-12-08 sera).** In `anagrafiche.fn_approva_iscrizione` (catalogo di dbdev,
  2026-12-08) il verbo controlla livello e azienda; lo stato (`E_ISCRIZIONE_NON_IN_RICHIESTA`) lo giudica la madre
  `fn_applica_conferma_iscrizione` **sotto il lucchetto della riga**. Una check chiamata prima del lucchetto, messa al
  posto di quel controllo, riapre la corsa fra due operatori che decidono la stessa domanda. Dettaglio al §5.15.18.
- **R-A-2, le nature del modulo e quelle del DB (Q-A2-a).** Il DB giudica la natura con la matrice **globale**
  `config.tipi_ruoli_nature_ammesse` («matrice assente = libero»), letta da un solo oggetto,
  `anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa`. Il modulo della porta del BE propone le nature col
  config-resolver del ruolo `CL` e la cascata dell'emittente, cioè per azienda. Se i due insiemi possono divergere, il
  modulo propone una natura che il DB rifiuta, o tace una natura che il DB accetta: due regole. Dettaglio in R-A-2.
- **R-A-1, la scadenza (Q-RA1-1).** Il verbo rende la scadenza del link; il template può portarla (`scadenza`), così
  il cliente sa fino a quando il link vale. Le variabili le decide il codice che compone la mail: lo dice il BE.
- **R-A-4, i due casi del pgTAP.** La correzione della diagnosi regge, ma resta un effetto vero da provare:
  `SET CONSTRAINTS ALL IMMEDIATE` dentro la prova della nascita fa scattare anche i controlli differiti **già in coda
  prima del verbo** nella stessa transazione. L'esito della prova può allora dipendere da ciò che chi chiama ha scritto
  prima (una nascita giudicata impossibile per un vincolo che non è suo). Il pgTAP di riproduzione prova due casi:
  domanda e poi conferma nella stessa transazione; domanda con un evento differito già in coda.
- **I ritiri, i template orfani (Q-RT-1).** In `config.email_template` ci sono ancora `INVITO_SHOP`,
  `INVITO_SHOP_CROSS`, `INVITO_PORTALE` e `INVITO_PORTALE_CROSS`, mentre l'invito allo shop è ritirato dal 2026-12-04
  e portale e shop non sono più due porte. L'elenco G non li nomina. Dettaglio in G.

**F. Da censire nel BE** — il punto che resta (21-25 e il censimento F sono chiusi, nell'archivio)
26. **Il reset della password** consuma il token con un `UPDATE` suo: resta così finché Tid non decide il suo
    verbo e la chiusura del DML dell'app su `config.token_monouso`.
    ⚠️ **Il debito RLS del token si paga qui** (§5.15.19, 2026-12-08): il giro che chiude il punto arma la RLS di
    `config.token_monouso`, o toglie all'app ogni privilegio sulla tabella, e nello stesso giro toglie la riga 93
    da `80_data/sql/dbops/rls_perimetro_debito.csv` con un `DELETE` forward-only. Se la riga resta, il presidio
    `rls/test-rls-perimetro-scoperto` (2) la vede come `DEBITO_ESTINTO` e diventa rosso.

    **L'analisi BE del punto 26** (2026-12-10). ⚠️ Il verbo del reset da solo **non** permette di chiudere il DML:
    il backend scrive `config.token_monouso` in altri momenti, tutti in `TokenRepository`.

    | Gesto del BE | Istruzione | Chi lo chiama |
    | --- | --- | --- |
    | l'emissione | `INSERT` (`create`) | la richiesta di reset; l'invito di ogni veste (`InvitoVeste.emetti`: operatore, cliente, fornitore) |
    | lo spegnimento dei link precedenti | `UPDATE` (`invalidate_all`, `invalidate_for_identita`) | la richiesta di reset; l'invito; la chiusura di una veste spenta (`InvitoVeste.chiudi_veste_spenta`) |
    | il consumo | `UPDATE` (`consume`) | la sola conferma del reset |
    | la lettura | `SELECT` (`find_valid`) | la pagina del reset e quella dell'attivazione |

    Invito e iscrizione consumano già dai verbi. La conferma del reset fa quattro cose in una transazione: il consumo,
    la password, lo spegnimento del cambio obbligatorio, l'azzeramento dei freni. Poi chiude le sessioni.

    **Q-P26-1** (a Tid): quanto si chiude? ✅ **Decisa (a)** da Tid il 2026-12-10.
    - **(a) tutto, e l'app perde ogni privilegio sulla tabella** (proposta). Verbi: la **conferma del reset** (hash
      del token, password già cifrata, ip: consuma, scrive la password, spegne l'obbligo, azzera i freni, con la forma
      di `fn_conferma_iscrizione`); l'**emissione del reset** e quella dell'**invito di una veste** (ognuna spegne i
      link precedenti e scrive il nuovo); lo spegnimento degli inviti dentro la chiusura della veste; la lettura «il
      link vale?», come `fn_iscrizione_del_token`. Le sessioni restano del BE (tabelle di Django). Paga il debito RLS
      senza scrivere una policy;
    - **(b) il solo verbo della conferma del reset.** Il consumo ha una sede sola, ma l'app tiene `INSERT` e `UPDATE`:
      la RLS resta da armare con una policy, che filtrerebbe una strada che si vuole chiudere (la nota della riga 93).

    Il motivo della (a) sta nel modello: «una scrittura = un verbo», e un token scritto a mano vale una password o una
    veste. Guide da aggiornare al giro: `risorse-umane-e-accessi` (§Reset password dimenticata),
    `architettura-multi-face-auth`. **Chi va per primo:** il DB crea i verbi, il BE passa, poi il DB toglie i grant.

    **Richiesta al team DB, ciò che il BE chiede ai verbi** (2026-12-10; nomi e firme li decide la sessione DB). Il
    token in chiaro lo genera sempre il BE: al DB arriva l'hash.

    | Verbo | Riceve | Fa, in una transazione | Contesto |
    | --- | --- | --- | --- |
    | emissione del reset | credenziale, hash, scadenza | spegne i `RESET_PASSWORD` pendenti della credenziale, scrive il nuovo | anonimo |
    | lettura del reset | hash | dice se il link vale, e di quale credenziale: il BE valida la password contro i suoi dati **prima** di consumare | anonimo |
    | conferma del reset | hash, password cifrata, ip | consuma, scrive la password, spegne il cambio obbligatorio, azzera i freni; il blocco dell'amministratore **resta** (D-B3). Rende la credenziale: sessioni ed email restano al BE. Link che non vale: `E_TOKEN`, e la password rifiutata dal BE non brucia il link | anonimo |
    | emissione dell'invito | veste, hash, tipo, scadenza, meta | toglie la revoca, spegne i link pendenti di **quella** veste, scrive il nuovo | amministratore (`fn_guard_gestione_veste`) |
    | lettura dell'invito | hash, tipi della porta | credenziale, veste e tipo, oppure niente | anonimo |

    - **Lo spegnimento degli inviti non vuole un verbo suo**: le due strade che spengono una veste (il portale e
      l'operatore) passano da `anagrafiche.fn_revoca_veste`, e subito dopo il BE spegne i link. Lo può fare il verbo.
    - **L'invito di una veste non spegne quello di un'altra** della stessa credenziale, nemmeno se il tipo è lo stesso
      (cliente e fornitore). I link shop già emessi per una veste `CLIENTE` invece cadono con lei.
    - L'attivazione dell'invito scrive la password dal BE, accanto a `fn_accetta_invito_veste`: non tocca il token, e
      resta com'è.
    - **Dopo l'apply, il BE**: `TokenRepository` e `TokenService` (solo i verbi), `password_reset_views`,
      `invito_veste`; i test che leggono o scrivono la tabella (`test_token_veste_db`,
      `test_operatore_altre_vesti_db`) vanno riscritti **prima** che l'app perda i privilegi.

    **Il disegno del giro DB** (sessione DB, 2026-12-10; letto dal catalogo dello scratch, niente di scritto). Guide
    lette: `risorse-umane-e-accessi`, `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`. Tutte e
    tre sono coerenti col disegno e si aggiornano nel giro 1 (elenco sotto).

    *Tre cose che la richiesta non diceva:*
    1. ⛔ **Anche lo stato della veste legge il token con i privilegi dell'app.** `script.fn_stato_veste` è INVOKER e
       legge `config.token_monouso`; la chiamano `anagrafiche.vw_accessi_altri` e `script.fn_get_operatore_detail`. Se
       l'app perde il `SELECT`, la lista degli accessi e il dettaglio dell'operatore si rompono. Il corpo è
       `BEGIN ATOMIC`, quindi una ricerca in `prosrc` non la trova: la trova `pg_depend`. Farla tutta DEFINER le
       toglierebbe la RLS delle vesti. Si estrae invece la sola lettura del token,
       `config.fn_invito_pendente_della_veste` (DEFINER, rende scadenza ed emissione, mai l'hash), e `fn_stato_veste`
       resta INVOKER sulle vesti. L'`EXPLAIN` di `vw_accessi_altri` come app si rifà: la lettura non si incorpora più.
    2. ⚠️ **Due gesti insieme possono bloccarsi a vicenda.** Il link dell'invito prende prima il token e poi la veste; la
       revoca e un invito nuovo prendono prima la veste e poi il token. Regola per tutti i verbi: **prima chi possiede
       il token (la veste, o la credenziale per il reset), poi il token**. Vale anche per
       `anagrafiche.fn_accetta_invito_veste`, che si corregge in questo giro.
    3. **L'`INSERT` dell'app sulle vesti si può chiudere**: le funzioni INVOKER che inseriscono vesti
       (`anagrafiche.fn_crea_risorsa_umana`, `script.fn_applica_crea_utente_tecnico`) non sono eseguibili dall'app, e
       chi le chiama è DEFINER. Costa nove pgTAP che oggi inseriscono vesti come app.

    *Giro 1, non rompe il BE di oggi.*

    | Oggetto | Che cosa fa |
    | --- | --- |
    | `anagrafiche.fn_emetti_reset_password` (credenziale, hash, scadenza) | anonimo; spegne i `RESET_PASSWORD` pendenti della credenziale, scrive il nuovo |
    | `anagrafiche.fn_reset_del_token` (hash) | anonimo, `STABLE`; rende la credenziale, o `E_TOKEN` |
    | `anagrafiche.fn_conferma_reset_password` (hash, password cifrata, ip) | anonimo; consuma con `config.fn_consuma_token`, scrive la password, poi `script.fn_imposta_deve_cambiare_password` e `script.fn_azzera_tentativi_credenziale` (tutte le provenienze). Rende la credenziale; il blocco dell'amministratore resta |
    | `anagrafiche.fn_emetti_invito_veste` (veste, hash, tipo, scadenza, meta) | amministratore; permesso e porta da `anagrafiche.fn_togli_revoca_veste`, spegne i link di quella veste, scrive il nuovo. Rifiuta i tipi `RESET_PASSWORD` e `ISCRIZIONE`, che hanno i loro verbi |
    | `anagrafiche.fn_invito_del_token` (hash, tipi) | anonimo, `STABLE`; credenziale, veste e tipo, o zero righe |
    | `anagrafiche.fn_revoca_veste` | in più spegne gli inviti pendenti della veste (il BE oggi lo rifà subito dopo: nessun danno) |
    | `anagrafiche.fn_accetta_invito_veste` | l'ordine dei lucchetti (punto 2) |
    | `config.fn_invito_pendente_della_veste`, `script.fn_stato_veste` | la lettura estratta (punto 1) |
    | i ritiri di G | la firma vecchia di `fn_invita_veste`; il ponte del JSON (trigger, funzione, `CHECK`, la chiave nelle righe); l'`EXECUTE` su `fn_accendi_veste`; l'`INSERT` sulle vesti; `E_SHOP_NON_DISPONIBILE` |

    Le posture stanno nelle tre sedi (forward, loop `20260205-41`, provisioning). pgTAP: uno nuovo per il reset e
    l'invito; da adeguare `config/test-token-sede-unica-v1` (7, 8, 13: il ponte), `test-vesti-postura-app-v1` (1), chi
    usa la firma vecchia (`test-porte-url-principale-v1`, `test-fn-crea-veste-e-invito-v1`), chi chiama
    `fn_accendi_veste` come app (`test-veste-revocata-v1`, `test-veste-accensione-invito-fixture-v1`) e i nove
    dell'`INSERT`. Guide: `risorse-umane-e-accessi` (§Reset, §Token monouso), `architettura-multi-face-auth` (§8.3),
    `architettura-permessi-e-autorizzazioni` (il limite su `fn_accendi_veste` cade); la pagina `manual/token_monouso`.

    *Giro 2, dopo il passaggio del BE:* `REVOKE ALL` all'app su `config.token_monouso` nelle tre sedi. Il loop oggi ha
    solo la lista «sola lettura», che lascia il `SELECT`: serve una lista «nessun accesso». Poi il `DELETE` della riga
    93, e l'`EXECUTE` dell'app su `fn_togli_revoca_veste` se il BE non la chiama più da sola.

    *Garanzia ritirata* (giro 2): «l'app legge e scrive `config.token_monouso`». Lettori DB: `fn_stato_veste` (adeguata
    al giro 1); gli altri (`fn_registra_iscrizione`, `fn_iscrizione_del_token`, `fn_conferma_iscrizione`,
    `fn_consuma_token`) girano come proprietario e non ne dipendono. **Al team BE/FE:** censite i lettori di
    `config.token_monouso` che contano su quel privilegio, test compresi.

    ✅ **Q-P26-2** (Tid, 2026-12-10: come proposto): il reset di una credenziale **spenta** (`auth_user.is_active` falso). La guida dice «se
    l'utente è attivo» solo per la richiesta. **Proposta:** la regola la tengono i verbi, in tutti e tre i momenti: per
    una credenziale spenta nessun token si emette (zero righe, e il BE risponde il messaggio di sempre), e un link
    emesso prima dello spegnimento risponde `E_TOKEN`.
    ✅ **Q-P26-3** (Tid, 2026-12-10: come proposto): l'invito a una veste **già accesa**. **Proposta:** il verbo lo rifiuta. Per l'operatore chiede
    a `script.fn_check_operatore_invitabile`, la regola che già spegne il pulsante (`E_INVITO_OPERATORE`); per cliente e
    fornitore rifiuta la veste accesa (`E_INVITO_PORTALE`).

    ⚠️ **Sovrapposizione:** `codici_errore.csv` e `messaggi_errore.csv` hanno righe non committate del cantiere
    magazzino (`E_MAG_REGISTRO_CHIUSO`, `E_MAG_INVENTARIO_GIORNO_APERTO`), che occupa anche `20261209-37` … `-44`. Il
    ritiro di `E_SHOP_NON_DISPONIBILE` tocca gli stessi due CSV: si fa dopo il suo commit, oppure per ultimo. ✅ 2026-12-10: i due CSV sono committati
    interi nel suo `26ce32026`.

    **Il giro 1, la costruzione** (sessione DB, 2026-12-10; via di Tid; numeri da lui: `20261210-01` … `-19`).
    ✅ Verificato, applicato, pgTAP verdi, doc rigenerata e commit il 2026-12-10.

    *Rispetto al disegno, quattro cose in più:*
    - **Due building block del token**: `config.fn_leggi_token` (il token vale? di chi è?) e
      `config.fn_spegni_token_pendenti` (spegne gli inviti di una veste, o i reset di una credenziale). Li usano i
      verbi nuovi, la revoca e `anagrafiche.fn_iscrizione_del_token`, che aveva la sua copia della prima regola. Sono
      riservati al proprietario.
    - **`dbops.fn_pgtap_inserisci_veste`**: la fixture che inserisce una veste nuda. Nasce perché l'app non inserisce
      più vesti, e i test dei guard della tabella hanno bisogno di una riga che nessun verbo crea.
    - **La lista `v_tabelle_app_solo_insert` del loop è ritirata**: aveva le vesti e basta, che ora stanno fra le
      tabelle in sola lettura.
    - **`p_meta` è facoltativo** nei due verbi di emissione.

    | ChangeSet | Che cosa |
    | --- | --- |
    | `-01`, `-02`, `-03` (`20_code/config`) | `fn_leggi_token`, `fn_spegni_token_pendenti`, `fn_invito_pendente_della_veste` |
    | `-04` (`20_code/script`) | `fn_stato_veste` legge l'invito dal building block, e resta INVOKER sulle vesti |
    | `-05`, `-06`, `-07` (`20_code/anagrafiche`) | `fn_iscrizione_del_token` dal building block; `fn_accetta_invito_veste`, l'ordine dei lucchetti; `fn_revoca_veste` spegne gli inviti |
    | `-08` … `-12` | i cinque verbi nuovi |
    | `-13` | `DROP` della firma di `fn_invita_veste` con la credenziale |
    | `-14` (`00_schema/config`) | il ponte del JSON: trigger, funzione, `CHECK`, la chiave `identita_id` nelle righe |
    | `-15` | i `COMMENT` che descrivevano lo stato di prima |
    | `-16` (`90_end`) | le posture: l'app legge soltanto le vesti, non esegue `fn_accendi_veste` né i due building block |
    | `-17` (`80_data`) | il `DELETE` di `E_SHOP_NON_DISPONIBILE` |
    | `-18`, `-19` (`20_code/dbops`) | `fn_pgtap_crea_operatore_umano` accende con `fn_pgtap_imposta_veste`; `fn_pgtap_inserisci_veste` |

    **Le firme, per il team BE** (il token in chiaro lo genera il BE; al DB arriva l'hash):

    | Verbo | Rende |
    | --- | --- |
    | `anagrafiche.fn_emetti_reset_password(p_auth_user_id, p_token_hash, p_scadenza, p_meta)` | `true` se il link esiste; `false` se la credenziale è spenta: nessuna email, e la risposta di sempre |
    | `anagrafiche.fn_reset_del_token(p_token_hash)` | l'`auth_user_id`; `E_TOKEN` se il link non vale. Non consuma |
    | `anagrafiche.fn_conferma_reset_password(p_token_hash, p_password_hash, p_ip)` | l'`auth_user_id`; `E_TOKEN` se il link non vale |
    | `anagrafiche.fn_emetti_invito_veste(p_identita_id, p_token_hash, p_tipo, p_scadenza, p_meta)` | l'id del token; `E_INVITO_OPERATORE` o `E_INVITO_PORTALE` se la veste non si invita. Toglie da sé la revoca |
    | `anagrafiche.fn_invito_del_token(p_token_hash, p_tipi)` | `auth_user_id`, `identita_id`, `tipo`; zero righe se il link non vale. Non consuma |

    **Richieste al team BE/FE** (l'apply c'è dal 2026-12-10: si può partire):
    1. Il reset (`password_reset_views`, `TokenService`) e l'invito (`invito_veste`) passano dai cinque verbi.
       `TokenRepository` perde `create`, `find_valid`, `consume`, `invalidate_for_identita` e `invalidate_all`; resta
       `accetta_invito_veste`. Dopo `fn_revoca_veste` il BE non spegne più i link: lo fa il verbo.
    2. La chiamata a `fn_togli_revoca_veste` prima dell'emissione (`auth_repository`) cade: è dentro
       `fn_emetti_invito_veste`. Se non resta nessun altro chiamante, ditelo: nel giro 2 l'app ne perde l'`EXECUTE`.
    3. I test che leggono o scrivono la tabella si riscrivono **prima** del giro 2: `core/tests/db/test_token_veste_db`
       di sicuro. Censite gli altri lettori di `config.token_monouso`.
    4. `E_SHOP_NON_DISPONIBILE` esce dal catalogo: si rigenerano `error_messages_fallback.py` e
       `error_policies_generated.py`, e si toglie la voce da `error_ui_overrides.py`. Lo nomina anche la riga 175 di
       `backend/scripts/db-proposals/PROPOSTA_seed_messaggi_errore_mancanti.sql`.
    5. **L'`EXPLAIN` di `anagrafiche.vw_accessi_altri` come app** (Tid, 2026-12-10: lo fa il BE), su dbdev, con
       `scripts/misura_query_come_app.py`, per un super admin e per un operatore normale. La query è quella di
       `AccessiRepository.list_accessi_altri`:
       `select v.*, count(*) over () from anagrafiche.vw_accessi_altri v order by v.nome_visualizzato, v.auth_user_id limit 50`.
       La parte nuova è `config.fn_invito_pendente_della_veste`, una chiamata per veste: prima la lettura del token si
       incorporava nella vista. Non c'è una misura di prima del giro: si giudica il tempo in assoluto. ⚠️ Nel piano la
       funzione è stimata 1000 righe e ne rende al massimo una (manca `ROWS 1`); la stessa stima hanno
       `script.fn_get_totp_device` e `script.fn_totp_obbligatorio`, che c'erano già. Scrivete qui i tempi e il piano: se
       la stima pesa, la corregge la sessione DB.

    ✅ Già a posto, letto nel codice il 2026-12-10: il BE scrive la veste nella colonna e non in `meta.identita_id`, non
    inserisce vesti, non chiama `fn_accendi_veste` né la firma ritirata di `fn_invita_veste`.

    **Garanzie ritirate:**
    - «l'app inserisce le vesti» e «l'app esegue `fn_accendi_veste`»: ci contavano quattordici pgTAP, adeguati;
    - «la veste di un invito si legge in `meta.identita_id`»: nessun lettore dopo il giro;
    - «una veste revocata ha ancora il link pendente finché non lo spegne il BE»: ora lo spegne il verbo;
    - «una veste accesa si può reinvitare»: no (Q-P26-3).

    **Le prove, coi loro limiti:**
    - `scripts/prova_changeset.py` sui 19 changeSet, sullo scratch: eseguiti per intero, catalogo tornato identico.
    - Su un PostgreSQL locale usa-e-getta, clone dello scratch, come `zeroerp_app`: il pgTAP nuovo
      `config/test-token-verbi-v1` 25/25 e i quattordici adeguati verdi.
    - Due sessioni insieme, sullo stesso clone: revoca e poi link in attesa, il link risponde `E_TOKEN`; link e poi
      revoca in attesa, passano entrambi; due inviti insieme, resta un solo link vivo. Nessun deadlock.
    - Il loop `20260205-41` e il provisioning, dopo aver riaperto i privilegi apposta: li richiudono entrambi.
    - La suite pgTAP intera (1241 file), prima e dopo il giro, sullo stesso clone: **nessun rosso nuovo del giro**.
      Tredici file sono rossi allo stesso modo prima e dopo (la macchina senza `pgagent`, i dati che lo scratch non ha,
      e un caso da guardare: `anagrafiche/test-sync-auth-user-is-active-multi-role` 3 aspetta `true` e riceve `t`).
      `anagrafiche/test-soggetti-id-fiscale-immutabile-v1` è caduto per un deadlock fra file corsi in parallelo, prima
      e dopo: da solo è verde. `magazzino/test-fn-scrivi-movimento-controlli-v1` è rosso solo dopo: la versione modificata
      dal cantiere magazzino vuole i suoi changeSet, che nel clone non ci sono; quella di HEAD è verde. ⚠️ Senza i
      dati di dbdev alcuni casi si saltano: la prova che conta resta quella su dbdev.
    - ✅ L'apply vero con Liquibase e i pgTAP, verdi (Tid, 2026-12-10): erano il limite delle prove in locale.
    - ✅ L'`EXPLAIN` di `anagrafiche.vw_accessi_altri` come app (team BE/FE, 2026-12-10): «Il passaggio BE del giro 1».
      ⚠️ Fino ad allora qui c'era «non ancora fatto».

    **La verifica** (`/verifica-db`, sessione nuova, 2026-12-10). Nessun difetto nei corpi. Aggiunto il caso 26 a
    `config/test-token-verbi-v1` (ora 26): ogni verbo prende prima la veste o la credenziale, poi il token. L'ordine era
    provato solo a mano con due sessioni; il caso presidia la forma dei corpi, non la concorrenza, ed è rosso senza il
    `-06`. Corretta la guida `risorse-umane-e-accessi`, che nell'elenco in testa diceva ancora «(o una credenziale)».
    Il lotto è rieseguito sullo scratch in `ROLLBACK`, da owner, coi due file `config/test-token-*` verdi. Da owner
    `test-veste-accensione-invito-fixture-v1` e `test-veste-revocata-v1` hanno rossi attesi: provano un permesso negato,
    e il proprietario non lo riceve. Il loro verde si legge col runner, come app.

    **Le guide.** Aggiornate: `risorse-umane-e-accessi`, `architettura-multi-face-auth`,
    `architettura-permessi-e-autorizzazioni`, `pgtap-come-si-scrive-un-test`; le pagine manuali `token_monouso`,
    `identita_digitali`, `fn_accendi_veste`, `fn_stato_veste`, `fn_pgtap_crea_operatore_umano`. Coerenti, lette nei
    punti che toccano il giro: `contratto-guc-app`, `storicizzazione-tabelle`, `soggetti-e-ruoli-anagrafici`,
    `processi-pgagent-funzionali`, le note `_sincronizzazione-accesso` e `_ultimo-super-admin`. Le altre che
    `guide_coinvolte.py` restituisce vengono dagli oggetti nominati nei file larghi (il loop, il provisioning, i CSV):
    non descrivono né il token né le vesti. Nessuna contraddetta.

    **I file:** i 19 changeSet; il loop `20260205-41` e `scripts/sql/provision_zeroerp.sql`; `codici_errore.csv` e
    `messaggi_errore.csv` (il codice ritirato, le note di `E_TOKEN`, `E_INVITO_OPERATORE`, `E_INVITO_PORTALE` e dei tre
    codici che citavano quello ritirato), già committati interi col giro 3 del magazzino (`26ce32026`); il pgTAP nuovo e i quattordici adeguati;
    `baseline-rossi-scratch.tsv` (esce `test-identita-digitali-guard-coerenza`, ora verde anche senza dati); le guide e le
    pagine qui sopra; la doc auto-generata; questo brief.

    **Il passaggio BE del giro 1** (team BE/FE, 2026-12-10; committato lo stesso giorno). Le cinque richieste, una per una:

    1. ✅ Il reset e l'invito passano dai cinque verbi. `TokenRepository` ha solo chiamate ai verbi (i cinque e
       `accetta_invito_veste`). Dopo `fn_revoca_veste` il BE chiude soltanto le sessioni della veste.
    2. ✅ **Nessun chiamante BE resta di `anagrafiche.fn_togli_revoca_veste`**: il giro 2 può togliere l'`EXECUTE`
       all'app. Lo stesso vale per `script.fn_azzera_tentativi_credenziale`, che il BE chiamava solo dal reset.
    3. ✅ **Nessuna istruzione su `config.token_monouso` in tutto `backend/`**, test compresi. I test che la toccavano
       (`test_token_veste_db`, `test_revoca_veste_db`, `test_operatore_altre_vesti_db`) giudicano dal comportamento dei
       verbi. Nessun altro lettore, nemmeno fra comandi e script.
    4. ✅ `E_SHOP_NON_DISPONIBILE` è fuori dai tre file. La rigenerazione porta dentro anche tre codici del magazzino,
       già nel CSV committato: `E_MAG_BLOCCO_SOLO_ARTICOLO`, `E_MAG_INVENTARIO_GIORNO_APERTO`,
       `E_MAG_REGISTRO_CHIUSO`, coi loro ripieghi. Il file `PROPOSTA_seed_messaggi_errore_mancanti.sql` non esiste più.
    5. ✅ L'`EXPLAIN`, qui sotto.

    *Cambia una risposta dell'API.* Alla conferma del reset un link che non vale risponde `E_TOKEN`, il codice del DB,
    e non più `E_RESET_PASSWORD` (400 in tutti e due i casi). Il frontend non legge nessuno dei due codici.

    **L'`EXPLAIN` di `vw_accessi_altri` come app** (dbdev, 2026-12-10, `zeroerp_app`, mediana su 5 giri):

    | Operatore | Righe rese | Query del brief | Query vera di `list_accessi_altri` (3 giri) |
    | --- | --- | --- | --- |
    | `tid` (super admin) | 3 | 9 ms | 8 ms |
    | `dev.lettura` (operatore) | 3 | 8 ms | 9 ms |
    | `terenzi` (operatore) | 1 | 11 ms | 10 ms |

    ⚠️ Durante la misura girava la suite dei test sulla stessa macchina: i tempi sono, semmai, per eccesso. Su dbdev la
    vista ha tre righe, quindi **il tempo non assolve il piano**. Letto nel piano:
    - `config.fn_invito_pendente_della_veste` costa 0,02 ms a veste: la parte nuova del giro non pesa.
    - Le stime da 1000 righe si moltiplicano: 5 × 1000 (`fn_get_totp_device`) × 1000 (`fn_totp_obbligatorio`) =
      5.000.000 di righe stimate contro 3, costo 600.000. Su dbdev `jit` è `off`; con `jit` acceso quel costo supera
      `jit_above_cost` (100.000), e ogni apertura della lista pagherebbe la compilazione.
    - `script.fn_totp_obbligatorio` costa da 0,4 a 2 ms **a riga**, e `count(*) over ()` lo calcola per tutte le righe
      della vista, non per le 50 della pagina. `fn_categoria_accesso` si valuta su **ogni** credenziale
      dell'installazione (115, di cui 112 scartate). I due costi crescono col numero delle credenziali, e
      l'iscrizione da sé è fatta per farle crescere.

    **Richieste alla sessione DB:**
    - **R-P26-1**: `ROWS 1` su `config.fn_invito_pendente_della_veste`, `script.fn_get_totp_device` e
      `script.fn_totp_obbligatorio`, che rendono al massimo una riga. Può stare nel giro 2.
    - **R-P26-2**: il costo per riga della vista. **Proposta:** il secondo fattore obbligatorio si calcola per insieme
      e non credenziale per credenziale, oppure esce dalla vista e il BE lo chiede per la sola pagina (ma
      il secondo fattore oggi è un filtro e un ordinamento della lista: in quel caso non lo sarebbe più). Si prova con molte credenziali
      sintetiche sullo scratch. Non blocca il giro 2.
      ⚠️ Superata dall'analisi del 2026-12-11, qui sotto: la colonna resta nella vista, col suo filtro.

    **R-P26-2, l'analisi** (sessione DB, 2026-12-11; Q-P26-4 ✅ Tid lo stesso giorno; la costruzione è sotto).

    *La regola.* Ciò che si mostra soltanto si calcola per le righe mostrate. Nella vista il secondo fattore obbligatorio
    è un `CROSS JOIN LATERAL`, e `vesti` nasce nello stesso aggregato che dà lo stato: tutti e due si calcolano per
    ogni credenziale, anche se la pagina ne mostra 50. Scritti come sottoquery scalari nella lista delle colonne,
    PostgreSQL li rimanda a dopo `ORDER BY … LIMIT`. Se la lista filtra su quella colonna il calcolo torna per riga:
    filtri e ordinamenti restano tutti, e costano solo a chi li usa.

    *Dove sta il costo.* Non soprattutto nel secondo fattore. Ogni funzione INVOKER chiamata per riga ricalcola il perimetro
    della RLS (linee-guida-sql §13.2), e `script.fn_veste_utilizzabile`, dentro `vesti`, è la più cara. Sotto c'è un
    secondo difetto: `anagrafiche.identita_digitali` **non ha un indice completo che cominci con `auth_user_id`** (due
    sono parziali, `uq_identita_digitali_id_credenziale` comincia con `id`). Cercare le vesti di una credenziale
    scorre quindi un indice intero, e il costo della lista cresce col quadrato delle credenziali. Nel registro
    `dbops.fk_index_policy` la FK `fk_identita_digitali_auth_user` è `DA_DECIDERE`.

    *La proposta, in quattro pezzi:*
    1. l'indice su `identita_digitali(auth_user_id)`, deciso nel registro delle FK (DB);
    2. `vesti` e `secondo_fattore_obbligatorio` come sottoquery scalari nella vista (DB);
    3. la categoria della credenziale letta per insieme. La regola resta una sola: un building block che rende le
       categorie di tutte le credenziali, letto anche da `script.fn_categoria_accesso` (DB);
    4. `fn_check_credenziale_eliminabile` innestata dopo `LIMIT`, la forma `_sql_con_elimina` di pagamenti, in
       `AccessiRepository.list_accessi_altri` (richiesta al team BE/FE, dopo l'apply).

    *Le misure* (scratch, 2026-12-11, transazione annullata, credenziali sintetiche con una veste `CLIENTE`, RLS forzata
    sull'owner per `identita_digitali`, `clienti` e `billing_account`, `SUPER_ADMIN`, pagina da 50, un giro solo):

    | Query della lista | 2.000 | 2.000 con l'indice | 6.000 | 6.000 con l'indice |
    | --- | --- | --- | --- | --- |
    | oggi | 6,2 s | 4,0 s | 21,3 s | 12,0 s |
    | solo il secondo fattore scalare | 4,7 s | 2,9 s | 17,2 s | 8,6 s |
    | anche `vesti` scalare | 2,5 s | 0,9 s | — | 2,4 s |
    | anche la categoria per insieme | 1,5 s | 0,4 s | — | 1,1 s |
    | anche l'eliminazione sulla pagina | 0,7 s | 0,16 s | — | 0,26 s |
    | filtro sull'obbligo, oggi → forma nuova | 5,2 → 2,0 s | 3,6 → 1,1 s | — | 10,7 → 2,9 s |
    | filtro sulla veste, oggi → forma nuova | 5,7 → 4,0 s | 3,6 → 2,2 s | — | 10,7 → 6,3 s |

    ⚠️ I limiti: «—» è una corsa fermata per tempo. Sullo scratch lavorava anche un'altra sessione: i tempi
    oscillano (una corsa precedente dava 4,7 s, non 6,2, per «oggi» a 2.000), contano i rapporti. Le righe della vista di oggi e della forma nuova sono identiche nei due
    versi, ma su una popolazione quasi uniforme (vesti `CLIENTE` accese, sette spente, cinque credenziali nude):
    l'equivalenza la prova un pgTAP coi casi costruiti (più vesti, fornitore, token, obbligo vero, operatore di
    un'altra azienda). La misura come `zeroerp_app` si fa dopo l'apply.

    *Ciò che resta lento.* Il filtro sulla veste legge il JSON intero (`v.vesti @> …`), quindi lo calcola per tutte.
    ✅ Si cura senza una colonna nuova: `vesti_elenco` porta già i ruoli («R-P26-2, la costruzione», richiesta 2).
    ⚠️ Fino alla costruzione qui si proponeva una colonna in più.

    *Guida:* `risorse-umane-e-accessi`, coerente: righe, colonne e visibilità non cambiano.

    **R-P26-2, la costruzione** (sessione DB, 2026-12-11; via di Tid, «parti dal primo numero disponibile»). Scritta e
    provata sullo scratch in transazione annullata; niente di applicato, niente di committato.

    | Che cosa | Che cosa fa |
    | --- | --- |
    | `20261211-05` (`20_code/script`) | `script.fn_categorie_accesso()`: la categoria di tutte le credenziali in una lettura, sede unica della regola. INVOKER e senza `SET`, così PostgreSQL la incorpora nella query |
    | `20261211-06` (`20_code/script`) | `script.fn_categoria_accesso` la legge da lì: firma, risposte e privilegi invariati |
    | `20261211-07` (`20_code/anagrafiche`) | `vw_accessi_altri`: `vesti` e `secondo_fattore_obbligatorio` come sottoquery scalari, la categoria per insieme. Colonne, righe e visibilità invariate |
    | `fk_index_policy.csv` | `fk_identita_digitali_auth_user` decisa `CON_INDICE`: l'indice `ix_identita_digitali_auth_user_id` lo crea `apply_fk_index_policy` nello stesso migrate, non un changeSet (linee-guida-sql §8.7) |

    ⚠️ Il CSV ha anche due righe dell'altro cantiere aperto (`config.area_model_relations`): nel commit vanno divise.

    *Le misure* (scratch, forma vera, con l'indice, stesse condizioni dell'analisi):

    | Query della lista | 2.000 credenziali | 6.000 credenziali |
    | --- | --- | --- |
    | oggi (solo l'indice in più) | 3,8 s | 11,3 s |
    | vista nuova, query BE di oggi | 0,34 s | 1,07 s |
    | vista nuova, eliminazione sulla pagina (richiesta 1) | 0,16 s | 0,26 s |
    | filtro sulla veste, com'è oggi nel BE | 2,1 s | 6,1 s |
    | filtro sulla veste da `vesti_elenco` (richiesta 2) | 0,14 s | 0,25 s |
    | filtro sull'obbligo del secondo fattore | 0,85 s | 2,8 s |

    La riga di una credenziale sola e `fn_categoria_accesso` per id costano come prima.

    *Le prove, coi loro limiti:*
    - `scripts/prova_changeset.py` sui tre changeSet: eseguiti per intero, catalogo tornato identico. Il rollback riporta
      vista, funzione, commenti e privilegi com'erano.
    - Vista di prima e vista nuova: nessuna riga diversa nei due versi, su 2.005 e 6.005 credenziali quasi uniformi e
      sui casi costruiti del pgTAP (tre vesti, due aziende, una spenta, fornitore, obbligo imposto, nessuna veste).
    - pgTAP nuovo `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1` (12), verde. Controprova: con la vista di prima
      sono rossi i casi 3, 10 e 11. Gli altri 15 file vicini hanno lo stesso esito senza e con i changeSet.
    - L'indice: con la decisione cambiata in transazione annullata, `apply_fk_index_policy` lo crea e la FK esce dal
      presidio. ⚠️ Il caricamento del CSV da Liquibase non è provato.
    - ⚠️ Tutto da proprietario: la lista letta dall'operatore di un'azienda si prova dopo l'apply, con
      `rls/test-rls-vesti-scope-emittente-v1` (12 e 13), che gira come applicazione.

    *Al team BE/FE*, dopo l'apply, in `AccessiRepository.list_accessi_altri`:
    1. `_LATERAL_ELIMINA_RIGA` si innesta dopo `LIMIT/OFFSET`, nella forma `_sql_con_elimina` di pagamenti: oggi
       `fn_check_credenziale_eliminabile` gira per ogni riga filtrata;
    2. il filtro `ruolo_applicativo` legge `%s = ANY (string_to_array(v.vesti_elenco, ', '))` al posto di `v.vesti @> …`:
       stesse righe (confrontate sui quattro ruoli, zero differenze).

    Tutti e due migliorano il tempo, nessuno dei due è obbligatorio: la query di oggi funziona sulla vista nuova.

    *Resta fuori, dichiarato:* `anagrafiche.vw_accessi_sistema` e la lista degli operatori del BE chiamano ancora
    `fn_categoria_accesso` a ogni riga. Le risposte sono giuste; il building block c'è, se un giorno pesa.

    *Guide:* `risorse-umane-e-accessi` coerente (le tre liste, chi vede che cosa e la regola della categoria non
    cambiano). `linee-guida-sql` §13.2: aggiunta la regola della colonna che si mostra soltanto. Pagine manuali: nuova
    `fn_categorie_accesso`, aggiornate `fn_categoria_accesso` e `vw_accessi_altri`. Coerenti, perché nominano solo il
    tab o la categoria: `vw_accessi_sistema`, `identita_digitali`, `vw_credenziali_da_sanare`. Nessuna contraddetta.

    *I file:* i tre changeSet, la riga del CSV, il pgTAP, le tre pagine manuali, `linee-guida-sql`, questo brief e
    `PROJECT_CONTEXT`; dopo l'apply, la doc auto-generata. Dalla verifica: la pagina manuale `fn_veste_di_sistema`, la
    guida `risorse-umane-e-accessi`, la testata di `script/test-rows-una-riga-token-e-totp-v1`.

    **R-P26-2, la verifica** (`/verifica-db`, sessione nuova, 2026-12-11). Nessun difetto nei corpi. Corretto:
    - il `COMMENT` e la pagina manuale di `script.fn_veste_di_sistema` nominavano come lettore `fn_categoria_accesso`, che
      dal `-06` non la legge più: il `COMMENT` lo riscrive il `-06`, e il suo rollback lo riporta al lettore di prima;
    - la guida `risorse-umane-e-accessi` non elencava la sede nuova della regola: aggiunta al «Vedi anche»;
    - la testata di `script/test-rows-una-riga-token-e-totp-v1` diceva `fn_totp_obbligatorio` in `LATERAL` nella vista.

    *La prova che mancava,* la lettura sotto RLS prima dell'apply: sullo scratch, RLS forzata sul proprietario per
    `identita_digitali`, `clienti` e `billing_account` dopo le fixture. Vista di prima e vista nuova danno le stesse
    righe all'operatore di A, all'operatore di B e al `SUPER_ADMIN`, e ognuno vede le sole vesti che deve; la categoria è
    quella di prima su ogni credenziale, anche senza contesto.

    ✅ Applicato su dbdev il 2026-12-11: l'indice `ix_identita_digitali_auth_user_id` c'è, e i pgTAP vicini sono verdi col
    runner (Tid), compresi quelli che girano come applicazione.

    **R-P26-2, il passaggio BE** (2026-12-11, via di Tid; verificato e committato lo stesso giorno). In `AccessiRepository.list_accessi_altri`:
    1. la lista passa da `lista_paginata`, e `fn_check_credenziale_eliminabile` si innesta con `dopo_pagina`
       (`_sql_con_elimina`): gira sulle righe mostrate. Nessun building block nuovo. Le colonne d'ordinamento perdono
       l'alias `v`, perché l'ordine sta sopra la SELECT della lista;
    2. il filtro `ruolo_applicativo` legge `vesti_elenco`.

    Campi della risposta, filtri e ordinamenti sono quelli di prima: niente da fare nel FE.

    *Le prove* (dbdev, transazione annullata), due casi nuovi in `test_accessi_db`:
    - il filtro trova le stesse credenziali di una ricerca dentro `vesti`, per ogni ruolo filtrabile, anche con due ruoli
      sulla stessa credenziale e uno spento;
    - i giri letti dal piano: una pagina da 2 chiama la check e compone le vesti 2 volte, senza filtri e col filtro sulla
      veste. Controprova: sul codice di prima il caso è rosso, per la check in tutti e due i casi e per le vesti col filtro.

    ⚠️ I tempi non sono misurati: la misura della lista come `zeroerp_app` resta alla sessione DB.

    *Guide:* `risorse-umane-e-accessi` coerente (righe, colonne e visibilità non cambiano).

    *I file:* `amm_software/db/accessi_repository.py`, `amm_software/tests/db/test_accessi_db.py`, la descrizione
    OpenAPI in `amm_software/api/accessi_views.py`, il manuale `api_amm_software` (§1-bis.1, e i tipi di veste ritirati
    in §1.1-§1.5), il catalogo BB backend (i consumatori di `lista_paginata`), questo brief e `PROJECT_CONTEXT`.

    **R-P26-2, la misura come app** (sessione DB, 2026-12-12; dbdev, connessione `zeroerp_app`, contesto `OPERATORE`
    con le GUC del middleware, `ROLLBACK`). La query è quella che compone oggi `list_accessi_altri` (`lista_paginata`
    con `_sql_con_elimina`, pagina da 50, ordine di default), senza filtri, col filtro sulla veste da `vesti_elenco` e
    con quello sull'obbligo del secondo fattore; due operatori, il `SUPER_ADMIN` (id 1) e un operatore di un'azienda
    (id 5).

    | Operatore | Righe che vede | Senza filtri | Veste `CLIENTE` | Obbligo del secondo fattore |
    | --- | --- | --- | --- | --- |
    | `SUPER_ADMIN` | 4 | 22 ms | 19 ms | 41 ms |
    | operatore di un'azienda | 1 | 13 ms | 2 ms | 26 ms |

    - *Il piano:* la check dell'eliminazione gira una volta per riga mostrata (loops 4, 3, 1; zero sulla pagina
      vuota). `vesti`, `secondo_fattore_obbligatorio` e il token in attesa girano una volta per credenziale visibile. La
      RLS dell'app c'è, nei filtri delle vesti col perimetro dell'azienda, e l'operatore dell'azienda vede la sua sola
      riga.
    - ⚠️ *Il limite:* il fatto datato è che su dbdev «Altri accessi» ha 4 credenziali, quindi la misura dice il costo
      della chiamata sotto RLS, non il costo per riga a scala. Con 4 righe il piano non distingue «per riga filtrata»
      da «per riga della pagina». La scala l'hanno detta le misure sullo scratch («R-P26-2, la costruzione»), il
      confine della pagina lo prova `anagrafiche/test-accessi-altri-costo-sulla-pagina-v1` (casi 3, 10 e 11). Su
      dbdev la sessione DB non può costruire credenziali sintetiche come app: l'app non scrive le tabelle, e l'owner
      non ha `SET ROLE zeroerp_app`. Una misura a scala come app chiederebbe il cluster usa-e-getta, e non serve a
      nessuno dei passi rimasti.
    - *Esito:* nessun difetto, nessuna richiesta nuova. La voce del piano si chiude.

    ✅ *Il limite sull'apertura del link* (ok di Tid, 2026-12-10): aprire un link di reset che non vale (`password-reset-validate`) ora scrive una riga in
    `dbops.error_log`, perché `fn_reset_del_token` solleva. L'endpoint è anonimo, e senza limite chi vuole può
    riempire il giornale. Ora ha `VerificaTokenRateThrottle`, 10 richieste ogni 15 minuti per IP, con un contatore suo:
    riaprire il link non consuma i tentativi della conferma. Al 429 la pagina dice «riprova fra qualche minuto» e non
    «link non valido» (`PasswordResetConfirmView.vue`). ⚠️ Fino ad allora qui c'era la proposta.
    Lo stesso giorno, ok di Tid, anche la **verifica del link d'iscrizione** (`fn_iscrizione_del_token`, stessa
    scrittura nel giornale): `VerificaLinkIscrizioneRateThrottle`, 30 ogni 15 minuti, più largo perché la pagina
    ri-verifica il link dopo ogni conferma fallita. Un 429 alla ri-verifica lascia il form (`AttivazioneVestePage.vue`).
    La verifica degli inviti non ne ha bisogno: `fn_invito_del_token` rende zero righe e non scrive.

    **Le prove.** Col DB vero (dbdev, `ZEROERP_TEST_DB_E2E=1`): `amm_software`, `core`, `portale`, `shop`, l'iscrizione e
    le creazioni dalle madri, 2631 test; un solo rosso, il presidio `autospec` su una patch nuova, corretto e verde nel
    rilancio dei file toccati. mypy: nessun rilievo. `genera_error_policies --check`: allineato. ⚠️ Non provato a mano
    il giro delle email vere (reset e invito). `ruff` l'ha lanciato la `/verifica` (sta in
    `~/.venvs/zeroerp-tools/bin`): due `noqa` inutili, tolti.

    **Le guide.** `architettura-multi-face-auth`, `architettura-permessi-e-autorizzazioni`: coerenti, le aveva già
    aggiornate il giro DB. `risorse-umane-e-accessi`: indietro (diceva che il backend scrive ancora da sé i token),
    aggiornata dalla `/verifica`. Le altre di
    `guide_coinvolte.py` vengono dai file larghi (il catalogo degli errori) e non descrivono né il token né le vesti.
    Nessuna contraddetta. Aggiornati i manuali `api_password_reset`, `api_token_cambio_password`,
    `api_invito_portale_shop`, il catalogo BB e il suo indice.

    **La `/verifica`** (sessione nuova, 2026-12-10). Corretti:
    - un `token` che non è testo, alla conferma del reset e all'attivazione di una veste, era un 500 su due endpoint
      pubblici (c'era già prima del passaggio); ora è un 400 col codice della pagina;
    - al 429 le pagine dei link dicevano «Troppi tentativi **di accesso**»: hanno la loro frase
      (`auth.link_too_many_requests`), e `PasswordResetConfirmView` ha uno spec;
    - con la rete assente o un guasto del server le due pagine dicevano «link non valido» (ok di Tid, 2026-12-10): ora
      dicono che il link non è stato verificato (`auth.link_check_failed`), e dopo una conferma fallita il form resta; la regola sta nel BB
      `chiaveLinkNonVerificato` (regola del 2, ok Tid);
    - la guida `risorse-umane-e-accessi` e il manuale `api_invito_operatore`, rimasti a prima dei verbi.

    **I file:** in `core` `attivazione_veste_views`, `token_repository`, `token_service`, `invito_veste`, `auth_helpers`, `auth_repository`,
    `password_reset_views`, `throttling`, i tre file degli errori; `PasswordResetConfirmView.vue`, `AttivazioneVestePage.vue`, `apiError.js`, i due locales, il catalogo BB frontend e l'indice; `views_iscrizione`, `invito_portale_service`, `amm_software_service`; i loro test; i tre
    manuali, `api_throttling`, `api_iscrizione`, `api_invito_operatore` e `api_amm_software`; per i codici nuovi del magazzino `api_magazzino`,
    `api_ddt` e `api_resi` (confronto dei manuali API col codice, 2026-12-10); la guida `risorse-umane-e-accessi`; il catalogo BB e l'indice; `PROJECT_CONTEXT`; questo brief.

    **Il giro 2, la costruzione** (sessione DB, 2026-12-11; via di Tid, «parti dal primo numero disponibile»).
    Scritto e provato in locale, verificato da una seconda sessione, applicato su dbdev con `ci_apply` (pgTAP verdi) e
    committato lo stesso giorno.

    | ChangeSet | Che cosa fa |
    | --- | --- |
    | `-56` (`20_code/dbops`) | `dbops.vw_rls_perimetro_scoperto`: una figlia di una tabella protetta è scoperta solo se un ruolo diverso dal proprietario ha un privilegio su di lei o su una sua colonna |
    | `-57` (`20_code/script`) | R-P26-1: `ROWS 1` su `config.fn_invito_pendente_della_veste`, `script.fn_get_totp_device`, `script.fn_totp_obbligatorio` |
    | `-58` (`20_code/anagrafiche`) | i commenti di `config.token_monouso`, `anagrafiche.fn_togli_revoca_veste`, `script.fn_azzera_tentativi_credenziale` |
    | `-59` (`80_data`) | il `DELETE` della riga 93 del registro del debito, tolta anche dal CSV: restano cinque righe |
    | `-60` (`90_end`) | `REVOKE ALL` all'app sulla tabella; `REVOKE EXECUTE` a PUBLIC e all'app sulle due funzioni |

    Le altre due sedi della postura (§11.8): il loop `20260205-41`, con la lista nuova `v_tabelle_nessun_accesso_app`
    e le due voci in `v_fn_riservate`; `scripts/sql/provision_zeroerp.sql`.

    ⭐ **La scoperta che il disegno non aveva.** Il registro del debito dice che la riga 93 si paga armando la RLS
    **o** togliendo ogni privilegio all'app. La vista del presidio conosceva solo la prima strada: col `REVOKE` e
    senza la riga, `config.token_monouso` sarebbe uscita `NON_DICHIARATO`. Il `-56` le insegna la seconda, leggendo i
    privilegi dal catalogo senza nominare ruoli. È l'attuazione di Q-P26-1 (a), non una decisione nuova. È anche il
    presidio del `REVOKE`: se un privilegio torna, la tabella ricompare.

    **Restano fuori, dichiarati:** la sequenza `config.token_monouso_id_seq` conserva i privilegi dell'app: senza
    `INSERT` sulla tabella non serve a niente. R-P26-2 aspetta Tid (⚠️ chiusa il 2026-12-11).

    **Garanzie ritirate:**
    - «l'app legge e scrive `config.token_monouso`». Lettori censiti: nessuna vista; nel DB solo funzioni che girano
      come proprietario o che loro chiamano; nel BE nessuna istruzione (passaggio del 2026-12-10, punto 3).
    - «l'app esegue `anagrafiche.fn_togli_revoca_veste`»: ci arriva da `fn_emetti_invito_veste` e da
      `script.fn_riattiva_utente_tecnico`.
    - «l'app esegue `script.fn_azzera_tentativi_credenziale`»: ci arriva da `fn_registra_tentativo_login` e da
      `fn_conferma_reset_password`.
    - «ogni figlia senza RLS di una tabella protetta è nel presidio»: ora solo se qualcuno, oltre al proprietario, la
      raggiunge.

    **Le prove, coi loro limiti:**
    - `scripts/prova_changeset.py` sui cinque changeSet, sullo scratch, da owner: eseguiti per intero, catalogo tornato
      identico.
    - Su un PostgreSQL 19 usa-e-getta, clone dello scratch, 736 file pgTAP prima e dopo il giro, col ruolo che ognuno
      dichiara (`zeroerp_app`, o l'owner): **nessun rosso nuovo**. Cambiano esito solo i casi che il giro vuole
      cambiare: i due file nuovi, `rls/test-rls-perimetro-scoperto` 9, `test-veste-revocata-v1` 22 e
      `test-credenziali-porta-v1` 6, rossi prima e verdi dopo. I cinque file caduti per deadlock, perché corsi in
      parallelo, sono verdi da soli in tutti e due i cloni. Gli altri rossi sono uguali prima e dopo.
      ⚠️ Non è la suite intera: quella si corre alla chiusura del brief. Lo scratch non ha i dati di dbdev.
    - Riaperti apposta i privilegi, li richiude il loop, e li richiude da sola la fase `post` intera del provisioning.
    - Il rollback riporta vista, commenti, stime, riga 93 e privilegi dell'app com'erano; poi il forward ripassa.
    - ✅ 2026-12-11 l'apply con Liquibase e i pgTAP su dbdev, verdi (Tid). Dal catalogo di dbdev: sulla tabella e sulle
      due funzioni ha privilegi solo il proprietario, e la vista del presidio ha cinque righe, tutte `DEBITO_DICHIARATO`.

    **I pgTAP.** Nuovi: `config/test-token-postura-app-v1` (6) e `script/test-rows-una-riga-token-e-totp-v1` (2).
    Esteso `rls/test-rls-perimetro-scoperto` (da 8 a 10). Adeguati, perché chiamavano da app le funzioni ora riservate:
    `anagrafiche/test-veste-revocata-v1`, `test-porte-url-principale-v1`, `test-veste-guard-per-azienda-v1`,
    `config/test-credenziale-login-v1`, `test-credenziali-porta-v1`.

    **Guide verificate.** Indietro, aggiornate: `risorse-umane-e-accessi`, `architettura-permessi-e-autorizzazioni`,
    `linee-guida-sql` §11.8; le pagine manuali `vw_rls_perimetro_scoperto`, `rls_perimetro_debito`, `token_monouso`,
    `fn_azzera_tentativi_credenziale`. Coerenti: `architettura-multi-face-auth`, le pagine `identita_digitali`,
    `fn_stato_veste`, `trgfn_identita_digitali_guard_revoca_dal_verbo`. Le altre di `guide_coinvolte.py` vengono dagli
    oggetti nominati nel loop e nel provisioning: non descrivono né il token né le due funzioni. Nessuna contraddetta.

    **Al team BE/FE:** niente da fare. Una lettura o una scrittura diretta di `config.token_monouso`, o una chiamata
    diretta alle due funzioni, dopo l'apply risponde permesso negato.

    **I file:** i cinque changeSet; `rls_perimetro_debito.csv`; il loop `20260205-41` e `provision_zeroerp.sql`; i due
    pgTAP nuovi e i sette toccati; le guide e le pagine qui sopra e quelle della verifica; questo brief e `PROJECT_CONTEXT`; dopo l'apply, la doc
    auto-generata.

    **La `/verifica-db` del giro 2** (sessione nuova, 2026-12-11). Nessun difetto nei cinque changeSet, nel loop e nel
    provisioning. Corretti:
    - il valore reso da `anagrafiche.fn_togli_revoca_veste` (`true` se ha tolto il segno, `false` se non c'era) non lo
      provava più nessun test, perché il caso 22 di `test-veste-revocata-v1` è diventato un caso di postura: lo prova
      il caso 10 di `script/test-fn-riattiva-utente-tecnico`, che gira da proprietario (da 10 a 11 casi);
    - l'elenco in testa a `test-veste-revocata-v1` (il caso 20) diceva ancora l'esito vecchio;
    - due documenti che `guide_coinvolte.py` non trova, rimasti al criterio vecchio del presidio: `trappole` e
      `mappa-concentrica`; `linee-guida-sql` §13.7 non nominava i presidi di `ROWS 1`;
    - in questo brief il giro 2 stava in mezzo al passaggio BE, e la `/verifica` del 2026-12-10 sembrava la sua.

    Le prove rifatte: i cinque changeSet con `prova_changeset.py`; su un clone usa-e-getta dello scratch, 79 file pgTAP
    che toccano token, vesti, credenziali, secondo fattore, postura e presidio RLS, prima e dopo, ognuno col suo
    ruolo: nessun rosso dopo il giro. I privilegi riaperti apposta li richiudono il loop e, da sola, la fase `post` del provisioning.
    Il rollback di `-56` … `-59` riporta vista, commenti e stime com'erano.

    ⚠️ **Restano a 6** le righe del debito in `mappa-concentrica`, `qualita-db-indicatori` e
    `migliorie-generali-da-test-valutazione`, con la nota «resta da togliere all'app la scrittura diretta» sul token:
    sono misure datate 2026-12-10, e si riscrivono alla prossima rilettura (il seed ne ha cinque).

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
    ([database-che-resta-veloce](../../../guide/database-che-resta-veloce.md)).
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

**R-F-2 e R-F-1, la costruzione** (sessione DB, 2026-12-08; via di Tid, «il primo numero disponibile»: `20261208-18`).
Scritti e provati sullo scratch; aspettano `/verifica-db`, poi l'apply.
- **Il conto è lo stesso del cancello, e ora si legge invece di ricalcolarlo** (Q-RF-0 (a), Tid, 2026-12-08). La
  testata nasce col conto di `vendite.fn_build_fattura_key`, che lo prende da `vendite.fn_resolve_registro_documento`:
  `COALESCE(parent_account_id, id)` del conto della riga. La vista dei gruppi la riscriveva (una copia
  preesistente). Ora `vw_dash_competenza_attivita` espone in coda `ba_fatturazione_id`, **il conto della fattura:
  quella che c'è, o quella che nascerà** (riga fatturata: `fatture.billing_account_id`; riga non ancora fatturata:
  il conto del risolutore, che la base chiama già), e la vista dei gruppi lo legge e lo mette nella grana. Un gruppo
  fatturato su due conti (il padre cambiato fra due fatture: `parent_account_id` non è bloccato) esce su **due
  righe** (scelta (a)); prima nominava il padre di adesso. Sui gruppi da emettere la grana non cambia.
- **`20261208-18-update-vw-dash-competenza-conto-fatturazione-e-soggetto-da-verificare`** (`20_code/vendite`):
  prima la vista base, poi quella dei gruppi, `CREATE OR REPLACE` col corpo vivo, `security_invoker` ripetuto. Il motivo `SOGGETTO_DA_VERIFICARE` (chiave
  `vendite.emissione.blocco_reason.soggetto_da_verificare`) e `emissione_blocco_soggetto_id` in coda. **Vince
  `TRATTENUTO_DA_LOTTO`**, il bersaglio del soggetto si scrive comunque. **Solo in `DA_EMETTERE`**, come il trattenuto
  (che lo è per costruzione, e il 15-quinquies di `test-vw-dash-competenza-v1` lo presidia): `DA_APPROVARE` non è
  ancora emissione, `EMESSA_NON_FATTURATA` ha la fattura nel lotto e lo step dice il suo errore. Il BB si chiama solo
  sui gruppi `DA_EMETTERE`. `COMMENT` della vista e delle cinque colonne del blocco (prima nessuna lo aveva), e quello
  del BB, che ha un lettore in più.
- **pgTAP nuovo** `vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1` (8): libero; segnato (motivo,
  chiave, bersaglio); `DA_APPROVARE` dello stesso cliente vuoto; verificato col verbo, vuoto; trattenuto e segnato
  (vince il lotto, il bersaglio resta, il lotto è quello); conto figlio (il conto di fatturazione è il padre, motivo e
  bersaglio ci sono). 8/8 sullo scratch con l'estratto, nessuno skip; senza, si ferma sulla colonna che non c'è.
  ⚠️ **Limite dichiarato** (in testa al file): il caso che distingue padre e figlio vuole due soggetti diversi, e il
  modello lo ammette solo con lo stesso identificativo fiscale in due stati
  (`anagrafiche.trgfn_billing_account_guard_normalize`). I builder non lo costruiscono:
  `dbops.fn_pgtap_crea_soggetto_pg` fuori dall'Italia si ferma sulla forma giuridica, `dbops.fn_pgtap_crea_soggetto_pf`
  non ha un privato per gli altri stati (provati il 2026-12-08, AT, DE, FR, SM). Il test 8 attraversa il ramo del padre
  sullo stesso soggetto.
- **pgTAP, i casi della scelta (a)** (9, 10, nello stesso file, ora 10): il gruppo fatturato su due fatture, la
  prima al padre e la seconda al conto dopo che il padre è stato tolto, esce su due righe coi due conti delle
  fatture; il gruppo da emettere prende il conto del risolutore. 10/10; col mutante (la vista che ricalcola il padre
  di adesso) il 9 è rosso.
- ⛔ **Il rosso trovato: `rls/test-rls-viste-security-invoker` 2** («nessuna vista che tocca dati in RLS gira come
  DEFINER»): `vendite.vw_dash_competenza_gruppi`. Non viene dalla scelta (a): la vista chiama il BB del soggetto da
  verificare, che è `SECURITY DEFINER` e legge `billing_account` (RLS), e il presidio tratta una DEFINER sul cammino
  come un anello spento. C'era già nella prima stesura di R-F-2, e il pgTAP non era stato lanciato. **Q-RF-1** a Tid
  (chat, 2026-12-08): la regola in un nucleo `SECURITY INVOKER` `BEGIN ATOMIC`, che la vista chiama; il BB DEFINER
  dei freni diventa la porta che chiama il nucleo, con lo stesso comportamento di oggi. ✅ **Deciso sì** da Tid il
  2026-12-08 sera; il changeSet è nuovo, dopo `-18` (§«La seconda analisi critica»).
- **I vicini con l'estratto**, uguali senza e con: `test-vw-dash-competenza-v1` 23/23, `-gruppi-v1` 8/8,
  `-gruppi-cliente-v1` 8/8, `-gruppi-riferimento-sorgente-v1` 6/6, `test-viste-dash-emittente-v1` 11/11,
  `test-documento-trattenuto-da-lotto-v1` 6/6, `test-registro-documento-previsto-v1` 11/11, `test-motivo-non-fatturata-v1` 20/20, `rls/test-rls-viste-fattura-invarianza` 5/5, `test-annulla-commessa-attivita-v1` 28/28, `test-commessa-pronta-fatturazione-v1` 7/7, `test-fn-list-commessa-attivita-provenienza-v1` 30/30; rossi preesistenti e invariati (la prova gira come proprietario):
  `ui/test-lista-competenza-gruppi-colonna-emittente-v1` 1, `anagrafiche/test-soggetto-da-verificare-v1` 3,
  `dbops/test-viste-app-solo-select-v1` 2. Cancelli verdi: `comment_al_presente`, `forme_changeset`,
  `sql_letterali`, `pgtap_preambolo`, `pgtap_testo_catalogo`, licenza.
- **Prestazioni** (dbdev, come `zeroerp_app`, contesto operatore, `ROLLBACK`; la vista nuova come vista temporanea):
  stesso piano, 164 ms contro 163 ms su 88 gruppi; `EXCEPT ALL` nei due versi fra vecchia e nuova, fuori dal motivo
  nuovo: zero righe. Fatto datato 2026-12-08: su dbdev nessun gruppo ha oggi un soggetto da verificare, quindi la
  misura dice il costo della chiamata, non il ramo acceso (quello lo prova il pgTAP).
- **Garanzia ritirata**: «`emissione_blocco_reason` vuol dire trattenuto da un lotto». Lettori lato DB (`pg_depend`,
  `prosrc`, pgTAP, CSV di `80_data`): nessuna vista ne dipende; `fn_build_gruppo_fatturabile_key` e
  `fn_riferimento_gruppo_fatturabile` nominano la vista solo nei commenti; nessun CSV la nomina; i pgTAP che leggono
  il motivo sono i 15-bis, 15-quater e 15-quinquies di `test-vw-dash-competenza-v1`, che restano veri (il primo
  legge un trattenuto, il secondo un lotto annullato su un cliente verificato, il terzo vuole il motivo solo in
  `DA_EMETTERE`). La lista `ui` «vendite.dash_competenza_gruppi» non porta colonne del blocco.
- **R-F-1**: `dbzero/script/manual/fn_check_fattura_emettibile.md` riscritta coi due motivi, il soggetto per primo,
  allineata al `COMMENT`; il «Vedi anche» col BB e col cruscotto; il presidio anche del primo motivo. Pagina della
  vista (`dbzero/vendite/manual/vw_dash_competenza_gruppi.md`): la sezione «Perché un gruppo non si emette adesso».
- **Guide** (`scripts/guide_coinvolte.py`, prima e sul diff): `iva-risolutore-di-riga` coerente (parla della sola
  riga senza IVA, che il cruscotto non annuncia per Q-F-1); `fatturazione` coerente sul cancello;
  `soggetti-e-ruoli-anagrafici` («Il soggetto da verificare») coerente. **Guida indietro, col passo FE**:
  `cruscotti-fatturazione` §7.5 «Quando qualcosa si ferma» non racconta nessuno dei due motivi della riga (il
  trattenuto mancava già), e `fatturazione` e `soggetti-e-ruoli-anagrafici` possono dire che il cruscotto annuncia il
  soggetto prima del giro. Sono comportamento a video, che oggi non c'è: si scrivono quando il FE lo mostra (sotto).
  Le altre guide che lo script elenca sul diff le porta il nome degli oggetti delle fixture e delle pagine, non il
  comportamento.
- **Al team BE/FE, dopo l'apply** (chi va per primo: il DB). `VenditeRepository` proietta
  `emissione_blocco_soggetto_id` e aggiorna il commento del motivo. `DashboardCompetenzaView.vue`: `motivoTrattenuto`,
  `isGruppoPrendibile` e il kebab distinguono i due motivi; il bersaglio del soggetto porta alla scheda (dove sta
  «Verifica»), anche quando il motivo che vince è il trattenuto; la riga resta non prendibile. La chiave
  `vendite.emissione.blocco_reason.soggetto_da_verificare` nei due locales: `check_i18n_keys` non la vede (sta in un
  `CASE`, linee-guida-sql §12.3), quindi l'elenco è il `COMMENT` della colonna. Censite i lettori di
  `emissione_blocco_reason` che contano su «trattenuto», oltre ai due noti. Poi le tre guide del punto sopra.

**Il nucleo INVOKER, la costruzione** (sessione DB, 2026-12-09; Q-RF-1 ✅; via di Tid, «primo progressivo libero
`-51`»). Scritti e provati sullo scratch; aspettano `/verifica-db`, poi l'apply.
- **`20261208-51-create-fn-soggetto-da-verificare-del-billing-account-visibile`** (`20_code/anagrafiche`). Il nucleo
  `anagrafiche.fn_soggetto_da_verificare_del_billing_account_visibile`, `LANGUAGE sql`, `STABLE`, `SECURITY INVOKER`,
  `BEGIN ATOMIC`, col corpo del BB; firma e risultato in `%TYPE`. La porta,
  `anagrafiche.fn_soggetto_da_verificare_del_billing_account`, `CREATE OR REPLACE` con gli attributi vivi (DEFINER,
  `STABLE`, `search_path`, `COST` e `PARALLEL` di default) e il corpo che chiama il nucleo: la regola ha un corpo solo.
  Dentro la porta il nucleo legge come il proprietario, quindi per il cancello e lo step non cambia niente. `COMMENT`
  delle due. Rollback: la porta col corpo di prima, il suo `COMMENT`, il `DROP` del nucleo (firme in `%TYPE`).
- **`20261208-52-update-vw-dash-competenza-gruppi-soggetto-da-verificare-dal-nucleo`** (`20_code/vendite`). La vista
  dei gruppi chiama il nucleo invece della porta, e cambia solo quella chiamata. Il corpo è quello di `-18`, verificato
  uguale al vivo: una vista temporanea dallo YAML contro la vista viva di dbdev, `pg_get_viewdef` uguali, in
  `ROLLBACK`. `security_invoker` ripetuto, e `COMMENT` riscritti della vista e di `emissione_blocco_soggetto_id`.
  Rollback: il corpo e i `COMMENT` di `-18`.
- **pgTAP.** `anagrafiche/test-soggetto-da-verificare-v1` (ora 23):
  - 3: il nucleo è `STABLE` INVOKER;
  - 3-bis: in `pg_depend`, per OID, la porta dipende solo dal nucleo;
  - 12-bis: per l'operatore dell'altra azienda il nucleo tace sul conto e la porta no; da proprietario c'è lo `skip`
    motivato.

  `vendite/test-vw-dash-competenza-gruppi-soggetto-da-verificare-v1` (ora 11):
  - 11: in `pg_depend` la vista chiama il nucleo e non la porta.
- **La prova** (`prova_changeset.py`, scratch, 2026-12-09):
  - `rls/test-rls-viste-security-invoker` è 6/7 senza l'estratto e 7/7 con: il rosso del merge di `-18` si chiude;
  - `-gruppi-soggetto-da-verificare-v1` 11/11;
  - i vicini sono uguali senza e con l'estratto: `test-vw-dash-competenza-v1` 23/23, `-gruppi-v1` 8/8,
    `-gruppi-cliente-v1` 8/8, `-gruppi-riferimento-sorgente-v1` 6/6, `test-documento-trattenuto-da-lotto-v1` 6/6,
    `rls/test-rls-viste-fattura-invarianza` 5/5;
  - `anagrafiche/test-soggetto-da-verificare-v1` con l'estratto: 20 ok e i tre rossi del runner owner (4, 7, 19,
    dichiarati nel file: il guard esenta il proprietario). Senza l'estratto il file si ferma al 3, perché il nucleo
    non c'è, e la prova li segna «nuovi»: non lo sono.

  Con un changeSet di simulazione nello scratchpad:
  - firma e risultato della porta restano byte-identici al vivo (`p_billing_account_id bigint` → `uuid`): una
    funzione sola, nessun overload;
  - i due rollback rimettono la porta e tolgono il nucleo.

  Cancelli verdi: `comment_al_presente`, `forme_changeset`, `sql_letterali`, `run_on_change`, `precondition_seed`,
  `timestamp_senza_fuso`, `grant_ruolo_batch`, `ddl_su_trigger_automazione`, `pgtap_preambolo`,
  `pgtap_testo_catalogo`.
  La precondition di `-52` sul nucleo legge 0 sullo scratch: la prova la legge prima di `-51`, e all'apply la trova
  dopo.
- ⚠️ **Limite della prova, il 12-bis.** Da proprietario non si può fare `SET ROLE zeroerp_app`. Con
  `FORCE ROW LEVEL SECURITY` su `billing_account`, in una copia del test nello scratchpad, il nucleo tace: è la metà
  provata. Il `FORCE` però colpisce anche la porta DEFINER del proprietario, quindi la metà «la porta risponde» si
  vede solo col runner app, dopo l'apply.
- **Il perimetro, sul modello** (riverificato il 2026-12-09 sul catalogo di dbdev). Fra le tre tabelle del nucleo
  solo `billing_account` è in RLS: l'operatore vede un billing account se l'azienda a cui è collegato
  (`script.fn_get_ba_emittente_sr_id`) è nel suo scope. Il cruscotto filtra le righe sull'azienda della **commessa**,
  e la catena fra le due azienda è chiusa da due guard:
  - l'azienda della commessa è quella del suo billing account: `vendite.trgfn_commesse_guard_emittente_ba`, e il
    `COMMENT` di `vendite.commesse.emittente_soggetto_ruolo_id`;
  - padre e figlio stanno nella stessa azienda: `anagrafiche.fn_guard_albero_ba_emittente`
    (`E_ALBERO_EMITTENTE_MISTO`), montato su `billing_account` e su `emittenti_fiscali_billing_account`.

  Lo scope nullo vale «tutto» in tutti e due i posti (`script.fn_scope_ef_perimetro`). Quindi chi vede la riga vede
  anche il billing account di fatturazione, e il nucleo risponde come il cancello: **nessuna divergenza**.
  ⚠️ **Q-RF-1-bis, ritirata** il 2026-12-09. La prima stesura diceva che «nessun guard vieta un padre collegato a
  un'altra azienda»: aveva letto solo `trgfn_billing_account_guard_normalize` e `fn_check_ba_padre`, e non il guard
  dell'albero. Il 12-bis resta: prova il nucleo su un operatore di un'altra azienda, che però la riga del cruscotto
  non la vede proprio.
- **Prestazioni**: l'`EXPLAIN` come app si rifà dopo l'apply. La sessione DB non ha le credenziali di `zeroerp_app`
  su dbdev. La misura del 2026-12-08 è della chiamata DEFINER.
  ✅ **Rifatto il 2026-12-09 dal team BE/FE**, dopo l'apply: shell del backend (`./manage-env.sh shell`, connessione
  `zeroerp_app` su dbdev), contesto di un operatore vero con le variabili di sessione che il backend imposta a ogni
  richiesta, `EXPLAIN (ANALYZE)` su `vendite.vw_dash_competenza_gruppi` ripetuto, la prima corsa scartata.
  Misura datata (dbdev, 2026-12-09, due operatori): l'amministratore, 426 gruppi nel mese, circa 760 ms la vista e
  circa +75 ms il nucleo; un operatore normale, 49 gruppi, circa 125 ms e circa +55 ms. Il nucleo gira una volta
  per riga e il piano non degenera: per R-F-2 la verifica è chiusa.
  Fuori da questo brief, e preesistenti: `vendite.attivita_fatturabili` letta per intero una volta per gruppo (il
  pianificatore stima una riga dove ce ne sono centinaia: circa 220 ms su 426 gruppi) e
  `script.fn_sorgente_documento` (circa 145 ms).
  **Analisi della sessione DB** (2026-12-09, su richiesta di Tid; dbdev da owner con `FORCE ROW LEVEL SECURITY` sulle
  nove tabelle sotto policy che la vista legge, in transazioni annullate: la sessione DB non ha le credenziali
  dell'app, e con il `FORCE` anche i risolutori `SECURITY DEFINER` subiscono la policy, quindi i tempi assoluti sono
  gonfiati; i gruppi coincidono con quelli del BE, 426 e 49):
  - **La causa è la forma della policy, non il cruscotto.** Nella forma standard (§10.3)
    `current_setting('app.ruolo_applicativo', true) = 'OPERATORE'` sta nella policy come confronto nudo: il
    pianificatore lo stima come un'uguaglianza qualunque (0,5%) **su ogni riga**, per la funzione di scope un terzo.
    Ogni tabella sotto policy risulta stimata a ~0,2% delle righe: `vendite.commesse` 1 contro 599,
    `commesse_attivita` 3 contro 1672, `attivita_fatturabili` 1 contro 65. Con le commesse del mese stimate a 1, il
    pianificatore mette `attivita_fatturabili` dentro un ciclo annidato senza l'indice
    (`uq_attivita_fatturabili_commessa_attivita` esiste, e la condizione di join è leakproof): la rilegge per ogni
    gruppo, e la policy chiama il risolutore dell'emittente per ogni sua riga (27.690 chiamate per 426 gruppi; a
    ~0,007 ms l'una sono i ~200 ms del BE). Vale per 209 policy su 186 tabelle.
  - **La cura provata**: il test di ruolo in una sottoquery scalare, `(SELECT current_setting('app.ruolo_applicativo',
    true) = 'OPERATORE')`, che PostgreSQL calcola una volta (InitPlan), come il perimetro. Su una tabella temporanea
    la stima passa da 1 a 100 righe su 599 (resta il terzo della funzione di scope). Riscritte così le policy delle
    nove tabelle, in transazione annullata: `attivita_fatturabili` si legge per indice, una volta per gruppo a
    chiave; tid da ~4,1 s a ~0,64 s nell'emulazione; le righe della vista identiche (`EXCEPT ALL` nei due versi a
    zero, 1240 e 88 righe). La semantica non cambia: il valore del GUC è lo stesso per tutta l'istruzione.
  - **`script.fn_sorgente_documento` non è un difetto di forma**: cerca il documento del gruppo con un `EXECUTE`
    dinamico (sorgente polimorfa), una volta per gruppo, ~0,12 ms l'una nell'emulazione. Costo lineare, per riga
    perché ogni gruppo ha la sua sorgente; nessun ciclo che rifà lo stesso lavoro.
  - **Il seguito sta in un brief suo** (Tid, 2026-12-09: «sì, apri il brief»):
    [brief-db-policy-test-di-ruolo-una-volta-per-istruzione](brief-db-policy-test-di-ruolo-una-volta-per-istruzione.md).
    Non è un lavoro di questo brief, e non ne blocca nessun passo.
- **Pagine**: `dbzero/vendite/manual/vw_dash_competenza_gruppi.md` («Il nucleo, non la porta» e il prezzo del
  perimetro; il «Vedi anche» col nucleo e la porta); `dbzero/script/manual/fn_check_fattura_emettibile.md` (il
  cancello entra dalla porta, il cruscotto legge il nucleo). Il link al nucleo vive dopo la rigenerazione della doc.
- **Guide** (`scripts/guide_coinvolte.py` sui file del giro). Nessuna guida nomina il BB, né la porta né il nucleo,
  che sono un dettaglio interno della regola. Guide lette:
  - `soggetti-e-ruoli-anagrafici` e `fatturazione`: coerenti, raccontano il cancello e il cruscotto, non chi chiama
    cosa;
  - `cruscotti-fatturazione` §7.5: resta indietro come già scritto, col passo FE.

  Le altre che lo script elenca le porta il nome degli oggetti delle fixture.

**R-F-2 a video, il BE/FE** (sessione BE/FE, 2026-12-09, verificato con `/verifica` e committato).
- **BE.** `VenditeRepository.list_dash_competenza_gruppi` proietta `emissione_blocco_soggetto_id` (in coda, l'uuid
  come stringa) e `DashCompetenzaGruppoRow` lo dichiara; i commenti del motivo dicono i due motivi.
- **I totali, Q-RF-3** (a Tid, 2026-12-09): il riepilogo della lista toglieva ogni riga con un motivo e la chiamava
  «trattenuti». Col motivo nuovo avrebbe tolto anche i clienti da verificare, mentre la card «Da emettere»
  (`vw_dash_competenza_mensile`) toglie solo i trattenuti: le due cifre tornavano diverse, il difetto corretto il
  2026-09-09. ✅ **Decisa: solo i trattenuti.** Il riepilogo legge il trattenuto dal suo bersaglio
  (`emissione_blocco_lotto_id IS NULL`), non dal motivo, e senza scrivere nel BE il codice del motivo. Il gruppo col
  cliente da verificare resta lavoro da emettere, come lo conta la card e come lo prende il giro di massa (Q-F-2 (a)).
  Era il lettore di `emissione_blocco_reason` che contava su «trattenuto», oltre ai due noti: il censimento della
  garanzia ritirata non ne ha trovati altri nel BE/FE (`types.py`, il repository, la vista Vue, i test).
- **FE** (`DashboardCompetenzaView.vue`): il motivo si legge per qualunque codice (`motivoBloccoEmissione`); il segno
  del lotto si accende sul **bersaglio** del lotto e non sul motivo (col solo cliente da verificare compariva il segno
  del lotto); il segno del soggetto (`MANAGE_ICONS.SOGGETTO`) si accende su `emissione_blocco_soggetto_id`, anche
  quando vince il lotto, col tooltip del suo motivo; la riga non si prende e il kebab spegne «Fattura questo» col
  motivo. La chiave `vendite.emissione.blocco_reason.soggetto_da_verificare` nei due locales.
- **Il bersaglio del soggetto, Q-RF-2** (a Tid, 2026-12-09). Il BB dei bersagli (`core/bersagli.js`) apre solo i tipi
  di `config.tipi_entita`, e `SOGGETTO` lì non c'è. ✅ **Decisa: riga DB, poi FE.** Il FE aggiunge la destinazione
  dopo l'apply (rotta `anagrafiche-soggetti`, `?open=<uuid>`, forma `UUID`, area `anagrafiche`), e il gesto compare
  accanto al segno del soggetto.
- **Richiesta al team DB, R-F-3** (chi va per primo: il DB): la riga `SOGGETTO` nel CSV di `config.tipi_entita`
  (`80_data/sql/config/tipi_entita.csv`), etichetta `config.tipi_entita.soggetto`, `key_selector` `id` (l'uuid),
  `modo_risoluzione_emittente` vuoto come `RICEVUTA` (il soggetto non è di un'azienda), non sorgente. Con la riga, la
  chiave `config.tipi_entita.soggetto` nei due locales la aggiunge il FE nello stesso giro della destinazione.
  Da verificare dalla sessione DB: chi legge il catalogo (il giornale, `dbops.vw_bersagli_non_dichiarati`, il lookup
  `lookupTipiEntita`) e se un tipo senza risoluzione dell'emittente ci entra senza altro.
  - **La lettura della sessione DB** (`/arrivi-be`, 2026-12-09, prima dello sviluppo). Completa una decisione, non
    la revoca: `brief-db-bersaglio-errore` (T-1c, archiviato) scelse «aggiungere un tipo è un seed», uno alla volta,
    e nominava `SOGGETTO`; `brief-db-spegnimento-del-soggetto` lasciò `E_SOGGETTO_NO_CONTATTI` senza bersaglio
    perché la riga mancava. `key_selector` `id` è giusto (`anagrafiche.soggetti.id` è l'uuid). Il modo vuoto è
    «non giornalabile» per `vendite.trgfn_event_log_deriva_scope` e `chk_tipi_entita_modo` lo ammette. Guide:
    `sorgente-polimorfa` coerente (la chiave di `tipi_entita` è quella con cui si apre a video);
    `catalogo/_note-partizioni` coerente (la FK delle note accetta il codice, il routing rifiuta un soggetto senza
    partizione: voluto, e nessuna nota sul soggetto è prevista).
  - **Q-RF3-1** ✅ (Tid, 2026-12-09: `anagrafiche.soggetti`): la richiesta tace la colonna `tabella`. Il COMMENT della tabella la vuole quando il tipo
    ha una tabella sola (come `ARTICOLO`, `FLUSSO`); **proposta:** `anagrafiche.soggetti`, provata con
    `chk_tipi_entita_tabella_forma`, `uq_tipi_entita_tabella` e `chk_tipi_entita_tabella_non_sorgente`.
  - Fuori perimetro, residuo: con la riga, `E_SOGGETTO_NO_CONTATTI` ed `E_FORNITORE_NON_ATTIVO` potrebbero avere un
    bersaglio; il bersaglio resta opt-in per codice (T-5b), la riga da sola non ne accende nessuno.
  - **R-F-3, la costruzione** (sessione DB, 2026-12-09, scritto e provato sullo scratch; aspetta `/verifica-db`).
    Nessun changeSet: la riga si appende al CSV, e il mirror `20260822-55` (`runOnChange`, `ANY`) la carica (§11.2
    delle linee guida). La riga: `SOGGETTO`, `config.tipi_entita.soggetto`, modo `NULL`, `key_selector` `id`, non
    sorgente, `tabella` `anagrafiche.soggetti`, con la nota.
    - ⚠️ **Effetto in più, voluto dal disegno**: `script.fn_bersaglio_di_riga` legge `tabella`, quindi i rifiuti dei
      guard ATTIVO verso un soggetto (`E_ATTIVO_PADRE_NON_ATTIVO`, `E_CATALOGO_OBSOLETO_NUOVA_ISTANZA` dai require
      montati sulle FK verso `anagrafiche.soggetti`) portano da ora il bersaglio `SOGGETTO`. È il contratto del BB
      (S-BE-1: il bersaglio del padre quando il catalogo ne dichiara la tabella). Nessun pgTAP asserisce l'assenza di
      bersaglio su un rifiuto verso un soggetto (censiti i pgTAP che nominano bersaglio e soggetto). Al team BE/FE:
      la destinazione `SOGGETTO` del FE vale anche per questi rifiuti, non solo per il cruscotto.
    - **pgTAP**: `dbops/test-bersaglio-guard-attivo-v1` 22 (nuovo, plan 22): `fn_bersaglio_di_riga` su
      `anagrafiche.soggetti` dà `SOGGETTO` con la chiave uuid. I presidi 3 e 4 dello stesso file coprono già la riga
      (la colonna chiave esiste; `anagrafiche.soggetti` non è la `target_table` di una sorgente).
    - **Prova** (`prova_changeset.py`, mirror SIMULATO con un `INSERT … ON CONFLICT` generato dal CSV, il caricatore
      non è provato): `test-bersaglio-guard-attivo-v1` 21 ok / 1 not ok senza la riga (il 22, il rosso voluto) → 22/22
      con; invariati e verdi `test-vw-bersagli-non-dichiarati` 4/4, `test-grammatica-catalogo-sorgenti-entita-v1` 9/9,
      `test-grammatica-note-target-tipo-v1` 10/10, `test-costanti-catalogo-citate-dal-codice-v1` 6/6,
      `test-giornale-registri-catalogo-v1` 13/13. Catalogo identico prima e dopo.
    - **Guide** (`guide_coinvolte.py` sul CSV e sul pgTAP): `automazione-db` coerente (descrive il bersaglio del
      require dal catalogo, senza elenco dei tipi); `cruscotti-fatturazione` §7.5 e `soggetti-e-ruoli-anagrafici`
      coerenti (il pulsante lo scriverà il FE con la destinazione); `sorgente-polimorfa` e
      `catalogo/_note-partizioni` coerenti (sopra). Le altre che lo script elenca le porta il testo delle note del CSV.
      Doc auto-generata: la struttura di `config.tipi_entita` non cambia, niente da rigenerare.
    - **Dopo l'apply** (team BE/FE): la destinazione `SOGGETTO` in `core/bersagli.js` (rotta `anagrafiche-soggetti`,
      `?open=<uuid>`) e la chiave `config.tipi_entita.soggetto` nei due locales.
- **Test**: `test_dashboard_competenza_service` 24-novies-ter (il mapping del soggetto) e il 24-novies-bis con il
  campo nuovo; `tests/db/test_riepilogo_esclude_trattenuti` 2, sul DB vero (il cliente reso da verificare accende il
  motivo e resta nei totali; il mutante col filtro sul motivo è rosso). 82 verdi. Il cruscotto non ha uno spec FE:
  eslint, oxlint e `check_i18n_keys` puliti.
- **Guide**: `cruscotti-fatturazione` §7.5 (i due motivi della riga, i totali; «Vedi anche» con
  `vw_dash_competenza_gruppi`), `fatturazione` (il cancello: il primo motivo il cruscotto lo annuncia),
  `soggetti-e-ruoli-anagrafici` («Il soggetto da verificare»): erano indietro, aggiornate. Manuale
  `api_dashboard_competenza` (i campi del blocco, i totali).
- **`/verifica`** (2026-12-09, sessione di revisione): nessun bug di comportamento. Il filtro dei totali sul lotto
  equivale al trattenuto (`vw_commesse_attivita_emittibilita`: la lista dei lotti è NULL esattamente fuori da
  `TRATTENUTA`) ed è il criterio della card (`emissione_trattenuta`); nessun altro lettore del motivo nel BE/FE.
  Corretti due ritardi di documentazione: il manuale API diceva i totali calcolati da
  `vw_dash_competenza_gruppi_riepilogo`, ritirata il 2026-09-09 (`20260909-64`), e non nominava
  `ultimo_lotto_id` / `_stato` / `_pre_fiscale` né i campi delle facet `tipi` e `registri`; il commento del
  verdetto nel repository diceva ancora un solo motivo. Lo schema OpenAPI dell'endpoint dichiara le righe come
  dizionari: niente da allineare. 82 test verdi (DB vero compreso, nessuno saltato), ruff, eslint,
  `check_i18n_keys`, `check_classi_morte` puliti. Non rilanciato il mutante del test 2. Resta una costante FE
  (`MOTIVO_SOGGETTO_DA_VERIFICARE`) che ripete codice e chiave del `CASE` della vista: si toglie se i motivi
  diventano un catalogo a DB.

**G. Dopo il vostro passaggio il DB ritira** (Q-L9-2, il passo 8 della testata). Il BE dice quando è passato:
la firma vecchia di `anagrafiche.fn_invita_veste` (quattro argomenti, la credenziale; dopo 11); il ponte del JSON
del token, cioè il trigger `a01`, la funzione e `chk_token_monouso_veste_come_meta`, con la chiave che esce dalle
righe (dopo 13); l'`EXECUTE` dell'app su `anagrafiche.fn_accendi_veste` (dopo 12). Poi `activate-shop`, lo stub
`shop/register/check-email/` e la chiusura dell'`INSERT` dell'app sulle vesti.

✅ **Il BE è passato** (2026-12-10, censiti `backend/` e `frontend/`, test compresi):
- **la firma vecchia di `fn_invita_veste`**: nessun chiamante; `PortaleRepository.invita_veste` usa quella con l'email,
  a parametri nominati;
- **il ponte del JSON**: il runtime scrive la colonna dal 2026-12-07. Restava un test che scriveva la veste nel meta,
  `test_operatore_altre_vesti_db` (D-5): al ritiro del ponte sarebbe diventato rosso in CI. Corretto;
- **`fn_accendi_veste`**: nessun chiamante; l'invito si accetta con `fn_accetta_invito_veste`;
- **l'`INSERT` sulle vesti**: nessuna istruzione nel BE; le vesti nascono dai verbi.

Prove sul DB vero: 39 test verdi (operatore con altre vesti, token della veste, invito del portale, iscrizione).
✅ **Q-RT-2, il via di Tid il 2026-12-10**, e il lato BE è fatto lo stesso giorno: cancellati i due stub con le rotte, il
loro helper e i test, e la proposta SQL; allineati guida, manuale, catalogo BB. Le due rotte ora rispondono 404.
**Al team DB:** i tre oggetti, l'`INSERT` dell'app sulle vesti, ed `E_SHOP_NON_DISPONIBILE` dai CSV (codice e
messaggio): nessuno lo emette più. Il BE tiene la voce in `error_ui_overrides` e nei ripieghi generati finché il
codice è nel catalogo, e la toglie rigenerando dopo l'apply. Il testo della domanda, com'era: il via ai ritiri. Lato DB i tre oggetti e l'`INSERT` dell'app. Lato BE si cancellano i due stub
(`ProfileActivateShopView`, `ShopRegisterCheckEmailView`, il loro helper e i loro test), che nessuna pagina chiama, e
`db-proposals/PROPOSTA_seed_email_invito_shop.sql`; poi la guida `architettura-multi-face-auth` §8.2, il manuale
`api_invito_portale_shop` e il catalogo BB. `E_SHOP_NON_DISPONIBILE` resta senza chi lo emette: il DB lo toglie dal CSV
dopo il BE. I due lati non si aspettano.
✅ **Il lato DB** è scritto e provato in locale il 2026-12-10, nel giro 1 del punto 26 (`20261210-13`, `-14`, `-16`, `-17`;
§5.15.16, F, «Il giro 1, la costruzione»), verificato e applicato lo stesso giorno, pgTAP verdi, committato.
**Q-RT-1** (al team BE/FE, seconda analisi critica, 2026-12-08 sera): chi compone ancora `INVITO_SHOP`,
`INVITO_SHOP_CROSS`, `INVITO_PORTALE`, `INVITO_PORTALE_CROSS`? Censite i lettori del codice del template, non solo i
file noti. **Proposta:** i template che nessuno compone escono dal CSV con `attivo = false` (riga mista del seed: la
procedura del ritiro di una riga CSV), nello stesso giro degli altri ritiri; quelli ancora composti restano, col
motivo scritto qui.
✅ **Risposta del BE (2026-12-09), censiti i lettori del codice**: il BE compone un template in sette punti
(`codice_template=`), e solo uno porta gli inviti: `InvitoVesteService.spedisci`
(`core/services/invito_veste.py`), con `porta.template` o `porta.template_cross` della porta che riceve. La porta la
sceglie solo `porta_della_veste`, che per `CLIENTE` e `FORNITORE_PORTALE` trova `PORTA_PORTALE`.
- `INVITO_PORTALE`, `INVITO_PORTALE_CROSS`: **composti**. Sono l'invito di ogni veste del portale, cliente compreso.
  Restano.
- `INVITO_SHOP`, `INVITO_SHOP_CROSS`: **nessuno li compone**. `PORTA_SHOP` vive solo per **attivare** i token shop
  già emessi (`shop/api/views_attivazione.py`), e l'attivazione non spedisce email. Le bozze email
  (`email_views` → `EmailOutboxService.prepare_draft`) accettano un codice qualunque dal corpo, ma nessuna pagina FE
  le chiama, e nel FE non compare nessun codice di template. Possono uscire dal CSV con `attivo = false`, nello
  stesso giro degli altri ritiri. Nello stesso giro il BE toglie `template` e `template_cross` da `PORTA_SHOP`, o
  li dichiara non spediti. Restano solo le righe di `gestione-mail` §template, e le proposte in
  `backend/scripts/db-proposals/` (storia).
✅ **Il via di Tid (2026-12-09): si ritirano `INVITO_SHOP` e `INVITO_SHOP_CROSS`.** Il BE è passato lo stesso
giorno (non committato): `PORTA_SHOP` ha `template` e `template_cross` a `None`, e `PortaInvito.invita` è falso.
`emetti` e `spedisci` su quella porta sollevano `ValueError`, e il template lo dà `template_del_flusso`. I **tipi** di
token `INVITO_SHOP` e `ATTIVAZIONE_SHOP_CROSS` restano, perché sono quelli dei link già spediti che `/attivazione-shop`
attiva ancora. Prove: `test_invito_veste` (7c, 8f), `test_template_invito_db` (3: solo lo shop non invita), i test
del portale e dell'attivazione shop, 72 verdi sul DB vero; ruff pulito; mypy locale non lanciato (servono i segreti
dell'ambiente), lo fa la CI. Allineati il manuale `api_invito_portale_shop` (la tabella della porta, la
«Dipendenza DB»), il catalogo BB (`PortaInvito`), le guide `gestione-mail` (la tabella dei template) e
`architettura-multi-face-auth` (i tipi di token).
**Al team DB:** le righe `INVITO_SHOP` e `INVITO_SHOP_CROSS` di `email_template.csv` vanno ad `attivo = false`, con
la procedura del ritiro di una riga mista del seed. Nessun ordine fra i due lati: il BE non le chiede più.
✅ **Fatto** il 2026-12-09, nel giro di R-A-2: le due righe sono intatte, il CSV basta («Il giro DB di R-A-2, la
costruzione», sotto).
`backend/scripts/db-proposals/PROPOSTA_seed_email_invito_shop.sql`, la proposta del seed di allora, è cancellata il
2026-12-10 (ok di Tid).

**Il giro DB del 2026-12-09, la costruzione** (sessione DB, 2026-12-09; scritto e provato sullo scratch, non applicato).

- **R-A-1.** La riga 10 di `config.email_template` (`80_data/sql/config/email_template.csv`), `ISCRIZIONE_CONFERMA`,
  in italiano, senza reparto né tipo di prestazione: è il ripiego di sistema che `config.fn_resolve_email_template`
  trova per codice. Il massimo id era 9 sullo scratch e su dbdev. È una riga mista del seed di primo impianto
  (`dbops.automazione_seed_primo_impianto`, riga 2): il software tiene codice e variabili, l'installazione i testi.
  Variabili `azienda` e `link`, le due che il BE passa oggi (`iscrizione_service`, `TEMPLATE_ISCRIZIONE`): il testo
  dice che il link vale una volta e per un tempo limitato, senza la data. `scadenza` entra se il BE risponde sì a
  Q-RA1-1, nello stesso giro in cui la passa. Il file è in CRLF dalla nascita, e la riga nuova lo segue.
  Prova: la riga simulata, `config/test-fn-resolve-email-template` 12/12, `dbops/test-seed-primo-impianto-software-v1`
  27/27; `config/test-seed-primo-impianto-installazione-v1` e `config/test-posta-solo-disattivazione-v1` danno sullo
  scratch gli stessi rossi con e senza la riga (11 e 3, preesistenti).
- **R-A-3.** `E_ISCRIZIONE_PASSWORD_NON_VALIDA` (`DATO_ERRATO`) in `config.codici_errore`, messaggio 1631 «La password
  scelta non si può usare.», con causa e soluzione. Lo solleva il BE, sul campo `password`, accanto a
  `E_ISCRIZIONE_PASSWORD_MANCANTE`. Il caso 41 di `anagrafiche/test-iscrizione-v1` elenca i dieci codici
  `E_ISCRIZIONE_*`.
- **R-A-4, la riproduzione.** Due casi nuovi in `anagrafiche/test-iscrizione-v1`, con un aiuto
  (`pg_temp.in_una_transazione`) che esegue più istruzioni in una transazione coi vincoli differiti e li fa scattare
  alla fine, come il COMMIT:
  - **43**, domanda e conferma nella stessa transazione: `ok|CONFERMATA`, verde. La diagnosi «il verbo lascia i
    vincoli IMMEDIATE» resta smentita: il confine `_richiesta_nuova` che il BE ha visto nasce dal test del BE, non
    dal verbo.
  - **44**, una domanda con un controllo differito di chi chiama già in coda (una FK `DEFERRABLE INITIALLY
    DEFERRED` violata, che chi chiama sistemerebbe prima del COMMIT): atteso `ok|1`, esce
    `fk_coda_figlia_padre|0`. È il difetto vero: `SET CONSTRAINTS ALL IMMEDIATE` dentro la prova della nascita
    (`fn_registra_iscrizione`, il blocco annullato) fa scattare **tutti** i controlli in coda della transazione, anche
    quelli di chi chiama, e la domanda muore per un vincolo che non è suo.
  - **Q-RA4-1** (a Tid): come la prova smette di toccare i controlli di chi chiama. ✅ **Decisa (a)** da Tid il
    2026-12-09.
    - (a) **proposta**: il verbo nomina i vincoli che fa scattare (`SET CONSTRAINTS <nomi> IMMEDIATE`), quelli
      differiti delle tabelle che la nascita del soggetto scrive, letti dal catalogo e non scritti a mano in una
      lista. I controlli di chi chiama su altre tabelle restano in coda fino al suo COMMIT. Resta un caso: un
      controllo di chi chiama sulle **stesse** tabelle scatta lo stesso, ed è proprio la nascita che il verbo prova;
    - (b) la prova senza `SET CONSTRAINTS`, coi soli controlli immediati: più semplice, ma i guard differiti dei
      soggetti (indirizzi, contatti, dati societari) non parlano più alla domanda, e il rifiuto si sposta alla
      conferma;
    - (c) nessuna correzione: il verbo si dichiara «prima istruzione della sua transazione», e il COMMENT lo dice.
      Scartata come proposta: la regola sta in un commento e non la presidia nessuno.
  - **La correzione** (`20261208-71`, `anagrafiche.fn_registra_iscrizione`; corpo dalla doc auto-generata, firma
    ri-ancorata al `%TYPE`). ⚠️ «Le tabelle della nascita lette dal catalogo», come diceva la proposta, non si può
    fare: le scritture di una plpgsql non stanno in `pg_depend`, e lo schema non basta, perché la nascita scrive
    anche `config.stradario_generale` (`anagrafiche.fn_create_indirizzo`), che ha un controllo differito
    (`plpgsql_show_dependency_tb` sulla catena, dbdev, 2026-12-09). Le tabelle si leggono allora dai conteggi della
    transazione: `pg_stat_xact_all_tables` prima e dopo la nascita; scattano per nome i vincoli differibili delle
    tabelle cresciute, dal lato di chi referenzia e da quello del referenziato (`conrelid`, `confrelid`). Nessuna
    lista da tenere. Con `track_counts` spento i conteggi non ci sono: scattano tutti, come prima (la domanda non
    perde controlli, al più li perde chi chiama). Il caso residuo di (a) resta, voluto. La regola entra nelle
    `linee-guida-trigger` (§«Trigger differiti»).
    Prova sullo scratch, col giro intero: `anagrafiche/test-iscrizione-v1` 48/48 (il 44 verde, il 9, il guard
    differito degli indirizzi, ancora verde), `test-iscrizione-percorsi-v1` 13/13,
    `test-iscrizione-conferme-insieme-v1` 6/6. ⚠️ La stessa corsa ha trovato un rosso dell'8-bis che la prova di
    prima non aveva girato: `dbops/test-character-n-v1` 3 (`script.fn_codice_fiscale_calcolato` ha `p_sesso`
    `character` dal `%TYPE` di `soggetti.sesso`, colonna del registro): la funzione entra nel registro, 8/8.
- **Le richieste al team BE/FE di questo giro** (dopo l'apply; elenco chiuso):
  1. R-A-3: il BE solleva `E_ISCRIZIONE_PASSWORD_NON_VALIDA` sul campo `password` nei tre casi (vuota, diversa
     dalla conferma, rifiutata dalle regole delle password), prima di chiamare `fn_conferma_iscrizione`, al posto di
     `E_ISCRIZIONE_PASSWORD_MANCANTE`, che resta il rifiuto del DB quando la password non arriva.
  2. R-B6-2: la coda e il dettaglio delle domande leggono `anagrafiche.vw_iscrizioni_azioni` (per `iscrizione_id`:
     `approvazione_blocco_reason`/`_key`, `rifiuto_blocco_reason`/`_key`) e ne compongono `can_decidere_*` come per
     `can_verifica_soggetto_*`; le chiavi i18n sono `anagrafiche.iscrizioni.decisione_blocco.altra_azienda` e
     `….non_in_richiesta`. Il livello resta al BE e al verbo, come oggi. Il BE non confronta più l'azienda né lo stato.
  3. R-B6-2: il rifiuto giudica azienda e stato **prima** del motivo: una domanda già decisa senza motivo risponde
     `E_ISCRIZIONE_NON_IN_RICHIESTA`, non più `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO`. Un test del BE che si aspetta
     l'ordine vecchio va corretto.
  4. 8-bis: `SoggettiService.genera_cf` chiama `script.fn_codice_fiscale_calcolato(cognome, nome, data_nascita,
     sesso, comune_id)` e ne traduce i rifiuti (§5.15.17, «8-bis, la costruzione»); il campo del luogo è
     `comune_id`, la colonna del soggetto, non `comune_nascita_id`. Poi ritira `genera_cf_it`.
  5. ⛔ **Prima del commit DB** (chi va per primo: il FE): le tre chiavi che il DB emette entrano in `it.json` e
     `en.json`: `config.tipi_entita.soggetto` (R-F-3), `anagrafiche.iscrizioni.decisione_blocco.altra_azienda` e
     `anagrafiche.iscrizioni.decisione_blocco.non_in_richiesta` (R-B6-2). Senza, `scripts/check_i18n_keys.py`
     (pre-commit e CI) rifiuta il CSV di R-F-3 («chiavi emesse dal DB e assenti dai locales», misurato il 2026-12-09),
     e le due di R-B6-2 dopo la doc rigenerata. La sessione DB non tocca `frontend/`.
- **Guide** (`scripts/guide_coinvolte.py` sugli oggetti del giro, 2026-12-09):
  `architettura-multi-face-auth` — **guida indietro**, aggiornata: il punto 4 della coda (tutte le aziende del
  perimetro, i gesti spenti col motivo, una regola) e la riga dell'email dell'iscrizione;
  `gestione-mail` — **guida indietro**, aggiornata: la tabella dei template di sistema ne diceva 4 su 9, ora li dice
  tutti, `ISCRIZIONE_CONFERMA` compreso; `risorse-umane-e-accessi` — coerente (descrive il flusso, non la regola
  dell'azienda); `soggetti-e-ruoli-anagrafici` — **guida indietro**, aggiornata (§«Il codice proposto», 8-bis);
  `modello-documento-di-vendita`, `anagrafiche/_copia-indirizzo` (`config.azioni_riga`) — coerenti;
  `sorgente-polimorfa`, `catalogo/_note-partizioni` (`config.tipi_entita`) — coerenti (R-F-3).
  **Garanzie ritirate:** nessuna.
- **La verifica del giro DB del 2026-12-09** (`/verifica-db`, sessione nuova, 2026-12-09). Nessun changeSet
  del giro è applicato (né scratch né dbdev): le correzioni stanno nei file.
  - Corpi di `-62`, `-63`, `-67`, `-68`, `-71` confrontati con `pg_get_functiondef` di dbdev: cambia solo ciò
    che le testate dicono; `SET`, volatilità, `SECURITY` ripetuti; i COMMENT di partenza di `-65` e `-70` sono
    quelli vivi.
  - Corretto: il caso **49** di `anagrafiche/test-iscrizione-v1` (plan 49). L'ordine nuovo del rifiuto (una
    domanda già chiusa, senza motivo, dice `E_ISCRIZIONE_NON_IN_RICHIESTA` e non più
    `E_ISCRIZIONE_MOTIVO_OBBLIGATORIO`) era chiesto al BE (richiesta 3) senza un pgTAP che lo costruisse.
  - Corrette, **guida indietro**: `dbops/manual/fn_pgtap_cf_libero` (diceva «il carattere di controllo non si
    calcola, si cerca» sulle 26 lettere, e un corpo fittizio di 676 combinazioni: già indietro dal 28-11);
    `script/manual/fn_valida_codice_fiscale` (descriveva l'algoritmo dentro la funzione, e la coerenza «demandata
    al backend»: riscritta sullo stato attuale); `script/manual/fn_get_ba_nuovo_emittente_sr_id` (tre lettori, ora
    quattro con la check della decisione); `linee-guida-trigger` §«Trigger differiti» (il nome di
    `SET CONSTRAINTS` vale per lo schema: un omonimo di chi chiama nello stesso schema scatta anche lui, un
    controllo in più e non uno in meno; nessun vincolo differibile omonimo sullo stesso schema su dbdev,
    2026-12-09).
  - Guide che `guide_coinvolte.py` trova e che il giro non nominava, tutte **coerenti**:
    `pgtap-come-si-scrive-un-test` («Il codice fiscale di una persona è coerente coi suoi dati»: la fixture
    compone con le funzioni del confronto), `emittenti-fiscali`, `anagrafiche/_emittente-del-billing-account`
    (non elencano i lettori dell'iscrizione), `anagrafiche/_identificativo-fiscale` (la conferma, non la
    decisione).
  - Prova (`prova_changeset.py`, `-61` … `-71` in ordine, poi i cinque mirror simulati dal CSV attuale):
    `anagrafiche/test-iscrizione-v1` 49/49, `script/test-codice-fiscale-calcolato-v1` 12/12,
    `anagrafiche/test-soggetti-cf-coerente-v1` 22/22, `dbops/test-bersaglio-guard-attivo-v1` 22/22,
    `dbops/test-character-n-v1` 8/8, `config/test-azioni-riga-registro-v1` 8/8,
    `anagrafiche/test-iscrizione-percorsi-v1` 13/13, `anagrafiche/test-iscrizione-conferme-insieme-v1` 6/6,
    `config/test-fn-resolve-email-template` 12/12; `config/test-porta-tabelle-accesso-v1` gli stessi 4 rossi con
    e senza; `dbops/test-viste-app-solo-select-v1` 1 rosso nuovo, la finestra fino a `db-ci-apply` (sopra,
    R-B6-2). Catalogo identico prima e dopo. `pre-commit` sui file del giro: verde tranne `check-i18n-keys`
    (`config.tipi_entita.soggetto`), la richiesta 5.

- **Il BE/FE del giro DB del 2026-12-09** (team BE/FE, 2026-12-09; verificato con `/verifica` e committato il 2026-12-09). Le cinque
  richieste dell'elenco qui sopra, e il bersaglio del soggetto.
  - **Richiesta 5, le chiavi.** `config.tipi_entita.soggetto`, `anagrafiche.iscrizioni.decisione_blocco.altra_azienda`
    e `….non_in_richiesta` in `it.json` ed `en.json`; `check_i18n_keys` pulito. Con loro, la policy generata
    (`genera_error_policies`: i sei `E_CF_CALCOLO_*` ed `E_ISCRIZIONE_PASSWORD_NON_VALIDA`) e i sette ripieghi senza
    `%s` in `error_messages_fallback.py`.
  - **Richiesta 1, R-A-3.** Il BB `valida_nuova_password` prende un `campo` facoltativo e lo mette nei tre rifiuti
    (`error.fields`); l'iscrizione lo chiama con `E_ISCRIZIONE_PASSWORD_NON_VALIDA` e il campo `password`. Gli altri
    tre consumatori non cambiano. Test: `test_password_bb` 8 e 9; `tests/db/test_iscrizione_da_se_db` 2 sul DB vero.
  - **Richieste 2 e 3, R-B6-2.** La coda e il dettaglio leggono le quattro colonne di `vw_iscrizioni_azioni`
    (`LEFT JOIN` per `iscrizione_id`, `iscrizioni_operatore_repository`). ⚠️ **Scostamento dalla richiesta, e la
    ragione**: la richiesta diceva di comporne `can_decidere_*` come `can_verifica_soggetto_*`; il giro DB ha però
    registrato le due azioni in `config.azioni_riga` (righe 13 e 14), e per un'azione registrata il FE ha già il BB
    `useAzioneRiga`, che legge dal registro quali colonne portano il motivo. Una terna `can_*` scritta a mano
    sarebbe stata la seconda forma della stessa cosa. Il BE trasporta le colonne com'erano, il FE spegne «Approva» e
    «Rifiuta» col motivo (`AZIONE_RIGA_ISCRIZIONE` in `core/constants.js`; `IscrizioniView`, `IscrizioneDrawer`),
    e non confronta più azienda e stato. Il livello resta al BE (`puoDecidere`, l'operatore in sola lettura non vede
    i gesti). Il BE non confrontava né l'azienda né lo stato: niente da togliere. L'ordine nuovo del rifiuto è
    provato in `test_iscrizione_da_se_db` 10 (una domanda chiusa, senza motivo: `E_ISCRIZIONE_NON_IN_RICHIESTA`);
    il 9 legge i motivi dalla vista. Spec FE: `IscrizioniView.spec`, `IscrizioneDrawer.spec`.
  - **Richiesta 4, 8-bis.** `SoggettiService.genera_cf` chiama `script.fn_codice_fiscale_calcolato`
    (`SoggettiRepository.codice_fiscale_calcolato`, al posto di `get_codice_catastale`) e ne traduce i rifiuti con
    `translate_db_errors`: il campo `comune_id` del DB arriva al form come `comune_nascita_id` (`campi_payload`).
    Il sesso passa com'è: lo giudica il DB. Test: `test_soggetti_service` 34; `tests/db/test_soggetti_cf_coerente_db`
    5 e 6 sul DB vero (il mutante senza `campi_payload` è rosso). `cf_validator_it.py`, rimasto senza
    chiamanti, è cancellato il 2026-12-09 con l'ok di Tid, e con lui la sua riga in `frontend-standards`.
  - **Il bersaglio del soggetto (R-F-3).** La destinazione `SOGGETTO` in `core/bersagli.js` (forma `UUID`, rotta
    `anagrafiche-soggetti` col deep-link `?open=`, area anagrafiche, icona della voce «Soggetti»); vale anche per i
    rifiuti dei guard ATTIVO verso un soggetto, che dal catalogo ricevono il bersaglio. Nel cruscotto di competenza
    il gesto sta accanto a quello del lotto, sul solo `emissione_blocco_soggetto_id`, anche quando il motivo che
    vince è il lotto. Test: `bersagli.spec` 7.
  - **Guide** (`guide_coinvolte.py` sui file toccati): `architettura-multi-face-auth` coerente (i gesti spenti col
    motivo); `soggetti-e-ruoli-anagrafici` — **guida indietro**, aggiornata (§«Il soggetto da verificare»: il
    pulsante verso la scheda); `cruscotti-fatturazione` §7.5 — **guida indietro**, aggiornata (il pulsante porta
    alla scheda); `sorgente-polimorfa`, `risorse-umane-e-accessi` coerenti. Manuali API: `api_iscrizioni_operatore`
    (le quattro colonne, l'ordine del rifiuto), `api_soggetti` §11 (il calcolo dal DB, i codici e i campi).
    Cataloghi BB: `valida_nuova_password` (il `campo`), `useAzioneRiga` (i consumatori nuovi), `bersagli`
    (`SOGGETTO`); indice rigenerato.
  - **Prove**: ruff pulito; eslint pulito; vitest `src/anagrafiche` 157/157, `bersagli.spec` 7/7;
    `genera_error_policies --check` allineato; i moduli BE toccati verdi, i due test DB sul DB vero
    (`ZEROERP_TEST_DB_E2E=1`) 10/10 e 6/6.
  - ⚠️ ~~Da guardare, non verificato~~ → **verificato da `/verifica` il 2026-12-09, è un difetto** (decide Tid, sotto):
    nel salvataggio del soggetto i rifiuti `E_CF_INCOERENTE` col campo `comune_id` non accendono il campo del form,
    che si chiama `comune_nascita_id`.
  - **`/verifica` del 2026-12-09.** Corretti: il manuale `api_iscrizione` diceva ancora
    `E_ISCRIZIONE_PASSWORD_MANCANTE` per la password che non va (ora `E_ISCRIZIONE_PASSWORD_NON_VALIDA`, e il
    `MANCANTE` come cancello del verbo); «Genera CF» nel `SoggettoForm` buttava via il rifiuto del DB e mostrava un
    testo fisso fuori da i18n («Errore generazione codice fiscale.»): il comune senza codice
    (`E_CF_CALCOLO_LUOGO_SENZA_CODICE`, «il codice si scrive a mano») non arrivava a chi clicca. Ora la frase del DB
    (`extractApiError`), col ripiego `anagrafiche.soggetti.genera_cf_errore`; `SoggettoForm.spec` 8, rosso col
    codice di prima. Guide: `architettura-multi-face-auth` §8.2 e `soggetti-e-ruoli-anagrafici` §«Il codice
    proposto» coerenti; `vendite.vw_dash_competenza_gruppi` orfano per lo script, ma descritto da
    `cruscotti-fatturazione`, che non lo nomina nel «Vedi anche».
    **Decise da Tid il 2026-12-09 (V-1 (b), V-2 come proposto) e fatte e committate lo stesso giorno:**
    - **V-1, il luogo di nascita col nome della colonna.** Il guard del CF (`trgfn_soggetti_guard_cf_coerente`)
      nomina `comune_id`; il corpo e il form `comune_nascita_id`. Le strade toccate: il salvataggio del soggetto
      (`create_soggetto`, `update_soggetto`) e la domanda d'iscrizione (la prova della nascita di
      `fn_registra_iscrizione`), dove l'errore arriva NUDO al middleware, che non sa tradurre i nomi. (a) Avvolgere
      le due scritture in `translate_db_errors` con la mappa del calcolo: semplice, ma un errore DB senza codice di
      dominio (un deadlock, una serializzazione) diventa il `fallback_code` del dominio invece di
      `E_DATABASE_RETRYABLE`. (b) Un `campi_payload` anche per la strada del middleware (BB nuovo, o
      un'estensione di `ErrorTranslator`), che tiene la sua semantica. Proposta: (b), perché le due scritture
      oggi riconoscono il ritentabile. La mappa è l'inverso di `SOGGETTO_UPDATE_ALIAS`: si deriva da lì.
      ✅ **Fatto (b)**: il BB `campi_db_sul_corpo(campi_payload)` in `payload_helpers` (catalogo BB e indice): solo un
      errore col codice di dominio e un campo da rinominare diventa `ServiceError`, con tutto il resto come lo dà il
      middleware; ogni altro errore risale intatto. La mappa `CAMPI_PAYLOAD_SOGGETTO` in `soggetti_repository`
      (l'inverso dell'alias, la usa anche `genera_cf`). Montato su `create_soggetto`, `update_soggetto` e
      `IscrizioneService.registra`. Test: `test_payload_helpers` 85; sul DB vero `test_soggetti_cf_coerente_db` 7
      (creazione e modifica) e `test_iscrizione_da_se_db` 11, rossi senza il BB. Manuali `api_soggetti` (regole
      trasversali) e `api_iscrizione`.
    - **V-2, il campo della password dell'iscrizione.** Il corpo della conferma porta `new_password`; il rifiuto
      nomina `password` (R-A-3, e così fa il DB per `E_ISCRIZIONE_PASSWORD_MANCANTE`). La regola dei `fields` è
      «la chiave del corpo» (BB `campi_nel_payload`). Oggi non si vede, perché la pagina del link
      (`AttivazioneVestePage`) non legge `campiErrati`. Proposta: `CAMPO_PASSWORD = "new_password"`, e la stessa
      mappa sul `MANCANTE` del DB.
      ✅ **Fatto**: `CAMPO_PASSWORD = "new_password"`, e `conferma` monta `campi_db_sul_corpo({"password": "new_password"})`
      per il `MANCANTE` del DB. Test: `test_iscrizione_da_se_db` 2, rosso col campo di prima. Manuale `api_iscrizione`.
    Non verificato: un errore nel primo lancio dei test DB dell'iscrizione (`fn_pgtap_crea_porta`, riga 6,
    un'assegnazione), che non si è ripetuto in quattro lanci successivi.

**Il giro DB di R-A-2, la costruzione** (sessione DB, 2026-12-09; via di Tid, «sì, parti»; numeri da
`prossimo_changeset.py`, liberi dal `-82`; scritto e provato sullo scratch, non applicato).

- **Il building block, `20261208-82`.** `anagrafiche.fn_nature_ammesse_per_ruolo(tipo ruolo, oggi)`, SQL
  `BEGIN ATOMIC`, `STABLE`, INVOKER, gemella di `anagrafiche.fn_tipo_indirizzo_ammesso_per_ruolo`. Rende una riga
  per ogni macro-tipologia di `config.tipi_soggetto`, con due colonne: `vincolato` (il ruolo ha almeno una riga di
  matrice, in qualunque stato) e `ammessa` (ruolo libero, oppure una riga attiva e valida il giorno passato).
  L'elenco intero, e non solo le ammesse, perché il guard rifiuta il soggetto **senza natura** solo se il ruolo è
  vincolato (`E_RUOLO_NATURA_TIPO_DET_NULL`), e questo dall'elenco delle ammesse non si ricava: un ruolo vincolato
  che ammette tutte le nature ha lo stesso elenco di uno libero. Tipo di ruolo NULL o senza righe: libero, come la
  gemella. Il giorno lo passa il chiamante.
- **Il guard, `-83`.** `anagrafiche.trgfn_soggetti_ruoli_guard_natura_ammessa` chiede al BB e non legge più la
  matrice. Corpo dal catalogo di dbdev (l'ultimo YAML è `20261204-15`); esiti, codici, campi e frasi invariati.
  Cambia solo l'ordine delle letture: la natura del soggetto si legge prima di sapere se il ruolo è vincolato.
- **La domanda, `-84`.** `anagrafiche.fn_registra_iscrizione`, passo 5-bis, dopo lo stato e prima della domanda: la
  natura dichiarata deve essere ammessa oggi per il ruolo `CL`. Rifiuto: `E_RUOLO_NATURA_NON_AMMESSA`, lo stesso
  codice e la stessa frase del guard (la regola è una, e una frase sola), col campo `tipo_soggetto_dettaglio_id`.
  Si giudica la natura **dichiarata sempre**, anche quando il soggetto c'è già: il rifiuto dipende solo da ciò che
  si scrive, quindi non dice che il soggetto esiste. La natura di un soggetto che c'è già la giudica il guard alla
  conferma, quando il ruolo nasce: resta il secondo cancello, come diceva la precisazione dell'analisi critica.
  Corpo da `-71`, verificato uguale al vivo di dbdev; il COMMENT dice il passo.
  ⚠️ La `soluzione` del messaggio di `E_RUOLO_NATURA_NON_AMMESSA` parla all'operatore («assegnare il ruolo a un
  soggetto di una natura ammessa, oppure chiedere di aggiornare le nature ammesse»). Alla porta la legge un
  anonimo: non è sbagliata, ma non è scritta per lui. Non cambiata: se serve una frase per la porta, è un codice
  nuovo e lo decide Tid.
- **Il CSV dei template** (`80_data/sql/config/email_template.csv`, tre righe, CRLF del file tenuto):
  - **Q-RA1-1**: la riga 10 (`ISCRIZIONE_CONFERMA`) porta `scadenza` fra le variabili, e il testo dice «il link
    vale una volta sola, fino al {{scadenza}}» (HTML e testo);
  - **Q-RT-1**: `INVITO_SHOP` e `INVITO_SHOP_CROSS` ad `attivo = f`.
  `attivo`, `corpo_html` e `corpo_testo` sono colonne dell'installazione (`dbops.automazione_seed_primo_impianto`,
  riga 2): il CSV le scrive finché la riga è intatta. Su dbdev le righe 6, 9 e 10 sono nate dal seed e mai
  personalizzate (`dbops.seed_righe`, 2026-12-09), quindi il mirror le porta. Su un'installazione che le avesse
  personalizzate restano come sono: è il modello della riga mista (linee-guida-sql §11.7), e una riga
  `INVITO_SHOP` accesa non fa niente, perché nessuno la compone più. Nessuna porta di manutenzione: la bonifica
  forzata non serve. Figlie: `config.email_outbox` e `config.email_log` puntano al template, senza `attivo` e
  senza un guard ATTIVO sul padre; `config.fn_resolve_email_template` trova solo i template attivi.
- **I pgTAP.** Nuovo `anagrafiche/test-nature-ammesse-per-ruolo-v1` (12): i casi sulla matrice del gestore,
  costruita nella transazione (senza righe, la riga attiva, la sola riga spenta, da domani, scaduta ieri, ruolo
  NULL); il presidio della regola del 2 (l'unico lettore della matrice nel database è il BB, da `pg_depend` per
  le `BEGIN ATOMIC` e le viste e dal testo per le altre; il guard e il verbo lo chiamano); il guard col ruolo
  vincolato dalla sola riga spenta, senza righe, con la riga della persona fisica. In `anagrafiche/test-iscrizione-v1`
  i casi 50-52 (plan 52): la persona fisica spenta per il cliente (rifiuto sul campo della natura, domanda non
  scritta, la stessa risposta per un soggetto che c'è già); tutte le righe del cliente spente (il controesempio del
  BE); nessuna riga.
- **Le prove** (scratch `zeroerp_ruoli`, in `ROLLBACK`): `test-nature-ammesse-per-ruolo-v1` 12/12;
  `test-iscrizione-v1` 52/52 (senza l'estratto 50 e 51 rossi: il difetto); `test-soggetti-ruoli-guard-natura-ammessa`
  10/10, `config/test-tipi-ruoli-nature-ammesse` 12/12, `test-soggetto-natura-identificativo-ruoli-v1` 32/32,
  `test-identita-tecnica` 8/8, `test-crea-vettore-psp-v1` 22/22, `pagamenti/test-enti-incasso-psp` 12/12,
  `rls/test-rls-viste-security-invoker` 7/7, `dbops/test-comment-al-presente-v1` 8/8, uguali prima e dopo;
  `vendite/test-numero-prefisso-registro-v1` 3 rossi uguali prima e dopo (preesistenti, non di questo giro).
  **Il mutante**: il BB con la semantica della query del BE («vincolato» = una riga **attiva**) fa cadere i casi 4 e
  10 del test nuovo e il 51 dell'iscrizione. Il CSV con una **SIMULAZIONE** del mirror (gli `UPDATE` delle tre
  righe, non il caricatore): `config/test-fn-resolve-email-template` 12/12, `dbops/test-seed-primo-impianto-software-v1`
  27/27, `config/test-fn-email-sistema` 18/18; `config/test-seed-primo-impianto-installazione-v1` e
  `config/test-posta-solo-disattivazione-v1` gli stessi rossi con e senza (11 e 3, preesistenti). Ogni change dei
  tre changeSet passa anche dal driver pgJDBC (il `BEGIN ATOMIC` da solo nel suo `sql:`). Cancelli statici puliti
  (forme, COMMENT al presente, runOnChange, letterali, timestamp, preambolo e testo di catalogo dei pgTAP).
- **Guide** (`guide_coinvolte.py` sugli oggetti): `soggetti-e-ruoli-anagrafici` §«La compatibilità natura ↔
  ruolo» — **guida indietro**, aggiornata (la sede della regola, chi la chiede, «anche spenta o scaduta», il
  «Vedi anche»); `architettura-multi-face-auth` §8.2 — **guida indietro**, aggiornata (la natura giudicata alla
  domanda; tolta dal «Non ancora costruito» l'email che non diceva la scadenza); `gestione-mail` coerente (il BE
  l'aveva già allineata); `risorse-umane-e-accessi` coerente. Pagine manuali: nuova
  `anagrafiche/manual/fn_nature_ammesse_per_ruolo`; riscritta `trgfn_soggetti_ruoli_guard_natura_ammessa`, che era
  indietro anche prima di questo giro (diceva il guard anche sulla modifica del tipo e la frase con gli id).
- **Al team BE/FE, dopo l'apply** (un passaggio solo, nessun ordine stretto: il DB rifiuta già alla domanda).
  Censisci i lettori di `config.tipi_ruoli_nature_ammesse` nel BE e nel FE, non solo i due noti. Il censimento in
  sola lettura della sessione DB (2026-12-09) ne trova due, entrambi seconde copie della regola:
  1. `SoggettiRepository.get_config_resolver` (`sql_nature`): legge l'elenco da
     `anagrafiche.fn_nature_ammesse_per_ruolo(<tipo ruolo>, script.fn_data_operativa())`, `WHERE ammessa`, e la
     query sulla matrice si cancella. Oggi con le righe tutte spente propone ogni natura: è il difetto di Q-A2-a;
  2. `LookupRepository.list_tipi_ruoli_per_natura` (`GET /api/v1/core/lookup/tipi-ruoli-natura/`): la stessa
     regola dal lato della natura. La semantica oggi è quella giusta («nessuna riga», in qualunque stato), ma è
     una copia: legge il BB per ogni tipo di ruolo (`EXISTS (SELECT 1 FROM anagrafiche.fn_nature_ammesse_per_ruolo(tr.id, …)
     n JOIN config.tipi_soggetto ts ON ts.id = n.tipo_soggetto_id WHERE n.ammessa AND ts.natura_soggetto::text = %s)`).
  Poi: la domanda (`POST /api/v1/auth/iscrizione/`) può rispondere `E_RUOLO_NATURA_NON_AMMESSA` (`DATO_ERRATO`,
  400) col campo `tipo_soggetto_dettaglio_id`: va verificato che il campo arrivi al form (la mappa
  `CAMPI_PAYLOAD_SOGGETTO` di V-1), con un test sul DB vero. Manuali da allineare: `api_iscrizione` (le nature dal
  BB; il rifiuto nuovo), `api_lookup_dedicati` §2. Guide: nessuna da toccare lato BE.

**La verifica del giro di R-A-2** (`/verifica-db`, sessione nuova, 2026-12-09). Nessun changeSet applicato né
pushato; numeri senza doppi; corpi di `-83` e `-84` uguali al vivo di dbdev salvo il passo nuovo, proprietà
ripetute (`SECURITY DEFINER`, `search_path`, volatilità); l'equivalenza del guard regge perché
`config.tipi_soggetto_dettaglio.tipo_soggetto_id` è `NOT NULL` (il soggetto senza natura resta il caso B);
`config.tipi_ruoli.codice_interno` è unico, quindi la lettura del ruolo `CL` nel verbo è una riga sola. Lettori
della matrice su dbdev (`prosrc`, `pg_depend` delle funzioni e delle viste, trigger): il solo guard, come dice il
presidio 8. CSV: CRLF, 15 campi su ogni riga, `attivo` colonna dell'installazione. Guide di
`guide_coinvolte.py` sugli oggetti: le quattro del brief, più `automazione-db`, `generazione-cliente`,
`gestione-dei-contatti` e la nota `_guard-di-ruolo`, trovate solo per `anagrafiche.soggetti_ruoli`: nessuna
parla della matrice delle nature, coerenti.
- **Corretto**: il caso 50 di `anagrafiche/test-iscrizione-v1` spegneva la riga `PF` del cliente **del seed**, e
  contava sulle altre righe del seed per «le altre accese»: senza la riga `PF` nel seed il caso diventava un
  altro (o, senza righe del cliente, rosso per il motivo sbagliato). Ora la matrice del cliente si costruisce
  nella transazione: la macro-tipologia della natura dichiarata spenta, le altre accese, id espliciti alti.
  Prova (scratch, `ROLLBACK`, `-82` … `-84` in testa): `test-iscrizione-v1` 52/52 (senza l'estratto 50 e 51
  rossi), `test-nature-ammesse-per-ruolo-v1` 12/12, `test-soggetti-ruoli-guard-natura-ammessa` 10/10;
  pre-commit pulito.
- **Da sapere**: la guida `soggetti-e-ruoli-anagrafici` e la pagina della funzione dicono già che il modulo
  propone le nature dal BB: è vero dopo il passaggio del BE qui sopra, non prima. ✅ Vero dal 2026-12-09
  («Il passaggio BE/FE di R-A-2», qui sotto).

**Il passaggio BE/FE di R-A-2** (sessione BE, 2026-12-09, `/arrivi-db` e via di Tid; `/verifica` ✅ 2026-12-09, commit 2026-12-10;
`views_lookup.py` è entrato nel commit `75a887776`, quello delle note di riga).

- **Il censimento dei lettori** di `config.tipi_ruoli_nature_ammesse` in `backend/` e `frontend/`. Oltre ai due
  noti, due lettori dipendevano dalla regola vecchia («elenco vuoto = tutte le nature»):
  - `frontend/src/anagrafiche/components/SoggettoResolver.vue`: `!nature.length || …` lasciava passare ogni
    soggetto con un elenco vuoto. Ora l'elenco vuoto vuol dire «nessuna natura ammessa» (il ruolo libero il BE lo
    rende già intero);
  - `backend/apps/core/tests/db/test_ricerca_full_db.py` (test 8): con le righe di `CL` tutte spente si aspettava
    il dominio dell'enum, cioè la regola di Q-A2-a. Ora si aspetta l'elenco vuoto, e il caso libero (righe tolte)
    rende ogni natura, anche dal lookup.
  Non ne dipendono: `views_ruoli_config.py` (il serializer, trasporta la lista; la `/verifica` del 2026-12-09 ne ha
  riscritto l'`help_text` OpenAPI di `nature_ammesse`, che diceva solo «PF, PG, ENTE»: ora dice la sede, il BB del
  DB, e che l'elenco vuoto è «nessuna natura ammessa», mai «nessun filtro»);
  `test_dati_fiscali_societari_db.py:365` (un sottoinsieme, vero con qualunque elenco);
  `iscrizione_service.modulo` (legge dal resolver, segue da sé).
- **Il resolver** (`SoggettiRepository.get_config_resolver`): le macro-tipologie da
  `anagrafiche.fn_nature_ammesse_per_ruolo(<ruolo>, script.fn_data_operativa())` con `WHERE ammessa`, nell'ordine
  dell'enum; ritirati la query sulla matrice, il ripiego «nessun filtro» sui tipi dettaglio e la lettura
  dell'enum per «tutte le nature».
- **Il lookup** (`LookupRepository.list_tipi_ruoli_per_natura`): l'`EXISTS` sul BB proposto qui sopra; ritirata
  la copia della regola sulla matrice.
- **Il rifiuto della domanda**: `E_RUOLO_NATURA_NON_AMMESSA` arriva al modulo col campo
  `tipo_soggetto_dettaglio_id` (`error.fields`), che `SoggettoForm` accende. La `ui_action` del catalogo
  (`show_error_banner`) non lo impedisce: il modulo accende i campi dai `fields`, qualunque sia l'azione. Nessuna
  richiesta al DB.
- **Q-RA2-BE-1** (Tid, 2026-12-09): il ruolo cliente vincolato che oggi non ammette nessuna natura → la pagina
  anonima dice «iscrizione chiusa», come senza utility aperte (`IscrizioneView.vue`, la frase `iscrizione.chiusa`
  che c'era già).
- **Le prove**: `test_config_resolver` (mock: elenco vuoto senza ripiego, la SQL dal BB); test 8 di
  `test_ricerca_full_db` e i nuovi 12-13 di `test_iscrizione_da_se_db` sul DB vero (la natura del privato spenta
  per il cliente: il modulo non la propone, la domanda è rifiutata sul campo, nessuna email; tutte spente: zero
  nature); `IscrizioneView.spec.js` nuovo (chiusa senza utility, chiusa senza nature). Matrici costruite nella
  transazione, non lette dal seed.
- **La doc**: i manuali `api_iscrizione` (il campo `nature`, il codice nuovo), `api_lookup_dedicati` §2 e
  `api_soggetti` (il config-resolver: l'elenco vuoto); la guida `architettura-multi-face-auth` §8.2 (la pagina
  chiusa anche senza nature) — **guida indietro**, aggiornata. `soggetti-e-ruoli-anagrafici` ora **coerente**;
  `gestione-mail` e `risorse-umane-e-accessi` non toccate dal passaggio.
- **La verifica** (`/verifica`, 2026-12-09): l'help OpenAPI di `nature_ammesse` nel config-resolver
  (`views_ruoli_config.py`) dice l'elenco vuoto. Riletta la doc API contro il codice prima del commit: allineati
  il parametro OpenAPI e il commento di `LookupTipiRuoliPerNaturaView` (dicevano «filtrati dalla matrice»), e in
  `api_soggetti` due righe del config-resolver già indietro prima di questo giro (`min_search_length` è la soglia
  a catalogo della lista `anagrafiche.soggetti`, non un default 3; il default del tipo è `null` anche quando il
  codice non è fra i tipi ammessi).
  propone le nature dal BB: è vero dopo il passaggio del BE qui sopra, non prima.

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

**8-bis, la costruzione** (sessione DB, 2026-12-09; scritto e provato sullo scratch, non applicato).

- `20261208-66` `script.fn_codice_fiscale_controllo(p_corpo text)`: il carattere di controllo dei primi 15
  caratteri, IMMUTABLE; un corpo che non è di 15 lettere o cifre rende NULL. È la sede unica dell'algoritmo.
- `20261208-67` `script.fn_valida_codice_fiscale`: la forma, poi il confronto col carattere della funzione sopra.
  Stesso esito di prima; la firma col `%TYPE` di `soggetti.codice_fiscale`. Lettori: `fn_check_codice_fiscale_coerente`,
  `fn_validate_cf_piva_it`, la fixture; nessun vincolo né indice la usa.
- `20261208-68` `dbops.fn_pgtap_cf_libero`: la fixture compone il codice col carattere calcolato, invece di provare
  le 26 lettere.
- `20261208-69` `script.fn_codice_fiscale_calcolato(p_cognome, p_nome, p_data_nascita, p_sesso, p_comune_id)`, tutti
  `%TYPE` del soggetto, STABLE, INVOKER: rifiuta nell'ordine `E_CF_CALCOLO_COGNOME_MANCANTE` (`cognome`),
  `_NOME_MANCANTE` (`nome`), `_SESSO_NON_VALIDO` (`sesso`, fuori da M e F), `_DATA_NASCITA_MANCANTE`
  (`data_nascita`), `_COMUNE_MANCANTE` (`comune_id`, NULL o fuori catalogo), `_LUOGO_SENZA_CODICE` (`comune_id`,
  `NON_DISPONIBILE`, col nome del comune); poi compone le quattro parti e il controllo. Messaggi 1632-1637.
- `20261208-70`: i COMMENT delle quattro parti nominano il lettore nuovo.
- pgTAP: `script/test-codice-fiscale-calcolato-v1` (12; i letterali attesi calcolati a parte, fuori dal DB:
  `RSSMRA80A01H501U`, `RSSMRA80A41H501Y`, `RSSMRA80A41Z110F`, il corpo omocodico `RSSMRAULALMHRLM` → `D`);
  `anagrafiche/test-soggetti-cf-coerente-v1` caso 2 (le funzioni `script` del codice fiscale ora sono sei). Prova:
  12/12, 22/22; `test-porta-tabelle-accesso-v1`, altro lettore della fixture, ha gli stessi 4 rossi con e senza.

#### 5.15.18 R-B6-1 e R-B7-1: le liste — ciò che resta (R-B6-2)

L'analisi, la costruzione, la verifica e il BE/FE di R-B6-1 e R-B7-1 sono nell'archivio, nello stesso paragrafo. Resta la richiesta nata dalla `/verifica` del FE:

- **Richiesta al team DB (R-B6-2)**: la coda mostra le domande di **tutte** le aziende del perimetro (RLS), ma i due
  verbi decidono solo quelle dell'azienda su cui lavora l'operatore (`E_ISCRIZIONE_ALTRA_AZIENDA`). Il FE non sa quali
  righe sono decidibili, e su una domanda di un'altra azienda «Approva» e «Rifiuta» restano accesi per finire in un
  403. Serve la regola dal DB: un `fn_check_decisione_iscrizione` (livello, azienda, stato; primo motivo) da cui il BE
  componga la terna `can_decidere_*` nella lista e nel dettaglio, come per `can_verifica_soggetto_*`. Il BE non
  riscrive il confronto con l'azienda di lavoro: è la regola del verbo. Finché non c'è, il gesto si spegne solo fuori
  da `RICHIESTA` e in consultazione.
  ⚠️ (analisi critica, 2026-12-08) Il lato DB vale la stessa regola: `fn_approva_iscrizione` e
  `fn_rifiuta_iscrizione` chiamano la check al posto del loro confronto (livello, azienda, stato), nello stesso
  giro. Una check accanto ai guard dei verbi sarebbe la seconda sede della regola.
  ⚠️ **Q-B6-2-a** (a Tid, seconda analisi critica, 2026-12-08 sera). Lo stato non lo controlla il verbo: lo giudica la
  madre `fn_applica_conferma_iscrizione` sotto il lucchetto della riga (`E_ISCRIZIONE_NON_IN_RICHIESTA`; catalogo di
  dbdev, 2026-12-08). Una check letta prima del lucchetto, usata al posto di quel controllo, lascia passare due
  operatori sulla stessa domanda: tutti e due la leggono `RICHIESTA`.
  - (a) **proposta**: la check giudica livello, azienda e stato e rende il primo motivo, per la lista e per il
    dettaglio. I verbi la chiamano al posto del loro confronto di livello e azienda, e lo stato resta giudicato dalla
    madre dopo il lucchetto. Per il verbo la lettura dello stato nella check è un anticipo, non il cancello: la regola
    è una (la check la dice), il cancello resta dove è sicuro;
  - (b) i verbi prendono il lucchetto della domanda, poi chiamano la check intera; la madre tiene il suo controllo
    come difesa. Una sede sola anche per lo stato, ma il lucchetto sale nei due verbi, e la madre lo prende due volte;
  - (c) la check solo per la lista, i verbi come oggi: scartata, è la seconda sede della regola.

  ✅ **Decisa (a)** da Tid il 2026-12-08 sera.

**R-B6-2, la costruzione** (sessione DB, 2026-12-09; scritto e provato sullo scratch, non applicato).

- `20261208-61` `anagrafiche.fn_check_decisione_iscrizione(p_iscrizione_id)`: check pura (§12.5), STABLE, INVOKER;
  rende `[]` o i motivi: `ALTRA_AZIENDA` (l'azienda di lavoro di chi agisce non è quella della domanda) e
  `NON_IN_RICHIESTA`. ⚠️ Rispetto alla proposta (a) il **livello** non è nella check: lo giudica il verbo con
  `fn_guard_livello`, come per `fn_check_verifica_soggetto`. La regola della domanda resta una.
- `-62`, `-63`: `fn_approva_iscrizione` e `fn_rifiuta_iscrizione` chiamano la check con
  `script.fn_raise_primo_motivo_se_presente`, dopo il lucchetto della riga nel rifiuto; i loro confronti con l'azienda
  e con lo stato sono tolti. Lo stato lo giudica ancora la madre sotto il lucchetto (Q-B6-2-a (a)).
- `-64` `anagrafiche.vw_iscrizioni_azioni` (`security_invoker`): per ogni domanda il primo motivo dell'approvazione e
  del rifiuto; righe 13 e 14 di `config.azioni_riga` (`APPROVA_ISCRIZIONE`, `RIFIUTA_ISCRIZIONE`; il massimo id era 12
  sullo scratch e su dbdev); la pagina manuale.
- `-65`: il COMMENT di `script.fn_get_ba_nuovo_emittente_sr_id` nomina la check come lettrice, al posto dei due verbi.
- pgTAP: casi 45-48 di `anagrafiche/test-iscrizione-v1` (la check per due operatori, le colonne della vista, i due
  verbi senza il confronto proprio, il rifiuto di un operatore di un'altra azienda); `config/test-azioni-riga-registro-v1`
  8/8. Le richieste al BE/FE sono nel §5.15.16, «Il giro DB del 2026-12-09, la costruzione».
  ⚠️ Come ogni vista nuova, `vw_iscrizioni_azioni` nasce col DML all'app dai privilegi di default, e lo toglie il
  loop di `ci_apply` (`20260205-41`): fino a `db-ci-apply` dopo il migrate `test-viste-app-solo-select-v1` 1 è rosso
  (prova sullo scratch col loop in coda: nessun rosso nuovo, 2026-12-09).

---

{% include-markdown "signature-core.md" %}
